extends Control
# Over-head icons for our own unit types (balance types.<type>.badge).
#
# The game draws a badge over each specialist's head (the gunner's MG, the
# marksman's scope: command.gd _one_badge, by game kind) and none over
# riflemen. Our grenadier and AT drone operator are built on the rifleman,
# so the game shows nothing over them; this draws their own icon in the
# same place and the same white-on-dark style. Drawn by the mod on its HUD
# layer: the game's badge code is left alone.
#
# Icons are line drawings in a unit box (-1..1, y down), see ICONS.

var api = null
var types = null
var B: Dictionary = {}
var men: Array = []

const INK := Color(0.96, 0.96, 0.94, 0.95)
const EDGE := Color(0.05, 0.06, 0.07, 0.75)


func setup(a, type_reg, cfg: Dictionary) -> void:
	api = a
	types = type_reg
	B = cfg
	name = "FS_TypeBadges"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not visible or types == null:
		return
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var lift := float(B.get("lift_m", 2.9))
	var px := float(B.get("px", 9.0))
	var far := float(B.get("hide_beyond_m", 220.0))
	var vp := get_viewport_rect().size
	for m in men:
		if not is_instance_valid(m) or not m.is_visible_in_tree():
			continue
		var icon := str(types.get_field(types.role_of(m), "badge", ""))
		if icon == "" or not ICONS.has(icon):
			continue
		var at: Vector3 = m.global_position + Vector3(0.0, lift, 0.0)
		if cam.is_position_behind(at) or cam.global_position.distance_to(at) > far:
			continue
		var p: Vector2 = cam.unproject_position(at)
		if p.x < -20.0 or p.y < -20.0 or p.x > vp.x + 20.0 or p.y > vp.y + 20.0:
			continue
		_icon(icon, p, px)


func _icon(icon: String, c: Vector2, u: float) -> void:
	for pass_i in 2:
		var col := EDGE if pass_i == 0 else INK
		var w := 3.6 if pass_i == 0 else 1.6
		for prim in ICONS[icon]:
			match str(prim[0]):
				"line":
					draw_line(c + Vector2(prim[1], prim[2]) * u, c + Vector2(prim[3], prim[4]) * u, col, w, true)
				"circle":
					draw_arc(c + Vector2(prim[1], prim[2]) * u, float(prim[3]) * u, 0.0, TAU, 20, col, w, true)
				"dot":
					draw_circle(c + Vector2(prim[1], prim[2]) * u, float(prim[3]) * u + (1.0 if pass_i == 0 else 0.0), col)


# grenadier: a round bursting in the air (his launcher's airburst)
# drone: a quadcopter seen from above
const ICONS := {
	"grenadier": [
		["circle", 0.0, 0.45, 0.42],
		["line", -0.42, 0.45, 0.42, 0.45],
		["line", 0.0, -0.12, 0.0, -0.75],
		["line", -0.42, -0.02, -0.82, -0.5],
		["line", 0.42, -0.02, 0.82, -0.5],
		["line", -0.55, 0.22, -0.98, 0.08],
		["line", 0.55, 0.22, 0.98, 0.08],
	],
	"drone": [
		["line", -0.55, -0.55, 0.55, 0.55],
		["line", 0.55, -0.55, -0.55, 0.55],
		["circle", -0.62, -0.62, 0.3],
		["circle", 0.62, -0.62, 0.3],
		["circle", -0.62, 0.62, 0.3],
		["circle", 0.62, 0.62, 0.3],
		["dot", 0.0, 0.0, 0.17],
	],
}
