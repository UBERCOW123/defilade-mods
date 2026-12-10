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
var _helmet_mesh = null         # one_helmet sets: the shared helmet (helmet.json)
var _cloud: Dictionary = {}     # Vector3i cell -> PackedVector3Array: bare-head points (head_cloud.json)
var _stripped: Dictionary = {}  # source body mesh id -> its copy without helmet (or null: leave it)
var _mine_meshes: Dictionary = {}   # ids of meshes we made
var _look_body = null           # one_look sets: [Mesh, Skin] of that look's body, taken from a live soldier
var _look_seek := 0.0
var _tape_meshes: Dictionary = {}   # body mesh id -> right-arm tape overlay mesh
var _tape_mat = null
var types = null                # lib/types.gd (set by main): which gun model each unit type carries
var _gun_meshes: Dictionary = {}    # model name -> ArrayMesh (false: tried, missing)
var _gun_mat = null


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
	_load_helmet()


# Per-set options (skin.set_opts):
#   one_helmet  every man wears one helmet: each body's own helmet, NVG and
#               ear cups are cut out of his mesh (whatever lies away from a
#               bare head, head_cloud.json) and the shared helmet
#               (helmet.json) hangs on his Head bone. Both files come from
#               tools/skin_auto.py.
#   one_look    every man wears copies of one of the game's five US
#               outfits (its body mesh, taken from any soldier the game
#               dressed in it), as the game itself dresses its men: no mesh
#               cutting, the game's own model as it is
#   tape_off    the game's squad tape (shader detail mask) is switched off;
#               the set's atlas paints its own armband
func _opt(k: String, d):
	return ((B.get("set_opts", {}) as Dictionary).get(_set, {}) as Dictionary).get(k, d)


func _read_json(rel: String):
	var path: String = api.mod_dir.path_join(rel)
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _load_helmet() -> void:
	_look_body = null
	_tape_mat = null
	_tape_meshes.clear()
	_helmet_mesh = null
	_cloud.clear()
	_stripped.clear()
	if not _opt("one_helmet", false):
		return
	var hj = _read_json(_dir() + "helmet.json")
	var cj = _read_json(_dir() + "head_cloud.json")
	if typeof(hj) != TYPE_DICTIONARY or typeof(cj) != TYPE_ARRAY:
		api.log_warn("future_soldier: skin: no helmet.json / head_cloud.json in " + _dir() + " (run tools/skin_auto.py)")
		return
	var P := PackedVector3Array()
	for v in hj["pos"]:
		P.append(Vector3(v[0], v[1], v[2]))
	var N := PackedVector3Array()
	for v in hj["nrm"]:
		N.append(Vector3(v[0], v[1], v[2]))
	var UV := PackedVector2Array()
	for v in hj["uv"]:
		UV.append(Vector2(v[0], v[1]))
	# glTF winds front faces counter-clockwise, Godot clockwise: flip each
	# triangle, or only the helmet's inside shows
	var I := PackedInt32Array()
	var raw: Array = hj["idx"]
	for t in range(0, raw.size() - 2, 3):
		I.append(int(raw[t]))
		I.append(int(raw[t + 2]))
		I.append(int(raw[t + 1]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = P
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.resource_name = "fs_helmet"
	_helmet_mesh = am
	_mine_meshes[am.get_instance_id()] = true
	for v in cj:
		var p := Vector3(v[0], v[1], v[2])
		var c := _cell(p)
		if not _cloud.has(c):
			_cloud[c] = PackedVector3Array()
		_cloud[c].append(p)
	api.log_info("future_soldier: skin: shared helmet %d tris, head cloud %d points" % [I.size() / 3, cj.size()])


const CELL := 0.02


func _cell(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x / CELL), floori(p.y / CELL), floori(p.z / CELL))


func _near_head(p: Vector3, r: float) -> bool:
	var c := _cell(p)
	var r2 := r * r
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				var pts = _cloud.get(c + Vector3i(dx, dy, dz))
				if pts == null:
					continue
				for q in pts:
					if p.distance_squared_to(q) <= r2:
						return true
	return false


# A copy of a body mesh without its helmet: triangles above the neck that
# lie off the bare head (6 mm; 2 cm on the face, so balaclava and glasses
# stay) are dropped. Same vertices, bones and weights, fewer indices.
func _strip(src: Mesh):
	var sid := src.get_instance_id()
	if _stripped.has(sid):
		return _stripped[sid]
	var out = null
	if src is ArrayMesh and src.get_blend_shape_count() == 0:
		var am := ArrayMesh.new()
		var cut := 0
		for s in src.get_surface_count():
			var arr: Array = src.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if idx.is_empty():
				for k in v.size():
					idx.append(k)
			var keep := PackedInt32Array()
			for t in range(0, idx.size() - 2, 3):
				var c: Vector3 = (v[idx[t]] + v[idx[t + 1]] + v[idx[t + 2]]) / 3.0
				if c.y > 1.5:
					var face := c.y < 1.745 and c.z > 0.03
					if not _near_head(c, 0.02 if face else 0.006):
						cut += 1
						continue
				keep.append(idx[t])
				keep.append(idx[t + 1])
				keep.append(idx[t + 2])
			arr[Mesh.ARRAY_INDEX] = keep
			var flags: int = src.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
			am.surface_set_material(s, src.surface_get_material(s))
		am.resource_name = src.resource_name
		_mine_meshes[am.get_instance_id()] = true
		out = am
		api.log_info("future_soldier: skin: %s helmet cut (%d triangles)" % [src.resource_name, cut])
	_stripped[sid] = out
	return out


func _look_prefix() -> String:
	return "mc_%s_" % str(_opt("one_look", ""))


# The wanted outfit's body: from our men first, then any soldier on the map.
func _seek_look(members: Array) -> void:
	var want := _look_prefix()
	var pool: Array = members.duplicate()
	if not members.is_empty() and is_instance_valid(members[0]) and members[0].get_parent() != null:
		pool.append_array(members[0].get_parent().get_children())
	for m in pool:
		if not is_instance_valid(m) or not (m is Node3D):
			continue
		for mi in _meshes(m):
			if mi.mesh != null and str(mi.mesh.resource_name).begins_with(want):
				_look_body = [mi.mesh, mi.skin]
				api.log_info("future_soldier: skin: everyone wears " + str(mi.mesh.resource_name))
				return


func _swap_look(mi, list: Array) -> void:
	if _look_body == null:
		return
	var name := str(mi.mesh.resource_name)
	if not name.begins_with("mc_") or name.begins_with(_look_prefix()) or mi.mesh == _look_body[0]:
		return
	list.append([mi, -3, [mi.mesh, mi.skin]])
	mi.mesh = _look_body[0]
	if _look_body[1] != null:
		mi.skin = _look_body[1]


func _strip_body(mi, list: Array) -> void:
	if _helmet_mesh == null or _mine_meshes.has(mi.mesh.get_instance_id()):
		return
	if not str(mi.mesh.resource_name).begins_with("mc_"):
		return
	var to = _strip(mi.mesh)
	if to == null:
		return
	list.append([mi, -2, mi.mesh])
	mi.mesh = to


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
	if str(_opt("one_look", "")) != "" and _look_body == null:
		_seek_look(members)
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
		_swap_look(mi, list)
		_strip_body(mi, list)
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
			if _opt("tape_off", false):
				if mine is ShaderMaterial:
					mine.set_shader_parameter("use_detail", false)
				elif mine is BaseMaterial3D:
					mine.detail_enabled = false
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
# a prop with its own "sets" list shows only in those; without one, in all
# the sets props.sets names
func _in_sets(d: Dictionary) -> bool:
	return not d.has("sets") or (d["sets"] as Array).has(_set)


# "roles": only men with one of these fs_role values; "skip_roles": everyone
# but them. Without either, every man.
func _in_role(d: Dictionary, m) -> bool:
	var r := str(m.get_meta("fs_role", ""))
	if d.has("roles") and not (d["roles"] as Array).has(r):
		return false
	return not (d.get("skip_roles", []) as Array).has(r)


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
	var tape = have.get("tape")
	if tape == null or not is_instance_valid(tape):
		tape = _make_tape(m, P)
		if tape != null:
			have["tape"] = tape
	var back = have.get("back")
	if back == null or not is_instance_valid(back):
		back = _make_back(m, P)
		if back != null:
			have["back"] = back
	var ruck = have.get("ruck")
	if ruck == null or not is_instance_valid(ruck):
		ruck = _make_back(m, P, "ruck")
		if ruck != null:
			have["ruck"] = ruck
	var holster = have.get("holster")   # the grenadier's M18 sidearm (props.holster)
	if holster == null or not is_instance_valid(holster):
		holster = _make_back(m, P, "holster")
		if holster != null:
			have["holster"] = holster
	var pgs = have.get("pgs")
	if pgs == null or not is_instance_valid(pgs[0]):
		pgs = _make_pgs(m, P)
		if pgs != null:
			have["pgs"] = pgs
	elif pgs != null:
		_pgs_follow(m, P, pgs)
	var arms = have.get("arms")
	if arms == null or not is_instance_valid(arms[0]):
		arms = _make_armbands(m, P)
		if arms != null:
			have["arms"] = arms
	var model = have.get("gun")
	if model == null or not is_instance_valid(model[0]):
		model = _make_gun(m, P)
		if model != null:
			have["gun"] = model
	elif model != null:
		_gun_follow(m, P, model)
	var gun = have.get("m250")
	if model != null and str(model[3]) == "node":
		pass   # his own M250 model is on: no stand-in
	elif gun == null or not is_instance_valid(gun[0]):
		gun = _make_m250(m, P)
		if gun != null:
			have["m250"] = gun
	elif gun != null:
		_hide_stock(gun)
	var sup = have.get("sup")
	if model != null:
		if sup != null and is_instance_valid(sup):
			sup.queue_free()   # the model has its own suppressor
		have.erase("sup")
	elif not _in_role((P.get("suppressor", {}) as Dictionary), m):
		pass   # e.g. the grenadier: his PGS has a muzzle brake, and his rifle is hidden
	elif sup == null or not is_instance_valid(sup) or not sup.get_parent().is_visible_in_tree():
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
	if H.is_empty() or not _in_sets(H):
		return null
	var sk = _skeleton(m)
	if sk == null:
		return null
	var bone: int = sk.find_bone(str(H.get("bone", "Head")))
	if bone < 0:
		return null
	var look := str(m.get("look"))
	if _helmet_mesh != null:
		look = str(H.get("shared_look", "3"))   # everyone wears look 3's helmet
	elif str(_opt("one_look", "")) != "":
		look = str(_opt("one_look", ""))        # everyone wears this outfit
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
	if _helmet_mesh != null:
		var hm := MeshInstance3D.new()
		hm.name = "FS_Helmet"
		hm.mesh = _helmet_mesh
		for mi in _meshes(m):
			if mi.mesh != null and str(mi.mesh.resource_name).begins_with("mc_"):
				hm.material_override = mi.get_active_material(0)
				break
		root.add_child(hm)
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
	if vis.size() == 3 and (H.get("visor_sets", []) as Array).has(_set):
		var vs: Array = H.get("visor_size", [0.15, 0.04, 0.008])
		_box(root, Vector3(float(vis[0]), float(vis[1]), float(vis[2])), Vector3(float(vs[0]), float(vs[1]), float(vs[2])), "visor")
	# two sensor pods on top
	var pods: Array = at.get("pods", [])
	if pods.size() == 3:
		var ps: Array = H.get("pod_size", [0.026, 0.03, 0.04])
		for sx in [-1.0, 1.0]:
			_box(root, Vector3(float(pods[0]) * sx, float(pods[1]), float(pods[2])), Vector3(float(ps[0]), float(ps[1]), float(ps[2])), "coyote_dark")
	return att


# A band round each upper arm (props.armband, for the sets it names): the
# squad tape's arm and leg bands share texels in the atlas, so an armband
# alone has to be geometry. Body-model coordinates as for the head props;
# the bone is whichever upper arm sits on that side.
func _make_armbands(m, P: Dictionary):
	var A: Dictionary = P.get("armband", {})
	if A.is_empty() or not (A.get("sets", []) as Array).has(_set):
		return null
	var sk = _skeleton(m)
	if sk == null:
		return null
	var at: Array = A.get("at", [0.34, 1.455, -0.002])
	var out := []
	for side in [-1.0, 1.0]:
		var bone := -1
		for nm in ["LeftUpperArm", "RightUpperArm"]:
			var b: int = sk.find_bone(nm)
			if b >= 0 and sk.get_bone_global_rest(b).origin.x * side > 0.0:
				bone = b
		if bone < 0:
			continue
		var att := BoneAttachment3D.new()
		att.name = "FS_Armband"
		att.bone_name = sk.get_bone_name(bone)
		sk.add_child(att)
		var root := Node3D.new()
		root.transform = sk.get_bone_global_rest(bone).affine_inverse()
		att.add_child(root)
		var band := _cyl(root, Vector3(float(at[0]) * side, float(at[1]), float(at[2])), float(A.get("radius", 0.088)), float(A.get("width", 0.055)), "armband")
		band.rotation = Vector3(0.0, 0.0, PI * 0.5)   # round the arm (T-pose: along x)
		band.scale = Vector3(1.0, 1.0, float(A.get("flat", 0.95)))
		out.append(att)
	return out if not out.is_empty() else null


# Squad tape on the right arm only (props.tape): the game's tape bands arms
# and legs from one set of texels, so it is switched off (tape_off) and this
# overlay carries it instead: a copy of the body's right upper-arm
# triangles, pushed 2.5 mm out, skinned to the same skeleton, textured with
# tape_right_arm.png (tools/skin_auto.py: blue where the game's tape mask
# has tape, worn, clear elsewhere).
func _make_tape(m, P: Dictionary):
	var D: Dictionary = P.get("tape", {})
	if D.is_empty() or not _in_sets(D):
		return null
	var body = null
	for mi in _meshes(m):
		if mi.mesh != null and str(mi.mesh.resource_name).begins_with("mc_"):
			body = mi
			break
	if body == null or body.get_parent() == null:
		return null
	if _tape_mat == null:
		var t = _file_tex(_dir() + str(D.get("file", "tape_right_arm.png")))
		if t == null:
			return null
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = t
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.5
		mat.roughness = 0.75
		_tape_mat = mat
	var mesh = _tape_mesh(body.mesh, D)
	if mesh == null:
		return null
	var ov := MeshInstance3D.new()
	ov.name = "FS_Tape"
	ov.mesh = mesh
	ov.material_override = _tape_mat
	body.get_parent().add_child(ov)
	ov.transform = body.transform
	ov.skin = body.skin
	ov.skeleton = NodePath("..")
	return ov


func _tape_mesh(src: Mesh, D: Dictionary):
	var sid := src.get_instance_id()
	if _tape_meshes.has(sid):
		return _tape_meshes[sid]
	var out = null
	var side := float(D.get("side_x", -1.0))     # soldier's right = -x (he faces +z)
	var x0 := float(D.get("arm_x", 0.22))
	var y0 := float(D.get("arm_y", 1.25))
	var push := float(D.get("push", 0.0025))
	if src is ArrayMesh and src.get_surface_count() > 0:
		var arr: Array = src.surface_get_arrays(0)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var n = arr[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var keep := PackedInt32Array()
		for t in range(0, idx.size() - 2, 3):
			var c: Vector3 = (v[idx[t]] + v[idx[t + 1]] + v[idx[t + 2]]) / 3.0
			if c.x * side > x0 and c.y > y0:
				keep.append(idx[t])
				keep.append(idx[t + 1])
				keep.append(idx[t + 2])
		if not keep.is_empty():
			if n != null and n.size() == v.size():
				for k in v.size():
					v[k] += n[k] * push
				arr[Mesh.ARRAY_VERTEX] = v
			arr[Mesh.ARRAY_INDEX] = keep
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, src.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
			am.resource_name = "fs_tape"
			_mine_meshes[am.get_instance_id()] = true
			out = am
	_tape_meshes[sid] = out
	return out


# Kit on the back of the plate carrier (props.back, and props.ruck for the
# roles it names): boxes and cylinders on the chest bone, body-model
# coordinates (back of the carrier at z -0.14). "role_shift": {role: [x, y, z]}
# moves the whole group for that role (the radio sits on the grenadier's
# rucksack instead of his carrier).
func _make_back(m, P: Dictionary, key: String = "back"):
	var D: Dictionary = P.get(key, {})
	if D.is_empty() or not _in_sets(D) or not _in_role(D, m):
		return null
	var sk = _skeleton(m)
	if sk == null:
		return null
	var bone := -1
	for nm in D.get("bones", ["UpperChest", "Chest", "Spine"]):
		bone = sk.find_bone(str(nm))
		if bone >= 0:
			break
	if bone < 0:
		return null
	var att := BoneAttachment3D.new()
	att.name = "FS_" + key.capitalize()
	att.bone_name = sk.get_bone_name(bone)
	sk.add_child(att)
	var root := Node3D.new()
	root.transform = sk.get_bone_global_rest(bone).affine_inverse()
	att.add_child(root)
	var holder := Node3D.new()
	var sh = (D.get("role_shift", {}) as Dictionary).get(str(m.get_meta("fs_role", "")))
	if typeof(sh) == TYPE_ARRAY and sh.size() == 3:
		holder.position = Vector3(float(sh[0]), float(sh[1]), float(sh[2]))
	root.add_child(holder)
	# "model": a mesh in body-model coordinates (models/ruck.json from
	# tools/ruck_mesh.py); its parts list is the fallback when the file is missing
	var mesh = _gun_mesh(key, {"file": str(D["model"])}, D) if D.has("model") else null
	if mesh != null:
		var mi := MeshInstance3D.new()
		mi.name = "FS_" + key.capitalize() + "_model"
		mi.mesh = mesh
		mi.material_override = _gun_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		holder.add_child(mi)
	else:
		_build_parts(holder, D.get("parts", []), null, Vector3.ZERO)
	return att


# The grenadier's PGS (props.pgs, for its roles): every rifle mesh he carries
# (name starts with props.pgs.on) is taken off every camera (layers 0) and
# the PGS mesh (models/pgs.json, tools/pgs_mesh.py: the rifle model's own
# coordinates, grip on the rifle's grip) hangs in it as a child, so it aims,
# recoils, slings and is put away exactly as the rifle would. Returns
# [first PGS node, [[hidden mesh, its layers]], [PGS nodes]], the same shape
# as the M250 so _hide_stock / _drop_props treat both alike.
func _make_pgs(m, P: Dictionary):
	var D: Dictionary = P.get("pgs", {})
	if D.is_empty() or not _in_sets(D) or not _in_role(D, m):
		return null
	if _pgs_mesh(D) == null:
		return null
	var gun := [null, [], []]
	_pgs_follow(m, P, gun)
	return gun if gun[0] != null else null


# Every tick: a rifle mesh the game (re)built since gets the PGS too.
func _pgs_follow(m, P: Dictionary, gun: Array) -> void:
	var D: Dictionary = P.get("pgs", {})
	var mesh = _pgs_mesh(D)
	if mesh == null:
		return
	for mi in _meshes(m):
		if mi.mesh == null or not str(mi.mesh.resource_name).begins_with(str(D.get("on", "blue_ac_g"))):
			continue
		if mi.get_node_or_null("FS_PGS") == null:
			var p := MeshInstance3D.new()
			p.name = "FS_PGS"
			p.mesh = mesh
			p.material_override = _pgs_mat
			var at: Array = D.get("offset", [0.0, 0.0, 0.0])
			p.position = Vector3(float(at[0]), float(at[1]), float(at[2]))
			p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.add_child(p)
			gun[2].append(p)
			if gun[0] == null:
				gun[0] = p
			gun[1].append([mi, mi.layers])
		if mi.layers != 0:
			mi.layers = 0
	if gun[0] != null and not is_instance_valid(gun[0]):
		gun[0] = null
		for p in gun[2]:
			if is_instance_valid(p):
				gun[0] = p
				break


var _pgs_cache = null   # ArrayMesh from models/pgs.json (false: tried, missing)
var _pgs_mat = null


func _pgs_mesh(D: Dictionary):
	if _pgs_cache != null:
		return _pgs_cache if _pgs_cache is Mesh else null
	_pgs_cache = false
	var d = _read_json(str(D.get("file", "models/pgs.json")))
	if typeof(d) != TYPE_DICTIONARY:
		api.log_warn("future_soldier: skin: no models/pgs.json (run tools/pgs_mesh.py); the grenadier keeps his rifle model")
		return null
	var pos: Array = d["pos"]
	var nrm: Array = d["nrm"]
	var col: Array = d["col"]
	var idx: Array = d["idx"]
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	for i in range(0, pos.size(), 3):
		P.append(Vector3(pos[i], pos[i + 1], pos[i + 2]))
		N.append(Vector3(nrm[i], nrm[i + 1], nrm[i + 2]))
		C.append(Color(col[i], col[i + 1], col[i + 2]))
	# glTF winds front faces counter-clockwise, Godot clockwise: flip each triangle
	var I := PackedInt32Array()
	for i in range(0, idx.size(), 3):
		I.append(int(idx[i]))
		I.append(int(idx[i + 2]))
		I.append(int(idx[i + 1]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = P
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.resource_name = "fs_pgs"
	_mine_meshes[am.get_instance_id()] = true
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = float(D.get("roughness", 0.7))
	mat.metallic = float(D.get("metallic", 0.15))
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED   # image-to-3D mesh: some faces may be wound inward
	_pgs_mat = mat
	_pgs_cache = am
	api.log_info("future_soldier: skin: PGS mesh %d vertices, %d triangles" % [P.size(), I.size() / 3])
	return am


# Each unit type's own gun (types.<type>.model names a props.guns.models
# entry; models/<name>.json from tools/gun_mesh.py, an image-to-3D mesh of
# the real weapon cleaned, aligned and coloured from its photo). Two ways
# to hang one, both keeping the game's gun nodes so the model aims, recoils,
# slings and is put away with them:
#   "on": a rifle mesh name prefix (blue_ac_g): every such mesh he carries
#         is taken off every camera (layers 0) and the model hangs in it,
#         in the rifle model's coordinates (grip on its grip, bore on its
#         bore). Followed every tick, as the game rebuilds rifle meshes.
#   "node": a node of his (PKM): the model hangs in it and its listed
#         meshes ("hide") are taken off every camera.
# Returns [first model node, [[hidden mesh, its layers]], [model nodes],
# "on" / "node"], the M250 stand-in's shape, so _drop_props treats all alike.
func _gun_cfg(m, P: Dictionary) -> Dictionary:
	var G: Dictionary = P.get("guns", {})
	if G.is_empty() or not _in_sets(G) or types == null:
		return {}
	var name := str(types.get_field(types.role_of(m), "model", ""))
	if name == "":
		return {}
	var D = (G.get("models", {}) as Dictionary).get(name)
	if typeof(D) != TYPE_DICTIONARY or _gun_mesh(name, D, G) == null:
		return {}
	var out: Dictionary = (D as Dictionary).duplicate()
	out["_name"] = name
	return out


func _make_gun(m, P: Dictionary):
	var D := _gun_cfg(m, P)
	if D.is_empty():
		return null
	var gun := [null, [], [], "node" if D.has("node") else "on"]
	_gun_follow(m, P, gun)
	return gun if gun[0] != null else null


func _gun_follow(m, P: Dictionary, gun: Array) -> void:
	var D := _gun_cfg(m, P)
	if D.is_empty():
		return
	var mesh = _gun_mesh(str(D["_name"]), D, P.get("guns", {}))
	if D.has("node"):
		if gun[0] == null or not is_instance_valid(gun[0]):
			var pk = m.find_child(str(D["node"]), true, false)
			if pk == null or not (pk is Node3D):
				return
			gun[0] = _gun_node(pk, mesh, D)
			gun[2].append(gun[0])
			for nm in D.get("hide", []):
				var h = pk.find_child(str(nm), true, false)
				if h is VisualInstance3D:
					gun[1].append([h, h.layers])
		_hide_stock(gun)
		return
	for mi in _meshes(m):
		if mi.mesh == null or not str(mi.mesh.resource_name).begins_with(str(D.get("on", "blue_ac_g"))):
			continue
		if mi.get_node_or_null("FS_Gun") == null:
			var p := _gun_node(mi, mesh, D)
			gun[2].append(p)
			if gun[0] == null or not is_instance_valid(gun[0]):
				gun[0] = p
			gun[1].append([mi, mi.layers])
		if mi.layers != 0:
			mi.layers = 0
	if gun[0] != null and not is_instance_valid(gun[0]):
		gun[0] = null
		for p in gun[2]:
			if is_instance_valid(p):
				gun[0] = p
				break


func _gun_node(parent: Node, mesh, D: Dictionary) -> MeshInstance3D:
	var p := MeshInstance3D.new()
	p.name = "FS_Gun"
	p.mesh = mesh
	p.material_override = _gun_mat
	var at: Array = D.get("offset", [0.0, 0.0, 0.0])
	p.position = Vector3(float(at[0]), float(at[1]), float(at[2]))
	p.scale = Vector3.ONE * float(D.get("scale", 1.0))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(p)
	return p


func _gun_mesh(name: String, D: Dictionary, G: Dictionary):
	if _gun_meshes.has(name):
		return _gun_meshes[name] if _gun_meshes[name] is Mesh else null
	_gun_meshes[name] = false
	var rel := str(D.get("file", "models/%s.json" % name))
	var d = _read_json(rel)
	if typeof(d) != TYPE_DICTIONARY:
		_warn_once("gun:" + name, "future_soldier: skin: no %s (run tools/gun_mesh.py %s); that type keeps the stock gun model" % [rel, name])
		return null
	var pos: Array = d["pos"]
	var nrm: Array = d["nrm"]
	var col: Array = d["col"]
	var idx: Array = d["idx"]
	var Pv := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	for i in range(0, pos.size(), 3):
		Pv.append(Vector3(pos[i], pos[i + 1], pos[i + 2]))
		N.append(Vector3(nrm[i], nrm[i + 1], nrm[i + 2]))
		C.append(Color(col[i], col[i + 1], col[i + 2]))
	# glTF winds front faces counter-clockwise, Godot clockwise: flip each triangle
	var I := PackedInt32Array()
	for i in range(0, idx.size(), 3):
		I.append(int(idx[i]))
		I.append(int(idx[i + 2]))
		I.append(int(idx[i + 1]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = Pv
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.resource_name = "fs_gun_" + name
	_mine_meshes[am.get_instance_id()] = true
	if _gun_mat == null:
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = float(G.get("roughness", 0.75))
		mat.metallic = float(G.get("metallic", 0.1))
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED   # image-to-3D mesh: some faces may be wound inward
		_gun_mat = mat
	_gun_meshes[name] = am
	api.log_info("future_soldier: skin: %s model %d vertices, %d triangles" % [name, Pv.size(), I.size() / 3])
	return am


func _warn_once(k: String, msg: String) -> void:
	if _warned.has(k):
		return
	_warned[k] = true
	api.log_warn(msg)


# boxes ("size", "rot" in degrees) and cylinders ("r", "len"; along +z, or
# "axis": "y" / "x") from a parts list
func _build_parts(root: Node3D, parts: Array, alt: Node3D, alt_at: Vector3) -> Array:
	var made := []
	for part in parts:
		var at: Array = part.get("at", [0, 0, 0])
		var pos := Vector3(float(at[0]), float(at[1]), float(at[2]))
		var parent: Node3D = root
		if alt != null and str(part.get("on", "")) == "Box":
			var holder := Node3D.new()
			holder.name = "FS_M250_box"
			alt.add_child(holder)
			made.append(holder)
			parent = holder
			pos -= alt_at
		var col := str(part.get("col", "coyote"))
		var mi: MeshInstance3D
		if str(part.get("shape", "box")) == "cyl":
			mi = _cyl(parent, pos, float(part.get("r", 0.01)), float(part.get("len", 0.1)), col)
			var ax := str(part.get("axis", "z"))
			if ax == "y":
				mi.rotation = Vector3.ZERO
			elif ax == "x":
				mi.rotation = Vector3(0.0, 0.0, PI * 0.5)
		else:
			var sz: Array = part.get("size", [0.05, 0.05, 0.05])
			mi = _box(parent, pos, Vector3(float(sz[0]), float(sz[1]), float(sz[2])), col)
		if part.has("rot"):
			var r: Array = part["rot"]
			mi.rotation_degrees += Vector3(float(r[0]), float(r[1]), float(r[2]))
	return made


# The M250: the game gives our gunner its PKM (nodes PKM/Gun_steel,
# Gun_wood, Cover_steel, Box/Box_olive, Box/Box_brass, with the Muzzle
# marker and the tripod beside them). Those meshes are taken off every
# camera (layers 0, so the game showing or hiding them changes nothing) and
# a stand-in built from boxes and cylinders (props.m250.parts, in the PKM
# node's own coordinates: +z to the muzzle at 0.841, bore height 0.065) is
# hung in the same node, so it aims, recoils and is put away with the gun.
# A part with "on": "Box" hangs in the game's Box node and moves with it.
func _make_m250(m, P: Dictionary):
	var G: Dictionary = P.get("m250", {})
	if G.is_empty() or not _in_sets(G):
		return null
	var pk = m.find_child(str(G.get("node", "PKM")), true, false)
	if pk == null or not (pk is Node3D):
		return null
	var root := Node3D.new()
	root.name = "FS_M250"
	pk.add_child(root)
	var box = pk.get_node_or_null("Box")
	var made := [root]
	made.append_array(_build_parts(root, G.get("parts", []), box, box.position if box != null else Vector3.ZERO))
	var hidden := []
	for nm in G.get("hide", ["Gun_steel", "Gun_wood", "Cover_steel", "Box_olive", "Box_brass"]):
		var h = pk.find_child(str(nm), true, false)
		if h is VisualInstance3D:
			hidden.append([h, h.layers])
	var gun := [root, hidden, made]
	_hide_stock(gun)
	return gun


func _hide_stock(gun: Array) -> void:
	for e in gun[1]:
		if is_instance_valid(e[0]):
			e[0].layers = 0


func _make_suppressor(m, P: Dictionary):
	var S: Dictionary = P.get("suppressor", {})
	if S.is_empty() or not _in_sets(S):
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
			if k == "m250" or k == "pgs" or k == "gun":
				for e in n[1]:
					if is_instance_valid(e[0]):
						e[0].layers = e[1]
				for e in n[2]:
					if is_instance_valid(e):
						e.queue_free()
			elif n is Array:
				for e in n:
					if e != null and is_instance_valid(e):
						e.queue_free()
			elif n != null and is_instance_valid(n):
				n.queue_free()
	_props.clear()


func stand_down() -> void:
	_drop_props()
	for id in _done.keys():
		for e in _done[id]:
			var mi = e[0]
			if not is_instance_valid(mi):
				continue
			if int(e[1]) == -3:
				mi.mesh = e[2][0]
				mi.skin = e[2][1]
			elif int(e[1]) == -2:
				mi.mesh = e[2]
			elif int(e[1]) < 0:
				mi.material_override = e[2]
			else:
				mi.set_surface_override_material(int(e[1]), e[2])
	_done.clear()
	_mats.clear()
	_mine_ids.clear()
	stats = {"men": 0, "surfaces": 0}
