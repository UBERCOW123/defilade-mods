extends Button
# The FUTURE INFANTRY card in the buy menu's Infantry tab.
#
# The game's cards come from fixed tool lists a mod can't extend, so this is
# our own card placed beside them. It is built like the game's card (a
# Button with an image, a training clock and a face, and the same fields:
# label, cost, men, ok, why, state, progress, seconds...) so the game's own
# UI look (sidebar._look: dress_card, update_card, draw_card, draw_clock)
# styles and draws it exactly like its neighbours. If that look is missing,
# the card draws a close copy itself.
#
# Left click emits buy, right click emits cancel (last queued squad).

signal buy
signal cancel
signal diag(text: String)

# Same fields as the game's card (rts_sidebar ProductionCard), read by the look.
var tool := 67               # rifle squad: closest stock card, used only for styling
var has_queue := true
var label := ""
var cost := 0
var men := 9
var texture = null
var ok := true
var why := ""
var short_supply := false
var state := "ready"
var queued_count := 0
var is_front := false
var running := false
var progress := 0.0
var seconds := 0
var roll := ""
var current_words := ""
var is_unit := true
var men_line := ""
var _image: TextureRect = null
var _clock: Control = null
var _face: Control = null
var _look = null
var _sig: Array = []

var _native := false         # drawn by the game's look
var _note := ""
var _count := ""             # "1/3" for the tooltip
var _mod_text := false       # draw the text ourselves even with the game look
var _diag_sent := false
var _ref = null
var _click_logged := false
var count_word := "Future Infantry squads"   # tooltip: "<count_word>: 1/3"


func build(tex, title: String, note: String, look, ref_card) -> void:
	name = "FutureInfantryCard"
	label = title
	texture = tex
	_note = note
	tooltip_text = note
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	clip_contents = false
	_ref = ref_card
	if ref_card != null:
		custom_minimum_size = ref_card.custom_minimum_size
		size_flags_horizontal = ref_card.size_flags_horizontal
		size_flags_vertical = ref_card.size_flags_vertical
		if custom_minimum_size.y < 16.0:
			custom_minimum_size.y = maxf(ref_card.size.y, 73.0)

	_image = TextureRect.new()
	_image.texture = tex
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_full(_image)
	_clock = Control.new()
	_full(_clock)
	_face = Control.new()
	_full(_face)
	if ref_card != null:
		_copy_child_layout(ref_card)
	_clock.draw.connect(_draw_clock)
	_face.draw.connect(_draw_face)

	_look = look
	_native = look != null and typeof(look) == TYPE_OBJECT and look.has_method("draw_card")
	if _native and look.has_method("dress_card"):
		look.dress_card(self)
	if not _native:
		_fallback_style(ref_card)
	# the game's look may set its cards to ignore the mouse (the sidebar clicks
	# them itself); ours must take it for hover and the GUI fallback
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process_input(true)
	mouse_entered.connect(_restyle)
	mouse_exited.connect(_restyle)


func uses_game_look() -> bool:
	return _native


func set_texture(tex) -> void:
	texture = tex
	_image.texture = tex


# locked: reason text, "" when buyable. cap <= 0: no limit. progress: 0..1 of the squad training
# now, < 0 when nothing trains. queued: squads paid for and waiting.
func set_state(price: int, affordable: bool, locked: String, p: float, secs_left: int, queued: int, active: int, cap: int) -> void:
	cost = price
	running = p >= 0.0
	progress = clampf(p, 0.0, 1.0) if running else 0.0
	seconds = secs_left
	queued_count = queued
	short_supply = false
	why = ""
	if locked != "":
		ok = false
		why = locked.to_upper()
		state = "locked"
	elif cap > 0 and active + queued >= cap and not running:
		ok = false
		why = "LIMIT %d/%d" % [active + queued, cap]
		state = "ready"
	else:
		ok = affordable
		state = "training" if running else "ready"
	if cap > 0:
		_count = "%d/%d" % [active + queued, cap]
	else:
		_count = str(active + queued)
	var sig := [cost, ok, why, state, running, snappedf(progress, 0.01), seconds, queued_count, _count]
	if sig == _sig:
		return
	_sig = sig
	tooltip_text = "%s\n\n%s: %s" % [_note, count_word, _count]
	if running:
		tooltip_text += "\nTraining: %d s left%s" % [seconds, ("  (+%d queued)" % (queued_count - 1)) if queued_count > 1 else ""]
	_restyle()


# Clicks are caught in _input, not _gui_input (v0.14): in v0.13 the card
# showed but clicks never reached it. Most likely the game's sidebar takes
# clicks over its panel in its own _input and marks them handled, so no GUI
# event arrives. The card sits under the sidebar in the tree, so its _input
# runs first whatever blocks the GUI path; it takes only clicks on its rect.
func _input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton) or not e.pressed:
		return
	if e.button_index != MOUSE_BUTTON_LEFT and e.button_index != MOUSE_BUTTON_RIGHT:
		return
	if not is_visible_in_tree() or size.x < 1.0:
		return
	var layer = get_canvas_layer_node()
	if layer != null and not layer.visible:
		return   # sidebar hidden (HUD off)
	var r: Rect2 = get_global_transform_with_canvas() * Rect2(Vector2.ZERO, size)
	if not r.has_point(e.position):
		return
	get_viewport().set_input_as_handled()
	if not _click_logged:
		_click_logged = true
		diag.emit("buy card '%s' clicked (caught in _input)" % label)
	if e.button_index == MOUSE_BUTTON_LEFT:
		buy.emit()
	else:
		cancel.emit()


# Fallback if a click still arrives as a GUI event (the _input above marks
# its clicks handled, so the two never both fire).
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			buy.emit()
			accept_event()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			cancel.emit()
			accept_event()


func _restyle() -> void:
	if _native and _look.has_method("update_card"):
		_look.update_card(self)
	elif not _native:
		modulate = Color(1.12, 1.12, 1.12) if is_hovered() else Color(1, 1, 1)
		_image.modulate = Color(1, 1, 1) if ok or running else Color(0.55, 0.55, 0.55)
	_face.queue_redraw()
	_clock.queue_redraw()


func _draw_face() -> void:
	if not _diag_sent and _face.size.x > 1.0:
		_send_diag()
	if _native and not _mod_text:
		_look.draw_card(_face, self)
		return
	# Our copy of the game's card face (as on RIFLE SQUAD): "275 [crates] 9
	# [man]" along the top in white, the name in small spaced capitals at the
	# bottom left. Uses the game's own font and man glyph when it can.
	var w: float = _face.size.x
	var h: float = _face.size.y
	var big: Font = _font(700, 14, 0.0, true)
	var small: Font = _font(600, 10, 0.12, false)
	var top := Color(1, 1, 1) if ok or running else Color(1.0, 0.62, 0.25)
	var x := 6.0
	var y := 17.0
	var txt := _thousands(cost)
	_text(big, Vector2(x, y), txt, 14, top)
	x += big.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 4.0
	_crates(Vector2(x, y - 9.0), top)
	x += 14.0
	txt = "%d" % men
	_text(big, Vector2(x, y), txt, 14, Color(1, 1, 1))
	x += big.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 3.0
	if _native and _look.has_method("draw_man"):
		_look.draw_man(_face, Vector2(x + 4.0, y), 11.0, Color(1, 1, 1))
	else:
		_man(Vector2(x + 4.0, y), Color(1, 1, 1))
	var word := why if why != "" else label
	var col := Color(0.62, 0.68, 0.74) if why == "" else Color(1.0, 0.62, 0.25)
	_text(small, Vector2(6, h - 7), _spaced(word), 10, col, w - 10)


func _font(weight: int, opsz: int, track: float, tnum: bool) -> Font:
	if _native and _look.has_method("inter"):
		var f = _look.inter(weight, opsz, track, tnum)
		if f is Font:
			return f
	return get_theme_default_font()


func _text(f: Font, at: Vector2, t: String, px: int, col: Color, width: float = -1.0) -> void:
	_face.draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, width, px, 4, Color(0, 0, 0, 0.75))
	_face.draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, width, px, col)


# Letter spacing for the default font (the game's font is tracked already).
func _spaced(t: String) -> String:
	if _native and _look.has_method("inter"):
		return t
	var out := ""
	for i in t.length():
		out += t[i] + (" " if i < t.length() - 1 else "")
	return out


# Small stacked-crates glyph after the price.
func _crates(o: Vector2, col: Color) -> void:
	var sh := Color(0, 0, 0, 0.7)
	for r in [Rect2(o + Vector2(0, 4), Vector2(5, 5)), Rect2(o + Vector2(5, 4), Vector2(5, 5)), Rect2(o + Vector2(2.5, -1), Vector2(5, 5))]:
		_face.draw_rect(r.grow(1.0), sh, false, 1.0)
		_face.draw_rect(r, col, false, 1.2)


# Small standing-man glyph after the head count.
func _man(foot: Vector2, col: Color) -> void:
	_face.draw_circle(foot + Vector2(0, -9.5), 1.8, col)
	_face.draw_line(foot + Vector2(0, -7.5), foot + Vector2(0, -3.5), col, 2.4)
	_face.draw_line(foot + Vector2(0, -3.5), foot + Vector2(-1.5, 0), col, 1.4)
	_face.draw_line(foot + Vector2(0, -3.5), foot + Vector2(1.5, 0), col, 1.4)


func _draw_clock() -> void:
	if not running:
		return
	if _native and _look.has_method("draw_clock"):
		_look.draw_clock(_clock, progress, queued_count > 0, running)
		return
	var r := Rect2(Vector2.ZERO, _clock.size)
	_clock.draw_rect(r, Color(0, 0, 0, 0.45))
	_clock.draw_rect(Rect2(0, r.size.y - 3, r.size.x * progress, 3), Color(0.9, 0.9, 0.9, 0.9))
	var f: Font = get_theme_default_font()
	_clock.draw_string(f, Vector2(0, r.size.y * 0.5 + 5), "%ds" % seconds, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, Color(1, 1, 1))


# The game card's image layout. (v0.5.1 also copied the clock/face layout,
# but the game sizes those in code, so ours came out 0x0 and the text never
# showed: they stay full-card now.)
func _copy_child_layout(ref) -> void:
	for c in ref.get_children():
		if c is TextureRect:
			_image.anchor_left = c.anchor_left
			_image.anchor_top = c.anchor_top
			_image.anchor_right = c.anchor_right
			_image.anchor_bottom = c.anchor_bottom
			_image.offset_left = c.offset_left
			_image.offset_top = c.offset_top
			_image.offset_right = c.offset_right
			_image.offset_bottom = c.offset_bottom
			_image.expand_mode = c.expand_mode
			_image.stretch_mode = c.stretch_mode
			return


func set_mod_text(on: bool) -> void:
	if on == _mod_text:
		return
	_mod_text = on
	_face.queue_redraw()


func _send_diag() -> void:
	_diag_sent = true
	var t := "buy card: card %s, face %s, clock %s, text by %s" % [str(size), str(_face.size), str(_clock.size), "the game's look" if _native and not _mod_text else "the mod"]
	if _ref != null and is_instance_valid(_ref):
		var kids := []
		for c in _ref.get_children():
			if c is Control:
				kids.append("%s %s anchors(%.1f,%.1f,%.1f,%.1f)" % [c.get_class(), str(c.size), c.anchor_left, c.anchor_top, c.anchor_right, c.anchor_bottom])
		t += " | game card %s: %s" % [str(_ref.size), "; ".join(kids)]
	diag.emit(t)


func _fallback_style(ref) -> void:
	if ref == null:
		return
	for s in ["normal", "hover", "pressed", "disabled", "focus"]:
		if ref.has_theme_stylebox(s):
			add_theme_stylebox_override(s, ref.get_theme_stylebox(s))


func _full(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)


func _thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out
