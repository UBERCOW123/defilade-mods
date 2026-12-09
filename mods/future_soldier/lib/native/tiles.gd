extends Control
# Native units: roster tiles (lib/native/units.gd). One tile per unit of a
# type with "tile", laid on the game roster's grid (unit_roster.gd STEP,
# KIND_GAP, LEFT, TOP, ROOM) after its last vehicle tile, or on a new row
# under it; each type starts after a KIND_GAP like the game's kinds. Drawn by
# look.plate(), the same painter as the world marks.
#
# The tiles are our own Controls: the roster rebuilds its _items every 0.25 s
# and would drop anything put among them. If the UI probe shows the game's
# _Item can be fed a mod entry, plate() is where that switch goes.

var hub = null
var _tiles: Array = []   # [Control, node instance id]
var _bottom := 0.0


func setup(h) -> void:
	hub = h
	name = "Tiles"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func sync() -> void:
	var ids: Array = hub.ids_with("tile")
	var same: bool = ids.size() == _tiles.size()
	if same:
		for i in ids.size():
			if _tiles[i][1] != ids[i]:
				same = false
				break
	if not same:
		for it in _tiles:
			it[0].queue_free()
		_tiles.clear()
		for id in ids:
			var t := Control.new()
			t.custom_minimum_size = hub.look.TILE
			t.size = hub.look.TILE
			t.mouse_filter = Control.MOUSE_FILTER_STOP
			t.draw.connect(_draw_tile.bind(t, id))
			t.gui_input.connect(_tile_input.bind(id))
			add_child(t)
			_tiles.append([t, id])
	for it in _tiles:
		var tip = hub.call_spec(it[1], "tip", [hub.node_of(it[1])], "")
		it[0].tooltip_text = str(tip) if tip != null else ""
	_place()
	visible = not _tiles.is_empty()


func redraw() -> void:
	for it in _tiles:
		it[0].queue_redraw()


# Tile index under a screen point (-1: none).
func at(p: Vector2) -> int:
	if not visible:
		return -1
	for it in _tiles:
		if it[0].get_global_rect().has_point(p):
			return it[1]
	return -1


func bottom() -> float:
	return _bottom


func _place() -> void:
	var L = hub.look
	var ros = _roster()
	var items: Array = []
	if ros != null and typeof(ros.get("_items")) == TYPE_ARRAY:
		for it in ros.get("_items"):
			if is_instance_valid(it) and it is Control and it.is_visible_in_tree():
				items.append(it)
	var at := Vector2(L.LEFT, L.TOP)
	var low: float = L.TOP - L.STEP.y
	var has_veh := false
	var last := Vector2.ZERO
	var has_any := false
	for it in items:
		var p: Vector2 = it.global_position
		low = maxf(low, p.y)
		var e = it.get("e")
		var veh: bool = typeof(e) == TYPE_DICTIONARY and e.get("hull") != null
		if veh:
			if not has_veh or p.y > last.y or (is_equal_approx(p.y, last.y) and p.x > last.x):
				last = p
			has_veh = true
		has_any = true
	if has_veh:
		at = last + Vector2(L.STEP.x + L.KIND_GAP, 0)
	elif has_any:
		at = Vector2(L.LEFT, low + L.STEP.y)
	_bottom = low + L.TILE.y if has_any else 0.0
	var prev_type := ""
	for i in _tiles.size():
		var t: String = str(hub.units[_tiles[i][1]]["type"]) if hub.units.has(_tiles[i][1]) else ""
		if i > 0 and t != prev_type:
			at.x += L.KIND_GAP
		prev_type = t
		if at.x + L.TILE.x > L.LEFT + L.ROOM:
			at = Vector2(L.LEFT, at.y + L.STEP.y)
		_tiles[i][0].position = at
		_bottom = maxf(_bottom, at.y + L.TILE.y)
		at.x += L.STEP.x
	if ros != null and ros.has_method("used_rect"):
		var r = ros.used_rect()
		if typeof(r) == TYPE_RECT2 and r.size.y > 1.0:
			_bottom = maxf(_bottom, r.end.y)


func _roster():
	var cmd = hub._cmd()
	var ro = cmd.get("_unit_roster") if cmd != null else null
	if typeof(ro) == TYPE_OBJECT and ro != null and is_instance_valid(ro):
		return ro
	return null


func _tile_input(e: InputEvent, id: int) -> void:
	if not (e is InputEventMouseButton) or not e.pressed:
		return
	if e.button_index == MOUSE_BUTTON_LEFT:
		hub.click_unit(id, e.shift_pressed)
		accept_event()
	elif e.button_index == MOUSE_BUTTON_RIGHT:
		accept_event()


func _draw_tile(t: Control, id: int) -> void:
	if hub.node_of(id) == null:
		return
	var r := Rect2(Vector2.ZERO, t.size)
	var hot: bool = r.has_point(t.get_local_mouse_position())
	hub.look.plate(t, r, hub.icon_of(id), hub.tile_vm(id), hub.is_selected(id), hot)
