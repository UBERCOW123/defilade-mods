extends Node3D
# One Future Infantry AT strike drone in flight (v0.13). The mod's own object:
# it is NOT registered in game.drones and uses none of the game's FPV or scout
# drone code, so nothing in the game flies, retargets or deletes it.
#
#   LAUNCH  climbs straight up off the operator's position
#   CRUISE  flies at cruise_agl_m above the ground towards the target
#   DIVE    inside dive_start_m: steep top-attack dive onto the heat source
#           (engine deck: rear top of the hull; a helicopter's airframe)
#   END     warhead fires on contact, or self-destructs (battery, lost target)
#
# Heat homing: once launched it steers onto the vehicle's real position every
# frame, with lead from the vehicle's velocity; it does not need the datalink.
# If the vehicle is destroyed first, it asks the controller for another
# spotted vehicle within seeker_m; else it self-destructs in the air.
#
# Warhead: vehicle.take_blast(warhead, from, false, dive dir, ZERO), the
# game's own vehicle-damage entry (its armour model decides the rest), plus
# the game's blast for men within a few metres and the game's explosion
# effect (Main.on_explosion with drone = true).

enum { LAUNCH, CRUISE, DIVE, END }
const MASK_WORLD := 9

var api = null
var B: Dictionary = {}
var ctl = null          # lib/at_drones.gd
var op = null           # the operator (soldier) who launched it
var target = null       # vehicle
var team := 0
var state := LAUNCH
var t := 0.0
var result := ""        # "hit", "kill", "near", "miss", "lost", "battery"
var dmg_done := 0.0
var _vel := Vector3.ZERO
var _tprev := Vector3.INF
var _tvel := Vector3.ZERO
var _ground := 0.0
var _ground_t := 0.0
var _puff_t := 0.0
var _rotors: Array = []
var _hp0 := -1.0


func setup(a, balance: Dictionary, controller, operator, vehicle, t_team: int) -> void:
	api = a
	B = balance
	ctl = controller
	op = operator
	target = vehicle
	team = t_team
	name = "FI_AT_Drone"
	_build()


func launch_from(p: Vector3) -> void:
	global_position = p + Vector3(0, 1.6, 0)
	_ground = p.y
	_vel = Vector3(0, float(B.get("climb_mps", 6.0)), 0)
	_hp0 = _hp(target)


func homing_on():
	return target if state != END else null


func _physics_process(delta: float) -> void:
	if state == END:
		return
	t += delta
	for r in _rotors:
		if is_instance_valid(r):
			r.rotate_y(delta * 90.0)
	if t > float(B.get("battery_s", 60.0)):
		_self_destruct("battery")
		return
	if not _target_ok():
		var nv = ctl.retarget(self, target) if ctl != null else null
		if nv == null:
			_self_destruct("lost")
			return
		target = nv
		_hp0 = _hp(nv)
		_tprev = Vector3.INF
	var aim := _heat_point(target)
	if _tprev != Vector3.INF:
		_tvel = _tvel.lerp((aim - _tprev) / maxf(delta, 0.001), 0.2)
	_tprev = aim
	_ground_t -= delta
	if _ground_t <= 0.0:
		_ground_t = 0.2
		_ground = _ground_y(global_position)
	var p := global_position
	var flat := Vector2(aim.x - p.x, aim.z - p.z).length()
	var want := Vector3.ZERO
	match state:
		LAUNCH:
			want = Vector3(0, float(B.get("climb_mps", 6.0)), 0)
			if p.y - _ground >= float(B.get("launch_agl_m", 5.0)):
				state = CRUISE
		CRUISE:
			var speed: float = float(B.get("cruise_mps", 22.0))
			var lead := aim + _tvel * (flat / speed)
			var to := Vector3(lead.x - p.x, 0, lead.z - p.z)
			var alt: float = maxf(_ground, aim.y - 1.5) + float(B.get("cruise_agl_m", 20.0))
			want = to.normalized() * speed if to.length() > 0.1 else Vector3.ZERO
			want.y = clampf((alt - p.y) * 1.5, -6.0, 6.0)
			if flat <= float(B.get("dive_start_m", 45.0)):
				state = DIVE
		DIVE:
			var dspeed: float = float(B.get("dive_mps", 32.0))
			var tgo: float = p.distance_to(aim) / dspeed
			var lead := aim + _tvel * tgo
			want = (lead - p).normalized() * dspeed
	var k: float = 1.0 - exp(-float(B.get("agility", 4.0)) * delta)
	_vel = _vel.lerp(want, k)
	var np := p + _vel * delta
	if state == DIVE:
		_puff_t -= delta
		if _puff_t <= 0.0:
			_puff_t = 0.12
			_trail(p)
	# Contact: the vehicle (fuse radius around the heat point) or anything solid.
	if state != LAUNCH and _seg_dist(p, np, aim) <= float(B.get("fuse_m", 2.2)):
		_detonate(aim, true)
		return
	var space = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p, np, MASK_WORLD)
	var ex := []
	if op != null and is_instance_valid(op) and op is CollisionObject3D:
		ex.append(op.get_rid())
	q.exclude = ex
	var hit: Dictionary = space.intersect_ray(q) if state != LAUNCH else {}
	if not hit.is_empty():
		_detonate(hit["position"], false)
		return
	global_position = np
	if _vel.length() > 0.5:
		var fwd := Vector3(_vel.x, 0, _vel.z)
		if fwd.length() > 0.2:
			look_at(global_position + fwd, Vector3.UP)


func _target_ok() -> bool:
	if target == null or not is_instance_valid(target):
		return false
	var d = target.get("dead")
	return not (typeof(d) == TYPE_BOOL and d)


# Where an IR seeker would go: the engine deck (rear top of the hull), or the
# middle of a helicopter's airframe.
func _heat_point(v) -> Vector3:
	var h = v.get("heli")
	if typeof(h) == TYPE_OBJECT and h != null and v.has_method("air_centre"):
		var c = v.air_centre()
		if typeof(c) == TYPE_VECTOR3:
			return c
	var xf: Transform3D = v.global_transform
	var back: Vector3 = xf.basis.z.normalized()   # Godot forward is -Z
	return v.global_position + back * float(B.get("deck_back_m", 1.5)) + Vector3(0, float(B.get("deck_h_m", 2.0)), 0)


func _detonate(at: Vector3, on_target: bool) -> void:
	state = END
	var g = api.get_game()
	var arrive := _vel.normalized() if _vel.length() > 0.1 else Vector3.DOWN
	var from := at - arrive * 2.0
	var warhead: float = float(B.get("warhead", 178.0))
	var near_r: float = float(B.get("near_r_m", 4.0))
	if target != null and is_instance_valid(target) and target.has_method("take_blast"):
		var miss: float = at.distance_to(_heat_point(target))
		var amount := 0.0
		if on_target:
			amount = warhead
		elif miss <= near_r:
			amount = warhead * float(B.get("near_k", 0.25))
		if amount > 0.0:
			if op != null and is_instance_valid(op):
				target.set("hit_by", op)
				target.set("hit_by_ms", Time.get_ticks_msec())
			target.take_blast(amount, from, false, arrive, Vector3.ZERO)
	# Men right at the blast (crew bailing out, riders, infantry beside it).
	if g != null and g.has_method("apply_blast"):
		g.apply_blast(at, team, op if (op != null and is_instance_valid(op)) else null,
			float(B.get("blast_lethal_m", 2.0)), float(B.get("blast_radius_m", 7.0)),
			float(B.get("blast_max_damage", 100.0)), 0.0, null, 1.0, false)
	_fx(at, -arrive, float(B.get("fx_size", 1.0)))
	var hp1 := _hp(target)
	dmg_done = maxf(0.0, _hp0 - hp1) if _hp0 >= 0.0 and hp1 >= 0.0 else 0.0
	if not _target_ok() and dmg_done > 0.0:
		result = "kill"
	elif dmg_done > 0.5:
		result = "hit"
	elif on_target:
		result = "hit"   # damage may land a frame later
	elif target != null and is_instance_valid(target) and at.distance_to(_heat_point(target)) <= near_r:
		result = "near"
	else:
		result = "miss"
	_finish()


func _self_destruct(why: String) -> void:
	state = END
	result = why
	_fx(global_position, Vector3.UP, 0.4)
	_finish()


func _finish() -> void:
	if ctl != null:
		ctl.on_drone_end(self)
	queue_free()


func _fx(at: Vector3, normal: Vector3, size: float) -> void:
	var g = api.get_game()
	if g == null or not g.has_method("on_explosion"):
		return
	g.on_explosion(at, team, normal, size, int(B.get("fx_kind", 0)), float(B.get("fx_db", 0.0)),
		false, at.y - _ground > 3.0, randi(), true, Color(1.0, 0.72, 0.42), true)


func _trail(at: Vector3) -> void:
	var g = api.get_game()
	if g != null and g.has_method("spawn_trail_puff"):
		g.spawn_trail_puff(at, 0.25, Color(0.75, 0.75, 0.75, 0.5), 1.2)


func _hp(v) -> float:
	if v == null or not is_instance_valid(v):
		return -1.0
	var h = v.get("hp")
	return float(h) if typeof(h) == TYPE_FLOAT else -1.0


func _ground_y(p: Vector3) -> float:
	var space = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 2, 0), p - Vector3(0, 400, 0), MASK_WORLD)
	var hit: Dictionary = space.intersect_ray(q)
	return float(hit["position"].y) if not hit.is_empty() else _ground


static func _seg_dist(a: Vector3, b: Vector3, p: Vector3) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.000001:
		return a.distance_to(p)
	var s := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return (a + ab * s).distance_to(p)


# A small quadcopter: dark body, four arms, four spinning discs, a warhead
# tube under the body. About 0.5 m across.
func _build() -> void:
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.13, 0.14, 0.13)
	dark.roughness = 0.8
	var olive := StandardMaterial3D.new()
	olive.albedo_color = Color(0.3, 0.33, 0.24)
	var blur := StandardMaterial3D.new()
	blur.albedo_color = Color(0.1, 0.1, 0.1, 0.35)
	blur.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.14, 0.06, 0.22)
	body.mesh = bm
	body.material_override = dark
	add_child(body)
	var tube := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.035
	tm.bottom_radius = 0.035
	tm.height = 0.26
	tube.mesh = tm
	tube.material_override = olive
	tube.rotation = Vector3(PI * 0.5, 0, 0)
	tube.position = Vector3(0, -0.06, -0.02)
	add_child(tube)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var arm := MeshInstance3D.new()
			var am := BoxMesh.new()
			am.size = Vector3(0.025, 0.018, 0.25)
			arm.mesh = am
			arm.material_override = dark
			arm.position = Vector3(sx * 0.09, 0.0, sz * 0.09)
			arm.rotation = Vector3(0, PI * 0.25 * sx * sz, 0)
			add_child(arm)
			var rotor := MeshInstance3D.new()
			var rm := CylinderMesh.new()
			rm.top_radius = 0.09
			rm.bottom_radius = 0.09
			rm.height = 0.004
			rotor.mesh = rm
			rotor.material_override = blur
			rotor.position = Vector3(sx * 0.17, 0.03, sz * 0.17)
			add_child(rotor)
			_rotors.append(rotor)
	for c in get_children():
		if c is GeometryInstance3D:
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
