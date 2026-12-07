extends RefCounted
# Read-only reflection: turns any Variant/Object into JSON-safe data and
# collects every script it meets, so their method signatures, constants
# (unit/kind tables live here) and source (if shipped) can be dumped.
# Never calls game methods; only reads properties.

var max_array := 12
var max_dict := 64
var max_props := 500
var scripts := {}  # key -> Script


func f(x: float) -> Variant:
	if is_nan(x) or is_inf(x):
		return str(x)
	return snappedf(x, 0.0001)


func v(value: Variant, depth: int = 1, visited: Dictionary = {}) -> Variant:
	match typeof(value):
		TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_STRING:
			return value
		TYPE_FLOAT:
			return f(value)
		TYPE_STRING_NAME, TYPE_NODE_PATH, TYPE_RID, TYPE_CALLABLE, TYPE_SIGNAL:
			return str(value)
		TYPE_VECTOR2, TYPE_VECTOR2I:
			return [f(value.x), f(value.y)]
		TYPE_VECTOR3, TYPE_VECTOR3I:
			return [f(value.x), f(value.y), f(value.z)]
		TYPE_VECTOR4, TYPE_VECTOR4I, TYPE_QUATERNION:
			return [f(value.x), f(value.y), f(value.z), f(value.w)]
		TYPE_COLOR:
			return [f(value.r), f(value.g), f(value.b), f(value.a)]
		TYPE_RECT2, TYPE_RECT2I:
			return {"pos": v(value.position), "size": v(value.size)}
		TYPE_AABB:
			return {"pos": v(value.position), "size": v(value.size)}
		TYPE_BASIS:
			return {"x": v(value.x), "y": v(value.y), "z": v(value.z)}
		TYPE_TRANSFORM3D:
			return {"origin": v(value.origin), "basis": v(value.basis)}
		TYPE_TRANSFORM2D:
			return {"origin": v(value.origin), "x": v(value.x), "y": v(value.y)}
		TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_PACKED_STRING_ARRAY, TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_VECTOR3_ARRAY, TYPE_PACKED_COLOR_ARRAY, TYPE_PACKED_VECTOR4_ARRAY:
			var head := []
			for i in range(min(value.size(), 8)):
				head.append(v(value[i], 0, visited))
			return {"$packed": type_string(typeof(value)), "size": value.size(), "head": head}
		TYPE_ARRAY:
			var out := {"$array": value.size()}
			if depth > 0 and value.size() > 0:
				var items := []
				for i in range(min(value.size(), max_array)):
					items.append(v(value[i], depth - 1, visited))
				out["items"] = items
			return out
		TYPE_DICTIONARY:
			var out := {"$dict": value.size()}
			if depth > 0 and value.size() > 0:
				var items := {}
				var n := 0
				for k in value.keys():
					if n >= max_dict:
						break
					items[str(k)] = v(value[k], depth - 1, visited)
					n += 1
				out["items"] = items
			return out
		TYPE_OBJECT:
			return obj(value, depth, visited)
	return str(value)


func obj(o: Variant, depth: int = 1, visited: Dictionary = {}) -> Variant:
	if o == null or not is_instance_valid(o):
		return null
	var head := {"$class": o.get_class(), "$id": o.get_instance_id()}
	var s = o.get_script()
	if s != null:
		head["$script"] = note_script(s)
	if o is Node:
		head["$path"] = str(o.get_path()) if o.is_inside_tree() else str(o.name)
		if o is Node3D and o.is_inside_tree():
			head["$global_position"] = v(o.global_position)
	if o is Resource and o.resource_path != "":
		head["$res"] = o.resource_path
	if depth <= 0 or visited.has(o.get_instance_id()):
		return head
	visited[o.get_instance_id()] = true
	head["props"] = props(o, depth - 1, visited)
	if o is Node:
		var kids := []
		for c in o.get_children():
			kids.append("%s (%s)" % [c.name, c.get_class()])
			if kids.size() >= 40:
				break
		head["children"] = kids
	return head


func props(o: Object, depth: int, visited: Dictionary) -> Dictionary:
	var out := {}
	var scripted: bool = o.get_script() != null
	var n := 0
	for p in o.get_property_list():
		var name: String = p.get("name", "")
		var usage: int = p.get("usage", 0)
		if name == "" or name == "script":
			continue
		if usage & (PROPERTY_USAGE_CATEGORY | PROPERTY_USAGE_GROUP | PROPERTY_USAGE_SUBGROUP):
			continue
		var want: bool
		if scripted:
			want = (usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0
		else:
			want = (usage & PROPERTY_USAGE_STORAGE) != 0
		if not want:
			continue
		out[name] = v(o.get(name), depth, visited)
		n += 1
		if n >= max_props:
			out["$truncated"] = true
			break
	return out


# Scalar-only snapshot used by the behaviour recorder (cheap, diffable).
func scalars(o: Object) -> Dictionary:
	var out := {}
	if o == null or not is_instance_valid(o):
		return out
	for p in o.get_property_list():
		if (p.get("usage", 0) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var name: String = p["name"]
		var val = o.get(name)
		match typeof(val):
			TYPE_BOOL, TYPE_INT, TYPE_STRING, TYPE_STRING_NAME:
				out[name] = val if typeof(val) != TYPE_STRING_NAME else str(val)
			TYPE_FLOAT:
				out[name] = snappedf(val, 0.01) if is_finite(val) else str(val)
			TYPE_VECTOR3:
				out[name] = [snappedf(val.x, 0.05), snappedf(val.y, 0.05), snappedf(val.z, 0.05)] if is_finite(val.x) else str(val)
			TYPE_OBJECT:
				out[name] = ("%s#%d" % [val.get_class(), val.get_instance_id()]) if val != null and is_instance_valid(val) else null
			TYPE_ARRAY, TYPE_DICTIONARY:
				out[name] = "%s[%d]" % [type_string(typeof(val)), val.size()]
	return out


func note_script(s: Script) -> String:
	var key: String = s.resource_path
	if key == "":
		key = "inner:%d" % s.get_instance_id()
	if not scripts.has(key):
		scripts[key] = s
	return key


func script_info(s: Script) -> Dictionary:
	var d := {
		"path": s.resource_path,
		"instance_base_type": str(s.get_instance_base_type()),
		"base_chain": [],
		"methods": [],
		"properties": [],
		"signals": [],
		"constants": {},
		"source_available": false,
	}
	var b = s.get_base_script()
	while b != null:
		d["base_chain"].append(note_script(b))
		b = b.get_base_script()
	for m in s.get_script_method_list():
		var args := []
		for a in m.get("args", []):
			args.append("%s: %s" % [a.get("name", "?"), type_string(a.get("type", 0))])
		d["methods"].append({
			"name": m.get("name", ""),
			"args": args,
			"defaults": v(m.get("default_args", []), 1),
			"returns": type_string(m.get("return", {}).get("type", 0)),
		})
	for p in s.get_script_property_list():
		d["properties"].append("%s: %s" % [p.get("name", ""), type_string(p.get("type", 0))])
	for sg in s.get_script_signal_list():
		d["signals"].append(sg.get("name", ""))
	# Constants hold the interesting tables (kinds, loadouts, prices), so dig deep.
	var old_arr := max_array
	var old_dict := max_dict
	max_array = 256
	max_dict = 256
	var consts := s.get_script_constant_map()
	for k in consts.keys():
		d["constants"][str(k)] = v(consts[k], 4, {})
	max_array = old_arr
	max_dict = old_dict
	if s is GDScript and s.source_code.length() > 0:
		d["source_available"] = true
		d["source_lines"] = s.source_code.count("\n") + 1
	return d
