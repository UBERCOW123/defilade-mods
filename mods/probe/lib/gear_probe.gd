extends RefCounted
# Gear probe (PgUp): how soldiers carry their weapons and kit, for the
# Future Infantry weapon models (M7, M8, M250, Rattler, PGS).
#
# For one soldier of each (team, class kind), every selected soldier and one
# Future Infantry man of each role, writes out/gear_<time>/gear.json:
#   tree      every node under the soldier: class, script, visible, local
#             and soldier-relative position/rotation/scale, and for
#               BoneAttachment3D  the bone it follows
#               MeshInstance3D    mesh (source path, surfaces, tris, size),
#                                 skinned or not, skeleton path, and every
#                                 surface material: shader path and texture
#                                 parameters (which atlas it uses)
#               Skeleton3D        its bone names (first one only)
#   props     soldier, class (cls) and brain fields whose names mention
#             weapon / gun / rifle / pistol / mesh / model / hand / muzzle /
#             attach / helmet / vest / kit / gear / look, with their values
#   methods   soldier methods with those words
#   far       Node3D nodes NOT under the soldier that sit within 1.5 m of his
#             hands (a weapon drawn by a separate renderer would show here)
# and exports each distinct mesh it finds that is not a body (.glb + .res
# under meshes/) as Blender reference for lining up our models.

const WORDS := "weapon|gun|rifle|pistol|mesh|model|hand|muzzle|attach|helmet|vest|kit|gear|look|optic|scope|sling|barrel|mag"

var api = null
var R = null
var A = null
var out := ""
var _bones_done := false
var _re := RegEx.new()


func run(a, reflect, assets, dir: String, soldiers: Array, selected: Array) -> Dictionary:
	api = a
	R = reflect
	A = assets
	out = dir
	_re.compile("(?i)(" + WORDS + ")")
	var picks := _pick(soldiers, selected)
	var res := {"soldiers": [], "meshes_exported": 0}
	for p in picks:
		res["soldiers"].append(_soldier(p[0], p[1]))
	res["meshes_exported"] = A.index["meshes"].size()
	res["mesh_index"] = A.index["meshes"]
	return res


func _pick(soldiers: Array, selected: Array) -> Array:
	var out_l := []
	var seen := {}
	for s in selected:
		if is_instance_valid(s):
			out_l.append([s, "selected"])
			seen[s.get_instance_id()] = true
	var by := {}
	for s in soldiers:
		if not is_instance_valid(s) or seen.has(s.get_instance_id()):
			continue
		var c = s.get("cls")
		var kind: int = int(c.get("kind")) if c != null and typeof(c) == TYPE_OBJECT and typeof(c.get("kind")) == TYPE_INT else -1
		var key := "team%s_kind%d" % [str(s.get("team")), kind]
		if s.has_meta("fs_member"):
			key = "fs_" + str(s.get_meta("fs_role", "?"))
		if by.has(key):
			continue
		by[key] = true
		out_l.append([s, key])
		if out_l.size() >= 24:
			break
	return out_l


func _soldier(s, why: String) -> Dictionary:
	var d := {"why": why, "name": str(s.name), "class": s.get_class(), "script": _script(s),
		"team": s.get("team"), "fs_role": str(s.get_meta("fs_role", "")), "fs_weapon": str(s.get_meta("fs_weapon", ""))}
	var c = s.get("cls")
	if c != null and typeof(c) == TYPE_OBJECT:
		d["kind"] = c.get("kind")
		d["cls_props"] = _props(c)
	d["props"] = _props(s)
	var br = s.get_node_or_null("Brain")
	if br != null:
		d["brain_props"] = _props(br)
	var ms := []
	for m in s.get_method_list():
		if _re.search(str(m["name"])) != null:
			ms.append(str(m["name"]) + "(" + ", ".join(PackedStringArray(m["args"].map(func(x): return str(x["name"])))) + ")")
	d["methods"] = ms
	d["tree"] = _tree(s, s, 0)
	d["far"] = _near_hands(s)
	return d


func _props(o: Object) -> Dictionary:
	var out_d := {}
	for p in o.get_property_list():
		var n := str(p["name"])
		if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0 or _re.search(n) == null:
			continue
		out_d[n] = _val(o.get(n))
	return out_d


func _val(v) -> Variant:
	if typeof(v) == TYPE_OBJECT:
		if v == null or not is_instance_valid(v):
			return null
		var r := {"class": v.get_class()}
		if v is Resource:
			r["path"] = v.resource_path
		if v is Node:
			r["name"] = str(v.name)
			r["node_path"] = str(v.get_path())
		var sc = v.get_script()
		if sc != null:
			r["script"] = str(sc.resource_path)
		return r
	if typeof(v) == TYPE_ARRAY:
		var a := []
		for x in (v as Array).slice(0, 8):
			a.append(_val(x))
		return {"array": (v as Array).size(), "first": a}
	if typeof(v) == TYPE_DICTIONARY:
		return {"dict": (v as Dictionary).size(), "keys": (v as Dictionary).keys().slice(0, 12).map(func(k): return str(k))}
	return R.v(v, 1)


func _tree(n: Node, body: Node, depth: int) -> Array:
	var out_a := []
	if depth > 10:
		return out_a
	for c in n.get_children():
		var e := {"name": str(c.name), "class": c.get_class(), "script": _script(c)}
		if c is Node3D:
			e["visible"] = c.visible
			e["pos"] = R.v(c.position)
			e["rot_deg"] = R.v(c.rotation_degrees)
			e["scale"] = R.v(c.scale)
			if body is Node3D:
				var rel: Transform3D = (body as Node3D).global_transform.affine_inverse() * (c as Node3D).global_transform
				e["body_pos"] = R.v(rel.origin)
				e["body_basis_euler_deg"] = R.v(rel.basis.get_euler() * (180.0 / PI))
		if c is BoneAttachment3D:
			e["bone_name"] = str(c.bone_name)
			e["bone_idx"] = c.bone_idx
		if c is Skeleton3D:
			e["bones"] = c.get_bone_count()
			if not _bones_done:
				_bones_done = true
				var names := []
				for i in c.get_bone_count():
					names.append([i, str(c.get_bone_name(i)), c.get_bone_parent(i)])
				e["bone_list"] = names
		if c is MeshInstance3D:
			e["mesh"] = _mesh(c)
		if c is MultiMeshInstance3D:
			e["multimesh"] = true
		var kids := _tree(c, body, depth + 1)
		if not kids.is_empty():
			e["children"] = kids
		out_a.append(e)
	return out_a


func _mesh(mi: MeshInstance3D) -> Dictionary:
	var m = mi.mesh
	var d := {"skinned": mi.skin != null, "skeleton": str(mi.skeleton), "has_override": mi.material_override != null}
	if m == null:
		return d
	d["src"] = m.resource_path
	d["mesh_name"] = m.resource_name
	d["surfaces"] = m.get_surface_count()
	d["aabb_size"] = R.v(m.get_aabb().size)
	var mats := []
	var atlases := []
	for i in m.get_surface_count():
		var mat = mi.get_active_material(i)
		var md := {"class": mat.get_class() if mat != null else "none"}
		if mat is ShaderMaterial:
			md["shader"] = mat.shader.resource_path if mat.shader != null else ""
			var tex := {}
			for u in (mat.shader.get_shader_uniform_list() if mat.shader != null else []):
				var v = mat.get_shader_parameter(u["name"])
				if v is Texture2D:
					tex[str(u["name"])] = v.resource_path
					atlases.append(v.resource_path.get_file())
			md["textures"] = tex
		elif mat is BaseMaterial3D:
			md["albedo_tex"] = mat.albedo_texture.resource_path if mat.albedo_texture != null else ""
		mats.append(md)
	d["materials"] = mats
	d["atlases"] = atlases
	# export anything that isn't a US/RU body (bodies are already in art/reference)
	var body := false
	for a in atlases:
		if str(a).begins_with("west_mc") or str(a).begins_with("east_ru") or str(a).begins_with("red_atlas"):
			body = true
	if not body or mi.skin == null:
		var info: Dictionary = A.mesh(m, str(mi.name))
		d["exported"] = info.get("glb", info.get("file", ""))
	return d


# Node3Ds outside the soldier's subtree within 1.5 m of his hands.
func _near_hands(s) -> Array:
	var sk = _find_skel(s)
	var hands := []
	if sk != null:
		for i in sk.get_bone_count():
			var bn := str(sk.get_bone_name(i))
			if bn.findn("hand") >= 0 and bn.findn("thumb") < 0 and bn.findn("index") < 0:
				hands.append((sk.global_transform * sk.get_bone_global_pose(i)).origin)
	if hands.is_empty() and s is Node3D:
		hands.append((s as Node3D).global_position + Vector3(0, 1.2, 0))
	var out_a := []
	var root = s.get_tree().current_scene if s.get_tree() != null else null
	if root == null:
		return out_a
	_scan(root, s, hands, out_a, 0)
	return out_a


func _scan(n: Node, s: Node, hands: Array, out_a: Array, depth: int) -> void:
	if depth > 14 or out_a.size() >= 40 or n == s:
		return
	if n is Node3D and not (n is CharacterBody3D):
		var p: Vector3 = (n as Node3D).global_position
		for h in hands:
			if p.distance_to(h) < 1.5:
				var e := {"name": str(n.name), "class": n.get_class(), "path": str(n.get_path()), "script": _script(n), "d": snappedf(p.distance_to(h), 0.01)}
				if n is MeshInstance3D:
					e["mesh"] = _mesh(n)
				out_a.append(e)
				break
	for c in n.get_children():
		_scan(c, s, hands, out_a, depth + 1)


func _find_skel(n: Node):
	for c in n.get_children():
		if c is Skeleton3D:
			return c
		var k = _find_skel(c)
		if k != null:
			return k
	return null


func _script(o: Object) -> String:
	var sc = o.get_script()
	return str(sc.resource_path) if sc != null else ""
