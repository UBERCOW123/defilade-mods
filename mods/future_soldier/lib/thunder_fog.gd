extends Node
# The Thunder in the game's fog of war (v0.19), as the game's own
# helicopters are (probe, scripts_boot):
#
#   ground   fog_shroud.gd clears a disc round each eye; reveal_told(who,
#            at, r) is its call for an eye it isn't tracking. A helicopter
#            clears HELI_R 84 m (fog_reveal_m).
#   units    fog_of_war.gd hides enemy men and hulls nobody on our side
#            sees, every TICK 0.12 s. A helicopter spots at HELI_EYES
#            160 m (fog_spot_m). Enemies the Thunder sees (in range, clear
#            line from it) are shown again with its _show(u, true), each
#            frame after the game's pass (this node's process_priority).
#
# Added under Main by lib/thunder.gd; frees itself with the controller.

const MASK_LOS := 9

var api = null
var ctl = null
var _shroud = null
var _fog = null
var _find_t := 0.0
var _stamp_t := 0.0
var _look_t := 0.0
var _seen: Array = []      # enemy men and hulls a Thunder sees now


func setup(a, controller) -> void:
	api = a
	ctl = controller
	name = "FI_ThunderFog"
	process_priority = 1000   # after the game's fog pass


func _process(delta: float) -> void:
	if ctl == null or not bool(ctl.B.get("fog_reveal", true)):
		return
	var eyes: Array = ctl.bodies.filter(func(b): return is_instance_valid(b) and b.alive() and b.flying())
	if eyes.is_empty():
		_seen.clear()
		return
	_find_t -= delta
	if _find_t <= 0.0:
		_find_t = 3.0
		_find()
	_stamp_t -= delta
	if _stamp_t <= 0.0 and _shroud != null and is_instance_valid(_shroud) and _shroud.has_method("reveal_told"):
		_stamp_t = 0.25   # fog_shroud.gd STAMP_EVERY
		var r: float = float(ctl.B.get("fog_reveal_m", 84.0))
		for b in eyes:
			_shroud.reveal_told(b, b.global_position, r)
	if _fog == null or not is_instance_valid(_fog) or not _fog.has_method("_show"):
		return
	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = 0.25
		_look(eyes)
	for u in _seen:
		if is_instance_valid(u):
			_fog._show(u, true)


func _find() -> void:
	if _shroud == null or not is_instance_valid(_shroud):
		var l: Array = api.find_nodes_by_script("fog_shroud.gd")
		_shroud = l[0] if not l.is_empty() else null
	if _fog == null or not is_instance_valid(_fog):
		var l2: Array = api.find_nodes_by_script("fog_of_war.gd")
		_fog = l2[0] if not l2.is_empty() else null


# Enemy men and hulls within fog_spot_m of a Thunder with a clear line.
func _look(eyes: Array) -> void:
	_seen.clear()
	var g = api.get_game()
	if g == null:
		return
	var team: int = int(ctl._team)
	var reach: float = float(ctl.B.get("fog_spot_m", 160.0))
	var space = g.get_world_3d().direct_space_state
	var cands: Array = []
	for s in api.get_soldiers():
		if is_instance_valid(s) and _theirs(s, team):
			cands.append(s)
	var vl = g.get("vehicles")
	if typeof(vl) == TYPE_ARRAY:
		for v in vl:
			if is_instance_valid(v) and _theirs(v, team):
				cands.append(v)
	for u in cands:
		var at: Vector3 = u.global_position + Vector3(0, 1.2, 0)
		for b in eyes:
			var from: Vector3 = b.global_position + Vector3(0, -1.0, 0)
			if from.distance_to(at) > reach:
				continue
			var q := PhysicsRayQueryParameters3D.create(from, at, MASK_LOS)
			if u is CollisionObject3D:
				q.exclude = [u.get_rid()]
			if space.intersect_ray(q).is_empty():
				_seen.append(u)
				break


func _theirs(o, team: int) -> bool:
	var t = o.get("team")
	var d = o.get("dead")
	return typeof(t) == TYPE_INT and int(t) != team and int(t) >= 0 and not (typeof(d) == TYPE_BOOL and d)
