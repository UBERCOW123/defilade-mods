extends RefCounted
# Future Infantry skin: our men wear their own texture atlases.
#
# A US soldier's colour comes from one texture, the albedo_tex parameter of
# his ShaderMaterial (res://shaders/soldier_blood.gdshader), west_mc_atlas.
# For each of our men, every mesh surface (body, separate helmet, weapon)
# whose albedo_tex is one of the stock atlases named in skin.swap gets a copy
# of its material with our PNG instead (textures/<file>, made by
# tools/skin_tiles.py). Copies are shared per stock material, so this costs
# one material per look, not per man. Other soldiers are untouched, and
# stand_down() puts every surface back.
#
# A missing PNG simply means no swap for that atlas.

var api = null
var B: Dictionary = {}

var stats := {"men": 0, "surfaces": 0}

var _tex: Dictionary = {}       # stock atlas file name -> our Texture2D (or null: none)
var _mats: Dictionary = {}      # stock material instance id -> our copy
var _done: Dictionary = {}      # man id -> [[MeshInstance3D, surface (-1 = override), previous override], ...]
var _t := 0.0
var _warned := {}


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance
	_load()


func _load() -> void:
	_tex.clear()
	var swap: Dictionary = B.get("swap", {"west_mc_atlas": "future_soldier_atlas.png"})
	for stock in swap.keys():
		var rel := "textures/" + str(swap[stock])
		var path: String = api.mod_dir.path_join(rel)
		var t = null
		if FileAccess.file_exists(path):
			# straight from the file (no resource cache), so F9 Reload Mods
			# picks up a fresh paste; mipmaps for soldiers at a distance
			var img := Image.load_from_file(path)
			if img != null and not img.is_empty():
				img.generate_mipmaps()
				t = ImageTexture.create_from_image(img)
		_tex[str(stock)] = t
		if t != null:
			api.log_info("future_soldier: skin %s -> %s" % [stock, rel])


func any() -> bool:
	for k in _tex:
		if _tex[k] != null:
			return true
	return false


func tick(delta: float, members: Array) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = float(B.get("period_s", 1.0))
	if not any():
		return
	for m in members:
		if is_instance_valid(m) and not _done.has(m.get_instance_id()):
			_dress(m)
	for id in _done.keys():
		var list: Array = _done[id]
		if list.is_empty() or not is_instance_valid(list[0][0]):
			_done.erase(id)


func _dress(m) -> void:
	var list := []
	for mi in _meshes(m):
		var ov = mi.material_override
		if ov is ShaderMaterial:
			var mine = _ours(ov)
			if mine != null:
				list.append([mi, -1, ov])
				mi.material_override = mine
			continue
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var cur = mi.get_active_material(i)
			if not (cur is ShaderMaterial):
				continue
			var mine = _ours(cur)
			if mine == null:
				continue
			list.append([mi, i, mi.get_surface_override_material(i)])
			mi.set_surface_override_material(i, mine)
	_done[m.get_instance_id()] = list
	if not list.is_empty():
		stats["men"] += 1
		stats["surfaces"] += list.size()


# Our copy of a stock material, or null when its albedo isn't one we swap.
func _ours(mat):
	var key: int = mat.get_instance_id()
	if _mats.has(key):
		return _mats[key]
	var param := str(B.get("param", "albedo_tex"))
	var cur = mat.get_shader_parameter(param)
	var mine = null
	if cur is Texture2D:
		var stock := str(cur.resource_path).get_file().get_basename()
		var t = _tex.get(stock)
		if t != null:
			mine = mat.duplicate()
			mine.set_shader_parameter(param, t)
	_mats[key] = mine
	return mine


func _meshes(n) -> Array:
	var out := []
	for c in n.get_children():
		if c is MeshInstance3D:
			out.append(c)
		out.append_array(_meshes(c))
	return out


func stand_down() -> void:
	for id in _done.keys():
		for e in _done[id]:
			var mi = e[0]
			if not is_instance_valid(mi):
				continue
			if int(e[1]) < 0:
				mi.material_override = e[2]
			else:
				mi.set_surface_override_material(int(e[1]), e[2])
	_done.clear()
	_mats.clear()
	stats = {"men": 0, "surfaces": 0}
