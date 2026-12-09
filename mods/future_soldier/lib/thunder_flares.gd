extends Node3D
# One flare salvo from a Thunder (v0.17), after the game's own
# (res://scripts/weapons/heli_flares.gd, air probe 2026-12-08): COUNT 8
# flares, GAP 0.085 s apart, thrown out at EJECT_V 18 m/s down and to the
# side (EJECT_SPREAD 0.22), DRAG 0.85, falling to TERMINAL 12 m/s, burning
# BURN 4.2 s. The mod's own node: the game's salvo reads its aircraft's
# helicopter state. lib/thunder_incoming.gd asks positions_burning() to see
# which flares its seeker can be pulled onto.

var api = null
var B: Dictionary = {}
var team := 0

var _pos: PackedVector3Array = []
var _vel: PackedVector3Array = []
var _born: PackedFloat32Array = []
var _glows: Array = []
var _t := 0.0
var _emitted := 0
var _src = null
var _side := 1.0
var _puff_t := 0.0


func setup(a, cfg: Dictionary, t_team: int, aircraft) -> void:
	api = a
	B = cfg
	team = t_team
	_src = aircraft
	name = "FI_Flares"


func count() -> int:
	return int(B.get("flare_count", 8))


func burn_s() -> float:
	return float(B.get("flare_burn_s", 4.2))


# [index, position] of every flare still burning.
func positions_burning() -> Array:
	var out := []
	for i in _pos.size():
		if _t - _born[i] < burn_s():
			out.append([i, _pos[i]])
	return out


func burning() -> bool:
	return _emitted < count() or not positions_burning().is_empty()


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	var gap: float = float(B.get("flare_gap_s", 0.085))
	while _emitted < count() and _t >= _emitted * gap:
		_emit()
	var drag: float = float(B.get("flare_drag", 0.85))
	var term: float = float(B.get("flare_terminal_mps", 12.0))
	_puff_t -= delta
	var puff: bool = _puff_t <= 0.0
	if puff:
		_puff_t = 0.08
	var g = api.get_game()
	for i in _pos.size():
		var age: float = _t - _born[i]
		var v: Vector3 = _vel[i]
		v -= v * minf(1.0, drag * delta)
		v.y = maxf(v.y - 9.81 * delta, -term)
		_vel[i] = v
		_pos[i] = _pos[i] + v * delta
		var on: bool = age < burn_s()
		var gl: MeshInstance3D = _glows[i]
		gl.visible = on
		gl.position = _pos[i] - global_position
		gl.scale = Vector3.ONE * (1.0 - 0.6 * clampf(age / burn_s(), 0.0, 1.0))
		if on and puff and g != null and g.has_method("spawn_trail_puff"):
			g.spawn_trail_puff(_pos[i], 0.35, Color(0.92, 0.92, 0.9, 0.55), 2.2)
	if _emitted >= count() and positions_burning().is_empty():
		queue_free()


func _emit() -> void:
	var p: Vector3 = global_position
	var base := Vector3.ZERO
	var basis := Basis.IDENTITY
	if _src != null and is_instance_valid(_src):
		p = _src.global_position
		base = _src.velocity_now()
		basis = _src.global_transform.basis
	# heli_flares.gd EJECT (0.78, -0.52, 0.34) in the aircraft frame: out to
	# the side, down, a little back; alternate sides
	_side = -_side
	var e := Vector3(0.78 * _side, -0.52, 0.34).normalized()
	var spread: float = float(B.get("flare_spread", 0.22))
	e = (e + Vector3(randfn(0.0, spread), randfn(0.0, spread), randfn(0.0, spread))).normalized()
	var v: Vector3 = base + (basis * e) * float(B.get("flare_eject_mps", 18.0))
	_pos.append(p)
	_vel.append(v)
	_born.append(_t)
	var gl := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.35
	sm.height = 0.7
	gl.mesh = sm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(4.0, 3.2, 2.0)   # over-bright, like the game's flame colours
	gl.material_override = m
	gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gl)
	gl.top_level = false
	_glows.append(gl)
	_emitted += 1
