extends RefCounted
# Datalink fire control, per Future Infantry squad.
#
# The rule (v0.6): never force a man onto an enemy he cannot see. v0.5 did,
# and re-forced it every half second; the recording showed a rifleman aiming
# and re-aiming for 30 s without firing a shot.
#
# Every period_s, using the datalink's LIVE pings and a line-of-sight ray
# per man/enemy pair:
#
# 1. Front: the squad's main threat axis (where its men are shooting, else
#    the nearest pings).
# 2. Flank cover: a ping more than flank_angle_deg off that axis, within
#    flank_range_m, closing in (or already inside flank_close_m) is a
#    flanker. Up to flank_shooters men cover each one, taken from the fire
#    team on that side (the game's own team split, squad.team_index):
#      - a man who can SEE the flanker is given him as his target at once;
#      - a man with nothing to shoot pre-aims at the flanker's ping (the
#        game's soldier.hold_aim), so he fires the moment the flanker shows.
#    Men busy with a visible enemy are left alone. The M250 never turns: it
#    keeps the main front suppressed.
# 3. Target matching (v0.7): every enemy gets a threat score (lib/threat.gd:
#    weapon, aiming at us, firing, how many of us he sees, distance,
#    closing, reloading/pinned). Each man/enemy pair he can SEE gets a value:
#       threat x hit chance (range against his weapon's preferred range)
#       x diminishing^(men already on that enemy) x turn cost
#       x continuity bonus if it is already his target
#    and the squad is matched greedily, best pair first. The M250 picks
#    first. A man in a fight only switches if the new target is worth
#    switch_ratio times his current one and he has held it min_switch_s,
#    so nobody flip-flops.
# 4. Overwatch (the datalink ambush): men with nothing they can see pre-aim
#    at the most valuable ping in their sight range (threat, fewer watchers
#    first), live or seen in the last watch_s.
#
# Pre-aiming runs every frame; target changes only happen in the pass, and
# only onto enemies the man can see.

const MASK := 9
const CHEST := Vector3(0.0, 1.25, 0.0)   # ping positions are at the feet

var api = null
var B: Dictionary = {}
var link = null
var threat = null
var tac = null      # tactics layer (lib/tactics.gd), set by main

var tasks: Dictionary = {}      # member id -> {"m", "e", "until", "why"}  why: flank / watch / assign
var flankers: Dictionary = {}   # enemy id -> {"e", "side", "dist", "closing", "sq"}
var fronts: Dictionary = {}     # squad id -> his front (unit vector, flat), for the panel
var alerts := 0
var retargets := 0
var watching := 0               # men pre-aiming at a ping this pass
var switches := 0               # times a man in a fight was moved to a better target
var top_text := ""              # top threat, for the HUD

var _t := 0.0
var _next := 0.0
var _vis: Dictionary = {}       # member id -> [enemies he can see], from the last pass
var _announced: Dictionary = {}
var _prev_flank: Dictionary = {}
var _last_toast := -100.0
var _aim_warned := false
var _switched: Dictionary = {}  # member id -> _t of his last forced switch
var _on_now: Dictionary = {}    # enemy id -> how many of our men have him as their target right now


func setup(a, balance: Dictionary, datalink, threat_model) -> void:
	api = a
	B = balance
	link = datalink
	threat = threat_model


func reset() -> void:
	tasks.clear()
	flankers.clear()
	fronts.clear()
	_vis.clear()
	watching = 0
	top_text = ""
	if threat != null:
		threat.reset()


func target_for(m):
	var tk = tasks.get(m.get_instance_id())
	if tk == null or float(tk["until"]) < _t or not _alive(tk["e"]):
		return null
	return tk["e"]


# The squad panel's flank watch: one line for the front, then per flanker
# who he is to us and who covers him. men_of: this squad's men.
func flank_report(sq, men_of: Array, short_of: Callable) -> Array:
	var out := []
	if sq == null or not is_instance_valid(sq):
		return out
	var front: Vector3 = fronts.get(sq.get_instance_id(), Vector3.ZERO)   # cleared each pass: no live enemy, no front
	var ang: float = float(B.get("flank_angle_deg", 60.0))
	if front == Vector3.ZERO:
		out.append("FLANK WATCH: no live enemy yet")
		return out
	var n := 0
	for eid in flankers:
		if int(flankers[eid].get("sq", -1)) == sq.get_instance_id():
			n += 1
	out.append("FLANK WATCH: >%d deg off the fight, <%d m" % [int(ang), int(B.get("flank_range_m", 70.0))])
	if n == 0:
		out.append("  flanks clear")
		return out
	for eid in flankers:
		var f: Dictionary = flankers[eid]
		if int(f.get("sq", -1)) != sq.get_instance_id() or not _alive(f["e"]):
			continue
		var on := []
		var aimed := []
		for id in tasks:
			var tk = tasks[id]
			if tk["why"] == "flank" and is_same(tk["e"], f["e"]) and men_of.has(tk["m"]):
				if _sees(tk["m"], tk["e"]):
					on.append(short_of.call(tk["m"]))
				else:
					aimed.append(short_of.call(tk["m"]))
		var cl: float = float(f.get("closing", 0.0))
		var move := ("closing %.1f m/s" % cl) if cl > 0.2 else ("opening" if cl < -0.2 else "holding")
		out.append("  ! %s %d m, %s" % [str(f["side"]), int(f["dist"]), move])
		out.append("    on him: %s" % (", ".join(PackedStringArray(on)) if not on.is_empty() else "nobody sees him yet"))
		if not aimed.is_empty():
			out.append("    pre-aimed: %s" % ", ".join(PackedStringArray(aimed)))
	out.append("  orange = flanker; lines = men covering")
	return out


# [[man, enemy], ...] for the overlay: men covering a flanker.
func flank_lines() -> Array:
	var out := []
	for id in tasks.keys():
		var tk = tasks[id]
		if tk["why"] == "flank" and float(tk["until"]) >= _t and _alive(tk["m"]) and _alive(tk["e"]):
			out.append([tk["m"], tk["e"]])
	return out


func tick(delta: float, fs_squads: Array, members: Array) -> void:
	_t += delta
	if members.is_empty():
		reset()
		return
	if _t >= _next:
		_next = _t + float(B.get("period_s", 0.25))
		_pass(fs_squads, members)
	_hold_aims(delta)


# ---------------------------------------------------------------------------

func _pass(fs_squads: Array, members: Array) -> void:
	for id in tasks.keys():
		var tk = tasks[id]
		if float(tk["until"]) < _t or not _alive(tk["m"]) or not _alive(tk["e"]) or link.age(tk["e"]) > _keep_s(tk["why"]):
			tasks.erase(id)
	_prev_flank = flankers.duplicate()
	flankers.clear()
	fronts.clear()
	var space = members[0].get_world_3d().direct_space_state
	var live := []
	for e in link.live_bodies():
		if _alive(e):
			live.append(e)
	_vis.clear()
	_on_now.clear()
	for m in members:
		var tg = _target(m)
		if tg != null:
			_on_now[tg.get_instance_id()] = int(_on_now.get(tg.get_instance_id(), 0)) + 1
	var seen_by := {}
	for m in members:
		var l := _seen_by(space, m, live)
		_vis[m.get_instance_id()] = l
		for e in l:
			seen_by[e.get_instance_id()] = int(seen_by.get(e.get_instance_id(), 0)) + 1
	threat.assess(members, seen_by)
	for sq in fs_squads:
		var men := []
		for m in members:
			var br = m.get_node_or_null("Brain")
			if br != null and is_same(br.get("squad"), sq):
				men.append(m)
		if not men.is_empty() and not live.is_empty():
			_squad_pass(sq, men, live)
	threat.resort()
	_watch(members)
	top_text = threat.describe(threat.ranked[0][1]) if not threat.ranked.is_empty() else ""
	watching = 0
	for id in tasks.keys():
		if tasks[id]["why"] != "assign" and not _sees(tasks[id]["m"], tasks[id]["e"]):
			watching += 1


func _seen_by(space, m, enemies: Array) -> Array:
	var eye: Vector3 = m.chest_position() + Vector3(0.0, 0.35, 0.0)
	var r: float = _sight(m)
	var seen := []
	for e in enemies:
		var to: Vector3 = e.chest_position()
		if eye.distance_to(to) > r:
			continue
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, to, MASK)).is_empty():
			seen.append(e)
	return seen


func _sees(m, e) -> bool:
	var l: Array = _vis.get(m.get_instance_id(), [])
	return l.has(e)


func _squad_pass(sq, men: Array, enemies: Array) -> void:
	var c := Vector3.ZERO
	for m in men:
		c += m.global_position
	c /= float(men.size())
	var front := _front(men, enemies, c)
	fronts[sq.get_instance_id()] = front
	if front != Vector3.ZERO:
		_flank_watch(sq, men, enemies, c, front)
	_assign(men)


func _front(men: Array, enemies: Array, c: Vector3) -> Vector3:
	var f := Vector3.ZERO
	for m in men:
		var tk = tasks.get(m.get_instance_id())
		if tk != null and tk["why"] == "flank":
			continue
		var tg = _target(m)
		if tg == null or _prev_flank.has(tg.get_instance_id()):
			continue
		var d: Vector3 = tg.global_position - c
		d.y = 0.0
		if d.length() > 0.5:
			f += d.normalized()
	if f.length() < 0.1:
		for e in enemies:
			var d: Vector3 = e.global_position - c
			d.y = 0.0
			var l := d.length()
			if l > 0.5:
				f += d / (l * l)
	if f.length() < 0.0001:
		return Vector3.ZERO
	return f.normalized()


func _flank_watch(sq, men: Array, enemies: Array, c: Vector3, front: Vector3) -> void:
	var rng: float = float(B.get("flank_range_m", 70.0))
	var min_ang: float = float(B.get("flank_angle_deg", 60.0))
	var close: float = float(B.get("flank_close_m", 35.0))
	var closing_min: float = float(B.get("closing_mps", 0.3))
	var cands := []
	for e in enemies:
		var to: Vector3 = e.global_position - c
		to.y = 0.0
		var d := to.length()
		if d < 1.0 or d > rng:
			continue
		var ang := rad_to_deg(front.angle_to(to))
		if ang < min_ang:
			continue
		var tr = link.tracks.get(e.get_instance_id())
		var vel: Vector3 = tr["vel"] if tr != null else Vector3.ZERO
		var closing := -vel.dot(to / d)
		if d > close and closing < closing_min:
			continue
		var side := "REAR"
		if ang < 135.0:
			side = "LEFT" if front.cross(to).y > 0.0 else "RIGHT"
		cands.append([d, e, side, to / d, closing])
		threat.scale(e, float(B.get("flank_threat", 1.3)), "flank " + side.to_lower())
	if cands.is_empty():
		return
	cands.sort_custom(func(x, y): return x[0] < y[0])
	var need_each: int = int(B.get("flank_shooters", 3))
	var hold: float = float(B.get("flank_hold_s", 6.0))
	for i in mini(int(B.get("max_flankers", 3)), cands.size()):
		var d: float = cands[i][0]
		var e = cands[i][1]
		var eid: int = e.get_instance_id()
		flankers[eid] = {"e": e, "side": cands[i][2], "dist": d, "closing": cands[i][4], "sq": sq.get_instance_id()}
		var have := 0
		for id in tasks.keys():
			if is_same(tasks[id]["e"], e) and tasks[id]["why"] == "flank":
				have += 1
		var team := _side_team(sq, men, c, cands[i][3])
		var picks := _flank_picks(sq, men, e, need_each - have, team)
		for m in picks:
			_task(m, e, "flank", hold)
		if not _announced.has(eid) and picks.size() + have > 0:
			_announced[eid] = true
			alerts += 1
			if _t - _last_toast > 4.0:
				_last_toast = _t
				api.notify("Datalink: flank %s, %d m. %d men cover it." % [cands[i][2], int(d), picks.size() + have], "warn", 2.5)


# The game's fire team (0/1) whose men stand most towards dir, or -1.
func _side_team(sq, men: Array, c: Vector3, dir: Vector3) -> int:
	var sum := {}
	var n := {}
	for m in men:
		var k := _team_of_man(sq, m)
		if k < 0:
			continue
		var off: Vector3 = m.global_position - c
		sum[k] = float(sum.get(k, 0.0)) + off.dot(dir)
		n[k] = int(n.get(k, 0)) + 1
	var best := -1
	var best_v := -INF
	for k in sum.keys():
		var v: float = float(sum[k]) / float(n[k])
		if v > best_v:
			best_v = v
			best = int(k)
	return best


func _team_of_man(sq, m) -> int:
	if sq == null or not sq.has_method("team_index"):
		return -1
	var br = m.get_node_or_null("Brain")
	if br == null:
		return -1
	var k = sq.team_index(br)
	return int(k) if typeof(k) == TYPE_INT else -1


# Who covers flanker e: men who can see him first (they get him as their
# target), then men with nothing visible to shoot (they pre-aim). Men in a
# fight with a visible enemy are not pulled off it, nor is the M250.
func _flank_picks(sq, men: Array, e, n: int, team: int) -> Array:
	if n <= 0:
		return []
	var pool := []
	for m in men:
		if _covering(m):
			continue
		var tk = tasks.get(m.get_instance_id())
		if tk != null and tk["why"] == "flank":
			continue
		var dist: float = m.global_position.distance_to(e.global_position)
		var score: float = dist + 1.5 * absf(dist - _pref(m))
		if not _sees(m, e):
			if _busy(m):
				continue
			score += 200.0
		if team >= 0 and _team_of_man(sq, m) == team:
			score -= 60.0
		pool.append([score, m])
	pool.sort_custom(func(x, y): return x[0] < y[0])
	var out := []
	for i in mini(n, pool.size()):
		out.append(pool[i][1])
	return out


# Overwatch: men with nothing they can see (and no flank task) pre-aim at the
# most valuable ping in their sight range. Watchers spread out: each extra
# man on the same ping counts for less.
func _watch(members: Array) -> void:
	var hold: float = float(B.get("watch_hold_s", 2.0))
	var dim: float = float(B.get("diminish", 0.55))
	var watchers := {}
	for id in tasks.keys():
		if tasks[id]["why"] == "flank":
			var eid: int = tasks[id]["e"].get_instance_id()
			watchers[eid] = int(watchers.get(eid, 0)) + 1
	for m in members:
		var mid: int = m.get_instance_id()
		var tk = tasks.get(mid)
		if tk != null and tk["why"] != "watch":
			continue
		var seen: Array = _vis.get(mid, [])
		if _busy(m) or not seen.is_empty():
			if tk != null:
				tasks.erase(mid)
			continue
		var was = tk["e"] if tk != null else null
		var best = null
		var best_u := 0.0
		var r: float = _sight(m)
		for id in threat.scores.keys():
			var sc = threat.scores[id]
			var e = sc["e"]
			var tr = link.tracks.get(id)
			if tr == null:
				continue
			var d: float = m.global_position.distance_to(tr["pos"])
			if d > r:
				continue
			var u: float = float(sc["score"]) * pow(dim, int(watchers.get(id, 0))) - d / 300.0
			if is_same(was, e):
				u *= 1.2   # keep watching the same spot
			if u > best_u:
				best_u = u
				best = e
		if best == null:
			if tk != null:
				tasks.erase(mid)
			continue
		var bid: int = best.get_instance_id()
		watchers[bid] = int(watchers.get(bid, 0)) + 1
		tasks[mid] = {"m": m, "e": best, "until": _t + hold, "why": "watch"}


# Target matching for one squad (see the header). Men on a flank task who can
# see their flanker keep him; everyone else who can see an enemy is matched.
func _assign(men: Array) -> void:
	var dim: float = float(B.get("diminish", 0.55))
	var load := {}
	var pool := []
	for m in men:
		var tk = tasks.get(m.get_instance_id())
		if tk != null and tk["why"] == "flank":
			if _sees(m, tk["e"]):
				var fid: int = tk["e"].get_instance_id()
				load[fid] = int(load.get(fid, 0)) + 1
			continue
		var seen: Array = _vis.get(m.get_instance_id(), [])
		if not seen.is_empty():
			pool.append(m)
	var plan := {}
	# The M250 first: the enemy most worth suppressing that he can see.
	for m in pool:
		if _covering(m):
			var pick := _best_for(m, load, dim)
			if pick[0] != null:
				plan[m.get_instance_id()] = [m, pick[0], pick[1]]
				var gid: int = pick[0].get_instance_id()
				load[gid] = int(load.get(gid, 0)) + 1
	while true:
		var bm = null
		var be = null
		var bu := 0.0
		for m in pool:
			if plan.has(m.get_instance_id()):
				continue
			var pick := _best_for(m, load, dim)
			if pick[0] != null and float(pick[1]) > bu:
				bu = float(pick[1])
				bm = m
				be = pick[0]
		if bm == null:
			break
		plan[bm.get_instance_id()] = [bm, be, bu]
		var eid: int = be.get_instance_id()
		load[eid] = int(load.get(eid, 0)) + 1
	for id in plan.keys():
		_apply(plan[id][0], plan[id][1], float(plan[id][2]), load, dim)


# [best enemy he can see, its value] for man m given the current load.
func _best_for(m, load: Dictionary, dim: float) -> Array:
	var best = null
	var best_u := 0.0
	for e in _vis.get(m.get_instance_id(), []):
		var u := _util(m, e, int(load.get(e.get_instance_id(), 0)), dim)
		if u > best_u:
			best_u = u
			best = e
	return [best, best_u]


func _util(m, e, on_it: int, dim: float) -> float:
	var t: float = threat.score_of(e)
	if t <= 0.0:
		return 0.0
	var d: float = m.global_position.distance_to(e.global_position)
	var r: float = _sight(m)
	if d > r:
		return 0.0
	var pref: float = _pref(m)
	var x: float = (d - pref) / (pref * 0.8 + 10.0)
	var hit: float = 0.45 + 0.55 * exp(-x * x)
	var hid = e.get("concealed")
	if typeof(hid) == TYPE_BOOL and hid:
		hit *= 0.7
	var u: float = t * hit * pow(dim, on_it)
	# (v0.12) the enemy aiming at this man: he answers him first. v0.11: an
	# enemy aiming at one of ours was engaged by nobody 63-78% of the time.
	var ebr = e.get_node_or_null("Brain")
	if ebr != null and is_same(ebr.get("_target"), m):
		u *= 1.0 + float(B.get("self_defence", 0.8))
	var fwd: Vector3 = -m.global_transform.basis.z
	var to: Vector3 = e.global_position - m.global_position
	fwd.y = 0.0
	to.y = 0.0
	if fwd.length() > 0.01 and to.length() > 0.01:
		u *= 1.0 - 0.15 * fwd.angle_to(to) / PI
	if is_same(_target(m), e):
		u *= 1.0 + float(B.get("continuity", 0.35))
	return u


# Give the man his matched target, unless he is already fighting a visible
# enemy that is nearly as good, or switched too recently.
func _apply(m, e, u: float, load: Dictionary, dim: float) -> void:
	var mid: int = m.get_instance_id()
	var cur = _target(m)
	tasks[mid] = {"m": m, "e": e, "until": _t + float(B.get("hold_s", 3.0)), "why": "assign"}
	if is_same(cur, e):
		return
	if cur != null and _busy(m):
		if _t - float(_switched.get(mid, -100.0)) < float(B.get("min_switch_s", 1.5)):
			tasks[mid]["e"] = cur
			return
		# (v0.12) the men really on his current target, not just this pass's
		# plan: v0.11 had 8-11 men on one enemy while others went unanswered,
		# because the plan's load on the current target was ~1 and nobody moved
		var on_cur: int = maxi(int(load.get(cur.get_instance_id(), 1)), int(_on_now.get(cur.get_instance_id(), 1)))
		var cu: float = _util(m, cur, maxi(0, on_cur - 1), dim)
		if u < cu * float(B.get("switch_ratio", 1.3)):
			tasks[mid]["e"] = cur
			return
		switches += 1
	_switched[mid] = _t
	_adopt(m, e)


# A task gives the man the target only if he can see it; otherwise it only
# records what he should pre-aim at.
func _task(m, e, why: String, hold: float) -> void:
	tasks[m.get_instance_id()] = {"m": m, "e": e, "until": _t + hold, "why": why}
	if _sees(m, e) and not is_same(_target(m), e):
		_adopt(m, e)


# Every frame: men whose task enemy is out of sight, and who have nothing
# visible of their own to shoot, keep their rifle on the ping.
func _hold_aims(delta: float) -> void:
	for id in tasks.keys():
		var tk = tasks[id]
		var m = tk["m"]
		var e = tk["e"]
		if tk["why"] == "assign" or not _alive(m) or not _alive(e) or _busy(m):
			continue
		if tac != null and tac.firing(m):
			continue   # the tactics layer is aiming him (counter or cued fire)
		var tr = link.tracks.get(e.get_instance_id())
		if tr == null:
			continue
		var age: float = link.now - float(tr["t"])
		var vel: Vector3 = tr["vel"]
		var at: Vector3 = tr["pos"] + vel * minf(age, 1.0) + CHEST
		if m.has_method("hold_aim"):
			m.hold_aim(at, delta)
		elif not _aim_warned:
			_aim_warned = true
			api.log_warn("future_soldier: soldier.hold_aim missing; datalink pre-aim disabled.")
		if m.has_method("face") and m.velocity.length() < 0.3:
			var dir: Vector3 = at - m.global_position
			dir.y = 0.0
			if dir.length() > 0.5:
				m.face(dir.normalized(), false)


func _keep_s(why: String) -> float:
	if why == "watch":
		return float(B.get("watch_s", 3.0))
	return link.live_s() + 0.5


# Fighting a visible enemy right now.
func _busy(m) -> bool:
	var t = _target(m)
	if t == null:
		return false
	var br = m.get_node_or_null("Brain")
	if br != null and br.has_method("target_visible"):
		var v = br.target_visible()
		return typeof(v) == TYPE_BOOL and v
	return _sees(m, t)


func _adopt(m, e) -> void:
	var br = m.get_node_or_null("Brain")
	if br != null and br.has_method("_adopt_target"):
		br._adopt_target(e)
		retargets += 1


func _target(m):
	var br = m.get_node_or_null("Brain")
	if br == null:
		return null
	var t = br.get("_target")
	if typeof(t) == TYPE_OBJECT and is_instance_valid(t):
		return t
	return null


func _pref(m) -> float:
	return float(m.get_meta("fs_pref_range", 30.0))


func _covering(m) -> bool:
	return bool(m.get_meta("fs_covering", false))


func _sight(m) -> float:
	var c = m.get("cls")
	if c != null and typeof(c.get("sight_range")) == TYPE_FLOAT:
		return c.get("sight_range")
	return 90.0


func _alive(o) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	var d = o.get("dead")
	var dn = o.get("downed")
	var r = o.get("retired")
	return not ((typeof(d) == TYPE_BOOL and d) or (typeof(dn) == TYPE_BOOL and dn) or (typeof(r) == TYPE_BOOL and r))
