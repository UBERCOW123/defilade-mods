extends RefCounted
# UI probe (Pause / Break): the game's four native unit surfaces, for the
# universal unit layer (docs/plan-native-integration.md, step 1).
#
#   card    the selected-unit card, bottom left (dossier.gd: _hull_card is a
#           hull_card.gd fed by hull_readout.gd vm(v, game); _card / _squad /
#           _pips for men and squads)
#   roster  the tiles top left (unit_roster.gd, inner _Item: e, sig)
#   marks   the plate over each unit (unit_marks.gd: ours / theirs entries,
#           Mark nodes, paint / paint_on, _look_scale / _look_alpha)
#   buy     the buy menu (rts_sidebar.gd: _cards, ProductionCard)
#   icons   unit_figures.gd texture(faction, fig, hull_kind) for every fig and
#           hull kind, written out as PNGs
#
# One keypress does all of it:
#   1. card tour: selects, in turn, one of our rifle squads, one man, a ground
#      vehicle, a helicopter and Future Infantry men if there are any (the
#      game's own command.select_units), waits for the card, then dumps and
#      crops it. The player's selection is put back at the end.
#   2. direct calls: hull_readout.vm(v, game) and its helpers for every
#      vehicle kind on the map; dossier _card_vm / _man_row / _squad_vm /
#      _pips_vm for one man of each kind and one squad of each figure.
#   3. roster, marks, icons, buy menu (each buy tab is shown in turn with the
#      sidebar's own show_category, then the tab you had is put back).
#   4. experiments (setting "ui_experiments", on by default), each guarded,
#      undone straight after, and written as a PNG plus a line in
#      experiments.json. Drawn on the probe's own layer for two frames:
#        icon_register  can a mod icon be put where unit_figures looks
#                       (Resource.take_over_path on its res:// path, and any
#                       static texture cache)
#        paint          unit_marks.paint / paint_on fed game and mod entries
#        item           a new roster _Item fed copied and mod entries / sigs
#        item_live      one live roster tile given a mod sig / fig for two
#                       frames
#        card           a new hull_card.gd fed the game's vm and a mod vm
#        card_live      the live hull card given a mod vm for two frames
#        buy_card       a copy of a live buy card with mod art, alone and in
#                       the game's own card grid for two frames
#        order_ink      a probe-owned order_ink.gd (the game's 3D order lines)
#                       driven begin / order / flush / end for a few frames:
#                       hull, move and attack lines near the screen centre
#
# Writes to out/ui_<time>/. Crops are taken from the screen, so the game's
# own scale and fonts are in them. "diff" in the JSON is the share of pixels
# that changed against the same spot just before (0 = nothing was drawn).

const FIGURES := "res://scripts/ui/unit_figures.gd"
const HULL_READOUT := "res://scripts/ui/hull_readout.gd"
const HULL_CARD := "res://scripts/ui/hull_card.gd"
const UI_SCRIPTS := [
	"res://scripts/ui/hull_card.gd", "res://scripts/ui/hull_readout.gd", "res://scripts/ui/squad_card.gd",
	"res://scripts/ui/squad_pips.gd", "res://scripts/ui/squad_deck.gd", "res://scripts/ui/dossier.gd",
	"res://scripts/ui/unit_roster.gd", "res://scripts/ui/unit_marks.gd", "res://scripts/ui/unit_figures.gd",
	"res://scripts/ui/rts_sidebar.gd", "res://scripts/ui/hover_plate.gd", "res://scripts/ui/hud_look.gd",
	"res://scripts/ui/ammo_readout.gd", "res://scripts/ui/ammo_chips.gd", "res://scripts/ui/unit_stats.gd",
	"res://scripts/ui/foot_bar.gd", "res://scripts/ui/command_strip.gd", "res://scripts/core/control_groups.gd",
	"res://scripts/core/hull_groups.gd", "res://scripts/core/net_unit_marks.gd", "res://scripts/logistics/squad_cards.gd",
	"res://scripts/ui/order_ink.gd", "res://scripts/ui/chain_line.gd", "res://scripts/ui/pointer_marks.gd",
	"res://scripts/ui/pointer_arrow.gd", "res://scripts/ui/order_drag.gd", "res://scripts/ui/direct_plan.gd",
	"res://scripts/ui/world_words.gd", "res://scripts/ui/way_back_drag.gd",
]
const ORDER_INK := "res://scripts/ui/order_ink.gd"
const ASSET_DIRS := ["res://Assets/UI/marks", "res://Assets/UI/cards", "res://Assets/units UI", "res://Assets/UI", "res://Assets/UI/buildings"]
const FIG_EXTRA := ["sf", "crew", "drone_op", "hq", "medic", "engineers", "ifv", "motor", "air_defence"]
const HULL_KINDS := 32
const CARD_WAIT := 0.55
const MAX_TEX := 120
const MOD_FIG := "fs_probe"

var api = null
var R = null
var dir := ""
var active := false
var _log: Callable
var _stage: CanvasLayer = null
var _root: Control = null
var _shot: Image = null
var _k := Vector2.ONE
var _tex_files := {}      # texture instance id -> {"png", ...}
var _tex_n := 0
var _mod_mark: Texture2D = null
var _mod_photo: Texture2D = null
var _registered: Array = []   # textures we put on a res:// path (undone at the end)
var _injected: Array = []     # [dict, key] put into a game cache (undone at the end)
var notes: Array = []


func run(a, reflect, out_dir: String, log_cb: Callable, experiments: bool) -> Dictionary:
	api = a
	R = reflect
	dir = out_dir
	_log = log_cb
	active = true
	var res := {"dumped_at": Time.get_datetime_string_from_system(), "out": ProjectSettings.globalize_path(dir), "sections": {}}
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd == null and g != null:
		cmd = g.get_node_or_null("Command")
	if cmd == null:
		_note("no Main/Command node: nothing to probe")
		active = false
		return res
	_make_stage()
	_load_mod_art()
	var t0 := Time.get_ticks_msec()
	_write("scripts.json", _scripts())
	_write("assets.json", _asset_dirs())
	await _grab()
	_save_screen("screen_start.jpg")
	res["sections"]["screen"] = {"size": R.v(_shot.get_size()) if _shot != null else null, "k": R.v(_k)}
	res["sections"]["card_tour"] = await _card_tour(g, cmd)
	res["sections"]["vm_direct"] = _vm_direct(g)
	res["sections"]["infantry_direct"] = _infantry_direct(g, cmd)
	res["sections"]["roster"] = await _roster(cmd)
	res["sections"]["marks"] = await _marks(g, cmd)
	res["sections"]["icons"] = _icons(g)
	res["sections"]["buy"] = await _buy(cmd)
	res["sections"]["order_ink"] = _order_ink(cmd)
	if experiments:
		res["sections"]["experiments"] = await _experiments(g, cmd)
	_undo_all()
	_write("textures.json", _tex_files.values())
	res["seconds"] = (Time.get_ticks_msec() - t0) / 1000.0
	res["notes"] = notes
	_write("summary.json", res)
	if _stage != null and is_instance_valid(_stage):
		_stage.queue_free()
	active = false
	return res


# =====================================================================
# 1. Card tour: select each kind of unit with the game's own selection
# =====================================================================

func _card_tour(g, cmd) -> Dictionary:
	var out := {}
	if not cmd.has_method("select_units"):
		_note("command has no select_units: card tour skipped")
		return out
	var keep_men: Array = _arr(cmd.get("selected_men")).duplicate()
	var keep_hulls: Array = _arr(cmd.get("selected_vehicles")).duplicate()
	out["selection_before"] = {"men": keep_men.size(), "hulls": keep_hulls.size()}
	var team: int = api.get_player_team()
	var stops := []   # [label, brains, hulls]
	var sq = _own_squad(team, "")
	if sq != null:
		stops.append(["squad", _brains_of(_members(sq)), []])
		var men := _members(sq)
		if not men.is_empty():
			stops.append(["man", _brains_of([men[men.size() - 1]]), []])
	var fi_sq = _own_squad(team, "fs")
	if fi_sq != null:
		stops.append(["fi_squad", _brains_of(_members(fi_sq)), []])
		for role in ["grenadier", "at_drone"]:
			for m in _members(fi_sq):
				if str(m.get_meta("fs_role", "")) == role:
					stops.append(["fi_" + role, _brains_of([m]), []])
					break
	var ground = null
	var heli = null
	for v in _vehicles(g):
		if int(v.get("team")) != team or _true(v.get("dead")):
			continue
		if _is_heli(v):
			if heli == null:
				heli = v
		elif ground == null:
			ground = v
	if ground != null:
		stops.append(["ground_vehicle", [], [ground]])
	if heli != null:
		stops.append(["helicopter", [], [heli]])
	if ground != null and heli != null:
		stops.append(["two_hulls", [], [ground, heli]])
	out["stops"] = []
	for st in stops:
		out["stops"].append(st[0])
		cmd.select_units(st[1], st[2], false)
		await api.get_tree().create_timer(CARD_WAIT).timeout
		await _grab()
		var d := _card_state(cmd, st[0])
		d["selected"] = {"men": _arr(cmd.get("selected_men")).size(), "hulls": _arr(cmd.get("selected_vehicles")).size(),
			"selection_key": _try(cmd, "_selection_key"), "selected_squad": _head(_try(cmd, "selected_squad"))}
		if not st[2].is_empty():
			d["vehicle"] = R.obj(st[2][0], 1)
		var ink = cmd.get("_ink")
		if _ok(ink):
			d["order_ink"] = R.scalars(ink)
		_save_screen("tour_%s_screen.jpg" % st[0])
		_write("tour_%s.json" % st[0], d)
		out[st[0]] = {"parts": d.get("parts", {}).keys()}
	cmd.select_units(keep_men, keep_hulls, false)
	if stops.is_empty():
		_note("card tour: none of our squads or vehicles on the map")
	return out


# Everything the dossier shows for the current selection.
func _card_state(cmd, label: String) -> Dictionary:
	var dos = _dossier(cmd)
	var d := {"parts": {}}
	if dos == null:
		_note("no dossier node")
		return d
	d["dossier"] = _vars(dos, 1)
	d["card_up"] = _try(dos, "card_up")
	d["foot_rect"] = R.v(_try(dos, "foot_rect"))
	var ur = _try(dos, "used_rect")
	if typeof(ur) == TYPE_RECT2:
		d["used_rect"] = R.v(ur)
		d["used_png"] = _crop(_canvas_rect(dos, ur), "tour_%s_dossier.png" % label)
	for k in ["_hull_card", "_card", "_squad", "_pips", "_roster", "_one", "_roll", "_tab", "_foot", "_orders", "_direct", "_create", "_sheet", "_fire_chip", "_smoke_chip", "_air_chip", "_detonate"]:
		var n = dos.get(k)
		if typeof(n) != TYPE_OBJECT or n == null or not is_instance_valid(n) or not (n is CanvasItem):
			continue
		var p := {"class": n.get_class(), "script": _script_name(n), "visible": n.is_visible_in_tree()}
		if n is Control:
			p["rect"] = R.v(_rect_of(n))
			p["size"] = R.v(n.size)
		p["vars"] = _vars(n, 6)
		if n.is_visible_in_tree() and n is Control:
			p["png"] = _crop(_rect_of(n), "tour_%s%s.png" % [label, k])
		d["parts"][k] = p
	var hulls = dos.get("_hulls")
	if typeof(hulls) == TYPE_ARRAY:
		d["hull_rows"] = _deep(hulls, 4)
	return d


# =====================================================================
# 2. Direct calls
# =====================================================================

func _vm_direct(g) -> Dictionary:
	var out := {}
	var H = load(HULL_READOUT)
	if H == null:
		_note("hull_readout.gd did not load")
		return out
	var h = H.new()
	var kicker: Array = H.get_script_constant_map().get("KICKER", [])
	var done := {}
	var team: int = api.get_player_team()
	var list := _vehicles(g)
	list.sort_custom(func(a, b): return int(a.get("team") == team) > int(b.get("team") == team))
	for v in list:
		var kind := int(v.get("kind"))
		if done.has(kind) or _true(v.get("dead")):
			continue
		done[kind] = true
		var d := {"kind": kind, "team": v.get("team"), "heli": _is_heli(v), "node": R.obj(v, 0),
			"kicker": kicker[kind] if kind >= 0 and kind < kicker.size() else null}
		d["vm"] = _deep(_try(h, "vm", [v, g]), 8)
		for m in ["hull_name", "photo_for", "plan_of", "crew_of", "lead_of", "tally_of", "guns", "stores", "harm", "plan", "belt_size", "gun_reload"]:
			d[m] = _deep(_try(h, m, [v]), 5)
		var st = _try(h, "stores", [v])
		if typeof(st) == TYPE_DICTIONARY:
			d["arms"] = _deep(_try(h, "arms", [v, st]), 6)
			d["doing"] = _deep(_try(h, "doing", [v, st]), 5)
		d["wired"] = _try(h, "wired", [v, g])
		d["turreted"] = _try(h, "turreted", [kind])
		var f = _try(g, "faction_of", [int(v.get("team"))])
		if typeof(f) == TYPE_INT:
			d["faction"] = f
			d["name_of"] = _try(h, "name_of", [kind, f])
			d["photo_of"] = _deep(_try(h, "photo_of", [kind, f]), 2)
		out["kind_%d" % kind] = d
	_write("vm_direct.json", out)
	return {"kinds": done.keys()}


func _infantry_direct(g, cmd) -> Dictionary:
	var out := {"men": {}, "squads": {}}
	var dos = _dossier(cmd)
	if dos == null:
		return out
	var team: int = api.get_player_team()
	for s in api.get_soldiers():
		if not _ok(s) or int(s.get("team")) != team or _true(s.get("dead")):
			continue
		var kind := _kind_of(s)
		var role := str(s.get_meta("fs_role", ""))
		var key := "kind_%d%s" % [kind, ("_" + role) if role != "" else ""]
		if out["men"].has(key):
			continue
		var rec = s.get("record")
		out["men"][key] = {"node": R.obj(s, 0), "kind": kind, "fs_role": role,
			"class_word": _try(dos, "_class_word", [s, rec]),
			"section_of": _try(dos, "_section_of", [s]),
			"doing": _deep(_try(dos, "_doing", [s]), 4),
			"man_row": _deep(_try(dos, "_man_row", [s, true]), 6),
			"card_vm": _deep(_try(dos, "_card_vm", [s]), 8),
			"photo_for": _deep(_try(dos, "photo_for", [rec, kind]), 2)}
	var F = load(FIGURES)
	var fi = F.new() if F != null else null
	for sq in api.get_squads():
		if not _ok(sq) or int(sq.get("team")) != team:
			continue
		var men := _members(sq)
		if men.is_empty():
			continue
		var fig = _try(fi, "of_squad", [sq, men])
		var key := str(fig)
		if _is_fi_squad(sq):
			key += "_fi"
		if out["squads"].has(key):
			continue
		out["squads"][key] = {"node": R.obj(sq, 0), "fig": str(fig), "men": men.size(),
			"squad_vm": _deep(_try(dos, "_squad_vm", [sq]), 8),
			"pips_vm": _deep(_try(dos, "_pips_vm", [sq, men, false]), 6),
			"direct_word": _try(dos, "_direct_word", [sq])}
	_write("infantry_direct.json", out)
	return {"men": out["men"].keys(), "squads": out["squads"].keys()}


# =====================================================================
# 3. Roster, marks, icons, buy menu
# =====================================================================

func _roster(cmd) -> Dictionary:
	var ros = cmd.get("_unit_roster")
	if not _ok(ros):
		_note("no unit roster")
		return {}
	var out := {"node": R.obj(ros, 1), "rows": ros.get("rows"), "folded": ros.get("folded")}
	var ur = _try(ros, "used_rect")
	out["used_rect"] = R.v(ur)
	out["entries"] = _deep(_try(ros, "entries"), 6)
	var items := []
	for it in _arr(ros.get("_items")):
		if not _ok(it):
			continue
		var d := {"rect": R.v(_rect_of(it)), "vars": _vars(it, 5), "children": _kids(it)}
		var e = it.get("e")
		if typeof(e) == TYPE_DICTIONARY:
			d["left_out"] = _try(ros, "left_out", [e])
		items.append(d)
	out["items"] = items
	await _grab()
	if typeof(ur) == TYPE_RECT2:
		out["png"] = _crop(_canvas_rect(ros, ur), "roster.png", 10.0)
	_write("roster.json", out)
	return {"items": items.size(), "png": out.get("png")}


func _marks(g, cmd) -> Dictionary:
	var mk = cmd.get("_unit_marks")
	if not _ok(mk):
		var ros = cmd.get("_unit_roster")
		mk = ros.get("marks") if _ok(ros) else null
	if not _ok(mk):
		_note("no unit marks")
		return {}
	var out := {"node": R.obj(mk, 1), "scalars": R.scalars(mk)}
	for k in ["_look_scale", "_look_alpha", "_look_fade", "shown", "list_up", "_baked_for", "_bake_frames"]:
		out[k] = R.v(mk.get(k))
	out["mode"] = _try(mk, "mode")
	out["live"] = _try(mk, "live")
	out["opacity"] = _try(mk, "opacity")
	out["device_px"] = _try(mk, "_device_px")
	out["ours"] = _deep(_arr(mk.get("ours")).slice(0, 16), 5)
	out["theirs"] = _deep(_arr(mk.get("theirs")).slice(0, 8), 5)
	out["ours_count"] = _arr(mk.get("ours")).size()
	out["rects"] = _deep(_try(mk, "rects"), 3)
	for k in ["_full", "_in", "_rank"]:
		var dct = mk.get(k)
		if typeof(dct) == TYPE_DICTIONARY:
			var keys := []
			var vals := []
			for kk in dct.keys().slice(0, 24):
				keys.append(("&" if typeof(kk) == TYPE_STRING_NAME else "") + str(kk))
				vals.append(_deep(dct[kk], 2))
			out[k] = {"size": dct.size(), "keys": keys, "values": vals}
	var e0 = null
	if not _arr(mk.get("ours")).is_empty():
		e0 = _arr(mk.get("ours"))[0]
	if typeof(e0) == TYPE_DICTIONARY:
		out["signature_e0"] = _deep(_try(mk, "signature", [e0]), 3)
		out["same_kind_e0"] = _arr(_try(mk, "same_kind", [e0])).size()
		out["middle_e0"] = R.v(_try(mk, "_middle", [e0]))
	var s0 = null
	for s in api.get_soldiers():
		if _ok(s) and int(s.get("team")) == api.get_player_team():
			s0 = s
			break
	if s0 != null:
		out["entry_of_soldier"] = _deep(_try(mk, "entry_of", [s0]), 4)
	var vs := _vehicles(g)
	if not vs.is_empty():
		out["entry_of_vehicle"] = _deep(_try(mk, "entry_of", [vs[0]]), 4)
	var keys := {}
	for f in [0, 1, 2]:
		for fig in ["rifles", "mg", MOD_FIG]:
			keys["%d_%s_-1" % [f, fig]] = str(_try(mk, "fig_key", [f, fig, -1]))
		keys["%d__6" % f] = str(_try(mk, "fig_key", [f, &"", 6]))
	out["fig_keys"] = keys
	# a few Mark nodes and their pictures
	var nodes = mk.get("_nodes")
	var shown := []
	await _grab()
	if typeof(nodes) == TYPE_DICTIONARY:
		out["nodes_count"] = nodes.size()
		var i := 0
		for key in nodes.keys():
			var n = nodes[key]
			if not _ok(n):
				continue
			var d := {"key": str(key), "class": n.get_class(), "script": _script_name(n), "vars": _vars(n, 4), "children": _kids(n)}
			if n is CanvasItem and n.is_visible_in_tree():
				d["png"] = _crop(_ci_rect(n), "mark_%d.png" % i, 8.0)
			shown.append(d)
			i += 1
			if i >= 6:
				break
	out["marks"] = shown
	var at = _try(mk, "at", [Vector2(get_viewport_size() * 0.5)])
	out["at_centre"] = _deep(at, 3)
	_write("marks.json", out)
	return {"ours": out["ours_count"], "marks": shown.size()}


func _icons(g) -> Dictionary:
	var F = load(FIGURES)
	if F == null:
		_note("unit_figures.gd did not load")
		return {}
	var fi = F.new()
	var cm: Dictionary = F.get_script_constant_map()
	var figs := {}
	for list_name in ["ORDER", "CARD"]:
		for x in cm.get(list_name, []):
			figs[str(x)] = true
	var book: Dictionary = cm.get("BOOK", {})
	for k in book.keys():
		figs[str(k)] = true
		figs[str(book[k])] = true
	for x in FIG_EXTRA:
		figs[x] = true
	var out := {"figs": {}, "hulls": {}, "constants": _deep(cm, 3)}
	for f in [0, 1, 2]:
		for fig in figs.keys():
			var t = _try(fi, "texture", [f, StringName(fig), -1])
			out["figs"]["%d_%s" % [f, fig]] = {"tex": _tex(t, "icon_f%d_%s" % [f, fig]), "has_own": _try(fi, "has_own", [f, StringName(fig)]),
				"title": _try(fi, "title", [StringName(fig), -1]), "order": _try(fi, "order", [StringName(fig), -1])}
		for k in HULL_KINDS:
			var hn = _try(fi, "hull_name", [k])
			if hn == null or str(hn) == "":
				continue
			var t = _try(fi, "texture", [f, hn, k])
			out["hulls"]["%d_%d" % [f, k]] = {"name": str(hn), "tex": _tex(t, "icon_f%d_hull%d_%s" % [f, k, str(hn)]),
				"title": _try(fi, "title", [hn, k]), "order": _try(fi, "order", [hn, k])}
	var seen := {}
	for v in _vehicles(g):
		var k := int(v.get("kind"))
		if not seen.has(k):
			seen[k] = str(_try(fi, "of_hull", [v]))
	out["of_hull_by_kind"] = seen
	out["static_vars"] = _statics(F)
	out["dir_check"] = _dir_check(str(cm.get("DIR", "")))
	_write("icons.json", out)
	return {"figs": out["figs"].size(), "hulls": out["hulls"].size()}


func _buy(cmd) -> Dictionary:
	var sb = cmd.get("_rts_sidebar")
	if not _ok(sb):
		_note("no rts sidebar (buy menu)")
		return {}
	var out := {"node": R.obj(sb, 1), "used_rect": R.v(_try(sb, "used_rect")), "cats": {}}
	var prev = sb.get("_category")
	out["category_before"] = prev
	out["need_rebuild"] = _try(sb, "_cards_need_rebuild")
	var cats: Array = sb.get_script().get_script_constant_map().get("CAT_ORDER", [1, 0, 2, 3])
	for cat in cats:
		_try(sb, "show_category", [int(cat)])
		await api.get_tree().create_timer(0.35).timeout
		await _grab()
		var c := {"category": sb.get("_category"), "cards": []}
		var panel = sb.get("_panel")
		if _ok(panel) and panel is Control:
			c["panel_rect"] = R.v(_rect_of(panel))
			c["panel_visible"] = panel.is_visible_in_tree()
			if panel.is_visible_in_tree():
				c["png"] = _crop(_rect_of(panel), "buy_cat%d.png" % int(cat))
		var cards = sb.get("_cards")
		if typeof(cards) == TYPE_DICTIONARY:
			var i := 0
			for tool in cards.keys():
				var card = cards[tool]
				var d := {"tool": tool}
				if typeof(tool) == TYPE_INT:
					d["label"] = _try(cmd, "tool_label", [tool])
					d["note"] = _try(cmd, "tool_note", [tool])
					d["price"] = R.v(_try(cmd, "price_of", [tool]))
					d["available"] = _try(cmd, "tool_available", [tool])
					d["locked"] = _try(cmd, "tool_locked", [tool])
					d["unit_tool"] = _try(sb, "_is_unit_tool", [tool])
					d["card_path"] = _try(sb, "card_path", [tool])
					d["texture_for"] = _tex(_try(sb, "_texture_for", [tool]), "buy_tex_%d" % tool)
					d["queue_state"] = _deep(_try(sb, "_queue_state", [tool]), 3)
				if _ok(card):
					d["class"] = card.get_class()
					d["script"] = _script_name(card)
					d["vars"] = _vars(card, 3)
					d["children"] = _kids(card)
					if card is Control and card.is_visible_in_tree() and i < 24:
						d["rect"] = R.v(_rect_of(card))
						d["png"] = _crop(_rect_of(card), "buy_cat%d_card_%s.png" % [int(cat), str(tool)], 2.0)
				c["cards"].append(d)
				i += 1
		var grid = sb.get("_grid")
		if _ok(grid):
			c["grid"] = {"class": grid.get_class(), "script": _script_name(grid), "children": grid.get_child_count(),
				"vars": _vars(grid, 2) if grid.get_script() != null else {}}
		out["cats"][str(cat)] = c
	if typeof(prev) == TYPE_INT:
		_try(sb, "show_category", [prev])
	out["items"] = _deep(_arr(sb.get("_items")).slice(0, 12), 3)
	_write("buy.json", out)
	return {"cats": out["cats"].keys()}


# The game's order lines: command._ink (order_ink.gd, a MeshInstance3D).
func _order_ink(cmd) -> Dictionary:
	var ink = cmd.get("_ink")
	if not _ok(ink):
		_note("command has no _ink")
		return {}
	var out := {"node": R.obj(ink, 1), "vars": _vars(ink, 2), "scalars": R.scalars(ink), "children": _kids(ink)}
	if ink is MeshInstance3D:
		out["mesh"] = ink.mesh.get_class() if ink.mesh != null else null
		out["surfaces"] = ink.mesh.get_surface_count() if ink.mesh != null else 0
		out["material_override"] = _deep(ink.material_override, 1)
		out["layers"] = ink.layers
		out["top_level"] = ink.top_level
		out["parent"] = str(ink.get_parent().get_path()) if ink.get_parent() != null else ""
	out["palette"] = _deep(_try(ink, "palette", [0, false, false]), 3)
	var inks := {}
	for k in 3:
		inks[str(k)] = R.v(_try(ink, "ink", [k, 1.0]))
	out["ink_colours"] = inks
	_write("order_ink.json", out)
	return {"strokes": ink.get("strokes"), "surfaces": out.get("surfaces")}


# =====================================================================
# 4. Experiments
# =====================================================================

func _experiments(g, cmd) -> Dictionary:
	var ex := {}
	ex["icon_register"] = await _exp_icon_register()
	ex["paint"] = await _exp_paint(g, cmd)
	ex["item"] = await _exp_item(cmd)
	ex["item_live"] = await _exp_item_live(cmd)
	ex["card"] = await _exp_card(g, cmd)
	ex["card_live"] = await _exp_card_live(g, cmd)
	ex["buy_card"] = await _exp_buy(cmd)
	ex["order_ink"] = await _exp_order_ink(g, cmd)
	_write("experiments.json", ex)
	var short := {}
	for k in ex.keys():
		short[k] = ex[k].get("verdict", "")
	return short


# Can a mod icon be found where unit_figures looks? Two ways:
#   a. our texture put on the res:// path its DIR names (take_over_path):
#      load() and ResourceLoader.exists() then find it in the cache
#   b. a static Dictionary on unit_figures holding textures, given our key
func _exp_icon_register() -> Dictionary:
	var d := {}
	var F = load(FIGURES)
	if F == null:
		return {"verdict": "unit_figures.gd did not load"}
	var fi = F.new()
	var path_fmt := str(F.get_script_constant_map().get("DIR", ""))
	var folders := _mark_folders(path_fmt)
	d["folders"] = folders
	var before := {}
	for f in [0, 1, 2]:
		# an unknown fig, not ours: texture() may cache a miss for the name it is given
		before[str(f)] = _tex(_try(fi, "texture", [f, StringName(MOD_FIG + "_none"), -1]), "exp_icon_unknown_f%d" % f)
	d["before"] = before
	# a. take_over_path
	for folder in folders:
		var p := path_fmt % [folder, MOD_FIG]
		var t := ImageTexture.create_from_image(_mod_mark.get_image())
		t.take_over_path(p)
		_registered.append(t)
		d["path_" + folder] = {"path": p, "exists": ResourceLoader.exists(p), "load_is_ours": load(p) == t}
	var after := {}
	var hit := false
	for f in [0, 1, 2]:
		var t2 = _try(fi, "texture", [f, StringName(MOD_FIG), -1])
		after[str(f)] = {"tex": _tex(t2, "exp_icon_after_f%d" % f), "has_own": _try(fi, "has_own", [f, StringName(MOD_FIG)]),
			"same_object": _registered.has(t2), "looks_like_ours": _same_image(t2, _mod_mark)}
		if t2 is Texture2D and (_registered.has(t2) or _same_image(t2, _mod_mark) > 0.6):
			hit = true
		# what a game fig gives, for size and style next to ours
		after[str(f) + "_rifles"] = _tex(_try(fi, "texture", [f, &"rifles", -1]), "exp_icon_rifles_f%d" % f)
	d["after_take_over"] = after
	# b. static caches
	var st := _statics(F)
	d["statics"] = st
	var cache_hit := false
	for name in st.keys():
		var val = F.get(name)
		if typeof(val) != TYPE_DICTIONARY or val.is_empty():
			continue
		var k0 = val.keys()[0]
		var v0 = val[k0]
		if not (v0 is Texture2D):
			continue
		# a key like the existing ones, with our fig in it
		var key = _like_key(k0, MOD_FIG)
		val[key] = _mod_mark
		_injected.append([val, key])
		var t3 = _try(fi, "texture", [0, StringName(MOD_FIG), -1])
		d["cache_" + name] = {"sample_key": str(k0), "key_type": type_string(typeof(k0)), "our_key": str(key),
			"tex": _tex(t3, "exp_icon_cache_%s" % name), "is_ours": is_same(t3, _mod_mark)}
		cache_hit = cache_hit or is_same(t3, _mod_mark)
	d["verdict"] = "unit_figures gives our icon via res:// path take-over" if hit else ("via its static cache" if cache_hit else "no: unit_figures does not pick up a mod icon this way")
	return d


# unit_marks.paint / paint_on with game entries and mod variants, as a sheet.
func _exp_paint(g, cmd) -> Dictionary:
	var mk = cmd.get("_unit_marks")
	if not _ok(mk):
		return {"verdict": "no unit_marks"}
	var base := _pick_entries(_arr(mk.get("ours")))
	if base.is_empty():
		return {"verdict": "no mark entries (ours is empty)"}
	var variants := _variants(base)
	var cells := []
	var i := 0
	for v in variants:
		for mode in ["paint", "paint_on"]:
			for hot in [false, true]:
				if not mk.has_method(mode):
					continue
				var at := Vector2(30 + (i % 8) * 120, 40 + int(i / 8) * 90)
				cells.append({"i": i, "variant": v[0], "mode": mode, "hot": hot, "at": [at.x, at.y], "e": v[1], "mk": mk})
				i += 1
	var res := await _sheet(cells, "exp_paint", func(cell, ci): cell["mk"].call(cell["mode"], ci, cell["e"], cell["hot"]))
	var drew := 0
	for c in res["cells"]:
		if float(c.get("diff", 0.0)) > 0.002:
			drew += 1
	res["verdict"] = "%d of %d cells drew something (see exp_paint.png, legend in cells)" % [drew, res["cells"].size()]
	return res


# A fresh roster _Item fed copied / mod entries and sigs.
func _exp_item(cmd) -> Dictionary:
	var ros = cmd.get("_unit_roster")
	if not _ok(ros):
		return {"verdict": "no roster"}
	var IT = ros.get_script().get_script_constant_map().get("_Item")
	if IT == null:
		return {"verdict": "unit_roster has no _Item"}
	var need := _init_args(IT)
	if need > 0:
		return {"verdict": "_Item._init takes %d args: not built" % need}
	var lives := []
	for it in _arr(ros.get("_items")):
		if _ok(it) and typeof(it.get("e")) == TYPE_DICTIONARY:
			lives.append(it)
	if lives.is_empty():
		return {"verdict": "no live roster tiles"}
	var live = lives[0]
	for it in lives:
		if it.get("e").get("hull") != null:
			live = it
			break
	var e0: Dictionary = live.get("e")
	var sig0 = live.get("sig")
	var cells := []
	var vs := _variants([e0])
	var i := 0
	for v in vs:
		for sig_mode in ["copied_sig", "mod_icon_in_sig"]:
			var sg = _sig_copy(sig0, sig_mode == "mod_icon_in_sig")
			var at := Vector2(30 + (i % 8) * 70, 40 + int(i / 8) * 60)
			cells.append({"i": i, "variant": v[0], "sig": sig_mode, "at": [at.x, at.y], "e": v[1], "sg": sg})
			i += 1
	var build := func(cell, holder):
		var it = IT.new()
		_copy_vars(live, it)
		it.set("e", cell["e"])
		it.set("sig", cell["sg"])
		if it is Control:
			it.size = live.size
		holder.add_child(it)
	var res := await _sheet(cells, "exp_item", func(_cell, _ci): pass, build)
	res["live_tile"] = {"vars": _vars(live, 3), "size": R.v(live.size)}
	var drew := 0
	for c in res["cells"]:
		if float(c.get("diff", 0.0)) > 0.002:
			drew += 1
	res["verdict"] = "%d of %d new _Items drew something; compare copied_sig vs mod_icon_in_sig cells to see where the icon comes from" % [drew, res["cells"].size()]
	return res


# One live tile: mod icon in its sig, then a mod fig in its e, two frames each.
func _exp_item_live(cmd) -> Dictionary:
	var ros = cmd.get("_unit_roster")
	if not _ok(ros):
		return {"verdict": "no roster"}
	var live = null
	for it in _arr(ros.get("_items")):
		if _ok(it) and typeof(it.get("e")) == TYPE_DICTIONARY:
			live = it
			break
	if live == null:
		return {"verdict": "no live roster tiles"}
	var d := {}
	var e0: Dictionary = live.get("e")
	var sig0 = live.get("sig")
	await _grab()
	var r := _rect_of(live)
	var base := _crop_img(r, 4.0)
	_save(base, "exp_item_live_0_before.png")
	var steps := [["sig_icon", e0, _sig_copy(sig0, true)], ["fig_mod", _with(e0, {"fig": StringName(MOD_FIG)}), sig0],
		["fig_mg", _with(e0, {"fig": &"mg"}), sig0]]
	var n := 1
	for st in steps:
		live.set("e", st[1])
		live.set("sig", st[2])
		live.queue_redraw()
		await _grab()
		var img := _crop_img(r, 4.0)
		var f := "exp_item_live_%d_%s.png" % [n, st[0]]
		_save(img, f)
		d[st[0]] = {"png": f, "diff_vs_before": _diff(base, img)}
		n += 1
	live.set("e", e0)
	live.set("sig", sig0)
	live.queue_redraw()
	var sd: float = d["sig_icon"]["diff_vs_before"]
	var fd: float = d["fig_mod"]["diff_vs_before"]
	d["verdict"] = "tile icon follows %s" % ("sig (sig_icon changed it)" if sd > 0.01 else ("e.fig" if fd > 0.01 else "neither: the tile may cache its own drawing"))
	return d


# A new hull_card.gd fed the vm of a game vehicle, then a mod copy of it.
func _exp_card(g, cmd) -> Dictionary:
	var v = _a_vehicle(g, true)
	if v == null:
		return {"verdict": "no vehicle on the map"}
	var H = load(HULL_READOUT)
	var C = load(HULL_CARD)
	if H == null or C == null:
		return {"verdict": "hull scripts did not load"}
	var vm = _try(H.new(), "vm", [v, g])
	if typeof(vm) != TYPE_DICTIONARY:
		return {"verdict": "hull_readout.vm gave %s" % type_string(typeof(vm))}
	var d := {"vehicle": R.obj(v, 0)}
	var mod := _mod_vm(vm, H.new(), v)
	d["mod_vm_data"] = _deep(mod, 8)
	var n := 0
	for pair in [["game_vm", vm], ["mod_vm", mod]]:
		await _grab()
		var card = C.new()
		_root.add_child(card)
		_try(card, "show_hull", [pair[1]])
		_try(card, "arrive")
		for i in 12:
			_try(card, "step", [0.05])
		await _grab()
		await _grab()
		var r := _rect_of(card)
		var f := "exp_card_%d_%s.png" % [n, pair[0]]
		var img := _crop_img(r, 6.0)
		_save(img, f)
		d[pair[0]] = {"png": f, "rect": R.v(r), "vars": _vars(card, 2), "blank": _blank(img)}
		card.queue_free()
		n += 1
	d["verdict"] = "fresh hull_card: game vm %s, mod vm %s (see exp_card_*.png)" % [
		"blank" if d["game_vm"]["blank"] else "drawn", "blank" if d["mod_vm"]["blank"] else "drawn"]
	return d


# The live hull card shows a mod vm for two frames.
func _exp_card_live(g, cmd) -> Dictionary:
	var dos = _dossier(cmd)
	var v = _a_vehicle(g, true)
	if dos == null or v == null or not cmd.has_method("select_units"):
		return {"verdict": "no dossier or no own vehicle"}
	var keep_men: Array = _arr(cmd.get("selected_men")).duplicate()
	var keep_hulls: Array = _arr(cmd.get("selected_vehicles")).duplicate()
	cmd.select_units([], [v], false)
	await api.get_tree().create_timer(CARD_WAIT).timeout
	var hc = dos.get("_hull_card")
	var d := {}
	if not _ok(hc) or typeof(hc.get("vm")) != TYPE_DICTIONARY:
		cmd.select_units(keep_men, keep_hulls, false)
		return {"verdict": "the dossier has no live hull card"}
	await _grab()
	var r := _rect_of(hc)
	var before := _crop_img(r, 6.0)
	_save(before, "exp_card_live_0_game.png")
	var vm0: Dictionary = hc.get("vm").duplicate(true)
	var lv = hc.get("level")
	var ag = hc.get("age")
	var mod := _mod_vm(vm0, load(HULL_READOUT).new(), v)
	_try(hc, "show_hull", [mod])
	if lv != null:
		hc.set("level", lv)
	if ag != null:
		hc.set("age", ag)
	hc.queue_redraw()
	await _grab()
	var img := _crop_img(r, 6.0)
	_save(img, "exp_card_live_1_mod.png")
	d["diff"] = _diff(before, img)
	d["vars_after"] = _vars(hc, 2)
	_try(hc, "show_hull", [vm0])
	if lv != null:
		hc.set("level", lv)
	cmd.select_units(keep_men, keep_hulls, false)
	d["verdict"] = "live hull card %s with a mod vm (diff %.3f)" % ["redrew" if d["diff"] > 0.01 else "did not change", d["diff"]]
	return d


# A copy of a live buy card with our art: alone, then in the game's grid.
func _exp_buy(cmd) -> Dictionary:
	var sb = cmd.get("_rts_sidebar")
	if not _ok(sb):
		return {"verdict": "no sidebar"}
	var prev = sb.get("_category")
	var cat_v: int = int(sb.get_script().get_script_constant_map().get("CAT_VEHICLES", 3))
	_try(sb, "show_category", [cat_v])
	await api.get_tree().create_timer(0.35).timeout
	var cards = sb.get("_cards")
	var src = null
	if typeof(cards) == TYPE_DICTIONARY:
		for t in cards.keys():
			if _ok(cards[t]) and cards[t] is Control and cards[t].is_visible_in_tree():
				src = cards[t]
				break
	if src == null:
		if typeof(prev) == TYPE_INT:
			_try(sb, "show_category", [prev])
		return {"verdict": "no visible buy card"}
	var d := {"source": R.obj(src, 1)}
	# a. alone on our layer
	var dup = src.duplicate()
	var swapped := _swap_art(dup)
	d["swapped"] = swapped
	_root.add_child(dup)
	dup.position = Vector2(420, 120)
	await _grab()
	await _grab()
	var f1 := "exp_buy_0_alone.png"
	var i1 := _crop_img(_rect_of(dup), 4.0)
	_save(i1, f1)
	d["alone"] = {"png": f1, "blank": _blank(i1)}
	dup.queue_free()
	# b. inside the game's own grid for two frames
	var grid = sb.get("_grid")
	var panel = sb.get("_panel")
	if _ok(grid) and _ok(panel):
		await _grab()
		var pr := _rect_of(panel)
		var before := _crop_img(pr, 2.0)
		var dup2 = src.duplicate()
		_swap_art(dup2)
		grid.add_child(dup2)
		await _grab()
		await _grab()
		var img := _crop_img(pr, 2.0)
		_save(before, "exp_buy_1_grid_before.png")
		_save(img, "exp_buy_2_grid_with_ours.png")
		d["in_grid"] = {"diff": _diff(before, img), "grid_class": grid.get_class()}
		grid.remove_child(dup2)
		dup2.queue_free()
	if typeof(prev) == TYPE_INT:
		_try(sb, "show_category", [prev])
	d["verdict"] = "a copied card %s alone; %s" % ["drew" if not d["alone"]["blank"] else "was blank",
		("in the grid it changed the panel (diff %.3f)" % d["in_grid"]["diff"]) if d.has("in_grid") else "grid not reachable"]
	return d


# Our own order_ink.gd driven like the game drives its own.
func _exp_order_ink(g, cmd) -> Dictionary:
	if not ResourceLoader.exists(ORDER_INK):
		return {"verdict": "order_ink.gd not found"}
	var S = load(ORDER_INK)
	var cam = api.get_camera()
	if S == null or cam == null:
		return {"verdict": "no order_ink script or camera"}
	var theirs = cmd.get("_ink")
	var cm: Dictionary = S.get_script_constant_map()
	var ik: Dictionary = cm.get("Ink", {})
	var mk: Dictionary = cm.get("Mark", {})
	# a ground point near the screen centre, and one to its right
	var vs: Vector2 = get_viewport_size()
	var c := _ground(cam, vs * 0.5)
	var right := _ground(cam, vs * Vector2(0.7, 0.5))
	var up := _ground(cam, vs * Vector2(0.5, 0.32))
	var left := _ground(cam, vs * Vector2(0.3, 0.55))
	if c == Vector3.INF or right == Vector3.INF:
		return {"verdict": "no ground at the screen centre"}
	await _grab()
	var region := Rect2(vs * Vector2(0.22, 0.25) * _k, vs * Vector2(0.56, 0.4) * _k)
	var before := _crop_img(region, 0.0)
	var ink = S.new()
	g.add_child(ink)
	var d := {"class": ink.get_class()}
	var states := []
	for i in 8:
		ink.begin(g)
		ink.order(c, right, ink.ink(int(ik.get("HULL", 1)), 1.0), int(mk.get("RING", 2)), true, float(cm.get("CLEAR_M", 0.46)), float(cm.get("HULL_RING_R", 1.3)), 9001)
		ink.order(c, up, ink.ink(int(ik.get("MOVE", 0)), 1.0), int(mk.get("GOAL", 4)), true, float(cm.get("CLEAR_M", 0.46)), -1.0, 9002)
		ink.order(c, left, ink.ink(int(ik.get("ATTACK", 2)), 1.0), int(mk.get("NONE", 0)), true, float(cm.get("CLEAR_M", 0.46)), -1.0, 9003)
		var mid = ink.get("strokes")
		if ink.has_method("flush"):
			ink.flush()
		ink.end()
		states.append({"after_orders": mid, "after_end": ink.get("strokes"), "open": ink.get("_open"), "drew": ink.get("_drew")})
		await _grab()
	var img := _crop_img(region, 0.0)
	_save(before, "exp_order_ink_0_before.png")
	_save(img, "exp_order_ink_1_ours.png")
	d["states"] = states
	d["diff"] = _diff(before, img)
	d["game_ink_untouched"] = is_same(cmd.get("_ink"), theirs)
	if not d["game_ink_untouched"]:
		cmd.set("_ink", theirs)
	ink.queue_free()
	d["verdict"] = "own order_ink %s (diff %.3f; hull ring right, move goal up, attack left); game ink %s" % [
		"drew" if d["diff"] > 0.002 else "drew NOTHING", d["diff"], "untouched" if d["game_ink_untouched"] else "WAS REPLACED (put back)"]
	return d


func _ground(cam, px: Vector2) -> Vector3:
	var o: Vector3 = cam.project_ray_origin(px)
	var dir: Vector3 = cam.project_ray_normal(px)
	var hit: Dictionary = cam.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + dir * 3000.0, 1))
	if not hit.is_empty():
		return hit["position"]
	if absf(dir.y) > 0.001 and -o.y / dir.y > 0.0:
		return o + dir * (-o.y / dir.y)
	return Vector3.INF


# =====================================================================
# Sheet helper: draw cells on our layer for two frames, crop each
# =====================================================================

# cells: dicts with "at" ([x, y]); paint_cb(cell, ci) draws into a plate-sized
# Control; build_cb(cell, holder), if given, adds its own nodes instead.
func _sheet(cells: Array, name: String, paint_cb: Callable, build_cb = null) -> Dictionary:
	await _grab()
	var base: Image = (_shot.duplicate() as Image) if _shot != null else null
	var holders := []
	for cell in cells:
		var holder := Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.position = Vector2(cell["at"][0], cell["at"][1])
		holder.size = Vector2(110, 80)
		_root.add_child(holder)
		if build_cb is Callable:
			build_cb.call(cell, holder)
		else:
			var ci := Control.new()
			ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ci.position = Vector2(30, 25)
			ci.size = Vector2(44, 30)
			ci.draw.connect(func(): paint_cb.call(cell, ci))
			holder.add_child(ci)
		holders.append(holder)
	await _grab()
	await _grab()
	var out := {"cells": []}
	var whole := Rect2()
	for j in cells.size():
		var r := _rect_of(holders[j])
		whole = r if j == 0 else whole.merge(r)
		var img := _crop_img(r, 0.0)
		var was := _crop_from(base, r, 0.0)
		var f := "%s_%02d.png" % [name, j]
		_save(img, f)
		var c: Dictionary = cells[j].duplicate()
		c.erase("mk")
		c.erase("sg")
		c["e"] = _deep(c.get("e"), 3)
		c["png"] = f
		c["diff"] = _diff(was, img)
		out["cells"].append(c)
	_save(_crop_img(whole, 4.0), name + ".png")
	for h in holders:
		h.queue_free()
	return out


# =====================================================================
# Mod data for experiments
# =====================================================================

# [label, entry] variants of one or more game entries
func _variants(base: Array) -> Array:
	var out := []
	for e in base:
		var tag := "hull" if e.get("hull") != null else "men"
		out.append([tag + "_game", e])
		out.append([tag + "_fig_mg", _with(e, {"fig": &"mg"})])
		out.append([tag + "_fig_mod", _with(e, {"fig": StringName(MOD_FIG)})])
		if tag == "hull":
			out.append(["hull_no_node", _with(e, {"hull": null})])
			out.append(["pure_mod", _with(e, {"fig": StringName(MOD_FIG), "hull": null, "men": [], "sq": null, "count": 1, "str": 0.7})])
		else:
			out.append(["men_no_squad", _with(e, {"sq": null})])
	return out


# One men entry and one hull entry, if there are both.
func _pick_entries(list: Array) -> Array:
	var men = null
	var hull = null
	for e in list:
		if typeof(e) != TYPE_DICTIONARY:
			continue
		if e.get("hull") != null:
			if hull == null:
				hull = e
		elif men == null:
			men = e
	var out := []
	for e in [men, hull]:
		if e != null:
			out.append(e)
	return out


# Copy of e with some keys set, keeping the original key types (String or
# StringName) of keys it already has.
func _with(e: Dictionary, vals: Dictionary) -> Dictionary:
	var c := e.duplicate()
	for k in vals.keys():
		var hit := false
		for kk in c.keys():
			if str(kk) == str(k):
				c[kk] = vals[k]
				hit = true
		if not hit:
			c[k] = vals[k]
	return c


func _sig_copy(sig, mod_icon: bool):
	if typeof(sig) != TYPE_ARRAY:
		return sig
	var c: Array = sig.duplicate()
	if mod_icon:
		for i in range(c.size() - 1, -1, -1):
			if c[i] is Texture2D:
				c[i] = _mod_mark
				break
	return c


# A Thunder-ish copy of a vehicle vm: textures swapped for ours, the hull's
# name and kicker swapped for ours.
func _mod_vm(vm: Dictionary, h, v) -> Dictionary:
	var c: Dictionary = vm.duplicate(true)
	var swap := {}
	var nm = _try(h, "hull_name", [v])
	if typeof(nm) == TYPE_STRING and nm != "":
		swap[nm] = "THUNDER 1"
		swap[nm.to_upper()] = "THUNDER 1"
	var kick: Array = load(HULL_READOUT).get_script_constant_map().get("KICKER", [])
	var kind := int(v.get("kind"))
	if kind >= 0 and kind < kick.size():
		swap[str(kick[kind])] = "TILT-ROTOR UAV"
	_swap_in(c, swap, 0)
	return c


func _swap_in(x, swap: Dictionary, depth: int) -> void:
	if depth > 8:
		return
	if typeof(x) == TYPE_DICTIONARY:
		for k in x.keys():
			var val = x[k]
			if val is Texture2D:
				x[k] = _mod_photo if val.get_width() > 80 else _mod_mark
			elif typeof(val) == TYPE_STRING and swap.has(val):
				x[k] = swap[val]
			elif typeof(val) in [TYPE_DICTIONARY, TYPE_ARRAY]:
				_swap_in(val, swap, depth + 1)
	elif typeof(x) == TYPE_ARRAY:
		for i in x.size():
			var val = x[i]
			if val is Texture2D:
				x[i] = _mod_photo if val.get_width() > 80 else _mod_mark
			elif typeof(val) == TYPE_STRING and swap.has(val):
				x[i] = swap[val]
			elif typeof(val) in [TYPE_DICTIONARY, TYPE_ARRAY]:
				_swap_in(val, swap, depth + 1)


# Our art into a copied buy card: TextureRects, texture script vars, labels.
func _swap_art(n: Node) -> Array:
	var done := []
	if n is TextureRect and n.texture != null:
		n.texture = _mod_photo
		done.append(str(n.name) + ".texture")
	if n is Label or n is Button:
		if n.text.length() > 2 and not n.text.is_valid_int():
			done.append("%s.text '%s'" % [n.name, n.text])
			n.text = "THUNDER UAV"
	if n.get_script() != null:
		for p in n.get_property_list():
			if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
				continue
			var val = n.get(p["name"])
			if val is Texture2D:
				n.set(p["name"], _mod_photo)
				done.append(p["name"])
	for c in n.get_children():
		done.append_array(_swap_art(c))
	return done


func _load_mod_art() -> void:
	var art := str(api.mod_dir).rstrip("/").get_base_dir().path_join("future_soldier").path_join("art")
	_mod_mark = _load_png(art.path_join("thunder_mark.png"))
	_mod_photo = _load_png(art.path_join("thunder_photo.png"))
	if _mod_mark == null:
		_mod_mark = _test_card(Vector2i(64, 40))
		_note("future_soldier/art/thunder_mark.png not found: a test pattern stands in")
	if _mod_photo == null:
		_mod_photo = _test_card(Vector2i(320, 208))


func _load_png(p: String) -> Texture2D:
	if not FileAccess.file_exists(p):
		return null
	var img := Image.load_from_file(p)
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


# A magenta-framed white diamond: easy to spot in a crop.
func _test_card(s: Vector2i) -> Texture2D:
	var img := Image.create(s.x, s.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Vector2(s) * 0.5
	for y in s.y:
		for x in s.x:
			var q := Vector2(x, y) - c
			if absf(q.x) / c.x + absf(q.y) / c.y < 0.7:
				img.set_pixel(x, y, Color(1, 1, 1, 1))
			elif x < 2 or y < 2 or x >= s.x - 2 or y >= s.y - 2:
				img.set_pixel(x, y, Color(1, 0, 1, 1))
	return ImageTexture.create_from_image(img)


func _undo_all() -> void:
	for t in _registered:
		if t is Resource:
			t.resource_path = ""
	_registered.clear()
	for pair in _injected:
		if typeof(pair[0]) == TYPE_DICTIONARY:
			pair[0].erase(pair[1])
	_injected.clear()


# =====================================================================
# Reading helpers
# =====================================================================

# Deep, JSON-safe copy of a view-model: every key, nested dicts and arrays;
# StringName keys are listed in "$keytypes"; textures saved as PNGs.
func _deep(v, depth: int = 6) -> Variant:
	match typeof(v):
		TYPE_DICTIONARY:
			var out := {}
			var kt := {}
			for k in v.keys():
				var ks := str(k)
				if typeof(k) == TYPE_STRING_NAME:
					kt[ks] = "StringName"
				elif typeof(k) == TYPE_INT:
					kt[ks] = "int"
				out[ks] = _deep(v[k], depth - 1) if depth > 0 else _short(v[k])
			if not kt.is_empty():
				out["$keytypes"] = kt
			return out
		TYPE_ARRAY:
			var out := []
			for i in range(mini(v.size(), 48)):
				out.append(_deep(v[i], depth - 1) if depth > 0 else _short(v[i]))
			if v.size() > 48:
				out.append("... %d more" % (v.size() - 48))
			return out
		TYPE_STRING_NAME:
			return "&" + str(v)
		TYPE_OBJECT:
			if v == null or not is_instance_valid(v):
				return null
			if v is Texture2D:
				return _tex(v, "tex")
			if v is Font:
				return {"$font": v.get_class(), "path": v.resource_path}
			if v is Script:
				return {"$script": v.resource_path}
			return R.obj(v, 0)
	return R.v(v, 1)


func _short(v) -> Variant:
	match typeof(v):
		TYPE_DICTIONARY:
			return "{%d}" % v.size()
		TYPE_ARRAY:
			return "[%d]" % v.size()
		TYPE_OBJECT:
			return _deep(v, 0)
	return _deep(v, 0)


# Every script variable of a node, deep.
func _vars(o, depth: int) -> Dictionary:
	var out := {}
	if not _ok(o):
		return out
	for p in o.get_property_list():
		if int(p.get("usage", 0)) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			out[p["name"]] = _deep(o.get(p["name"]), depth)
	return out


func _kids(n) -> Array:
	var out := []
	if not (n is Node):
		return out
	for c in n.get_children():
		var d := {"name": str(c.name), "class": c.get_class(), "script": _script_name(c)}
		if c is Label or c is Button:
			d["text"] = c.text
		if c is TextureRect:
			d["texture"] = _deep(c.texture, 0)
		if c is Control:
			d["rect"] = R.v(Rect2(c.position, c.size))
		if c.get_child_count() > 0:
			d["children"] = _kids(c)
		out.append(d)
		if out.size() >= 30:
			break
	return out


func _tex(t, hint: String) -> Variant:
	if not (t is Texture2D):
		return null if t == null else str(t)
	var id: int = t.get_instance_id()
	if _tex_files.has(id):
		return _tex_files[id]
	var d := {"class": t.get_class(), "path": t.resource_path, "size": [t.get_width(), t.get_height()]}
	if _tex_n < MAX_TEX:
		var img = t.get_image()
		if img != null and not img.is_empty():
			img = img.duplicate()
			if img.is_compressed():
				img.decompress()
			var f := "tex/%03d_%s.png" % [_tex_n, hint.validate_filename()]
			DirAccess.make_dir_recursive_absolute(dir.path_join("tex"))
			img.save_png(dir.path_join(f))
			d["png"] = f
			d["format"] = img.get_format()
			_tex_n += 1
	_tex_files[id] = d
	return d


# Static variables of a game script (unit_figures caches its textures in one).
func _statics(S: Script) -> Dictionary:
	var out := {}
	for p in S.get_script_property_list():
		var n := str(p.get("name", ""))
		if n == "" or n.ends_with(".gd"):
			continue
		var val = S.get(n)
		if val == null:
			out[n] = {"type": type_string(int(p.get("type", 0))), "value": null}
			continue
		var d := {"type": type_string(typeof(val))}
		if typeof(val) == TYPE_DICTIONARY:
			d["size"] = val.size()
			var ks := []
			for k in val.keys().slice(0, 12):
				ks.append([("&" if typeof(k) == TYPE_STRING_NAME else "") + str(k), type_string(typeof(val[k])), val[k].get_class() if typeof(val[k]) == TYPE_OBJECT and val[k] != null else ""])
			d["keys"] = ks
		elif typeof(val) == TYPE_ARRAY:
			d["size"] = val.size()
		else:
			d["value"] = _deep(val, 1)
		out[n] = d
	return out


func _like_key(sample, fig: String):
	var s := str(sample)
	# keys like "0:rifles:-1" or "blue/rifles": replace the fig part
	for known in ["rifles", "mg", "at", "atgm", "mortar", "snipers", "recon", "sappers", "support", "manpads"]:
		if s.contains(known):
			s = s.replace(known, fig)
			break
	if typeof(sample) == TYPE_STRING_NAME:
		return StringName(s)
	if typeof(sample) == TYPE_INT:
		return hash(fig)
	return s


func _dir_check(fmt: String) -> Dictionary:
	var out := {}
	if fmt == "":
		return out
	for folder in _mark_folders(fmt):
		out[folder] = {"rifles": ResourceLoader.exists(fmt % [folder, "rifles"])}
	return out


func _mark_folders(fmt: String) -> Array:
	var base := fmt.get_slice("%s", 0).trim_suffix("/")
	var out := []
	for d in DirAccess.get_directories_at(base):
		out.append(d)
	if out.is_empty():
		for c in ["blue", "red", "rebels"]:
			if ResourceLoader.exists(fmt % [c, "rifles"]):
				out.append(c)
	return out


func _asset_dirs() -> Dictionary:
	var out := {}
	for d in ASSET_DIRS:
		out[d] = {"dirs": Array(DirAccess.get_directories_at(d)), "files": Array(DirAccess.get_files_at(d)).slice(0, 200)}
		for sub in DirAccess.get_directories_at(d):
			if d.ends_with("marks") or d.ends_with("cards"):
				out[d.path_join(sub)] = Array(DirAccess.get_files_at(d.path_join(sub))).slice(0, 200)
	return out


func _scripts() -> Dictionary:
	var out := {}
	for p in UI_SCRIPTS:
		if not ResourceLoader.exists(p):
			continue
		var s = load(p)
		if not (s is Script):
			continue
		out[p] = R.script_info(s)
		_inner(s, p, out, 0)
	return out


func _inner(s: Script, label: String, out: Dictionary, depth: int) -> void:
	if depth > 2:
		return
	var cm := s.get_script_constant_map()
	for k in cm.keys():
		var val = cm[k]
		if val is GDScript and val.resource_path == "":
			var key := "%s::%s" % [label, str(k)]
			out[key] = R.script_info(val)
			_inner(val, key, out, depth + 1)


# =====================================================================
# Screen helpers
# =====================================================================

func _make_stage() -> void:
	_stage = CanvasLayer.new()
	_stage.name = "ProbeUIStage"
	_stage.layer = 126
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.add_child(_root)
	api.get_root().add_child.call_deferred(_stage)


func _grab() -> void:
	await RenderingServer.frame_post_draw
	var g = api.get_game()
	var vp = g.get_viewport() if g != null else api.get_root()
	_shot = vp.get_texture().get_image()
	var vs: Vector2 = vp.get_visible_rect().size
	_k = Vector2(_shot.get_size()) / vs if vs.x > 0.0 else Vector2.ONE


func get_viewport_size() -> Vector2:
	var g = api.get_game()
	return g.get_viewport().get_visible_rect().size if g != null else Vector2(1920, 1080)


func _save_screen(f: String) -> void:
	if _shot != null:
		_shot.save_jpg(dir.path_join(f), 0.85)


# A CanvasItem's rect in screen-image pixels.
func _rect_of(c) -> Rect2:
	if c is Control:
		var r: Rect2 = c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)
		return Rect2(r.position * _k, r.size * _k)
	return Rect2()


func _ci_rect(c) -> Rect2:
	if c is Control:
		return _rect_of(c)
	if c is CanvasItem:
		var o: Vector2 = c.get_global_transform_with_canvas().origin
		return Rect2((o - Vector2(40, 40)) * _k, Vector2(80, 80) * _k)
	return Rect2()


# A rect in a CanvasLayer's own coordinates, to screen-image pixels.
func _canvas_rect(layer, r: Rect2) -> Rect2:
	var xf := Transform2D.IDENTITY
	if layer is CanvasLayer:
		xf = layer.get_final_transform()
	var s: Rect2 = xf * r
	return Rect2(s.position * _k, s.size * _k)


func _crop_from(img: Image, r: Rect2, grow: float) -> Image:
	if img == null or r.size.x < 1.0 or r.size.y < 1.0:
		return null
	var ri := Rect2i(r.grow(grow * _k.x))
	ri = ri.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if ri.size.x < 2 or ri.size.y < 2:
		return null
	return img.get_region(ri)


func _crop_img(r: Rect2, grow: float) -> Image:
	return _crop_from(_shot, r, grow)


func _crop(r: Rect2, f: String, grow: float = 6.0) -> Variant:
	var img := _crop_img(r, grow)
	if img == null:
		return null
	_save(img, f)
	return f


func _save(img: Image, f: String) -> void:
	if img != null:
		img.save_png(dir.path_join(f))


# Share of pixels that differ (0..1); 1 when one side is missing.
func _diff(a: Image, b: Image) -> float:
	if a == null or b == null or a.get_size() != b.get_size():
		return 1.0
	var n := 0
	var tot := 0
	var w := a.get_width()
	var h := a.get_height()
	var step := maxi(1, int(sqrt(float(w * h) / 20000.0)))
	for y in range(0, h, step):
		for x in range(0, w, step):
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.08:
				n += 1
			tot += 1
	return snappedf(float(n) / maxf(1.0, float(tot)), 0.0001)


func _blank(img: Image) -> bool:
	if img == null:
		return true
	var first := img.get_pixel(0, 0)
	var step := maxi(1, int(sqrt(float(img.get_width() * img.get_height()) / 4000.0)))
	for y in range(0, img.get_height(), step):
		for x in range(0, img.get_width(), step):
			var p := img.get_pixel(x, y)
			if absf(p.r - first.r) + absf(p.g - first.g) + absf(p.b - first.b) > 0.15:
				return false
	return true


# How alike a texture is to ours (0..1), by a small resample.
func _same_image(t, ours: Texture2D) -> float:
	if not (t is Texture2D) or ours == null:
		return 0.0
	var a = t.get_image()
	var b = ours.get_image()
	if a == null or b == null:
		return 0.0
	a = a.duplicate()
	b = b.duplicate()
	if a.is_compressed():
		a.decompress()
	a.convert(Image.FORMAT_RGBA8)
	b.convert(Image.FORMAT_RGBA8)
	a.resize(16, 10)
	b.resize(16, 10)
	var same := 0
	for y in 10:
		for x in 16:
			if absf(a.get_pixel(x, y).a - b.get_pixel(x, y).a) < 0.2:
				same += 1
	return same / 160.0


# =====================================================================
# Game helpers
# =====================================================================

func _dossier(cmd):
	var d = cmd.get("_dossier")
	if not _ok(d):
		d = cmd.get_node_or_null("Dossier")
	return d if _ok(d) else null


func _vehicles(g) -> Array:
	var out := []
	var l = g.get("vehicles") if g != null else null
	if typeof(l) == TYPE_ARRAY:
		for v in l:
			if _ok(v) and v is Node3D:
				out.append(v)
	return out


func _a_vehicle(g, heli_first: bool):
	var team: int = api.get_player_team()
	var best = null
	for v in _vehicles(g):
		if int(v.get("team")) != team or _true(v.get("dead")):
			continue
		if heli_first and _is_heli(v):
			return v
		if best == null:
			best = v
	return best


func _is_heli(v) -> bool:
	var h = v.get("heli")
	return typeof(h) == TYPE_OBJECT and h != null


func _own_squad(team: int, want: String):
	for sq in api.get_squads():
		if not _ok(sq) or int(sq.get("team")) != team:
			continue
		var men := _members(sq)
		if men.size() < 2:
			continue
		var fi := _is_fi_squad(sq)
		if (want == "fs") == fi:
			return sq
	return null


func _is_fi_squad(sq) -> bool:
	for m in _members(sq):
		if m.has_meta("fs_member") or m.has_meta("fs_role"):
			return true
	return false


func _members(sq) -> Array:
	var out := []
	var l = sq.get("members")
	if typeof(l) == TYPE_ARRAY:
		for m in l:
			if _ok(m) and not _true(m.get("dead")) and not _true(m.get("retired")):
				out.append(m)
	return out


func _brains_of(men: Array) -> Array:
	var out := []
	for m in men:
		var b = m.get_node_or_null("Brain") if m is Node else null
		if b != null:
			out.append(b)
	return out


func _kind_of(s) -> int:
	var c = s.get("cls")
	if typeof(c) == TYPE_OBJECT and c != null and is_instance_valid(c):
		var k = c.get("kind")
		if typeof(k) == TYPE_INT:
			return k
	return -1


func _init_args(S: Script) -> int:
	for m in S.get_script_method_list():
		if str(m.get("name", "")) == "_init":
			return (m.get("args", []) as Array).size() - (m.get("default_args", []) as Array).size()
	return 0


# Copy script variables (not nodes inside src: those belong to it).
func _copy_vars(src, dst) -> void:
	for p in src.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var val = src.get(p["name"])
		if val is Node and (val == src or src.is_ancestor_of(val)):
			continue
		dst.set(p["name"], val.duplicate() if typeof(val) in [TYPE_DICTIONARY, TYPE_ARRAY] else val)


func _try(o, m: String, args: Array = []) -> Variant:
	if o == null or (typeof(o) == TYPE_OBJECT and not is_instance_valid(o)) or not o.has_method(m):
		return null
	return o.callv(m, args)


func _head(o) -> Variant:
	return R.obj(o, 0) if _ok(o) else null


func _script_name(n) -> String:
	var s = n.get_script() if n != null else null
	if s == null:
		return ""
	return s.resource_path if s.resource_path != "" else "inner:%d" % s.get_instance_id()


func _arr(v) -> Array:
	return v if typeof(v) == TYPE_ARRAY else []


func _ok(o) -> bool:
	return typeof(o) == TYPE_OBJECT and o != null and is_instance_valid(o)


func _true(v) -> bool:
	return typeof(v) == TYPE_BOOL and v


func _note(s: String) -> void:
	notes.append(s)
	_log.call("ui probe: " + s)


func _write(rel: String, data: Variant) -> void:
	var path := dir.path_join(rel)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var fa := FileAccess.open(path, FileAccess.WRITE)
	if fa == null:
		_log.call("ui probe: cannot write " + path)
		return
	fa.store_string(JSON.stringify(data, "\t"))
	fa.close()
