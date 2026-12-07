extends RefCounted
# Strike drones for the Future Infantry drone operator (v0.12).
#
# What the probe showed (fight_2026-12-07T21-38-08): the game's drone
# operator (soldier kind 6) does not fly a scout drone. He flies the game's
# FPV drones (res://scripts/weapons/fpv_drone.gd), one after another with no
# limit, at enemy INFANTRY (each drone's `ordered` / `_target` was a man),
# and sits out of the fight while one is up. A scout drone only reaches the
# datalink from a recon team on the field.
#
# This layer turns his FPV drones into the squad's anti-vehicle reach:
#   three per operator: carry_n strike drones (balance strike.carry_n), no
#            resupply; each committed launch spends one
#   vehicles only: the target must be an enemy vehicle or helicopter that is
#            on the datalink's vehicle tracks ("spotted on Eagle Eye"),
#            seen within track_fresh_s, within reach_m of the operator.
#            A vehicle the datalink can't see is out of reach.
#   from cover: the operator must be behind cover: in a cover post, under a
#            roof, or with solid ground/wall within cover_close_m of him on
#            the line to the target; and no tracked enemy (man or the target
#            vehicle) may have a clear line to him.
#   heat homing: once launched the drone keeps steering onto the vehicle's
#            current position (seeker), even when the datalink loses it. If
#            the vehicle dies first, it switches to the nearest other spotted
#            vehicle within seeker_m, else it is scrubbed.
#   choice: a vehicle the player picks with the game's own drone order is
#            honoured if it passes the rules. Otherwise, in Auto, the
#            operator picks the vehicle that matters most (lib: _score):
#            helicopters and armour over trucks, armed over unarmed, close to
#            our men over far; unarmed vehicles are never auto-picked, and no
#            second drone goes at a vehicle that already has one coming.
#   anything else the game launches (at infantry, at an unspotted vehicle,
#            out of cover, out of drones) is scrubbed on the frame it
#            appears, before it leaves the ground: it costs no drone.
#
# Each scrub and strike is counted in stats (after-action report, probe).

const MASK_LOS := 9            # world | roof
const COVER_STATES := [2, 3]   # soldier_brain IN_COVER, PEEK (see tactics.gd)
const FPV_SCRIPT := "fpv_drone"

var api = null
var B: Dictionary = {}
var link = null
var tac = null

var stats := {"launched": 0, "player_picks": 0, "auto_picks": 0, "hits": 0, "kills": 0,
	"missed": 0, "retargets": 0, "scrubbed": 0, "no_drones": 0, "not_covered": 0,
	"not_spotted": 0, "out_of_reach": 0, "not_vehicle": 0, "held": 0, "refused_by_game": 0}
var left: Dictionary = {}      # operator instance id -> strike drones left
var status: Dictionary = {}    # operator instance id -> one-line state for the panel
var last_event := ""
var team := -1

var _flying: Dictionary = {}   # drone id -> {"d", "v", "op", "hp0", "t", "what"}
var _decided: Dictionary = {}  # drone id -> true (committed or scrubbed)
var _note_next: Dictionary = {}
var _now := 0.0
var _warned := {}
var _status_t := 0.0


func setup(a, balance: Dictionary, datalink, tactics) -> void:
	api = a
	B = balance
	link = datalink
	tac = tactics


# Match over: drones go back in the box.
func reset() -> void:
	_flying.clear()
	_decided.clear()
	_status_t = 0.0
	left.clear()
	status.clear()
	last_event = ""


func carry_n() -> int:
	return int(B.get("carry_n", 3))


func drones_left(op) -> int:
	return int(left.get(op.get_instance_id(), carry_n()))


# mode: "Auto", "Player picks only", "Off"
func tick(now: float, t_team: int, members: Array, mode: String) -> void:
	_now = now
	team = t_team
	if mode.begins_with("Off"):
		return
	var g = api.get_game()
	var list = g.get("drones") if g != null else null
	if typeof(list) != TYPE_ARRAY:
		return
	var ops := {}
	for m in members:
		if str(m.get_meta("fs_role", "")) == "drone_op":
			ops[m.get_instance_id()] = m
			if not left.has(m.get_instance_id()):
				left[m.get_instance_id()] = carry_n()
	for d in list.duplicate():
		if typeof(d) != TYPE_OBJECT or d == null or not is_instance_valid(d) or not _is_fpv(d):
			continue
		var did: int = d.get_instance_id()
		if _decided.has(did):
			continue
		var op = d.get("operator")
		if typeof(op) != TYPE_OBJECT or op == null or not is_instance_valid(op) or not ops.has(op.get_instance_id()):
			continue
		_decide(d, op, mode, list)
	_steer()
	if _now < _status_t:
		return
	_status_t = _now + 0.5
	for id in ops:
		status[id] = _status_line(ops[id], mode)


# ---------------------------------------------------------------------------

func _decide(d, op, mode: String, list: Array) -> void:
	var did: int = d.get_instance_id()
	_decided[did] = true
	var opid: int = op.get_instance_id()
	if int(left.get(opid, carry_n())) <= 0:
		_scrub(d, list, "no_drones", "%s: no strike drones left" % _who(op))
		return
	var want = d.get("ordered")
	var picked_by_player := false
	var v = null
	if typeof(want) == TYPE_OBJECT and want != null and is_instance_valid(want) and _is_vehicle(want):
		v = want
		picked_by_player = true
		var why := _rule_check(op, v)
		if why != "":
			_scrub(d, list, why, "%s: strike refused, %s" % [_who(op), _why_text(why)])
			return
	elif mode.begins_with("Player"):
		_scrub(d, list, "held", "")
		return
	else:
		v = _best_target(op)
		if v == null:
			# Nothing that passes the rules: say why (most useful reason first).
			_scrub(d, list, _why_none(op), "")
			return
	if not _aim(d, v):
		stats["refused_by_game"] += 1
		_warn_once("aim", "future_soldier: strike drone did not take a vehicle as its target (fpv_drone._target refused it); scrubbing. Probe the drone fields.")
		_scrub(d, list, "scrubbed", "")
		return
	left[opid] = int(left.get(opid, carry_n())) - 1
	stats["launched"] += 1
	stats["player_picks" if picked_by_player else "auto_picks"] += 1
	var hp0 = v.get("hp")
	_flying[did] = {"d": d, "v": v, "op": op, "hp0": float(hp0) if typeof(hp0) == TYPE_FLOAT else -1.0, "t": _now, "what": _vehicle_name(v)}
	d.set_meta("fs_strike", v.get_instance_id())
	var dist: float = op.global_position.distance_to(v.global_position)
	last_event = "%s: strike drone away at %s, %d m (%d left)" % [_who(op), _vehicle_name(v), int(dist), int(left[opid])]
	api.notify(last_event, "info", 3.0)
	api.log_info("future_soldier: " + last_event)


# "" when op may launch at v now, else the reason key.
func _rule_check(op, v) -> String:
	if link.vehicle_dead(v) or link.vehicle_age(v) > float(B.get("track_fresh_s", 10.0)):
		return "not_spotted"
	if op.global_position.distance_to(v.global_position) > float(B.get("reach_m", 250.0)):
		return "out_of_reach"
	if not covered(op, v):
		return "not_covered"
	return ""


func _why_none(op) -> String:
	var any_spotted := false
	var any_reach := false
	for rec in link.spotted_vehicles():
		var v = rec[0]
		if float(rec[1]) > float(B.get("track_fresh_s", 10.0)) or _value(v) < float(B.get("auto_min_value", 1.0)):
			continue
		any_spotted = true
		if op.global_position.distance_to(v.global_position) <= float(B.get("reach_m", 250.0)):
			any_reach = true
	if not any_spotted:
		return "not_spotted"
	if not any_reach:
		return "out_of_reach"
	return "not_covered"


func _best_target(op):
	var best = null
	var best_s := 0.0
	var reach: float = float(B.get("reach_m", 250.0))
	for rec in link.spotted_vehicles():
		var v = rec[0]
		if _rule_check(op, v) != "":
			continue
		var val := _value(v)
		if val < float(B.get("auto_min_value", 1.0)):
			continue
		if _incoming(v) > 0:
			continue   # one drone at a time on a vehicle
		var s := _score(v, val, op, reach)
		if s > best_s:
			best_s = s
			best = v
	return best


# What a vehicle is worth a drone: helicopter 5, else 1 + max hp / 100
# (tank 300 -> 4, IFV 195 -> 2.95, light 78 -> 1.8); unarmed x0.3.
func _value(v) -> float:
	if link.is_heli(v):
		return float(B.get("heli_value", 5.0))
	var hp := 100.0
	if v.has_method("max_hp"):
		hp = float(v.max_hp())
	else:
		var h = v.get("hp")
		hp = float(h) if typeof(h) == TYPE_FLOAT else 100.0
	var val := 1.0 + hp / 100.0
	if not _armed(v):
		val *= float(B.get("unarmed_k", 0.3))
	return val


func _armed(v) -> bool:
	for k in ["_turret", "_mg", "zu", "apc_gun", "bmp_guns", "launcher", "heli"]:
		var o = v.get(k)
		if typeof(o) == TYPE_OBJECT and o != null:
			return true
	return false


# Value, doubled when it is close to our men or has one of ours in its
# sights, falling off with distance from the operator.
func _score(v, val: float, op, reach: float) -> float:
	var s := val
	var vp: Vector3 = v.global_position
	var near: float = float(B.get("threat_near_m", 120.0))
	for m in _members_near(vp, near):
		s += val
		break
	for k in ["attack_man", "_target", "_mg_target"]:
		var t = v.get(k)
		if typeof(t) == TYPE_OBJECT and t != null and is_instance_valid(t) and t is Node and t.has_meta("fs_member"):
			s += val
			break
	var d: float = op.global_position.distance_to(vp)
	return s / (1.0 + d / maxf(1.0, reach))


func _members_near(p: Vector3, r: float) -> Array:
	var out := []
	for s in api.get_soldiers():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and s.has_meta("fs_member") and s.global_position.distance_to(p) <= r:
			out.append(s)
			break
	return out


func _incoming(v) -> int:
	var n := 0
	for id in _flying:
		if is_same(_flying[id]["v"], v):
			n += 1
	return n


func _hp_frac(v) -> float:
	var h = v.get("hp")
	if typeof(h) != TYPE_FLOAT or not v.has_method("max_hp"):
		return 1.0
	return float(h) / maxf(1.0, float(v.max_hp()))


# Behind cover, for a launch at v: hidden from v and from every live datalink
# enemy, and actually covered (cover post, roof, or something solid close in
# front of him on the line to v), not just far away in the open.
func covered(op, v) -> bool:
	var space = op.get_world_3d().direct_space_state
	var chest: Vector3 = op.chest_position() if op.has_method("chest_position") else op.global_position + Vector3(0, 1.3, 0)
	var vp: Vector3 = link._veh_centre(v)
	var q := PhysicsRayQueryParameters3D.create(chest, vp, MASK_LOS)
	q.exclude = [op.get_rid(), v.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return false   # the target can see him
	if tac != null and tac.has_method("exposed_to") and not tac.exposed_to(op).is_empty():
		return false   # an enemy has a clear shot at him
	var close: float = float(B.get("cover_close_m", 5.0))
	if chest.distance_to(hit["position"]) <= close:
		return true
	var br = op.get_node_or_null("Brain")
	var st = br.get("state") if br != null else null
	if typeof(st) == TYPE_INT and int(st) in COVER_STATES:
		return true
	var up := PhysicsRayQueryParameters3D.create(chest, chest + Vector3(0, 8, 0), MASK_LOS)
	up.exclude = [op.get_rid()]
	return not space.intersect_ray(up).is_empty()


# Point the drone at the vehicle. False if the game would not take it.
func _aim(d, v) -> bool:
	d.set("ordered", v)
	d.set("_target", v)
	d.set("automatic", false)
	d.set("area", v.global_position)
	d.set("area_radius", float(B.get("seeker_lock_m", 8.0)))
	return is_same(d.get("_target"), v) or is_same(d.get("ordered"), v)


# Heat seeker: keep every committed drone on its vehicle; when the drone is
# gone, score the strike from the vehicle's hp.
func _steer() -> void:
	for did in _flying.keys():
		var f: Dictionary = _flying[did]
		var d = f["d"]
		var v = f["v"]
		if not is_instance_valid(d) or _ended(d):
			_score_strike(f)
			_flying.erase(did)
			continue
		if v == null or not is_instance_valid(v) or link.vehicle_dead(v):
			var nv = _nearest_spotted(d.global_position, float(B.get("seeker_m", 40.0)), v)
			if nv == null:
				var g = api.get_game()
				var list = g.get("drones") if g != null else []
				_score_strike(f)
				_flying.erase(did)
				_scrub(d, list if typeof(list) == TYPE_ARRAY else [], "", "")
				continue
			f["v"] = nv
			f["hp0"] = float(nv.get("hp")) if typeof(nv.get("hp")) == TYPE_FLOAT else -1.0
			stats["retargets"] += 1
			v = nv
		d.set("_target", v)
		d.set("ordered", v)
		d.set("area", v.global_position)


func _ended(d) -> bool:
	var live = d.get("live")
	if typeof(live) == TYPE_BOOL and not live:
		return true
	var w = d.get("_wreck")
	return typeof(w) == TYPE_BOOL and w


func _score_strike(f: Dictionary) -> void:
	var v = f["v"]
	var what: String = f["what"]
	if v == null or not is_instance_valid(v):
		stats["missed"] += 1
		return
	var hp = v.get("hp")
	var dmg := 0.0
	if typeof(hp) == TYPE_FLOAT and float(f["hp0"]) >= 0.0:
		dmg = float(f["hp0"]) - float(hp)
	if link.vehicle_dead(v):
		stats["kills"] += 1
		stats["hits"] += 1
		last_event = "Strike drone killed %s" % what
	elif dmg > 0.5:
		stats["hits"] += 1
		last_event = "Strike drone hit %s (-%d hp)" % [what, int(dmg)]
	else:
		stats["missed"] += 1
		last_event = "Strike drone at %s lost" % what
	api.notify(last_event, "info", 2.5)
	api.log_info("future_soldier: " + last_event)


func _nearest_spotted(p: Vector3, r: float, skip):
	var best = null
	var bd := r
	for rec in link.spotted_vehicles():
		var v = rec[0]
		if is_same(v, skip) or link.vehicle_dead(v):
			continue
		var dd: float = v.global_position.distance_to(p)
		if dd <= bd:
			bd = dd
			best = v
	return best


# Take a launch back before the drone leaves the ground: it costs nothing.
func _scrub(d, list: Array, why: String, text: String) -> void:
	stats["scrubbed"] += 1
	if why != "" and stats.has(why):
		stats[why] += 1
	if text != "" and _now >= float(_note_next.get(why, -INF)):
		_note_next[why] = _now + float(B.get("note_every_s", 8.0))
		api.notify(text, "warn", 2.5)
	if is_instance_valid(d):
		list.erase(d)
		if d is Node3D:
			d.visible = false
		d.queue_free()


func _status_line(op, mode: String) -> String:
	var n := drones_left(op)
	var up := 0
	for id in _flying:
		if is_same(_flying[id]["op"], op):
			up += 1
	var line := "Strike drones %d/%d" % [n, carry_n()]
	if up > 0:
		line += ", %d inbound" % up
	elif n > 0:
		var best = _best_target(op) if mode.begins_with("Auto") else null
		if best != null:
			line += ", next: %s" % _vehicle_name(best)
		else:
			line += ", " + _why_text(_why_none(op))
	return line


func _why_text(why: String) -> String:
	match why:
		"not_spotted": return "no vehicle on Eagle Eye"
		"out_of_reach": return "target out of reach"
		"not_covered": return "operator not in cover"
		"no_drones": return "none left"
	return why


func _is_fpv(d) -> bool:
	var s = d.get_script()
	return s != null and str(s.resource_path).contains(FPV_SCRIPT)


func _is_vehicle(o) -> bool:
	if not (o is Node3D):
		return false
	var s = o.get_script()
	return s != null and str(s.resource_path).contains("vehicles/") or o.has_method("take_blast") and o.has_method("max_hp")


func _vehicle_name(v) -> String:
	if link.is_heli(v):
		return "helicopter"
	var hp := 0.0
	if v.has_method("max_hp"):
		hp = float(v.max_hp())
	if hp >= 280.0:
		return "tank" if _armed(v) else "heavy vehicle"
	if hp >= 150.0:
		return "IFV" if _armed(v) else "APC"
	return "light vehicle" if _armed(v) else "truck"


func _who(op) -> String:
	var n = op.get_meta("fs_name", "")
	return str(n) if str(n) != "" else "Drone operator"


func _warn_once(k: String, text: String) -> void:
	if _warned.has(k):
		return
	_warned[k] = true
	api.log_warn(text)
