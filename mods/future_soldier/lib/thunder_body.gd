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
#   DOWN        shot down: falls, burns, blows up on the ground (v0.15)
#
# Damage (v0.15): hp, hit by enemy fire through ctl (lib/thunder.gd): smoke
# below half, heads home below hp_rtb_k, falls at 0.
# Weapon bay (as the real one, docs/thunder-model-research.md): one flank
# door a side, hinged along its top edge, swings up and out (gull wing);
# then a launcher slides out under it with that side's two Hellfires (outer
# and inner). The controller opens the side's door while laying the laser;
# the round drops off the launcher; launcher in and door shut after the
# hold. Rounds still aboard show on the launchers.
# EO/IR ball under the chin: slews to what the controller is engaging
# (ctl.sensor_target), else watches the station, else looks ahead.
#
# The model is models/thunder.json (tools/thunder_mesh.py): textured
# airframe, props about their hubs, doors about their hinges, launchers, a
# Hellfire, the sensor yoke and ball; frame +z to the nose. Godot's forward
# is -Z, so the model hangs under a node turned half round.

enum { PARKED, LIFT, CONVERT, CRUISE, ORBIT, RETURN, HOVER_IN, DESCEND, DOWN, HOLD }
const STATE_NAME := ["PARKED", "LIFT", "CONVERT", "CRUISE", "ORBIT", "RETURN", "HOVER_IN", "DESCEND", "DOWN", "HOLD"]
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
var hellfires := 0          # rounds left in the internal bays (2 a side)
var hp := 100.0
var tally := {"fired": 0, "hits": 0, "kills": 0}   # this airframe's Hellfires (unit card)
var flare_salvos := 0       # countermeasure salvos left (helicopter.gd FLARE_SALVOS 2)
# Player modes (unit card): orbit the station or hover over it; weapons
# "auto" (fire at will), "orders" (player targets only), "hold" (safe);
# auto_rearm: out of Hellfires, fly home, rearm and go back to station.
var orbit_on := true
var weapons := "auto"
var auto_rearm := true
var _resume := Vector3.INF   # station to go back to after an auto rearm
var _resume_orbit := true
var orbit_t := 0.0          # seconds settled in ORBIT (weapons wait for orbit_settle)
var air_t := 0.0            # seconds since this take-off (Hellfire grace)
var _rearm_t := 0.0
var _yaw_rate := 0.0        # smoothed, for bank
var _smoke_t := 0.0
var _down_spin := 0.0
var _doors: Array = []      # Node3D hinge per door
var _door_k: Array = []     # 0 shut .. 1 open (door swings over 0..0.55, launcher slides over 0.45..1)
var _door_hold: Array = []  # seconds left held open
var _door_axis: Array = []  # hinge axis (model frame), a positive angle opens
var _door_base: Array = []  # hinge basis when shut
var _door_of: Array = []    # bay i -> its door
var _launchers: Array = []  # Node3D per door (model doors only)
var _launch_rest: Array = []
var _launch_out: Array = []
var _rounds: Array = []     # MeshInstance3D per bay: the round still aboard
var _sensor_yaw: Node3D = null
var _sensor_pitch: Node3D = null
var _model_bays: Array = [] # models/thunder.json bays: round centres, launcher out
var _gear: Array = []       # Node3D per leg: folds aft about its pivot's x
var _gear_k := 1.0          # 1 down .. 0 stowed

# Stand-in doors (no model: _stand_in), one per bay under the belly: hinge
# x (outer edge), belly y at the door's centre, z, length, width. Order
# L-fwd, R-fwd, L-aft, R-aft, as bay() and the Hellfires.
const DOORS := [[0.40, 0.127, 0.75, 0.56, 0.34], [-0.40, 0.127, 0.75, 0.56, 0.34], [0.40, 0.162, 0.08, 0.56, 0.34], [-0.40, 0.162, 0.08, 0.56, 0.34]]
const BAYS := [[0.23, 0.0, 0.75], [-0.23, 0.0, 0.75], [0.23, 0.03, 0.08], [-0.23, 0.03, 0.08]]

var _vel := Vector3.ZERO
var _yaw := 0.0
var _bank := 0.0
var _pitch := 0.0
var _nacelle := 1.0         # 1 = props up (hover), 0 = props forward (cruise)
var _prop_spin := 0.0       # 0..1 of full rpm
var _orbit_a := 0.0
var _orbit_dir := 1.0       # +1 / -1: the way round it joined the orbit
var _turn := 0.0            # yaw rate now (rad/s), eased: heading never snaps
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
	hellfires = carry()
	flare_salvos = int(B.get("flare_salvos", 2))
	hp = max_hp()
	name = "FI_Thunder"
	_build(model_data)


func place() -> void:
	global_position = home
	_ground = home.y
	_yaw = 0.0
	_turn = 0.0
	_pose(0.0)


func endurance() -> float:
	return float(B.get("endurance_s", 1200.0))


func carry() -> int:
	return int(B.get("hellfires", 4))


func velocity_now() -> Vector3:
	return _vel


func max_hp() -> float:
	return float(B.get("hp", 100.0))


func alive() -> bool:
	return state != DOWN


# Enemy fire (lib/thunder.gd decides who hits). Returns true if this one
# brought it down.
func take_hit(amount: float, _from: Vector3) -> bool:
	if state == DOWN:
		return false
	hp -= amount
	if hp <= 0.0:
		hp = 0.0
		state = DOWN
		_down_spin = randf_range(-2.5, 2.5)
		return true
	if hp < max_hp() * float(B.get("hp_rtb_k", 0.4)) and state in [CRUISE, ORBIT, CONVERT, HOLD]:
		# home to repair, then back to station (as an auto rearm does)
		if auto_rearm and station != Vector3.INF and _resume == Vector3.INF:
			_resume = station
			_resume_orbit = orbit_on
		state = RETURN
		if ctl != null:
			ctl.note(self, "damaged, returning to base")
	return false


# Bay i's door (each side's door serves both its rounds): open it and hold
# it open `hold` seconds; open = door up and launcher out.
func open_door(i: int, hold: float) -> void:
	var k := _door_index(i)
	if k >= 0:
		_door_hold[k] = maxf(float(_door_hold[k]), hold)


func door_open(i: int) -> bool:
	var k := _door_index(i)
	return k >= 0 and float(_door_k[k]) >= 0.95


func _door_index(i: int) -> int:
	if i < 0 or _door_of.is_empty():
		return -1
	var k: int = int(_door_of[mini(i, _door_of.size() - 1)])
	return k if k < _doors.size() else -1


# Where round i leaves the aircraft, and which way is out of that bay.
# Model: round i's place on its launcher (fired L-outer, R-outer, L-inner,
# R-inner), wherever the launcher is now. Out is down and a little outboard,
# clear of the open door.
func bay(i: int) -> Array:
	var xf: Transform3D = _model.global_transform
	var local: Vector3
	if i >= 0 and i < _rounds.size() and _rounds[i] != null:
		var r: Node3D = _rounds[i]
		local = r.get_parent().position + r.position
	else:
		var bays: Array = _model_bays if not _model_bays.is_empty() else B.get("bays", BAYS)
		var b: Array = bays[clampi(i, 0, bays.size() - 1)]
		local = Vector3(float(b[0]), float(b[1]), float(b[2]))
	var out := (xf.basis * Vector3(signf(local.x) * 0.25, -1, 0)).normalized()
	return [xf * local, out]


func word() -> String:
	return STATE_NAME[state]


# Datalink: a sensor only while airborne.
func flying() -> bool:
	return state != PARKED and state != DOWN


func sensing() -> bool:
	return state == ORBIT or state == CRUISE or state == CONVERT or state == RETURN or state == HOLD


# Steady enough to fire: settled in its orbit (no shots on the way out or
# while converting, which made it twitch).
func weapons_ready() -> bool:
	return (state == ORBIT or state == HOLD) and orbit_t >= float(B.get("orbit_settle_s", 6.0))


func busy_landing() -> bool:
	return state == HOVER_IN or state == DESCEND


# Fly to a point and orbit it. From the ground this launches.
func go(at: Vector3) -> bool:
	if state == DOWN:
		return false
	if fuel < float(B.get("min_launch_fuel_s", 120.0)):
		return false
	_resume = Vector3.INF   # a new order replaces any auto return-to-station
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
	if state == PARKED or state == DESCEND or state == DOWN:
		return false
	_resume = Vector3.INF   # the player's recall: it stays down once landed
	if state == LIFT:
		state = DESCEND
		return true
	state = RETURN
	return true


# Unit card: orbit on/off. Off: slow down and hover over the station; on:
# fly out from the hover and circle it again.
func set_orbit(on: bool) -> String:
	orbit_on = on
	if on and state == HOLD:
		state = CONVERT
	elif not on and state in [ORBIT, CRUISE]:
		state = HOLD
	return "%s: %s." % [callsign, "orbiting" if on else "hovering over the point"]


# Unit card: stop right here and hover (takes off first when parked).
func hover_here() -> String:
	if state == DOWN or busy_landing():
		return ""
	var p := global_position
	orbit_on = false
	if state == PARKED:
		if not go(Vector3(p.x, _ground, p.z)):
			return "%s: not enough fuel." % callsign
		return "%s: taking off to hover." % callsign
	station = Vector3(p.x, _ground, p.z)
	state = HOLD
	return "%s: hovering here." % callsign


# Out of Hellfires with auto rearm on: home, rearm, then back to station.
func rearm_run() -> bool:
	if not auto_rearm or not flying() or busy_landing() or state == RETURN or station == Vector3.INF:
		return false
	var back := station
	var was_orbit := orbit_on
	if not recall():
		return false
	_resume = back
	_resume_orbit = was_orbit
	return true


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	if state == DOWN:
		_fall(delta)
		return
	var p := global_position
	var settled: bool = state == ORBIT or (state == HOLD and _nacelle > 0.9 and _flat(station - global_position).length() < 8.0)
	orbit_t = orbit_t + delta if settled else 0.0
	air_t = 0.0 if state == PARKED else air_t + delta
	if hp < max_hp() * 0.5 and state != PARKED:
		_smoke_t -= delta
		if _smoke_t <= 0.0:
			_smoke_t = 0.15
			_puff(p, 0.6, Color(0.25, 0.25, 0.25, 0.6))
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
		if fuel <= float(B.get("reserve_s", 90.0)) and state in [CRUISE, ORBIT, CONVERT, HOLD]:
			state = RETURN
			if ctl != null:
				ctl.note(self, "fuel low, returning")
	match state:
		PARKED:
			fuel = minf(endurance(), fuel + delta * float(B.get("refuel_rate", 10.0)))
			# repair on the pad: repair_hp_s a second (full in about 50 s)
			if hp < max_hp():
				hp = minf(max_hp(), hp + delta * float(B.get("repair_hp_s", 2.0)))
				if hp >= max_hp() and ctl != null:
					ctl.note(self, "repaired")
			if hellfires < carry() or flare_salvos < int(B.get("flare_salvos", 2)):
				_rearm_t += delta
				if _rearm_t >= float(B.get("rearm_s", 30.0)):
					_rearm_t = 0.0
					hellfires = carry()
					flare_salvos = int(B.get("flare_salvos", 2))
					if ctl != null:
						ctl.note(self, "rearmed (%d Hellfires)" % hellfires)
			if _resume != Vector3.INF and hellfires >= carry() and hp >= max_hp() * float(B.get("resume_hp_k", 0.9)) and fuel >= float(B.get("min_launch_fuel_s", 120.0)):
				var back := _resume
				orbit_on = _resume_orbit
				_resume = Vector3.INF
				if go(back) and ctl != null:
					ctl.note(self, "rearmed, back to station")
			_vel = Vector3.ZERO
			nac_want = 1.0
		LIFT:
			nac_want = 1.0
			want = Vector3(0, float(B.get("climb_mps", 5.0)), 0)
			if p.y - _ground >= float(B.get("transition_agl_m", 25.0)):
				if station == Vector3.INF:
					state = HOVER_IN
				elif not orbit_on and _flat(station - p).length() < float(B.get("hover_in_m", 90.0)):
					state = HOLD
				else:
					state = CONVERT
		CONVERT:
			nac_want = 0.0
			var to := _flat(station - p)
			if to.length() < 1.0:
				to = Vector3(-sin(_yaw), 0, -cos(_yaw))
			want = to.normalized() * cruise * clampf(1.0 - _nacelle * 0.8, 0.2, 1.0)
			want.y = _climb_to(p, _ground + alt)
			if not orbit_on and _flat(station - p).length() < float(B.get("hover_in_m", 90.0)):
				state = HOLD
			elif _nacelle <= 0.05:
				state = CRUISE
		CRUISE:
			nac_want = 0.0
			var r: float = float(B.get("orbit_r_m", 70.0))
			var to := _flat(station - p)
			want = to.normalized() * cruise if to.length() > 0.1 else Vector3.ZERO
			want.y = _climb_to(p, maxf(_ground, station.y) + alt)
			if not orbit_on and to.length() <= float(B.get("hover_in_m", 90.0)):
				state = HOLD
			elif orbit_on and to.length() <= r * 1.1:
				state = ORBIT
				_orbit_a = atan2(p.x - station.x, p.z - station.z)
				# go round the way it is already heading, not always one way
				var tangent := Vector3(cos(_orbit_a), 0, -sin(_orbit_a))
				_orbit_dir = 1.0 if tangent.dot(Vector3(-sin(_yaw), 0, -cos(_yaw))) >= 0.0 else -1.0
		ORBIT:
			nac_want = 0.0
			var r: float = float(B.get("orbit_r_m", 70.0))
			var v: float = float(B.get("orbit_mps", 24.0))
			_orbit_a += _orbit_dir * v / r * delta
			# chase a point a little ahead on the circle: a steady turn
			var lead: float = _orbit_a + _orbit_dir * float(B.get("orbit_lead_rad", 0.45))
			var aim := station + Vector3(sin(lead), 0, cos(lead)) * r
			var to := _flat(aim - p)
			want = to.normalized() * v if to.length() > 0.1 else Vector3.ZERO
			want.y = _climb_to(p, maxf(_ground, station.y) + alt)
		HOLD:
			# VTOL hover over the station: slow, convert, hold the point
			nac_want = 1.0
			var to := _flat(station - p)
			var s: float = clampf(to.length() * 0.35, 0.0, cruise * 0.6)
			want = to.normalized() * s if to.length() > 0.1 else Vector3.ZERO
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

	# heading: turns towards where it wants to go at a limited, eased rate
	# (hover: hover_yaw_dps; wing-borne: what max_bank allows at this speed)
	var face := _flat(want)
	if state == LIFT and station != Vector3.INF:
		face = _flat(station - p)    # turns to its heading while climbing
	_steer(face, delta)
	# wing-borne it flies along its nose; in the hover it can slide any way
	var want_h := _flat(want)
	var fwd := Vector3(-sin(_yaw), 0, -cos(_yaw))
	var flat_want := want_h.lerp(fwd * want_h.length(), 1.0 - _nacelle)
	var k: float = 1.0 - exp(-float(B.get("agility", 1.2)) * delta)
	_vel = _vel.lerp(Vector3(flat_want.x, want.y, flat_want.z), k)
	if state != PARKED:
		var np := p + _vel * delta
		# never into the ground (except taking off and landing)
		if state != DESCEND and state != LIFT and np.y < _ground + 3.0:
			np.y = _ground + 3.0
			_vel.y = maxf(_vel.y, 0.0)
		global_position = np

	# attitude: bank into the turn it is making, pitch with the climb
	var flat := Vector2(_vel.x, _vel.z)
	_yaw_rate = _turn
	var max_bank: float = float(B.get("max_bank", 0.75))
	var bank_want := clampf(atan(_turn * flat.length() / 9.81), -max_bank, max_bank) * (1.0 - _nacelle)
	_bank = lerpf(_bank, bank_want, 1.0 - exp(-2.5 * delta))
	var pitch_want := clampf(atan2(_vel.y, maxf(flat.length(), 4.0)), -0.35, 0.35) * (1.0 - _nacelle)
	_pitch = lerpf(_pitch, pitch_want, 1.0 - exp(-2.0 * delta))
	_pose(delta)


# Yaw towards `face` (a flat direction; zero: hold the heading). The turn
# rate is capped (hover_yaw_dps in the hover, a max_bank turn when
# wing-borne) and eased (yaw_accel), and a target nearly behind keeps the
# turn going the way it already is: the nose can't flip back and forth.
func _steer(face: Vector3, delta: float) -> void:
	var want_rate := 0.0
	if face.length() > 0.5:
		var err := wrapf(atan2(-face.x, -face.z) - _yaw, -PI, PI)
		if absf(err) > 2.6 and absf(_turn) > 0.02:
			err = absf(err) * signf(_turn)
		var spd := Vector2(_vel.x, _vel.z).length()
		var rate_wing: float = 9.81 * tan(float(B.get("max_bank", 0.75))) / maxf(spd, 8.0)
		var rate_hover: float = deg_to_rad(float(B.get("hover_yaw_dps", 40.0)))
		var rate_max: float = lerpf(rate_hover, rate_wing, 1.0 - _nacelle)
		want_rate = clampf(err * float(B.get("yaw_gain", 1.2)), -rate_max, rate_max)
	_turn = move_toward(_turn, want_rate, float(B.get("yaw_accel", 0.6)) * delta)
	_yaw = wrapf(_yaw + _turn * delta, -PI, PI)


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
	_pose_doors(delta)
	_pose_gear(delta)
	_pose_sensor(delta)


# Shot down: no lift, tumbles, burns, blows up where it lands.
func _fall(delta: float) -> void:
	_vel.y -= 9.81 * delta
	_vel.x *= 1.0 - 0.3 * delta
	_vel.z *= 1.0 - 0.3 * delta
	_yaw += _down_spin * delta
	_bank = lerpf(_bank, 0.9 * signf(_down_spin), delta)
	_pitch = lerpf(_pitch, -0.5, delta)
	_prop_spin = move_toward(_prop_spin, 0.15, delta * 0.4)
	var p := global_position
	_smoke_t -= delta
	if _smoke_t <= 0.0:
		_smoke_t = 0.06
		_puff(p, 1.0, Color(0.12, 0.12, 0.12, 0.8))
	var np := p + _vel * delta
	_ground_t -= delta
	if _ground_t <= 0.0:
		_ground_t = 0.1
		_ground = _ground_y(p)
	if np.y <= _ground + 0.4:
		var g = api.get_game()
		if g != null and g.has_method("on_explosion"):
			g.on_explosion(Vector3(np.x, _ground + 0.4, np.z), team, Vector3.UP, 1.6, 0, 0.0, true, false, randi(), false, Color(1.0, 0.6, 0.3), false)
		if ctl != null:
			ctl.on_lost(self)
		queue_free()
		return
	global_position = np
	_pose(delta)


func _puff(at: Vector3, girth: float, tint: Color) -> void:
	var g = api.get_game()
	if g != null and g.has_method("spawn_trail_puff"):
		g.spawn_trail_puff(at, girth, tint, 2.5)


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
	var mat = ctl.material() if ctl != null else null
	_model.add_child(_part("Airframe", "airframe", d["airframe"], mat))
	var i := 0
	for pr in d.get("props", []):
		var hub_a: Array = pr["hub"]
		var hub := Vector3(float(hub_a[0]), float(hub_a[1]), float(hub_a[2]))
		var back: float = float(pr["pivot_back"]) if pr.has("pivot_back") else float(B.get("tilt_pivot_back_m", 0.35)) / sc
		var tilt := Node3D.new()
		tilt.name = "Tilt%d" % i
		tilt.position = hub - Vector3(0, 0, back)   # pivot inside the nacelle, behind the hub
		_model.add_child(tilt)
		var spin := Node3D.new()
		spin.name = "Prop%d" % i
		spin.position = Vector3(0, 0, back)
		tilt.add_child(spin)
		spin.add_child(_part("Blades", "prop%d" % i, pr, mat))
		if pr.has("pod"):
			var pod := _part("Nacelle", "pod%d" % i, pr["pod"], mat)
			pod.position = Vector3(0, 0, back)
			tilt.add_child(pod)
		else:
			tilt.add_child(_nacelle_pod(back, sc))
		_tilts.append(tilt)
		_spins.append(spin)
		_spin_dir.append(float(pr.get("spin", 1)))
		i += 1
	_build_sensor(d, mat)
	_build_gear(d, mat)
	if d.has("doors"):
		_build_doors(d, mat)
	else:
		_build_box_doors()


func _part(nm: String, key: String, data: Dictionary, mat) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = ctl.mesh_of(key, data) if ctl != null else null
	mi.material_override = mat
	return mi


# The GLB's props sit on the wing's leading edge with no pod behind them, so
# a tilted-up prop looked detached. A short pod tilts with each prop: it
# runs back from the hub (down into the wing in hover, along the chord in
# cruise). Nacelle grey, a shade under the airframe's.
func _nacelle_pod(back: float, sc: float) -> MeshInstance3D:
	var length: float = float(B.get("nacelle_len_m", 0.45)) / sc
	var r: float = float(B.get("nacelle_r_m", 0.12)) / sc
	var cm := CylinderMesh.new()
	cm.top_radius = r * 0.8     # +y of the cylinder: the hub end after the turn below
	cm.bottom_radius = r
	cm.height = length
	cm.radial_segments = 20
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.name = "Nacelle"
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.33, 0.34, 0.35)
	m.roughness = float(B.get("roughness", 0.6))
	m.metallic = float(B.get("metallic", 0.2))
	m.disable_receive_shadows = true
	mi.material_override = m
	mi.rotation.x = PI * 0.5    # cylinder +y -> tilt +z (towards the hub)
	mi.position = Vector3(0, 0, back - length * 0.5)
	return mi


# EO/IR ball under the chin: the yoke yaws about the mount, the ball pitches
# about pitch_at and looks along its +z (see _pose_sensor).
func _build_sensor(d: Dictionary, mat) -> void:
	var s = d.get("sensor")
	if typeof(s) != TYPE_DICTIONARY:
		return
	var m: Array = s["mount"]
	var pa: Array = s.get("pitch_at", [0.0, -0.13, 0.0])
	_sensor_yaw = Node3D.new()
	_sensor_yaw.name = "SensorYaw"
	_sensor_yaw.position = Vector3(float(m[0]), float(m[1]), float(m[2]))
	_model.add_child(_sensor_yaw)
	_sensor_yaw.add_child(_part("Yoke", "sensor_yoke", s["yoke"], mat))
	_sensor_pitch = Node3D.new()
	_sensor_pitch.name = "SensorPitch"
	_sensor_pitch.position = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
	_sensor_yaw.add_child(_sensor_pitch)
	_sensor_pitch.add_child(_part("Ball", "sensor_ball", s["ball"], mat))
	_sensor_pitch.rotation.x = 0.25


# Weapon bay from the model: a gull-wing door a side (mesh about its hinge,
# opens about its axis), a launcher a side that slides out under it, and a
# Hellfire on the launcher per round. Bay i is on launcher i % 2, slot i / 2
# (outer first): fired L-outer, R-outer, L-inner, R-inner.
func _build_doors(d: Dictionary, mat) -> void:
	for dd in d["doors"]:
		var k := _doors.size()
		var h: Array = dd["hinge"]
		var hinge := Node3D.new()
		hinge.name = "Door%d" % k
		hinge.position = Vector3(float(h[0]), float(h[1]), float(h[2]))
		_model.add_child(hinge)
		var door := _part("Skin", "door%d" % k, dd, mat)
		door.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hinge.add_child(door)
		var ax: Array = dd["axis"]
		_door_axis.append(Vector3(float(ax[0]), float(ax[1]), float(ax[2])).normalized())
		_door_base.append(Basis.IDENTITY)
		_doors.append(hinge)
		_door_k.append(0.0)
		_door_hold.append(0.0)
	var lns: Array = d.get("launchers", [])
	for ln in lns:
		var k := _launchers.size()
		var o: Array = ln["origin"]
		var ov: Array = ln["out"]
		var node := _part("Launcher%d" % k, "launcher%d" % k, ln, mat)
		var rest := Vector3(float(o[0]), float(o[1]), float(o[2]))
		node.position = rest
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_model.add_child(node)
		_launchers.append(node)
		_launch_rest.append(rest)
		_launch_out.append(Vector3(float(ov[0]), float(ov[1]), float(ov[2])))
	_model_bays = d.get("bays", [])
	var hf = d.get("hellfire")
	for i in _model_bays.size():
		var k: int = i % 2
		_door_of.append(mini(k, _doors.size() - 1))
		if typeof(hf) != TYPE_DICTIONARY or k >= _launchers.size():
			_rounds.append(null)
			continue
		var slots: Array = lns[k]["rounds"]
		var s: Array = slots[mini(floori(i / 2.0), slots.size() - 1)]
		var r := _part("Round%d" % i, "hellfire", hf, mat)
		r.position = Vector3(float(s[0]), float(s[1]), float(s[2]))
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_launchers[k].add_child(r)
		_rounds.append(r)


# Door k swings over the first 55% of its travel, then its launcher slides
# out (two-stage, as the real bay); closing runs it backwards. Rounds fired
# are hidden (the Hellfire node has dropped from that place).
func _pose_doors(delta: float) -> void:
	var rate: float = 1.0 / maxf(0.1, float(B.get("door_s", 0.45)))
	var open_rad: float = float(B.get("door_open_rad", 1.65))
	var two_stage := not _launchers.is_empty()
	for k in _doors.size():
		_door_hold[k] = maxf(0.0, float(_door_hold[k]) - delta)
		var want: float = 1.0 if float(_door_hold[k]) > 0.0 else 0.0
		var kk: float = move_toward(float(_door_k[k]), want, rate * delta)
		_door_k[k] = kk
		var swing: float = smoothstep(0.0, 0.55, kk) if two_stage else smoothstep(0.0, 1.0, kk)
		_doors[k].basis = _door_base[k] * Basis(_door_axis[k], open_rad * swing)
		if k < _launchers.size():
			_launchers[k].position = _launch_rest[k] + _launch_out[k] * smoothstep(0.45, 1.0, kk)
	if not _rounds.is_empty():
		var gone: int = carry() - hellfires
		for i in _rounds.size():
			if _rounds[i] != null:
				_rounds[i].visible = i >= gone


# The EO/IR ball looks at what the controller is engaging (ctl.sensor_target:
# the round in flight's target, else the one it is laying on or ordered
# onto), else at the station it is flying to; parked or with nothing to
# watch it looks ahead and a little down. Slews at sensor_slew_rads.
func _pose_sensor(delta: float) -> void:
	if _sensor_yaw == null:
		return
	var yaw_want := 0.0
	var pitch_want := 0.25
	var aim := Vector3.INF
	if state != PARKED and state != DOWN:
		if ctl != null and ctl.has_method("sensor_target"):
			aim = ctl.sensor_target(self)
		if aim == Vector3.INF and station != Vector3.INF:
			aim = station
	if aim != Vector3.INF:
		var dv: Vector3 = _model.global_transform.affine_inverse() * aim - _sensor_yaw.position
		var flat := Vector2(dv.x, dv.z).length()
		if flat > 0.01 or absf(dv.y) > 0.01:
			yaw_want = atan2(dv.x, dv.z)
			pitch_want = clampf(atan2(-dv.y, flat), -0.3, 1.55)
	var step: float = float(B.get("sensor_slew_rads", 2.0)) * delta
	var dy := wrapf(yaw_want - _sensor_yaw.rotation.y, -PI, PI)
	_sensor_yaw.rotation.y = wrapf(_sensor_yaw.rotation.y + clampf(dy, -step, step), -PI, PI)
	_sensor_pitch.rotation.x = move_toward(_sensor_pitch.rotation.x, pitch_want, step)


# Tricycle gear (models/thunder.json gear): one node per leg at its fold
# pivot; folds aft into the belly once clear of the ground.
func _build_gear(d: Dictionary, mat) -> void:
	var i := 0
	for g in d.get("gear", []):
		var pv: Array = g["pivot"]
		var leg := _part("Gear%d" % i, "gear%d" % i, g, mat)
		leg.position = Vector3(float(pv[0]), float(pv[1]), float(pv[2]))
		_model.add_child(leg)
		_gear.append(leg)
		i += 1


# Gear down on the pad, taking off and landing below gear_agl_m; up
# otherwise. Folds over gear_s, hidden once stowed (it lies in the belly).
func _pose_gear(delta: float) -> void:
	if _gear.is_empty():
		return
	var agl := global_position.y - _ground
	var down: bool = state == PARKED or ((state == LIFT or state == DESCEND or state == HOVER_IN) and agl < float(B.get("gear_agl_m", 10.0)))
	_gear_k = move_toward(_gear_k, 1.0 if down else 0.0, delta / maxf(0.2, float(B.get("gear_s", 2.0))))
	var a: float = float(B.get("gear_fold_rad", 1.75)) * smoothstep(0.0, 1.0, 1.0 - _gear_k)
	for leg in _gear:
		leg.rotation.x = a
		leg.visible = _gear_k > 0.02


# Stand-in doors (no model): one per bay under the belly, hinged at its
# outer edge; the door swings its inner edge down. A dark panel behind it
# is the bay, seen when it opens.
func _build_box_doors() -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.37, 0.40, 0.38)
	skin.roughness = float(B.get("roughness", 0.6))
	skin.metallic = float(B.get("metallic", 0.2))
	skin.disable_receive_shadows = true
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.04, 0.04, 0.045)
	var slope: float = float(B.get("belly_slope", 0.0525))
	for d in DOORS:
		var x: float = float(d[0])          # hinge: the door's outer edge
		var y: float = float(d[1])          # belly height at the door's centre
		var z: float = float(d[2])
		var length: float = float(d[3])
		var w: float = float(d[4])
		var side: float = signf(x)
		var cav := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(w * 0.94, 0.004, length * 0.94)
		cav.mesh = cm
		cav.material_override = dark
		cav.position = Vector3(x - side * w * 0.5, y - 0.006, z)
		cav.rotation.x = slope
		_model.add_child(cav)
		var hinge := Node3D.new()
		hinge.position = Vector3(x, y - 0.012, z)
		_model.add_child(hinge)
		var door := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(w, 0.015, length)
		door.mesh = bm
		door.material_override = skin
		door.position = Vector3(-side * w * 0.5, 0, 0)
		door.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hinge.add_child(door)
		_door_of.append(_doors.size())
		_door_axis.append(Vector3(0, 0, side))
		_door_base.append(Basis(Vector3.RIGHT, slope))
		_doors.append(hinge)
		_door_k.append(0.0)
		_door_hold.append(0.0)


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
	_build_box_doors()
