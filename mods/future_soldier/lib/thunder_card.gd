extends Control
# Thunder unit card (v0.18): the panel bottom left that the game shows for a
# selected vehicle (res://scripts/ui/hull_card.gd), for the selected Thunder.
# The mod's own Control: the game's card draws from a view-model built by
# hull_readout.gd for game vehicles. Laid out like the Apache's card
# (hull_card.gd PAD 16, PHOTO 160 x 104, ROW_H 20, CREW_H 18, STATUS_H 26;
# ammo cells as ammo_readout.gd CELL_W 7 x CELL_H 12, gap 3; dots as
# hull_card DOT_R 1.7 / DOT_PITCH 5; measured off a screenshot of the
# Apache's card at UI scale 1.2):
#
#   kicker, name, gold line     TILT-ROTOR UAV / THUNDER n / Eagle Eye link
#   sortie track                PAD, CLIMB, TRANSIT, ORBIT, RTB (rank track)
#   stats                       hulls killed, Hellfires fired, airframe %,
#                               plan view: NOT HIT / DAMAGED / CRITICAL
#   stores                      HELLFIRE cells, FLARES cells, FUEL dots
#   info rows                   sensor reach, Hellfire mode (crew rows)
#   status                      state; RECALL (as F4) and WATCH buttons
#
# Child of lib/thunder_ui.gd, which says which Thunder (show_for).

const W := 297.0
const H := 292.0
const PAD := 16.0
const PHOTO := Vector2(160, 104)
const ROW_H := 20.0
const CREW_H := 18.0
const CELL := Vector2(7, 12)
const CELL_GAP := 3.0
const DOT_R := 1.7
const DOT_PITCH := 5.0
const MARGIN := Vector2(10, 10)

const BG := Color(0.085, 0.09, 0.1, 0.88)
const RIM := Color(1, 1, 1, 0.07)
const INK := Color(0.93, 0.94, 0.95)
const DIM := Color(0.6, 0.62, 0.65)
const FAINT := Color(1, 1, 1, 0.16)
const GOLD := Color(0.86, 0.7, 0.36)
const GOOD := Color(0.35, 0.85, 0.45)
const WARN := Color(1.0, 0.72, 0.3)
const BAD := Color(1.0, 0.38, 0.3)

const TRACK := ["PAD", "CLIMB", "TRANSIT", "ORBIT", "RTB"]

var api = null
var ctl = null
var b = null                  # the Thunder shown
var _photo: Texture2D = null
var _mark: Texture2D = null
var _bold: Font = null
var _box: StyleBoxFlat = null
var _recall_btn := Rect2()
var _watch_btn := Rect2()
var _hover := 0               # 1 recall, 2 watch
var _anchor_t := 0.0
var _game_card = null


func setup(a, controller, mark: Texture2D) -> void:
	api = a
	ctl = controller
	_mark = mark
	_photo = api.load_texture("art/thunder_photo.png")
	name = "FIThunderCard"
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_box = StyleBoxFlat.new()
	_box.bg_color = BG
	_box.set_corner_radius_all(7)      # hud_look.gd R_PANE
	_box.set_border_width_all(1)
	_box.border_color = RIM
	var fv := FontVariation.new()
	fv.base_font = get_theme_default_font()
	fv.variation_embolden = 0.7
	_bold = fv


func show_for(body) -> void:
	b = body if body != null and is_instance_valid(body) else null
	visible = b != null
	if visible:
		_place()


func _process(delta: float) -> void:
	if not visible:
		return
	if b == null or not is_instance_valid(b):
		visible = false
		return
	_anchor_t -= delta
	if _anchor_t <= 0.0:
		_anchor_t = 1.0
		_place()
	queue_redraw()


# Bottom left, where the game's own card sits (its node's spot if it has
# been shown this match, else the screen corner above the foot bar).
func _place() -> void:
	var vp := get_viewport_rect().size
	var at := Vector2(MARGIN.x, vp.y - H - 46.0)
	if _game_card == null or not is_instance_valid(_game_card):
		_game_card = null
		var found: Array = api.find_nodes_by_script("hull_card.gd") if api.has_method("find_nodes_by_script") else []
		if not found.is_empty():
			_game_card = found[0]
	if _game_card != null and _game_card is Control and _game_card.size.y > 40.0:
		var r: Rect2 = _game_card.get_global_rect()
		at = Vector2(r.position.x, r.end.y - H)
	position = at


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_hover = 1 if _recall_btn.has_point(e.position) else (2 if _watch_btn.has_point(e.position) else 0)
	if not (e is InputEventMouseButton) or not e.pressed or b == null:
		return
	if e.button_index == MOUSE_BUTTON_LEFT:
		if _recall_btn.has_point(e.position):
			if b.recall():
				api.notify("%s returning to land." % b.callsign, "info", 2.0)
		elif _watch_btn.has_point(e.position):
			var g = api.get_game()
			var piv = g.get_node_or_null("CamPivot") if g != null else null
			if piv is Node3D:
				piv.global_position = Vector3(b.global_position.x, piv.global_position.y, b.global_position.z)
	accept_event()


# ---------------------------------------------------------------------------

func _draw() -> void:
	if b == null or not is_instance_valid(b):
		return
	var f: Font = get_theme_default_font()
	draw_style_box(_box, Rect2(Vector2.ZERO, size))
	# photo, top right, under the words
	if _photo != null:
		draw_texture_rect(_photo, Rect2(Vector2(W - PHOTO.x - 6, 2), PHOTO), false, Color(1, 1, 1, 0.92))
	# head: glyph, kicker, name, gold line
	if _mark != null:
		draw_texture_rect(_mark, Rect2(PAD, 24, 30, 18), false, GOLD)
	var x0 := PAD + 38.0
	draw_string(f, Vector2(x0, 22), "TILT-ROTOR UAV", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, DIM)
	draw_string(_bold, Vector2(x0, 43), str(b.callsign).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, INK)
	var link := "EAGLE EYE LINK" if b.sensing() else "EAGLE EYE OFF"
	draw_string(_bold, Vector2(x0, 60), link, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, GOLD if b.sensing() else DIM)
	draw_string(f, Vector2(x0 + f.get_string_size(link, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 10, 60), "%d M SENSOR" % int(ctl.B.get("sight_m", 220)), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, DIM)
	_track(f, 78.0)
	_stats(f, 112.0)
	_hair(142.0)
	var y := 148.0
	_store_row(f, y, "HELLFIRE", b.hellfires, b.carry(), false)
	_store_row(f, y + ROW_H, "FLARES", b.flare_salvos, int(ctl.B.get("flare_salvos", 2)), false)
	var fuel: float = clampf(b.fuel / maxf(1.0, b.endurance()), 0.0, 1.0)
	_store_row(f, y + ROW_H * 2, "FUEL", int(round(fuel * 100.0)), 100, true)
	_hair(y + ROW_H * 3 + 4)
	y += ROW_H * 3 + 12
	var mode: String = str(ctl.hf_mode).to_upper()
	_info_row(f, y, "EO/IR", "%d M" % int(ctl.B.get("sight_m", 220)), "SENSOR")
	_info_row(f, y + CREW_H, "HF", "ORDERS ONLY" if mode == "ORDERS" else mode, "WEAPONS")
	_status(f, H - 26.0)


# The sortie as the rank track: a line of diamonds, the current one lit.
func _track(f: Font, y: float) -> void:
	var x1 := PAD
	var x2 := W - PAD
	draw_line(Vector2(x1, y), Vector2(x2, y), FAINT, 1.0)
	var at := _track_step()
	for i in TRACK.size():
		var x := lerpf(x1 + 4, x2 - 4, float(i) / float(TRACK.size() - 1))
		var on := i == at
		var past := i < at
		var r := 4.0 if on else 3.0
		var pts := PackedVector2Array([Vector2(x, y - r), Vector2(x + r, y), Vector2(x, y + r), Vector2(x - r, y)])
		if on or past:
			draw_colored_polygon(pts, INK if on else DIM)
		else:
			pts.append(pts[0])
			draw_polyline(pts, DIM, 1.0)
		var word: String = TRACK[i]
		var tw := f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		draw_string(f, Vector2(x - tw * 0.5, y + 16), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, INK if on else DIM)


func _track_step() -> int:
	match b.word():
		"PARKED", "DOWN":
			return 0
		"LIFT":
			return 1
		"CONVERT", "CRUISE":
			return 2
		"ORBIT":
			return 3
		_:
			return 4


func _stats(f: Font, y: float) -> void:
	var hpk: float = clampf(b.hp / maxf(1.0, b.max_hp()), 0.0, 1.0)
	var cols := [[str(int(b.tally["kills"])), "HULLS"], [str(int(b.tally["fired"])), "FIRED"], ["%d" % int(round(hpk * 100.0)), "AIRFRAME"]]
	var xs := [PAD, PAD + 62.0, PAD + 124.0]
	for i in cols.size():
		var v: String = cols[i][0]
		draw_string(f, Vector2(xs[i], y + 6), v, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, INK if i < 2 or hpk > 0.4 else BAD)
		if i == 2:
			draw_string(f, Vector2(xs[i] + f.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 1, y + 6), "%", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, DIM)
		draw_string(f, Vector2(xs[i], y + 22), cols[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DIM)
	# plan view with its damage word (hull_card.gd PLAN 64 x 30)
	var plan := Rect2(W - PAD - 64, y - 12, 64, 26)
	var word := "NOT HIT" if hpk >= 0.999 else ("DAMAGED" if hpk > 0.4 else "CRITICAL")
	var col := INK if hpk >= 0.999 else (WARN if hpk > 0.4 else BAD)
	if _mark != null:
		var ts := Vector2(_mark.get_size())
		var k := minf(plan.size.x / ts.x, plan.size.y / ts.y)
		var ds := ts * k
		draw_texture_rect(_mark, Rect2(plan.position + (plan.size - ds) * 0.5, ds), false, Color(col, 0.85))
	var ww := f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	draw_string(f, Vector2(plan.get_center().x - ww * 0.5, y + 22), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DIM if hpk >= 0.999 else col)


# One store: label left, cells (or dots for fuel) and the count right.
func _store_row(f: Font, y: float, label: String, have: int, most: int, dots: bool) -> void:
	draw_string(f, Vector2(PAD, y + 14), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)
	var right := W - PAD
	var tail := "%" if dots else "/%d" % most
	var tail_w := f.get_string_size(tail, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	draw_string(f, Vector2(right - tail_w, y + 14), tail, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, DIM)
	var num := str(have)
	var num_w := f.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var low: bool = (float(have) / maxf(1.0, float(most))) <= 0.25
	draw_string(_bold, Vector2(right - tail_w - num_w - 2, y + 14), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, (WARN if low else INK) if have > 0 else BAD)
	var end_x := right - 46.0
	if dots:
		var n := 20
		var lit := int(round(float(have) / 100.0 * n))
		for i in n:
			var cx := end_x - (n - 1 - i) * DOT_PITCH
			draw_circle(Vector2(cx, y + 9), DOT_R, (WARN if low else INK) if i < lit else FAINT)
	else:
		for i in most:
			var cx := end_x - (most - i) * (CELL.x + CELL_GAP) + CELL_GAP
			draw_rect(Rect2(Vector2(cx, y + 3), CELL), INK if i < have else FAINT)


# A crew-style row: gold tag, white value, grey role on the right.
func _info_row(f: Font, y: float, tag: String, value: String, role: String) -> void:
	draw_string(_bold, Vector2(PAD, y + 12), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, GOLD)
	draw_string(_bold, Vector2(PAD + 44, y + 12), value, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
	var rw := f.get_string_size(role, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	draw_string(f, Vector2(W - PAD - rw, y + 12), role, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DIM)


func _status(f: Font, y: float) -> void:
	_hair(y)
	var st: String = b.word()
	var words := {"PARKED": "ON THE GROUND", "LIFT": "TAKING OFF", "CONVERT": "CONVERTING", "CRUISE": "EN ROUTE", "ORBIT": "ON STATION", "RETURN": "RETURNING", "HOVER_IN": "LANDING", "DESCEND": "LANDING", "DOWN": "SHOT DOWN"}
	var col := GOOD
	if st == "DOWN":
		col = BAD
	elif st in ["RETURN", "HOVER_IN", "DESCEND"]:
		col = WARN
	draw_circle(Vector2(PAD + 3, y + 14), 3.5, col)
	draw_string(f, Vector2(PAD + 13, y + 18), str(words.get(st, st)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)
	# buttons right: WATCH, then RECALL to its left (only while flying)
	var bx := W - PAD
	var ww := f.get_string_size("WATCH", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	_watch_btn = Rect2(bx - ww - 4, y + 4, ww + 8, 20)
	draw_string(f, Vector2(bx - ww, y + 18), "WATCH", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, INK if _hover == 2 else DIM)
	if b.flying() and not b.busy_landing() and st != "RETURN":
		var rw := f.get_string_size("RECALL (F4)", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var rx := bx - ww - 18 - rw
		_recall_btn = Rect2(rx - 4, y + 4, rw + 8, 20)
		draw_string(f, Vector2(rx, y + 18), "RECALL (F4)", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, INK if _hover == 1 else DIM)
	else:
		_recall_btn = Rect2()


func _hair(y: float) -> void:
	draw_line(Vector2(PAD, y), Vector2(W - PAD, y), FAINT, 1.0)
