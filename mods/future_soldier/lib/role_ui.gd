extends RefCounted
# Our unit types in the game's own UI (Main/Command/Dossier,
# res://scripts/ui/dossier.gd): each Future Infantry type (lib/types.gd,
# balance "types") shows its own title, tag, weapon word and photo where the
# game would show his game kind's (RIFLEMAN / RFL / AR and the rifleman's
# picture): the unit card, the roster rows and the squad pips.
#
# The panel gets a man's word from _class_word(soldier, record) (the
# soldier class's NAME table, by kind), his picture from photo_for(record,
# kind) (the buy card of that kind, cropped), his roster row from
# _man_row(), his unit card from _card_vm() and the squad's pips from
# _pips_vm(). Our men keep their game kind (each type is built on one, see
# types.gd) so everything else in the game treats them normally; only these
# lookups are changed, and only for men whose fs_role is one of our types.
# In the view-models, a string equal to the man's stock NAME, TAG or pip
# weapon word (squad_pips.gd WEAPON) is replaced by his type's title, tag
# or weapon_word.
#
# How: a subclass of dossier.gd is compiled at runtime, overriding those
# methods (signatures copied from the base script's own method list, so they
# always match the game build); each override asks this object and
# otherwise calls the game's own method (super). The live panel is switched
# to the subclass with every script variable carried over, so nothing it
# holds is lost; release() switches it back. If the subclass does not
# compile, or the panel isn't the script we expect, nothing is changed and
# one warning is logged. _card_vm and _pips_vm are optional: a game build
# without them keeps the rest.

const BASE := "res://scripts/ui/dossier.gd"
const CLASS_SCRIPT := "res://scripts/units/soldier_class.gd"
const PIPS_SCRIPT := "res://scripts/ui/squad_pips.gd"
const HOOKED := ["_class_word", "photo_for", "_man_row"]
const OPTIONAL := ["_card_vm", "_pips_vm"]

var api = null
var B: Dictionary = {}
var types = null   # lib/types.gd
var stats := {"hooked": 0, "words": 0, "photos": 0, "rows": 0, "cards": 0, "pips": 0}

var _t := 0.0
var _recs: Dictionary = {}      # service record instance id -> fs_role
var _men: Dictionary = {}       # soldier / Brain / record instance id -> soldier
var _tex: Dictionary = {}       # fs_role -> Texture2D (or null)
var _node = null
var _base = null
var _sub = null
var _gave_up := false
var _warned := {}
var _stock_words: Dictionary = {}   # kind -> [NAME, TAG, pip weapon word]
var _gkey = null                # the roster row key holding the man's icon (learned, see _learn_glyph)
var _gvals: Dictionary = {}     # game kind -> that key's value
var _gtried := false
var _busy := false


func setup(a, cfg: Dictionary, type_reg = null) -> void:
	api = a
	B = cfg
	types = type_reg
	Engine.set_meta("fs_role_ui", self)


func tick(delta: float, members: Array) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	_recs.clear()
	_men.clear()
	for m in members:
		if not is_instance_valid(m):
			continue
		var r := str(m.get_meta("fs_role", ""))
		if not _is_ours(r):
			continue
		_men[m.get_instance_id()] = m
		var br = m.get_node_or_null("Brain")
		if br != null:
			_men[br.get_instance_id()] = m
		var rec = m.get("record")
		if typeof(rec) == TYPE_OBJECT and rec != null and is_instance_valid(rec):
			_recs[rec.get_instance_id()] = r
			_men[rec.get_instance_id()] = m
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
	return str(_cfg(r).get("title", ""))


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
	_warn("photo", "future_soldier: role_ui: photo_for returns %s, which holds no texture we can swap; our types keep the stock pictures." % str(base))
	return base


func row(s, d) -> void:
	if _busy:
		return
	var m = _man(s)
	if m == null:
		return
	if _retag(m, d, 0):
		stats["rows"] += 1
	# his roster icon: the one the game shows for row_glyph_kind
	var gk = _cfg(_role_of(m)).get("row_glyph_kind")
	if gk != null and typeof(d) == TYPE_DICTIONARY:
		_learn_glyph(m)
		if _gkey != null and d.has(_gkey) and _gvals.has(int(gk)):
			d[_gkey] = _gvals[int(gk)]


# The row dictionary has no documented icon key, so it is learned once: the
# panel builds this man's row with his class's kind set, for that one call,
# to rifleman, gunner, marksman, rocket and drone op in turn (then put
# back); the one non-text value that follows the kind is the icon.
func _learn_glyph(m) -> void:
	if _gtried:
		return
	_gtried = true
	if _node == null or not is_instance_valid(_node) or not _node.has_method("_man_row"):
		return
	var c = m.get("cls")
	if c == null or typeof(c) != TYPE_OBJECT:
		return
	var orig = c.get("kind")
	var rows := {}
	_busy = true
	for k in [0, 1, 2, 5, 6]:
		c.set("kind", k)
		rows[k] = _node.call("_man_row", m, false)
	c.set("kind", orig)
	_busy = false
	var base = rows[0]
	if typeof(base) != TYPE_DICTIONARY:
		_warn("glyph", "future_soldier: role_ui: _man_row gives %s, not a dictionary; roster icons unchanged." % type_string(typeof(base)))
		return
	var found := []
	for key in base.keys():
		var v0 = base[key]
		if typeof(v0) == TYPE_STRING or typeof(v0) == TYPE_OBJECT or typeof(v0) == TYPE_DICTIONARY or typeof(v0) == TYPE_ARRAY:
			continue
		var differs := false
		for k in rows:
			var r = rows[k]
			if typeof(r) == TYPE_DICTIONARY and r.has(key) and r[key] != v0:
				differs = true
		if differs:
			found.append(key)
	if found.is_empty():
		_warn("glyph", "future_soldier: role_ui: no roster row key follows the kind (keys %s); roster icons unchanged." % str(base.keys()))
		return
	var pick = found[0]
	for key in found:
		var n := str(key).to_lower()
		if n.contains("glyph") or n.contains("icon"):
			pick = key
	_gkey = pick   # as is: a StringName key is not the same key as its String
	for k in rows:
		if typeof(rows[k]) == TYPE_DICTIONARY and rows[k].has(pick):
			_gvals[k] = rows[k][pick]
	api.log_info("future_soldier: role_ui: roster icon key '%s' %s (other candidates %s)" % [str(_gkey), str(_gvals), str(found)])


func card(s, d) -> void:
	var m = _man(s)
	if m != null and _retag(m, d, 0):
		stats["cards"] += 1


# The squad pips: each pip that names one of our men (his soldier, Brain or
# record in the pip) gets his type's words. Without such a reference, a list
# of pips as long as men, not grouped by team, is taken to be in men order.
func pips(men, by_team, d) -> void:
	if typeof(men) != TYPE_ARRAY:
		return
	var n := _walk_pips(d, men, not bool(by_team), 0)
	if n > 0:
		stats["pips"] += n


func _walk_pips(v, men: Array, in_order: bool, depth: int) -> int:
	if depth > 3:
		return 0
	var n := 0
	if typeof(v) == TYPE_DICTIONARY:
		var m = _man_in(v)
		if m != null:
			return 1 if _retag(m, v, 0) else 0
		for k in v:
			n += _walk_pips(v[k], men, in_order, depth + 1)
	elif typeof(v) == TYPE_ARRAY:
		var a: Array = v
		var aligned := in_order and a.size() == men.size() and a.size() > 0
		for i in a.size():
			if aligned and typeof(a[i]) == TYPE_DICTIONARY and _man_in(a[i]) == null:
				var m = _man(men[i])
				if m != null and _retag(m, a[i], 0):
					n += 1
				continue
			n += _walk_pips(a[i], men, in_order, depth + 1)
	return n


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
		_warn("base", "future_soldier: role_ui: the unit panel runs %s, not %s; our unit types keep the stock titles and cards." % [str(s.resource_path) if s != null else "no script", BASE])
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
	api.log_info("future_soldier: role_ui: unit panel hooked (our unit types' titles, tags and cards)")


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
	for md in base.get_script_method_list():
		if OPTIONAL.has(str(md["name"])) and not sig.has(str(md["name"])):
			sig[str(md["name"])] = md
	for n in HOOKED:
		if not sig.has(n):
			_warn("sig", "future_soldier: role_ui: %s has no %s(); our unit types keep the stock titles and cards." % [BASE, n])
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
	if sig.has("_card_vm") and _returns_value(sig["_card_vm"]):
		src += "\n" + _head(sig["_card_vm"]) + "\n"
		src += "\tvar d = super(%s)\n" % _args(sig["_card_vm"])
		src += "\tvar h = Engine.get_meta(\"fs_role_ui\", null)\n"
		src += "\tif h != null:\n\t\th.card(%s, d)\n\treturn d\n" % _arg(sig["_card_vm"], 0)
	if sig.has("_pips_vm") and _returns_value(sig["_pips_vm"]) and (sig["_pips_vm"]["args"] as Array).size() >= 3:
		src += "\n" + _head(sig["_pips_vm"]) + "\n"
		src += "\tvar d = super(%s)\n" % _args(sig["_pips_vm"])
		src += "\tvar h = Engine.get_meta(\"fs_role_ui\", null)\n"
		src += "\tif h != null:\n\t\th.pips(%s, %s, d)\n\treturn d\n" % [_arg(sig["_pips_vm"], 1), _arg(sig["_pips_vm"], 2)]
	var gs := GDScript.new()
	gs.source_code = src
	var err := gs.reload()
	if err != OK:
		api.log_warn("future_soldier: role_ui: the panel subclass did not compile (error %d); our unit types keep the stock titles and cards. Source:\n%s" % [err, src])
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


func _returns_value(md: Dictionary) -> bool:
	return not _is_void(md.get("return", {}))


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
	return r if _is_ours(r) else ""


# One of our types with something to show: the registry (types.gd) with
# role_ui.roles overriding single fields.
func _is_ours(r: String) -> bool:
	return r != "" and str(_cfg(r).get("title", "")) != ""


func _cfg(r: String) -> Dictionary:
	var c: Dictionary = {}
	if types != null:
		c = (types.of(r) as Dictionary).duplicate()
	var o = (B.get("roles", {}) as Dictionary).get(r)
	if typeof(o) == TYPE_DICTIONARY:
		c.merge(o, true)
	return c


# Our man behind a soldier, his Brain or his service record (or null).
func _man(x):
	if typeof(x) != TYPE_OBJECT or x == null or not is_instance_valid(x):
		return null
	var m = _men.get(x.get_instance_id())
	if m != null and is_instance_valid(m):
		return m
	if x.has_meta("fs_role") and _is_ours(str(x.get_meta("fs_role"))):
		return x
	return null


# Our man referred to by one of a view-model's values.
func _man_in(d: Dictionary):
	for k in d:
		var v = d[k]
		if typeof(v) == TYPE_OBJECT:
			var m = _man(v)
			if m != null:
				return m
	return null


# Swap the man's stock words for his type's in a view-model (strings that
# equal his kind's NAME / TAG / pip weapon word; nested dictionaries and
# arrays to a few levels). True if anything changed.
func _retag(m, d, depth: int) -> bool:
	if depth > 3:
		return false
	var cfg := _cfg(_role_of(m))
	if cfg.is_empty():
		return false
	var stock := _stock(m)
	var swap := {}
	if stock.size() > 0 and str(stock[0]) != "":
		swap[stock[0]] = str(cfg.get("title", stock[0]))
	if stock.size() > 1 and str(stock[1]) != "":
		swap[stock[1]] = str(cfg.get("tag", stock[1]))
	if stock.size() > 2 and str(stock[2]) != "" and cfg.has("weapon_word"):
		swap[stock[2]] = str(cfg["weapon_word"])
	return _swap_words(d, swap, depth)


func _swap_words(v, swap: Dictionary, depth: int) -> bool:
	if depth > 3:
		return false
	var changed := false
	if typeof(v) == TYPE_DICTIONARY:
		for k in v.keys():
			var x = v[k]
			if (typeof(x) == TYPE_STRING or typeof(x) == TYPE_STRING_NAME) and swap.has(str(x)):
				if str(x) != swap[str(x)]:
					v[k] = swap[str(x)]
					changed = true
			elif typeof(x) == TYPE_DICTIONARY or typeof(x) == TYPE_ARRAY:
				changed = _swap_words(x, swap, depth + 1) or changed
	elif typeof(v) == TYPE_ARRAY:
		for i in (v as Array).size():
			var x = v[i]
			if (typeof(x) == TYPE_STRING or typeof(x) == TYPE_STRING_NAME) and swap.has(str(x)):
				if str(x) != swap[str(x)]:
					v[i] = swap[str(x)]
					changed = true
			elif typeof(x) == TYPE_DICTIONARY or typeof(x) == TYPE_ARRAY:
				changed = _swap_words(x, swap, depth + 1) or changed
	return changed


func _card(r: String):
	if _tex.has(r):
		return _tex[r]
	var t = null
	var rel := str(_cfg(r).get("card", ""))
	var path: String = api.mod_dir.path_join(rel)
	if rel != "" and FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
	if t == null:
		_warn("card:" + r, "future_soldier: role_ui: no card image %s for %s (tools/type_cards.py)" % [rel, r])
	_tex[r] = t
	return t


# The game's word, tag and pip weapon word for this man's kind (NAME / TAG in
# soldier_class.gd, WEAPON in squad_pips.gd; "" where there is none).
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
			out.append(str(names[k]) if typeof(names) == TYPE_ARRAY and k < names.size() else "")
			out.append(str(tags[k]) if typeof(tags) == TYPE_ARRAY and k < tags.size() else "")
	while out.size() < 2:
		out.append("")
	var wword := ""
	if ResourceLoader.exists(PIPS_SCRIPT):
		var ps = load(PIPS_SCRIPT)
		if ps is Script:
			var wm = (ps as Script).get_script_constant_map().get("WEAPON")
			if typeof(wm) == TYPE_DICTIONARY:
				wword = str(wm.get(k, wm.get(str(k), "")))
	out.append(wword)
	_stock_words[k] = out
	return out


func _warn(k: String, msg: String) -> void:
	if _warned.has(k):
		return
	_warned[k] = true
	api.log_warn(msg)
