extends Node3D
# Datalink AR overlay, drawn through walls:
#   grey translucent box + grey edges around every shown unit
#   blue wireframe skeleton on friendlies, red on tracked enemies
#   the game's own x-ray silhouette (soldier.set_xray) on tracked enemies
#   a one-line HUD readout
#
# Everything is one ArrayMesh rebuilt each frame from packed arrays (no
# per-vertex calls), unshaded, vertex-coloured, no depth test. Lines are
# camera-facing ribbons sized in pixels so they stay readable at any zoom.

var api = null
var B: Dictionary = {}

var _mesh := ArrayMesh.new()
var _mi := MeshInstance3D.new()
var _mat := StandardMaterial3D.new()
var _hud: Label = null
var _skel: Dictionary = {}    # body id -> {"s": Skeleton3D, "par": PackedInt32Array, "head": int} or {}
var _xray: Dictionary = {}    # enemy id -> [body, was_on]

var _v := PackedVector3Array()
var _c := PackedColorArray()
var _cam_pos := Vector3.ZERO
var _px_per_m := 0.001        # world metres per screen pixel at 1 m (perspective)
var _ortho_px := 0.0          # world metres per pixel (orthographic), 0 = perspective

var _friend_col := Color(0.25, 0.62, 1.0, 0.95)
var _enemy_col := Color(1.0, 0.22, 0.16, 0.95)
var _edge_col := Color(0.72, 0.72, 0.72, 0.85)
var _fill_col := Color(0.72, 0.72, 0.72, 0.14)
var _xray_tint := Color(1.0, 0.25, 0.2, 0.6)

const FACES := [[0, 2, 6, 4], [1, 3, 7, 5], [0, 1, 5, 4], [2, 3, 7, 6], [0, 1, 3, 2], [4, 5, 7, 6]]


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance
	name = "FutureSoldierDatalink"
	_friend_col = _col(B.get("friend_limb"), _friend_col)
	_enemy_col = _col(B.get("enemy_limb"), _enemy_col)
	_xray_tint = _col(B.get("xray_tint"), _xray_tint)
	var g: float = float(B.get("box_grey", 0.72))
	_edge_col = Color(g, g, g, float(B.get("edge_alpha", 0.85)))
	_fill_col = Color(g, g, g, float(B.get("box_alpha", 0.14)))

	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.vertex_color_use_as_albedo = true
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.no_depth_test = true
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.render_priority = 100
	_mi.mesh = _mesh
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.ignore_occlusion_culling = true
	_mi.extra_cull_margin = 16384.0
	add_child(_mi)

	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	_hud = Label.new()
	_hud.position = Vector2(14, 96)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_theme_font_size_override("font_size", 14)
	_hud.add_theme_color_override("font_color", Color(0.55, 0.8, 1.0))
	_hud.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_hud.add_theme_constant_override("outline_size", 4)
	layer.add_child(_hud)


func set_hud(text: String) -> void:
	if _hud != null:
		_hud.text = text


func clear() -> void:
	_mesh.clear_surfaces()


func draw(friends: Array, enemies: Array, cam) -> void:
	_mesh.clear_surfaces()
	if cam == null or not is_instance_valid(cam):
		return
	_v.clear()
	_c.clear()
	_cam_pos = cam.global_position
	var vh: float = maxf(1.0, cam.get_viewport().get_visible_rect().size.y)
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		_ortho_px = cam.size / vh
	else:
		_ortho_px = 0.0
		_px_per_m = 2.0 * tan(deg_to_rad(cam.fov) * 0.5) / vh
	var cap: int = int(B.get("max_units", 90))
	var n := 0
	for f in friends:
		if n >= cap:
			break
		if _unit(f, _friend_col):
			n += 1
	for e in enemies:
		if n >= cap:
			break
		if _unit(e, _enemy_col):
			n += 1
	if _v.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_COLOR] = _c
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh.surface_set_material(0, _mat)


# Turn the game's x-ray silhouette on for exactly these enemies.
func sync_xray(enemies: Array, on: bool) -> void:
	var want := {}
	if on:
		for e in enemies:
			if is_instance_valid(e) and e.has_method("set_xray"):
				want[e.get_instance_id()] = e
	for id in _xray.keys():
		if not want.has(id):
			var rec: Array = _xray[id]
			var e = rec[0]
			if is_instance_valid(e) and not rec[1]:
				e.set_xray(false, _xray_tint)
			_xray.erase(id)
	for id in want.keys():
		if _xray.has(id):
			continue
		var e = want[id]
		var was = e.get("_xray_on")
		_xray[id] = [e, typeof(was) == TYPE_BOOL and was]
		e.set_xray(true, _xray_tint)


func release() -> void:
	sync_xray([], false)
	clear()


# ---------------------------------------------------------------------------

func _unit(body, limb: Color) -> bool:
	if body == null or not is_instance_valid(body):
		return false
	var hull = body.get("hull_body")
	if typeof(hull) == TYPE_OBJECT and is_instance_valid(hull):
		return false   # riding inside a vehicle
	var xf: Transform3D = body.global_transform
	var inv: Transform3D = xf.affine_inverse()
	var lo := Vector3(-0.3, 0.0, -0.3)
	var hi := Vector3(0.3, 1.8, 0.3)
	var sk: Dictionary = _skeleton_of(body)
	var pts := PackedVector3Array()
	if not sk.is_empty():
		var s = sk["s"]
		var sx: Transform3D = s.global_transform
		var nb: int = s.get_bone_count()
		pts.resize(nb)
		for i in nb:
			pts[i] = sx * s.get_bone_global_pose(i).origin
		if nb > 0:
			lo = inv * pts[0]
			hi = lo
			for p in pts:
				var l: Vector3 = inv * p
				lo = Vector3(minf(lo.x, l.x), minf(lo.y, l.y), minf(lo.z, l.z))
				hi = Vector3(maxf(hi.x, l.x), maxf(hi.y, l.y), maxf(hi.z, l.z))
			lo -= Vector3(0.16, 0.1, 0.16)
			hi += Vector3(0.16, 0.26, 0.16)   # Head bone sits at the neck; leave room for the helmet
	_box(xf, lo, hi)
	if not pts.is_empty():
		var par: PackedInt32Array = sk["par"]
		for i in par.size():
			var p: int = par[i]
			if p >= 0:
				_seg(pts[p], pts[i], float(B.get("limb_px", 2.6)), limb)
		var h: int = sk["head"]
		if h >= 0:
			_head(pts[h] + xf.basis.y.normalized() * 0.12, limb)
	return true


func _skeleton_of(body) -> Dictionary:
	if _skel.size() > 400:
		_skel.clear()
	var id: int = body.get_instance_id()
	var sk = _skel.get(id)
	if sk != null:
		if sk.is_empty() or is_instance_valid(sk["s"]):
			return sk
	var s = body.find_child("GeneralSkeleton", true, false)
	if s == null or not (s is Skeleton3D):
		var found = body.find_children("*", "Skeleton3D", true, false)
		s = found[0] if found.size() > 0 else null
	var rec := {}
	if s != null:
		var par := PackedInt32Array()
		var nb: int = s.get_bone_count()
		par.resize(nb)
		for i in nb:
			par[i] = s.get_bone_parent(i)
		rec = {"s": s, "par": par, "head": s.find_bone("Head")}
	_skel[id] = rec
	return rec


func _width(at: Vector3, px: float) -> float:
	if _ortho_px > 0.0:
		return _ortho_px * px
	return maxf(0.006, _cam_pos.distance_to(at) * _px_per_m * px)


func _seg(a: Vector3, b: Vector3, px: float, col: Color) -> void:
	var mid := (a + b) * 0.5
	var side := (b - a).cross(mid - _cam_pos)
	var l := side.length()
	if l < 0.000001:
		return
	side *= (_width(mid, px) * 0.5) / l
	_quad(a - side, a + side, b + side, b - side, col)


func _head(c: Vector3, col: Color) -> void:
	# small camera-facing diamond for the head
	var to_cam := (_cam_pos - c).normalized()
	var right := to_cam.cross(Vector3.UP)
	if right.length_squared() < 0.0001:
		right = Vector3.RIGHT
	right = right.normalized() * 0.11
	var up := right.cross(to_cam).normalized() * 0.11
	var px: float = float(B.get("limb_px", 2.6))
	_seg(c + up, c + right, px, col)
	_seg(c + right, c - up, px, col)
	_seg(c - up, c - right, px, col)
	_seg(c - right, c + up, px, col)


func _box(xf: Transform3D, lo: Vector3, hi: Vector3) -> void:
	var c := PackedVector3Array()
	c.resize(8)
	for i in 8:
		var l := Vector3(hi.x if (i & 1) != 0 else lo.x, hi.y if (i & 2) != 0 else lo.y, hi.z if (i & 4) != 0 else lo.z)
		c[i] = xf * l
	if _fill_col.a > 0.0:
		for f in FACES:
			_quad(c[f[0]], c[f[1]], c[f[2]], c[f[3]], _fill_col)
	var px: float = float(B.get("edge_px", 1.4))
	for i in 8:
		for bit in [1, 2, 4]:
			if (i & bit) == 0:
				_seg(c[i], c[i | bit], px, _edge_col)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_v.append(a); _v.append(b); _v.append(c)
	_v.append(a); _v.append(c); _v.append(d)
	for k in 6:
		_c.append(col)


func _col(v, fallback: Color) -> Color:
	if typeof(v) == TYPE_ARRAY and v.size() >= 3:
		return Color(float(v[0]), float(v[1]), float(v[2]), float(v[3]) if v.size() > 3 else 1.0)
	return fallback
