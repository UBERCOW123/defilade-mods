extends Control
# In-game tactics panel ("eagle eye"): shows on the left of the screen while
# Future Infantry men are selected, so the squad's posture is set without the
# mod menu. One setting per game squad: two squads can run different
# postures; merging them in the game's squad UI gives them one.
#
#   AUTO         the squad picks its own posture (see lib/posture.gd); the
#                switches below then light up to show what it chose
#   OVERWATCH    gun team (M250s, M7s) take high / window posts over the enemy
#   STANDOFF     the squad fights from outside the 5.56 rifle's reach
#   GARRISON     the squad occupies the best building in view
#   SMOKE MOVES  screen exposed crossings with smoke before moving
#
# Clicking a posture switches AUTO off; clicking AUTO clears the manual ones.
# Standoff and garrison exclude each other. Drag the header to move the panel
# (kept in out/panel_pos2.txt). Drawn with the game's own HUD pane/tile style
# (res://scripts/ui/hud_look.gd) when its helpers are static, else a close copy.

const HUD_LOOK_PATH := "res://scripts/ui/hud_look.gd"
const W := 236.0   # v0.13: wider for the flank watch lines
const HEAD_H := 40.0
const ROW_H := 34.0
const GAP := 5.0
const PAD := 8.0
const LINE_H := 15.0
const CHIPS := [["auto", "AUTO"], ["overwatch", "OVERWATCH"], ["standoff", "STANDOFF"], ["garrison", "GARRISON"], ["smoke", "SMOKE MOVES"]]
const TIPS := {"auto": "Squad picks its own posture", "overwatch": "Guns to high posts", "standoff": "Fight from out of their range",
	"garrison": "Hold the best building", "smoke": "Smoke before exposed moves"}

# hud_look tile states
const T_PLAIN := 0
const T_ON := 2
const T_HOLD := 3
const T_HOT := 4

var api = null
var posture = null
var key := 0                   # squad key (posture.key_of)
var title := ""
var lines: Array = []          # info lines under the switches
var _look = null               # game's hud_look script, when usable
var _hover := -1
var _drag := false
var _drag_from := Vector2.ZERO
var _pos := Vector2(-1, -1)    # top-left, screen pixels (-1: default spot)
var _font: Font = null
var _shown := false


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
		_pos = Vector2(float(xy[0]), float(xy[1]))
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


func hide_panel() -> void:
	_shown = false
	visible = false


func show_squad(k: int, head: String, info: Array) -> void:
	key = k
	title = head
	lines = info
	_shown = true
	visible = true
	var h := HEAD_H + float(CHIPS.size()) * (ROW_H + GAP) + PAD + LINE_H * float(lines.size()) + PAD
	size = Vector2(W, h)
	var vp := get_viewport_rect().size
	var at := _pos if _pos.x >= 0.0 else Vector2(12.0, vp.y * 0.26)
	position = Vector2(clampf(at.x, 0.0, maxf(0.0, vp.x - W)), clampf(at.y, 0.0, maxf(0.0, vp.y - h)))
	queue_redraw()


func _chip_rect(i: int) -> Rect2:
	return Rect2(PAD, HEAD_H + float(i) * (ROW_H + GAP), W - 2.0 * PAD, ROW_H)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if _drag:
			position += e.position - _drag_from
			_pos = position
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
		if e.pressed and e.position.y < HEAD_H - 6.0:
			_drag = true
			_drag_from = e.position
		elif not e.pressed and _drag:
			_drag = false
			_save_pos("%d,%d" % [int(_pos.x), int(_pos.y)])
		elif e.pressed:
			var i := _chip_at(e.position)
			if i >= 0:
				_toggle(CHIPS[i][0])
		accept_event()


func _chip_at(p: Vector2) -> int:
	for i in range(CHIPS.size()):
		if _chip_rect(i).has_point(p):
			return i
	return -1


func _toggle(k: String) -> void:
	if posture == null or not _shown:
		return
	var sw: Dictionary = posture.unit(key)
	var on := not bool(sw[k])
	sw[k] = on
	if k == "auto" and on:
		for m in ["overwatch", "standoff", "garrison"]:
			sw[m] = false
	elif k != "smoke" and k != "auto" and on:
		sw["auto"] = false
		if k == "standoff":
			sw["garrison"] = false
		if k == "garrison":
			sw["standoff"] = false
	if k != "smoke":
		posture.drop_unit(key)
	if api.has_method("notify"):
		api.notify("%s: %s %s" % [title, CHIPS[_index(k)][1], "on" if on else "off"], "info", 1.5)
	queue_redraw()


func _index(k: String) -> int:
	for i in range(CHIPS.size()):
		if CHIPS[i][0] == k:
			return i
	return 0


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover != -1:
		_hover = -1
		queue_redraw()


func _draw() -> void:
	if not _shown or posture == null:
		return
	var r := Rect2(Vector2.ZERO, size)
	if _look != null:
		_look.pane(self, r, 1.0, false)
	else:
		draw_rect(r, Color(0.07, 0.08, 0.09, 0.9))
		draw_rect(r, Color(0.55, 0.62, 0.66, 0.55), false, 1.0)
	draw_string(_font, Vector2(PAD, 16), "EAGLE EYE", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.55, 0.7, 0.85))
	draw_string(_font, Vector2(PAD, 32), title, HORIZONTAL_ALIGNMENT_LEFT, W - 2.0 * PAD, 13, Color(0.75, 0.88, 1.0))
	var sw: Dictionary = posture.unit(key)
	var auto_on := bool(sw.get("auto", false))
	var pick: Dictionary = posture.picked.get(key, {})
	for i in range(CHIPS.size()):
		var k: String = CHIPS[i][0]
		var on := bool(sw.get(k, false))
		var by_auto := auto_on and k in ["overwatch", "standoff", "garrison"] and bool(pick.get(k, false))
		var rr := _chip_rect(i)
		var state := T_ON if on else (T_HOLD if by_auto else (T_HOT if i == _hover else T_PLAIN))
		if _look != null:
			_look.tile(self, rr, state)
		else:
			var fill := Color(0.16, 0.36, 0.52, 0.95) if on else (Color(0.2, 0.27, 0.32, 0.95) if by_auto else Color(0.14, 0.15, 0.17, 0.95))
			if i == _hover:
				fill = fill.lightened(0.12)
			draw_rect(rr, fill)
			draw_rect(rr, Color(1, 1, 1, 0.18), false, 1.0)
		var ink := Color(0.95, 0.97, 1.0) if on else (Color(0.82, 0.88, 0.95) if by_auto else Color(0.64, 0.66, 0.68))
		_icon(k, rr.position + Vector2(17, rr.size.y * 0.5), ink)
		draw_string(_font, rr.position + Vector2(34, 15), CHIPS[i][1], HORIZONTAL_ALIGNMENT_LEFT, rr.size.x - 38.0, 12, ink)
		var sub: String = "auto picked" if by_auto else str(TIPS[k])
		draw_string(_font, rr.position + Vector2(34, 28), sub, HORIZONTAL_ALIGNMENT_LEFT, rr.size.x - 38.0, 9, Color(ink.r, ink.g, ink.b, 0.6))
	var y := HEAD_H + float(CHIPS.size()) * (ROW_H + GAP) + PAD + 4.0
	for ln in lines:
		var ink := Color(0.72, 0.76, 0.8)
		var t := str(ln)
		if t.begins_with("FLANK"):
			ink = Color(0.55, 0.8, 1.0)
		elif t.begins_with("  !"):
			ink = Color(1.0, 0.68, 0.1)   # the overlay's flanker orange
		draw_string(_font, Vector2(PAD, y), t, HORIZONTAL_ALIGNMENT_LEFT, W - 2.0 * PAD, 10, ink)
		y += LINE_H


# Small line icons, centred on c.
func _icon(k: String, c: Vector2, col: Color) -> void:
	match k:
		"auto":   # circular arrow with an A
			draw_arc(c, 8.0, 0.6, TAU - 0.4, 18, col, 1.6)
			draw_line(c + Vector2(8, -3), c + Vector2(8, 2), col, 1.6)
			draw_line(c + Vector2(8, -3), c + Vector2(4, -1), col, 1.6)
			draw_line(c + Vector2(-3, 4), c + Vector2(0, -4), col, 1.4)
			draw_line(c + Vector2(0, -4), c + Vector2(3, 4), col, 1.4)
			draw_line(c + Vector2(-1.6, 1), c + Vector2(1.6, 1), col, 1.2)
		"overwatch":   # eye
			var pts := PackedVector2Array()
			for j in range(13):
				var a := PI * float(j) / 12.0
				pts.append(c + Vector2(-cos(a) * 9.0, -sin(a) * 5.0))
			for j in range(13):
				var a := PI * float(j) / 12.0
				pts.append(c + Vector2(cos(a) * 9.0, sin(a) * 5.0))
			draw_polyline(pts, col, 1.5)
			draw_circle(c, 2.6, col)
		"standoff":   # range bar with arrows out
			draw_line(c + Vector2(-9, 0), c + Vector2(9, 0), col, 1.5)
			draw_line(c + Vector2(-9, 0), c + Vector2(-5, -3), col, 1.5)
			draw_line(c + Vector2(-9, 0), c + Vector2(-5, 3), col, 1.5)
			draw_line(c + Vector2(9, 0), c + Vector2(5, -3), col, 1.5)
			draw_line(c + Vector2(9, 0), c + Vector2(5, 3), col, 1.5)
			draw_line(c + Vector2(-10, -6), c + Vector2(-10, 6), col, 1.5)
			draw_line(c + Vector2(10, -6), c + Vector2(10, 6), col, 1.5)
		"garrison":   # house with a window
			var h := PackedVector2Array([c + Vector2(-8, 8), c + Vector2(-8, -1), c + Vector2(0, -8), c + Vector2(8, -1), c + Vector2(8, 8), c + Vector2(-8, 8)])
			draw_polyline(h, col, 1.5)
			draw_rect(Rect2(c + Vector2(-3, 0), Vector2(6, 5)), col, false, 1.3)
		"smoke":   # cloud
			draw_arc(c + Vector2(-5, 2), 4.5, PI * 0.5, PI * 1.6, 10, col, 1.5)
			draw_arc(c + Vector2(0, -2), 5.0, PI * 1.0, PI * 2.0, 10, col, 1.5)
			draw_arc(c + Vector2(5, 2), 4.5, PI * 1.4, PI * 2.5, 10, col, 1.5)
			draw_line(c + Vector2(-5, 6.5), c + Vector2(5, 6.5), col, 1.5)


func _pos_path() -> String:
	return api.mod_dir.path_join("out").path_join("panel_pos2.txt")


func _read_pos() -> String:
	if not FileAccess.file_exists(_pos_path()):
		return ""
	return FileAccess.get_file_as_string(_pos_path()).strip_edges()


func _save_pos(t: String) -> void:
	DirAccess.make_dir_recursive_absolute(api.mod_dir.path_join("out"))
	var f := FileAccess.open(_pos_path(), FileAccess.WRITE)
	if f != null:
		f.store_string(t)
