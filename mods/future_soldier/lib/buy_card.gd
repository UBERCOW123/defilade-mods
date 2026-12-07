extends Control
# The FUTURE INFANTRY card in the buy menu's Infantry tab.
#
# The game's cards come from fixed tool lists a mod can't extend, so this is
# our own card placed beside them. It copies a real card's size and panel
# style, shows the card art, price, lock reason, training progress and queue,
# and emits buy (left click) / cancel (right click, last queued squad).

signal buy
signal cancel

var _bg := Panel.new()
var _tex := TextureRect.new()
var _shade := ColorRect.new()
var _bar := ColorRect.new()
var _title := Label.new()
var _price := Label.new()
var _status := Label.new()
var _count := Label.new()
var _hover := false


func build(texture, title: String, note: String, min_size: Vector2, panel_style) -> void:
	name = "FutureInfantryCard"
	custom_minimum_size = min_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = note
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	if panel_style != null:
		_bg.add_theme_stylebox_override("panel", panel_style)
	_full(_bg)

	_tex.texture = texture
	_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_full(_tex)
	_tex.offset_left = 3
	_tex.offset_top = 3
	_tex.offset_right = -3
	_tex.offset_bottom = -3

	_shade.color = Color(0, 0, 0, 0.6)
	_full(_shade)
	_shade.visible = false

	_bar.color = Color(0.35, 0.7, 1.0, 0.9)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.anchor_left = 0.0
	_bar.anchor_right = 0.0
	_bar.anchor_top = 1.0
	_bar.anchor_bottom = 1.0
	_bar.offset_top = -5
	add_child(_bar)

	_label(_title, 13, Color(1, 1, 1))
	_title.text = title
	_title.anchor_left = 0.0
	_title.anchor_right = 1.0
	_title.anchor_top = 1.0
	_title.anchor_bottom = 1.0
	_title.offset_top = -24
	_title.offset_bottom = -6
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_label(_price, 13, Color(1.0, 0.85, 0.45))
	_price.anchor_left = 0.5
	_price.anchor_right = 1.0
	_price.offset_right = -6
	_price.offset_top = 4
	_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_label(_count, 13, Color(0.55, 0.8, 1.0))
	_count.offset_left = 6
	_count.offset_top = 4

	_label(_status, 12, Color(1, 1, 1))
	_status.anchor_left = 0.0
	_status.anchor_right = 1.0
	_status.anchor_top = 0.5
	_status.anchor_bottom = 0.5
	_status.offset_top = -10
	_status.offset_bottom = 10
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	mouse_entered.connect(_on_enter)
	mouse_exited.connect(_on_exit)


func set_texture(texture) -> void:
	_tex.texture = texture


# locked: reason text, "" when buyable. progress: 0..1 of the squad training
# now, < 0 when nothing trains. queued: squads paid for and waiting.
func set_state(price: int, affordable: bool, locked: String, progress: float, secs_left: int, queued: int, active: int, cap: int) -> void:
	_price.text = str(price)
	_price.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if affordable else Color(1.0, 0.35, 0.3))
	_count.text = "%d/%d" % [active + queued, cap]
	var status := ""
	var dim := false
	if locked != "":
		status = locked.to_upper()
		dim = true
	elif progress >= 0.0:
		status = "TRAINING %ds" % secs_left
		if queued > 1:
			status += "  x%d" % queued
	elif active + queued >= cap:
		status = "LIMIT REACHED"
		dim = true
	_status.text = status
	_shade.visible = dim or progress >= 0.0
	_bar.visible = progress >= 0.0
	_bar.anchor_right = clampf(progress, 0.0, 1.0)
	_tint()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			buy.emit()
			accept_event()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			cancel.emit()
			accept_event()


func _on_enter() -> void:
	_hover = true
	_tint()


func _on_exit() -> void:
	_hover = false
	_tint()


func _tint() -> void:
	modulate = Color(1.15, 1.15, 1.15) if _hover else Color(1, 1, 1)


func _full(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)


func _label(l: Label, size: int, col: Color) -> void:
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	l.add_theme_constant_override("outline_size", 5)
	add_child(l)
