extends Node
# Future Infantry (Future Soldier squad) v0.4 (docs/plan-future-soldier-squad.md).
#
#   Buy menu : FUTURE INFANTRY card in the Infantry tab. Left click buys and
#              queues a squad for training, right click cancels the last one.
#              Locked like the marksman (needs research); trains at the
#              barracks for squad.train_s, then walks out from base.
#   Insert   : same as clicking the card
#   F6       : datalink overlay on/off
#
# lib/shop.gd      the buy-menu card (lib/buy_card.gd) and card art export
# lib/names.gd     REX / BRUCE and the Future Infantry name pools
# lib/boost.gd     per-man class copy with better accuracy/speed/nerve
# lib/datalink.gd  shared enemy tracks from FS eyes, friendly drones, squad AI
# lib/overlay.gd   grey boxes + blue/red wireframes + x-ray, through walls
# lib/wallshot.gd  bursts through thin walls at tracked enemies
# lib/fire_control.gd  spreads targets, tasks men onto datalink flankers
#
# FS squads are marked with node metadata, so they survive Reload Mods (F9):
# on unload everything is put back, on load they are found and boosted again.
# Everything gameplay-related stands down in a live online match.

const META_SQUAD := "future_soldier"

var api = null
var B: Dictionary = {}
var boost = null
var link = null
var wall = null
var fc = null
var ov = null
var shop = null
var names = null
var _queue: Array = []         # paid squads training: {"left", "total", "price"}
var _last_sim := -1.0
var _shop_t := 0.0
var _draw_on := false
var _xray_t := 0.0

var _t := 0.0
var _roster_t := 0.0
var _friend_t := 0.0
var _hud_t := 0.0
var _team := 0
var _fs_squads: Array = []
var _members: Array = []
var _friends: Array = []
var _enemies: Array = []
var _was_in_match := false
var _pending: Dictionary = {}   # deploy waiting for a squad to appear: {"before", "t", "price"}


func _mod_init(a) -> void:
	api = a
	B = _load_balance()
	boost = _make("lib/boost.gd")
	link = _make("lib/datalink.gd")
	wall = _make("lib/wallshot.gd")
	fc = _make("lib/fire_control.gd")
	ov = _make("lib/overlay.gd")
	shop = _make("lib/shop.gd")
	names = _make("lib/names.gd")
	var card_script = api.load_script("lib/buy_card.gd")
	if boost == null or link == null or wall == null or fc == null or ov == null or shop == null or names == null or card_script == null:
		api.log_error("future_soldier: a helper script failed to compile; mod disabled.")
		return
	boost.setup(api, B.get("boost", {}), B.get("weapons", {}))
	link.setup(api, B.get("datalink", {}))
	fc.setup(api, B.get("fire_control", {}), link)
	wall.setup(api, B.get("wallshot", {}), link, fc)
	ov.setup(api, B.get("overlay", {}))
	api.add_overlay(ov)
	shop.setup(api, B.get("squad", {}), card_script, _order, _cancel)
	names.setup(api, B.get("names", {}))

	var price: int = int(B.get("squad", {}).get("price", 520))
	api.register_setting("overlay", {"type": "bool", "label": "Datalink overlay (F6)", "default": true})
	api.register_setting("friend_scope", {"type": "choice", "label": "Overlay friendlies", "options": ["Future Infantry only", "Nearby friendlies", "All friendlies"], "default": "Nearby friendlies"})
	api.register_setting("xray_mode", {"type": "choice", "label": "X-ray silhouettes on tracked enemies", "options": ["Behind cover only", "Always", "Off"], "default": "Behind cover only"})
	api.register_setting("wallshots", {"type": "bool", "label": "Shoot through thin walls", "default": true})
	api.register_setting("fire_control", {"type": "bool", "label": "Datalink fire control (spread fire, flank refocus)", "default": true})
	api.register_setting("deploy_at", {"type": "choice", "label": "Deploy at", "options": ["Base", "Camera centre"], "default": "Base"})
	api.register_setting("free_deploy", {"type": "bool", "label": "Free deploy (testing: no cost, research or training)", "default": false})
	api.register_setting("deploy_btn", {"type": "action", "label": "Buy Future Infantry squad (%d)" % price, "callback": func(_v): _order()})

	api.register_hotkey("fs_deploy", KEY_INSERT, "Future Infantry: buy squad", _order)
	api.register_hotkey("fs_overlay", KEY_F6, "Future Infantry: datalink overlay on/off", _toggle_overlay)
	if api.has_method("register_quick_button"):
		api.register_quick_button("fs_deploy", "Buy Future Infantry (%d)" % price, "Ins", _order, 20)
		api.register_quick_button("fs_overlay", "Datalink overlay", "F6", _toggle_overlay, 21)
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	set_process(true)
	api.log_info("Future Infantry v0.4 ready: buy-menu card (Infantry tab) or Insert, F6 = datalink overlay.")


func _mod_unload() -> void:
	set_process(false)
	_draw_on = false
	_refund_queue()
	if shop != null:
		shop.release()
	if RenderingServer.frame_pre_draw.is_connected(_on_pre_draw):
		RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
	if fc != null:
		fc.reset()
	if ov != null:
		ov.release()
	if boost != null:
		boost.restore_all()
	if wall != null:
		wall.stop()
	if link != null:
		link.reset()


func _make(rel: String):
	var S = api.load_script(rel)
	if S == null:
		api.log_error("future_soldier: cannot load " + rel)
		return null
	return S.new()


func _load_balance() -> Dictionary:
	var d = api.load_json("balance.json", {})
	if typeof(d) != TYPE_DICTIONARY or d.is_empty():
		api.log_warn("future_soldier: balance.json missing or invalid; using built-in defaults.")
		return {"squad": {"price": 520, "max_active": 3, "kinds": [0, 0, 0, 0, 0, 0, 2, 2, 1]}}
	return d


# =====================================================================
# Frame loop
# =====================================================================

func _process(delta: float) -> void:
	var in_match := _in_match()
	if not in_match:
		if _was_in_match:
			_was_in_match = false
			_stand_down()
		return
	_was_in_match = true
	var g = api.get_game()
	if _mp_live(g):
		_stand_down()
		ov.set_hud("DATALINK OFFLINE (online match)")
		return

	_t += delta
	var now := _now(g)
	_team = api.get_player_team()
	var sdt := 0.0
	if _last_sim >= 0.0:
		sdt = clampf(now - _last_sim, 0.0, 1.0)
	_last_sim = now

	_roster_t -= delta
	if _roster_t <= 0.0:
		_roster_t = 0.5
		_refresh_roster()
	_check_pending()
	_tick_queue(sdt)
	_shop_t -= delta
	if _shop_t <= 0.0:
		_shop_t = 0.1
		shop.tick(g, _card_state())

	if _members.is_empty():
		_stand_down()
		ov.set_hud("")
		return

	_enemies = _living_enemies()
	link.tick(delta, now, _team, _members, _fs_squads, _enemies)
	boost.tick(delta, _members)
	if _is_true(api.get_setting("fire_control", true)):
		fc.tick(delta, _fs_squads, _members)
	else:
		fc.reset()
	if _is_true(api.get_setting("wallshots", true)):
		wall.tick(delta, _members)

	var show := _is_true(api.get_setting("overlay", true))
	_friend_t -= delta
	if _friend_t <= 0.0:
		_friend_t = 0.25
		_friends = _pick_friends()
	_draw_on = show
	if not show:
		ov.clear()
	_xray_t -= delta
	if _xray_t <= 0.0:
		_xray_t = 0.2
		var mode := str(api.get_setting("xray_mode", "Behind cover only")) if show else "Off"
		ov.sync_xray(link.bodies(), mode, api.get_camera())

	_hud_t -= delta
	if _hud_t <= 0.0:
		_hud_t = 0.25
		ov.set_hud(_hud_text() if show else "")


# Drawn right before rendering, after every soldier has moved and been posed
# this frame, so boxes and wireframes sit on the models.
func _on_pre_draw() -> void:
	if not _draw_on or ov == null or not is_instance_valid(ov):
		return
	ov.draw(_friends, link.bodies(), api.get_camera(), fc.flankers, fc.flank_lines())


func _stand_down() -> void:
	_draw_on = false
	if not _in_match():
		_queue.clear()   # match over: nothing to refund into
		_last_sim = -1.0
	if fc != null:
		fc.reset()
	if ov != null:
		ov.release()
	if wall != null:
		wall.stop()
	if link != null:
		link.reset()


func _hud_text() -> String:
	var line := "DATALINK  %d sqd / %d men  |  tracks %d  (eyes %d, uav %d, squad %d)  |  UAV %d" % [
		_fs_squads.size(), _members.size(), link.tracks.size(),
		link.count_src("eyes"), link.count_src("uav"), link.count_src("squad"), link.drones_linked]
	if fc.flankers.size() > 0:
		line += "  |  FLANK x%d" % fc.flankers.size()
	if wall.shots > 0:
		line += "  |  wall shots %d, hits %d" % [wall.shots, wall.hits]
	return line + "  [F6]"


# =====================================================================
# Roster
# =====================================================================

func _refresh_roster() -> void:
	_fs_squads.clear()
	_members.clear()
	for sq in api.get_squads():
		if typeof(sq) != TYPE_OBJECT or not is_instance_valid(sq) or not sq.has_meta(META_SQUAD):
			continue
		_fs_squads.append(sq)
		if not sq.has_meta("fs_index"):
			_name_existing(sq)
		var list = sq.get("members")
		if typeof(list) != TYPE_ARRAY:
			continue
		for br in list:
			var body = _body_of(br)
			if body == null or not _alive(body):
				continue
			_members.append(body)
			boost.apply(body, br if not is_same(br, body) else body.get_node_or_null("Brain"))


# Squads deployed by an older version (or before names existed) get named
# the first time the roster sees them.
func _name_existing(sq) -> void:
	var bodies := []
	var list = sq.get("members")
	if typeof(list) == TYPE_ARRAY:
		for br in list:
			var b = _body_of(br)
			if b != null:
				bodies.append(b)
	names.name_squad(api.get_game(), sq, bodies, _body_of(sq.get("leader")))


func _living_enemies() -> Array:
	var out := []
	for s in api.get_soldiers():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and _team_of(s) != _team and _team_of(s) >= 0 and _alive(s):
			out.append(s)
	return out


func _pick_friends() -> Array:
	var scope = str(api.get_setting("friend_scope", "Nearby friendlies"))
	var out: Array = _members.duplicate()
	if scope == "Future Infantry only" or scope == "Future Soldier only":
		return out
	var r: float = float(B.get("overlay", {}).get("friend_radius_m", 60.0))
	var r2 := r * r
	var mine := {}
	for m in _members:
		mine[m.get_instance_id()] = true
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or mine.has(s.get_instance_id()):
			continue
		if _team_of(s) != _team or not _alive(s):
			continue
		if scope == "All friendlies":
			out.append(s)
			continue
		var p: Vector3 = s.global_position
		for m in _members:
			if m.global_position.distance_squared_to(p) <= r2:
				out.append(s)
				break
	return out


# =====================================================================
# Deploy
# =====================================================================

func _order() -> void:
	if not _in_match():
		api.notify("Start a match first.", "warn", 3.0)
		return
	var g = api.get_game()
	if _mp_live(g):
		api.notify("Future Infantry is off in online matches.", "warn", 3.0)
		return
	var sq_b: Dictionary = B.get("squad", {})
	var price: int = int(sq_b.get("price", 520))
	var cap: int = int(sq_b.get("max_active", 3))
	var free := _is_true(api.get_setting("free_deploy", false))
	if not free:
		var why := _lock_reason()
		if why != "":
			api.notify("Future Infantry: " + why, "warn", 3.0)
			return
	_refresh_roster()
	if _fs_squads.size() + _queue.size() + (0 if _pending.is_empty() else 1) >= cap:
		api.notify("Squad limit reached (%d Future Infantry squads)." % cap, "warn", 3.0)
		return
	var charged := 0
	if not free:
		var cmd = g.get("command")
		if cmd == null or not cmd.has_method("charge"):
			api.notify("Cannot reach the buy menu; purchase cancelled.", "error", 3.0)
			return
		var have: int = int(cmd.budget())
		if have < price:
			api.notify("Need %d for Future Infantry (have %d)." % [price, have], "warn", 3.0)
			return
		if not cmd.charge(price):
			api.notify("Purchase refused.", "warn", 3.0)
			return
		charged = price
	var secs: float = 0.0 if free else float(sq_b.get("train_s", 45.0))
	_queue.append({"left": secs, "total": maxf(secs, 0.001), "price": charged})
	if secs > 0.0:
		api.notify("Future Infantry training at the barracks (%d s)." % int(secs), "info", 2.5)


# Right click on the card: cancel the last squad in the queue, full refund.
func _cancel() -> void:
	if _queue.is_empty():
		return
	var it: Dictionary = _queue.pop_back()
	_refund(int(it["price"]))
	api.notify("Future Infantry training cancelled; refunded.", "info", 2.0)


func _tick_queue(sdt: float) -> void:
	if _queue.is_empty() or not _pending.is_empty():
		return
	var head: Dictionary = _queue[0]
	if float(head["left"]) > 0.0:
		if _lock_reason() != "" and not _is_true(api.get_setting("free_deploy", false)):
			return   # barracks/research lost: training pauses, like the game's queue
		head["left"] = float(head["left"]) - sdt
		if float(head["left"]) > 0.0:
			return
	_queue.pop_front()
	_spawn_now(int(head["price"]))


# Same lock as the game's marksman (squad.unlock_like_tool): needs research
# and a trainer. Returns the game's own reason text, "" when buyable.
func _lock_reason() -> String:
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd == null or typeof(cmd) != TYPE_OBJECT:
		return ""
	var t: int = int(B.get("squad", {}).get("unlock_like_tool", 12))
	var why := ""
	if cmd.has_method("tool_locked"):
		why = str(cmd.tool_locked(t))
	if why == "" and cmd.has_method("tool_available") and not _is_true(cmd.tool_available(t)):
		why = "Unavailable"
	return why


func _card_state() -> Dictionary:
	var sq_b: Dictionary = B.get("squad", {})
	var price: int = int(sq_b.get("price", 520))
	var free := _is_true(api.get_setting("free_deploy", false))
	var have := 0
	var cmd = api.get_game().get("command")
	if cmd != null and cmd.has_method("budget"):
		have = int(cmd.budget())
	var progress := -1.0
	var left := 0
	if not _queue.is_empty():
		var head: Dictionary = _queue[0]
		progress = 1.0 - float(head["left"]) / float(head["total"])
		left = int(ceil(maxf(0.0, float(head["left"]))))
	return {"price": price, "affordable": free or have >= price,
		"locked": "" if free else _lock_reason(), "progress": progress,
		"secs_left": left, "queued": _queue.size(), "active": _fs_squads.size(),
		"cap": int(sq_b.get("max_active", 3))}


func _refund(price: int) -> void:
	if price <= 0:
		return
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd != null and cmd.has_method("refund"):
		cmd.refund(price)


func _refund_queue() -> void:
	if _in_match():
		for it in _queue:
			_refund(int(it["price"]))
	_queue.clear()


func _spawn_now(charged: int) -> void:
	var g = api.get_game()
	var sq_b: Dictionary = B.get("squad", {})
	var team: int = api.get_player_team()
	var from := Vector3.INF
	if str(api.get_setting("deploy_at", "Base")) == "Camera centre":
		from = _camera_ground()
	var kinds: Array = []
	for k in sq_b.get("kinds", [0, 0, 0, 0, 0, 0, 2, 2, 1]):
		kinds.append(int(k))
	var before := {}
	for s in api.get_squads():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s):
			before[s.get_instance_id()] = true
	var index: int = _team_squad_count(team)
	api.log_info("future_soldier: _spawn_squad(team=%d, index=%d, from=%s, kinds=%s)" % [team, index, str(from), str(kinds)])
	var sq = g.call("_spawn_squad", team, index, from, kinds, [])
	_pending = {"before": before, "t": _t, "price": charged}
	if typeof(sq) == TYPE_OBJECT and is_instance_valid(sq):
		_claim(sq)
	else:
		api.log_warn("future_soldier: _spawn_squad returned %s; waiting for a new squad to appear." % str(sq))


func _check_pending() -> void:
	if _pending.is_empty():
		return
	var before: Dictionary = _pending["before"]
	for s in api.get_squads():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or before.has(s.get_instance_id()):
			continue
		if _team_of(s) == api.get_player_team() and not s.has_meta(META_SQUAD):
			_claim(s)
			return
	if _t - float(_pending["t"]) > 2.0:
		var price: int = int(_pending["price"])
		_pending = {}
		_refund(price)
		api.notify("Deploy failed (no squad spawned); refunded. See the DefiladeSE log.", "error", 4.0)
		api.log_error("future_soldier: no new squad appeared within 2 s of _spawn_squad.")


func _claim(sq) -> void:
	_pending = {}
	sq.set_meta(META_SQUAD, true)
	var n := 0
	var brains := []
	var bodies := []
	var list = sq.get("members")
	if typeof(list) == TYPE_ARRAY:
		n = list.size()
		brains = list.duplicate()
		for br in list:
			var b = _body_of(br)
			if b != null:
				bodies.append(b)
	names.name_squad(api.get_game(), sq, bodies, _body_of(sq.get("leader")))
	_refresh_roster()
	api.notify("Future Infantry squad %d ready (%d men). Datalink up." % [int(sq.get_meta("fs_index", 0)) + 1, n], "success", 3.0)
	api.log_info("future_soldier: claimed squad %s with %d men" % [sq.name, n])
	var cmd = api.get_game().get("command")
	if cmd != null and cmd.has_method("select_units") and not brains.is_empty():
		cmd.select_units(brains, [], false)


func _team_squad_count(team: int) -> int:
	var n := 0
	for s in api.get_squads():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and _team_of(s) == team:
			n += 1
	return n


func _camera_ground() -> Vector3:
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return Vector3.INF
	var centre: Vector2 = cam.get_viewport().get_visible_rect().size * 0.5
	var o: Vector3 = cam.project_ray_origin(centre)
	var d: Vector3 = cam.project_ray_normal(centre)
	var hit: Dictionary = cam.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 3000.0, 1))
	if not hit.is_empty():
		return hit["position"]
	if absf(d.y) > 0.001:
		var k := -o.y / d.y
		if k > 0.0:
			return o + d * k
	return Vector3.INF


func _toggle_overlay() -> void:
	var on := not _is_true(api.get_setting("overlay", true))
	api.set_setting("overlay", on)
	api.notify("Datalink overlay " + ("on" if on else "off"), "info", 1.5)


# =====================================================================
# Helpers
# =====================================================================

# api.is_in_match() reads Main._menu_in_match, which is false in real matches.
func _in_match() -> bool:
	return api.get_game() != null and (api.get_soldiers().size() > 0 or api.get_squads().size() > 0)


func _mp_live(g) -> bool:
	if g == null:
		return false
	var ng = g.get("net_game")
	if typeof(ng) != TYPE_OBJECT or not is_instance_valid(ng) or not ng.has_method("is_live"):
		return false
	return _is_true(ng.is_live())


func _now(g) -> float:
	var t = g.get("sim_time")
	return float(t) if typeof(t) == TYPE_FLOAT else _t


func _team_of(o) -> int:
	var t = o.get("team")
	return int(t) if typeof(t) == TYPE_INT else -99


func _alive(o) -> bool:
	var d = o.get("dead")
	var r = o.get("retired")
	return not ((typeof(d) == TYPE_BOOL and d) or (typeof(r) == TYPE_BOOL and r))


func _is_true(v) -> bool:
	return typeof(v) == TYPE_BOOL and v


# Squad members are soldier_brain nodes; their `body` is the soldier.
func _body_of(m):
	if m == null or typeof(m) != TYPE_OBJECT or not is_instance_valid(m):
		return null
	if m is CharacterBody3D:
		return m
	var b = m.get("body")
	if typeof(b) == TYPE_OBJECT and b != null and is_instance_valid(b):
		return b
	return null
