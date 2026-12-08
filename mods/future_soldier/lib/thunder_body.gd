extends Node3D
# One Thunder VTOL UAV (v0.14): the mod's own aircraft, like the AT strike
# drones (lib/at_drone_body.gd). Not in game.vehicles or game.drones: no game
# AI flies, targets or deletes it. lib/thunder.gd owns it and gives orders.
#
# Tilt-rotor: two wingtip props that point up to hover and forward to fly.
#
#   PARKED      on the ground at home, props still; refuels to full
#   LIFT        props up (nacelle 1), straight up to transition_agl_m
#   CONVERT     accelerates forward while the props tilt down to cruise
#   CRUISE      wing-borne flight to the station at alt_agl_m
#   ORBIT       banked circle of orbit_r_m round the station: the sensor
#               platform for the Eagle Eye datalink (lib/datalink.gd uses
#               it as a UAV with sight_m)
#   RETURN      cruise home (ordered, or fuel below reserve_s)
#   HOVER_IN    slows over home while the props tilt back up
#   DESCEND     vertical landing, then PARKED
#
# The model is models/thunder.json (tools/thunder_mesh.py): airframe + two
# props stored about their hubs, frame +z to the nose. Godot's forward is -Z,
# so the model hangs under a node turned half round.

enum { PARKED, LIFT, CONVERT, CRUISE, ORBIT, RETURN, HOVER_IN, DESCEND }
const STATE_NAME := ["PARKED", "LIFT", "CONVERT", "CRUISE", "ORBIT", "RETURN", "HOVER_IN", "DESCEND"]
const MASK_WORLD := 9

var api = null
var B: Dictionary = {}
var ctl = null
var team := 0
var callsign := "THUNDER"
var state := PARKED
var home := Vector3.ZERO
var station := Vector3.INF
var fuel := 0.0             # seconds of flight left
var jammed := false         # read by the datalink (never set yet)
var flights := 0

var _vel := Vector3.ZERO
var _yaw := 0.0
var _bank := 0.0
var _pitch := 0.0
var _nacelle := 1.0         # 1 = props up (hover), 0 = props forward (cruise)
var _prop_spin := 0.0       # 0..1 of full rpm
var _orbit_a := 0.0
var _ground := 0.0
var _ground_t := 0.0
var _model: Node3D = null
var _tilts: Array = []      # Node3D per prop: tilts about the span axis
var _spins: Array = []      # Node3D per prop: spins about its local z
var _spin_dir: Array = []


func setup(a, balance: Dictionary, controller, t_team: int, at: Vector3, model_data) -> void:
	api = a
	B = balance
	ctl = controller
	team = t_team
	home = at
	fuel = endurance()
	name = "FI_Thunder"
	_build(model_data)


func place() -> void:
	global_position = home
	_ground = home.y
	_yaw = 0.0
	_pose(0.0)


func endurance() -> float:
	return float(B.get("endurance_s", 1200.0))


func word() -> String:
	return STATE_NAME[state]


# Datalink: a sensor only while airborne.
func flying() -> bool:
	return state != PARKED


func sensing() -> bool:
	return state == ORBIT or state == CRUISE or state == CONVERT or state == RETURN


func busy_landing() -> bool:
	return state == HOVER_IN or state == DESCEND


# Fly to a point and orbit it. From the ground this launches.
func go(at: Vector3) -> bool:
	if fuel < float(B.get("min_launch_fuel_s", 120.0)):
		return false
	station = at
	match state:
		PARKED:
			state = LIFT
			flights += 1
		LIFT, CONVERT:
			pass
		_:
			state = CRUISE if _nacelle < 0.5 else CONVERT
	return true


func recall() -> bool:
	if state == PARKED or state == DESCEND:
		return false
	if state == LIFT:
		state = DESCEND
		return true
	state = RETURN
	return true


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	var p := global_position
	_ground_t -= delta
	if _ground_t <= 0.0:
		_ground_t = 0.25
		_ground = _ground_y(p)
	var cruise: float = float(B.get("cruise_mps", 30.0))
	var alt: float = float(B.get("alt_agl_m", 60.0))
	var want := Vector3.ZERO
	var nac_want := _nacelle
	if state != PARKED:
		fuel -= delta
		if fuel <= float(B.get("reserve_s", 90.0)) and state in [CRUISE, ORBIT, CONVERT]:
			state = RETURN
			if ctl != null:
				ctl.note(self, "fuel low, returning")
	match state:
		PARKED:
			fuel = minf(endurance(), fuel + delta * float(B.get("refuel_rate", 10.0)))
			_vel = Vector3.ZERO
			nac_want = 1.0
		LIFT:
			nac_want = 1.0
			want = Vector3(0, float(B.get("climb_mps", 5.0)), 0)
			if p.y - _ground >= float(B.get("transition_agl_m", 25.0)):
				state = CONVERT if station != Vector3.INF else HOVER_IN
		CONVERT:
			nac_want = 0.0
			var to := _flat(station - p)
			if to.length() < 1.0:
				to = Vector3(-sin(_yaw), 0, -cos(_yaw))
			want = to.normalized() * cruise * clampf(1.0 - _nacelle * 0.8, 0.2, 1.0)
			want.y = _climb_to(p, _ground + alt)
			if _nacelle <= 0.05:
				state = CRUISE
		CRUISE:
			nac_want = 0.0
			var r: float = float(B.get("orbit_r_m", 70.0))
			var to := _flat(station - p)
			want = to.normalized() * cruise if to.length() > 0.1 else Vector3.ZERO
			want.y = _climb_to(p, maxf(_ground, station.y) + alt)
			if to.length() <= r * 1.1:
				state = ORBIT
				_orbit_a = atan2(p.x - station.x, p.z - station.z)
		ORBIT:
			nac_want = 0.0
			var r: float = float(B.get("orbit_r_m", 70.0))
			var v: float = float(B.get("orbit_mps", 24.0))
			_orbit_a += v / r * delta
			var aim := station + Vector3(sin(_orbit_a), 0, cos(_orbit_a)) * r
			var to := _flat(aim - p)
			want = to.normalized() * v if to.length() > 0.1 else Vector3.ZERO
			want.y = _climb_to(p, maxf(_ground, station.y) + alt)
		RETURN:
			nac_want = 0.0
			var to := _flat(home - p)
			want = to.normalized() * cruise if to.length() > 0.1 else Vector3.ZERO
			want.y = _climb_to(p, maxf(_ground, home.y) + alt)
			if to.length() <= float(B.get("hover_in_m", 90.0)):
				state = HOVER_IN
		HOVER_IN:
			nac_want = 1.0
			var to := _flat(home - p)
			var s: float = clampf(to.length() * 0.35, 0.0, cruise * 0.6)
			want = to.normalized() * s if to.length() > 0.1 else Vector3.ZERO
			want.y = _climb_to(p, maxf(_ground, home.y) + float(B.get("transition_agl_m", 25.0)))
			if to.length() < 2.0 and _nacelle > 0.95 and _vel.length() < 2.0:
				state = DESCEND
		DESCEND:
			nac_want = 1.0
			var to := _flat(home - p)
			want = to * 0.8
			var h := p.y - home.y
			want.y = -clampf(h * 0.5, 0.6, float(B.get("descend_mps", 3.0)))
			if h <= 0.05:
				p.y = home.y
				global_position = p
				state = PARKED
				if ctl != null:
					ctl.note(self, "landed, refuelling")

	# props tilt at a fixed rate; spin up whenever off the ground
	var tilt_rate: float = 1.0 / maxf(0.5, float(B.get("tilt_s", 6.0)))
	_nacelle = move_toward(_nacelle, nac_want, tilt_rate * delta)
	_prop_spin = move_toward(_prop_spin, 0.0 if state == PARKED else 1.0, delta * 0.5)

	var k: float = 1.0 - exp(-float(B.get("agility", 1.2)) * delta)
	_vel = _vel.lerp(want, k)
	if state != PARKED:
		var np := p + _vel * delta
		# never into the ground (except taking off and landing)
		if state != DESCEND and state != LIFT and np.y < _ground + 3.0:
			np.y = _ground + 3.0
			_vel.y = maxf(_vel.y, 0.0)
		global_position = np

	# attitude: heading follows the flight path when moving, bank into turns
	var flat := Vector2(_vel.x, _vel.z)
	var yaw_was := _yaw
	if flat.length() > 1.5:
		_yaw = lerp_angle(_yaw, atan2(-_vel.x, -_vel.z), 1.0 - exp(-3.0 * delta))
	var yaw_rate := wrapf(_yaw - yaw_was, -PI, PI) / delta
	var bank_want := clampf(atan(yaw_rate * flat.length() / 9.81), -0.6, 0.6) * (1.0 - _nacelle)
	_bank = lerpf(_bank, bank_want, 1.0 - exp(-2.5 * delta))
	var pitch_want := clampf(atan2(_vel.y, maxf(flat.length(), 4.0)), -0.35, 0.35) * (1.0 - _nacelle)
	_pitch = lerpf(_pitch, pitch_want, 1.0 - exp(-2.0 * delta))
	_pose(delta)


func _climb_to(p: Vector3, y: float) -> float:
	return clampf((y - p.y) * 0.6, -float(B.get("descend_mps", 3.0)) * 2.0, float(B.get("climb_mps", 5.0)))


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


func _pose(delta: float) -> void:
	basis = Basis.from_euler(Vector3(_pitch, _yaw, _bank), EULER_ORDER_YXZ)
	var tilt: float = -PI * 0.5 * _nacelle
	var rate: float = TAU * float(B.get("prop_rps", 7.0)) * _prop_spin
	for i in _tilts.size():
		_tilts[i].rotation.x = tilt
		_spins[i].rotate_object_local(Vector3(0, 0, 1), rate * delta * float(_spin_dir[i]))


func _ground_y(p: Vector3) -> float:
	var space = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1, 0), p - Vector3(0, 600, 0), MASK_WORLD)
	var hit: Dictionary = space.intersect_ray(q)
	return float(hit["position"].y) if not hit.is_empty() else _ground


# ---------------------------------------------------------------------------
# Model

func _build(d) -> void:
	_model = Node3D.new()
	_model.name = "Model"
	_model.rotation.y = PI   # model +z (nose) -> Godot -Z (forward)
	var sc: float = float(B.get("span_m", 4.4)) / float(d.get("span_m", 4.4)) if typeof(d) == TYPE_DICTIONARY else 1.0
	_model.scale = Vector3.ONE * sc
	add_child(_model)
	if typeof(d) != TYPE_DICTIONARY:
		_stand_in()
		return
	var air := MeshInstance3D.new()
	air.name = "Airframe"
	air.mesh = ctl.mesh_of("airframe", d["airframe"]) if ctl != null else null
	air.material_override = ctl.material() if ctl != null else null
	_model.add_child(air)
	var back: float = float(B.get("tilt_pivot_back_m", 0.35)) / sc
	var i := 0
	for pr in d.get("props", []):
		var hub_a: Array = pr["hub"]
		var hub := Vector3(float(hub_a[0]), float(hub_a[1]), float(hub_a[2]))
		var tilt := Node3D.new()
		tilt.name = "Tilt%d" % i
		tilt.position = hub - Vector3(0, 0, back)   # pivot inside the nacelle, behind the hub
		_model.add_child(tilt)
		var spin := Node3D.new()
		spin.name = "Prop%d" % i
		spin.position = Vector3(0, 0, back)
		tilt.add_child(spin)
		var mi := MeshInstance3D.new()
		mi.mesh = ctl.mesh_of("prop%d" % i, pr)
		mi.material_override = ctl.material()
		spin.add_child(mi)
		_tilts.append(tilt)
		_spins.append(spin)
		_spin_dir.append(float(pr.get("spin", 1)))
		i += 1


# No models/thunder.json: a box airframe so it still flies and can be tested.
func _stand_in() -> void:
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.47, 0.49, 0.5)
	var parts := [[Vector3(0, 0.35, 0), Vector3(0.5, 0.45, 3.2)], [Vector3(0, 0.5, 0.3), Vector3(4.4, 0.08, 0.7)]]
	for pt in parts:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = pt[1]
		mi.mesh = bm
		mi.position = pt[0]
		mi.material_override = grey
		_model.add_child(mi)
	for sx in [-1.0, 1.0]:
		var tilt := Node3D.new()
		tilt.position = Vector3(sx * 2.2, 0.5, 0.4)
		_model.add_child(tilt)
		var spin := Node3D.new()
		spin.position = Vector3(0, 0, 0.35)
		tilt.add_child(spin)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.0, 0.12, 0.03)
		mi.mesh = bm
		mi.material_override = grey
		spin.add_child(mi)
		_tilts.append(tilt)
		_spins.append(spin)
		_spin_dir.append(sx)
