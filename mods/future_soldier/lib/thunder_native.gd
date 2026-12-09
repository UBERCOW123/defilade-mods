extends RefCounted
# The Thunder on the native unit layer (lib/native/units.gd): one type
# definition gives every Thunder a roster tile, a world mark, a unit card,
# selection (tile, mark or model click, shift, double-click, box, control
# groups, Esc), right-click orders and its buy card. Replaces
# lib/thunder_ui.gd (tiles + selection) and lib/thunder_card.gd (card).
#
#   tile / mark   the Thunder's plan-view mark (art/thunder_mark.png); number:
#                 Hellfires left; bar: airframe; orange line: fuel, once low
#   card          TILT-ROTOR UAV / callsign / Eagle Eye line; the sortie as
#                 the rank track; hulls killed, Hellfires fired, airframe %;
#                 HELLFIRE and FLARES cells, FUEL dots (the game's ammo ink),
#                 an AUTO RE-ARM switch; sensor and Hellfire mode rows; order
#                 buttons ORBIT (toggle), HOVER (stop here), TARGET (pick an
#                 enemy vehicle: the next left click orders a Hellfire on it)
#                 and the weapons mode FIRE AT WILL / ORDERS / HOLD FIRE;
#                 status, RECALL (F4) and WATCH
#   right click   on an enemy vehicle: Hellfire; elsewhere: fly there and orbit
#   order lines   while selected, the game's own order ink (order_ink.gd via
#                 lib/native/order_lines.gd): a hull line from under it to the
#                 point it orbits, with the game's hull ring; an attack line to
#                 the vehicle it has a Hellfire order on. If the game's ink
#                 can't be driven: the old ring and dashed line (draw_selected)

const TYPE := "thunder"
const TRACK := ["PAD", "CLIMB", "TRANSIT", "ORBIT", "RTB"]
const WORDS := {"PARKED": "ON THE GROUND", "LIFT": "TAKING OFF", "CONVERT": "CONVERTING", "CRUISE": "EN ROUTE",
	"ORBIT": "ON STATION", "RETURN": "RETURNING", "HOVER_IN": "LANDING", "DESCEND": "LANDING", "DOWN": "SHOT DOWN",
	"HOLD": "HOVERING"}
const WEAPONS := [["auto", "FIRE AT WILL"], ["orders", "ORDERS"], ["hold", "HOLD FIRE"]]

var api = null
var hub = null
var ctl = null      # lib/thunder.gd
var mark: Texture2D = null
var L = null        # lib/native/look.gd (tones)


func setup(a, native_hub, controller) -> void:
	api = a
	hub = native_hub
	ctl = controller
	L = hub.look
	mark = api.load_texture("art/thunder_mark.png")
	hub.define_type(TYPE, {
		"kind": "air",
		"title": "Thunder UAV",
		"kicker": "TILT-ROTOR UAV",
		"icon": mark,
		"photo": api.load_texture("art/thunder_photo.png"),
		"lift_m": 3.6,
		"alive": func(b): return b.alive(),
		"tile_vm": _tile_vm,
		"tip": _tip,
		"card_vm": _card_vm,
		"on_button": _on_button,
		"on_switch": _on_switch,
		"on_pick": _on_pick,
		"pick_mark": _pick_mark,
		"pick_hint": func(b, _id: String): return "%s: left click an enemy vehicle for a Hellfire. Esc or right click: cancel." % b.callsign,
		"on_order": _on_order,
		"on_select": func(nodes: Array): ctl.selected = nodes.duplicate(),
		"order_line": _order_line,
		"draw_selected": _draw_selected,
	})


# Every frame or so: the layer's Thunders are the controller's bodies.
func tick() -> void:
	hub.sync(TYPE, ctl.bodies)


# The Thunder's buy card through the layer's one buy path.
# Its art: cfg card_art (art/thunder_card.png, rendered from the model by
# tools/thunder_photo.py), else the unit-card photo, never the Apache's.
func add_buy(cfg: Dictionary, card_on_buy: Callable, state: Callable, enabled: Callable) -> void:
	var c := cfg.duplicate()
	var art := str(c.get("card_art", "art/thunder_card.png"))
	if art == "" or not FileAccess.file_exists(str(api.mod_dir).path_join(art)):
		c["card_art"] = "art/thunder_photo.png"
	hub.buy.add(TYPE, c, card_on_buy, func(): ctl.cancel(), state, enabled)


# ---------------------------------------------------------------------------

func _tile_vm(b) -> Dictionary:
	var fuel: float = clampf(b.fuel / maxf(1.0, b.endurance()), 0.0, 1.0)
	return {"count": str(b.hellfires), "str": clampf(b.hp / maxf(1.0, b.max_hp()), 0.0, 1.0),
		"lit": b.flying(), "down": not b.alive(), "line": fuel if fuel < 0.35 else -1.0}


func _tip(b) -> String:
	return "%s (Thunder UAV)\nNumber: Hellfires left. Bar: airframe. Orange line: fuel low.\nClick: select. Double-click: look at it.\nSelected, right click: on an enemy vehicle = Hellfire, elsewhere = orbit there.\nCard: ORBIT, HOVER, TARGET, weapons mode, AUTO RE-ARM." % b.callsign


func _card_vm(b) -> Dictionary:
	var hpk: float = clampf(b.hp / maxf(1.0, b.max_hp()), 0.0, 1.0)
	var fuel: float = clampf(b.fuel / maxf(1.0, b.endurance()), 0.0, 1.0)
	var sight := int(ctl.B.get("sight_m", 220))
	var st: String = b.word()
	var tone: int = L.GOODT
	if st == "DOWN":
		tone = L.BADT
	elif st in ["RETURN", "HOVER_IN", "DESCEND"]:
		tone = L.WARNT
	var mode: String = str(ctl.hf_mode).to_upper()
	var can_recall: bool = b.flying() and not b.busy_landing() and st != "RETURN"
	var gone: bool = st == "DOWN"
	var hf_off: bool = ctl.hf_mode == "Off"
	var weapons := []
	for w in WEAPONS:
		# FIRE AT WILL only acts with the Hellfire setting on Auto
		weapons.append({"id": "w_" + w[0], "label": w[1], "lit": b.weapons == w[0] and not hf_off,
			"off": gone or hf_off or (w[0] == "auto" and ctl.hf_mode != "Auto")})
	return {
		"title": str(b.callsign),
		"line": "EAGLE EYE LINK" if b.sensing() else "EAGLE EYE OFF",
		"line_tone": L.GOLDT if b.sensing() else L.DIMT,
		"line_note": "%d M SENSOR" % sight,
		"track": {"steps": TRACK, "at": _track_step(st)},
		"stats": [[str(int(b.tally["kills"])), "HULLS", L.CALM], [str(int(b.tally["fired"])), "FIRED", L.CALM],
			[str(int(round(hpk * 100.0))), "AIRFRAME", L.CALM if hpk > 0.4 else L.BADT, "%"]],
		"plan": {"word": "NOT HIT" if hpk >= 0.999 else ("DAMAGED" if hpk > 0.4 else "CRITICAL"),
			"tone": L.CALM if hpk >= 0.999 else (L.WARNT if hpk > 0.4 else L.BADT)},
		"stores": [{"label": "HELLFIRE", "have": b.hellfires, "most": b.carry()},
			{"label": "FLARES", "have": b.flare_salvos, "most": int(ctl.B.get("flare_salvos", 2))},
			{"label": "FUEL", "have": int(round(fuel * 100.0)), "most": 100, "dots": true}],
		"switches": [{"id": "rearm", "label": "AUTO RE-ARM", "on": b.auto_rearm, "off": gone}],
		"rows": [{"tag": "EO/IR", "value": "%d M" % sight, "role": "SENSOR"},
			{"tag": "HF", "value": "ORDERS ONLY" if mode == "ORDERS" else mode, "role": "WEAPONS"}],
		"orders": [
			[{"id": "orbit", "label": "ORBIT", "lit": b.orbit_on and b.flying() and not b.busy_landing(), "off": gone or b.busy_landing()},
			{"id": "hover", "label": "HOVER", "lit": st == "HOLD", "off": gone or b.busy_landing()},
			{"id": "target", "label": "TARGET", "pick": true, "off": gone or hf_off or b.hellfires <= 0}],
			weapons],
		"status": {"word": str(WORDS.get(st, st)), "tone": tone},
		"buttons": [{"id": "recall", "label": "RECALL (F4)", "on": can_recall}, {"id": "watch", "label": "WATCH"}],
	}


func _track_step(st: String) -> int:
	match st:
		"PARKED", "DOWN":
			return 0
		"LIFT":
			return 1
		"CONVERT", "CRUISE":
			return 2
		"ORBIT", "HOLD":
			return 3
	return 4


func _on_button(b, id: String) -> String:
	match id:
		"recall":
			if b.recall():
				return "%s returning to land." % b.callsign
		"orbit":
			return b.set_orbit(not b.orbit_on)
		"hover":
			var m: String = b.hover_here()
			return m if m != "" else "%s can't hover now." % b.callsign
		"rearm":
			return _on_switch(b, id, not b.auto_rearm)
		"w_auto", "w_orders", "w_hold":
			b.weapons = id.substr(2)
			var say := {"auto": "weapons free", "orders": "Hellfires on orders only", "hold": "holding fire"}
			return "%s: %s." % [b.callsign, say[b.weapons]]
	return ""


func _on_switch(b, id: String, on: bool) -> String:
	if id == "rearm":
		b.auto_rearm = on
		return "%s: auto re-arm %s." % [b.callsign, "on" if on else "off"]
	return ""


# TARGET pick: the enemy vehicle under the click (the game's hover target if it
# is an enemy vehicle, else the nearest to the cursor's line of sight).
func _pick_target(ctx: Dictionary):
	var v = ctx.get("under")
	if typeof(v) == TYPE_OBJECT and v != null and is_instance_valid(v):
		var t = v.get("team")
		var g = api.get_game()
		var vs = g.get("vehicles") if g != null else null
		if typeof(vs) == TYPE_ARRAY and vs.has(v) and typeof(t) == TYPE_INT and int(t) != ctl._team and ctl._alive(v):
			return v
	return ctl.vehicle_under(ctx["ray_o"], ctx["ray_dir"])


func _on_pick(b, _id: String, ctx: Dictionary) -> String:
	if b.hellfires <= 0:
		return "%s: no Hellfires left." % b.callsign
	var v = _pick_target(ctx)
	if v == null or not ctl._alive(v):
		return ""   # stay armed
	return ctl.order_hellfire_on(b, v)


func _pick_mark(_b, _id: String, ctx: Dictionary) -> Vector3:
	var v = _pick_target(ctx)
	if v == null or not ctl._alive(v) or not (v is Node3D):
		return Vector3.INF
	return v.global_position


# Right click with Thunders selected (ctl.selected is kept in step by
# on_select): Hellfire on an enemy vehicle under the cursor, else orbit there.
func _on_order(_nodes: Array, ctx: Dictionary) -> String:
	var v = _pick_target(ctx)   # the game's hover target first, as TARGET does
	if v != null:
		return ctl.order_hellfire_vehicle(v)
	return ctl.order_orbit(ctl.cursor_ground())


func _order_line(b) -> Array:
	if not b.alive() or not b.flying():
		return []
	var p: Vector3 = b.global_position
	var o = ctl._orders.get(b.get_instance_id())
	if typeof(o) == TYPE_DICTIONARY:
		var v = o.get("v")
		if typeof(v) == TYPE_OBJECT and v != null and is_instance_valid(v) and v is Node3D and not bool(v.get("dead")):
			var t: Vector3 = v.global_position
			return [{"from": Vector3(p.x, t.y, p.z), "to": t, "ink": "attack", "mark": "none"}]
	var st: Vector3 = b.station
	if st == Vector3.INF or b.busy_landing():
		return []
	return [{"from": Vector3(p.x, st.y, p.z), "to": st, "ink": "hull", "mark": "ring", "r": hub.lines.hull_ring_r()}]


func _draw_selected(ci: CanvasItem, b, cam) -> void:
	var col := Color(0.55, 0.9, 1.0, 0.9)
	var p: Vector3 = b.global_position
	if not cam.is_position_behind(p):
		ci.draw_arc(cam.unproject_position(p), 22.0, 0.0, TAU, 32, col, 2.0)
	var st: Vector3 = b.station
	if b.flying() and st != Vector3.INF and not cam.is_position_behind(st):
		var ss: Vector2 = cam.unproject_position(st)
		ci.draw_arc(ss, 10.0, 0.0, TAU, 20, Color(col, 0.6), 1.5)
		if not cam.is_position_behind(p):
			ci.draw_dashed_line(cam.unproject_position(p), ss, Color(col, 0.45), 1.0, 6.0)
