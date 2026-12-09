extends Control
# Native units: the unit card, bottom left (lib/native/units.gd). Laid out
# like the game's vehicle card (hull_card.gd: PAD 16, PHOTO 160 x 104, ROW_H
# 20, CREW_H 18, STATUS_H 26; ammo cells 7 x 12 gap 3; dots DOT_R 1.7 /
# DOT_PITCH 5), sitting where the game's card sits. It draws a mod-side
# view-model, given by the unit type's card_vm(node):
#
#   kicker, title          "TILT-ROTOR UAV", "THUNDER 1"
#   glyph, photo           Texture2D (default: the type's icon / photo)
#   line, line_tone, line_note    the gold line under the title
#   track {steps, at}      the rank-track row (a sortie, a drill...)
#   stats [[value, label, tone, unit]]    big numbers
#   plan {icon, word, tone}               plan view with its damage word
#   stores [{label, have, most, dots}]    cells, or dots for a percentage
#   switches [{id, label, on, off}]       ammo_chips-style switch chips under the
#                                         stores (AUTO RE-ARM...); a click calls
#                                         on_switch(node, id, !on), else on_button
#   rows [{tag, value, role}]             crew-style rows
#   orders [[{id, label, lit, off, pick}]]  rows of hull_card-style order buttons
#                                         (one row may be given as a flat array):
#                                         lit = doing it now, off = greyed. A
#                                         click calls on_button(node, id); a pick
#                                         button arms the hub's target pick
#                                         instead (units.gd begin_pick: the next
#                                         world click goes to on_pick)
#   status {word, tone}
#   buttons [{id, label, on}]             right of the status line; "watch" is
#                                         handled here, the rest go to on_button
#
# Tones as look.gd (dossier.gd Tone). Every key is optional. If the UI probe
# shows hull_card.gd can be fed a mod vm, an adapter from this vm to the
# game's keys replaces this drawing; units keep the same card_vm().

const W := 297.0
const MARGIN := Vector2(10, 10)
const TRACK_Y := 78.0

var hub = null
var id := -1
var _vm: Dictionary = {}
var _btns: Array = []          # [Rect2, id, kind ("status", "order", "pick", "switch"), off, on]
var _hover := ""
var _anchor_t := 0.0
var _game_card = null


func setup(h) -> void:
	hub = h
	name = "Card"
	size = Vector2(W, 200)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func show_for(unit_id: int) -> void:
	var was := id
	id = unit_id if hub.node_of(unit_id) != null else -1
	visible = id >= 0
	if visible and was != id:
		_anchor_t = 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	var n = hub.node_of(id)
	if n == null:
		visible = false
		return
	var vm = hub.call_spec(id, "card_vm", [n], {})
	_vm = vm if typeof(vm) == TYPE_DICTIONARY else {}
	var h := _height()
	if not is_equal_approx(size.y, h):
		size = Vector2(W, h)
		_anchor_t = 0.0
	_anchor_t -= delta
	if _anchor_t <= 0.0:
		_anchor_t = 0.25
		_place()
	queue_redraw()


# Where the game's card sits: bottom aligned with its hull card if that has
# been laid out this match, else the screen corner above the foot bar.
func _place() -> void:
	var vp := get_viewport_rect().size
	var at := Vector2(MARGIN.x, vp.y - size.y - 46.0)
	if _game_card == null or not is_instance_valid(_game_card):
		_game_card = null
		var cmd = hub._cmd()
		var dos = cmd.get("_dossier") if cmd != null else null
		if typeof(dos) == TYPE_OBJECT and dos != null and is_instance_valid(dos):
			var hc = dos.get("_hull_card")
			if typeof(hc) == TYPE_OBJECT and hc != null and is_instance_valid(hc):
				_game_card = hc
	if _game_card != null and _game_card is Control and _game_card.size.y > 40.0:
		var r: Rect2 = _game_card.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, _game_card.size)
		at = Vector2(r.position.x, r.end.y - size.y)
	# What the dossier still shows down there with no game unit selected (its
	# command strip, chips, tabs) draws over our layer: stand on top of it.
	var floor_y := at.y + size.y
	var dodged := PackedStringArray()
	var key := ""
	for p in _dossier_parts():
		var r: Rect2 = p.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, p.size)
		if r.position.y > vp.y * 0.45 and r.position.x < at.x + W and r.end.x > at.x and r.position.y < floor_y:
			floor_y = r.position.y - 6.0
			dodged.append("%s %s" % [p.name, r])
			key += str(p.name)
	at.y = maxf(8.0, floor_y - size.y)
	position = at
	if not dodged.is_empty():
		hub.warn_once("card_dodge_" + key, "native card: moved above the dossier's %s; card now %s, viewport %s" % [", ".join(dodged), Rect2(at, size), vp])


# The dossier's visible panels other than its hull card (the probe's
# tour_*.json parts: command_strip, direct_strip, the fire / smoke / air
# chips, detonate, create, tab, roster, squad deck, squad and man cards).
const DOSSIER_PARTS := ["_orders", "_direct", "_air_chip", "_fire_chip", "_smoke_chip", "_detonate",
	"_create", "_tab", "_roster", "_pips", "_squad", "_card"]

func _dossier_parts() -> Array:
	var out := []
	var cmd = hub._cmd()
	var dos = cmd.get("_dossier") if cmd != null else null
	if typeof(dos) != TYPE_OBJECT or dos == null or not is_instance_valid(dos):
		return out
	for k in DOSSIER_PARTS:
		var c = dos.get(k)
		if c is Control and is_instance_valid(c) and c.is_visible_in_tree() and c.size.y > 2.0 and c.size.x > 2.0:
			out.append(c)
	return out


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_hover = ""
		for b in _btns:
			if b[0].has_point(e.position):
				_hover = b[1]
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for b in _btns:
			if b[0].has_point(e.position):
				_press(b)
				break
	accept_event()


func _press(b: Array) -> void:
	var n = hub.node_of(id)
	if n == null:
		return
	var button: String = b[1]
	var kind: String = b[2]
	if bool(b[3]):
		return   # greyed: can't be given now
	if kind == "status" and button == "watch":
		hub.look_at(n)
		return
	if kind == "pick":
		if hub.picking(id, button):
			hub.cancel_pick()
		else:
			hub.begin_pick(id, button)
		return
	var msg = null
	if kind == "switch" and hub.spec_of(id).get("on_switch") is Callable:
		msg = hub.call_spec(id, "on_switch", [n, button, not bool(b[4])], "")
	else:
		msg = hub.call_spec(id, "on_button", [n, button], "")
	if typeof(msg) == TYPE_STRING and msg != "":
		hub.api.notify(msg, "info", 2.0)


# orders as rows of button dicts (a flat array is one row).
func _order_rows() -> Array:
	var o = _vm.get("orders", [])
	if typeof(o) != TYPE_ARRAY or o.is_empty():
		return []
	if typeof(o[0]) == TYPE_DICTIONARY:
		return [o]
	return o.filter(func(r): return typeof(r) == TYPE_ARRAY and not r.is_empty())


# Switch chips laid left to right, wrapping: [[Vector2, width, switch dict]].
func _chip_lay(y: float) -> Array:
	var L = hub.look
	var out := []
	var x: float = L.PAD
	var sw = _vm.get("switches", [])
	if typeof(sw) != TYPE_ARRAY:
		return out
	for c in sw:
		if typeof(c) != TYPE_DICTIONARY:
			continue
		var w: float = L.SW.x + 6.0 + L.text_w(L.font, str(c.get("label", "")), 10) + 10.0
		if x > L.PAD and x + w > W - L.PAD:
			x = L.PAD
			y += L.CHIP_ROW
		out.append([Vector2(x, y), w, c])
		x += w + L.CHIP_GAP
	return out


# ---------------------------------------------------------------------------

func _height() -> float:
	var L = hub.look
	var y := TRACK_Y - 8.0
	if _vm.has("track"):
		y = TRACK_Y + 34.0
	y += 36.0 if (_vm.has("stats") or _vm.has("plan")) else 6.0
	var stores: Array = _vm.get("stores", [])
	var chips := _chip_lay(0.0)
	if not stores.is_empty() or not chips.is_empty():
		y += L.ROW_H * stores.size()
		if not chips.is_empty():
			var last: Vector2 = chips[chips.size() - 1][0]
			y += 6.0 + last.y + L.CHIP_H
		y += 12.0
	var rows: Array = _vm.get("rows", [])
	y += L.CREW_H * rows.size()
	var orders := _order_rows()
	if not orders.is_empty():
		y += 6.0 + L.BTN_ROW * orders.size()
	return y + 10.0 + L.STATUS_H


func _draw() -> void:
	if hub.node_of(id) == null:
		return
	var L = hub.look
	var f: Font = L.font
	L.pane(self, Rect2(Vector2.ZERO, size))
	var spec: Dictionary = hub.spec_of(id)
	var photo = _vm.get("photo", spec.get("photo"))
	if photo is Texture2D:
		draw_texture_rect(photo, Rect2(Vector2(W - L.PHOTO.x - 6, 2), L.PHOTO), false, Color(1, 1, 1, 0.92))
	var glyph = _vm.get("glyph", spec.get("icon"))
	if glyph is Texture2D:
		draw_texture_rect(glyph, Rect2(L.PAD, 24, 30, 18), false, L.GOLD)
	var x0: float = L.PAD + 38.0
	draw_string(f, Vector2(x0, 22), str(_vm.get("kicker", spec.get("kicker", ""))), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, L.DIM)
	draw_string(L.bold, Vector2(x0, 43), str(_vm.get("title", spec.get("title", ""))).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, L.INK)
	var line := str(_vm.get("line", ""))
	if line != "":
		draw_string(L.bold, Vector2(x0, 60), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, L.ink(int(_vm.get("line_tone", L.GOLDT))))
		var note := str(_vm.get("line_note", ""))
		if note != "":
			draw_string(f, Vector2(x0 + L.text_w(f, line, 10) + 10, 60), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, L.DIM)
	var y := TRACK_Y - 8.0
	if _vm.has("track"):
		_track(f, TRACK_Y, _vm["track"])
		y = TRACK_Y + 34.0
	if _vm.has("stats") or _vm.has("plan"):
		_stats(f, y, _vm.get("stats", []), _vm.get("plan", {}))
		y += 30.0
		L.hair(self, L.PAD, W - L.PAD, y)
		y += 6.0
	else:
		y += 6.0
	_btns.clear()
	var stores: Array = _vm.get("stores", [])
	var chips := _chip_lay(0.0)
	if not stores.is_empty() or not chips.is_empty():
		for i in stores.size():
			_store_row(f, y + L.ROW_H * i, stores[i])
		y += L.ROW_H * stores.size()
		if not chips.is_empty():
			y += 6.0
			_chips(chips, y)
			var last: Vector2 = chips[chips.size() - 1][0]
			y += last.y + L.CHIP_H
		L.hair(self, L.PAD, W - L.PAD, y + 4.0)
		y += 12.0
	var rows: Array = _vm.get("rows", [])
	for i in rows.size():
		_info_row(f, y + L.CREW_H * i, rows[i])
	y += L.CREW_H * rows.size()
	var orders := _order_rows()
	if not orders.is_empty():
		y += 6.0
		for row in orders:
			_order_row(y, row)
			y += L.BTN_ROW
	_status(f, size.y - L.STATUS_H, _vm.get("status", {}), _vm.get("buttons", []))


# A line of diamonds, the current one lit (the dossier's rank track).
func _track(f: Font, y: float, tr: Dictionary) -> void:
	var L = hub.look
	var steps: Array = tr.get("steps", [])
	if steps.size() < 2:
		return
	var at := int(tr.get("at", 0))
	var x1: float = L.PAD
	var x2: float = W - L.PAD
	draw_line(Vector2(x1, y), Vector2(x2, y), L.FAINT, 1.0)
	for i in steps.size():
		var x := lerpf(x1 + 4, x2 - 4, float(i) / float(steps.size() - 1))
		var on := i == at
		var r := 4.0 if on else 3.0
		var pts := PackedVector2Array([Vector2(x, y - r), Vector2(x + r, y), Vector2(x, y + r), Vector2(x - r, y)])
		if on or i < at:
			draw_colored_polygon(pts, L.INK if on else L.DIM)
		else:
			pts.append(pts[0])
			draw_polyline(pts, L.DIM, 1.0)
		var word := str(steps[i])
		draw_string(f, Vector2(x - L.text_w(f, word, 9) * 0.5, y + 16), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, L.INK if on else L.DIM)


func _stats(f: Font, y: float, stats: Array, plan: Dictionary) -> void:
	var L = hub.look
	for i in mini(stats.size(), 3):
		var s: Array = stats[i]
		var x: float = L.PAD + 62.0 * i
		var v := str(s[0]) if s.size() > 0 else ""
		var tone: int = int(s[2]) if s.size() > 2 else L.CALM
		draw_string(f, Vector2(x, y + 6), v, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, L.ink(tone))
		if s.size() > 3 and str(s[3]) != "":
			draw_string(f, Vector2(x + L.text_w(f, v, 18) + 1, y + 6), str(s[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, L.DIM)
		draw_string(f, Vector2(x, y + 22), str(s[1]) if s.size() > 1 else "", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, L.DIM)
	if plan.is_empty():
		return
	var box := Rect2(W - L.PAD - 64, y - 12, 64, 26)
	var tone := int(plan.get("tone", L.CALM))
	var col: Color = L.ink(tone)
	var icon = plan.get("icon", hub.icon_of(id))
	if icon is Texture2D:
		var ts := Vector2(icon.get_size())
		var k := minf(box.size.x / ts.x, box.size.y / ts.y)
		var ds := ts * k
		draw_texture_rect(icon, Rect2(box.position + (box.size - ds) * 0.5, ds), false, Color(col, 0.85))
	var word := str(plan.get("word", ""))
	draw_string(f, Vector2(box.get_center().x - L.text_w(f, word, 9) * 0.5, y + 22), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, L.DIM if tone == L.CALM else col)


# Label left; cells (or dots for a percentage) and the count right.
func _store_row(f: Font, y: float, s: Dictionary) -> void:
	var L = hub.look
	var have := int(s.get("have", 0))
	var most := maxi(1, int(s.get("most", 1)))
	var dots := bool(s.get("dots", false))
	draw_string(f, Vector2(L.PAD, y + 14), str(s.get("label", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, L.INK)
	var right: float = W - L.PAD
	var tail := "%" if dots else "/%d" % most
	var tail_w: float = L.text_w(f, tail, 10)
	draw_string(f, Vector2(right - tail_w, y + 14), tail, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, L.DIM)
	var num := str(have)
	var low: bool = float(have) / float(most if not dots else 100) <= 0.25
	var num_col: Color = L.store_ink(have, most)
	draw_string(L.bold, Vector2(right - tail_w - L.text_w(L.bold, num, 14) - 2, y + 14), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, num_col)
	var end_x := right - 46.0
	if dots:
		var n := 20
		var lit := int(round(float(have) / 100.0 * n))
		for i in n:
			draw_circle(Vector2(end_x - (n - 1 - i) * L.DOT_PITCH, y + 9), L.DOT_R, (L.WARN if low else L.INK) if i < lit else L.FAINT)
	else:
		for i in mini(most, 16):
			var cx: float = end_x - (most - i) * (L.CELL.x + L.CELL_GAP) + L.CELL_GAP
			draw_rect(Rect2(Vector2(cx, y + 3), L.CELL), num_col if i < have else L.FAINT)


# A row of order buttons, equal widths across the card.
func _order_row(y: float, row: Array) -> void:
	var L = hub.look
	var n := row.size()
	var bw: float = (W - 2.0 * L.PAD - L.BTN_GAP * (n - 1)) / float(n)
	for i in n:
		var b = row[i]
		if typeof(b) != TYPE_DICTIONARY:
			continue
		var bid := str(b.get("id", str(b.get("label", "")).to_lower()))
		var pick := bool(b.get("pick", false))
		var off := bool(b.get("off", false))
		var lit: bool = bool(b.get("lit", false)) or (pick and hub.picking(id, bid))
		var r := Rect2(L.PAD + (bw + L.BTN_GAP) * i, y, bw, L.BTN_H)
		_btns.append([r, bid, "pick" if pick else "order", off, lit])
		L.button(self, r, str(b.get("label", "")), lit, _hover == bid, off)


func _chips(chips: Array, y: float) -> void:
	var L = hub.look
	for c in chips:
		var d: Dictionary = c[2]
		var at: Vector2 = c[0] + Vector2(0, y)
		var cid := str(d.get("id", str(d.get("label", "")).to_lower()))
		var on := bool(d.get("on", false))
		var off := bool(d.get("off", false))
		_btns.append([Rect2(at, Vector2(c[1], L.CHIP_H)), cid, "switch", off, on])
		L.chip(self, at, str(d.get("label", "")), on, _hover == cid, off)


func _info_row(f: Font, y: float, r: Dictionary) -> void:
	var L = hub.look
	draw_string(L.bold, Vector2(L.PAD, y + 12), str(r.get("tag", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, L.GOLD)
	draw_string(L.bold, Vector2(L.PAD + 44, y + 12), str(r.get("value", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, L.INK)
	var role := str(r.get("role", ""))
	draw_string(f, Vector2(W - L.PAD - L.text_w(f, role, 9), y + 12), role, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, L.DIM)


func _status(f: Font, y: float, st: Dictionary, buttons: Array) -> void:
	var L = hub.look
	L.hair(self, L.PAD, W - L.PAD, y)
	var tone := int(st.get("tone", L.GOODT))
	draw_circle(Vector2(L.PAD + 3, y + 14), 3.5, L.ink(tone))
	draw_string(f, Vector2(L.PAD + 13, y + 18), str(st.get("word", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, L.INK)
	var x: float = W - L.PAD
	for i in range(buttons.size() - 1, -1, -1):
		var b: Dictionary = buttons[i]
		if not bool(b.get("on", true)):
			continue
		var label := str(b.get("label", ""))
		var w: float = L.text_w(f, label, 10)
		var bid := str(b.get("id", label.to_lower()))
		_btns.append([Rect2(x - w - 4, y + 4, w + 8, 20), bid, "status", false, false])
		draw_string(f, Vector2(x - w, y + 18), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, L.INK if _hover == bid else L.DIM)
		x -= w + 18.0
