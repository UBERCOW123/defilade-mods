extends RefCounted
# Suppressors on every Future Infantry weapon.
#
# What a suppressor on a supersonic 6.8 mm rifle really does: the muzzle
# report drops (still loud, ~130 dB+) and the flash all but goes, but the
# bullet's own supersonic crack is untouched. Troops under fire still know
# they are being shot at; what they lose is WHERE from. Past a few tens of
# metres a suppressed shooter is hard to place by ear, and the crack
# arriving from the bullet's path points them the wrong way.
#
# In the game:
#   flash   the class copy's muzzle_energy / muzzle_scale are cut (boost
#           class_mult; always on: the cans are fitted)
#   report  an enemy soldier who just HEARD one of our men fire (his brain's
#           _heard_at / _heard_dir changed and the direction points at a man
#           of ours who fired in the last moment) beyond quiet_m either does
#           not place him (the hearing is undone, chance rising with range)
#           or places him with a bearing error of up to blur_deg
#   crack   an enemy whose far-fire sense was just set by our rounds
#           (far_at / far_dir) gets a bearing error of up to crack_blur_deg;
#           he still knows he is under fire and still takes cover
# Suppression itself is untouched: rounds landing near still pin.

var api = null
var B: Dictionary = {}

var stats := {"heard": 0, "masked": 0, "blurred": 0, "crack_blurred": 0}

var _t := 0.0
var _next := 0.0
var _base: Dictionary = {}   # enemy id -> {"ha", "hd", "fa", "fd"}
var _team := 0


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance


func reset() -> void:
	_base.clear()


func tick(delta: float, members: Array, enemies: Array, team: int) -> void:
	_t += delta
	if _t < _next:
		return
	_next = _t + float(B.get("period_s", 0.1))
	_team = team
	var now_ms := _gnow()
	var recent := int(B.get("fired_within_ms", 450))
	var fired := []
	for m in members:
		if not is_instance_valid(m):
			continue
		var ms = m.get("fired_ms")
		if typeof(ms) == TYPE_INT and now_ms - int(ms) <= recent:
			fired.append(m)
	var listen := float(B.get("listen_m", 260.0))
	var listen2 := listen * listen
	var c := _centroid(members)
	for e in enemies:
		if not is_instance_valid(e) or e.global_position.distance_squared_to(c) > listen2:
			continue
		var br = e.get_node_or_null("Brain")
		if br == null:
			continue
		var id: int = e.get_instance_id()
		var ha = br.get("_heard_at")
		var hd = br.get("_heard_dir")
		var fa = br.get("far_at")
		var fd = br.get("far_dir")
		var was = _base.get(id)
		if was != null and not fired.is_empty():
			if _differs(ha, was["ha"]) and typeof(hd) == TYPE_VECTOR3:
				_on_heard(br, e, hd, was, fired)
			if _differs(fa, was["fa"]) and typeof(fd) == TYPE_VECTOR3:
				_on_crack(br, e, fd, fired)
		_base[id] = {"ha": br.get("_heard_at"), "hd": br.get("_heard_dir"), "fa": br.get("far_at"), "fd": br.get("far_dir")}


func _on_heard(br, e, dir: Vector3, was: Dictionary, fired: Array) -> void:
	var src = _source(e, dir, fired)
	if src == null:
		return
	stats["heard"] += 1
	var d: float = e.global_position.distance_to(src.global_position)
	var quiet := float(B.get("quiet_m", 25.0))
	if d <= quiet:
		return
	var p_mask := clampf((d - quiet) / float(B.get("mask_full_m", 110.0)), 0.0, float(B.get("mask_max", 0.8)))
	if randf() < p_mask:
		br.set("_heard_at", was["ha"])
		if typeof(was["hd"]) == TYPE_VECTOR3:
			br.set("_heard_dir", was["hd"])
		stats["masked"] += 1
		return
	var blur := deg_to_rad(float(B.get("blur_deg", 35.0))) * clampf(d / 100.0, 0.3, 1.0)
	br.set("_heard_dir", dir.rotated(Vector3.UP, randf_range(-blur, blur)))
	stats["blurred"] += 1


func _on_crack(br, e, dir: Vector3, fired: Array) -> void:
	var src = _source(e, dir, fired)
	if src == null:
		return
	var d: float = e.global_position.distance_to(src.global_position)
	if d <= float(B.get("quiet_m", 25.0)):
		return
	var blur := deg_to_rad(float(B.get("crack_blur_deg", 20.0)))
	br.set("far_dir", dir.rotated(Vector3.UP, randf_range(-blur, blur)))
	stats["crack_blurred"] += 1


# The man of ours who fired that this bearing points at (or null).
func _source(e, dir: Vector3, fired: Array):
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length() < 0.01:
		return null
	flat = flat.normalized()
	var best = null
	var best_dot := cos(deg_to_rad(float(B.get("match_deg", 22.0))))
	for m in fired:
		var to: Vector3 = m.global_position - e.global_position
		to.y = 0.0
		if to.length() < 0.5:
			continue
		var dot := flat.dot(to.normalized())
		if dot > best_dot:
			best_dot = dot
			best = m
	return best


func _centroid(list: Array) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for m in list:
		if is_instance_valid(m):
			c += m.global_position
			n += 1
	return c / float(n) if n > 0 else c


func _differs(a, b) -> bool:
	return typeof(a) != typeof(b) or a != b


# The game's own millisecond clock (fired_ms, _heard_at), learned by main.gd.
func _gnow() -> int:
	return Time.get_ticks_msec() + int(Engine.get_meta("fs_gclock_off", 0))
