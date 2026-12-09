extends RefCounted
# Native units: order lines (lib/native/units.gd). The game draws its move and
# attack lines in 3D with res://scripts/ui/order_ink.gd (a MeshInstance3D
# with an ImmediateMesh and the order_line.gdshader: flowing darts, dark
# edge, grow-in, goal ring), once a frame between begin(game) and end(). We
# drive our OWN instance of that script the same way, so a mod unit's lines
# are the game's lines, and the game's instance (command._ink) is never
# touched.
#
# Self-check: order_ink counts what it drew in `strokes`. If our lines stay
# undrawn for FAIL_FRAMES frames while on screen, or begin() ever takes over
# the game's own ink, we stop and the hub falls back to the type's 2D
# draw_selected (the old look), with one warning.
#
# A line: {"from": Vector3, "to": Vector3, "ink": "move" | "hull" | "attack",
#          "mark": "ring" | "dot" | "goal" | "post" | "none", "r": metres (-1:
#          the game's size), "key": int (grow-in restarts when `to` moves)}

const PATH := "res://scripts/ui/order_ink.gd"
const NEED := ["begin", "order", "end", "ink"]
const FAIL_FRAMES := 45

var hub = null
var ink = null
var failed := false
var proven := false
var why := ""
var _C: Dictionary = {}
var _inks: Dictionary = {}
var _marks: Dictionary = {}
var _misses := 0
var _was_empty := true


func setup(h) -> void:
	hub = h
	if not ResourceLoader.exists(PATH):
		_fail("%s not found" % PATH)
		return
	var S = load(PATH)
	if S == null or not (S is Script) or not S.can_instantiate():
		_fail("order_ink.gd did not load")
		return
	var have := {}
	for m in S.get_script_method_list():
		have[str(m["name"])] = true
	for n in NEED:
		if not have.has(n):
			_fail("order_ink.gd has no %s()" % n)
			return
	_C = S.get_script_constant_map()
	var ik = _C.get("Ink", {})
	_inks = ik if typeof(ik) == TYPE_DICTIONARY else {}
	var mk = _C.get("Mark", {})
	_marks = mk if typeof(mk) == TYPE_DICTIONARY else {}
	ink = S.new()
	if not (ink is Node3D):
		_fail("order_ink.gd is not a Node3D")
		ink = null
		return
	ink.name = "NativeOrderInk"
	h.add_child(ink)


func release() -> void:
	if ink != null and is_instance_valid(ink):
		ink.queue_free()
	ink = null


func hull_ring_r() -> float:
	return float(_C.get("HULL_RING_R", 1.3))


# Draw this frame's lines. True: the game's ink has them (or nothing to draw);
# false: draw the 2D fallback.
func draw(lines: Array) -> bool:
	if failed or ink == null or not is_instance_valid(ink):
		return false
	var g = hub.api.get_game()
	if g == null:
		return false
	if lines.is_empty() and _was_empty:
		return true
	_was_empty = lines.is_empty()
	var cmd = hub._cmd()
	var theirs = cmd.get("_ink") if cmd != null else null
	ink.begin(g)
	var on_screen := false
	for l in lines:
		var kind: int = int(_inks.get(str(l.get("ink", "hull")).to_upper(), _inks.get("HULL", 1)))
		var mark: int = int(_marks.get(str(l.get("mark", "ring")).to_upper(), _marks.get("RING", 2)))
		var col = ink.ink(kind, 1.0)
		var from: Vector3 = l["from"]
		var to: Vector3 = l["to"]
		ink.order(from, to, col, mark, true, float(_C.get("CLEAR_M", 0.46)), float(l.get("r", -1.0)), int(l.get("key", -1)))
		on_screen = on_screen or _seen(to) or _seen(from)
	var drew := int(ink.get("strokes")) if typeof(ink.get("strokes")) == TYPE_INT else -1
	if ink.has_method("flush"):
		ink.flush()
	ink.end()
	var drew2 := int(ink.get("strokes")) if typeof(ink.get("strokes")) == TYPE_INT else -1
	# begin() must not have made ours the game's ink
	if cmd != null and theirs != null and cmd.get("_ink") != theirs:
		cmd.set("_ink", theirs)
		_fail("order_ink.begin() replaced the game's command._ink; put back")
		return false
	if lines.is_empty():
		return true
	if drew > 0 or drew2 > 0:
		proven = true
		_misses = 0
		return true
	if drew < 0 and drew2 < 0:
		# no stroke counter in this build: trust it once it has run quietly
		proven = true
		return true
	if proven:
		return true
	if on_screen:
		_misses += 1
		if _misses >= FAIL_FRAMES:
			_fail("order_ink drew no strokes for our lines (%s)" % str(_state()))
			return false
	return false


func _seen(p: Vector3) -> bool:
	var cam = hub.api.get_camera()
	if cam == null or not is_instance_valid(cam) or cam.is_position_behind(p):
		return false
	var s: Vector2 = cam.unproject_position(p)
	return Rect2(Vector2.ZERO, cam.get_viewport().get_visible_rect().size).has_point(s)


func _state() -> Dictionary:
	var d := {}
	for k in ["_open", "_drew", "_prepped", "strokes", "_frame", "_ppm"]:
		d[k] = ink.get(k) if ink != null and is_instance_valid(ink) else null
	return d


func _fail(msg: String) -> void:
	failed = true
	why = msg
	hub.warn_once("order_ink", "native units: game order lines unavailable (%s); mod units use their own 2D lines." % msg)
	if ink != null and is_instance_valid(ink):
		ink.queue_free()
		ink = null
