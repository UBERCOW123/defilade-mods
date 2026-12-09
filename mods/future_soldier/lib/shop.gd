extends RefCounted
# Buy-menu integration: puts the FUTURE INFANTRY card into the sidebar's
# Infantry tab, keeps it up to date, and saves the game's own infantry card
# art to out/cards/ once (reference for making our own card art).
#
# Placement: the game's card grid is rebuilt by the sidebar, so our card goes
# in its own row right after that grid when the grid's parent is a plain
# container (the game never touches it); otherwise straight into the grid,
# and it is recreated whenever a rebuild frees it.

const CAT_INFANTRY := 2   # rts_sidebar.gd CAT_INFANTRY
const ART_TOOLS := [9, 10, 12, 67]   # rifleman, gunner, marksman, rifle squad

var api = null
var C: Dictionary = {}
var card = null
var holder = null
var _card_script = null
var _on_buy: Callable
var _on_cancel: Callable
var _diag_done := false
var _art_done := false
var _remade := 0
var _look_logged := false


func setup(a, squad_cfg: Dictionary, card_script, buy_cb: Callable, cancel_cb: Callable) -> void:
	api = a
	C = squad_cfg
	_card_script = card_script
	_on_buy = buy_cb
	_on_cancel = cancel_cb


func tick(g, state: Dictionary) -> void:
	var sb = sidebar(g)
	if sb == null:
		return
	var grid = sb.get("_grid")
	if typeof(grid) != TYPE_OBJECT or not is_instance_valid(grid):
		return
	if not _art_done:
		if bool(C.get("export_art", true)):
			_export_art(g, sb)
		_art_done = true
	if card == null or not is_instance_valid(card):
		_make(sb, grid)
		if card == null:
			return
	var show := int(sb.get("_category")) == int(C.get("category", CAT_INFANTRY))
	card.visible = show
	if holder != null and is_instance_valid(holder):
		holder.visible = show
	if show:
		card.set_mod_text(bool(state.get("mod_text", false)))
		card.set_state(int(state["price"]), bool(state["affordable"]), str(state["locked"]),
			float(state["progress"]), int(state["secs_left"]), int(state["queued"]),
			int(state["active"]), int(state["cap"]))


func release() -> void:
	# a row can be shared by several cards (lib/native/buy.gd): free it with
	# its last card
	if holder != null and is_instance_valid(holder) and holder.get_child_count() <= 1:
		holder.queue_free()
	elif card != null and is_instance_valid(card):
		card.queue_free()
	holder = null
	card = null


func sidebar(g):
	if g == null:
		return null
	var cmd = g.get("command")
	if cmd == null or typeof(cmd) != TYPE_OBJECT:
		return null
	var sb = cmd.get("_rts_sidebar")
	if typeof(sb) == TYPE_OBJECT and is_instance_valid(sb):
		return sb
	sb = cmd.get_node_or_null("RtsSidebar")
	return sb if sb != null and is_instance_valid(sb) else null


# ---------------------------------------------------------------------------

func _make(sb, grid) -> void:
	var sib = null
	for c in grid.get_children():
		if c is Button and not is_same(c, card) and typeof(c.get("label")) == TYPE_STRING:
			sib = c
			break
	if not _diag_done:
		_diagnose(grid, sib)
	var look = sb.get("_look")
	if (look == null or typeof(look) != TYPE_OBJECT) and sib != null:
		look = sib.get("_look")
	card = _card_script.new()
	card.build(_art(sb), str(C.get("card_title", "FUTURE INFANTRY")), str(C.get("card_note", "")), look, sib)
	# a non-squad card (the Thunder): its own men count, styling tool and tooltip word
	card.men = int(C.get("men", card.men))
	card.tool = int(C.get("style_tool", card.tool))
	card.is_unit = bool(C.get("is_unit", card.is_unit))
	card.count_word = str(C.get("count_word", card.count_word))
	card.name = str(C.get("card_name", card.name))
	card.buy.connect(_on_buy)
	card.cancel.connect(_on_cancel)
	card.diag.connect(_on_diag)
	if not _look_logged:
		_look_logged = true
		api.log_info("future_soldier: buy card drawn by %s" % ("the game's card look" if card.uses_game_look() else "the mod (game look not found)"))
	var parent = grid.get_parent()
	var row_name := str(C.get("row_name", "FutureInfantryRow"))
	var shared = parent.get_node_or_null(NodePath(row_name)) if parent != null else null
	if shared is GridContainer and not shared.is_queued_for_deletion():
		holder = shared   # another card's row for this tab (lib/native/buy.gd)
		holder.add_child(card)
	elif parent is Container and not (parent is ScrollContainer):
		holder = GridContainer.new()
		holder.name = row_name
		var cols = grid.get("columns")
		holder.columns = maxi(1, cols) if typeof(cols) == TYPE_INT else 2
		holder.add_theme_constant_override("h_separation", grid.get_theme_constant("h_separation"))
		holder.add_theme_constant_override("v_separation", grid.get_theme_constant("v_separation"))
		holder.size_flags_horizontal = grid.size_flags_horizontal
		parent.add_child(holder)
		parent.move_child(holder, grid.get_index() + 1)
		holder.add_child(card)
	else:
		holder = null
		grid.add_child(card)
		_remade += 1
		if _remade == 20:
			api.log_warn("future_soldier: buy card was rebuilt 20 times (the sidebar keeps clearing its grid).")


func _on_diag(t: String) -> void:
	api.log_info("future_soldier: " + t)


func _art(sb):
	var rel := str(C.get("card_art", ""))
	if rel != "" and FileAccess.file_exists(api.mod_dir.path_join(rel)):
		var t = api.load_texture(rel)
		if t != null:
			return t
	if sb.has_method("_texture_for"):
		return sb._texture_for(int(C.get("art_tool", 9)))
	return null


# One-off log of the game card's structure, to match it more closely later.
func _diagnose(grid, sib) -> void:
	_diag_done = true
	var parent = grid.get_parent()
	api.log_info("future_soldier: buy grid %s columns=%s parent=%s children=%d" % [grid.get_class(), str(grid.get("columns")), parent.get_class() if parent else "none", grid.get_child_count()])
	if sib == null:
		return
	var scr = sib.get_script()
	api.log_info("future_soldier: game card %s script=%s size=%s min=%s" % [sib.get_class(), scr.resource_path if scr else "none", str(sib.size), str(sib.get_combined_minimum_size())])
	var names := []
	for p in sib.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			names.append("%s=%s" % [p["name"], str(sib.get(p["name"])).left(40)])
	api.log_info("future_soldier: game card vars: " + ", ".join(names))
	_log_tree(sib, 1)


func _log_tree(n, depth: int) -> void:
	if depth > 3:
		return
	for c in n.get_children():
		var extra := ""
		if c is Label or c is Button:
			extra = " text=" + str(c.text)
		elif c is TextureRect and c.texture != null:
			extra = " tex=" + str(c.texture.resource_path)
		api.log_info("future_soldier: %s%s %s%s" % ["  ".repeat(depth), c.get_class(), c.name, extra])
		_log_tree(c, depth + 1)


# Saves the game's infantry card pictures as PNGs in out/cards/ (reference
# only: game art, never committed or redistributed).
func _export_art(g, sb) -> void:
	_art_done = true
	var dir: String = api.mod_dir.path_join("out").path_join("cards")
	DirAccess.make_dir_recursive_absolute(dir)
	var f := 0
	if g.has_method("faction_of"):
		f = int(g.faction_of(api.get_player_team()))
	var saved := 0
	if sb.has_method("card_path"):
		for t in ART_TOOLS:
			var path := str(sb.card_path(t, f))
			if path == "":
				continue
			var out: String = dir.path_join(path.trim_prefix("res://").replace("/", "_").replace(" ", "_"))
			if _save(load(path) if ResourceLoader.exists(path) else null, out):
				saved += 1
	if sb.has_method("_texture_for"):
		if _save(sb._texture_for(9), dir.path_join("shown_rifleman_card.png")):
			saved += 1
	if _save(load("res://Assets/units UI/Infantry.png") if ResourceLoader.exists("res://Assets/units UI/Infantry.png") else null, dir.path_join("icon_infantry.png")):
		saved += 1
	if saved > 0:
		api.log_info("future_soldier: saved %d card images to %s" % [saved, dir])


func _save(tex, out: String) -> bool:
	if FileAccess.file_exists(out):
		return false
	if tex == null or not (tex is Texture2D):
		return false
	var img = tex.get_image()
	if img == null:
		return false
	if img.is_compressed():
		img.decompress()
	return img.save_png(out) == OK
