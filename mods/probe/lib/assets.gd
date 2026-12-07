extends RefCounted
# Exports live render assets for use as Blender/Godot reference:
# meshes (.glb + .res), materials (.tres), shader code, textures (.png),
# skeletons (bone json), animation libraries (.res + track index).
# Reference only: never redistribute these files.

var out_dir := ""
var R = null  # reflect helper
var log_fn: Callable
var _done := {}  # instance_id -> exported file stem
var index := {"meshes": [], "materials": [], "textures": [], "skeletons": [], "animations": [], "scenes": [], "errors": []}


func setup(dir: String, reflect, logger: Callable) -> void:
	out_dir = dir
	R = reflect
	log_fn = logger
	for sub in ["meshes", "materials", "shaders", "textures", "skeletons", "animations", "scenes"]:
		DirAccess.make_dir_recursive_absolute(out_dir.path_join(sub))


func _stem(prefix: String, res) -> String:
	var base := prefix
	if res is Resource and res.resource_path != "":
		base = res.resource_path.get_file().get_basename()
	elif res is Resource and res.resource_name != "":
		base = res.resource_name
	return ("%s_%d" % [base, res.get_instance_id()]).validate_filename()


func _err(msg: String) -> void:
	index["errors"].append(msg)
	if log_fn.is_valid():
		log_fn.call("WARN " + msg)


# ---------------------------------------------------------------- textures

func texture(tex: Texture2D, hint: String = "tex") -> String:
	if tex == null or not is_instance_valid(tex):
		return ""
	if _done.has(tex.get_instance_id()):
		return _done[tex.get_instance_id()]
	var stem := _stem(hint, tex)
	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		_err("texture has no CPU image: " + stem)
		return ""
	if img.is_compressed():
		if img.decompress() != OK:
			_err("could not decompress " + stem)
			return ""
	var rel := "textures/%s.png" % stem
	if img.save_png(out_dir.path_join(rel)) != OK:
		_err("save_png failed " + stem)
		return ""
	_done[tex.get_instance_id()] = rel
	index["textures"].append({"file": rel, "src": tex.resource_path, "size": [img.get_width(), img.get_height()], "format_was": tex.get_class()})
	return rel


# ---------------------------------------------------------------- materials

func material(mat) -> Dictionary:
	if mat == null or not is_instance_valid(mat):
		return {}
	if _done.has(mat.get_instance_id()):
		return {"file": _done[mat.get_instance_id()]}
	var stem := _stem("mat", mat)
	var info := {"class": mat.get_class(), "src": mat.resource_path, "textures": {}, "params": {}}
	if mat is ShaderMaterial:
		var sh: Shader = mat.shader
		if sh != null:
			var rel_sh := "shaders/%s.gdshader" % _stem("shader", sh)
			var fa := FileAccess.open(out_dir.path_join(rel_sh), FileAccess.WRITE)
			if fa:
				fa.store_string(sh.code)
				fa.close()
			info["shader"] = rel_sh
			info["shader_src"] = sh.resource_path
			for u in sh.get_shader_uniform_list():
				var uname: String = u.get("name", "")
				var val = mat.get_shader_parameter(uname)
				if val is Texture2D:
					info["textures"][uname] = texture(val, stem + "_" + uname)
				else:
					info["params"][uname] = R.v(val, 1)
	else:
		for p in mat.get_property_list():
			var pname: String = p.get("name", "")
			if (p.get("usage", 0) & PROPERTY_USAGE_STORAGE) == 0:
				continue
			var val = mat.get(pname)
			if val is Texture2D:
				info["textures"][pname] = texture(val, stem + "_" + pname)
			elif typeof(val) != TYPE_OBJECT:
				info["params"][pname] = R.v(val, 1)
	if mat.next_pass:
		info["next_pass"] = material(mat.next_pass)
	var rel := "materials/%s.tres" % stem
	if ResourceSaver.save(mat, out_dir.path_join(rel)) != OK:
		_err("ResourceSaver material failed " + stem)
	info["file"] = rel
	_done[mat.get_instance_id()] = rel
	index["materials"].append(info)
	return info


# ---------------------------------------------------------------- meshes

func mesh(m, why: String = "") -> Dictionary:
	if m == null or not is_instance_valid(m):
		return {}
	if _done.has(m.get_instance_id()):
		return {"file": _done[m.get_instance_id()]}
	var stem := _stem("mesh", m)
	var info := {"class": m.get_class(), "src": m.resource_path, "why": why,
		"aabb": R.v(m.get_aabb()), "surfaces": [], "tris": 0}
	var tris := 0
	for i in range(m.get_surface_count()):
		var arrays: Array = m.surface_get_arrays(i)
		var verts := 0
		var idx := 0
		var has_bones := false
		if arrays.size() > Mesh.ARRAY_VERTEX and arrays[Mesh.ARRAY_VERTEX] != null:
			verts = arrays[Mesh.ARRAY_VERTEX].size()
		if arrays.size() > Mesh.ARRAY_INDEX and arrays[Mesh.ARRAY_INDEX] != null:
			idx = arrays[Mesh.ARRAY_INDEX].size()
		if arrays.size() > Mesh.ARRAY_BONES and arrays[Mesh.ARRAY_BONES] != null:
			has_bones = arrays[Mesh.ARRAY_BONES].size() > 0
		var t: int = (idx / 3) if idx > 0 else (verts / 3)
		tris += t
		var smat = m.surface_get_material(i)
		info["surfaces"].append({"verts": verts, "tris": t, "skinned": has_bones,
			"has_uv": arrays.size() > Mesh.ARRAY_TEX_UV and arrays[Mesh.ARRAY_TEX_UV] != null,
			"has_uv2": arrays.size() > Mesh.ARRAY_TEX_UV2 and arrays[Mesh.ARRAY_TEX_UV2] != null,
			"has_color": arrays.size() > Mesh.ARRAY_COLOR and arrays[Mesh.ARRAY_COLOR] != null,
			"has_custom0": arrays.size() > Mesh.ARRAY_CUSTOM0 and arrays[Mesh.ARRAY_CUSTOM0] != null,
			"material": material(smat) if smat else {}})
	info["tris"] = tris
	if m is ArrayMesh:
		info["blend_shapes"] = m.get_blend_shape_count()
	var rel := "meshes/%s.res" % stem
	if ResourceSaver.save(m, out_dir.path_join(rel)) != OK:
		_err("ResourceSaver mesh failed " + stem)
	info["file"] = rel
	# Standalone .glb for Blender (no skeleton; see scenes/ for skinned).
	var holder := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.name = stem
	holder.add_child(mi)
	info["glb"] = _write_glb(holder, "meshes/%s.glb" % stem)
	holder.free()
	_done[m.get_instance_id()] = rel
	index["meshes"].append(info)
	return info


func _write_glb(root: Node, rel: String) -> String:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_scene(root, state) != OK:
		_err("glTF append failed " + rel)
		return ""
	if doc.write_to_filesystem(state, out_dir.path_join(rel)) != OK:
		_err("glTF write failed " + rel)
		return ""
	return rel


# Export a live node subtree (e.g. a soldier with Skeleton3D + skinned meshes).
func scene(root: Node, label: String) -> String:
	if root == null or not is_instance_valid(root):
		return ""
	var count := _count(root, 0)
	if count > 400:
		_err("subtree too large to export (%d nodes): %s" % [count, label])
		return ""
	var rel := _write_glb(root, "scenes/%s.glb" % label.validate_filename())
	index["scenes"].append({"label": label, "node": str(root.get_path()) if root.is_inside_tree() else str(root.name), "nodes": count, "glb": rel})
	return rel


func _count(n: Node, acc: int) -> int:
	acc += 1
	for c in n.get_children():
		acc = _count(c, acc)
		if acc > 400:
			break
	return acc


# ---------------------------------------------------------------- skeletons

func skeleton(sk: Skeleton3D, label: String) -> String:
	if sk == null or not is_instance_valid(sk):
		return ""
	if _done.has(sk.get_instance_id()):
		return _done[sk.get_instance_id()]
	var bones := []
	for i in range(sk.get_bone_count()):
		bones.append({"i": i, "name": sk.get_bone_name(i), "parent": sk.get_bone_parent(i),
			"rest": R.v(sk.get_bone_rest(i)), "global_pose": R.v(sk.get_bone_global_pose(i))})
	var rel := "skeletons/%s.json" % ("%s_%d" % [label, sk.get_instance_id()]).validate_filename()
	_write_json(rel, {"node": str(sk.get_path()) if sk.is_inside_tree() else "", "bone_count": bones.size(), "bones": bones})
	_done[sk.get_instance_id()] = rel
	index["skeletons"].append({"file": rel, "bones": bones.size()})
	return rel


# ---------------------------------------------------------------- animations

func anim_library(lib: AnimationLibrary, label: String) -> String:
	if lib == null or not is_instance_valid(lib):
		return ""
	if _done.has(lib.get_instance_id()):
		return _done[lib.get_instance_id()]
	var stem := ("%s_%d" % [label, lib.get_instance_id()]).validate_filename()
	var anims := []
	for aname in lib.get_animation_list():
		var a: Animation = lib.get_animation(aname)
		var tracks := []
		for t in range(min(a.get_track_count(), 300)):
			tracks.append({"path": str(a.track_get_path(t)), "type": a.track_get_type(t), "keys": a.track_get_key_count(t)})
		anims.append({"name": str(aname), "length": a.length, "loop": a.loop_mode, "step": a.step, "tracks": tracks})
	var rel := "animations/%s.json" % stem
	_write_json(rel, {"count": anims.size(), "animations": anims})
	if ResourceSaver.save(lib, out_dir.path_join("animations/%s.res" % stem)) != OK:
		_err("ResourceSaver anim lib failed " + stem)
	_done[lib.get_instance_id()] = rel
	index["animations"].append({"file": rel, "res": "animations/%s.res" % stem, "count": anims.size()})
	return rel


# ---------------------------------------------------------------- discovery

# Walk a node's children (and, if follow_props, its properties) collecting
# anything visual. follow_props=false keeps the walk inside one model: v0.1
# followed property links from soldier to squadmates and exported the army.
func collect(o: Variant, depth: int, found: Dictionary, seen: Dictionary = {}, follow_props: bool = true) -> void:
	if o == null or typeof(o) != TYPE_OBJECT or not is_instance_valid(o):
		return
	if seen.has(o.get_instance_id()):
		return
	seen[o.get_instance_id()] = true
	_classify(o, found)
	if depth <= 0:
		return
	if o is Node and not (o is Skeleton3D):
		for c in o.get_children():
			collect(c, depth - 1, found, seen, follow_props)
	if o is Skeleton3D:
		for c in o.get_children():  # skinned meshes live under the skeleton
			collect(c, depth - 1, found, seen, follow_props)
	if not follow_props:
		# still read resources hanging off this node (mesh, materials, anim libs)
		for p in o.get_property_list():
			if (p.get("usage", 0) & PROPERTY_USAGE_STORAGE) == 0:
				continue
			var rv = o.get(p.get("name", ""))
			if typeof(rv) == TYPE_OBJECT and rv is Resource and not (rv is Script):
				_classify(rv, found)
		return
	for p in o.get_property_list():
		if (p.get("usage", 0) & (PROPERTY_USAGE_SCRIPT_VARIABLE | PROPERTY_USAGE_STORAGE)) == 0:
			continue
		var name: String = p.get("name", "")
		if name == "script" or name == "owner":
			continue
		var val = o.get(name)
		if typeof(val) == TYPE_OBJECT:
			if val is Node and o is Node and val == o.get_parent():
				continue  # don't climb into the whole game
			if val is Node and val == o:
				continue
			collect(val, depth - 1, found, seen)
		elif typeof(val) == TYPE_ARRAY and val.size() <= 16:
			for item in val:
				if typeof(item) == TYPE_OBJECT:
					collect(item, depth - 1, found, seen)


func _classify(o: Object, found: Dictionary) -> void:
	var bucket := ""
	if o is Skeleton3D: bucket = "skeletons"
	elif o is MultiMeshInstance3D: bucket = "multimesh_nodes"
	elif o is MeshInstance3D: bucket = "mesh_nodes"
	elif o is AnimationPlayer or o is AnimationTree: bucket = "anim_players"
	elif o is AnimationLibrary: bucket = "anim_libraries"
	elif o is MultiMesh: bucket = "multimeshes"
	elif o is Mesh: bucket = "meshes"
	elif o is Material: bucket = "materials"
	elif o is Texture2D: bucket = "textures"
	elif o is Node3D: bucket = "node3d"
	if bucket == "":
		return
	if not found.has(bucket):
		found[bucket] = []
	if not found[bucket].has(o):
		found[bucket].append(o)


# Export everything `collect` found. Returns a summary dict.
func export_found(found: Dictionary, label: String, scenes: bool = true) -> Dictionary:
	var out := {}
	for sk in found.get("skeletons", []):
		out.get_or_add("skeletons", []).append(skeleton(sk, label))
		if scenes:
			var root: Node = sk.get_parent() if sk.get_parent() else sk
			out.get_or_add("scenes", []).append(scene(root, "%s_%d" % [label, root.get_instance_id()]))
	for mi in found.get("mesh_nodes", []):
		if mi.mesh:
			out.get_or_add("meshes", []).append(mesh(mi.mesh, label + " MeshInstance3D " + str(mi.name)).get("file", ""))
		if mi.material_override:
			material(mi.material_override)
	for mmi in found.get("multimesh_nodes", []):
		if mmi.multimesh and mmi.multimesh.mesh:
			out.get_or_add("meshes", []).append(mesh(mmi.multimesh.mesh, label + " MultiMesh " + str(mmi.name)).get("file", ""))
		if mmi.material_override:
			material(mmi.material_override)
	for mm in found.get("multimeshes", []):
		if mm.mesh:
			out.get_or_add("meshes", []).append(mesh(mm.mesh, label + " MultiMesh resource").get("file", ""))
	for m in found.get("meshes", []):
		out.get_or_add("meshes", []).append(mesh(m, label).get("file", ""))
	for mat in found.get("materials", []):
		out.get_or_add("materials", []).append(material(mat).get("file", ""))
	for tex in found.get("textures", []):
		out.get_or_add("textures", []).append(texture(tex, label))
	for lib in found.get("anim_libraries", []):
		out.get_or_add("animations", []).append(anim_library(lib, label))
	for ap in found.get("anim_players", []):
		if ap is AnimationMixer:
			for ln in ap.get_animation_library_list():
				out.get_or_add("animations", []).append(anim_library(ap.get_animation_library(ln), "%s_%s" % [label, ln]))
	return out


func _write_json(rel: String, data: Variant) -> void:
	var fa := FileAccess.open(out_dir.path_join(rel), FileAccess.WRITE)
	if fa:
		fa.store_string(JSON.stringify(data, "\t"))
		fa.close()
