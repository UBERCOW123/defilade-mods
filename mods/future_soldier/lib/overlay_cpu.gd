extends Node3D
# OLD CPU RENDERER (v0.12, before the GPU overlay), kept only as an A/B test:
# Settings > Overlay renderer > CPU (old). lib/overlay.gd owns and drives it.
# Datalink AR overlay, drawn through walls:
#   grey translucent box + grey edges around every shown unit
#   blue wireframe skeleton on friendlies, red on tracked enemies, orange on
#   flankers, with a line from each man tasked onto a flanker
#   the game's own x-ray silhouette (soldier.set_xray) on tracked enemies,
#   by default only while the camera cannot see them (keeps their texture)
#   casualties (enemies downed or killed while tracked): a very faint box
#   with a red X, no skeleton, fading out
#   a faint red marker at the last known position of each stale track
#   (older than the live window: we know where he was, not where he is)
#   a one-line HUD readout
#
# Bones are read in the skeleton's skeleton_updated signal: the game poses
# soldiers with its own SkeletonModifier3D (soldier._pose), and outside that
# signal get_bone_global_pose() returns the pose from BEFORE the modifier,
# which is what made v0.1 wireframes drift from the models.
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
var ui_layer: CanvasLayer = null   # HUD layer, also holds the tactics panel
var _skel: Dictionary = {}    # body id -> {"b", "s", "par", "head", "local", "cb"} or {"b"}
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
var _flank_col := Color(1.0, 0.68, 0.1, 0.95)
var _task_col := Color(1.0, 0.68, 0.1, 0.55)

const FACES := [[0, 2, 6, 4], [1, 3, 7, 5], [0, 1, 5, 4], [2, 3, 7, 6], [0, 1, 3, 2], [4, 5, 7, 6]]


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance
	name = "FutureSoldierDatalink"
	_friend_col = _col(B.get("friend_limb"), _friend_col)
	_enemy_col = _col(B.get("enemy_limb"), _enemy_col)
	_xray_tint = _col(B.get("xray_tint"), _xray_tint)
	_flank_col = _col(B.get("flank_limb"), _flank_col)
	_task_col = _col(B.get("task_line"), _task_col)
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
	ui_layer = layer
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


# enemies: live tracks only. flank: enemy id -> true;
# tasks: [[shooter, enemy], ...]; ghosts: [[last known pos, 0..1 age], ...]
# proof: [[from, to, colour], ...] observer-to-enemy lines (the F8 proof view)
func draw(friends: Array, enemies: Array, cam, flank: Dictionary = {}, tasks: Array = [], ghosts: Array = [], dead: Array = [], vehicles: Array = [], proof: Array = []) -> void:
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
		var col := _flank_col if flank.has(e.get_instance_id()) else _enemy_col
		if _unit(e, col):
			n += 1
	var lpx: float = float(B.get("edge_px", 1.4))
	for t in tasks:
		var a = t[0]
		var b = t[1]
		if is_instance_valid(a) and is_instance_valid(b):
			_seg(a.chest_position(), b.chest_position(), lpx, _task_col)
	for pl in proof:
		_seg(pl[0], pl[1], float(B.get("proof_px", 1.8)), pl[2])
	for gh in ghosts:
		_ghost(gh[0], float(gh[1]), lpx)
	for d in dead:
		_casualty(d[0], d[1], float(d[2]), lpx)
	for vm in vehicles:
		_vehicle(vm[0], bool(vm[1]), bool(vm[2]), lpx)
	if _v.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_COLOR] = _c
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh.surface_set_material(0, _mat)


# Turn the game's x-ray silhouette on for these enemies. mode: "Off",
# "Always", or "Behind cover only" (only while the camera's line to the
# enemy's chest is blocked by world/roof geometry, so seen enemies keep
# their normal texture).
func sync_xray(enemies: Array, mode: String, cam) -> void:
	var want := {}
	if mode != "Off":
		var space = null
		var from := Vector3.ZERO
		if mode != "Always" and cam != null and is_instance_valid(cam):
			space = cam.get_world_3d().direct_space_state
			from = cam.global_position
		for e in enemies:
			if not is_instance_valid(e) or not e.has_method("set_xray"):
				continue
			if space != null:
				var q := PhysicsRayQueryParameters3D.create(from, e.chest_position(), 9)
				if space.intersect_ray(q).is_empty():
					continue   # in plain view: keep the texture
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
	sync_xray([], "Off", null)
	clear()
	for id in _skel.keys():
		_forget(id)
	_skel.clear()


# ---------------------------------------------------------------------------

func _unit(body, limb: Color) -> bool:
	if body == null or not is_instance_valid(body):
		return false
	var hull = body.get("hull_body")
	if typeof(hull) == TYPE_OBJECT and is_instance_valid(hull):
		return false   # riding inside a vehicle
	var xf: Transform3D = _shown(body)
	var sk: Dictionary = _skeleton_of(body)
	var pts := _bone_points(sk)
	var bb := _bounds(xf, pts)
	_box(xf, bb[0], bb[1], _fill_col, _edge_col)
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


# A casualty: very faint box round the body and a faint red X across its
# top, fading out over casualty_s. No skeleton.
func _casualty(body, at: Vector3, frac: float, px: float) -> void:
	var k := 0.35 * (1.0 - 0.75 * frac)
	var xf := Transform3D(Basis(), at)
	var pts := PackedVector3Array()
	if body != null and is_instance_valid(body):
		xf = _shown(body)
		pts = _bone_points(_skeleton_of(body))
	var bb := _bounds(xf, pts)
	var lo: Vector3 = bb[0]
	var hi: Vector3 = bb[1]
	if pts.is_empty():
		hi.y = 0.5   # no pose: lying body
	var fill := _fill_col
	fill.a *= k * 0.5
	var edge := _edge_col
	edge.a *= k
	_box(xf, lo, hi, fill, edge)
	var red := _enemy_col
	red.a = minf(1.0, 0.9 * k / 0.35) * 0.55
	var y := hi.y
	_seg(xf * Vector3(lo.x, y, lo.z), xf * Vector3(hi.x, y, hi.z), px * 1.6, red)
	_seg(xf * Vector3(hi.x, y, lo.z), xf * Vector3(lo.x, y, hi.z), px * 1.6, red)


func _bone_points(sk: Dictionary) -> PackedVector3Array:
	var pts := PackedVector3Array()
	if not sk.has("s"):
		return pts
	var s = sk["s"]
	if s == null or not is_instance_valid(s):
		return pts
	var sx: Transform3D = s.global_transform
	var b = sk.get("b")
	if b != null and is_instance_valid(b):
		sx = _shown(b) * (b.global_transform.affine_inverse() * sx)
	var loc: PackedVector3Array = sk["local"]
	var nb: int = s.get_bone_count()
	pts.resize(nb)
	if loc.size() == nb:
		for i in nb:
			pts[i] = sx * loc[i]
	else:
		for i in nb:
			pts[i] = sx * s.get_bone_global_pose(i).origin
	return pts


# Box round the bones in the body's own frame: [lo, hi].
func _bounds(xf: Transform3D, pts: PackedVector3Array) -> Array:
	if pts.is_empty():
		return [Vector3(-0.3, 0.0, -0.3), Vector3(0.3, 1.8, 0.3)]
	var inv: Transform3D = xf.affine_inverse()
	var lo: Vector3 = inv * pts[0]
	var hi := lo
	for p in pts:
		var l: Vector3 = inv * p
		lo = Vector3(minf(lo.x, l.x), minf(lo.y, l.y), minf(lo.z, l.z))
		hi = Vector3(maxf(hi.x, l.x), maxf(hi.y, l.y), maxf(hi.z, l.z))
	lo -= Vector3(0.16, 0.1, 0.16)
	hi += Vector3(0.16, 0.26, 0.16)   # Head bone sits at the neck; leave room for the helmet
	return [lo, hi]


func _skeleton_of(body) -> Dictionary:
	if _skel.size() > 300:
		_prune()
	var id: int = body.get_instance_id()
	var live = body.get("_skel")   # the game's active skeleton for this soldier
	if typeof(live) != TYPE_OBJECT or not is_instance_valid(live) or not (live is Skeleton3D):
		live = null
	var sk = _skel.get(id)
	if sk != null:
		if not sk.has("s"):
			if live == null:
				return sk
		elif is_instance_valid(sk["s"]) and (live == null or is_same(live, sk["s"])):
			return sk
		_forget(id)
	var s = live
	if s == null:
		s = body.find_child("GeneralSkeleton", true, false)
		if s != null and not (s is Skeleton3D):
			s = null
	if s == null:
		var found = body.find_children("*", "Skeleton3D", true, false)
		s = found[0] if found.size() > 0 else null
	var rec := {"b": body}
	if s != null:
		var par := PackedInt32Array()
		var nb: int = s.get_bone_count()
		par.resize(nb)
		for i in nb:
			par[i] = s.get_bone_parent(i)
		rec["s"] = s
		rec["par"] = par
		rec["head"] = s.find_bone("Head")
		rec["local"] = PackedVector3Array()
		if s.has_signal("skeleton_updated"):
			var cb := _on_skeleton_updated.bind(id)
			s.skeleton_updated.connect(cb)
			rec["cb"] = cb
	_skel[id] = rec
	return rec


# Final pose (after the game's pose modifier), in skeleton space.
func _on_skeleton_updated(id: int) -> void:
	var rec = _skel.get(id)
	if rec == null or not rec.has("s"):
		return
	var s = rec["s"]
	if not is_instance_valid(s):
		return
	var nb: int = s.get_bone_count()
	var loc: PackedVector3Array = rec["local"]
	if loc.size() != nb:
		loc.resize(nb)
	for i in nb:
		loc[i] = s.get_bone_global_pose(i).origin
	rec["local"] = loc


func _forget(id: int) -> void:
	var rec = _skel.get(id)
	if rec == null:
		return
	if rec.has("cb") and rec.has("s") and is_instance_valid(rec["s"]):
		var s = rec["s"]
		if s.skeleton_updated.is_connected(rec["cb"]):
			s.skeleton_updated.disconnect(rec["cb"])
	_skel.erase(id)


func _prune() -> void:
	for id in _skel.keys():
		if not is_instance_valid(_skel[id]["b"]):
			_forget(id)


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


# Last known position: an open square on the ground and a short post,
# fading out as the track ages towards expiry.
func _ghost(p: Vector3, frac: float, px: float) -> void:
	var col := _enemy_col
	col.a = _enemy_col.a * 0.55 * (1.0 - frac)
	if col.a <= 0.02:
		return
	var r := 0.45
	var y := p + Vector3(0, 0.05, 0)
	var a := y + Vector3(-r, 0, -r)
	var b := y + Vector3(r, 0, -r)
	var c := y + Vector3(r, 0, r)
	var d := y + Vector3(-r, 0, r)
	_seg(a, b, px, col)
	_seg(b, c, px, col)
	_seg(c, d, px, col)
	_seg(d, a, px, col)
	_seg(y, y + Vector3(0, 1.7, 0), px, col)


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


func _box(xf: Transform3D, lo: Vector3, hi: Vector3, fill: Color, edge: Color) -> void:
	var c := PackedVector3Array()
	c.resize(8)
	for i in 8:
		var l := Vector3(hi.x if (i & 1) != 0 else lo.x, hi.y if (i & 2) != 0 else lo.y, hi.z if (i & 4) != 0 else lo.z)
		c[i] = xf * l
	if fill.a > 0.0:
		for f in FACES:
			_quad(c[f[0]], c[f[1]], c[f[2]], c[f[3]], fill)
	var px: float = float(B.get("edge_px", 1.4))
	for i in 8:
		for bit in [1, 2, 4]:
			if (i & bit) == 0:
				_seg(c[i], c[i | bit], px, edge)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_v.append(a); _v.append(b); _v.append(c)
	_v.append(a); _v.append(c); _v.append(d)
	for k in 6:
		_c.append(col)


func _col(v, fallback: Color) -> Color:
	if typeof(v) == TYPE_ARRAY and v.size() >= 3:
		return Color(float(v[0]), float(v[1]), float(v[2]), float(v[3]) if v.size() > 3 else 1.0)
	return fallback


# Eagle Eye vehicle: a red box around the hull (orange while a strike drone
# is homing on it), faint when the track is not live.
func _vehicle(v, live: bool, homing: bool, _px: float) -> void:
	if v == null or not is_instance_valid(v) or not (v is Node3D):
		return
	var col := _flank_col if homing else _enemy_col
	var a: float = 1.0 if live else 0.4
	var edge := Color(col.r, col.g, col.b, col.a * a)
	var fill := Color(col.r, col.g, col.b, 0.08 * a)
	var h = v.get("heli")
	var lo := Vector3(-1.9, 0.0, -3.4)
	var hi := Vector3(1.9, 2.8, 3.4)
	var xf: Transform3D = _shown(v).orthonormalized()
	if typeof(h) == TYPE_OBJECT and h != null and v.has_method("air_centre"):
		var c = v.air_centre()
		if typeof(c) == TYPE_VECTOR3:
			xf = Transform3D(xf.basis, c)
			lo = Vector3(-2.5, -1.6, -6.0)
			hi = Vector3(2.5, 1.6, 6.0)
	_box(xf, lo, hi, fill, edge)


# The transform as drawn this frame. The game runs physics at 30 Hz with
# physics interpolation: global_transform is the last physics tick, while
# the renderer draws every model smoothed between ticks. Reading the tick
# made boxes and skeletons jump forward every 3-4 frames on moving units
# (the "tied to frames" flicker, seen in out/overlay_frames_*.csv).
func _shown(n: Node3D) -> Transform3D:
	if n.is_physics_interpolated_and_enabled():
		return n.get_global_transform_interpolated()
	return n.global_transform
