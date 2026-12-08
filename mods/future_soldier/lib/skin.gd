extends RefCounted
# Future Infantry skin: our men wear their own texture atlases.
#
# In a match a US soldier's body is one StandardMaterial3D whose
# albedo_texture is res://Assets/West/west_mc_atlas.png (probe gear dump,
# 7 Dec); his rifle (blue_ac_g0 carbine / blue_ac_g3 marksman) uses
# blue_ac_atlas.png the same way; the gunner's PKM has untextured flat
# colours. For each of our men, every mesh surface whose albedo is one of the
# stock atlases named in skin.swap gets a copy of its material with our PNG
# instead (textures/<file>, made by
# tools/skin_tiles.py). Copies are shared per stock material, so this costs
# one material per look, not per man. Other soldiers are untouched, and
# stand_down() puts every surface back.
#
# A missing PNG simply means no swap for that atlas.

var api = null
var B: Dictionary = {}

var stats := {"men": 0, "surfaces": 0}

var _tex: Dictionary = {}       # stock atlas file name -> our Texture2D (or null: none)
var _mats: Dictionary = {}      # "stock material id:weapon" -> our copy (or null)
var _mine_ids: Dictionary = {}  # instance ids of our copies
var _models: Dictionary = {}    # res path -> Mesh (model_swap)
var _done: Dictionary = {}      # man id -> [[MeshInstance3D, surface (-1 = override), previous override], ...]
var _t := 0.0
var _warned := {}
var _set := ""                  # the skin set in use (skin.sets key): its textures/ sub-folder
var _props: Dictionary = {}     # man id -> {"head": Node3D, "sup": MeshInstance3D}
var _prop_mats: Dictionary = {} # colour name -> StandardMaterial3D


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance
	_load()


# Skin sets (skin.sets): name -> sub-folder of textures/ holding that set's
# PNGs ("" = textures/ itself). The setting picks one; switching puts every
# man back to stock and dresses him again from the new folder.
func use_set(name: String) -> void:
	if name == _set:
		return
	stand_down()
	_set = name
	_load()


func _dir() -> String:
	var d := str((B.get("sets", {}) as Dictionary).get(_set, ""))
	return "textures/" + (d.trim_suffix("/") + "/" if d != "" else "")


func _load() -> void:
	_tex.clear()
	var swap: Dictionary = B.get("swap", {"west_mc_atlas": "future_soldier_atlas.png"})
	for stock in swap.keys():
		_tex[str(stock)] = _file_tex(_dir() + str(swap[stock]))


func any() -> bool:
	if not (B.get("recolor", {}) as Dictionary).is_empty() or not (B.get("model_swap", {}) as Dictionary).is_empty():
		return true
	for k in _tex:
		if _tex[k] != null:
			return true
	return false


# Every period_s each man is checked again (cheap: a few meshes each), so a
# rifle the game rebuilds or swaps is dressed too.
func tick(delta: float, members: Array) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = float(B.get("period_s", 1.0))
	if not any():
		return
	var props := _props_on()
	for m in members:
		if is_instance_valid(m):
			_dress(m)
			if props:
				_dress_props(m)
	for id in _done.keys():
		var list: Array = _done[id]
		if not list.is_empty() and not is_instance_valid(list[0][0]):
			_done.erase(id)
			_props.erase(id)


func _dress(m) -> void:
	var id: int = m.get_instance_id()
	var list: Array = _done.get(id, [])
	var first := not _done.has(id)
	var weapon := str(m.get_meta("fs_weapon", ""))
	var n0 := list.size()
	for mi in _meshes(m):
		if mi.mesh == null:
			continue
		_swap_model(mi, weapon, list)
		var ov = mi.material_override
		if ov != null:
			if _mine_ids.has(ov.get_instance_id()):
				continue
			var mine = _ours(ov, mi, weapon)
			if mine != null:
				list.append([mi, -1, ov])
				mi.material_override = mine
			continue
		for i in mi.mesh.get_surface_count():
			var cur = mi.get_active_material(i)
			if cur == null or _mine_ids.has(cur.get_instance_id()):
				continue
			var mine = _ours(cur, mi, weapon)
			if mine == null:
				continue
			list.append([mi, i, mi.get_surface_override_material(i)])
			mi.set_surface_override_material(i, mine)
	_done[id] = list
	if first and not list.is_empty():
		stats["men"] += 1
	stats["surfaces"] += list.size() - n0


# Our copy of a stock material, or null when there is nothing to change.
#   texture  its albedo (StandardMaterial3D albedo_texture, or a shader's
#            albedo_tex) is a stock atlas in swap: our PNG instead. The rifle
#            atlas looks for textures/future_rifle_<weapon>.png first (M8,
#            M7, MCX share the game's two rifle models; a texture per weapon
#            tells them apart), then the swap file.
#   colour   the mesh name starts with a key of recolor (the PKM that stands
#            in for the M250 has no texture, only flat colours): that colour.
func _ours(mat, mi, weapon: String):
	var key := "%d:%s" % [mat.get_instance_id(), weapon]
	if _mats.has(key):
		return _mats[key]
	var mine = null
	var param := str(B.get("param", "albedo_tex"))
	var cur = null
	if mat is BaseMaterial3D:
		cur = mat.albedo_texture
	elif mat is ShaderMaterial:
		cur = mat.get_shader_parameter(param)
	if cur is Texture2D:
		var stock := str(cur.resource_path).get_file().get_basename()
		var t = _weapon_tex(stock, weapon)
		if t == null:
			t = _tex.get(stock)
		if t != null:
			mine = mat.duplicate()
			if mine is BaseMaterial3D:
				mine.albedo_texture = t
			else:
				mine.set_shader_parameter(param, t)
	if mine == null and mat is BaseMaterial3D:
		var mname := str(mi.mesh.resource_name)
		var rc: Dictionary = B.get("recolor", {})
		for prefix in rc:
			if not str(prefix).begins_with("_") and mname.begins_with(str(prefix)):
				var c: Array = rc[prefix]
				mine = mat.duplicate()
				mine.albedo_color = Color(float(c[0]), float(c[1]), float(c[2]), mat.albedo_color.a)
				if c.size() > 3:
					mine.roughness = float(c[3])
				break
	if mine != null:
		_mine_ids[mine.get_instance_id()] = true
	_mats[key] = mine
	return mine


# model_swap: {weapon: {"from": mesh-name prefix, "to": res path of a .glb}}.
# The M8 is drawn on the game's scoped rifle (blue_ac_g3, the marksman
# grade: the carbine with an optic, our XM157) instead of the bare carbine
# (blue_ac_g0). Both are the same length with the same grip and muzzle
# markers under the Rifle node, so only the mesh is swapped: hands, muzzle
# flash and the game's own rifle logic stay as they are.
func _swap_model(mi, weapon: String, list: Array) -> void:
	var ms: Dictionary = B.get("model_swap", {})
	var want = ms.get(weapon, ms.get("*"))   # "*": every weapon
	if typeof(want) != TYPE_DICTIONARY:
		return
	if not str(mi.mesh.resource_name).begins_with(str(want.get("from", "~"))):
		return
	var to = _model_mesh(str(want.get("to", "")))
	if to == null or to == mi.mesh:
		return
	list.append([mi, -2, mi.mesh])
	mi.mesh = to
	stats["models"] = int(stats.get("models", 0)) + 1


func _model_mesh(path: String):
	if _models.has(path):
		return _models[path]
	var mesh = null
	if path != "" and ResourceLoader.exists(path):
		var res = load(path)
		if res is Mesh:
			mesh = res
		elif res is PackedScene:
			var inst = res.instantiate()
			var found = _first_mesh(inst)
			if found != null:
				mesh = found.mesh
			inst.free()
	if mesh == null and not _warned.has(path):
		_warned[path] = true
		api.log_warn("future_soldier: skin model_swap: no mesh in " + path)
	_models[path] = mesh
	return mesh


func _first_mesh(n):
	if n is MeshInstance3D and n.mesh != null:
		return n
	for c in n.get_children():
		var f = _first_mesh(c)
		if f != null:
			return f
	return null


func _weapon_tex(stock: String, weapon: String):
	if weapon == "" or not stock.begins_with("blue_ac"):
		return null
	var k := stock + ":" + weapon
	if not _tex.has(k):
		_tex[k] = _file_tex(_dir() + "future_rifle_%s.png" % weapon)
	return _tex[k]


func _file_tex(rel: String):
	var path: String = api.mod_dir.path_join(rel)
	if not FileAccess.file_exists(path):
		return null
	# straight from the file (no resource cache), so F9 Reload Mods picks up a
	# fresh paste; mipmaps for soldiers at a distance
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	img.generate_mipmaps()
	api.log_info("future_soldier: skin texture " + rel)
	return ImageTexture.create_from_image(img)


func _meshes(n) -> Array:
	var out := []
	for c in n.get_children():
		if str(c.name).begins_with("FS_"):
			continue   # our props
		if c is MeshInstance3D:
			out.append(c)
		out.append_array(_meshes(c))
	return out


# ---------------------------------------------------------------- props
# New gear the game's models do not have, built from boxes and cylinders
# (skin.props, for the sets it names):
#   head        a sensor bar with three lenses on the helmet front, two small
#               sensor pods on top and a dark visor over the eyes (IVAS-style)
#   suppressor  a coyote can on the rifle's muzzle
# Head props hang on a BoneAttachment3D on the Head bone. Their node sits at
# the inverse of the bone's rest pose, so the positions in balance.json are
# plain body-model coordinates (metres, T-pose, y up, +z forward; the same
# numbers tools/skin_tiles.py measures), per look (1-5) because the five
# helmets differ. The suppressor is a child of the rifle mesh, in the rifle
# model's own coordinates (+z to the muzzle).
func _props_on() -> bool:
	var P: Dictionary = B.get("props", {})
	return (P.get("sets", []) as Array).has(_set)


func _dress_props(m) -> void:
	var P: Dictionary = B.get("props", {})
	var id: int = m.get_instance_id()
	var have: Dictionary = _props.get(id, {})
	var head = have.get("head")
	if head == null or not is_instance_valid(head):
		head = _make_head(m, P)
		if head != null:
			have["head"] = head
	if head != null and is_instance_valid(head):
		head.visible = m.get("helmet_off") != true
	var sup = have.get("sup")
	if sup == null or not is_instance_valid(sup) or not sup.get_parent().is_visible_in_tree():
		if sup != null and is_instance_valid(sup):
			sup.queue_free()
		sup = _make_suppressor(m, P)
		if sup != null:
			have["sup"] = sup
	_props[id] = have


func _skeleton(n):
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var f = _skeleton(c)
		if f != null:
			return f
	return null


func _make_head(m, P: Dictionary):
	var H: Dictionary = P.get("head", {})
	if H.is_empty():
		return null
	var sk = _skeleton(m)
	if sk == null:
		return null
	var bone: int = sk.find_bone(str(H.get("bone", "Head")))
	if bone < 0:
		return null
	var look := str(m.get("look"))
	var at: Dictionary = (H.get("looks", {}) as Dictionary).get(look, (H.get("looks", {}) as Dictionary).get("default", {}))
	if at.is_empty():
		return null
	var att := BoneAttachment3D.new()
	att.name = "FS_HeadProps"
	att.bone_name = sk.get_bone_name(bone)
	sk.add_child(att)
	var root := Node3D.new()
	root.transform = sk.get_bone_global_rest(bone).affine_inverse()
	att.add_child(root)
	# sensor bar on the helmet front, three lenses facing forward
	var bar: Array = at.get("bar", [])
	if bar.size() == 3:
		var c := Vector3(float(bar[0]), float(bar[1]), float(bar[2]))
		var sz: Array = H.get("bar_size", [0.11, 0.032, 0.035])
		_box(root, c, Vector3(float(sz[0]), float(sz[1]), float(sz[2])), "coyote")
		var r := float(H.get("lens_r", 0.011))
		for k in [-1, 0, 1]:
			_cyl(root, c + Vector3(k * float(sz[0]) * 0.32, 0.0, float(sz[2]) * 0.5 + 0.004), r, 0.012, "lens")
	# visor over the eyes
	var vis: Array = at.get("visor", [])
	if vis.size() == 3:
		var vs: Array = H.get("visor_size", [0.15, 0.04, 0.008])
		_box(root, Vector3(float(vis[0]), float(vis[1]), float(vis[2])), Vector3(float(vs[0]), float(vs[1]), float(vs[2])), "visor")
	# two sensor pods on top
	var pods: Array = at.get("pods", [])
	if pods.size() == 3:
		var ps: Array = H.get("pod_size", [0.026, 0.03, 0.04])
		for sx in [-1.0, 1.0]:
			_box(root, Vector3(float(pods[0]) * sx, float(pods[1]), float(pods[2])), Vector3(float(ps[0]), float(ps[1]), float(ps[2])), "coyote_dark")
	return att


func _make_suppressor(m, P: Dictionary):
	var S: Dictionary = P.get("suppressor", {})
	if S.is_empty():
		return null
	for mi in _meshes(m):
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if not str(mi.mesh.resource_name).begins_with(str(S.get("on", "blue_ac_g"))):
			continue
		var at: Array = S.get("at", [0.0, 0.0625, 0.566])
		var length := float(S.get("length", 0.17))
		var c := _cyl(mi, Vector3(float(at[0]), float(at[1]), float(at[2]) + length * 0.5 - 0.01), float(S.get("radius", 0.019)), length, "coyote_dark")
		c.name = "FS_Suppressor"
		return c
	return null


func _prop_mat(name: String) -> StandardMaterial3D:
	if _prop_mats.has(name):
		return _prop_mats[name]
	var C: Dictionary = (B.get("props", {}) as Dictionary).get("colours", {})
	var c: Array = C.get(name, [0.5, 0.45, 0.35, 0.85, 0.0])
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(float(c[0]), float(c[1]), float(c[2]))
	mat.roughness = float(c[3]) if c.size() > 3 else 0.85
	mat.metallic = float(c[4]) if c.size() > 4 else 0.0
	_prop_mats[name] = mat
	return mat


func _box(parent: Node, at: Vector3, size: Vector3, col: String) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = _prop_mat(col)
	mi.position = at
	parent.add_child(mi)
	return mi


# a cylinder along +z
func _cyl(parent: Node, at: Vector3, r: float, length: float, col: String) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = length
	cm.radial_segments = 12
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = _prop_mat(col)
	mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	mi.position = at
	parent.add_child(mi)
	return mi


func _drop_props() -> void:
	for id in _props:
		for k in _props[id]:
			var n = _props[id][k]
			if n != null and is_instance_valid(n):
				n.queue_free()
	_props.clear()


func stand_down() -> void:
	_drop_props()
	for id in _done.keys():
		for e in _done[id]:
			var mi = e[0]
			if not is_instance_valid(mi):
				continue
			if int(e[1]) == -2:
				mi.mesh = e[2]
			elif int(e[1]) < 0:
				mi.material_override = e[2]
			else:
				mi.set_surface_override_material(int(e[1]), e[2])
	_done.clear()
	_mats.clear()
	_mine_ids.clear()
	stats = {"men": 0, "surfaces": 0}
