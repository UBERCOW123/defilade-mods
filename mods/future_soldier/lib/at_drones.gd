extends RefCounted
# The AT drone operator (v0.13): a Future Infantry role of its own (fs_role
# "at_drone", rifleman body, M8 carbine). He keeps fighting with his rifle;
# the drones are extra. Not the game's FPV operator (soldier kind 6) and not
# a recon team: the drones are the mod's own (lib/at_drone_body.gd).
#
# Rules for a launch:
#   carry_n   three strike drones per operator, no resupply; one in the air
#             at a time per operator, launch_cool_s between launches
#   spotted   only at an enemy vehicle or helicopter on the datalink's
#             vehicle tracks ("spotted on Eagle Eye"), seen within
#             track_fresh_s and within reach_m of him. A vehicle the datalink
#             can't see is out of reach.
#   cover     he must be behind cover: something solid within cover_close_m
#             of him on the line to the target, or a cover post, or a roof;
#             and neither the target nor any live datalink enemy may have a
#             clear line to him
# Choosing the target:
#   order     the player's order (F7 with the cursor on a vehicle) wins; it
#             waits up to order_wait_s for the rules to be met (say, for him
#             to get into cover), then lapses with the reason
#   auto      otherwise, in Auto, he picks the vehicle that matters most:
#             helicopter 5, else 1 + max hp / 100, unarmed x0.3 and never
#             below auto_min_value; doubled near our men or when it is aiming
#             at one of ours; falls off with distance. Never two drones on one
#             vehicle.

const MASK_LOS := 9
const COVER_STATES := [2, 3]   # soldier_brain IN_COVER, PEEK
const ROLE := "at_drone"

var api = null
var B: Dictionary = {}
var link = null
var tac = null
var Body = null   # at_drone_body.gd

var stats := {"launched": 0, "ordered": 0, "auto": 0, "hits": 0, "kills": 0, "near": 0,
	"missed": 0, "lost": 0, "retargets": 0, "refused_cover": 0, "refused_spotted": 0,
	"refused_reach": 0, "refused_empty": 0, "orders_lapsed": 0}
var left: Dictionary = {}       # operator id -> drones left
var status: Dictionary = {}     # operator id -> panel line
var last_event := ""
var team := -1
var test_mode := false          # ignore spotted / cover / reach (setting)
var peer = null                 # lib/thunder.gd (main sets it): auto picks skip vehicles a Hellfire is on

var _air: Array = []            # drone nodes in flight
var _orders: Dictionary = {}    # operator id -> {"v", "until"}
var _next_ok: Dictionary = {}   # operator id -> earliest next launch
var _note_next: Dictionary = {}
var _now := 0.0
var _t := 0.0


func setup(a, balance: Dictionary, datalink, tactics, body_script) -> void:
	api = a
	B = balance
	link = datalink
	tac = tactics
	Body = body_script


func reset() -> void:
	for d in _air:
		if is_instance_valid(d):
			d.queue_free()
	_air.clear()
	_orders.clear()
	_next_ok.clear()
	status.clear()


# Match over: the drones go back in the box.
func new_match() -> void:
	reset()
	left.clear()


func carry_n() -> int:
	return int(B.get("carry_n", 3))


func drones_left(op) -> int:
	return int(left.get(op.get_instance_id(), carry_n()))


func is_op(m) -> bool:
	return str(m.get_meta("fs_role", "")) == ROLE


# Vehicles with a drone homing on them (overlay).
func homing_ids() -> Dictionary:
	var out := {}
	for d in _air:
		if is_instance_valid(d):
			var v = d.homing_on()
			if v != null and is_instance_valid(v):
				out[v.get_instance_id()] = true
	return out


# Vehicles already being struck: our drones' and the Thunder's Hellfires.
func _engaged() -> Dictionary:
	var out := homing_ids()
	if peer != null and peer.has_method("homing_ids"):
		out.merge(peer.homing_ids())
	return out


func tick(delta: float, now: float, t_team: int, members: Array, mode: String) -> void:
	_now = now
	team = t_team
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.25
	_air = _air.filter(func(d): return is_instance_valid(d))
	for m in members:
		if not is_op(m) or _down(m):
			continue
		var id: int = m.get_instance_id()
		if not left.has(id):
			left[id] = carry_n()
		status[id] = _think(m, mode)


func _think(op, mode: String) -> String:
	var id: int = op.get_instance_id()
	var n: int = int(left[id])
	var head := "AT drones %d/%d" % [n, carry_n()]
	var up = _in_air(op)
	if up != null:
		return head + ", inbound: %s" % _vehicle_name(up.homing_on()) if up.homing_on() != null else head + ", in flight"
	if n <= 0:
		_orders.erase(id)
		return head
	var o = _orders.get(id)
	if o != null:
		var v = o["v"]
		if not is_instance_valid(v) or link.vehicle_dead(v):
			_orders.erase(id)
		else:
			var why := rule_check(op, v)
			if why == "" and _now >= float(_next_ok.get(id, -INF)):
				_orders.erase(id)
				_launch(op, v, true)
				return head + ", launching"
			if _now > float(o["until"]):
				_orders.erase(id)
				stats["orders_lapsed"] += 1
				stats["refused_" + why] = int(stats.get("refused_" + why, 0)) + 1
				api.notify("%s: strike on %s called off, %s" % [_who(op), _vehicle_name(v), why_text(why)], "warn", 3.0)
				return head + ", " + why_text(why)
			return head + ", ordered: " + why_text(why)
	if not mode.begins_with("Auto"):
		return head + ", waiting for an order (F7)"
	var best = best_target(op)
	if best == null:
		return head + ", " + why_text(_why_none(op))
	if _now < float(_next_ok.get(id, -INF)):
		return head + ", next: " + _vehicle_name(best)
	_launch(op, best, false)
	return head + ", launching"


# The player's order: the vehicle nearest the cursor ray. Goes to a selected
# AT drone operator, else to the nearest one with drones left.
func order(v, members: Array, selected: Array) -> String:
	if v == null:
		return "No vehicle under the cursor."
	var ops := []
	for m in selected:
		if is_instance_valid(m) and is_op(m) and not _down(m):
			ops.append(m)
	if ops.is_empty():
		for m in members:
			if is_op(m) and not _down(m):
				ops.append(m)
	var best = null
	var bd := INF
	for m in ops:
		if drones_left(m) <= 0:
			continue
		var d: float = m.global_position.distance_to(v.global_position)
		if d < bd:
			bd = d
			best = m
	if best == null:
		return "No AT drone operator with drones left."
	if not link.has_vehicle(v) and not test_mode:
		return "%s is not on Eagle Eye: spot it first." % _vehicle_name(v).capitalize()
	_orders[best.get_instance_id()] = {"v": v, "until": _now + float(B.get("order_wait_s", 12.0))}
	var why := rule_check(best, v)
	return "%s: strike on %s ordered%s" % [_who(best), _vehicle_name(v), "" if why == "" else " (" + why_text(why) + ")"]


# "" when op may launch at v now, else "spotted", "reach" or "cover".
func rule_check(op, v) -> String:
	if link.vehicle_dead(v):
		return "spotted"
	if test_mode:
		return ""
	if link.vehicle_age(v) > float(B.get("track_fresh_s", 10.0)):
		return "spotted"
	if op.global_position.distance_to(v.global_position) > float(B.get("reach_m", 250.0)):
		return "reach"
	if not covered(op, v):
		return "cover"
	return ""


func why_text(why: String) -> String:
	match why:
		"spotted": return "not on Eagle Eye"
		"reach": return "out of reach"
		"cover": return "operator not in cover"
		"empty": return "no drones left"
		"none": return "no vehicle worth a drone"
	return why


func best_target(op):
	var best = null
	var best_s := 0.0
	var reach: float = float(B.get("reach_m", 250.0))
	var homing := _engaged()
	for rec in link.spotted_vehicles():
		var v = rec[0]
		if homing.has(v.get_instance_id()) or rule_check(op, v) != "":
			continue
		var val := value(v)
		if val < float(B.get("auto_min_value", 1.0)):
			continue
		var s := _score(v, val, op, reach)
		if s > best_s:
			best_s = s
			best = v
	return best


func _why_none(op) -> String:
	var any := false
	var reach := false
	for rec in link.spotted_vehicles():
		var v = rec[0]
		if value(v) < float(B.get("auto_min_value", 1.0)):
			continue
		if float(rec[1]) > float(B.get("track_fresh_s", 10.0)):
			continue
		any = true
		if op.global_position.distance_to(v.global_position) <= float(B.get("reach_m", 250.0)):
			reach = true
	if not any:
		return "spotted" if link.spotted_vehicles().is_empty() else "none"
	return "cover" if reach else "reach"


func value(v) -> float:
	if link.is_heli(v):
		return float(B.get("heli_value", 5.0))
	var hp := 100.0
	if v.has_method("max_hp"):
		hp = float(v.max_hp())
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


func _score(v, val: float, op, reach: float) -> float:
	var s := val
	var vp: Vector3 = v.global_position
	var near: float = float(B.get("threat_near_m", 120.0))
	for m in api.get_soldiers():
		if typeof(m) == TYPE_OBJECT and is_instance_valid(m) and m.has_meta("fs_member") and m.global_position.distance_to(vp) <= near:
			s += val
			break
	for k in ["attack_man", "_target", "_mg_target"]:
		var tg = v.get(k)
		if typeof(tg) == TYPE_OBJECT and tg != null and is_instance_valid(tg) and tg is Node and tg.has_meta("fs_member"):
			s += val
			break
	return s / (1.0 + op.global_position.distance_to(vp) / maxf(1.0, reach))


# Behind cover for a launch at v: hidden from v and from every live datalink
# enemy, and really covered (something solid close in front of him on the
# line to v, a cover post, or a roof), not just far away in the open.
func covered(op, v) -> bool:
	var space = op.get_world_3d().direct_space_state
	var chest: Vector3 = op.chest_position()
	var q := PhysicsRayQueryParameters3D.create(chest, link._veh_centre(v), MASK_LOS)
	q.exclude = [op.get_rid(), v.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return false
	if tac != null and not tac.exposed_to(op).is_empty():
		return false
	if chest.distance_to(hit["position"]) <= float(B.get("cover_close_m", 5.0)):
		return true
	var br = op.get_node_or_null("Brain")
	var st = br.get("state") if br != null else null
	if typeof(st) == TYPE_INT and int(st) in COVER_STATES:
		return true
	var up := PhysicsRayQueryParameters3D.create(chest, chest + Vector3(0, 8, 0), MASK_LOS)
	up.exclude = [op.get_rid()]
	return not space.intersect_ray(up).is_empty()


func _launch(op, v, ordered: bool) -> void:
	var id: int = op.get_instance_id()
	var g = api.get_game()
	if g == null or Body == null:
		return
	var d = Body.new()
	d.setup(api, B, self, op, v, team)
	g.add_child(d)
	d.launch_from(op.global_position)
	_air.append(d)
	left[id] = int(left.get(id, carry_n())) - 1
	_next_ok[id] = _now + float(B.get("launch_cool_s", 4.0))
	stats["launched"] += 1
	stats["ordered" if ordered else "auto"] += 1
	last_event = "%s: AT drone away at %s, %d m (%d left)" % [_who(op), _vehicle_name(v), int(op.global_position.distance_to(v.global_position)), int(left[id])]
	api.notify(last_event, "info", 3.0)
	api.log_info("future_soldier: " + last_event)


# Seeker lost its vehicle (destroyed): nearest other spotted vehicle in reach
# of the seeker, never one already being struck.
func retarget(d, old):
	var homing := _engaged()
	var best = null
	var bd: float = float(B.get("seeker_m", 40.0))
	for rec in link.spotted_vehicles():
		var v = rec[0]
		if is_same(v, old) or link.vehicle_dead(v) or homing.has(v.get_instance_id()):
			continue
		var dd: float = v.global_position.distance_to(d.global_position)
		if dd <= bd:
			bd = dd
			best = v
	if best != null:
		stats["retargets"] += 1
	return best


func on_drone_end(d) -> void:
	var what := _vehicle_name(d.target) if d.target != null and is_instance_valid(d.target) else "target"
	match str(d.result):
		"kill":
			stats["kills"] += 1
			stats["hits"] += 1
			last_event = "AT drone destroyed the %s" % what
		"hit":
			stats["hits"] += 1
			last_event = "AT drone hit the %s" % what + (" (-%d hp)" % int(d.dmg_done) if d.dmg_done > 0.5 else "")
		"near":
			stats["near"] += 1
			last_event = "AT drone near miss on the %s" % what
		"miss":
			stats["missed"] += 1
			last_event = "AT drone missed the %s" % what
		_:
			stats["lost"] += 1
			last_event = "AT drone lost (%s)" % str(d.result)
	api.notify(last_event, "info", 2.5)
	api.log_info("future_soldier: " + last_event)


func _in_air(op):
	for d in _air:
		if is_instance_valid(d) and is_same(d.op, op):
			return d
	return null


func _vehicle_name(v) -> String:
	if v == null or not is_instance_valid(v):
		return "vehicle"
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
	return str(n) if str(n) != "" else "AT drone operator"


func _down(m) -> bool:
	for k in ["dead", "downed", "retired"]:
		var v = m.get(k)
		if typeof(v) == TYPE_BOOL and v:
			return true
	return false
