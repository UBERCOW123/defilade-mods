extends RefCounted
# Native units: the game's look, in one place (docs/plan-native-integration.md,
# "Universal unit layer"). The roster tile, the world mark and the unit card
# all draw through here, so a mod unit looks the same on every surface and a
# probe finding is fixed once.
#
# Sizes are the game's constants (probe script dumps):
#   unit_roster.gd   STEP 47 x 40, KIND_GAP 7, LEFT 18, TOP 66, ROOM 348; tile 44 x 30
#   unit_marks.gd    PLATE 44 x 30, FIG_BOX 36 x 17 at FIG_MID 22, 11.5,
#                    FOOT_LINE 24.5, FOOT_BASE 27.5, FOOT_IN 5, LIFT_HULL 3.6,
#                    LIFT_MEN 2.6, RISE 6, FAR_SCALE 0.82 (zoom 96..150)
#   hull_card.gd     PAD 16, PHOTO 160 x 104, PLAN 64 x 30, ROW_H 20, CREW_H 18,
#                    STATUS_H 26, DOT_R 1.7, DOT_PITCH 5
#   ammo_readout.gd  CELL_W 7, CELL_H 12, CELL_GAP 3
# Colours were measured off screenshots (UI scale 1.2) and are stand-ins
# until the UI probe's crops (mods/probe, Pause) are matched pixel for pixel.
#
# Where the game's own drawing helpers are static functions they are used
# (hud_look.gd pane / tile), else a close copy. Tones follow dossier.gd Tone:
# CALM 0, QUIET 1, GOLD 2, WARN 3, BAD 4; GOOD 5 is ours (status dot).

const HUD_LOOK_PATH := "res://scripts/ui/hud_look.gd"
const AMMO_PATH := "res://scripts/ui/ammo_readout.gd"

const TILE := Vector2(44, 30)
const STEP := Vector2(47, 40)
const KIND_GAP := 7.0
const LEFT := 18.0
const TOP := 66.0
const ROOM := 348.0
const DOUBLE_MS := 380

const PLATE := Vector2(44, 30)
const FIG := Rect2(9, 2.5, 26, 16)        # the icon box in a tile / plate
const BAR := Rect2(15, 23, 23, 2)         # strength bar
const LIFT_HULL := 3.6
const LIFT_MEN := 2.6
const RISE := 6.0

const PAD := 16.0
const PHOTO := Vector2(160, 104)
const ROW_H := 20.0
const CREW_H := 18.0
const STATUS_H := 26.0
const CELL := Vector2(7, 12)
const CELL_GAP := 3.0
const DOT_R := 1.7
const DOT_PITCH := 5.0
# hull_card.gd order buttons (_auto_btn: 268 x 22 at PAD) and ammo_chips.gd
# switch chips: GAP 8, H 22, ROW 30, switch SW 17 x 9
const BTN_H := 22.0
const BTN_GAP := 4.0
const BTN_ROW := 26.0
const CHIP_GAP := 8.0
const CHIP_H := 22.0
const CHIP_ROW := 30.0
const SW := Vector2(17, 9)

# hud_look tile states
const PLAIN := 0
const QUIET := 1
const ON := 2
const HOLD := 3
const HOT := 4
const DEAD := 5

const CALM := 0
const DIMT := 1
const GOLDT := 2
const WARNT := 3
const BADT := 4
const GOODT := 5

const BG := Color(0.075, 0.078, 0.09, 0.84)
const CARD_BG := Color(0.085, 0.09, 0.1, 0.88)
const RIM := Color(1, 1, 1, 0.07)
const INK := Color(0.93, 0.94, 0.95)
const DIM := Color(0.6, 0.62, 0.65)
const FAINT := Color(1, 1, 1, 0.16)
const GOLD := Color(0.86, 0.7, 0.36)
const GOOD := Color(0.35, 0.85, 0.45)
const WARN := Color(1.0, 0.72, 0.3)
const BAD := Color(1.0, 0.38, 0.3)
const OURS := Color(0.24, 0.62, 1.0)      # the roster entry's "col" for the player's side
const THEIRS := Color(0.9, 0.3, 0.25)

var hud = null          # the game's hud_look script when its helpers are static
var ammo = null         # the game's ammo_readout script when band_of / ink are static
var font: Font = null
var bold: Font = null
var _box: StyleBoxFlat = null
var _tile_box: StyleBoxFlat = null


func setup(default_font: Font) -> void:
	hud = _static_look(HUD_LOOK_PATH, ["pane", "tile"])
	ammo = _static_look(AMMO_PATH, ["band_of", "ink"])
	font = default_font
	var fv := FontVariation.new()
	fv.base_font = default_font
	fv.variation_embolden = 0.7
	bold = fv
	_box = StyleBoxFlat.new()
	_box.bg_color = CARD_BG
	_box.set_corner_radius_all(7)      # hud_look.gd R_PANE
	_box.set_border_width_all(1)
	_box.border_color = RIM
	_tile_box = StyleBoxFlat.new()
	_tile_box.bg_color = BG
	_tile_box.set_corner_radius_all(4) # hud_look.gd R_TILE


func ink(tone: int) -> Color:
	match tone:
		DIMT:
			return DIM
		GOLDT:
			return GOLD
		WARNT:
			return WARN
		BADT:
			return BAD
		GOODT:
			return GOOD
	return INK


func pane(c: CanvasItem, r: Rect2) -> void:
	if hud != null:
		hud.pane(c, r, 1.0, false)
	else:
		c.draw_style_box(_box, r)


func tile_bg(c: CanvasItem, r: Rect2, state: int) -> void:
	if hud != null:
		hud.tile(c, r, state)
		return
	var col := BG
	if state == HOT or state == ON:
		col = BG.lightened(0.12)
	elif state == DEAD:
		col = Color(BG, 0.5)
	_tile_box.bg_color = col
	c.draw_style_box(_tile_box, r)


func hair(c: CanvasItem, x0: float, x1: float, y: float) -> void:
	c.draw_line(Vector2(x0, y), Vector2(x1, y), FAINT, 1.0)


# A roster tile or world-mark plate at r (TILE / PLATE sized, scaled to r):
#   icon   the unit's white mark (Texture2D)
#   vm     tile_vm(): count, str (0..1), tone, line (-1 or 0..1), lit, down
#   sel    selected: side-coloured rim; hot: hovered
#   a      opacity (world marks fade with zoom like the game's)
func plate(c: CanvasItem, r: Rect2, icon: Texture2D, vm: Dictionary, sel: bool, hot: bool, a: float = 1.0) -> void:
	var k: float = r.size.x / TILE.x
	var down: bool = bool(vm.get("down", false))
	var state := HOT if hot else (ON if sel else (DEAD if down else PLAIN))
	if a >= 0.999:
		tile_bg(c, r, state)
	else:
		var col := BG.lightened(0.12) if (hot or sel) else BG
		_tile_box.bg_color = Color(col, col.a * a)
		c.draw_style_box(_tile_box, r)
	if sel:
		c.draw_rect(r.grow(-0.5), Color(OURS, 0.95 * a), false, 1.0)
	var tint := Color(1, 1, 1, (0.95 if bool(vm.get("lit", true)) else 0.6) * a)
	if down:
		tint = Color(1, 0.35, 0.3, 0.9 * a)
	if icon != null:
		var box := Rect2(r.position + FIG.position * k, FIG.size * k)
		var ts := Vector2(icon.get_size())
		var s := minf(box.size.x / ts.x, box.size.y / ts.y)
		var dsz := ts * s
		c.draw_texture_rect(icon, Rect2(box.position + (box.size - dsz) * 0.5, dsz), false, tint)
	var count := str(vm.get("count", ""))
	if count != "":
		c.draw_string(font, r.position + Vector2(4, 27.5) * k, count, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(9 * k)), Color(0.86, 0.86, 0.86, 0.95 * a))
	var st: float = clampf(float(vm.get("str", 1.0)), 0.0, 1.0)
	var side: Color = OURS if bool(vm.get("mine", true)) else THEIRS
	var bar_col: Color = side if st > 0.4 else BAD
	c.draw_rect(Rect2(r.position + BAR.position * k, Vector2(BAR.size.x * st, BAR.size.y) * k), Color(bar_col, bar_col.a * a))
	var line: float = float(vm.get("line", -1.0))
	if line >= 0.0:
		c.draw_rect(Rect2(r.position + (BAR.position + Vector2(0, 3)) * k, Vector2(BAR.size.x * clampf(line, 0.0, 1.0), 1) * k), Color(WARN, 0.9 * a))


# Ammo ink for a store at have / most: the game's ammo_readout bands
# (band_of(load), ink(band)) when its helpers are static, else ink by level.
func store_ink(have: int, most: int) -> Color:
	var full: float = float(have) / float(maxi(1, most))
	if ammo != null:
		var c = ammo.ink(int(ammo.band_of(full)))
		if c is Color:
			return c
	if have <= 0:
		return BAD
	return WARN if full <= 0.25 else INK


# A hull_card-style order button: lit = the unit is doing it (gold), hot =
# hovered, off = can't be given now (faint).
func button(c: CanvasItem, r: Rect2, label: String, lit: bool, hot: bool, off: bool) -> void:
	var fill := Color(1, 1, 1, 0.05)
	var rim := Color(1, 1, 1, 0.12)
	var col := DIM
	if off:
		fill = Color(1, 1, 1, 0.02)
		rim = Color(1, 1, 1, 0.06)
		col = FAINT
	elif lit:
		fill = Color(GOLD, 0.16)
		rim = Color(GOLD, 0.75)
		col = GOLD
	if hot and not off:
		fill = Color(fill.r, fill.g, fill.b, fill.a + 0.07)
		col = col.lightened(0.25) if lit else INK
	_tile_box.bg_color = fill
	c.draw_style_box(_tile_box, r)
	c.draw_rect(r.grow(-0.5), rim, false, 1.0)
	var w := text_w(bold, label, 10)
	c.draw_string(bold, Vector2(r.get_center().x - w * 0.5, r.position.y + r.size.y * 0.5 + 4.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)


# An ammo_chips-style switch chip: a SW-sized pill, knob right when on, and
# the label after it. Returns the chip's width.
func chip(c: CanvasItem, at: Vector2, label: String, on: bool, hot: bool, off: bool) -> float:
	var w := SW.x + 6.0 + text_w(font, label, 10) + 10.0
	var r := Rect2(at, Vector2(w, CHIP_H))
	_tile_box.bg_color = Color(1, 1, 1, 0.07 if hot and not off else 0.035)
	c.draw_style_box(_tile_box, r)
	var sw := Rect2(at + Vector2(5, (CHIP_H - SW.y) * 0.5), SW)
	var ink_c: Color = FAINT if off else (GOOD if on else DIM)
	_tile_box.bg_color = Color(ink_c, 0.35 if on else 0.12)
	c.draw_style_box(_tile_box, sw)
	c.draw_rect(sw, Color(ink_c, 0.8), false, 1.0)
	var kx: float = sw.end.x - SW.y * 0.5 - 0.5 if on else sw.position.x + SW.y * 0.5 + 0.5
	c.draw_circle(Vector2(kx, sw.get_center().y), SW.y * 0.5 - 1.5, ink_c if on else DIM)
	var tc: Color = FAINT if off else (INK if hot or on else DIM)
	c.draw_string(font, Vector2(sw.end.x + 6.0, at.y + CHIP_H * 0.5 + 4.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, tc)
	return w


func text_w(f: Font, s: String, px: int) -> float:
	return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x


func _static_look(path: String, names: Array):
	if not ResourceLoader.exists(path):
		return null
	var s = load(path)
	if s == null or not (s is Script):
		return null
	var need := {}
	for n in names:
		need[n] = false
	for m in s.get_script_method_list():
		if need.has(m["name"]) and (int(m.get("flags", 0)) & METHOD_FLAG_STATIC) != 0:
			need[m["name"]] = true
	for k in need:
		if not need[k]:
			return null
	return s
