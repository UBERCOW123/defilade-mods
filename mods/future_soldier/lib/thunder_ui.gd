extends Control
# Thunder selection (v0.18): a tile per Thunder in the game's unit roster
# (Main/Command/UnitRoster, unit_roster.gd). The tiles are the mod's own
# Controls (the roster rebuilds its _items every 0.25 s and would drop
# anything put among them), laid out on the roster's grid and drawn like its
# _Item tiles (air probe 2026-12-08, roster dump): 44 x 30, STEP 47 x 40,
# KIND_GAP 7 between kinds, LEFT 18, TOP 66, ROOM 348; the unit's white mark
# (the game's are res://Assets/UI/marks/<faction>/<fig>.png; ours is
# art/thunder_mark.png from tools/thunder_mark.py), count bottom left,
# strength bar in the side's colour. They join the vehicle row after the
# last vehicle tile, or start a row under the roster.
#
# The Thunder isn't a game unit, so it can't go into the game's own selection
# (command.selected_men / selected_vehicles); this is the mod's selection,
# made to behave the same way:
#
#   click tile           select that Thunder (shift: add); clears the game's
#                        selection so the two never mix
#   double-click tile    also centres the camera on it
#   right click (world)  selected Thunders: on an enemy vehicle = Hellfire;
#                        anywhere else = fly there and orbit
#   left click (world), Esc, or picking any game unit: deselect
#
# Selected Thunders get a ring and a line down to the point they orbit.
# Full-screen and click-through; only the tiles take the mouse.

# unit_roster.gd constants and its _Item size
const TILE := Vector2(44, 30)
const STEP := Vector2(47, 40)
const KIND_GAP := 7.0
const LEFT := 18.0
const TOP := 66.0
const ROOM := 348.0
const DOUBLE_MS := 380
# measured off the game's tiles (screen.png of the roster dump, UI scale 1.2)
const BG := Color(0.075, 0.078, 0.09, 0.84)
const MARK := Rect2(9, 2.5, 26, 16)
const BAR := Rect2(15, 23, 23, 2)
const SIDE := Color(0.24, 0.62, 1.0)       # the roster entry's "col" for our side

var api = null
var ctl = null          # lib/thunder.gd
var _tiles: Array = []  # [Control, body]
var _t := 0.0
var _last_click := {}   # body id -> ms
var _mark: Texture2D = null
var _bottom := 0.0      # lowest edge of the roster and our tiles (HUD text goes under)


func setup(a, controller) -> void:
	api = a
	ctl = controller
	name = "FIThunderUI"
	_mark = api.load_texture("art/thunder_mark.png")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if ctl == null:
		return
	_t -= delta
	if _t <= 0.0:
		_t = 0.25   # unit_roster.gd REFRESH
		_sync_tiles()
		_drop_if_game_selected()
	queue_redraw()
	for it in _tiles:
		it[0].queue_redraw()


func _sync_tiles() -> void:
	var live: Array = ctl.bodies.filter(func(b): return is_instance_valid(b))
	var same: bool = live.size() == _tiles.size()
	if same:
		for i in live.size():
			if not is_same(_tiles[i][1], live[i]):
				same = false
	if not same:
		for it in _tiles:
			it[0].queue_free()
		_tiles.clear()
		for b in live:
			var tile := Control.new()
			tile.custom_minimum_size = TILE
			tile.size = TILE
			tile.mouse_filter = Control.MOUSE_FILTER_STOP
			tile.tooltip_text = "%s (Thunder UAV)\nNumber: Hellfires left. Bar: hull. Orange line: fuel low.\nClick: select. Double-click: look at it.\nSelected, right click: on an enemy vehicle = Hellfire, elsewhere = orbit there." % b.callsign
			tile.draw.connect(_draw_tile.bind(tile, b))
			tile.gui_input.connect(_tile_input.bind(b))
			add_child(tile)
			_tiles.append([tile, b])
	_place()
	visible = not _tiles.is_empty()


# Lay our tiles on the roster's grid: after its last vehicle tile (with the
# gap the roster puts between kinds), else on a new row under it.
func _place() -> void:
	var ros = _roster()
	var items: Array = []
	if ros != null and typeof(ros.get("_items")) == TYPE_ARRAY:
		for it in ros.get("_items"):
			if is_instance_valid(it) and it is Control and it.is_visible_in_tree():
				items.append(it)
	var at := Vector2(LEFT, TOP)
	var low := TOP - STEP.y
	var has_veh := false
	var last_veh := Vector2.ZERO
	for it in items:
		var p: Vector2 = it.global_position
		low = maxf(low, p.y)
		var e = it.get("e")
		if typeof(e) == TYPE_DICTIONARY and e.get("hull") != null:
			if not has_veh or p.y > last_veh.y or (is_equal_approx(p.y, last_veh.y) and p.x > last_veh.x):
				last_veh = p
			has_veh = true
	if has_veh:
		at = last_veh + Vector2(STEP.x + KIND_GAP, 0)
	elif not items.is_empty():
		at = Vector2(LEFT, low + STEP.y)
	_bottom = low + TILE.y if not items.is_empty() else 0.0
	for i in _tiles.size():
		if at.x + TILE.x > LEFT + ROOM:
			at = Vector2(LEFT, at.y + STEP.y)
		_tiles[i][0].position = at
		_bottom = maxf(_bottom, at.y + TILE.y)
		at.x += STEP.x
	if ros != null and ros.has_method("used_rect"):
		var r = ros.used_rect()
		if typeof(r) == TYPE_RECT2 and r.size.y > 1.0:
			_bottom = maxf(_bottom, r.end.y)


func _roster():
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	var ro = cmd.get("_unit_roster") if cmd != null else null
	if typeof(ro) == TYPE_OBJECT and ro != null and is_instance_valid(ro):
		return ro
	return null


# Lowest edge of the roster with our tiles (0: nothing known).
func bottom() -> float:
	return _bottom


func _tile_input(e: InputEvent, b) -> void:
	if not (e is InputEventMouseButton) or not e.pressed:
		return
	if e.button_index == MOUSE_BUTTON_LEFT:
		var now := Time.get_ticks_msec()
		var id: int = b.get_instance_id()
		var dbl: bool = now - int(_last_click.get(id, -100000)) < DOUBLE_MS
		_last_click[id] = now
		_select(b, e.shift_pressed)
		if dbl:
			_look_at(b)
		accept_event()
	elif e.button_index == MOUSE_BUTTON_RIGHT:
		accept_event()


func _select(b, additive: bool) -> void:
	if not additive:
		ctl.selected.clear()
	if not ctl.selected.has(b):
		ctl.selected.append(b)
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd != null and cmd.has_method("select_units"):
		cmd.select_units([], [], false)


func _look_at(b) -> void:
	var g = api.get_game()
	var piv = g.get_node_or_null("CamPivot") if g != null else null
	if piv is Node3D:
		piv.global_position = Vector3(b.global_position.x, piv.global_position.y, b.global_position.z)


func _drop_if_game_selected() -> void:
	if ctl.selected.is_empty():
		return
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd == null:
		return
	for k in ["selected_men", "selected_vehicles"]:
		var l = cmd.get(k)
		if typeof(l) == TYPE_ARRAY and not l.is_empty():
			ctl.selected.clear()
			return


func _input(e: InputEvent) -> void:
	if ctl == null or ctl.selected.is_empty():
		return
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		ctl.selected.clear()
		get_viewport().set_input_as_handled()
		return
	if not (e is InputEventMouseButton) or not e.pressed:
		return
	if _over_tile(e.position):
		return
	if e.button_index == MOUSE_BUTTON_RIGHT:
		var cam = api.get_camera()
		if cam == null or not is_instance_valid(cam):
			return
		var o: Vector3 = cam.project_ray_origin(e.position)
		var dir: Vector3 = cam.project_ray_normal(e.position)
		var msg: String
		if ctl.vehicle_under(o, dir) != null:
			msg = ctl.order_hellfire(o, dir)
		else:
			msg = ctl.order_orbit(ctl.cursor_ground())
		api.notify(msg, "info", 2.5)
		get_viewport().set_input_as_handled()
	elif e.button_index == MOUSE_BUTTON_LEFT:
		ctl.selected.clear()   # the click goes on to the game (select something else)


func _over_tile(p: Vector2) -> bool:
	for it in _tiles:
		if it[0].get_global_rect().has_point(p):
			return true
	return false


# ---------------------------------------------------------------------------
# Drawing

func _draw_tile(tile: Control, b) -> void:
	if not is_instance_valid(b):
		return
	var r := Rect2(Vector2.ZERO, tile.size)
	var sel: bool = ctl.selected.has(b)
	var hot: bool = r.has_point(tile.get_local_mouse_position())
	tile.draw_rect(r, BG.lightened(0.12) if (sel or hot) else BG)
	if sel:
		tile.draw_rect(r.grow(-0.5), Color(SIDE, 0.95), false, 1.0)
	# the mark: bright while flying, dimmer parked, red when down
	var tint := Color(1, 1, 1, 0.95) if b.flying() else Color(1, 1, 1, 0.6)
	if not b.alive():
		tint = Color(1, 0.35, 0.3, 0.9)
	if _mark != null:
		var ts := Vector2(_mark.get_size())
		var k := minf(MARK.size.x / ts.x, MARK.size.y / ts.y)
		var dsz := ts * k
		tile.draw_texture_rect(_mark, Rect2(MARK.position + (MARK.size - dsz) * 0.5, dsz), false, tint)
	# count: Hellfires left in the bays
	var f: Font = get_theme_default_font()
	tile.draw_string(f, Vector2(4, 27.5), str(b.hellfires), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.86, 0.86, 0.86, 0.95))
	# strength bar (hull), in the side's colour like the roster's
	var hpk: float = clampf(b.hp / maxf(1.0, b.max_hp()), 0.0, 1.0)
	tile.draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * hpk, BAR.size.y)), SIDE if hpk > 0.4 else Color(1.0, 0.45, 0.3))
	# fuel: a hairline under the bar, only once it runs low
	var fuel: float = clampf(b.fuel / maxf(1.0, b.endurance()), 0.0, 1.0)
	if fuel < 0.35:
		tile.draw_rect(Rect2(BAR.position + Vector2(0, 3), Vector2(BAR.size.x * fuel, 1)), Color(1.0, 0.75, 0.3, 0.9))


func _draw() -> void:
	if ctl == null or ctl.selected.is_empty():
		return
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var col := Color(0.55, 0.9, 1.0, 0.9)
	for b in ctl.selected:
		if not is_instance_valid(b):
			continue
		var p: Vector3 = b.global_position
		if not cam.is_position_behind(p):
			var sp: Vector2 = cam.unproject_position(p)
			draw_arc(sp, 22.0, 0.0, TAU, 32, col, 2.0)
		var st: Vector3 = b.station
		if b.flying() and st != Vector3.INF and not cam.is_position_behind(st):
			var ss: Vector2 = cam.unproject_position(st)
			draw_arc(ss, 10.0, 0.0, TAU, 20, Color(col, 0.6), 1.5)
			if not cam.is_position_behind(p):
				draw_dashed_line(cam.unproject_position(p), ss, Color(col, 0.45), 1.0, 6.0)
