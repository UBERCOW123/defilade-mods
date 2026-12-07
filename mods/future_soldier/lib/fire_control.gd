extends RefCounted
# Datalink fire control, per Future Soldier squad, every period_s:
#
# 1. Front: the squad's main threat axis (where its men are already shooting,
#    else the nearest tracks).
# 2. Flank watch: a tracked enemy more than flank_angle_deg off that axis,
#    within flank_range_m, that is closing in (or already inside
#    flank_close_m) is a flanker. The datalink sees it even when no FS man
#    does (drone, other men). Up to flank_shooters men (not the LMG, which
#    keeps the front pinned) are tasked onto each flanker for flank_hold_s,
#    preferring men who can see it.
# 3. Spread fire: no more than max_per_target men on one enemy; extras move
#    to the least-engaged enemy they can see, held for hold_s.
#
# Weapon preferences (balance.json weapons.*.pref_range_m, set on each man by
# boost.gd as metadata) break ties: M8 carbines take the close flankers and
# close targets, M7s the far ones. The M250 (covering_fire) is never moved:
# it keeps suppressing the main front.
#
# Tasks are put on the brain with _adopt_target() and re-asserted while held,
# because the brain's own target picking may pull a man back.

const MASK := 9

var api = null
var B: Dictionary = {}
var link = null

var tasks: Dictionary = {}      # member id -> {"m", "e", "until", "why"}
var flankers: Dictionary = {}   # enemy id -> {"e", "side", "dist"}
var alerts := 0
var retargets := 0

var _t := 0.0
var _next := 0.0
var _announced: Dictionary = {}  # enemy id -> true
var _prev_flank: Dictionary = {}  # last pass's flankers, kept out of the front axis
var _last_toast := -100.0


func setup(a, balance: Dictionary, datalink) -> void:
	api = a
	B = balance
	link = datalink


func reset() -> void:
	tasks.clear()
	flankers.clear()


func target_for(m):
	var tk = tasks.get(m.get_instance_id())
	if tk == null or float(tk["until"]) < _t or not _alive(tk["e"]):
		return null
	return tk["e"]


# [[shooter, enemy], ...] for the overlay's tasking lines (flank tasks only).
func flank_lines() -> Array:
	var out := []
	for id in tasks.keys():
		var tk = tasks[id]
		if tk["why"] == "flank" and float(tk["until"]) >= _t and _alive(tk["m"]) and _alive(tk["e"]):
			out.append([tk["m"], tk["e"]])
	return out


func tick(delta: float, fs_squads: Array, members: Array) -> void:
	_t += delta
	if _t < _next:
		return
	_next = _t + float(B.get("period_s", 0.5))
	if members.is_empty():
		reset()
		return
	for id in tasks.keys():
		var tk = tasks[id]
		if float(tk["until"]) < _t or not _alive(tk["m"]) or not _alive(tk["e"]) or not link.is_live(tk["e"]):
			tasks.erase(id)
	_prev_flank = flankers.duplicate()
	flankers.clear()
	var space = members[0].get_world_3d().direct_space_state
	for sq in fs_squads:
		var men := []
		for m in members:
			var br = m.get_node_or_null("Brain")
			if br != null and is_same(br.get("squad"), sq):
				men.append(m)
		if not men.is_empty():
			_squad_pass(space, men)
	_reassert()


# ---------------------------------------------------------------------------

func _squad_pass(space, men: Array) -> void:
	var c := Vector3.ZERO
	for m in men:
		c += m.global_position
	c /= float(men.size())

	# Only live pings (seen in the last second) can start or hold a task.
	var enemies := []
	for e in link.live_bodies():
		if _alive(e):
			enemies.append(e)
	if enemies.is_empty():
		return

	# Who can see whom (one ray per man/enemy pair in sight range).
	var vis := {}
	for m in men:
		var eye: Vector3 = m.chest_position() + Vector3(0.0, 0.35, 0.0)
		var r: float = _sight(m)
		var seen := []
		for e in enemies:
			var to: Vector3 = e.chest_position()
			if eye.distance_to(to) > r:
				continue
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, to, MASK)).is_empty():
				seen.append(e)
		vis[m.get_instance_id()] = seen

	var front := _front(men, enemies, c)
	if front == Vector3.ZERO:
		return
	_flank_watch(men, enemies, vis, c, front)
	_spread(men, vis)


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


func _flank_watch(men: Array, enemies: Array, vis: Dictionary, c: Vector3, front: Vector3) -> void:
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
		cands.append([d, e, side])
	if cands.is_empty():
		return
	cands.sort_custom(func(x, y): return x[0] < y[0])
	var need_each: int = int(B.get("flank_shooters", 2))
	var hold: float = float(B.get("flank_hold_s", 5.0))
	for i in mini(int(B.get("max_flankers", 2)), cands.size()):
		var d: float = cands[i][0]
		var e = cands[i][1]
		var eid: int = e.get_instance_id()
		flankers[eid] = {"e": e, "side": cands[i][2], "dist": d}
		var have := 0
		for id in tasks.keys():
			if is_same(tasks[id]["e"], e) and tasks[id]["why"] == "flank":
				have += 1
		var picks := _flank_picks(men, vis, e, need_each - have)
		for m in picks:
			_task(m, e, "flank", hold)
		if not _announced.has(eid):
			_announced[eid] = true
			alerts += 1
			if _t - _last_toast > 4.0:
				_last_toast = _t
				api.notify("Datalink: flank %s, %d m. %d men refocus." % [cands[i][2], int(d), picks.size() + have], "warn", 2.5)


func _flank_picks(men: Array, vis: Dictionary, e, n: int) -> Array:
	if n <= 0:
		return []
	var pool := []
	for m in men:
		var tk = tasks.get(m.get_instance_id())
		if tk != null and tk["why"] == "flank":
			continue
		var seen_list: Array = vis.get(m.get_instance_id(), [])
		var sees := seen_list.has(e)
		# score: can see it first, covering gunner last, then fit to his
		# preferred range, then distance
		var dist: float = m.global_position.distance_to(e.global_position)
		var score: float = dist + 2.0 * absf(dist - _pref(m))
		if not sees:
			score += 1000.0
		if _covering(m):
			score += 5000.0
		pool.append([score, m])
	pool.sort_custom(func(x, y): return x[0] < y[0])
	var out := []
	for i in mini(n, pool.size()):
		out.append(pool[i][1])
	return out


func _spread(men: Array, vis: Dictionary) -> void:
	var cap: int = maxi(1, int(B.get("max_per_target", 2)))
	var hold: float = float(B.get("hold_s", 3.0))
	var count := {}
	for m in men:
		var tg = _effective_target(m)
		if tg != null:
			var id: int = tg.get_instance_id()
			count[id] = int(count.get(id, 0)) + 1
	for m in men:
		if _covering(m):
			continue
		var tk = tasks.get(m.get_instance_id())
		if tk != null and tk["why"] == "flank":
			continue
		var tg = _effective_target(m)
		if tg == null or int(count.get(tg.get_instance_id(), 0)) <= cap:
			continue
		var best = null
		var best_score := INF
		for e in vis.get(m.get_instance_id(), []):
			if is_same(e, tg):
				continue
			var n: int = int(count.get(e.get_instance_id(), 0))
			if n >= cap:
				continue
			var score: float = n * 1000.0 + absf(m.global_position.distance_to(e.global_position) - _pref(m))
			if score < best_score:
				best_score = score
				best = e
		if best != null:
			count[tg.get_instance_id()] = int(count[tg.get_instance_id()]) - 1
			count[best.get_instance_id()] = int(count.get(best.get_instance_id(), 0)) + 1
			_task(m, best, "spread", hold)


func _task(m, e, why: String, hold: float) -> void:
	tasks[m.get_instance_id()] = {"m": m, "e": e, "until": _t + hold, "why": why}
	_adopt(m, e)


func _reassert() -> void:
	for id in tasks.keys():
		var tk = tasks[id]
		if not is_same(_target(tk["m"]), tk["e"]):
			_adopt(tk["m"], tk["e"])


func _adopt(m, e) -> void:
	var br = m.get_node_or_null("Brain")
	if br != null and br.has_method("_adopt_target"):
		br._adopt_target(e)
		retargets += 1


func _effective_target(m):
	var t = target_for(m)
	return t if t != null else _target(m)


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
	var r = o.get("retired")
	return not ((typeof(d) == TYPE_BOOL and d) or (typeof(r) == TYPE_BOOL and r))
