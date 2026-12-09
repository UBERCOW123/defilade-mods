extends Node3D
# Enemy fire at a Thunder (v0.15): one shoulder-launched SAM or RPG round in
# flight, launched by lib/thunder_threat.gd. The mod's own projectile (the
# Thunder isn't a game vehicle, so the game's own missiles can't home on it).
#
#   sam   the game's MANPADS (sam_missile.gd SPEC 0, 9M336 Verba, air probe
#         2026-12-08): ejected at 22 m/s for 0.24 s, boost 90 m/s2 for
#         0.85 s, sustain 14.5 m/s2 for 2.4 s, then coasts; top 96 m/s;
#         proportional navigation N 4 under a 16 g limit; IR seeker with a
#         0.66 rad cone that every burning flare in view gets one chance
#         (seduce 0.33) to pull it off; a pulled-off missile bursts within
#         FLARE_FUSE 3.2 m of its flare. Fuse 4 m, lethal 2.4 m; damage 72% of
#         the Thunder's hp (falling off past lethal), crit 22% for x1.55.
#   rpg   unguided: fired at where the Thunder will be, with the shooter's
#         spread; slight drop; proximity fuse rpg_fuse_m; self-destructs in
#         the air after rpg_life_s (as the real round does)
#
# A fuse inside its radius hits the Thunder (Thunder.take_hit); any burst is
# the game's own explosion effect. Smoke trail from the game's trail puffs.

const MASK_WORLD := 9

var api = null
var B: Dictionary = {}
var ctl = null
var kind := "rpg"
var target = null      # thunder_body
var shooter = null
var team := 0

var _vel := Vector3.ZERO
var _speed := 0.0
var _t := 0.0
var _puff_t := 0.0
var _done := false
var _phase := 0         # sam: 0 eject, 1 boost, 2 sustain, 3 coast
var _decoy = null       # sam: [flare salvo, index] it was pulled onto
var _offered: Dictionary = {}
var _closest := INF


func setup(a, balance: Dictionary, controller, k: String, thunder, by, t_team: int) -> void:
	api = a
	B = balance
	ctl = controller
	kind = k
	target = thunder
	shooter = by
	team = t_team
	name = "FI_Incoming_" + k
	_build()


func launch(from: Vector3) -> void:
	global_position = from
	var aim: Vector3 = target.global_position
	if kind == "rpg":
		_speed = float(B.get("rpg_mps", 115.0))
		var tgo: float = from.distance_to(aim) / _speed
		aim += target.velocity_now() * tgo
		var dir := (aim - from).normalized()
		var spread: float = float(B.get("rpg_spread", 0.035))
		dir = dir.rotated(Vector3.UP, randfn(0.0, spread)).rotated(dir.cross(Vector3.UP).normalized(), randfn(0.0, spread))
		_vel = dir * _speed
	else:
		_vel = (aim - from).normalized() * float(B.get("sam_eject_mps", 22.0))
		if ctl != null:
			ctl.incoming.append(self)
	_face()


# Seconds until it reaches its Thunder at the present closing speed (INF if
# opening or pulled onto a flare). The Thunder drops flares at flare_ttg_s.
func ttg() -> float:
	if kind != "sam" or _decoy != null or target == null or not is_instance_valid(target):
		return INF
	var rel: Vector3 = target.global_position - global_position
	var closing: float = -rel.normalized().dot(target.velocity_now() - _vel)
	return rel.length() / closing if closing > 1.0 else INF


func _physics_process(delta: float) -> void:
	if _done or delta <= 0.0:
		return
	_t += delta
	var p := global_position
	var life: float = float(B.get("sam_life_s", 8.0)) if kind == "sam" else float(B.get("rpg_life_s", 4.5))
	if _t > life:
		_burst(p, false)
		return
	var live: bool = target != null and is_instance_valid(target) and target.alive()
	if kind == "sam":
		_fly_sam(delta, live)
	else:
		_vel.y -= float(B.get("rpg_drop", 3.0)) * delta
	var np := p + _vel * delta
	_puff_t -= delta
	if _puff_t <= 0.0:
		_puff_t = 0.04
		if kind != "sam" or _phase >= 1:
			_trail(p)
	# pulled onto a flare: bursts near it
	if _decoy != null:
		var fp = _flare_pos()
		if fp == null or _seg_dist(p, np, fp) <= float(B.get("sam_flare_fuse_m", 3.2)):
			_burst(np if fp == null else fp, false)
			return
	elif live:
		var tp: Vector3 = target.global_position
		var dmin: float = _seg_dist(p, np, tp)
		var fuse: float = float(B.get("sam_fuse_m", 4.0)) if kind == "sam" else float(B.get("rpg_fuse_m", 2.5))
		if dmin <= fuse:
			# a proximity fuse fires on the way past: burst at the closest point
			_closest = dmin
			_burst(tp, true)
			return
	var q := PhysicsRayQueryParameters3D.create(p, np, MASK_WORLD)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and _t > 0.3:
		_burst(hit["position"], false)
		return
	global_position = np
	_face()


func _fly_sam(delta: float, live: bool) -> void:
	var eject_t: float = float(B.get("sam_eject_t", 0.24))
	var boost_t: float = float(B.get("sam_boost_t", 0.85))
	var sus_t: float = float(B.get("sam_sustain_t", 2.4))
	_phase = 0 if _t < eject_t else (1 if _t < eject_t + boost_t else (2 if _t < eject_t + boost_t + sus_t else 3))
	var sp: float = _vel.length()
	match _phase:
		0:
			_vel.y -= float(B.get("sam_eject_sag", 4.0)) * delta
			return
		1:
			sp += float(B.get("sam_boost_a", 90.0)) * delta
		2:
			sp += float(B.get("sam_sustain_a", 14.5)) * delta
		3:
			sp -= float(B.get("sam_drag", 0.0016)) * sp * sp * delta
	sp = clampf(sp, 5.0, float(B.get("sam_mps", 96.0)))
	var dir: Vector3 = _vel.normalized()
	var aim = null
	var aim_v := Vector3.ZERO
	if _decoy == null and live:
		_look_for_flares(dir)
	if _decoy != null:
		aim = _flare_pos()
	elif live:
		aim = target.global_position
		aim_v = target.velocity_now()
	if aim != null:
		# proportional navigation: a = N * closing speed * LOS rate, capped at g_lim
		var r: Vector3 = aim - global_position
		var vr: Vector3 = aim_v - _vel
		var r2: float = maxf(r.length_squared(), 1.0)
		var omega: Vector3 = r.cross(vr) / r2
		var closing: float = maxf(-r.normalized().dot(vr), 10.0)
		var acc: Vector3 = float(B.get("sam_nav", 4.0)) * closing * omega.cross(r.normalized())
		acc -= dir * acc.dot(dir)
		var lim: float = float(B.get("sam_g_lim", 16.0)) * 9.81
		if acc.length() > lim:
			acc = acc.normalized() * lim
		# far off the nose (just launched, or passed): turn straight at it
		if dir.angle_to(r.normalized()) > 0.6:
			acc = (r.normalized() - dir * r.normalized().dot(dir)).normalized() * lim
		dir = (dir * sp + acc * delta).normalized()
	_vel = dir * sp


# IR seeker: each burning flare inside the seeker cone and reach gets one
# chance to pull the missile off its Thunder.
func _look_for_flares(dir: Vector3) -> void:
	if ctl == null:
		return
	var fov: float = float(B.get("sam_fov", 0.6632))
	var reach: float = float(B.get("sam_seeker_m", 190.0))
	var seduce: float = float(B.get("sam_seduce", 0.33))
	var p := global_position
	var look: Vector3 = (target.global_position - p).normalized()
	for salvo in ctl.flares:
		if not is_instance_valid(salvo):
			continue
		for it in salvo.positions_burning():
			var key := "%d:%d" % [salvo.get_instance_id(), int(it[0])]
			if _offered.has(key):
				continue
			var fp: Vector3 = it[1]
			var to := fp - p
			if to.length() > reach or look.angle_to(to.normalized()) > fov:
				continue
			_offered[key] = true
			if randf() < seduce:
				_decoy = [salvo, int(it[0])]
				return


func _flare_pos():
	if _decoy == null or not is_instance_valid(_decoy[0]):
		return null
	for it in _decoy[0].positions_burning():
		if int(it[0]) == int(_decoy[1]):
			return it[1]
	return null


func _face() -> void:
	if _vel.length() > 0.1:
		look_at(global_position + _vel, Vector3.UP if absf(_vel.normalized().y) < 0.98 else Vector3.FORWARD)


func _burst(at: Vector3, on_target: bool) -> void:
	_done = true
	var g = api.get_game()
	if g != null and g.has_method("on_explosion"):
		g.on_explosion(at, team, Vector3.UP, float(B.get("burst_fx_size", 0.8)), 0, 0.0, false, true, randi(), false, Color(1.0, 0.7, 0.4), false)
	if on_target and target != null and is_instance_valid(target) and ctl != null:
		var dmg: float
		if kind == "sam":
			dmg = float(B.get("sam_damage_k", 0.72)) * target.max_hp()
			var lethal: float = float(B.get("sam_lethal_m", 2.4))
			var fuse: float = float(B.get("sam_fuse_m", 4.0))
			if _closest > lethal:
				dmg *= lerpf(1.0, float(B.get("sam_edge_k", 0.35)), clampf((_closest - lethal) / maxf(fuse - lethal, 0.1), 0.0, 1.0))
			if randf() < float(B.get("sam_crit", 0.22)):
				dmg *= float(B.get("sam_crit_k", 1.55))
		else:
			dmg = float(B.get("rpg_damage", 60.0))
		ctl.hit(target, dmg, global_position, kind, shooter)
	elif kind == "sam" and _decoy != null and ctl != null and target != null and is_instance_valid(target):
		ctl.note(target, "flares decoyed a SAM")
	queue_free()


func _trail(at: Vector3) -> void:
	var g = api.get_game()
	if g != null and g.has_method("spawn_trail_puff"):
		g.spawn_trail_puff(at, 0.5 if kind == "sam" else 0.4, Color(0.82, 0.82, 0.8, 0.5), 1.6)


static func _seg_dist(a: Vector3, b: Vector3, p: Vector3) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.000001:
		return a.distance_to(p)
	var s := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return (a + ab * s).distance_to(p)


func _build() -> void:
	var body := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04 if kind == "sam" else 0.05
	cm.bottom_radius = cm.top_radius
	cm.height = 1.4 if kind == "sam" else 0.9
	body.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.25, 0.28, 0.22)
	body.material_override = m
	body.rotation.x = PI * 0.5
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(body)
	var flame := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.3
	flame.mesh = sm
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(2.8, 1.6, 0.6)
	flame.material_override = fm
	flame.position = Vector3(0, 0, cm.height * 0.55)
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flame)
