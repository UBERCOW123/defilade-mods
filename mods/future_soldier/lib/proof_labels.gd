extends Control
# Labels for the Eagle Eye proof view (F8), drawn over each datalink track:
#   live (seen in the last live_s): who sees him (EYES = one of our men's
#        line of sight, UAV = a drone's camera, SQUAD = the squad AI's own
#        contact) and how long since that sighting; the overlay draws a line
#        from the observer to him
#   stale (no one sees him now): LOST and the seconds left before the track
#        drops, over his last known position (the faint red marker)
# So every enemy the datalink shows can be checked: a line means someone
# has eyes on him right now; a countdown means he is only remembered.

var api = null
var items: Array = []    # link.proof() rows: [enemy, age, left, src, by, last pos]
var live_s := 1.0

const COL := {"eyes": Color(0.35, 0.95, 1.0), "uav": Color(0.45, 1.0, 0.45), "squad": Color(0.8, 0.8, 0.8)}
const STALE := Color(1.0, 0.72, 0.25)


func setup(a) -> void:
	api = a
	name = "FS_ProofLabels"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not visible or items.is_empty():
		return
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var font := get_theme_default_font()
	for it in items:
		var e = it[0]
		var live: bool = float(it[1]) <= live_s
		var at: Vector3
		if live and is_instance_valid(e):
			at = e.global_position + Vector3(0.0, 2.2, 0.0)
		else:
			at = (it[5] as Vector3) + Vector3(0.0, 1.6, 0.0)
		if cam.is_position_behind(at):
			continue
		var p: Vector2 = cam.unproject_position(at)
		var txt: String
		var col: Color
		if live:
			txt = "%s %.1fs" % [str(it[3]).to_upper(), float(it[1])]
			col = COL.get(str(it[3]), Color.WHITE)
		else:
			txt = "LOST %.0fs" % ceilf(float(it[2]))
			col = STALE
		var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var pos := p - Vector2(w * 0.5, 0.0)
		draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color(0, 0, 0, 0.85))
		draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, col)
