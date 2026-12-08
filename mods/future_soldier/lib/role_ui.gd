extends RefCounted
# Our own roles in the game's unit panel (Main/Command/Dossier,
# res://scripts/ui/dossier.gd): the grenadier shows as GRENADIER with his
# own card photo instead of RIFLEMAN and the rifleman's picture.
#
# The panel gets a role's word from _class_word(soldier, record) (the
# soldier class's NAME table, by kind) and its picture from
# photo_for(record, kind) (the buy card of that kind, cropped). Our men keep
# their game kind (a rifleman body) so everything else in the game treats
# them normally; only these two lookups, and the roster row built by
# _man_row(), are changed, and only for men whose fs_role has an entry in
# role_ui.roles.
#
# How: a subclass of dossier.gd is compiled at runtime, overriding those
# three methods (signatures copied from the base script's own method list,
# so they always match the game build); each override asks this object and
# otherwise calls the game's own method (super). The live panel is switched
# to the subclass with every script variable carried over, so nothing it
# holds is lost; release() switches it back. If the subclass does not
# compile, or the panel isn't the script we expect, nothing is changed and
# one warning is logged.

const BASE := "res://scripts/ui/dossier.gd"
const CLASS_SCRIPT := "res://scripts/units/soldier_class.gd"
const HOOKED := ["_class_word", "photo_for", "_man_row"]

var api = null
var B: Dictionary = {}
var stats := {"hooked": 0, "words": 0, "photos": 0, "rows": 0}

var _t := 0.0
var _recs: Dictionary = {}      # service record instance id -> fs_role
var _tex: Dictionary = {}       # fs_role -> Texture2D (or null)
var _node = null
var _base = null
var _sub = null
var _gave_up := false
var _warned := {}
var _stock_words: Dictionary = {}   # kind -> [NAME, TAG]


func setup(a, cfg: Dictionary) -> void:
	api = a
	B = cfg
	Engine.set_meta("fs_role_ui", self)


func tick(delta: float, members: Array) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var roles: Dictionary = B.get("roles", {})
	_recs.clear()
	for m in members:
		if not is_instance_valid(m):
			continue
		var r := str(m.get_meta("fs_role", ""))
		if not roles.has(r):
			continue
		var rec = m.get("record")
		if typeof(rec) == TYPE_OBJECT and rec != null and is_instance_valid(rec):
			_recs[rec.get_instance_id()] = r
	_hook()


func release() -> void:
	if _node != null and is_instance_valid(_node) and _base != null and _node.get_script() == _sub:
		_swap(_node, _base)
	_node = null
	if Engine.has_meta("fs_role_ui") and Engine.get_meta("fs_role_ui") == self:
		Engine.remove_meta("fs_role_ui")


# ---------------------------------------------------------------- called by the panel

func word(s) -> String:
	var r := _role_of(s)
	if r == "":
		return ""
	stats["words"] += 1
	return str((B.get("roles", {}) as Dictionary)[r].get("title", ""))


# base = what the game's own photo_for returned for this record and kind.
func photo(rec, base):
	if typeof(rec) != TYPE_OBJECT or rec == null or not is_instance_valid(rec):
		return base
	var r = _recs.get(rec.get_instance_id())
	if r == null:
		return base
	var t = _card(str(r))
	if t == null:
		return base
	stats["photos"] += 1
	if base is Texture2D or base == null:
		return t
	# a photo object holding the texture: a copy of it with ours in, so the
	# game's own (shared) rifleman photo is left alone
	if typeof(base) == TYPE_OBJECT and base.get_script() != null:
		var c = base.get_script().new()
		var swapped := false
		for p in base.get_property_list():
			if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
				continue
			var v = base.get(p["name"])
			if v is Texture2D and not swapped:
				c.set(p["name"], t)
				swapped = true
			else:
				c.set(p["name"], v)
		if swapped:
			return c
	_warn("photo", "future_soldier: role_ui: photo_for returns %s, which holds no texture we can swap; the grenadier keeps the rifleman picture." % str(base))
	return base


func row(s, d) -> void:
	var r := _role_of(s)
	if r == "" or typeof(d) != TYPE_DICTIONARY:
		return
	var cfg: Dictionary = (B.get("roles", {}) as Dictionary)[r]
	var stock := _stock(s)
	var changed := false
	for k in d.keys():
		var v = d[k]
		if typeof(v) != TYPE_STRING and typeof(v) != TYPE_STRING_NAME:
			continue
		var sv := str(v)
		if stock.size() > 0 and sv == stock[0]:
			d[k] = str(cfg.get("title", sv))
			changed = true
		elif stock.size() > 1 and sv == stock[1]:
			d[k] = str(cfg.get("tag", sv))
			changed = true
	if changed:
		stats["rows"] += 1


# ---------------------------------------------------------------- hooking

func _hook() -> void:
	if _gave_up:
		return
	Engine.set_meta("fs_role_ui", self)
	var g = api.get_game()
	var d = g.get_node_or_null(str(B.get("panel_path", "Command/Dossier"))) if g != null else null
	if d == null:
		return
	if _sub != null and d.get_script() == _sub:
		return
	var s = d.get_script()
	if s == null or str(s.resource_path) != BASE:
		_warn("base", "future_soldier: role_ui: the unit panel runs %s, not %s; grenadier title and card are off." % [str(s.resource_path) if s != null else "no script", BASE])
		_gave_up = true
		return
	if _sub == null:
		_sub = _compile(s)
		if _sub == null:
			_gave_up = true
			return
	_swap(d, _sub)
	_node = d
	_base = s
	stats["hooked"] += 1
	api.log_info("future_soldier: role_ui: unit panel hooked (grenadier title and card)")


# Switch a live node's script, keeping every script variable.
func _swap(node, scr) -> void:
	var keep := {}
	for p in node.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			keep[p["name"]] = node.get(p["name"])
	node.set_script(scr)
	for k in keep:
		node.set(k, keep[k])


func _compile(base: Script):
	var sig := {}
	for md in base.get_script_method_list():
		if HOOKED.has(str(md["name"])) and not sig.has(str(md["name"])):
			sig[str(md["name"])] = md
	for n in HOOKED:
		if not sig.has(n):
			_warn("sig", "future_soldier: role_ui: %s has no %s(); grenadier title and card are off." % [BASE, n])
			return null
	var src := "extends \"%s\"\n# generated by future_soldier lib/role_ui.gd\n" % BASE
	src += "\n" + _head(sig["_class_word"]) + "\n"
	src += "\tvar h = Engine.get_meta(\"fs_role_ui\", null)\n"
	src += "\tif h != null:\n\t\tvar w: String = h.word(%s)\n\t\tif w != \"\":\n\t\t\treturn w\n" % _arg(sig["_class_word"], 0)
	src += "\treturn super(%s)\n" % _args(sig["_class_word"])
	src += "\n" + _head(sig["photo_for"]) + "\n"
	src += "\tvar p = super(%s)\n" % _args(sig["photo_for"])
	src += "\tvar h = Engine.get_meta(\"fs_role_ui\", null)\n"
	src += "\tif h != null:\n\t\treturn h.photo(%s, p)\n\treturn p\n" % _arg(sig["photo_for"], 0)
	src += "\n" + _head(sig["_man_row"]) + "\n"
	src += "\tvar d = super(%s)\n" % _args(sig["_man_row"])
	src += "\tvar h = Engine.get_meta(\"fs_role_ui\", null)\n"
	src += "\tif h != null:\n\t\th.row(%s, d)\n\treturn d\n" % _arg(sig["_man_row"], 0)
	var gs := GDScript.new()
	gs.source_code = src
	var err := gs.reload()
	if err != OK:
		api.log_warn("future_soldier: role_ui: the panel subclass did not compile (error %d); grenadier title and card are off. Source:\n%s" % [err, src])
		return null
	return gs


# "func name(a: T, b: U = default) -> R:" from a method-list entry
func _head(md: Dictionary) -> String:
	var parts := []
	var args: Array = md["args"]
	var defs: Array = md.get("default_args", [])
	var first_def := args.size() - defs.size()
	for i in args.size():
		var a: Dictionary = args[i]
		var s := "a%d" % i
		var t := _type(a)
		if t != "":
			s += ": " + t
		if i >= first_def:
			s += " = " + var_to_str(defs[i - first_def])
		parts.append(s)
	var ret := _type(md.get("return", {}))
	var r := ""
	if ret != "":
		r = " -> " + ret
	elif _is_void(md.get("return", {})):
		r = " -> void"
	return "func %s(%s)%s:" % [md["name"], ", ".join(PackedStringArray(parts)), r]


func _type(p: Dictionary) -> String:
	if p.is_empty():
		return ""
	var t := int(p.get("type", TYPE_NIL))
	if t == TYPE_NIL:
		return ""
	if t == TYPE_OBJECT:
		var cn := str(p.get("class_name", ""))
		return cn if cn != "" else "Object"
	if t == TYPE_ARRAY and int(p.get("hint", 0)) == PROPERTY_HINT_ARRAY_TYPE and str(p.get("hint_string", "")) != "":
		return "Array[%s]" % p["hint_string"]
	return type_string(t)


func _is_void(p: Dictionary) -> bool:
	return not p.is_empty() and int(p.get("type", TYPE_NIL)) == TYPE_NIL and not (int(p.get("usage", 0)) & PROPERTY_USAGE_NIL_IS_VARIANT)


func _args(md: Dictionary) -> String:
	var a := []
	for i in (md["args"] as Array).size():
		a.append("a%d" % i)
	return ", ".join(PackedStringArray(a))


func _arg(_md: Dictionary, i: int) -> String:
	return "a%d" % i


# ---------------------------------------------------------------- helpers

func _role_of(s) -> String:
	if typeof(s) != TYPE_OBJECT or s == null or not is_instance_valid(s):
		return ""
	var r := str(s.get_meta("fs_role", "")) if s.has_meta("fs_role") else ""
	return r if (B.get("roles", {}) as Dictionary).has(r) else ""


func _card(r: String):
	if _tex.has(r):
		return _tex[r]
	var t = null
	var rel := str(((B.get("roles", {}) as Dictionary).get(r, {}) as Dictionary).get("card", ""))
	var path: String = api.mod_dir.path_join(rel)
	if rel != "" and FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
	if t == null:
		_warn("card:" + r, "future_soldier: role_ui: no card image %s for %s (tools/grenadier_card.py)" % [rel, r])
	_tex[r] = t
	return t


# The game's word and tag for this man's kind (NAME / TAG in soldier_class.gd).
func _stock(s) -> Array:
	var c = s.get("cls")
	var k: int = int(c.get("kind")) if c != null and typeof(c) == TYPE_OBJECT else 0
	if _stock_words.has(k):
		return _stock_words[k]
	var out := []
	if ResourceLoader.exists(CLASS_SCRIPT):
		var sc = load(CLASS_SCRIPT)
		if sc is Script:
			var cm: Dictionary = sc.get_script_constant_map()
			var names = cm.get("NAME")
			var tags = cm.get("TAG")
			if typeof(names) == TYPE_ARRAY and k < names.size():
				out.append(str(names[k]))
				if typeof(tags) == TYPE_ARRAY and k < tags.size():
					out.append(str(tags[k]))
	_stock_words[k] = out
	return out


func _warn(k: String, msg: String) -> void:
	if _warned.has(k):
		return
	_warned[k] = true
	api.log_warn(msg)
