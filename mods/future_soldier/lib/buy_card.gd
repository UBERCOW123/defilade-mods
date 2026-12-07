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


func build(tex, title: String, note: String, look, ref_card) -> void:
	name = "FutureInfantryCard"
	label = title
	texture = tex
	_note = note
	tooltip_text = note
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	clip_contents = true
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
	mouse_entered.connect(_restyle)
	mouse_exited.connect(_restyle)


func uses_game_look() -> bool:
	return _native


func set_texture(tex) -> void:
	texture = tex
	_image.texture = tex


# locked: reason text, "" when buyable. progress: 0..1 of the squad training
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
	elif active + queued >= cap and not running:
		ok = false
		why = "LIMIT %d/%d" % [active + queued, cap]
		state = "ready"
	else:
		ok = affordable
		state = "training" if running else "ready"
	_count = "%d/%d" % [active + queued, cap]
	var sig := [cost, ok, why, state, running, snappedf(progress, 0.01), seconds, queued_count, _count]
	if sig == _sig:
		return
	_sig = sig
	tooltip_text = "%s\n\nFuture Infantry squads: %s" % [_note, _count]
	if running:
		tooltip_text += "\nTraining: %d s left%s" % [seconds, ("  (+%d queued)" % (queued_count - 1)) if queued_count > 1 else ""]
	_restyle()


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
	if _native:
		_look.draw_card(_face, self)
		return
	# Fallback copy of the game's card face: cost and men along the top,
	# the name in small spaced capitals at the bottom left.
	var f: Font = get_theme_default_font()
	var w: float = _face.size.x
	var h: float = _face.size.y
	var top := Color(1, 1, 1) if ok else Color(1.0, 0.62, 0.25)
	_face.draw_string_outline(f, Vector2(6, 15), _thousands(cost), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.8))
	_face.draw_string(f, Vector2(6, 15), _thousands(cost), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, top)
	_face.draw_string_outline(f, Vector2(0, 15), "%d" % men, HORIZONTAL_ALIGNMENT_RIGHT, w - 6, 13, 4, Color(0, 0, 0, 0.8))
	_face.draw_string(f, Vector2(0, 15), "%d" % men, HORIZONTAL_ALIGNMENT_RIGHT, w - 6, 13, Color(1, 1, 1))
	var word := why if why != "" else label
	var col := Color(0.72, 0.74, 0.76) if why == "" else Color(1.0, 0.62, 0.25)
	_face.draw_string_outline(f, Vector2(6, h - 6), word, HORIZONTAL_ALIGNMENT_LEFT, w - 10, 9, 3, Color(0, 0, 0, 0.85))
	_face.draw_string(f, Vector2(6, h - 6), word, HORIZONTAL_ALIGNMENT_LEFT, w - 10, 9, col)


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


# Same offsets for image/clock/face as the game card's own children.
func _copy_child_layout(ref) -> void:
	var mine := [_image, _clock, _face]
	var i := 0
	for c in ref.get_children():
		if i >= mine.size():
			break
		if not (c is Control):
			continue
		var m = mine[i]
		m.anchor_left = c.anchor_left
		m.anchor_top = c.anchor_top
		m.anchor_right = c.anchor_right
		m.anchor_bottom = c.anchor_bottom
		m.offset_left = c.offset_left
		m.offset_top = c.offset_top
		m.offset_right = c.offset_right
		m.offset_bottom = c.offset_bottom
		if c is TextureRect and m is TextureRect:
			m.expand_mode = c.expand_mode
			m.stretch_mode = c.stretch_mode
		i += 1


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
