extends Control
# Native units: world marks (lib/native/units.gd). The plate over each unit,
# like unit_marks.gd's: PLATE 44 x 30 at the unit's anchor (its origin
# lifted LIFT_HULL / LIFT_MEN metres) raised RISE px, with a short foot down
# to the unit, drawn by look.plate() (the roster tile's painter). Size and
# fade follow the game's marks node (_look_scale, _look_alpha), and ours hide
# when the game hides its own (the layer's visible flag).
#
# rects (node id -> screen Rect2) is what picking reads (units.gd pick_at).
# Pixel matching against the probe's mark_*.png crops is still to do; the
# game's painter (unit_marks.paint) is the switch if the probe shows it can
# take a mod entry.

var hub = null
var rects: Dictionary = {}


func setup(h) -> void:
	hub = h
	name = "Marks"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _game_marks():
	var cmd = hub._cmd()
	var mk = cmd.get("_unit_marks") if cmd != null else null
	return mk if typeof(mk) == TYPE_OBJECT and mk != null and is_instance_valid(mk) else null


func _draw() -> void:
	rects.clear()
	var cam = hub.api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var L = hub.look
	var k := 1.0
	var a := 1.0
	var gm = _game_marks()
	if gm != null:
		if gm is CanvasLayer and not gm.visible:
			return
		var ls = gm.get("_look_scale")
		if typeof(ls) == TYPE_FLOAT and ls > 0.05:
			k = ls
		var la = gm.get("_look_alpha")
		if typeof(la) == TYPE_FLOAT:
			a = clampf(la, 0.0, 1.0)
	if a <= 0.01:
		return
	var view := Rect2(Vector2.ZERO, get_viewport_rect().size).grow(40.0)
	var mouse := get_local_mouse_position()
	for id in hub.ids_with("mark"):
		var w: Vector3 = hub.anchor(id)
		if w == Vector3.INF or cam.is_position_behind(w):
			continue
		var p: Vector2 = cam.unproject_position(w)
		var sz: Vector2 = L.PLATE * k
		var r := Rect2(p - Vector2(sz.x * 0.5, sz.y + L.RISE * k), sz)
		if not view.intersects(r):
			continue
		var sel: bool = hub.is_selected(id)
		var hot: bool = r.has_point(mouse)
		L.plate(self, r, hub.icon_of(id), hub.tile_vm(id), sel, hot, a)
		draw_line(Vector2(p.x, r.end.y), Vector2(p.x, r.end.y + L.RISE * k * 0.8), Color(L.INK, 0.55 * a), 1.0)
		rects[id] = r
