extends Control
# In-game tactics panel ("eagle eye"): shows while Future Infantry men are
# selected, so the squad's posture is set without the mod menu.
#
#   OVERWATCH    gun team (M250s, M7s) take high / window posts over the enemy
#   STANDOFF     the whole unit fights from outside the 5.56 rifle's reach
#   GARRISON     the whole unit occupies the best building in view
#   SMOKE MOVES  screen exposed crossings with smoke before moving
#
# Standoff and garrison exclude each other. Switching a posture off hands the
# men back to the game's squad AI. Drag the header to move the panel (kept in
# out/panel_pos.txt). Drawn with the game's own HUD pane/tile style
# (res://scripts/ui/hud_look.gd) when its helpers are static, else a close copy.

const HUD_LOOK_PATH := "res://scripts/ui/hud_look.gd"
const W := 300.0
const HEAD_H := 24.0
const ROW_H := 26.0
const GAP := 4.0
const PAD := 8.0
const CHIPS := [["overwatch", "OVERWATCH"], ["standoff", "STANDOFF"], ["garrison", "GARRISON"], ["smoke", "SMOKE MOVES"]]

var api = null
var posture = null
var unit_idx := -1
var lines: Array = []          # info lines under the chips
var _look = null               # game's hud_look script, when usable
var _hover := -1
var _drag := false
var _drag_from := Vector2.ZERO
var _offset := Vector2(316, -150)
var _font: Font = null


func setup(a, posture_layer) -> void:
	api = a
	posture = posture_layer
	name = "FutureInfantryPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_font = ThemeDB.fallback_font
	var p := _read_pos()
	if p.contains(","):
		var xy: PackedStringArray = p.split(",")
		_offset = Vector2(float(xy[0]), float(xy[1]))
	_look = _static_look()


# hud_look.gd helpers take the canvas as an argument; use them only if they
# are static functions (calling an instance method on the script would fail).
func _static_look():
	var s = load(HUD_LOOK_PATH)
	if s == null or not (s is Script):
		return null
	var need := {"pane": false, "tile": false}
	for m in s.get_script_method_list():
		if need.has(m["name"]) and (int(m.get("flags", 0)) & METHOD_FLAG_STATIC) != 0:
			need[m["name"]] = true
	for k in need:
		if not need[k]:
			return null
	return s


func show_unit(idx: int, info: Array) -> void:
	unit_idx = idx
	lines = info
	visible = idx >= 0
	if not visible:
		return
	var h := HEAD_H + PAD + 2.0 * (ROW_H + GAP) + 16.0 * float(lines.size()) + PAD
	size = Vector2(W, h)
	var vp := get_viewport_rect().size
	position = Vector2(clampf(_offset.x, 0.0, vp.x - W), clampf(vp.y + _offset.y - h, 0.0, vp.y - h))
	queue_redraw()


func _chip_rects() -> Array:
	var out := []
	var cw := (W - 2.0 * PAD - GAP) / 2.0
	for i in range(CHIPS.size()):
		var col := i % 2
		var row := i / 2
		out.append(Rect2(PAD + col * (cw + GAP), HEAD_H + PAD + row * (ROW_H + GAP), cw, ROW_H))
	return out


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if _drag:
			var vp := get_viewport_rect().size
			var np: Vector2 = position + (e.position - _drag_from)
			position = np
			_offset = Vector2(np.x, np.y + size.y - vp.y)
			accept_event()
			return
		var h := _chip_at(e.position)
		if h != _hover:
			_hover = h
			queue_redraw()
	elif e is InputEventMouseButton:
		if e.button_index != MOUSE_BUTTON_LEFT:
			accept_event()
			return
		if e.pressed and e.position.y < HEAD_H:
			_drag = true
			_drag_from = e.position
		elif not e.pressed and _drag:
			_drag = false
			_save_pos("%d,%d" % [int(_offset.x), int(_offset.y)])
		elif e.pressed:
			var i := _chip_at(e.position)
			if i >= 0:
				_toggle(CHIPS[i][0])
		accept_event()


func _chip_at(p: Vector2) -> int:
	var rs := _chip_rects()
	for i in range(rs.size()):
		if rs[i].has_point(p):
			return i
	return -1


func _toggle(k: String) -> void:
	if posture == null or unit_idx < 0:
		return
	var sw: Dictionary = posture.unit(unit_idx)
	var on := not bool(sw[k])
	sw[k] = on
	if on and k == "standoff":
		sw["garrison"] = false
	if on and k == "garrison":
		sw["standoff"] = false
	if not on and k != "smoke":
		posture.drop_unit(unit_idx)
	if api.has_method("notify"):
		api.notify("Future Infantry %d: %s %s" % [unit_idx + 1, k.to_upper(), "on" if on else "off"], "info", 1.5)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover != -1:
		_hover = -1
		queue_redraw()


func _draw() -> void:
	if unit_idx < 0 or posture == null:
		return
	var r := Rect2(Vector2.ZERO, size)
	if _look != null:
		_look.pane(self, r, 1.0, false)
	else:
		draw_rect(r, Color(0.07, 0.08, 0.09, 0.9))
		draw_rect(r, Color(0.55, 0.62, 0.66, 0.55), false, 1.0)
	draw_string(_font, Vector2(PAD, 17), "FUTURE INFANTRY %d  ·  EAGLE EYE" % (unit_idx + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.62, 0.82, 1.0))
	draw_line(Vector2(PAD, HEAD_H), Vector2(W - PAD, HEAD_H), Color(1, 1, 1, 0.12), 1.0)
	var sw: Dictionary = posture.unit(unit_idx)
	var rs := _chip_rects()
	for i in range(CHIPS.size()):
		var on := bool(sw[CHIPS[i][0]])
		var rr: Rect2 = rs[i]
		if _look != null:
			_look.tile(self, rr, 2 if on else (4 if i == _hover else 0))
		else:
			var fill := Color(0.16, 0.36, 0.52, 0.95) if on else Color(0.14, 0.15, 0.17, 0.95)
			if i == _hover:
				fill = fill.lightened(0.12)
			draw_rect(rr, fill)
			draw_rect(rr, Color(1, 1, 1, 0.18), false, 1.0)
		var ink := Color(0.95, 0.97, 1.0) if on else Color(0.68, 0.7, 0.72)
		draw_string(_font, Vector2(rr.position.x, rr.position.y + 17), CHIPS[i][1], HORIZONTAL_ALIGNMENT_CENTER, rr.size.x, 12, ink)
	var y := HEAD_H + PAD + 2.0 * (ROW_H + GAP) + 12.0
	for ln in lines:
		draw_string(_font, Vector2(PAD, y), str(ln), HORIZONTAL_ALIGNMENT_LEFT, W - 2.0 * PAD, 11, Color(0.72, 0.76, 0.8))
		y += 16.0


func _pos_path() -> String:
	return api.mod_dir.path_join("out").path_join("panel_pos.txt")


func _read_pos() -> String:
	if not FileAccess.file_exists(_pos_path()):
		return ""
	return FileAccess.get_file_as_string(_pos_path()).strip_edges()


func _save_pos(t: String) -> void:
	DirAccess.make_dir_recursive_absolute(api.mod_dir.path_join("out"))
	var f := FileAccess.open(_pos_path(), FileAccess.WRITE)
	if f != null:
		f.store_string(t)
