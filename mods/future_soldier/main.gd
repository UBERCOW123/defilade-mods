extends Node
# Future Infantry (Future Soldier squad) v0.14.1 (docs/plan-future-soldier-squad.md).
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
# lib/threat.gd    scores every tracked enemy (weapon, aim, fire, range, exposure)
# lib/fire_control.gd  matches men to enemies by threat, overwatch, flank refocus
# lib/tactics.gd   exposure, prone, crawl, unpin, counter-fire, casualty drill, spacing
# lib/posture.gd  overwatch / standoff / garrison posts, smoke-screened moves
# lib/suppressor.gd  suppressed fire: enemies struggle to place our shooters
# lib/panel.gd    in-game tactics panel while the squad is selected
# lib/thunder.gd   Thunder VTOL UAV: own buy card (Vehicles tab), F5 orbit / F4 return, Eagle Eye sensor
# lib/at_drones.gd AT drone operator (own role, M8): 3 heat-homing strike drones, from cover, at Eagle Eye vehicles
# lib/at_drone_body.gd  the mod's own AT drone in flight (homing, top-attack dive, warhead)
# lib/aar.gd       after-action numbers per engagement -> out/aar/
#
# Every Future Infantry man carries node metadata (fs_member, fs_index,
# fs_name), so membership follows the men, not the squad object: forming,
# disbanding or regrouping them in the game's squad UI keeps the datalink,
# and Reload Mods (F9) finds and boosts them again. The squads they are in
# right now are read from each man's brain.
# Everything gameplay-related stands down in a live online match.

const META_SQUAD := "future_soldier"   # v0.4 squad tag (migrated on sight)
const META_MEMBER := "fs_member"
const META_INDEX := "fs_index"

var api = null
var B: Dictionary = {}
var boost = null
var link = null
var wall = null
var fc = null
var threat = null
var aar = null
var tac = null
var posture = null
var supp = null
var skin = null    # our men's own texture atlases (lib/skin.gd)
var types = null   # the squad's unit types, one registry every module reads (lib/types.gd)
var role_ui = null # our types' titles, tags and cards in the game's unit panel (lib/role_ui.gd)
var badges = null  # our types' over-head icons (lib/type_badges.gd)
var proof_labels = null  # Eagle Eye proof view labels (lib/proof_labels.gd, F8)
var gl = null      # grenadier's precision launcher (lib/grenadier.gd)
var thunder = null  # Thunder VTOL UAVs (lib/thunder.gd, lib/thunder_body.gd)
var native = null  # the native unit layer: roster tiles, world marks, unit card, selection, buy cards (lib/native/units.gd)
var thunder_native = null # the Thunder on that layer (lib/thunder_native.gd)
var atd = null     # AT drone operator's strike drones (lib/at_drones.gd)
var panel = null
var _panel_t := 0.0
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
var _units := 0                 # Future Infantry squads still alive (distinct fs_index)
var _audit_t := 3.0
var _time_scale_seen := 1.0
var _aar_t := 0.0

# Release build (tools/build_release.py puts release.json in the packaged mod;
# the dev mod has none): settings it lists are fixed to those values and kept
# out of the Settings menu, its hotkeys list is left unbound, its balance block
# is merged over balance.json, and the HUD is the compact one.
var release := false
var _forced: Dictionary = {}
var _no_keys: Array = []
var _defaults: Dictionary = {}   # release build: different defaults for settings it still shows


const OWNER_META := "future_infantry_owner"   # mod id of the Future Infantry copy that runs
var _owner := false


func _mod_init(a) -> void:
	api = a
	# One copy at a time: the dev mod (future_soldier) and the release
	# (future_infantry) are the same mod and would double every unit, card and
	# hotkey. The first to load runs; the other stands down until it unloads.
	if Engine.has_meta(OWNER_META) and str(Engine.get_meta(OWNER_META)) != str(api.mod_id):
		api.log_warn("future_soldier: Future Infantry already runs as '%s'; this copy ('%s') stands down. Disable one of them in the Mods menu." % [str(Engine.get_meta(OWNER_META)), str(api.mod_id)])
		api.notify("Two copies of Future Infantry are installed: '%s' is running, '%s' is idle. Disable one in the Mods menu." % [str(Engine.get_meta(OWNER_META)), str(api.mod_id)], "warn", 6.0)
		return
	Engine.set_meta(OWNER_META, str(api.mod_id))
	_owner = true
	_check_all_libs()
	B = _load_balance()
	_load_release()
	types = _make("lib/types.gd")
	if types == null:
		api.log_error("future_soldier: lib/types.gd failed to compile; mod disabled.")
		return
	types.setup(api, B.get("types", {}))
	boost = _make("lib/boost.gd")
	link = _make("lib/datalink.gd")
	wall = _make("lib/wallshot.gd")
	threat = _make("lib/threat.gd")
	fc = _make("lib/fire_control.gd")
	aar = _make("lib/aar.gd")
	tac = _make("lib/tactics.gd")
	posture = _make("lib/posture.gd")
	supp = _make("lib/suppressor.gd")
	ov = _make("lib/overlay.gd")
	shop = _make("lib/shop.gd")
	names = _make("lib/names.gd")
	var card_script = api.load_script("lib/buy_card.gd")
	if boost == null or link == null or wall == null or fc == null or threat == null or aar == null or tac == null or posture == null or supp == null or ov == null or shop == null or names == null or card_script == null:
		api.log_error("future_soldier: a helper script failed to compile; mod disabled.")
		return
	boost.types = types
	boost.setup(api, B.get("boost", {}), B.get("weapons", {}))
	link.setup(api, B.get("datalink", {}))
	threat.setup(B.get("threat", {}), link)
	fc.setup(api, B.get("fire_control", {}), link, threat)
	wall.setup(api, B.get("wallshot", {}), link, fc)
	ov.setup(api, B.get("overlay", {}))
	ov.link = link
	api.add_overlay(ov)
	shop.setup(api, B.get("squad", {}), card_script, _order, _cancel)
	names.setup(api, B.get("names", {}))
	tac.setup(api, B.get("tactics", {}), link, threat, fc, wall)
	fc.tac = tac
	aar.setup(api, B.get("aar", {}), link, fc, wall, names)
	aar.tac = tac
	posture.types = types
	posture.setup(api, B.get("posture", {}), link, tac)
	supp.setup(api, B.get("suppressor", {}))
	skin = _make("lib/skin.gd")
	if skin != null:
		skin.types = types
		skin.setup(api, B.get("skin", {}))
	role_ui = _make("lib/role_ui.gd")
	if role_ui != null:
		role_ui.setup(api, B.get("role_ui", {}), types)
	aar.extras ={"posture": posture, "suppressor": supp}
	gl = _make("lib/grenadier.gd")
	if gl != null:
		gl.setup(api, B.get("grenadier", {}), link, tac, wall)
		aar.extras["grenadier"] = gl
	else:
		api.log_warn("future_soldier: grenadier launcher failed to load; the grenadier fights as a rifleman.")
	atd = _make("lib/at_drones.gd")
	var at_body = api.load_script("lib/at_drone_body.gd")
	if atd != null and at_body != null:
		atd.setup(api, B.get("at_drone", {}), link, tac, at_body)
		aar.extras["at_drone"] = atd
	else:
		atd = null
		api.log_warn("future_soldier: AT drones failed to load; the AT drone operator fights as a rifleman.")
	thunder = _make("lib/thunder.gd")
	var th_body = api.load_script("lib/thunder_body.gd")
	var th_missile = api.load_script("lib/thunder_hellfire.gd")
	if th_missile == null:
		api.log_warn("future_soldier: Thunder Hellfires failed to load; the Thunder flies unarmed.")
	if thunder != null and th_body != null:
		thunder.setup(api, B.get("thunder", {}), link, th_body, th_missile,
			api.load_script("lib/thunder_threat.gd"), api.load_script("lib/thunder_incoming.gd"),
			api.load_script("lib/thunder_flares.gd"), api.load_script("lib/thunder_fog.gd"))
		if thunder.threat == null:
			api.log_warn("future_soldier: Thunder enemy fire failed to load; enemies won't shoot at it.")
	else:
		thunder = null
		api.log_warn("future_soldier: Thunder UAV failed to load.")
	if thunder != null and atd != null:
		# auto Hellfires and auto AT drones don't both go for one hull
		thunder.peer = atd
		atd.peer = thunder
	native = _make_native()
	if thunder != null and native != null:
		thunder_native = _make("lib/thunder_native.gd")
		if thunder_native != null:
			thunder_native.setup(api, native, thunder)
			thunder_native.add_buy(B.get("thunder", {}), _order_thunder,
				func(): return thunder.card_state(_is_true(_opt("free_deploy", false)), str(_opt("buy_card_text", "Mod style")) != "Game look"),
				func(): return _is_true(_opt("thunder", true)))
	elif thunder != null:
		api.log_warn("future_soldier: the native unit layer failed to load; the Thunder has no tile, mark, card or buy card.")
	var panel_script = api.load_script("lib/panel.gd")
	if panel_script != null and ov.ui_layer != null:
		panel = panel_script.new()
		panel.setup(api, posture)
		ov.ui_layer.add_child(panel)
	var badge_script = api.load_script("lib/type_badges.gd")
	if badge_script != null and ov.ui_layer != null:
		badges = badge_script.new()
		badges.setup(api, types, B.get("role_ui", {}).get("badges", {}))
		badges.visible = false
		ov.ui_layer.add_child(badges)
	var proof_script = api.load_script("lib/proof_labels.gd")
	if proof_script != null and ov.ui_layer != null:
		proof_labels = proof_script.new()
		proof_labels.setup(api)
		proof_labels.visible = false
		ov.ui_layer.add_child(proof_labels)

	var price: int = int(B.get("squad", {}).get("price", 520))
	_reg("overlay", {"type": "bool", "label": "Datalink overlay (F6)", "default": true})
	_reg("overlay_box", {"type": "choice", "label": "Overlay box style", "options": ["L corners", "Camera panel", "Box (original)"], "default": "L corners"})
	_reg("overlay_detail", {"type": "choice", "label": "Overlay detail (Original: full skeleton on everything; Sensor-graded: drawn as well as each source can see; Sensor-limited: plus range, noise and network limits)", "options": ["Sensor-limited", "Sensor-graded", "Original"], "default": "Sensor-limited"})
	_reg("overlay_renderer", {"type": "choice", "label": "Overlay renderer (flicker test: CPU (old) is the pre-GPU overlay, original look only)", "options": ["GPU", "CPU (old)"], "default": "GPU"})
	_reg("overlay_debug", {"type": "choice", "label": "Overlay debug (flicker test: Hard lines = no anti-aliasing or glow; Frame log = 5 s of per-frame timing for the friendly nearest the screen centre, to out/)", "options": ["Off", "Hard lines", "Frame log"], "default": "Off"})
	_reg("friend_scope", {"type": "choice", "label": "Overlay friendlies", "options": ["Future Infantry only", "Nearby friendlies", "All friendlies"], "default": "Nearby friendlies"})
	_reg("xray_mode", {"type": "choice", "label": "X-ray silhouettes on tracked enemies", "options": ["Behind cover only", "Always", "Off"], "default": "Behind cover only"})
	_reg("wallshots", {"type": "bool", "label": "Shoot through thin walls", "default": true})
	_reg("fire_control", {"type": "bool", "label": "Datalink fire control (spread fire, flank refocus)", "default": true})
	_reg("tactics", {"type": "bool", "label": "Squad tactics (prone, counter-fire, unpin, casualty drill, spacing)", "default": true})
	_reg("posture", {"type": "bool", "label": "Squad posture (overwatch, standoff, garrison, smoke moves; set per squad in the in-game panel)", "default": true})
	_reg("tactics_panel", {"type": "bool", "label": "In-game tactics panel when Future Infantry is selected", "default": true})
	_reg("grenadier", {"type": "bool", "label": "Grenadier launcher (airburst on defilade, wall breach, counter-air)", "default": true})
	_reg("at_drones", {"type": "choice", "label": "AT drone operator (3 drones, from cover, at vehicles on Eagle Eye; F7 = strike vehicle under cursor)", "options": ["Auto: best spotted vehicle", "Player orders only (F7)", "Off"], "default": "Auto: best spotted vehicle"})
	_reg("at_drone_test", {"type": "bool", "label": "AT drone test mode (ignore spotted / cover / reach rules)", "default": false})
	_reg("suppressor_hearing",{"type": "bool", "label": "Suppressors: enemies struggle to place our shooters by ear", "default": true})
	_reg("skin_look", {"type": "choice", "label": "Future Infantry skin (Universal = AI-edited textures; Scripted = tools/skin_auto.py + helmet sensors, visor, suppressor; V3 = Scripted, everyone in the same outfit (look 4, no NVG), no visor, blue armband only)", "options": ["V3", "Universal", "Scripted", "Off"], "default": "V3"})
	_reg("role_ui", {"type": "bool", "label": "Own unit types in the game UI (titles, tags and photos in the unit panel, roster and squad pips)", "default": true})
	_reg("proof_lines", {"type": "bool", "label": "Eagle Eye proof view (F8): a line from whoever sees each enemy, countdown on remembered ones", "default": false})
	_reg("type_badges", {"type": "bool", "label": "Icons over the grenadier and AT drone operator (the game has none for riflemen)", "default": true})
	_reg("thunder", {"type": "bool", "label": "Thunder VTOL UAV (buy card in the Vehicles tab; F5 = orbit the point under the cursor, F4 = return and land; feeds Eagle Eye)", "default": true})
	_reg("thunder_hellfire", {"type": "choice", "label": "Thunder Hellfires (4 in internal bays; F3 = Hellfire on the vehicle under the cursor)", "options": ["Auto: best vehicle in sight", "Player orders only (F3)", "Off"], "default": "Auto: best vehicle in sight"})
	_reg("thunder_enemy_fire", {"type": "bool", "label": "Enemies shoot at the Thunder (MANPADS, RPGs, AA guns, MGs)", "default": true})
	_reg("buy_card_text",{"type": "choice", "label": "Buy card text", "options": ["Mod style", "Game look"], "default": "Mod style"})
	_reg("deploy_at", {"type": "choice", "label": "Deploy at", "options": ["Base", "Camera centre"], "default": "Base"})
	_reg("free_deploy", {"type": "bool", "label": "Free deploy (testing: no cost, research or training)", "default": false})
	_reg("deploy_btn", {"type": "action", "label": "Buy Future Infantry squad (%d)" % price, "callback": func(_v): _order()})

	_hotkey("fs_deploy", KEY_INSERT, "Future Infantry: buy squad", _order)
	_hotkey("fs_overlay", KEY_F6, "Future Infantry: datalink overlay on/off", _toggle_overlay)
	_hotkey("fs_proof", KEY_F8, "Future Infantry: Eagle Eye proof lines (who sees each enemy) on/off", _toggle_proof)
	_hotkey("fs_uav_orbit", KEY_F5, "Thunder UAV: orbit the point under the cursor (launches if none is up)", _thunder_orbit)
	_hotkey("fs_uav_hellfire", KEY_F3, "Thunder UAV: Hellfire on the enemy vehicle under the cursor", _thunder_hellfire)
	_hotkey("fs_uav_home", KEY_F4, "Thunder UAV: all return to base and land", _thunder_home)
	_hotkey("fs_at_strike", KEY_F7, "Future Infantry: AT drone strike on the vehicle under the cursor", _order_strike)
	if api.has_method("register_quick_button"):
		api.register_quick_button("fs_deploy", "Buy Future Infantry (%d)" % price, "Ins", _order, 20)
		api.register_quick_button("fs_overlay", "Datalink overlay", "F6", _toggle_overlay, 21)
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	set_process(true)
	if release:
		api.log_info("Future Infantry v0.14.1 ready: buy-menu card (Infantry tab) or Insert, F6 = datalink overlay, select the squad for the tactics panel.")
	else:
		api.log_info("Future Infantry v0.14.1 (dev) ready: buy-menu card (Infantry tab) or Insert, F6 = datalink overlay, select the squad for the tactics panel, after-action reports in out/aar.")


func _mod_unload() -> void:
	set_process(false)
	_draw_on = false
	if not _owner:
		return   # the idle copy: nothing was set up
	_owner = false
	if Engine.has_meta(OWNER_META) and str(Engine.get_meta(OWNER_META)) == str(api.mod_id):
		Engine.remove_meta(OWNER_META)
	if aar != null:
		aar.close("unload")
	_refund_queue()
	if skin != null:
		skin.stand_down()
	if role_ui != null:
		role_ui.release()
	if badges != null and is_instance_valid(badges):
		badges.queue_free()
		badges = null
	if proof_labels != null and is_instance_valid(proof_labels):
		proof_labels.queue_free()
		proof_labels = null
	if types != null:
		types.release()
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
	if gl != null:
		gl.reset()
	if atd != null:
		atd.new_match()
		atd.peer = null   # break the thunder <-> atd reference cycle (RefCounted)
	if thunder != null:
		thunder.new_match()
		thunder.peer = null
		thunder.threat = null   # thunder_threat.gd holds the controller back
	if native != null and is_instance_valid(native):
		if native.get_meta("fs_owned", false):
			native.release()
			native.queue_free()
		else:
			native.sync("thunder", [])   # another mod's layer: take only ours off it
	native = null
	thunder_native = null
	if link != null:
		link.reset()


# Quitting the game skips _mod_unload: close the open after-action report.
func _exit_tree() -> void:
	if aar != null:
		aar.close("quit")


# The native unit layer: another mod's if it made one first (they share it),
# else ours.
func _make_native():
	if Engine.has_meta("native_units"):
		var h = Engine.get_meta("native_units")
		if typeof(h) == TYPE_OBJECT and h != null and is_instance_valid(h):
			return h
	var hub = _make("lib/native/units.gd")
	if hub == null or not hub.setup(api, B.get("native", {})):
		return null
	hub.set_meta("fs_owned", true)
	api.add_overlay(hub)
	return hub


func _load_release() -> void:
	var r = api.load_json("release.json", {})
	if typeof(r) != TYPE_DICTIONARY or not bool(r.get("release", false)):
		return
	release = true
	_forced = r.get("settings", {})
	_no_keys = r.get("no_hotkeys", [])
	_defaults = r.get("defaults", {})
	_merge(B, r.get("balance", {}))


# Deep merge: dictionaries key by key, anything else replaced.
func _merge(into: Dictionary, over: Dictionary) -> void:
	for k in over:
		if typeof(over[k]) == TYPE_DICTIONARY and typeof(into.get(k)) == TYPE_DICTIONARY:
			_merge(into[k], over[k])
		else:
			into[k] = over[k]


# A setting's value: the release build's fixed one, else the player's.
func _opt(key: String, dflt = null):
	if _forced.has(key):
		return _forced[key]
	if _defaults.has(key):
		dflt = _defaults[key]
	return api.get_setting(key, dflt)


func _reg(key: String, spec: Dictionary) -> void:
	if _forced.has(key):
		return
	if _defaults.has(key):
		spec = spec.duplicate()
		spec["default"] = _defaults[key]
	api.register_setting(key, spec)


func _hotkey(id: String, key: int, label: String, cb: Callable) -> void:
	if not _no_keys.has(id):
		api.register_hotkey(id, key, label, cb)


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
		return {"squad": {"price": 520, "max_active": 0, "kinds": [1, 1, 0, 0, 0, 2, 2, 0, 0]}}
	return d


# =====================================================================
# Frame loop
# =====================================================================

func _process(delta: float) -> void:
	if not _owner:
		set_process(false)
		return
	var in_match := _in_match()
	if not in_match:
		if _was_in_match:
			_was_in_match = false
			_stand_down()
			if thunder != null:
				thunder.queue.clear()   # match over: nothing to refund into
				thunder.reset()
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
	_audit_t -= delta
	if _audit_t <= 0.0:
		_audit_t = 5.0
		_audit()
	_check_pending()
	_tick_queue(sdt)
	_shop_t -= delta
	if _shop_t <= 0.0:
		_shop_t = 0.1
		shop.tick(g, _card_state())
		if native != null and is_instance_valid(native):
			native.buy.tick(g)
	if thunder != null:
		var hfm := str(_opt("thunder_hellfire", "Auto"))
		thunder.hf_mode = "Off" if hfm.begins_with("Off") else ("Orders" if hfm.begins_with("Player") else "Auto")
		thunder.B["enemy_fire_on"] = _is_true(_opt("thunder_enemy_fire", true))
		thunder.tick(delta, sdt, _team)
		if thunder_native != null:
			thunder_native.tick()
	# keep the DATALINK text under the roster and our tiles (the layer's HUD strip)
	if native != null and is_instance_valid(native) and ov._hud != null:
		ov._hud.position.y = maxf(96.0, native.strip_y() + 6.0)

	if _members.is_empty():
		_stand_down()
		# a Thunder bought without a Future Infantry squad still reports
		var uav_only: String = thunder.hud_line() if thunder != null else ""
		ov.set_hud(uav_only if _is_true(_opt("overlay", true)) else "")
		return

	_enemies = _living_enemies()
	_learn_clock()
	link.tick(delta, now, _team, _members, _fs_squads, _enemies)
	if atd != null:
		var at_mode := str(_opt("at_drones", "Auto: best spotted vehicle"))
		atd.test_mode = _is_true(_opt("at_drone_test", false))
		if not at_mode.begins_with("Off"):
			atd.tick(delta, now, _team, _members, at_mode)
	boost.tick(delta, _members)
	if _is_true(_opt("fire_control", true)):
		fc.tick(delta, _fs_squads, _members)
	else:
		fc.reset()
	if _is_true(_opt("tactics", true)):
		tac.tick(delta, _members)
	else:
		tac.reset()
	if gl != null:
		if _is_true(_opt("grenadier", true)):
			gl.tick(delta, _members, _team)
		else:
			gl.reset()
	if _is_true(_opt("posture", true)):
		posture.tick(delta, _members)
	else:
		posture.reset()
	if _is_true(_opt("suppressor_hearing", true)):
		supp.tick(delta, _members, _enemies, _team)
	if _is_true(_opt("wallshots", true)):
		wall.tick(delta, _members)
	if skin != null:
		var look := str(_opt("skin_look", "V3"))
		if look != "Off":
			skin.use_set(look)
			skin.tick(delta, _members)
		else:
			skin.stand_down()
	if role_ui != null:
		if _is_true(_opt("role_ui", true)):
			role_ui.tick(delta, _members)
		else:
			role_ui.release()
	if badges != null and is_instance_valid(badges):
		badges.men = _members
		badges.visible = _is_true(_opt("type_badges", true))
	_panel_t -= delta
	if _panel_t <= 0.0:
		_panel_t = 0.2
		_update_panel(g)
	_aar_t -= delta
	if _aar_t <= 0.0:
		aar.tick(0.2 - _aar_t, now, _members)
		_aar_t = 0.2

	var show := _is_true(_opt("overlay", true))
	_friend_t -= delta
	if _friend_t <= 0.0:
		_friend_t = 0.25
		_friends = _pick_friends()
		ov.set_modes(str(_opt("overlay_box", "L corners")), str(_opt("overlay_detail", "Sensor-limited")))
		ov.set_debug(str(_opt("overlay_renderer", "GPU")), str(_opt("overlay_debug", "Off")))
	_draw_on = show
	if not show:
		ov.clear()
	else:
		ov.tick_occlusion(api.get_camera())
	if proof_labels != null and is_instance_valid(proof_labels):
		proof_labels.visible = show and _is_true(_opt("proof_lines", false))
		proof_labels.live_s = link.live_s()
		proof_labels.items = link.proof() if proof_labels.visible else []
	_xray_t -= delta
	if _xray_t <= 0.0:
		_xray_t = 0.2
		var mode := str(_opt("xray_mode", "Behind cover only")) if show else "Off"
		ov.sync_xray(link.live_bodies(), mode, api.get_camera())

	_hud_t -= delta
	if _hud_t <= 0.0:
		_hud_t = 0.25
		var uav_line: String = thunder.hud_line() if thunder != null else ""
		ov.set_hud(((_hud_text() + ("\n" + uav_line if uav_line != "" else "")) if show else ""))


# Drawn right before rendering, after every soldier has moved and been posed
# this frame, so boxes and wireframes sit on the models.
func _on_pre_draw() -> void:
	if not _draw_on or ov == null or not is_instance_valid(ov):
		return
	ov.draw(_friends, link.live_bodies(), api.get_camera(), fc.flankers, fc.flank_lines(), link.ghosts(), link.casualty_marks(), _vehicle_marks(), _proof_lines())


# The proof view (F8): a line from the observer of every LIVE track to the
# enemy (cyan: one of our men's line of sight, green: a drone's camera).
# Squad-AI contacts have no observer we can point at and get no line.
func _proof_lines() -> Array:
	if not _is_true(_opt("proof_lines", false)):
		return []
	var out := []
	var lim: float = link.live_s()
	for it in link.proof():
		if float(it[1]) > lim or it[4] == null or not is_instance_valid(it[0]):
			continue
		var by = it[4]
		var from: Vector3 = by.chest_position() + Vector3(0.0, 0.35, 0.0) if by.has_method("chest_position") else by.global_position
		var col := Color(0.35, 0.95, 1.0, 0.9) if str(it[3]) == "eyes" else Color(0.45, 1.0, 0.45, 0.9)
		out.append([from, it[0].chest_position(), col])
	return out


# The game stamps fired_ms on its own clock (about sim_time + 150 s), not
# Time.get_ticks_msec(). When a man's fired_ms changes he fired this frame, so
# fired_ms - ticks is the offset; the best offset of the last 3 s is shared
# through Engine meta "fs_gclock_off" (lib modules: _gnow()).
var _fired_seen: Dictionary = {}
var _clk_best := -INF
var _clk_t := 0.0

func _learn_clock() -> void:
	var tick := Time.get_ticks_msec()
	for list in [_members, _enemies]:
		for o in list:
			if not is_instance_valid(o):
				continue
			var ms = o.get("fired_ms")
			if typeof(ms) != TYPE_INT:
				continue
			var id: int = o.get_instance_id()
			var was = _fired_seen.get(id)
			_fired_seen[id] = ms
			if was != null and int(was) != int(ms):
				_clk_best = maxf(_clk_best, float(int(ms) - tick))
	_clk_t += get_process_delta_time()
	if _clk_t >= 3.0 and _clk_best > -INF:
		Engine.set_meta("fs_gclock_off", int(_clk_best))
		_clk_best = -INF
		_clk_t = 0.0
	elif not Engine.has_meta("fs_gclock_off") and _clk_best > -INF:
		Engine.set_meta("fs_gclock_off", int(_clk_best))
	if _fired_seen.size() > 600:
		_fired_seen.clear()


func _stand_down() -> void:
	_draw_on = false
	if not _in_match():
		_queue.clear()   # match over: nothing to refund into
		_last_sim = -1.0
	if aar != null:
		aar.close("stand down")
	if fc != null:
		fc.reset()
	if threat != null:
		threat.reset()
	if tac != null:
		tac.reset()
	if posture != null:
		posture.reset()
	if supp != null:
		supp.reset()
	if panel != null and is_instance_valid(panel):
		panel.hide_panel()
	if badges != null and is_instance_valid(badges):
		badges.visible = false
		badges.men = []
	if proof_labels != null and is_instance_valid(proof_labels):
		proof_labels.visible = false
		proof_labels.items = []
	if ov != null:
		ov.release()
	if wall != null:
		wall.stop()
	if gl != null:
		gl.reset()
	if atd != null and not _in_match():
		atd.new_match()   # drones already in the air finish their run mid-match
	if link != null:
		link.reset()


func _hud_text() -> String:
	if release:
		return _hud_short()
	var live: int = link.live_bodies().size()
	var line := "DATALINK  %d sqd / %d men  |  live %d, last known %d  (eyes %d, uav %d, squad %d)  |  UAV %d" % [
		_units, _members.size(), live, link.tracks.size() - live,
		link.count_src("eyes"), link.count_src("uav"), link.count_src("squad"), link.drones_linked]
	if fc.top_text != "":
		line += "  |  TOP: " + fc.top_text
	var tline: String = tac.hud()
	if tline != "":
		line += "  |  " + tline
	if fc.watching > 0:
		line += "  |  watching %d" % fc.watching
	if fc.flankers.size() > 0:
		line += "  |  FLANK x%d" % fc.flankers.size()
	if link.casualties.size() > 0:
		line += "  |  enemy down %d" % link.casualties.size()
	if wall.shots > 0:
		line += "  |  wall shots %d, hits %d" % [wall.shots, wall.hits]
	if gl != null:
		var gline: String = gl.hud()
		if gline != "":
			line += "  |  %s, %d left" % [gline, gl.rounds_left(_members)]
	if atd != null:
		var vn: int = link.vtracks.size()
		if vn > 0 or int(atd.stats["launched"]) > 0:
			line += "  |  vehicles %d  AT drones %d (hit %d, kill %d)" % [vn, int(atd.stats["launched"]), int(atd.stats["hits"]), int(atd.stats["kills"])]
	return line + "  [F6]"


# Release HUD: what a player needs at a glance.
func _hud_short() -> String:
	var live: int = link.live_bodies().size()
	var line := "DATALINK  %d squad%s  |  contacts %d live, %d last known" % [_units, "" if _units == 1 else "s", live, link.tracks.size() - live]
	if fc.flankers.size() > 0:
		line += "  |  FLANK x%d" % fc.flankers.size()
	var vn: int = link.vtracks.size()
	if vn > 0:
		line += "  |  vehicles %d" % vn
	return line + "  [F6]"


# "  (PGS 2/3, 26 rds)": the grenadier's magazine and rounds in this squad (posture key).
func _gl_rounds_text(k: int) -> String:
	if gl == null:
		return ""
	var men := []
	for m in _members:
		if posture.key_of(m) == k:
			men.append(m)
	var t: String = gl.rounds_text(men)
	return "  (%s)" % t if t != "" else ""


# Tactics panel: shown for the Future Infantry unit with the most men in the
# player's current selection.
func _update_panel(g) -> void:
	if panel == null or not is_instance_valid(panel):
		return
	if not _is_true(_opt("tactics_panel", true)):
		panel.hide_panel()
		return
	var cmd = g.get("command") if g != null else null
	var sel = cmd.get("selected_men") if cmd != null else null
	var count := {}
	if typeof(sel) == TYPE_ARRAY:
		for x in sel:
			var b = _body_of(x)
			if b != null and b.has_meta(META_MEMBER) and _alive(b):
				var k: int = posture.key_of(b)
				count[k] = int(count.get(k, 0)) + 1
	var best = null
	var n := 0
	for k in count:
		if int(count[k]) > n:
			n = int(count[k])
			best = k
	if best == null:
		panel.hide_panel()
		return
	var roles := {}
	var men := 0
	var units := {}
	var sq = null
	for m in _members:
		if posture.key_of(m) != int(best):
			continue
		men += 1
		units[int(m.get_meta(META_INDEX, -1)) + 1] = true
		var r := str(m.get_meta("fs_role", "?"))
		roles[r] = int(roles.get(r, 0)) + 1
		if sq == null:
			var br = m.get_node_or_null("Brain")
			sq = br.get("squad") if br != null else null
	var cs = sq.get("callsign") if typeof(sq) == TYPE_OBJECT and sq != null and is_instance_valid(sq) else null
	var nums := []
	for u in units:
		nums.append(str(u))
	var head := ("SQUAD %s" % str(cs)) if typeof(cs) == TYPE_INT else "FUTURE INFANTRY"
	head += "  (FI %s)" % ", ".join(PackedStringArray(nums))
	var info := [
		"%d men: %s" % [men, _type_counts(roles, 0, 3)],
		_type_counts(roles, 3, 99) + _gl_rounds_text(int(best)),
		str(posture.status.get(int(best), "standing by")),
		"Suppressors: %d lost, %d misplaced" % [int(supp.stats["masked"]), int(supp.stats["blurred"])]]
	if atd != null:
		for m in _members:
			if posture.key_of(m) == int(best) and atd.is_op(m):
				info.append(str(atd.status.get(m.get_instance_id(), "AT drones %d/%d" % [atd.drones_left(m), atd.carry_n()])))
	if _is_true(_opt("fire_control", true)):
		var mine := []
		for m in _members:
			if posture.key_of(m) == int(best):
				mine.append(m)
		info.append_array(fc.flank_report(sq, mine, func(m): return types.short(str(m.get_meta("fs_role", "")))))
	panel.show_squad(int(best), head, info)


# =====================================================================
# Roster
# =====================================================================

func _refresh_roster() -> void:
	_migrate_legacy()
	_fs_squads.clear()
	_members.clear()
	var seen_sq := {}
	var units := {}
	for body in api.get_soldiers():
		if typeof(body) != TYPE_OBJECT or not is_instance_valid(body) or not body.has_meta(META_MEMBER):
			continue
		if not _alive(body):
			continue
		_members.append(body)
		if not body.has_meta("fs_role"):
			body.set_meta("fs_role", _role_of_kind(body))
		units[int(body.get_meta(META_INDEX, -1))] = true
		var br = body.get_node_or_null("Brain")
		boost.apply(body, br)
		var sq = br.get("squad") if br != null else null
		if typeof(sq) == TYPE_OBJECT and is_instance_valid(sq) and not seen_sq.has(sq.get_instance_id()):
			seen_sq[sq.get_instance_id()] = true
			_fs_squads.append(sq)
	_units = units.size()
	names.ensure(api.get_game(), _members)


# Keeps the two kinds of troops apart: nobody outside Future Infantry may
# carry the boost. Also notes a changed game speed (DefiladeSE's time-scale
# slider speeds up everyone, which looks like faster soldiers).
func _audit() -> void:
	var ids := {}
	var all: Array = api.get_soldiers()
	for s in all:
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and s.has_meta(META_MEMBER):
			ids[s.get_instance_id()] = true
	boost.audit(all, ids)
	if not is_equal_approx(Engine.time_scale, _time_scale_seen):
		_time_scale_seen = Engine.time_scale
		api.log_info("future_soldier: game time scale is now %.2fx" % Engine.time_scale)


# v0.4 tagged the squad object; move those squads onto per-man tags.
func _migrate_legacy() -> void:
	for sq in api.get_squads():
		if typeof(sq) != TYPE_OBJECT or not is_instance_valid(sq) or not sq.has_meta(META_SQUAD):
			continue
		var bodies := _bodies_of(sq)
		var fresh := []
		for b in bodies:
			if not b.has_meta(META_MEMBER):
				fresh.append(b)
		sq.remove_meta(META_SQUAD)
		if fresh.is_empty():
			continue
		var idx: int = int(sq.get_meta(META_INDEX)) if sq.has_meta(META_INDEX) else names.next_index(api.get_game())
		_tag(fresh, idx)
		names.assign(api.get_game(), fresh, idx)
		api.log_info("future_soldier: migrated v0.4 squad %s (%d men) to per-man tags" % [sq.name, fresh.size()])


func _tag(bodies: Array, idx: int) -> void:
	for b in bodies:
		b.set_meta(META_MEMBER, true)
		b.set_meta(META_INDEX, idx)


# Each man's unit type (fs_role) from squad.roles: per game kind, the bodies
# take that kind's types in squad order (lib/types.gd assign), so the
# grenadier and AT drone operator are the last rifleman bodies.
# "2 MG  3 M8  2 M7": men per unit type, types[from..to) in registry order
func _type_counts(roles: Dictionary, from: int, to: int) -> String:
	var parts := []
	var list: Array = types.names()
	for i in range(from, mini(to, list.size())):
		parts.append("%d %s" % [int(roles.get(list[i], 0)), types.short(list[i])])
	if to >= list.size():
		for r in roles:
			if not types.has(str(r)):
				parts.append("%d %s" % [int(roles[r]), str(r)])
	return "  ".join(PackedStringArray(parts))


func _give_roles(bodies: Array) -> void:
	types.assign(bodies, B.get("squad", {}).get("roles", []))


func _role_of_kind(b) -> String:
	var r: String = types.default_for_kind(types.body_kind(b), B.get("squad", {}).get("roles", []))
	return r if r != "" else "pusher"


func _bodies_of(sq) -> Array:
	var out := []
	var list = sq.get("members")
	if typeof(list) == TYPE_ARRAY:
		for br in list:
			var b = _body_of(br)
			if b != null:
				out.append(b)
	return out


func _living_enemies() -> Array:
	var out := []
	for s in api.get_soldiers():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and _team_of(s) != _team and _team_of(s) >= 0 and _alive(s) and not _downed(s):
			out.append(s)
	return out


func _pick_friends() -> Array:
	var scope = str(_opt("friend_scope", "Nearby friendlies"))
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
	var cap: int = int(sq_b.get("max_active", 0))
	var free := _is_true(_opt("free_deploy", false))
	if not free:
		var why := _lock_reason()
		if why != "":
			api.notify("Future Infantry: " + why, "warn", 3.0)
			return
	_refresh_roster()
	if cap > 0 and _units + _queue.size() + (0 if _pending.is_empty() else 1) >= cap:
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
		var men := _squad_men()
		var mp := _manpower(api.get_player_team())
		if mp >= 0.0 and mp < float(men):
			api.notify("Need %d men for Future Infantry (have %d)." % [men, int(mp)], "warn", 3.0)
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
		if _lock_reason() != "" and not _is_true(_opt("free_deploy", false)):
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
	var free := _is_true(_opt("free_deploy", false))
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
		"secs_left": left, "queued": _queue.size(), "active": _units,
		"cap": int(sq_b.get("max_active", 0)),
		"mod_text": str(_opt("buy_card_text", "Mod style")) != "Game look"}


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
	# A real point on the ground, never Vector3.INF: the game doesn't read INF
	# as "at base", and men put there were lost (supply and manpower spent,
	# no squad). Base = the barracks the game trains infantry at.
	var from := Vector3.INF
	var src := ""
	if str(_opt("deploy_at", "Base")) == "Camera centre":
		from = _camera_ground()
		src = "camera centre"
	if not from.is_finite():
		var bp := _base_point(team)
		from = bp[0]
		src = str(bp[1])
	if not from.is_finite():
		_refund(charged)
		api.notify("Future Infantry: no barracks or base to deploy at; refunded.", "warn", 4.0)
		api.log_warn("future_soldier: deploy found no barracks, base or camera ground; refunded %d." % charged)
		return
	var kinds: Array = types.kinds_for(sq_b.get("roles", []), sq_b.get("kinds", [1, 1, 0, 0, 0, 2, 2, 0, 0]))
	if kinds.is_empty():
		for k in sq_b.get("kinds", [1, 1, 0, 0, 0, 2, 2, 0, 0]):
			kinds.append(int(k))
	var before := {}
	for s in api.get_squads():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s):
			before[s.get_instance_id()] = true
	var index: int = _team_squad_count(team)
	var mp0 := _manpower(team)
	api.log_info("future_soldier: deploy at %s %s (paid %d, manpower %s); _spawn_squad(team=%d, index=%d, kinds=%s)" % [src, str(from), charged, str(mp0), team, index, str(kinds)])
	_pending = {"before": before, "t": _t, "price": charged, "from": from, "mp0": mp0, "paid": charged > 0}
	var sq = g.call("_spawn_squad", team, index, from, kinds, [])
	if typeof(sq) == TYPE_OBJECT and is_instance_valid(sq):
		_claim(sq)
	else:
		api.log_warn("future_soldier: _spawn_squad returned %s; waiting for a new squad to appear." % str(sq))


# Where a bought squad walks out: the player's built barracks (Supply's
# facilities, kind 0, the game's infantry trainer), else any built facility of
# theirs, else their FOB / base. [point on the ground, what it was] or [INF, ""].
func _base_point(team: int) -> Array:
	var g = api.get_game()
	var sup = g.get("supply") if g != null else null
	if typeof(sup) != TYPE_OBJECT or sup == null or not is_instance_valid(sup):
		return [Vector3.INF, ""]
	var fac = sup.get("facilities")
	var tiers := [[], [], []]
	if typeof(fac) == TYPE_ARRAY:
		for f in fac:
			if typeof(f) != TYPE_OBJECT or not is_instance_valid(f):
				continue
			if f.get("built") == false:
				continue
			tiers[0 if int(f.get("kind") if f.get("kind") != null else -1) == 0 else 1].append(f)
	for c in sup.get_children():
		if c.has_method("spawn_point") and not (typeof(fac) == TYPE_ARRAY and fac.has(c)):
			tiers[2].append(c)
	var what := ["barracks", "facility", "base"]
	for i in tiers.size():
		for f in tiers[i]:
			var p := _site_point(f, team)
			if p.is_finite():
				return [p, "%s %s" % [what[i], str(f.name)]]
	return [Vector3.INF, ""]


# Where men leave a site: its spawn_point() if it has one, else just in front
# of it; snapped to the ground. INF if it isn't the player's.
func _site_point(o, team: int) -> Vector3:
	if typeof(o) != TYPE_OBJECT or o == null or not is_instance_valid(o) or not (o is Node3D):
		return Vector3.INF
	var t = o.get("team")
	if typeof(t) == TYPE_INT and int(t) != team:
		return Vector3.INF
	if typeof(t) != TYPE_INT and _team_of(o) != team:
		return Vector3.INF
	var p := Vector3.INF
	if o.has_method("spawn_point"):
		var sp = o.spawn_point()
		if typeof(sp) == TYPE_VECTOR3 and (sp as Vector3).is_finite():
			p = sp
	if not p.is_finite():
		var n: Node3D = o
		p = n.global_position - n.global_transform.basis.z.normalized() * float(B.get("squad", {}).get("exit_m", 7.0))
	var space = (o as Node3D).get_world_3d().direct_space_state
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 30, 0), p - Vector3(0, 60, 0), 1))
	if not hit.is_empty():
		p = hit["position"]
	return p


# The team's manpower pool (supply.manpower[team]), -1 if the game runs
# without manpower or it can't be read.
func _manpower(team: int) -> float:
	var g = api.get_game()
	var sup = g.get("supply") if g != null else null
	if typeof(sup) != TYPE_OBJECT or sup == null or not is_instance_valid(sup):
		return -1.0
	if sup.has_method("manpower_enabled") and not _is_true(sup.manpower_enabled()):
		return -1.0
	var mp = sup.get("manpower")
	if typeof(mp) != TYPE_ARRAY or team < 0 or team >= mp.size():
		return -1.0
	if typeof(mp[team]) != TYPE_INT and typeof(mp[team]) != TYPE_FLOAT:
		return -1.0
	return float(mp[team])


func _spend_manpower(team: int, n: float) -> void:
	var g = api.get_game()
	var sup = g.get("supply") if g != null else null
	if sup == null:
		return
	var mp = sup.get("manpower")
	if typeof(mp) != TYPE_ARRAY or team < 0 or team >= mp.size():
		return
	if typeof(mp[team]) == TYPE_INT:
		mp[team] = maxi(0, int(mp[team]) - int(round(n)))
	else:
		mp[team] = maxf(0.0, float(mp[team]) - n)


func _squad_men() -> int:
	var sq_b: Dictionary = B.get("squad", {})
	var r: Array = sq_b.get("roles", [])
	return r.size() if not r.is_empty() else (sq_b.get("kinds", [1, 1, 0, 0, 0, 2, 2, 0, 0]) as Array).size()


func _check_pending() -> void:
	if _pending.is_empty():
		return
	var before: Dictionary = _pending["before"]
	for s in api.get_squads():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or before.has(s.get_instance_id()):
			continue
		if _team_of(s) == api.get_player_team() and not _is_ours(s):
			_claim(s)
			return
	if _t - float(_pending["t"]) > 2.0:
		var price: int = int(_pending["price"])
		_pending = {}
		_refund(price)
		api.notify("Deploy failed (no squad spawned); refunded. See the DefiladeSE log.", "error", 4.0)
		api.log_error("future_soldier: no new squad appeared within 2 s of _spawn_squad.")


func _is_ours(sq) -> bool:
	for b in _bodies_of(sq):
		if b.has_meta(META_MEMBER):
			return true
	return false


func _claim(sq) -> void:
	var pend := _pending
	_pending = {}
	var g = api.get_game()
	var bodies := _bodies_of(sq)
	_check_spawn(bodies, pend)
	var brains := []
	for b in bodies:
		var br = b.get_node_or_null("Brain")
		if br != null:
			brains.append(br)
	var idx: int = names.next_index(g)
	_tag(bodies, idx)
	_give_roles(bodies)
	names.assign(g, bodies, idx)
	_form(sq, brains)
	_refresh_roster()
	api.notify("Future Infantry squad %d ready (%d men). Datalink up." % [idx + 1, bodies.size()], "success", 3.0)
	api.log_info("future_soldier: claimed squad %s with %d men as Future Infantry %d" % [sq.name, bodies.size(), idx + 1])


# After a deploy: where the men are against where they were sent (logged, so
# a bad spawn shows), and manpower: a paid squad costs its men like the game's
# own cards. If _spawn_squad already took them from the pool it isn't taken twice.
func _check_spawn(bodies: Array, pend: Dictionary) -> void:
	var team: int = api.get_player_team()
	var from: Vector3 = pend.get("from", Vector3.INF)
	var near := 0
	var far := 0.0
	for b in bodies:
		if from.is_finite():
			var d: float = b.global_position.distance_to(from)
			far = maxf(far, d)
			if d <= 30.0:
				near += 1
	var mp0: float = float(pend.get("mp0", -1.0))
	var mp1 := _manpower(team)
	var took := 0.0
	if bool(pend.get("paid", false)) and mp0 >= 0.0 and mp1 >= 0.0:
		var by_game := mp0 - mp1
		took = maxf(0.0, float(bodies.size()) - by_game)
		if took > 0.0:
			_spend_manpower(team, took)
	api.log_info("future_soldier: deployed %d men, %d within 30 m of %s (farthest %.0f m); manpower %s -> %s, the game took %s, we took %s" % [
		bodies.size(), near, str(from), far, str(mp0), str(_manpower(team)), str(mp0 - mp1) if mp0 >= 0.0 else "n/a", str(took)])
	if from.is_finite() and near < bodies.size():
		api.log_warn("future_soldier: %d of %d men spawned more than 30 m from the deploy point." % [bodies.size() - near, bodies.size()])


# _spawn_squad hands back an unformed squad (formed=false, no callsign),
# which the game shows as disbanded men. Form it the way the player would:
# select the men and run the game's own Create Squad. If that is refused,
# flag the spawned squad as a formed player squad with the next callsign.
func _form(sq, brains: Array) -> void:
	if _is_true(sq.get("formed")):
		return
	var cmd = api.get_game().get("command")
	if cmd != null and cmd.has_method("select_units") and not brains.is_empty():
		cmd.select_units(brains, [], false)
		if cmd.has_method("create_squad"):
			var ok = cmd.create_squad()
			var now_sq = brains[0].get("squad")
			if _is_true(ok) and typeof(now_sq) == TYPE_OBJECT and is_instance_valid(now_sq) and _is_true(now_sq.get("formed")):
				api.log_info("future_soldier: formed via Create Squad (%s, callsign %s)" % [now_sq.name, str(now_sq.get("callsign"))])
				cmd.select_units(brains, [], false)
				return
			api.log_warn("future_soldier: Create Squad returned %s; marking the spawned squad formed instead." % str(ok))
	var cs := 0
	for s in api.get_squads():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and _team_of(s) == _team_of(sq):
			var c = s.get("callsign")
			if typeof(c) == TYPE_INT:
				cs = maxi(cs, c)
	sq.set("formed", true)
	sq.set("player", true)
	sq.set("callsign", cs + 1)
	api.log_info("future_soldier: marked %s formed, callsign %d" % [sq.name, cs + 1])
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


func _toggle_proof() -> void:
	var on := not _is_true(_opt("proof_lines", false))
	api.set_setting("proof_lines", on)
	if on and not _is_true(_opt("overlay", true)):
		api.set_setting("overlay", true)   # the proof view draws on the datalink overlay
	api.notify("Eagle Eye proof view " + ("on" if on else "off"), "info", 1.5)


func _toggle_overlay() -> void:
	var on := not _is_true(_opt("overlay", true))
	api.set_setting("overlay", on)
	api.notify("Datalink overlay " + ("on" if on else "off"), "info", 1.5)


# =====================================================================
# Helpers
# =====================================================================

# api.is_in_match() reads Main._menu_in_match, which is false in real matches.
func _in_match() -> bool:
	return api.get_game() != null and (api.get_soldiers().size() > 0 or api.get_squads().size() > 0)


# A live online match: the game's net layer says live AND there are other
# players (the Steam lobby has us in it or more than one member). v0.14.1:
# net_game.is_live() alone was true in some single-player matches (most
# likely left over from an earlier online session), which stood the whole
# mod down there with "DATALINK OFFLINE". Without the lobby node to ask, the
# net layer's word stands, as before.
var _mp_logged := ""

func _mp_live(g) -> bool:
	if g == null:
		return false
	var ng = g.get("net_game")
	if typeof(ng) != TYPE_OBJECT or not is_instance_valid(ng) or not ng.has_method("is_live"):
		return false
	if not _is_true(ng.is_live()):
		return false
	var lob = g.get_node_or_null("NetLobby") if g is Node else null
	if lob == null or not is_instance_valid(lob):
		_mp_note("net live, no lobby node found: standing down")
		return true
	var in_lobby := lob.has_method("in_lobby") and _is_true(lob.in_lobby())
	var m = lob.get("members")
	var members: int = m.size() if typeof(m) == TYPE_DICTIONARY else 0
	var live := in_lobby or members > 1
	_mp_note("net live, lobby in=%s members=%d state=%s: %s" % [str(in_lobby), members, str(lob.get("state")), "standing down (online match)" if live else "single-player, staying on"])
	return live


func _mp_note(t: String) -> void:
	if t != _mp_logged:
		_mp_logged = t
		api.log_info("future_soldier: " + t)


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


# Wounded on the ground: not a target, shown as a casualty on the datalink.
func _downed(o) -> bool:
	var d = o.get("downed")
	return typeof(d) == TYPE_BOOL and d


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


# Eagle Eye vehicle marks: [vehicle, live, an AT drone or Hellfire is homing on it].
func _vehicle_marks() -> Array:
	var out := []
	var homing: Dictionary = atd.homing_ids() if atd != null else {}
	if thunder != null:
		homing.merge(thunder.homing_ids())
	for rec in link.spotted_vehicles():
		var v = rec[0]
		out.append([v, link.vehicle_live(v), homing.has(v.get_instance_id())])
	return out


# Thunder: buy (card left click), F5 orbit the cursor point, F4 recall.
func _order_thunder() -> void:
	if thunder == null or not _in_match():
		api.notify("Start a match first.", "warn", 3.0)
		return
	if _mp_live(api.get_game()):
		api.notify("Thunder is off in online matches.", "warn", 3.0)
		return
	thunder.order(_is_true(_opt("free_deploy", false)))


func _thunder_orbit() -> void:
	if thunder == null or not _in_match() or not _is_true(_opt("thunder", true)):
		return
	api.notify(thunder.order_orbit(thunder.cursor_ground()), "info", 3.0)


func _thunder_hellfire() -> void:
	if thunder == null or not _in_match():
		return
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var mp: Vector2 = cam.get_viewport().get_mouse_position()
	api.notify(thunder.order_hellfire(cam.project_ray_origin(mp), cam.project_ray_normal(mp)), "info", 3.0)


func _thunder_home() -> void:
	if thunder == null or not _in_match():
		return
	api.notify(thunder.recall_all(), "info", 2.5)


# F7: AT drone strike on the enemy vehicle nearest the cursor's line of sight.
func _order_strike() -> void:
	if atd == null or not _in_match() or _members.is_empty():
		return
	if str(_opt("at_drones", "Auto")).begins_with("Off"):
		api.notify("AT drones are off in Settings.", "warn", 2.0)
		return
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var mp: Vector2 = cam.get_viewport().get_mouse_position()
	var o: Vector3 = cam.project_ray_origin(mp)
	var dir: Vector3 = cam.project_ray_normal(mp)
	var best = null
	var bd: float = float(B.get("at_drone", {}).get("pick_r_m", 12.0))
	for v in link._hostile_vehicles():
		var c: Vector3 = link._veh_centre(v)
		var along: float = (c - o).dot(dir)
		if along <= 0.0:
			continue
		var d: float = (o + dir * along).distance_to(c)
		if d < bd:
			bd = d
			best = v
	var sel := []
	var cmd = api.get_game().get("command")
	var sm = cmd.get("selected_men") if cmd != null else null
	if typeof(sm) == TYPE_ARRAY:
		for x in sm:
			var b = _body_of(x)
			if b != null:
				sel.append(b)
	api.notify(atd.order(best, _members, sel), "info", 3.0)


# tools/check_mods.sh sets DEFILADE_MOD_CHECK=1: compile every lib script now,
# including the ones loaded only on demand (a hotkey), so their errors show.
func _check_all_libs() -> void:
	if OS.get_environment("DEFILADE_MOD_CHECK") != "1":
		return
	for sub in ["lib", "lib/native"]:
		var lib: String = str(api.mod_dir).path_join(sub)
		for f in DirAccess.get_files_at(lib):
			if f.ends_with(".gd") and api.load_script(sub + "/" + f) == null:
				push_error("mod check: %s/%s failed to compile" % [sub, f])
