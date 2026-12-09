extends Node
# Native units: register a mod unit once, get every native surface
# (docs/plan-native-integration.md, "Universal unit layer").
#
# A mod defines a unit TYPE once (icon, photo, words, callbacks), then adds
# its bodies (any Node3D) as they appear. Each body then gets:
#   roster tile   lib/native/tiles.gd, on the game roster's grid after its tiles
#   world mark    lib/native/marks.gd, the plate over the unit
#   unit card     lib/native/card.gd, bottom left while it is selected
#   selection     one model that interlocks with the game's (command.gd):
#                 click a tile, a mark or the model; shift adds; double-click
#                 looks at it; box select (the game's own drag box); control
#                 groups (Ctrl+1..9, 1..9, double tap looks); Esc; right click
#                 orders (the type's on_order). Picking ours clears the
#                 game's selection unless shift is held, and the game picking
#                 anything clears ours unless shift is held, so a mixed
#                 selection only ever comes from shift.
#   buy card      lib/native/buy.gd (lib/shop.gd cards, one shared row per tab)
#
# Mods find the hub with Engine.get_meta("native_units"); the first mod to
# make one owns it.
#
# Type spec (define_type(id, spec)); every key is optional but "kind":
#   kind          "air" | "vehicle" | "man" | "squad" | "munition"
#   title, kicker words; icon, photo Texture2D
#   tile, mark, card, select   bool: which surfaces (munition: mark only)
#   mine          Callable(node) -> bool (default: true)
#   lift_m        mark height above the node (default by kind, unit_marks.gd LIFT_*)
#   tile_vm       Callable(node) -> {count, str, tone, line, lit, down}
#   tip           Callable(node) -> String (tile tooltip)
#   card_vm       Callable(node) -> card view-model (lib/native/card.gd)
#   on_button     Callable(node, id: String) -> String (card buttons; "watch" is built in)
#   on_switch     Callable(node, id: String, on: bool) -> String (card switch chips;
#                 default: on_button(node, id))
#   on_pick       Callable(node, button: String, ctx) -> String: a card pick button
#                 armed target pick (begin_pick) and the player left-clicked the
#                 world. ctx as on_order, plus "under" (command.hover_target()).
#                 A message ends the pick; "" keeps it armed (no target there)
#   pick_mark     Callable(node, button: String, ctx) -> Vector3: while picking,
#                 the target the cursor is on (Vector3.INF: none), bracketed
#   pick_hint     Callable(node, button: String) -> String: said when a pick starts
#   on_order      Callable(nodes: Array, ctx: Dictionary) -> String (right click)
#   on_select     Callable(nodes: Array) (this type's selection changed)
#   order_line    Callable(node) -> Array of lines (lib/native/order_lines.gd):
#                 drawn while selected with the game's own order ink
#   draw_selected Callable(ci: CanvasItem, node, cam): 2D marks while selected,
#                 for types without order_line, or if the game's ink fails
#   alive         Callable(node) -> bool (default: node.alive() if it has one)

signal selection_changed(nodes: Array)
signal game_selection_changed(men: Array, hulls: Array)

const LIB := "lib/native/"

var api = null
var cfg: Dictionary = {}
var look = null
var types: Dictionary = {}       # type id -> spec
var type_order: Array = []
var units: Dictionary = {}       # node instance id -> {"node", "type", "extra"}
var order: Array = []            # node instance ids, in registration order
var selected: Array = []         # node instance ids
var groups: Dictionary = {}      # 1..9 -> Array of node instance ids
var tiles = null
var marks = null
var card = null
var fx: Control = null
var buy = null
var lines = null                 # lib/native/order_lines.gd
var _native_lines := false

var _marks_layer: CanvasLayer = null
var _ui_layer: CanvasLayer = null
var _t := 0.0
var _game_sig := ""
var _hold_until := 0
var _boxing := false
var _box := Rect2()
var _clicks: Dictionary = {}     # node id -> msec of the last click
var _group_t: Dictionary = {}    # group number -> msec of the last recall
var _warned: Dictionary = {}
var _pick_id := -1               # target pick: the unit and card button that armed it
var _pick_btn := ""

const POINTER_ATTACK := 6        # pointer_marks.gd Kind.ATTACK_MOVE


func setup(a, config: Dictionary = {}) -> bool:
	api = a
	cfg = config
	name = "NativeUnits"
	var L = api.load_script(LIB + "look.gd")
	var T = api.load_script(LIB + "tiles.gd")
	var M = api.load_script(LIB + "marks.gd")
	var C = api.load_script(LIB + "card.gd")
	var Bu = api.load_script(LIB + "buy.gd")
	var OL = api.load_script(LIB + "order_lines.gd")
	if L == null or T == null or M == null or C == null or Bu == null or OL == null:
		api.log_warn("native units: a script failed to compile; mod units get no native surfaces.")
		return false
	look = L.new()
	var probe := Control.new()
	look.setup(probe.get_theme_default_font())
	probe.free()
	_marks_layer = CanvasLayer.new()
	_marks_layer.name = "NativeUnitMarks"
	_marks_layer.layer = int(cfg.get("marks_layer", 1))
	add_child(_marks_layer)
	marks = M.new()
	marks.setup(self)
	_marks_layer.add_child(marks)
	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "NativeUnitUI"
	_ui_layer.layer = int(cfg.get("ui_layer", 20))
	add_child(_ui_layer)
	fx = Control.new()
	fx.name = "Selected"
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx.draw.connect(_draw_selected)
	_ui_layer.add_child(fx)
	tiles = T.new()
	tiles.setup(self)
	_ui_layer.add_child(tiles)
	card = C.new()
	card.setup(self)
	_ui_layer.add_child(card)
	buy = Bu.new()
	buy.setup(api, api.load_script("lib/shop.gd"), api.load_script("lib/buy_card.gd"))
	lines = OL.new()
	lines.setup(self)
	Engine.set_meta("native_units", self)
	set_process(true)
	set_process_input(true)
	return true


func release() -> void:
	cancel_pick()
	if buy != null:
		buy.release()
	if lines != null:
		lines.release()
	clear_selection()
	units.clear()
	order.clear()
	groups.clear()
	if Engine.has_meta("native_units") and Engine.get_meta("native_units") == self:
		Engine.remove_meta("native_units")


# New match: bodies of the last one are gone; types stay defined.
func reset() -> void:
	cancel_pick()
	if buy != null:
		buy.release()
	selected.clear()
	units.clear()
	order.clear()
	groups.clear()
	_game_sig = ""


# ---------------------------------------------------------------- registry

func define_type(id: String, spec: Dictionary) -> void:
	if not types.has(id):
		type_order.append(id)
	types[id] = spec


func add(type_id: String, node: Node, extra: Dictionary = {}) -> void:
	if node == null or not is_instance_valid(node) or not types.has(type_id):
		return
	var id := node.get_instance_id()
	if not units.has(id):
		order.append(id)
	units[id] = {"node": node, "type": type_id, "extra": extra}


func remove(node) -> void:
	if node == null:
		return
	_drop(node.get_instance_id() if is_instance_valid(node) else -1)


# Make this type's units exactly these nodes (add new, drop gone).
func sync(type_id: String, nodes: Array) -> void:
	var want := {}
	for n in nodes:
		if n is Node and is_instance_valid(n):
			want[n.get_instance_id()] = n
	for id in order.duplicate():
		if units.has(id) and units[id]["type"] == type_id and not want.has(id):
			_drop(id)
	for id in want.keys():
		if not units.has(id):
			add(type_id, want[id])


func _drop(id: int) -> void:
	units.erase(id)
	order.erase(id)
	if selected.has(id):
		selected.erase(id)
		_announce()
	for g in groups.keys():
		groups[g].erase(id)


func nodes_of(type_id: String) -> Array:
	var out := []
	for id in order:
		var u: Dictionary = units[id]
		if u["type"] == type_id and is_instance_valid(u["node"]):
			out.append(u["node"])
	return out


func spec_of(id: int) -> Dictionary:
	if not units.has(id):
		return {}
	return types.get(units[id]["type"], {})


func node_of(id: int):
	if not units.has(id):
		return null
	var n = units[id]["node"]
	return n if is_instance_valid(n) else null


# Ids of units that show on a surface ("tile", "mark", "card", "select"), in
# type order then registration order.
func ids_with(surface: String) -> Array:
	var out := []
	for t in type_order:
		var spec: Dictionary = types[t]
		if not _has_surface(spec, surface):
			continue
		for id in order:
			if units[id]["type"] == t and is_instance_valid(units[id]["node"]):
				out.append(id)
	return out


func _has_surface(spec: Dictionary, surface: String) -> bool:
	var munition: bool = str(spec.get("kind", "")) == "munition"
	if surface == "mark":
		return bool(spec.get("mark", true))
	return bool(spec.get(surface, not munition))


func call_spec(id: int, key: String, args: Array, fallback = null):
	var spec := spec_of(id)
	var cb = spec.get(key)
	if cb is Callable and cb.is_valid():
		return cb.callv(args)
	return fallback


func tile_vm(id: int) -> Dictionary:
	var n = node_of(id)
	var vm = call_spec(id, "tile_vm", [n], {})
	if typeof(vm) != TYPE_DICTIONARY:
		vm = {}
	if not vm.has("down"):
		vm["down"] = not alive(id)
	if not vm.has("mine"):
		vm["mine"] = mine(id)
	return vm


func alive(id: int) -> bool:
	var n = node_of(id)
	if n == null:
		return false
	var a = call_spec(id, "alive", [n], null)
	if typeof(a) == TYPE_BOOL:
		return a
	return n.alive() if n.has_method("alive") else true


func mine(id: int) -> bool:
	var n = node_of(id)
	var m = call_spec(id, "mine", [n], true)
	return typeof(m) != TYPE_BOOL or m


func icon_of(id: int) -> Texture2D:
	var t = spec_of(id).get("icon")
	return t if t is Texture2D else null


# Where the mark sits: node.mark_point() if it has one, else its origin
# lifted by the type's lift_m.
func anchor(id: int) -> Vector3:
	var n = node_of(id)
	if n == null or not (n is Node3D):
		return Vector3.INF
	if n.has_method("mark_point"):
		var p = n.mark_point()
		if p is Vector3:
			return p
	var spec := spec_of(id)
	var kind := str(spec.get("kind", "vehicle"))
	var lift: float = float(spec.get("lift_m", look.LIFT_MEN if kind in ["man", "squad"] else look.LIFT_HULL))
	return n.global_position + Vector3.UP * lift


# ---------------------------------------------------------------- selection

func is_selected(id: int) -> bool:
	return selected.has(id)


func selected_nodes(type_id: String = "") -> Array:
	var out := []
	for id in selected:
		var n = node_of(id)
		if n != null and (type_id == "" or units[id]["type"] == type_id):
			out.append(n)
	return out


func select_ids(ids: Array, additive: bool) -> void:
	var before := selected.duplicate()
	if not additive:
		selected.clear()
	for id in ids:
		if units.has(id) and _has_surface(spec_of(id), "select") and mine(id) and not selected.has(id):
			selected.append(id)
	if not additive and not selected.is_empty():
		_clear_game_selection()
	if selected != before:
		_announce()


func select(nodes: Array, additive: bool) -> void:
	var ids := []
	for n in nodes:
		if n is Node and is_instance_valid(n):
			ids.append(n.get_instance_id())
	select_ids(ids, additive)


func clear_selection() -> void:
	if selected.is_empty():
		return
	selected.clear()
	_announce()


# A click on a tile, mark or model: select (shift adds / toggles), double
# click also looks at it.
func click_unit(id: int, shift: bool) -> void:
	var now := Time.get_ticks_msec()
	var dbl: bool = now - int(_clicks.get(id, -100000)) < look.DOUBLE_MS
	_clicks[id] = now
	if shift and selected.has(id):
		selected.erase(id)
		_announce()
		return
	select_ids([id], shift)
	if dbl:
		look_at(node_of(id))


func _announce() -> void:
	var by_type := {}
	for t in type_order:
		by_type[t] = []
	for id in selected:
		if units.has(id):
			by_type[units[id]["type"]].append(units[id]["node"])
	for t in by_type.keys():
		var cb = types[t].get("on_select")
		if cb is Callable and cb.is_valid():
			cb.call(by_type[t])
	selection_changed.emit(selected_nodes())


func _cmd():
	var g = api.get_game()
	var c = g.get("command") if g != null else null
	return c if typeof(c) == TYPE_OBJECT and c != null and is_instance_valid(c) else null


func _clear_game_selection() -> void:
	var cmd = _cmd()
	if cmd != null and cmd.has_method("select_units"):
		cmd.select_units([], [], false)
		_game_sig = ""


func game_selection() -> Array:
	var cmd = _cmd()
	if cmd == null:
		return [[], []]
	var men = cmd.get("selected_men")
	var hulls = cmd.get("selected_vehicles")
	return [men if typeof(men) == TYPE_ARRAY else [], hulls if typeof(hulls) == TYPE_ARRAY else []]


func _watch_game_selection() -> void:
	var gs := game_selection()
	var parts := PackedStringArray()
	for l in gs:
		for o in l:
			if typeof(o) == TYPE_OBJECT and o != null and is_instance_valid(o):
				parts.append(str(o.get_instance_id()))
	var sig := ",".join(parts)
	if sig == _game_sig:
		return
	_game_sig = sig
	game_selection_changed.emit(gs[0], gs[1])
	if sig != "" and Time.get_ticks_msec() > _hold_until and not Input.is_key_pressed(KEY_SHIFT):
		clear_selection()


func look_at(n) -> void:
	if n == null or not is_instance_valid(n) or not (n is Node3D):
		return
	var g = api.get_game()
	var piv = g.get_node_or_null("CamPivot") if g != null else null
	if piv is Node3D:
		piv.global_position = Vector3(n.global_position.x, piv.global_position.y, n.global_position.z)


# Lowest edge of the roster with our tiles: HUD text can start under it.
func strip_y() -> float:
	return tiles.bottom() if tiles != null else 0.0


# ---------------------------------------------------------------- frame

func _process(delta: float) -> void:
	if api == null:
		return
	_t -= delta
	if _t <= 0.0:
		_t = 0.25   # unit_roster.gd REFRESH
		for id in order.duplicate():
			if not is_instance_valid(units[id]["node"]):
				_drop(id)
		_watch_game_selection()
		_follow_marks_layer()
		tiles.sync()
		_card_pick()
	_watch_box()
	_pick_step()
	_order_lines()
	tiles.redraw()
	marks.queue_redraw()
	fx.queue_redraw()


# Selected units' order lines, with the game's own ink.
func _order_lines() -> void:
	var out := []
	for id in selected:
		var n = node_of(id)
		if n == null:
			continue
		var l = call_spec(id, "order_line", [n], null)
		if typeof(l) == TYPE_ARRAY:
			for x in l:
				if typeof(x) == TYPE_DICTIONARY and x.get("from") is Vector3 and x.get("to") is Vector3:
					if not x.has("key"):
						x["key"] = id
					out.append(x)
	_native_lines = lines != null and lines.draw(out)


# Our plates sit on the same canvas layer as the game's marks (under its
# panels), unless the config pins one.
func _follow_marks_layer() -> void:
	if cfg.has("marks_layer"):
		return
	var cmd = _cmd()
	var gm = cmd.get("_unit_marks") if cmd != null else null
	if gm is CanvasLayer and is_instance_valid(gm) and _marks_layer.layer != gm.layer:
		_marks_layer.layer = gm.layer


# Our card shows while ours are selected and the game's selection is empty
# (the game shows its own card otherwise).
func _card_pick() -> void:
	var show := -1
	if not selected.is_empty() and _game_sig == "":
		for id in selected:
			if _has_surface(spec_of(id), "card"):
				show = id
				break
	card.show_for(show)


# The game's own drag box (command.gd _boxing, _box_from, _box_to): on
# release, ours inside it are selected too.
func _watch_box() -> void:
	var cmd = _cmd()
	if cmd == null:
		return
	var b = cmd.get("_boxing")
	if typeof(b) != TYPE_BOOL:
		return
	if b:
		var a = cmd.get("_box_from")
		var z = cmd.get("_box_to")
		if a is Vector2 and z is Vector2:
			_box = Rect2(a, z - a).abs()
		_boxing = true
		return
	if not _boxing:
		return
	_boxing = false
	if _box.size.x < 6.0 and _box.size.y < 6.0:
		return
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var inside := []
	for id in ids_with("select"):
		var p := anchor(id)
		if p == Vector3.INF or cam.is_position_behind(p) or not mine(id):
			continue
		if _box.has_point(cam.unproject_position(p)):
			inside.append(id)
	var shift := Input.is_key_pressed(KEY_SHIFT)
	_hold_until = Time.get_ticks_msec() + 400
	if shift:
		select_ids(inside, true)
	elif not inside.is_empty():
		# the game may have boxed its own units too: keep both (mixed)
		var before := selected.duplicate()
		selected.clear()
		for id in inside:
			selected.append(id)
		if selected != before:
			_announce()
	else:
		clear_selection()


# ---------------------------------------------------------------- input

func _input(e: InputEvent) -> void:
	if api == null:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		_key(e)
		return
	if not (e is InputEventMouseButton) or not e.pressed:
		return
	var p: Vector2 = e.position
	if _pick_id >= 0 and _pick_input(e):
		return
	if _over_our_ui(p) or _over_game_ui(p):
		return
	if e.button_index == MOUSE_BUTTON_LEFT:
		var hit := pick_at(p)
		if hit >= 0:
			click_unit(hit, e.shift_pressed)
			get_viewport().set_input_as_handled()
		elif not selected.is_empty() and not e.shift_pressed:
			clear_selection()   # the click goes on to the game
	elif e.button_index == MOUSE_BUTTON_RIGHT and not selected.is_empty():
		var msg := _order(p)
		if msg != "":
			api.notify(msg, "info", 2.5)
		if _game_sig == "":
			get_viewport().set_input_as_handled()


func _key(e: InputEventKey) -> void:
	if e.keycode == KEY_ESCAPE and _pick_id >= 0:
		cancel_pick()
		get_viewport().set_input_as_handled()
		return
	if e.keycode == KEY_ESCAPE and not selected.is_empty():
		clear_selection()
		get_viewport().set_input_as_handled()
		return
	if not bool(cfg.get("control_groups", true)):
		return
	var n: int = int(e.keycode) - int(KEY_0)
	if n < 1 or n > 9:
		return
	if e.ctrl_pressed:
		if not selected.is_empty():
			groups[n] = selected.duplicate()
		elif groups.has(n) and not e.shift_pressed:
			groups.erase(n)   # the game's group n is being set to its own units
		return
	var ids: Array = groups.get(n, []).filter(func(id): return units.has(id))
	if ids.is_empty():
		return
	var now := Time.get_ticks_msec()
	var dbl: bool = now - int(_group_t.get(n, -100000)) < look.DOUBLE_MS
	_group_t[n] = now
	_hold_until = now + 400
	var before := selected.duplicate()
	if not e.shift_pressed:
		selected.clear()
	for id in ids:
		if not selected.has(id):
			selected.append(id)
	if selected != before:
		_announce()
	if dbl:
		look_at(node_of(ids[0]))


# The unit under a screen point: its mark plate, else its model (within
# pick_px of where the model is on screen).
func pick_at(p: Vector2) -> int:
	var best := -1
	var bd := INF
	if marks != null:
		for id in marks.rects.keys():
			var r: Rect2 = marks.rects[id]
			if r.has_point(p) and units.has(id) and _has_surface(spec_of(id), "select"):
				return id
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return -1
	if _game_unit_under():
		return -1   # a game soldier or vehicle there: the click is the game's
	for id in ids_with("select"):
		var n = node_of(id)
		if n == null or not (n is Node3D) or not mine(id):
			continue
		var w: Vector3 = n.global_position
		if cam.is_position_behind(w):
			continue
		var d: float = cam.unproject_position(w).distance_to(p)
		var r := float(spec_of(id).get("pick_px", cfg.get("pick_px", 26.0)))
		if d < r and d < bd:
			bd = d
			best = id
	return best


# command.hover_target() is a game soldier, brain or vehicle (not a building
# or the helipad, which a parked mod aircraft sits on).
func _game_unit_under() -> bool:
	var cmd = _cmd()
	if cmd == null or not cmd.has_method("hover_target"):
		return false
	var o = cmd.hover_target()
	if typeof(o) != TYPE_OBJECT or o == null or not is_instance_valid(o):
		return false
	if o.get("cls") != null:
		return true
	var b = o.get("body")
	if typeof(b) == TYPE_OBJECT and b != null and is_instance_valid(b) and b.get("cls") != null:
		return true
	var g = api.get_game()
	var vs = g.get("vehicles") if g != null else null
	return typeof(vs) == TYPE_ARRAY and vs.has(o)


# A screen point as an order / pick context.
func _ctx(p: Vector2) -> Dictionary:
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return {}
	var under = null
	var cmd = _cmd()
	if cmd != null and cmd.has_method("hover_target"):
		under = cmd.hover_target()
	return {"screen": p, "ray_o": cam.project_ray_origin(p), "ray_dir": cam.project_ray_normal(p),
		"shift": Input.is_key_pressed(KEY_SHIFT), "target": pick_at(p), "under": under}


func _order(p: Vector2) -> String:
	var ctx := _ctx(p)
	if ctx.is_empty():
		return ""
	var said := PackedStringArray()
	for t in type_order:
		var nodes := selected_nodes(t)
		if nodes.is_empty():
			continue
		var cb = types[t].get("on_order")
		if cb is Callable and cb.is_valid():
			var m = cb.call(nodes, ctx)
			if typeof(m) == TYPE_STRING and m != "":
				said.append(m)
	return "  ".join(said)


func _over_our_ui(p: Vector2) -> bool:
	if tiles != null and tiles.at(p) >= 0:
		return true
	return card != null and card.visible and card.get_global_rect().has_point(p)


# The game's panels (dossier, roster, buy sidebar) by their own used_rect().
func _over_game_ui(p: Vector2) -> bool:
	var cmd = _cmd()
	if cmd == null:
		return false
	for k in ["_dossier", "_unit_roster", "_rts_sidebar"]:
		var n = cmd.get(k)
		if typeof(n) != TYPE_OBJECT or n == null or not is_instance_valid(n) or not n.has_method("used_rect"):
			continue
		var r = n.used_rect()
		if typeof(r) != TYPE_RECT2 or r.size.x < 1.0:
			continue
		if n is CanvasLayer:
			r = n.get_final_transform() * r
		if r.has_point(p):
			return true
	return false


# Selected units: the type's own extras, else a ring at the model.
func _draw_selected() -> void:
	if selected.is_empty():
		return
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	if _pick_id >= 0:
		_draw_pick(cam)
	for id in selected:
		var n = node_of(id)
		if n == null:
			continue
		if _native_lines and spec_of(id).get("order_line") is Callable:
			continue   # the game's ink has its lines
		var cb = spec_of(id).get("draw_selected")
		if cb is Callable and cb.is_valid():
			cb.call(fx, n, cam)
		elif n is Node3D and not cam.is_position_behind(n.global_position):
			fx.draw_arc(cam.unproject_position(n.global_position), 22.0, 0.0, TAU, 32, Color(0.55, 0.9, 1.0, 0.9), 2.0)


# ---------------------------------------------------------------- target pick
# A card pick button arms it (card.gd); the cursor turns to the game's
# attack pointer (pointer_marks.gd offer ATTACK_MOVE, plus the OS cross);
# the next left click in the world goes to the type's on_pick; Esc or a
# right click cancels, and so does losing the unit or its selection.

func picking(unit_id: int = -1, button: String = "") -> bool:
	if _pick_id < 0:
		return false
	return (unit_id < 0 or unit_id == _pick_id) and (button == "" or button == _pick_btn)


func begin_pick(unit_id: int, button: String) -> void:
	var n = node_of(unit_id)
	if n == null:
		return
	_pick_id = unit_id
	_pick_btn = button
	Input.set_default_cursor_shape(Input.CURSOR_CROSS)
	var hint = call_spec(unit_id, "pick_hint", [n, button], "")
	if typeof(hint) != TYPE_STRING or hint == "":
		hint = "Pick a target: left click. Esc or right click: cancel."
	api.notify(hint, "info", 2.5)


func cancel_pick() -> void:
	if _pick_id < 0:
		return
	_pick_id = -1
	_pick_btn = ""
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _pick_step() -> void:
	if _pick_id < 0:
		return
	if node_of(_pick_id) == null or not selected.has(_pick_id) or _game_sig != "" or not alive(_pick_id):
		cancel_pick()
		return
	var cmd = _cmd()
	var pm = cmd.get("_pointer_marks") if cmd != null else null
	if typeof(pm) == TYPE_OBJECT and pm != null and is_instance_valid(pm) and pm.has_method("offer"):
		pm.offer(POINTER_ATTACK)


# A mouse press while picking. True: it was the pick's (handled).
func _pick_input(e: InputEvent) -> bool:
	var p: Vector2 = e.position
	if e.button_index == MOUSE_BUTTON_RIGHT:
		cancel_pick()
		get_viewport().set_input_as_handled()
		return true
	if e.button_index != MOUSE_BUTTON_LEFT or _over_our_ui(p) or _over_game_ui(p):
		return false
	get_viewport().set_input_as_handled()
	var n = node_of(_pick_id)
	var ctx := _ctx(p)
	if n == null or ctx.is_empty():
		cancel_pick()
		return true
	var msg = call_spec(_pick_id, "on_pick", [n, _pick_btn, ctx], "")
	if typeof(msg) == TYPE_STRING and msg != "":
		api.notify(msg, "info", 2.5)
		cancel_pick()
	else:
		api.notify("No target there. Esc or right click: cancel.", "info", 1.5)
	return true


# While picking: brackets on the target under the cursor (the type's
# pick_mark), and a word by the cursor.
func _draw_pick(cam) -> void:
	var n = node_of(_pick_id)
	if n == null:
		return
	var m: Vector2 = fx.get_local_mouse_position()
	var f: Font = look.font
	fx.draw_string(f, m + Vector2(16, 26), "TARGET  ·  ESC", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(look.BAD, 0.9))
	if not (spec_of(_pick_id).get("pick_mark") is Callable):
		return
	var at = call_spec(_pick_id, "pick_mark", [n, _pick_btn, _ctx(get_viewport().get_mouse_position())], Vector3.INF)
	if not (at is Vector3) or at == Vector3.INF or cam.is_position_behind(at):
		return
	var c: Vector2 = cam.unproject_position(at)
	var r := 16.0
	var k := 6.0
	var col := Color(look.BAD, 0.95)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var corner := c + Vector2(sx * r, sy * r)
			fx.draw_line(corner, corner - Vector2(sx * k, 0), col, 2.0)
			fx.draw_line(corner, corner - Vector2(0, sy * k), col, 2.0)


func warn_once(key: String, msg: String) -> void:
	if _warned.has(key):
		return
	_warned[key] = true
	api.log_warn(msg)
