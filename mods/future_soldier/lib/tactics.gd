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
#   counter    the enemies pinning or hitting our men (and anyone shooting
#              at a casualty or his rescuer) get counter-suppression from up
#              to counter_shooters men with a clear line of fire, M250 first:
#              real rounds through the game's fire_at().
#   cued       a man with nothing visible to shoot but a clear line of fire
#              to a live datalink ping within his weapon's reach fires aimed
#              bursts at it (the datalink hands the target to his optic).
#   fire first a man who sees his target beyond ff_min_m while standing in
#              the open uses the game's own fire-first drill: shoot, then
#              go prone (the brain does both).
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

var stats := {"prone": 0, "crawl": 0, "unpin": 0, "fire_first": 0, "counter_bursts": 0, "cued_bursts": 0,
	"spread": 0, "fire_pos": 0, "casualties": 0, "fallback_drop": 0}
var exposed_n := 0
var pinned_open_n := 0
var countering_n := 0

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
	_pinners.clear()
	_hit_on.clear()
	_open_since.clear()
	_blind_since.clear()
	_down.clear()
	_tags.clear()
	exposed_n = 0
	pinned_open_n = 0
	countering_n = 0


func firing(m) -> bool:
	return _bursts.has(m.get_instance_id())


func hud() -> String:
	var parts := []
	if exposed_n > 0:
		parts.append("EXPOSED %d" % exposed_n)
	if pinned_open_n > 0:
		parts.append("PINNED OPEN %d" % pinned_open_n)
	if countering_n > 0:
		parts.append("COUNTER-FIRE %d" % countering_n)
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
	_counter(space, men)
	for m in men:
		_fire_first(m)
		_cued(space, m, live)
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
	var now_ms := Time.get_ticks_msec()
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
	if _lying(m) and _ready(id, "crawl", float(B.get("crawl_cool_s", 6.0))):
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
	var now_ms := Time.get_ticks_msec()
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


func _counter(space, men: Array) -> void:
	if _pinners.is_empty():
		return
	var order := []
	for eid in _pinners.keys():
		order.append([float(_pinners[eid]["w"]), _pinners[eid]["e"]])
	order.sort_custom(func(a, b): return a[0] > b[0])
	var used := {}
	for id in _bursts.keys():
		used[id] = true
	var per: int = int(B.get("counter_shooters", 3))
	for pair in order:
		var e = pair[1]
		var have := 0
		for id in _bursts.keys():
			if is_same(_bursts[id]["e"], e):
				have += 1
		# men whose own brain is already on him and sees him count too
		var cands := []
		for m in men:
			var mid: int = m.get_instance_id()
			var br = m.get_node_or_null("Brain")
			if br != null and is_same(br.get("_target"), e) and _b(br.target_visible()):
				have += 1
				used[mid] = true
				continue
			if used.has(mid) or not _can_shoot(m):
				continue
			if _f(m.get("suppression")) >= 0.7:
				continue
			var own = br.get("_target") if br != null else null
			if typeof(own) == TYPE_OBJECT and own != null and is_instance_valid(own) and _b(br.target_visible()):
				if threat.score_of(own) >= float(pair[0]):
					continue   # busy with something at least as dangerous
			var d: float = m.global_position.distance_to(e.global_position)
			var score := d
			if m.get_meta("fs_covering", false):
				score -= 1000.0   # the M250 first
			cands.append([score, m])
		cands.sort_custom(func(a, b): return a[0] < b[0])
		for c in cands:
			if have >= per:
				break
			var m = c[1]
			if not _clear(space, m.global_position + _chest(m), e.global_position + _chest(e)):
				continue
			if _start_burst(m, e, float(B.get("counter_wild", 0.8)), "counter"):
				used[m.get_instance_id()] = true
				have += 1
				countering_n += 1


func _cued(space, m, live: Array) -> void:
	if not bool(B.get("cued_fire", true)):
		return
	var id: int = m.get_instance_id()
	if _bursts.has(id) or not _ready(id, "cued", 0.0) or not _can_shoot(m):
		return
	if _f(m.get("suppression")) >= 0.6:
		return
	var br = m.get_node_or_null("Brain")
	if br == null or _b(br.target_visible()):
		return
	var tk = fc.tasks.get(id)
	var cand := []
	if tk != null and is_instance_valid(tk["e"]):
		cand.append(tk["e"])
	for e in live:
		if not cand.has(e):
			cand.append(e)
	var reach: float = _f(_cls_get(m, "sight_range")) * float(B.get("cued_reach_k", 1.15))
	for e in cand:
		if not _up(e) or not link.is_live(e):
			continue
		if m.global_position.distance_to(e.global_position) > reach:
			continue
		if not _clear(space, m.global_position + _chest(m), e.global_position + _chest(e)):
			continue
		if _start_burst(m, e, float(B.get("cued_wild", 0.45)), "cued"):
			_cool["%d:cued" % id] = _t + randf_range(1.2, 2.2)
		return


func _fire_first(m) -> void:
	var br = m.get_node_or_null("Brain")
	if br == null or not br.has_method("fire_first_at") or _lying(m):
		return
	var id: int = m.get_instance_id()
	if not _ready(id, "ff", 0.0):
		return
	var e = br.get("_target")
	if typeof(e) != TYPE_OBJECT or e == null or not is_instance_valid(e) or not _b(br.target_visible()):
		return
	if m.global_position.distance_to(e.global_position) < float(B.get("ff_min_m", 40.0)):
		return
	if br.has_method("_fire_first_live") and _b(br._fire_first_live()):
		return
	var st := int(_f(br.get("state")))
	var why := str(br.get("_why"))
	var open := not (_exp.get(id, []) as Array).is_empty() or why == "uncovered" or why == "wrong-side" or (st != IN_COVER and st != PEEK)
	if not open:
		return
	br.fire_first_at(e.global_position + CHEST)
	_cool["%d:ff" % id] = _t + float(B.get("ff_cool_s", 8.0))
	stats["fire_first"] += 1
	_tag(m, "fire-first", 2.5)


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
	_bursts[id] = {"m": m, "e": e, "left": randi_range(lo, hi), "next": _t + float(B.get("reaction_s", 0.2)), "wild": wild, "why": why}
	if why == "counter":
		stats["counter_bursts"] += 1
	else:
		stats["cued_bursts"] += 1
	return true


func _run_bursts(delta: float) -> void:
	for id in _bursts.keys():
		var b: Dictionary = _bursts[id]
		var m = b["m"]
		var e = b["e"]
		if not is_instance_valid(m) or not _up(m) or not is_instance_valid(e) or not _up(e) or not link.is_live(e) or not _can_shoot(m):
			_bursts.erase(id)
			continue
		var at: Vector3 = e.global_position + _chest(e)
		if m.has_method("hold_aim"):
			m.hold_aim(at, delta)
		if _t < float(b["next"]):
			continue
		if not _fire(m, at, float(b["wild"])):
			_end_burst(id)
			continue
		_hit_on[e.get_instance_id()] = _t
		b["left"] = int(b["left"]) - 1
		b["next"] = _t + _interval(m)
		if int(b["left"]) <= 0:
			_end_burst(id)


func _end_burst(id: int) -> void:
	_bursts.erase(id)
	_cool["%d:burst" % id] = _t + randf_range(0.5, 1.1)


func _fire(m, at: Vector3, wild: float) -> bool:
	if not m.has_method("fire_at") or (m.has_method("can_fire") and not _b(m.can_fire())):
		return false
	var ammo0 = m.get("ammo")
	var ms0 = m.get("fired_ms")
	m.fire_at(at, wild, m.global_position.distance_to(at) + 5.0)
	return _differs(m.get("ammo"), ammo0) or _differs(m.get("fired_ms"), ms0)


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
