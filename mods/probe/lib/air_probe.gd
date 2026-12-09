extends RefCounted
# Air probe (ScrollLock): helicopters, their Hellfire launcher, the camera,
# and the mod's Thunder UAV, for two questions:
#   1. how the Apache's helper objects (vehicle.heli, vehicle.launcher) and
#      its missiles work, so the Thunder can fire Hellfires
#   2. why the Thunder disappears when the camera zooms in while helicopters
#      stay on screen (camera near/far/cull mask, visibility ranges, render
#      layers, global shader parameters, heli model offsets while zooming)
#
# Snapshot at the start, then RECORD_S of samples every STEP s: zoom in and
# out over a flying Thunder and an Apache while it records, and if you can,
# have the Apache fire (new nodes appearing under Main are dumped once per
# script: the missiles). Read-only: only reads properties.

const RECORD_S := 25.0
const STEP := 0.1
const SHOT_HINT := ["missile", "hellfire", "rocket", "projectile", "shell", "atgm", "launcher"]

var api = null
var R = null
var dir := ""
var active := false
var t := 0.0
var _acc := 0.0
var _samples: Array = []
var _seen_kids: Dictionary = {}
var _new_scripts: Dictionary = {}   # script path -> dump of the first instance
var _cam_last: Dictionary = {}
var _log: Callable


func start(a, reflect, out_dir: String, log_cb: Callable) -> Dictionary:
	api = a
	R = reflect
	dir = out_dir
	_log = log_cb
	var g = api.get_game()
	var snap := {}
	snap["camera"] = _camera(api.get_camera(), true)
	snap["global_shader_params"] = _globals()
	snap["environment"] = _environment(g)
	var helis := []
	var others := []
	for v in _vehicles(g):
		var h = v.get("heli")
		if typeof(h) == TYPE_OBJECT and h != null:
			helis.append(_heli(v))
		elif others.size() < 2:
			others.append({"vehicle": R.obj(v, 1), "tree": _tree(v, v, 0)})
	snap["helicopters"] = helis
	snap["ground_vehicles_for_comparison"] = others
	snap["helipad"] = R.obj(g.get("helipad"), 2)
	snap["helis_list"] = R.obj(g.get("helis"), 2)
	var th := []
	for n in _thunders(g):
		th.append({"node": R.obj(n, 1), "tree": _tree(n, n, 0)})
	snap["thunders"] = th
	snap["shot_nodes_now"] = _shot_nodes(g)
	snap["roster"] = _roster(g)
	for c in g.get_children():
		_seen_kids[c.get_instance_id()] = true
	_write("snapshot.json", snap)
	active = true
	t = 0.0
	return {"helicopters": helis.size(), "thunders": th.size()}


func tick(delta: float) -> bool:
	if not active:
		return false
	t += delta
	_acc += delta
	if _acc < STEP:
		return true
	_acc = 0.0
	var g = api.get_game()
	if g == null:
		finish("game gone")
		return false
	var cam = api.get_camera()
	var s := {"t": snappedf(t, 0.01), "camera": _camera(cam, false)}
	var cs: Dictionary = R.scalars(cam) if cam != null else {}
	var cd := {}
	for k in cs.keys():
		if not _cam_last.has(k) or str(_cam_last[k]) != str(cs[k]):
			cd[k] = cs[k]
	_cam_last = cs
	if not cd.is_empty():
		s["camera_vars_changed"] = cd
	var hs := []
	for v in _vehicles(g):
		var h = v.get("heli")
		if typeof(h) != TYPE_OBJECT or h == null:
			continue
		hs.append(_body_sample(v, cam))
	s["helis"] = hs
	var ts := []
	for n in _thunders(g):
		ts.append(_body_sample(n, cam))
	s["thunders"] = ts
	# new nodes under Main (missiles, rockets): first one of each script
	for c in g.get_children():
		var id: int = c.get_instance_id()
		if _seen_kids.has(id):
			continue
		_seen_kids[id] = true
		var sc = c.get_script()
		var key: String = sc.resource_path if sc != null else c.get_class() + ":" + str(c.name)
		if not _new_scripts.has(key):
			_new_scripts[key] = {"t": snappedf(t, 0.01), "node": R.obj(c, 2), "tree": _tree(c, c, 0)}
			if _looks_like_shot(key + str(c.name)):
				_log.call("air probe: new %s at %.1f s" % [key, t])
	_samples.append(s)
	if t >= RECORD_S:
		finish("done")
		return false
	return true


func finish(why: String) -> void:
	if not active:
		return
	active = false
	_write("samples.json", {"why": why, "step_s": STEP, "samples": _samples})
	_write("new_nodes.json", _new_scripts)
	# scripts other scripts name by path (helicopter.gd HELLFIRE_PATH,
	# AIRFRAME_PATH, DOOR_GUN_PATH...): load them so their methods are known
	# even when none was in flight during the recording
	for k in R.scripts.keys().duplicate():
		var s0 = R.scripts[k]
		if s0 == null or not is_instance_valid(s0):
			continue
		var cm: Dictionary = s0.get_script_constant_map()
		for c in cm.keys():
			var val = cm[c]
			if typeof(val) == TYPE_STRING and str(val).begins_with("res://") and str(val).ends_with(".gd") and ResourceLoader.exists(val):
				var ls = load(val)
				if ls is Script:
					R.note_script(ls)
	var scripts := {}
	for k in R.scripts.keys():
		var s = R.scripts[k]
		if s != null and is_instance_valid(s):
			scripts[k] = R.script_info(s)
	_write("scripts.json", scripts)


# ---------------------------------------------------------------------------

func _vehicles(g) -> Array:
	var l = g.get("vehicles")
	var out := []
	if typeof(l) == TYPE_ARRAY:
		for v in l:
			if typeof(v) == TYPE_OBJECT and v != null and is_instance_valid(v) and v is Node3D:
				out.append(v)
	return out


func _thunders(g) -> Array:
	var out := []
	for c in g.get_children():
		if str(c.name).begins_with("FI_Thunder"):
			out.append(c)
	return out


func _heli(v) -> Dictionary:
	var d := {}
	d["vehicle"] = R.obj(v, 1)
	d["heli"] = R.obj(v.get("heli"), 3)
	d["launcher"] = R.obj(v.get("launcher"), 3)
	for k in ["ammo", "radar", "aad", "gun_lay", "aerials", "crew", "damage_fx"]:
		var o = v.get(k)
		if typeof(o) == TYPE_OBJECT and o != null:
			d[k] = R.obj(o, 1)
	d["air_centre"] = R.v(v.air_centre()) if v.has_method("air_centre") else null
	d["tree"] = _tree(v, v, 0)
	return d


func _body_sample(n: Node3D, cam) -> Dictionary:
	var d := {"name": str(n.name), "pos": R.v(n.global_position), "visible_in_tree": n.is_visible_in_tree()}
	if cam != null:
		d["in_frustum"] = cam.is_position_in_frustum(n.global_position)
		d["cam_dist"] = snappedf(cam.global_position.distance_to(n.global_position), 0.1)
		d["depth"] = snappedf(-(cam.global_transform.affine_inverse() * n.global_position).z, 0.1)
	# heading and flight state (Thunder: take-off heading snap, 2026-12-09)
	d["yaw"] = snappedf(rad_to_deg(n.global_rotation.y), 0.1)
	if n.has_method("word"):
		d["state"] = n.word()
	for k in ["_yaw", "_nacelle", "_vel"]:
		var v = n.get(k)
		if v != null:
			d[k] = R.v(v)
	# where the meshes really are (a model may be moved apart from its body)
	var meshes := []
	_meshes(n, meshes, 0)
	d["meshes"] = meshes.slice(0, 6)
	return d


func _meshes(n: Node, out: Array, depth: int) -> void:
	if depth > 8 or out.size() >= 6:
		return
	for c in n.get_children():
		if c is GeometryInstance3D:
			out.append([str(c.name), c.is_visible_in_tree(), R.v(c.global_position), c.layers,
				snappedf(c.visibility_range_end, 0.1), str(c.transparency)])
		_meshes(c, out, depth + 1)


func _tree(n: Node, root: Node, depth: int) -> Array:
	var out := []
	if depth > 9:
		return out
	for c in n.get_children():
		var e := {"name": str(c.name), "class": c.get_class()}
		var sc = c.get_script()
		if sc != null:
			e["script"] = R.note_script(sc)
		if c is Node3D:
			e["visible"] = c.visible
			e["top_level"] = c.top_level
			e["pos"] = R.v(c.position)
			e["rot_deg"] = R.v(c.rotation_degrees)
			e["scale"] = R.v(c.scale)
			e["global_pos"] = R.v(c.global_position)
		if c is VisualInstance3D:
			e["layers"] = c.layers
			e["sorting_offset"] = c.sorting_offset
		if c is GeometryInstance3D:
			e["cast_shadow"] = c.cast_shadow
			e["vis_range"] = [c.visibility_range_begin, c.visibility_range_end, c.visibility_range_fade_mode]
			e["extra_cull_margin"] = c.extra_cull_margin
			e["custom_aabb"] = R.v(c.custom_aabb)
			e["lod_bias"] = c.lod_bias
			e["transparency"] = c.transparency
			e["material_override"] = _mat(c.material_override)
		if c is MeshInstance3D and c.mesh != null:
			e["mesh"] = {"src": c.mesh.resource_path, "name": c.mesh.resource_name, "aabb": R.v(c.mesh.get_aabb()),
				"surfaces": c.mesh.get_surface_count()}
			var mats := []
			for i in mini(c.mesh.get_surface_count(), 6):
				mats.append(_mat(c.get_active_material(i)))
			e["materials"] = mats
		var kids := _tree(c, root, depth + 1)
		if not kids.is_empty():
			e["children"] = kids
		out.append(e)
		if out.size() >= 60:
			break
	return out


func _mat(m) -> Variant:
	if m == null:
		return null
	var d := {"class": m.get_class()}
	if m is ShaderMaterial and m.shader != null:
		d["shader"] = m.shader.resource_path
		var params := {}
		for u in m.shader.get_shader_uniform_list():
			var val = m.get_shader_parameter(u["name"])
			params[str(u["name"])] = val.resource_path if val is Resource else R.v(val)
		d["params"] = params
	elif m is BaseMaterial3D:
		d["albedo"] = R.v(m.albedo_color)
		d["albedo_tex"] = m.albedo_texture.resource_path if m.albedo_texture != null else ""
		d["transparency"] = m.transparency
		d["cull"] = m.cull_mode
		d["no_depth_test"] = m.no_depth_test
		d["distance_fade"] = [m.distance_fade_mode, m.distance_fade_min_distance, m.distance_fade_max_distance]
		d["shading"] = m.shading_mode
		d["roughness"] = m.roughness
		d["metallic"] = m.metallic
	if m.next_pass != null:
		d["next_pass"] = _mat(m.next_pass)
	return d


func _camera(cam, full: bool) -> Variant:
	if cam == null or not is_instance_valid(cam):
		return null
	var d := {"pos": R.v(cam.global_position), "fwd": R.v(-cam.global_transform.basis.z),
		"near": cam.near, "far": cam.far, "fov": cam.fov, "projection": cam.projection,
		"size": cam.size, "cull_mask": cam.cull_mask, "h_offset": cam.h_offset, "v_offset": cam.v_offset}
	if full:
		d["node"] = R.obj(cam, 1)
		d["parent"] = R.obj(cam.get_parent(), 1)
		d["attributes"] = R.obj(cam.attributes, 1) if cam.attributes != null else null
		d["environment"] = R.obj(cam.environment, 1) if cam.environment != null else null
		d["tree"] = _tree(cam, cam, 0)
	return d


func _globals() -> Dictionary:
	var out := {}
	for n in RenderingServer.global_shader_parameter_get_list():
		out[str(n)] = R.v(RenderingServer.global_shader_parameter_get(n))
	return out


func _environment(g) -> Variant:
	var w = g.get_viewport().world_3d if g is Node else null
	if w == null:
		return null
	return {"environment": R.obj(w.environment, 1), "camera_attributes": R.obj(w.camera_attributes, 1)}


func _shot_nodes(g) -> Array:
	var out := []
	for c in g.get_children():
		var sc = c.get_script()
		var key: String = (sc.resource_path if sc != null else "") + str(c.name)
		if _looks_like_shot(key):
			out.append(R.obj(c, 1))
			if out.size() >= 10:
				break
	return out


func _looks_like_shot(s: String) -> bool:
	var l := s.to_lower()
	for h in SHOT_HINT:
		if l.contains(h):
			return true
	return false


# The game's unit roster (res://scripts/ui/unit_roster.gd): every tile is an
# instance of its inner class _Item, drawn from an entry dictionary `e`.
# Dumps each tile's `e` key by key (objects as heads only), its units, sig,
# rect, plus a PNG of the roster area, so the Thunder can draw a real _Item.
func _roster(g) -> Variant:
	var cmd = g.get_node_or_null("Command")
	var ros = cmd.get("_unit_roster") if cmd != null else null
	if ros == null or not is_instance_valid(ros):
		return null
	var out := {"node": R.obj(ros, 1), "items": []}
	if ros.has_method("used_rect"):
		out["used_rect"] = R.v(ros.used_rect())
	var items = ros.get("_items")
	if typeof(items) == TYPE_ARRAY:
		for it in items:
			if not is_instance_valid(it):
				continue
			var d := {"rect": R.v(Rect2(it.global_position, it.size)), "class": it.get_class()}
			if it.get_script() != null:
				d["script"] = R.note_script(it.get_script())
			var e = it.get("e")
			if typeof(e) == TYPE_DICTIONARY:
				var ed := {}
				for k in e.keys():
					var val = e[k]
					if typeof(val) == TYPE_OBJECT:
						ed[str(k)] = R.obj(val, 0)
					elif typeof(val) == TYPE_ARRAY:
						var head := []
						for j in range(mini(val.size(), 3)):
							head.append(R.obj(val[j], 0) if typeof(val[j]) == TYPE_OBJECT else R.v(val[j], 1))
						ed[str(k)] = {"$array": val.size(), "head": head}
					else:
						ed[str(k)] = R.v(val, 2)
				d["e"] = ed
			var u = it.get("units")
			if typeof(u) == TYPE_ARRAY:
				d["units"] = u.size()
				if not u.is_empty():
					d["unit0"] = R.obj(u[0], 0)
			d["sig"] = R.v(it.get("sig"), 2)
			d["hot"] = it.get("hot")
			d["mouse_filter"] = it.mouse_filter
			d["tooltip"] = it.tooltip_text
			out["items"].append(d)
	# picture of the roster as drawn now
	var img = g.get_viewport().get_texture().get_image() if g.get_viewport() != null else null
	if img != null:
		img.save_png(dir.path_join("screen.png"))
		out["screen_size"] = R.v(img.get_size())
	if img != null and out.has("used_rect"):
		var r: Rect2 = ros.used_rect()
		var want := Rect2i(Vector2i(r.position) - Vector2i(6, 6), Vector2i(r.size) + Vector2i(80, 12))
		var rr: Rect2i = want.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		if rr.size.x > 0 and rr.size.y > 0:
			var crop: Image = img.get_region(rr)
			crop.save_png(dir.path_join("roster.png"))
			out["png"] = "roster.png"
	return out


func _write(rel: String, data: Variant) -> void:
	var path := dir.path_join(rel)
	var fa := FileAccess.open(path, FileAccess.WRITE)
	if fa == null:
		_log.call("air probe: cannot write " + path)
		return
	fa.store_string(JSON.stringify(data, "\t"))
	fa.close()
