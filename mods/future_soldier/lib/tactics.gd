extends RefCounted
# Squad tactics layer (v0.8), built on the v0.7 fight recordings.
#
# What the recordings showed: our men stood half-crouched in the open at
# 80-115 m, pinned (suppression 0.95+) where their own brain already knew
# the cover did not cover them ("uncovered", "wrong-side"), and were shot
# down without moving; nobody went prone (the enemy did, all fight); nobody
# fired back at the men pinning them; 4 of 6 carbines never fired.
#
# Every period_s (0.25 s), for each Future Infantry man:
#   exposure   which datalink enemies have a CLEAR line of fire to him and
#              are a danger to him (aiming at him, or just fired his way).
#              A pinned man behind real cover is left alone: staying down
#              is right there.
#   prone      exposed and under fire, standing: drop prone at once (the
#              game's own "incoming fire" reaction, else a direct drop).
#   crawl      pinned in the open: crawl away from the shooters, low.
#   unpin      pinned in the open AND his shooters are countered (they are
#              suppressed, have stopped firing, or we just put a burst on
#              them): lift his suppression to unpin_to and send him to cover
#              that protects him, or crawl. This is "override the pin once we
#              counter the suppression".
#   fire plan  (v0.9) every man with a clear line to ANY live datalink
#              enemy in reach is matched to the best target by threat x hit
#              chance, pinners first (counter-suppression, M250 first),
#              fewer shooters on an enemy who already has some; aimed bursts
#              through the game's own fire_at() at a steady cadence.
#   gun kept   the M250 does not go out on rescues while enemies are live.
#   morale     despair (the game's surrender meter) builds at surrender_k.
#   casualty   when one of ours goes down: everyone who could shoot him is
#              countered for casualty_s; men bunched within crowd_m of him
#              who are not rescuing move to other cover.
#   spacing    two men closer than min_gap_m, both standing still in a
#              fight: one moves to other cover with a view of the enemy.
#   fire pos   a man who has seen nothing for blind_s while enemies are live
#              and in reach moves to cover with a view (the game's own cover
#              search, "engaging": windows, wall edges).
# Each man carries meta fs_tac (what he is doing) and fs_exp (how many
# enemies have a clear shot at him) for the probe's recorder.

const MASK := 9   # world | roof: what stops a line of fire
const CHEST := Vector3(0.0, 1.3, 0.0)
const LOW_CHEST := Vector3(0.0, 0.35, 0.0)
const RESCUE_STATES := [7, 8, 9]
const IN_COVER := 2
const PEEK := 3

var api = null
var B: Dictionary = {}
var link = null
var threat = null
var fc = null
var wall = null

var stats := {"prone": 0, "crawl": 0, "unpin": 0, "counter_bursts": 0, "fire_bursts": 0,
	"spread": 0, "fire_pos": 0, "casualties": 0, "fallback_drop": 0, "gunner_kept": 0,
	"burst_rounds": 0, "burst_misfires": 0}
var exposed_n := 0
var pinned_open_n := 0
var countering_n := 0
var planned_n := 0

var _t := 0.0
var _next := 0.0
var _exp: Dictionary = {}        # man id -> [enemies with a clear, dangerous shot at him]
var _last_hit: Dictionary = {}   # man id -> _t of his last hp loss
var _hp: Dictionary = {}         # man id -> last hp
var _cool: Dictionary = {}       # "id:what" -> _t when allowed again
var _bursts: Dictionary = {}     # man id -> {"m", "e", "left", "next", "wild", "why"}
var _pinners: Dictionary = {}    # enemy id -> {"e", "w", "until"}
var _hit_on: Dictionary = {}     # enemy id -> _t we last fired at him
var _open_since: Dictionary = {} # man id -> _t he was first pinned in the open
var _blind_since: Dictionary = {}
var _down: Dictionary = {}       # our downed man id -> {"m", "t"}
var _tags: Dictionary = {}       # man id -> [tag, until]
var _warned := {}
var _desp: Dictionary = {}     # man id -> last surrender value seen
var _stick: Dictionary = {}    # man id -> [enemy, _t until he stays on him] (v0.13)


func setup(a, balance: Dictionary, datalink, threat_model, fire_ctl, wallshot) -> void:
	api = a
	B = balance
	link = datalink
	threat = threat_model
	fc = fire_ctl
	wall = wallshot


func reset() -> void:
	_exp.clear()
	_cool.clear()
	_bursts.clear()
	_stick.clear()
	_pinners.clear()
	_hit_on.clear()
	_open_since.clear()
	_blind_since.clear()
	_down.clear()
	_tags.clear()
	_desp.clear()
	exposed_n = 0
	pinned_open_n = 0
	countering_n = 0


func firing(m) -> bool:
	return _bursts.has(m.get_instance_id())


# Live datalink enemies with a clear, dangerous line of fire to man m (last pass).
func exposed_to(m) -> Array:
	return _exp.get(m.get_instance_id(), [])


func hud() -> String:
	var parts := []
	if exposed_n > 0:
		parts.append("EXPOSED %d" % exposed_n)
	if pinned_open_n > 0:
		parts.append("PINNED OPEN %d" % pinned_open_n)
	if countering_n > 0:
		parts.append("COUNTER-FIRE %d" % countering_n)
	if planned_n > 0:
		parts.append("FIRE PLAN %d" % planned_n)
	return "  |  ".join(parts)


func tick(delta: float, members: Array) -> void:
	_t += delta
	_run_bursts(delta)
	if _t < _next or members.is_empty():
		return
	_next = _t + float(B.get("period_s", 0.25))
	var live: Array = link.live_bodies()
	var space = members[0].get_world_3d().direct_space_state
	var men := []
	for m in members:
		if _up(m):
			men.append(m)
	_note_hits(members)
	_casualties(members)   # uses last pass's exposure: who could shoot him as he fell
	_exposure(space, men, live)
	_find_pinners(men)
	countering_n = 0
	exposed_n = 0
	pinned_open_n = 0
	for m in men:
		if not (_exp.get(m.get_instance_id(), []) as Array).is_empty():
			exposed_n += 1
		_protect(m)
	planned_n = 0
	_fire_plan(space, men, live)
	_rescue_guard(men, live)
	_morale(members)
	_spacing(men, live)
	_fire_positions(space, men, live)
	for m in members:
		var id: int = m.get_instance_id()
		var tg = _tags.get(id)
		var tag := ""
		if tg != null and float(tg[1]) > _t:
			tag = str(tg[0])
		if _bursts.has(id):
			tag = str(_bursts[id]["why"])
		m.set_meta("fs_tac", tag)
		m.set_meta("fs_exp", (_exp.get(id, []) as Array).size())


# ---------------------------------------------------------------------------
# What each man faces

func _note_hits(members: Array) -> void:
	for m in members:
		var id: int = m.get_instance_id()
		var hp: float = _f(m.get("hp"))
		if _hp.has(id) and hp < float(_hp[id]) - 0.01:
			_last_hit[id] = _t
		_hp[id] = hp


func _exposure(space, men: Array, live: Array) -> void:
	_exp.clear()
	var reach: float = float(B.get("exposure_range_m", 170.0))
	var now_ms := _gnow()
	for m in men:
		var list := []
		var mp: Vector3 = m.global_position
		for e in live:
			if not _up(e):
				continue
			var ep: Vector3 = e.global_position
			if ep.distance_to(mp) > reach:
				continue
			if not _danger_to(e, m, now_ms):
				continue
			if _clear(space, e.global_position + _chest(e), mp + _chest(m)):
				list.append(e)
		_exp[m.get_instance_id()] = list


# Enemy e is a danger to man m: aiming at him, or fired in the last 2 s
# roughly his way.
func _danger_to(e, m, now_ms: int) -> bool:
	var br = e.get_node_or_null("Brain")
	if br != null and is_same(br.get("_target"), m):
		return true
	var fms = e.get("fired_ms")
	if typeof(fms) != TYPE_INT or now_ms - int(fms) > 2000:
		return false
	var fwd: Vector3 = -e.global_transform.basis.z
	var to: Vector3 = m.global_position - e.global_position
	to.y = 0.0
	fwd.y = 0.0
	if to.length() < 0.5 or fwd.length() < 0.1:
		return true
	return fwd.normalized().dot(to.normalized()) > 0.9   # within ~25 degrees


# ---------------------------------------------------------------------------
# One man looking after himself

func _protect(m) -> void:
	var id: int = m.get_instance_id()
	if _rescuing(m):
		_open_since.erase(id)
		return
	var shooters: Array = _exp.get(id, [])
	var sup: float = _f(m.get("suppression"))
	var hit_recent := _t - float(_last_hit.get(id, -100.0)) < 3.0
	if shooters.is_empty():
		_open_since.erase(id)
		return
	var pinned := sup >= float(B.get("pin_sup", 0.85)) or _b(_brain_get(m, "_pinned"))
	# 1. Under fire in the open, standing: get down now.
	if (hit_recent or sup >= 0.5) and not _lying(m) and _ready(id, "prone", float(B.get("prone_cool_s", 4.0))):
		if _drop(m, shooters):
			_tag(m, "prone", 2.0)
	if not pinned:
		_open_since.erase(id)
		return
	pinned_open_n += 1
	if not _open_since.has(id):
		_open_since[id] = _t
	if _t - float(_open_since[id]) < float(B.get("pin_open_s", 1.5)):
		return
	var at := _centroid(shooters)
	# 2. Pinned in the open with his shooters countered: lift the pin, move.
	if _countered(shooters) and _ready(id, "unpin", float(B.get("unpin_cool_s", 5.0))):
		m.set("suppression", minf(sup, float(B.get("unpin_to", 0.45))))
		stats["unpin"] += 1
		if _in_play(m):
			_tag(m, "unpin", 2.0)   # the play moves him: its rushes go when its men are not pinned
			return
		stats["unpin"] -= 1
		var br = m.get_node_or_null("Brain")
		if br != null and br.has_method("_choose_cover") and _b(br._choose_cover(false, false, true, float(B.get("unpin_cover_m", 25.0)))):
			_tag(m, "unpin-cover", 3.0)
		elif _crawl(m, at):
			_tag(m, "unpin-crawl", 3.0)
		else:
			_tag(m, "unpin", 2.0)
		stats["unpin"] += 1
		return
	# 3. Pinned in the open, not yet countered: crawl away from the fire.
	if _lying(m) and not _in_play(m) and _ready(id, "crawl", float(B.get("crawl_cool_s", 6.0))):
		if _crawl(m, at):
			_tag(m, "crawl", 3.0)


func _drop(m, shooters: Array) -> bool:
	var br = m.get_node_or_null("Brain")
	var pai = br.get("prone_ai") if br != null else null
	if typeof(pai) == TYPE_OBJECT and pai != null and pai.has_method("on_far_fire"):
		if _b(pai.on_far_fire(float(B.get("prone_hold_s", 5.0)))):
			stats["prone"] += 1
			return true
	var pr = m.get("prone")
	if typeof(pr) == TYPE_OBJECT and pr != null and pr.has_method("go_down"):
		var dir: Vector3 = _centroid(shooters) - m.global_position
		dir.y = 0.0
		if dir.length() < 0.1:
			dir = -m.global_transform.basis.z
		pr.go_down(1.0, dir.normalized())
		stats["prone"] += 1
		stats["fallback_drop"] += 1
		return true
	return false


func _crawl(m, from: Vector3) -> bool:
	var br = m.get_node_or_null("Brain")
	var pai = br.get("prone_ai") if br != null else null
	if typeof(pai) == TYPE_OBJECT and pai != null and pai.has_method("crawl_away"):
		if _b(pai.crawl_away(from)):
			stats["crawl"] += 1
			return true
	return false


# Every enemy with a shot at him is suppressed, quiet, or under our fire.
func _countered(shooters: Array) -> bool:
	var now_ms := _gnow()
	var ok_sup: float = float(B.get("countered_sup", 0.45))
	for e in shooters:
		if _f(e.get("suppression")) >= ok_sup:
			continue
		var fms = e.get("fired_ms")
		if typeof(fms) == TYPE_INT and now_ms - int(fms) > 2500:
			continue
		if _t - float(_hit_on.get(e.get_instance_id(), -100.0)) < 2.0:
			continue
		return false
	return true


# ---------------------------------------------------------------------------
# The squad looking after its men

func _casualties(members: Array) -> void:
	for m in members:
		var id: int = m.get_instance_id()
		var down := _b(m.get("downed")) and not _b(m.get("dead"))
		if down and not _down.has(id):
			_down[id] = {"m": m, "t": _t}
			stats["casualties"] += 1
			# whoever could shoot him when he fell is countered for casualty_s
			for e in _exp.get(id, []):
				_pin(e, 2.0, float(B.get("casualty_s", 15.0)))
		elif not down and _down.has(id):
			_down.erase(id)
	for id in _down.keys():
		if _t - float(_down[id]["t"]) > float(B.get("casualty_s", 15.0)):
			_down.erase(id)


func _find_pinners(men: Array) -> void:
	for eid in _pinners.keys():
		var p = _pinners[eid]
		if float(p["until"]) < _t or not _up(p["e"]) or not link.is_live(p["e"]):
			_pinners.erase(eid)
	var keep: float = float(B.get("pinner_keep_s", 4.0))
	for m in men:
		var id: int = m.get_instance_id()
		var shooters: Array = _exp.get(id, [])
		if shooters.is_empty():
			continue
		var sup: float = _f(m.get("suppression"))
		var hit := _t - float(_last_hit.get(id, -100.0)) < 4.0
		var k := 0.0
		if _rescuing(m):
			k = 2.0
		elif hit or sup >= 0.5:
			k = 1.0 + sup
		if k <= 0.0:
			continue
		for e in shooters:
			_pin(e, k, keep)


func _pin(e, k: float, keep: float) -> void:
	if e == null or not is_instance_valid(e):
		return
	var eid: int = e.get_instance_id()
	var w: float = maxf(0.1, threat.score_of(e)) * k
	var p = _pinners.get(eid)
	if p == null:
		_pinners[eid] = {"e": e, "w": w, "until": _t + keep}
	else:
		p["w"] = maxf(float(p["w"]), w)
		p["until"] = maxf(float(p["until"]), _t + keep)


# The squad's fire plan (v0.9). The v0.8 recording: 157 rounds from 16 men
# against 2,442 from the enemy, while our men hit about 7x more often per
# round. Men sat in cover (60% of their time) firing once every 12 s, and
# only shot at what their own brain had picked. Now every man with a clear
# line from where he is to ANY live datalink enemy within reach takes part:
# each pass the best man-enemy pairs are matched by
#   threat x hit chance (distance vs his reach, prone targets harder)
#   x pin_k if that enemy is pinning or hitting one of ours
# with fewer shooters on an enemy who already has some (max_per, or
# counter_shooters for pinners), and fired as aimed bursts through the
# game's own fire_at (real rounds). A man whose brain is already shooting
# at what it sees is left to it. Low on ammo (spare mags <= low_mags): only
# at enemies pinning our men.
func _fire_plan(space, men: Array, live: Array) -> void:
	if live.is_empty() or not bool(B.get("fire_plan", true)):
		return
	var cands := []
	var now_ms := _gnow()
	var reach_k: float = float(B.get("reach_k", 1.15))
	for m in men:
		var id: int = m.get_instance_id()
		if _bursts.has(id) or not _can_shoot(m):
			continue
		var covering: bool = bool(m.get_meta("fs_covering", false))
		var sup: float = _f(m.get("suppression"))
		if sup >= (float(B.get("gunner_max_sup", 0.92)) if covering else float(B.get("max_sup", 0.8))):
			continue
		var br = m.get_node_or_null("Brain")
		var fms = m.get("fired_ms")
		if br != null and _b(br.target_visible()) and typeof(fms) == TYPE_INT and now_ms - int(fms) < 1500:
			continue   # his own brain is shooting at what it sees
		var mags = m.get("spare_mags")
		var low: bool = typeof(mags) == TYPE_INT and int(mags) <= int(B.get("low_mags", 1))
		var reach: float = _f(_cls_get(m, "sight_range")) * reach_k
		var eye: Vector3 = m.global_position + _chest(m)
		var own = br.get("_target") if br != null else null
		for e in live:
			if not _up(e):
				continue
			var d: float = m.global_position.distance_to(e.global_position)
			if d > reach:
				continue
			var pin = _pinners.get(e.get_instance_id())
			if low and pin == null:
				continue
			if not _clear(space, eye, e.global_position + _chest(e)):
				continue
			var hit: float = clampf(1.0 - d / reach, 0.15, 1.0)
			if _lying(e):
				hit *= 0.6
			var u: float = maxf(0.1, threat.score_of(e)) * hit
			if pin != null:
				u *= float(B.get("pin_k", 2.5))
			if covering:
				u *= 1.2   # the M250 takes the big targets first
			# (v0.12) stay on his own target: a burst at someone else swings his
			# rifle off it and back, costing both aims
			if is_same(own, e):
				u *= float(B.get("own_target_k", 1.5))
			# (v0.13) he keeps the enemy he was put on for stick_s: the fight
			# recordings showed 13 target switches a minute per man, 3x the
			# enemy's, each one a swing of the rifle and a fresh aim
			var st = _stick.get(id)
			if st != null and _t < float(st[1]) and is_instance_valid(st[0]):
				if is_same(st[0], e):
					u *= float(B.get("stick_k", 3.0))
				elif pin == null:
					continue
			var ebr = e.get_node_or_null("Brain")
			if ebr != null and is_same(ebr.get("_target"), m):
				u *= float(B.get("self_defence_k", 1.8))
			cands.append([u, m, e, pin != null])
	cands.sort_custom(func(a, b): return a[0] > b[0])
	var on := {}
	for id in _bursts.keys():
		var be = _bursts[id]["e"]
		if is_instance_valid(be):
			on[be.get_instance_id()] = int(on.get(be.get_instance_id(), 0)) + 1
	var used := {}
	var max_per: int = int(B.get("max_per", 3))
	var counter_n: int = int(B.get("counter_shooters", 4))
	for c in cands:
		var m = c[1]
		var e = c[2]
		var mid: int = m.get_instance_id()
		if used.has(mid):
			continue
		var eid: int = e.get_instance_id()
		var n: int = int(on.get(eid, 0))
		if n >= (counter_n if c[3] else max_per):
			continue
		var why := "counter" if c[3] else "fire"
		var wild: float = float(B.get("counter_wild", 0.8)) if c[3] else _aim_wild(m)
		if _start_burst(m, e, wild, why):
			_align(m, e)
			var st = _stick.get(mid)
			if st == null or not is_same(st[0], e) or _t >= float(st[1]):
				_stick[mid] = [e, _t + float(B.get("stick_s", 4.0))]
			used[mid] = true
			on[eid] = n + 1
			if c[3]:
				countering_n += 1
			else:
				planned_n += 1


# The fire plan put him on e: if his brain's own target is out of sight, give
# him e as his target too, so after the burst he keeps fighting e instead of
# swinging back to an enemy he cannot see (v0.11: brain targets were out of
# sight 56-68% of the time).
func _align(m, e) -> void:
	var br = m.get_node_or_null("Brain")
	if br == null or not br.has_method("_adopt_target"):
		return
	var own = br.get("_target")
	if is_same(own, e):
		return
	if own != null and br.has_method("target_visible") and _b(br.target_visible()):
		return
	br._adopt_target(e)
	stats["aligned"] = int(stats.get("aligned", 0)) + 1


# The man's squad is running one of the game's assault plays.
func _in_play(m) -> bool:
	var br = m.get_node_or_null("Brain")
	var sq = br.get("squad") if br != null else null
	if typeof(sq) != TYPE_OBJECT or sq == null or not is_instance_valid(sq):
		return false
	var a = sq.get("assault")
	return typeof(a) == TYPE_OBJECT and a != null and a.has_method("active") and _b(a.active())


func _aim_wild(m) -> float:
	var w: Dictionary = B.get("aim_wild", {})
	return float(w.get(str(m.get_meta("fs_weapon", "")), 0.35))


# Keep the M250 on the gun: while enemies are live, the squad's machine
# gunner does not go out on a rescue (the squad hands it to someone else).
# Win the firefight first.
func _rescue_guard(men: Array, live: Array) -> void:
	if live.is_empty() or not bool(B.get("gunner_no_rescue", true)):
		return
	for m in men:
		if not bool(m.get_meta("fs_covering", false)) or not _rescuing(m):
			continue
		var br = m.get_node_or_null("Brain")
		var sq = br.get("squad") if br != null else null
		if typeof(sq) != TYPE_OBJECT or sq == null or not sq.has_method("my_casualty") or not sq.has_method("end_rescue"):
			continue
		if not _ready(m.get_instance_id(), "rescue_guard", 6.0):
			continue
		var c = sq.my_casualty(br)
		if c == null:
			continue
		sq.end_rescue(c)
		stats["gunner_kept"] += 1
		_tag(m, "gun-kept", 3.0)


# Training, cohesion and armour: despair (the game's surrender meter)
# builds at resilience_k of the stock rate.
func _morale(members: Array) -> void:
	var k: float = float(B.get("surrender_k", 0.5))
	for m in members:
		var v = m.get("surrender")
		if typeof(v) != TYPE_FLOAT:
			continue
		var id: int = m.get_instance_id()
		var was = _desp.get(id)
		if was != null and float(v) > float(was):
			var cut: float = float(was) + (float(v) - float(was)) * k
			m.set("surrender", cut)
			v = cut
		_desp[id] = v


func _spacing(men: Array, live: Array) -> void:
	if live.is_empty():
		return
	var gap: float = float(B.get("min_gap_m", 3.5))
	var crowd: float = float(B.get("crowd_m", 4.0))
	for i in men.size():
		var a = men[i]
		if _rescuing(a) or a.velocity.length() > 0.3:
			continue
		for j in range(i + 1, men.size()):
			var b = men[j]
			if _rescuing(b) or b.velocity.length() > 0.3:
				continue
			if a.global_position.distance_to(b.global_position) < gap:
				if _move_cover(b, "spread", float(B.get("spread_within_m", 14.0))):
					stats["spread"] += 1
				break
	# bunching on a casualty: only rescuers stay
	for id in _down.keys():
		var c = _down[id]["m"]
		if not is_instance_valid(c):
			continue
		for m in men:
			if _rescuing(m) or m.global_position.distance_to(c.global_position) > crowd:
				continue
			if _move_cover(m, "spread", float(B.get("spread_within_m", 14.0))):
				stats["spread"] += 1


func _fire_positions(space, men: Array, live: Array) -> void:
	if live.is_empty():
		return
	var blind_s: float = float(B.get("blind_s", 4.0))
	for m in men:
		var id: int = m.get_instance_id()
		var br = m.get_node_or_null("Brain")
		if br == null:
			continue
		if _b(br.target_visible()) or _bursts.has(id) or _rescuing(m) or not (_exp.get(id, []) as Array).is_empty():
			_blind_since.erase(id)
			continue
		if _f(m.get("suppression")) >= 0.5:
			continue
		if not _blind_since.has(id):
			_blind_since[id] = _t
			continue
		if _t - float(_blind_since[id]) < blind_s:
			continue
		var reach: float = _f(_cls_get(m, "sight_range")) * 1.2
		var any_near := false
		var any_view := false
		for e in live:
			if m.global_position.distance_to(e.global_position) > reach:
				continue
			any_near = true
			if _clear(space, m.global_position + _chest(m), e.global_position + _chest(e)):
				any_view = true
				break
		if any_near and not any_view:
			if _move_cover(m, "fire-pos", float(B.get("fire_pos_within_m", 20.0))):
				stats["fire_pos"] += 1
				_blind_since[id] = _t


func _move_cover(m, why: String, within: float) -> bool:
	var id: int = m.get_instance_id()
	if m.has_meta("fs_post"):
		return false   # on an overwatch / standoff / garrison post (lib/posture.gd)
	if _in_play(m):
		return false   # the game's assault play places its men (base, lanes, rushes)
	if not _ready(id, "move", float(B.get("move_cool_s", 10.0))):
		return false
	var br = m.get_node_or_null("Brain")
	if br == null or not br.has_method("_choose_cover"):
		return false
	_cool["%d:move" % id] = _t + float(B.get("move_cool_s", 10.0))
	if _b(br._choose_cover(true, false, true, within)):
		_tag(m, why, 3.0)
		return true
	return false


# ---------------------------------------------------------------------------
# Bursts (real rounds through the game's fire_at)

func _start_burst(m, e, wild: float, why: String) -> bool:
	var id: int = m.get_instance_id()
	if _bursts.has(id):
		return false
	if wall != null and wall._bursts.has(id):
		return false
	var lo := 3
	var hi := 5
	var c = m.get("cls")
	if c != null:
		lo = int(c.get("burst_lo"))
		hi = maxi(lo, int(c.get("burst_hi")))
	var rounds := randi_range(lo, hi)
	if _in_cover(m):
		# (v0.13) from cover, fewer and longer bursts: every burst is a peek
		# out and a duck back (8.5 peeks a minute per man vs the enemy's 0.4)
		rounds = int(ceil(rounds * float(B.get("cover_burst_k", 1.5))))
	_bursts[id] = {"m": m, "e": e, "left": rounds, "next": _t + float(B.get("reaction_s", 0.2)), "wild": wild, "why": why}
	if why == "counter":
		stats["counter_bursts"] += 1
	else:
		stats["fire_bursts"] += 1
	return true


func _run_bursts(delta: float) -> void:
	for id in _bursts.keys():
		var b: Dictionary = _bursts[id]
		var m = b["m"]
		var e = b["e"]
		# (v0.13) the burst goes on while the target was seen within
		# burst_grace_s: an enemy ducking for a moment is still there, and
		# ending on the first lost frame cut 55% of bursts to one round
		if not is_instance_valid(m) or not _up(m) or not is_instance_valid(e) or not _up(e) or link.age(e) > float(B.get("burst_grace_s", 1.5)) or not _can_shoot(m):
			_bursts.erase(id)
			continue
		var at: Vector3 = e.global_position + _chest(e)
		if m.has_method("hold_aim"):
			m.hold_aim(at, delta)
		if _t < float(b["next"]):
			continue
		if not _fire(m, at, float(b["wild"])):
			stats["burst_misfires"] += 1
			_end_burst(id)
			continue
		stats["burst_rounds"] += 1
		_hit_on[e.get_instance_id()] = _t
		b["left"] = int(b["left"]) - 1
		b["next"] = _t + _interval(m)
		if int(b["left"]) <= 0:
			_end_burst(id)


func _end_burst(id: int) -> void:
	var b = _bursts.get(id)
	_bursts.erase(id)
	var cad := 0.8
	if b != null and is_instance_valid(b["m"]):
		var c: Dictionary = B.get("cadence_s", {})
		cad = float(c.get(str(b["m"].get_meta("fs_weapon", "")), 0.8))
		if _in_cover(b["m"]):
			cad *= float(B.get("cover_cadence_k", 1.8))
	_cool["%d:burst" % id] = _t + cad * randf_range(0.8, 1.25)


func _fire(m, at: Vector3, wild: float) -> bool:
	if not m.has_method("fire_at") or (m.has_method("can_fire") and not _b(m.can_fire())):
		return false
	var ammo0 = m.get("ammo")
	var ms0 = m.get("fired_ms")
	m.fire_at(at, wild, m.global_position.distance_to(at) + 5.0)
	return _differs(m.get("ammo"), ammo0) or _differs(m.get("fired_ms"), ms0)


func _in_cover(m) -> bool:
	var br = m.get_node_or_null("Brain")
	var st = br.get("state") if br != null else null
	return typeof(st) == TYPE_INT and (int(st) == IN_COVER or int(st) == PEEK)


func _differs(a, b) -> bool:
	return typeof(a) != typeof(b) or a != b


func _interval(m) -> float:
	var v = _cls_get(m, "fire_interval")
	return maxf(0.05, float(v)) if typeof(v) == TYPE_FLOAT else 0.115


# ---------------------------------------------------------------------------
# Helpers

func _can_shoot(m) -> bool:
	if not _up(m) or _rescuing(m):
		return false
	if float(_cool.get("%d:burst" % m.get_instance_id(), -1.0)) > _t:
		return false
	for k in ["reloading", "throwing", "firing_rpg", "being_dragged"]:
		if _b(m.get(k)):
			return false
	var hull = m.get("hull_body")
	if typeof(hull) == TYPE_OBJECT and hull != null:
		return false
	if m.velocity.length() > float(B.get("max_fire_speed", 1.6)):
		return false
	var ammo = m.get("ammo")
	return typeof(ammo) != TYPE_INT or int(ammo) > 0


func _ready(id: int, what: String, cool: float) -> bool:
	var key := "%d:%s" % [id, what]
	if float(_cool.get(key, -1.0)) > _t:
		return false
	if cool > 0.0:
		_cool[key] = _t + cool
	return true


func _tag(m, tag: String, secs: float) -> void:
	_tags[m.get_instance_id()] = [tag, _t + secs]


func _clear(space, from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, MASK)
	return space.intersect_ray(q).is_empty()


func _chest(b) -> Vector3:
	return LOW_CHEST if _lying(b) else CHEST


func _centroid(list: Array) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for e in list:
		if is_instance_valid(e):
			c += e.global_position
			n += 1
	return c / float(n) if n > 0 else c


func _lying(b) -> bool:
	var pr = b.get("prone")
	if typeof(pr) == TYPE_OBJECT and pr != null and pr.has_method("lying"):
		return _b(pr.lying())
	return false


func _rescuing(m) -> bool:
	var st = _brain_get(m, "state")
	return typeof(st) == TYPE_INT and RESCUE_STATES.has(int(st))


func _brain_get(m, k: String):
	var br = m.get_node_or_null("Brain")
	return br.get(k) if br != null else null


func _cls_get(m, k: String):
	var c = m.get("cls")
	return c.get(k) if c != null and typeof(c) == TYPE_OBJECT else null


func _up(o) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	return not (_b(o.get("dead")) or _b(o.get("downed")) or _b(o.get("retired")))


func _b(v) -> bool:
	return typeof(v) == TYPE_BOOL and v


func _f(v) -> float:
	if typeof(v) == TYPE_FLOAT:
		return v
	if typeof(v) == TYPE_INT:
		return float(v)
	return 0.0


# The game's own millisecond clock (fired_ms, _heard_at), learned by main.gd.
func _gnow() -> int:
	return Time.get_ticks_msec() + int(Engine.get_meta("fs_gclock_off", 0))
