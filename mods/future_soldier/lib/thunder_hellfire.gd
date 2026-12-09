extends Node3D
# One Hellfire from a Thunder's internal bay (v0.15). The mod's own missile,
# flown with the game's Hellfire numbers (res://scripts/weapons/hellfire.gd
# constants, air probe 2026-12-08). We don't spawn the game's own missile:
# its laser check (_laser_on) reads the shooter's helicopter state, and a
# Thunder isn't a game vehicle.
#
#   DROP    falls clear of the bay for drop_s with the aircraft's speed
#   FLY     motor burns: LAUNCH_SPEED 22 -> BOOST 150 m/s, turns at most
#           TURN rad/s, lofts above the line (LOFT_K x range, up to LOFT_MAX
#           m) and comes down onto the target inside TERMINAL m
#   END     hit, or LIFE s gone
#
# Semi-active laser, as on the real missile: it homes while its Thunder is
# alive, airborne and has a clear line to the target (the designator). If
# the laser drops, it flies on to the last point it was lasing.
#
# Damage: vehicle.take_blast(ARMOUR 330, ...), the game's own vehicle-damage
# entry with the game Hellfire's own armour value (scale: TOW 200, RPG 100),
# plus the game's blast for men nearby and its explosion effect.

enum { DROP, FLY, END }
const MASK_WORLD := 9

var api = null
var B: Dictionary = {}
var ctl = null
var shooter = null      # the Thunder (designator)
var target = null       # vehicle
var team := 0
var state := DROP
var result := ""        # "hit", "kill", "miss", "lost"
var dmg_done := 0.0

var _t := 0.0
var _vel := Vector3.ZERO
var _speed := 0.0
var _aim := Vector3.INF
var _laser := false
var _puff_t := 0.0
var _hp0 := -1.0
var _flame: MeshInstance3D = null


func setup(a, balance: Dictionary, controller, thunder, vehicle, t_team: int, mesh) -> void:
	api = a
	B = balance
	ctl = controller
	shooter = thunder
	target = vehicle
	team = t_team
	name = "FI_Hellfire"
	_build(mesh)


func launch(at: Vector3, vel: Vector3, out: Vector3) -> void:
	global_position = at
	_vel = vel + out * 1.5 + Vector3(0, -2.0, 0)
	_hp0 = _hp(target)
	_aim = _target_point()
	_face(_vel)


func lasing() -> bool:
	return _laser and state != END


func _physics_process(delta: float) -> void:
	if state == END or delta <= 0.0:
		return
	_t += delta
	if _t > float(B.get("hf_life_s", 9.0)):
		_end_at(global_position, false, "lost")
		return
	_laser = _laser_ok()
	if _laser:
		_aim = _target_point()
	var p := global_position
	match state:
		DROP:
			_vel += Vector3(0, -9.81, 0) * delta
			if _t >= float(B.get("hf_drop_s", 0.35)):
				state = FLY
				_speed = maxf(_vel.length(), float(B.get("hf_launch_mps", 22.0)))
				if _flame != null:
					_flame.visible = true
		FLY:
			var boost: float = float(B.get("hf_boost_mps", 150.0))
			_speed = move_toward(_speed, boost, float(B.get("hf_accel", 90.0)) * delta)
			var to := _aim - p
			var d := to.length()
			var want := _aim
			if d > float(B.get("hf_terminal_m", 26.0)):
				want.y += minf(float(B.get("hf_loft_k", 0.17)) * d, float(B.get("hf_loft_max_m", 16.0)))
			var dir := _vel.normalized() if _vel.length() > 0.1 else (want - p).normalized()
			var wdir := (want - p).normalized()
			var ang := dir.angle_to(wdir)
			var max_turn: float = float(B.get("hf_turn", 2.8)) * delta
			if ang > 0.0001:
				var axis := dir.cross(wdir)
				if axis.length() < 0.0001:
					axis = Vector3.UP
				dir = dir.rotated(axis.normalized(), minf(ang, max_turn))
			_vel = dir * _speed
			_puff_t -= delta
			if _puff_t <= 0.0:
				_puff_t = 0.05
				_trail(p)
	var np := p + _vel * delta
	# contact: the target (fuse radius round its centre) or anything solid
	if state == FLY and target != null and is_instance_valid(target):
		var c := _target_point()
		if _seg_dist(p, np, c) <= float(B.get("hf_fuse_m", 2.5)):
			_end_at(c, true, "")
			return
	var space = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p, np, MASK_WORLD)
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty() and _t > 0.15:
		_end_at(hit["position"], false, "")
		return
	global_position = np
	_face(_vel)


func _laser_ok() -> bool:
	if target == null or not is_instance_valid(target) or _dead(target):
		return false
	if shooter == null or not is_instance_valid(shooter) or not shooter.flying():
		return false
	var c := _target_point()
	var q := PhysicsRayQueryParameters3D.create(shooter.global_position, c, MASK_WORLD)
	if target is CollisionObject3D:
		q.exclude = [target.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _target_point() -> Vector3:
	if target == null or not is_instance_valid(target):
		return _aim
	if ctl != null and ctl.link != null:
		return ctl.link._veh_centre(target)
	return target.global_position + Vector3(0, 1.5, 0)


func _end_at(at: Vector3, on_target: bool, why: String) -> void:
	state = END
	var g = api.get_game()
	var arrive := _vel.normalized() if _vel.length() > 0.1 else Vector3.DOWN
	if why != "lost" and target != null and is_instance_valid(target) and target.has_method("take_blast"):
		var miss: float = at.distance_to(_target_point())
		var amount := 0.0
		if on_target:
			amount = float(B.get("hf_armour", 330.0))
		elif miss <= float(B.get("hf_near_m", 4.0)):
			amount = float(B.get("hf_armour", 330.0)) * float(B.get("hf_near_k", 0.3))
		if amount > 0.0:
			target.take_blast(amount, at - arrive * 2.0, false, arrive, Vector3.ZERO)
	if g != null and g.has_method("apply_blast"):
		g.apply_blast(at, team, null, float(B.get("hf_blast_lethal_m", 3.0)), float(B.get("hf_blast_radius_m", 9.0)),
			float(B.get("hf_blast_max_damage", 120.0)), 0.0, null, 1.0, false)
	if g != null and g.has_method("on_explosion"):
		g.on_explosion(at, team, -arrive, float(B.get("hf_fx_size", 1.4)), 0, 0.0, true, false, randi(), false, Color(1.0, 0.72, 0.42), on_target)
	var hp1 := _hp(target)
	dmg_done = maxf(0.0, _hp0 - hp1) if _hp0 >= 0.0 and hp1 >= 0.0 else 0.0
	if why != "":
		result = why
	elif (target == null or not is_instance_valid(target) or _dead(target)) and (dmg_done > 0.0 or on_target):
		result = "kill"
	elif on_target or dmg_done > 0.5:
		result = "hit"
	else:
		result = "miss"
	if ctl != null:
		ctl.on_hellfire_end(self)
	queue_free()


func _trail(at: Vector3) -> void:
	var g = api.get_game()
	if g != null and g.has_method("spawn_trail_puff"):
		g.spawn_trail_puff(at, float(B.get("hf_smoke_girth", 0.8)), Color(0.8, 0.8, 0.79, 0.55), float(B.get("hf_smoke_linger", 0.85)) * 2.0)


func _face(v: Vector3) -> void:
	if v.length() > 0.5:
		var up := Vector3.UP if absf(v.normalized().y) < 0.98 else Vector3.FORWARD
		look_at(global_position + v, up)


func _dead(v) -> bool:
	var d = v.get("dead")
	return typeof(d) == TYPE_BOOL and d


func _hp(v) -> float:
	if v == null or not is_instance_valid(v):
		return -1.0
	var h = v.get("hp")
	return float(h) if typeof(h) == TYPE_FLOAT else -1.0


static func _seg_dist(a: Vector3, b: Vector3, p: Vector3) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.000001:
		return a.distance_to(p)
	var s := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return (a + ab * s).distance_to(p)


# Body: the Apache's own Hellfire mesh when the game has it (ctl.hellfire_mesh),
# else a 1.63 m x 0.18 m cylinder with fins. Nose to -Z (look_at).
func _build(mesh) -> void:
	var body := MeshInstance3D.new()
	if mesh is Dictionary and mesh.get("mesh") != null:
		body.mesh = mesh["mesh"]
		if mesh.get("mat") != null:
			body.material_override = mesh["mat"]
		body.transform = mesh.get("xf", Transform3D.IDENTITY)
	else:
		var cm := CylinderMesh.new()
		cm.top_radius = 0.09
		cm.bottom_radius = 0.09
		cm.height = 1.63
		body.mesh = cm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.3, 0.32, 0.27)
		body.material_override = m
		body.rotation.x = PI * 0.5
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(body)
	_flame = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.45
	_flame.mesh = sm
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(2.8, 1.6, 0.6)   # as the game's rocket flame
	_flame.material_override = fm
	_flame.position = Vector3(0, 0, 0.9)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flame.visible = false
	add_child(_flame)
