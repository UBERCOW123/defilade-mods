extends Node
# Probe: modder tool for the Future Soldier squad (docs/plan-future-soldier-squad.md).
#
#   Home  : data probe (start a skirmish first, wait until units are fighting)
#   End   : record the selected soldier's behaviour for 30 s
#           (select one rifleman first; falls back to a player-team rifleman)
#   auto  : a fight recording starts by itself on the first live datalink
#           contact: every Future Infantry man plus every enemy on the
#           datalink, until 20 s without contact (lib/fight_rec.gd).
#   ScrLk : air probe: Apaches (heli, launcher, Hellfires), camera and render
#           settings, the Thunder UAV; records 25 s while you zoom (lib/air_probe.gd)
#   PgDn  : start/stop the same recording by hand (with no Future Infantry
#           on the map: the selected squad and every enemy near it).
#   Pause : UI probe: the unit card, roster tiles, world marks, buy menu and
#           unit icons, plus guarded experiments driving the game's own
#           painters with mod data (lib/ui_probe.gd; docs/probe-ui-howto.md)
#
# v0.2: data-only by default and spread across frames. Visual export is an
# opt-in setting and only exports each soldier's OWN model subtree once per
# (team, look). v0.1 followed links between soldiers and exported ~2 GB in one
# frame, which froze the game.
#
# Writes to <this mod>/out/<timestamp>/ (ignored by git: game assets are
# reference only and must not be redistributed). Read-only apart from calling
# a few getter-style game methods (tool_label, price_of, faction_of...).

const RECORD_SECONDS := 30.0
const RECORD_STEP := 0.1
const CLASS_HINT := ["in_class", "class", "cls", "kind", "role", "job", "weapon", "gun", "loadout", "rank", "look", "type"]
const POS_HINT := ["global_position", "position", "pos", "at", "origin", "where"]

var api = null
var R = null
var A = null
var _busy := false
var _out := ""
var _log_lines: PackedStringArray = []

# behaviour recorder state
var _rec_target: Object = null
var _rec_squad: Object = null
var _rec_brain: Object = null
var _rec_last_brain := {}
var _rec_t := 0.0
var _rec_acc := 0.0
var _rec_last := {}
var _rec_last_squad := {}
var _rec_frames := []
var _rec_dir := ""
var _fight = null
var _auto_t := 2.0
var _air = null
var _ui = null


func _mod_init(a) -> void:
	api = a
	_check_all_libs()
	api.register_hotkey("probe_run", KEY_HOME, "Probe: full dump", _start_probe)
	api.register_hotkey("probe_record", KEY_END, "Probe: record soldier behaviour 30 s", _start_record)
	api.register_hotkey("probe_fight", KEY_PAGEDOWN, "Probe: record the whole fight (start/stop)", _toggle_fight)
	api.register_hotkey("probe_gear", KEY_PAGEUP, "Probe: gear and weapon models dump", _gear_dump)
	api.register_hotkey("probe_air", KEY_SCROLLLOCK, "Probe: air dump (Apache, Hellfire, camera, Thunder) + 25 s zoom recording", _air_dump)
	api.register_hotkey("probe_ui", KEY_PAUSE, "Probe: UI dump (unit card, roster, marks, buy menu, icons) + experiments", _ui_dump)
	api.register_setting("ui_btn", {"type": "action", "label": "UI dump: unit card, roster, marks, buy menu, icons (selects a few units in turn, then puts your selection back)", "callback": func(_v): _ui_dump()})
	api.register_setting("ui_experiments", {"type": "bool", "label": "UI dump: also run the experiments (game painters fed mod data; each shows for two frames)", "default": true})
	api.register_setting("air_btn", {"type": "action", "label": "Air dump: Apache, Hellfires, camera, Thunder (25 s; zoom in and out while it records)", "callback": func(_v): _air_dump()})
	if api.has_method("register_quick_button"):
		api.register_quick_button("probe_run", "Probe: full dump", "Home", _start_probe, 90)
		api.register_quick_button("probe_record", "Probe: record behaviour", "End", _start_record, 91)
		api.register_quick_button("probe_fight", "Probe: record fight", "PgDn", _toggle_fight, 92)
		api.register_quick_button("probe_gear", "Probe: gear/weapons", "PgUp", _gear_dump, 93)
		api.register_quick_button("probe_air", "Probe: air + camera", "ScrLk", _air_dump, 94)
		api.register_quick_button("probe_ui", "Probe: UI dump", "Pause", _ui_dump, 95)
	api.register_setting("run_btn", {"type": "action", "label": "Run full probe (in a match)", "callback": func(_v): _start_probe()})
	api.register_setting("rec_btn", {"type": "action", "label": "Record selected soldier 30 s", "callback": func(_v): _start_record()})
	api.register_setting("auto_fight", {"type": "bool", "label": "Auto-record Future Infantry fights (all FI men + every datalink enemy)", "default": true})
	api.register_setting("export_visuals", {"type": "bool", "label": "Also export soldier models/textures (slow, ~100 MB)", "default": false})
	if api.load_script("lib/fight_rec.gd") == null:
		api.log_error("probe: lib/fight_rec.gd failed to compile")
	_boot_script_dump()
	set_process(true)
	if api.load_script("lib/gear_probe.gd") == null:
		api.log_error("probe: lib/gear_probe.gd failed to compile")
	api.log_info("Probe ready: Home = full dump, End = behaviour recording, PgDn = fight recording, PgUp = gear/weapon models.")


# Quitting the game skips _mod_unload: save an open fight recording.
func _exit_tree() -> void:
	if _fight != null and _fight.active:
		_fight.finish("quit")


func _mod_unload() -> void:
	if _fight != null and _fight.active:
		_fight.finish("mod unloaded")
	_rec_target = null
	set_process(false)


# =====================================================================
# Helpers
# =====================================================================

# Modder aid: if out/dump_scripts.txt exists, dump the methods, properties
# and constants (no source) of every res:// script listed in it, one per
# line, to out/scripts_boot/. Works headless at boot, no match needed.
func _boot_script_dump() -> void:
	var list_path: String = api.mod_dir.path_join("out").path_join("dump_scripts.txt")
	if not FileAccess.file_exists(list_path):
		return
	var R2 = api.load_script("lib/reflect.gd").new()
	_out = api.mod_dir.path_join("out").path_join("scripts_boot")
	DirAccess.make_dir_recursive_absolute(_out)
	var n := 0
	for line in FileAccess.get_file_as_string(list_path).split("
"):
		var path := line.strip_edges()
		if path == "" or path.begins_with("#"):
			continue
		var s = load(path)
		if s == null or not (s is Script):
			_logw("probe: cannot load script " + path)
			continue
		_write(path.trim_prefix("res://").replace("/", "__") + ".json", R2.script_info(s))
		n += 1
	api.log_info("probe: dumped %d scripts to %s" % [n, _out])
	_boot_res_dump(R2)


# Same idea for resources (.tres): out/dump_res.txt lists res:// paths; their
# property values go to out/scripts_boot/res__*.json.
func _boot_res_dump(R2) -> void:
	var list_path: String = api.mod_dir.path_join("out").path_join("dump_res.txt")
	if not FileAccess.file_exists(list_path):
		return
	for line in FileAccess.get_file_as_string(list_path).split("\n"):
		var path := line.strip_edges()
		if path == "" or path.begins_with("#"):
			continue
		var r = load(path)
		if r == null:
			_logw("probe: cannot load resource " + path)
			continue
		_write("res__" + path.trim_prefix("res://").replace("/", "__") + ".json", R2.obj(r, 2))


func _say(msg: String, kind: String = "info") -> void:
	api.log_info(msg)
	_log_lines.append(msg)
	if api.has_method("notify"):
		api.notify(msg, kind, 3.0)


func _logw(msg: String) -> void:
	api.log_warn(msg)
	_log_lines.append(msg)


func _new_out(kind: String) -> String:
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var dir: String = api.mod_dir.path_join("out").path_join("%s_%s" % [kind, stamp])
	DirAccess.make_dir_recursive_absolute(dir)
	return dir


func _write(rel: String, data: Variant) -> void:
	var path := _out.path_join(rel)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var fa := FileAccess.open(path, FileAccess.WRITE)
	if fa == null:
		_logw("cannot write " + path)
		return
	fa.store_string(data if data is String else JSON.stringify(data, "\t"))
	fa.close()


# DefiladeSE's api.is_in_match() reads Main._menu_in_match, which is false
# during real matches (seen in a mid-battle dump with 16 soldiers alive).
# Treat "units exist on the field" as being in a match instead.
func _in_match() -> bool:
	return api.get_game() != null and (api.get_soldiers().size() > 0 or api.get_squads().size() > 0)


func _frame() -> void:
	await api.get_tree().process_frame


func _blocked_ids() -> Dictionary:
	# Never recurse into these from a unit; they'd pull in the whole game.
	var d := {}
	var g = api.get_game()
	for o in [g, g.get("command") if g else null, g.get("rts_commander") if g else null, g.get("supply") if g else null, api.get_root()]:
		if o != null and is_instance_valid(o):
			d[o.get_instance_id()] = true
	return d


func _script_vars(o: Object) -> Array:
	var out := []
	for p in o.get_property_list():
		if p.get("usage", 0) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			out.append(p["name"])
	return out


func _class_key(o: Object) -> String:
	# Build a label like "in_class=rifle|leader=false" from class-ish scalar vars.
	var parts := []
	var s = o.get_script()
	parts.append(s.resource_path.get_file().get_basename() if s else o.get_class())
	for name in _script_vars(o):
		var lname: String = name.to_lower().trim_prefix("_")
		for hint in CLASS_HINT:
			if lname == hint or lname.ends_with("_" + hint) or lname.begins_with(hint + "_"):
				var val = o.get(name)
				if typeof(val) in [TYPE_INT, TYPE_STRING, TYPE_STRING_NAME, TYPE_BOOL]:
					parts.append("%s=%s" % [name, str(val)])
				break
	return "|".join(parts)


func _pos_of(o) -> Variant:
	if o is Node3D and o.is_inside_tree():
		return o.global_position
	for name in POS_HINT:
		var val = o.get(name)
		if val is Vector3 and val.is_finite():
			return val
	return null


func _team_of(o: Object) -> int:
	var t = o.get("team")
	return int(t) if typeof(t) == TYPE_INT else -1


func _group(list: Array, limit: int) -> Dictionary:
	var groups := {}
	for o in list:
		if typeof(o) != TYPE_OBJECT or o == null or not is_instance_valid(o):
			continue
		var k := _class_key(o)
		if not groups.has(k):
			if groups.size() >= limit:
				continue
			groups[k] = []
		groups[k].append(o)
	return groups


# Soldiers (res://scripts/units/soldier.gd) carry their class in `cls`
# (soldier_class.gd); cls.kind 0 = rifleman, 1 = LMG, 5 = RPG, 17 = marksman...
func _kind_of(o) -> int:
	var c = o.get("cls")
	if c != null and typeof(c) == TYPE_OBJECT and is_instance_valid(c):
		var k = c.get("kind")
		if typeof(k) == TYPE_INT:
			return k
	return -1


func _unit_key(o) -> String:
	var k := _kind_of(o)
	if k >= 0:
		return "kind=%d|team=%d" % [k, _team_of(o)]
	return _class_key(o)


func _group_units(list: Array, limit: int) -> Dictionary:
	var groups := {}
	for o in list:
		if typeof(o) != TYPE_OBJECT or o == null or not is_instance_valid(o):
			continue
		var k := _unit_key(o)
		if not groups.has(k):
			if groups.size() >= limit:
				continue
			groups[k] = []
		groups[k].append(o)
	return groups


func _rifleman(soldiers: Array) -> Object:
	var team: int = api.get_player_team()
	var best: Object = null
	for s in soldiers:
		if typeof(s) != TYPE_OBJECT or s == null or not is_instance_valid(s):
			continue
		if _kind_of(s) == 0 and _team_of(s) == team and not _is_true(s.get("is_leader")):
			return s
		if best == null and _kind_of(s) == 0:
			best = s
	return best if best else (soldiers[0] if soldiers.size() > 0 else null)


func _call_getter(o: Object, method: String, args: Array) -> Variant:
	if o == null or not o.has_method(method):
		return null
	return o.callv(method, args)


# =====================================================================
# Full probe
# =====================================================================

func _start_probe() -> void:
	if _busy:
		_say("Probe already running", "warn")
		return
	if not _in_match():
		_say("No soldiers found: start a skirmish, then press Home once units are on the field", "warn")
		return
	_run_probe()


func _run_probe() -> void:
	_busy = true
	_log_lines = []
	_out = _new_out("probe")
	R = api.load_script("lib/reflect.gd").new()
	R.max_props = 3000
	A = api.load_script("lib/assets.gd").new()
	A.setup(_out, R, func(m): _logw(m))
	var visuals: bool = bool(api.get_setting("export_visuals", false))
	var g = api.get_game()
	var t0 := Time.get_ticks_msec()
	_say("Probe v0.2 started (visuals %s)" % ("ON" if visuals else "off"))
	var summary := {"probe": "0.2", "dumped_at": Time.get_datetime_string_from_system(),
		"out": ProjectSettings.globalize_path(_out), "player_team": api.get_player_team(), "sections": {}}

	# 1. One soldier per real class (cls.kind) per team -------------------------
	var soldiers: Array = api.get_soldiers()
	var groups := _group_units(soldiers, 40)
	var rifleman = _rifleman(soldiers)
	var s_index := {}
	var classes_done := {}
	for key in groups.keys():
		var rep = groups[key][0]
		var label := str(key).replace("=", "").replace("|", "_")
		var dump = R.obj(rep, 2, _blocked_ids())
		dump["$unit_key"] = key
		dump["$count"] = groups[key].size()
		dump["$position"] = R.v(_pos_of(rep))
		dump["$is_rifleman"] = rep == rifleman
		_write("soldiers/%s.json" % label, dump)
		# Full class definition once per kind
		var c = rep.get("cls")
		var kind := _kind_of(rep)
		if c != null and not classes_done.has(kind):
			classes_done[kind] = true
			_write("classes/kind_%d.json" % kind, R.obj(c, 2, {}))
		s_index[label] = {"count": groups[key].size(), "rifleman": rep == rifleman}
		await _frame()
	summary["sections"]["soldiers"] = {"total": soldiers.size(), "groups": s_index}
	_say("Soldiers: %d class/team groups from %d men" % [groups.size(), soldiers.size()])

	# 2. The rifleman in depth: AI brain, behaviour bodies, every child node -----
	if rifleman:
		var deep := {"soldier": R.obj(rifleman, 3, _blocked_ids()), "children": {}}
		for child in rifleman.get_children():
			deep["children"][str(child.name)] = R.obj(child, 2, _blocked_ids())
			await _frame()
		var brain = rifleman.get_node_or_null("Brain")
		if brain:
			deep["brain"] = R.obj(brain, 3, _blocked_ids())
		_write("rifleman_deep.json", deep)
		summary["sections"]["rifleman"] = {"team": _team_of(rifleman), "look": rifleman.get("look"),
			"brain": brain != null, "children": deep["children"].keys()}
	await _frame()

	# 3. Optional visuals: each (team, look) model subtree once, own subtree only
	if visuals:
		var looks_done := {}
		for s in soldiers:
			if typeof(s) != TYPE_OBJECT or not is_instance_valid(s):
				continue
			var lk := "team%d_look%s" % [_team_of(s), str(s.get("look"))]
			if looks_done.has(lk) or looks_done.size() >= 12:
				continue
			looks_done[lk] = true
			var fall = s.get_node_or_null("Fall")
			var root: Node = fall if fall else s
			var found := {}
			A.collect(root, 4, found, {}, false)
			looks_done[lk] = {"glb": A.scene(root, lk), "visuals": A.export_found(found, lk, false)}
			await _frame()
			await _frame()
		summary["sections"]["visuals"] = looks_done

	# 4. Squads -------------------------------------------------------------------
	var squads: Array = api.get_squads()
	var sq_groups := _group(squads, 8)
	var sq_index := {}
	for key in sq_groups.keys():
		var label := "squad_%d" % sq_index.size()
		var dump = R.obj(sq_groups[key][0], 3, _blocked_ids())
		dump["$class_key"] = key
		_write("squads/%s.json" % label, dump)
		sq_index[label] = {"class_key": key, "count": sq_groups[key].size()}
		await _frame()
	summary["sections"]["squads"] = {"total": squads.size(), "classes": sq_index}

	# 5. Drones, aircraft, vehicles (data; reference for squad sUAS + Reaper) ----
	var air := {}
	for prop in ["drones", "bombers", "mortars"]:
		var arr = g.get(prop)
		if arr is Array:
			air[prop] = {"count": arr.size()}
			if arr.size() > 0:
				_write("air/%s_0.json" % prop, R.obj(arr[0], 3, _blocked_ids()))
		await _frame()
	var vehicles: Array = api.get_vehicles()
	var v_groups := _group(vehicles, 16)
	var v_index := {}
	for key in v_groups.keys():
		var label := "vehicle_%d" % v_index.size()
		_write("vehicles/%s.json" % label, R.obj(v_groups[key][0], 2, _blocked_ids()))
		v_index[label] = {"class_key": key, "count": v_groups[key].size()}
		await _frame()
	air["vehicles"] = v_index
	summary["sections"]["air_and_vehicles"] = air
	if air.get("drones", {}).get("count", 0) == 0:
		_logw("No drones alive: fly a recon/FPV drone and re-run to capture drone data.")

	# 6. Command (buy menu), drone panel, factions, commander -----------------
	var cmd = g.get("command")
	var tools := []
	if cmd:
		var misses := 0
		for t in range(0, 64):
			var label_t = _call_getter(cmd, "tool_label", [t])
			if label_t == null or str(label_t) == "":
				misses += 1
				if misses > 8 and tools.size() > 0:
					break
				continue
			misses = 0
			tools.append({"t": t, "label": str(label_t),
				"name": str(_call_getter(cmd, "name_of", [t])),
				"price": R.v(_call_getter(cmd, "price_of", [t])),
				"note": str(_call_getter(cmd, "tool_note", [t])),
				"unit_tool": R.v(_call_getter(cmd, "unit_tool", [t])),
				"free": R.v(_call_getter(cmd, "is_free_tool", [t]))})
		_write("command/tools.json", tools)
		_write("command/ring_items.json", R.v(_call_getter(cmd, "ring_items", []), 3))
		_write("command/command.json", R.obj(cmd, 2, {}))
		var dp = cmd.get_node_or_null("DronePanel")
		if dp:
			_write("command/drone_panel.json", R.obj(dp, 2, {}))
	summary["sections"]["buy_tools"] = tools.size()
	await _frame()

	var factions := {}
	for team in [0, 1]:
		factions["faction_of(%d)" % team] = R.v(_call_getter(g, "faction_of", [team]), 3)
	for p in g.get_property_list():
		var n: String = p.get("name", "").to_lower()
		if (p.get("usage", 0) & PROPERTY_USAGE_SCRIPT_VARIABLE) and (n.contains("faction") or n.contains("look") or n.contains("force") or n.contains("loadout") or n.contains("army")):
			factions[p["name"]] = R.v(g.get(p["name"]), 3)
	_write("factions.json", factions)
	var commander = g.get("rts_commander")
	if commander:
		_write("rts_commander.json", R.obj(commander, 2, {}))
	await _frame()

	# 7. Scripts: signatures, constants (unit tables), source availability ----
	for s in [g.get_script(), cmd.get_script() if cmd else null, commander.get_script() if commander else null]:
		if s:
			R.note_script(s)
	var done := {}
	var script_list := []
	var guard := 0
	while guard < 10:
		guard += 1
		var pending := []
		for k in R.scripts.keys():
			if not done.has(k):
				pending.append(k)
		if pending.is_empty():
			break
		for k in pending:
			done[k] = true
			var info = R.script_info(R.scripts[k])
			_write("scripts/%s.json" % str(k).replace("res://", "").replace("/", "__").validate_filename(), info)
			script_list.append({"script": k, "methods": info["methods"].size(), "constants": info["constants"].size(), "source": info["source_available"]})
			await _frame()
	summary["sections"]["scripts"] = script_list

	# 8. Summary ------------------------------------------------------------------
	summary["assets"] = {"meshes": A.index["meshes"].size(), "textures": A.index["textures"].size(),
		"skeletons": A.index["skeletons"].size(), "animations": A.index["animations"].size(),
		"scenes": A.index["scenes"].size(), "errors": A.index["errors"]}
	summary["seconds"] = (Time.get_ticks_msec() - t0) / 1000.0
	summary["log"] = _log_lines
	_write("assets_index.json", A.index)
	_write("summary.json", summary)
	_busy = false
	_say("Probe done in %.1fs: %d unit groups, %d scripts" % [summary["seconds"], groups.size(), script_list.size()], "success")


# =====================================================================
# Behaviour recorder
# =====================================================================

# PgUp: how soldiers carry weapons and kit (lib/gear_probe.gd). Selected
# soldiers first, then one of each team/class and each Future Infantry role.
func _gear_dump() -> void:
	if not _in_match():
		_say("No soldiers found: start a match first", "warn")
		return
	var G = api.load_script("lib/gear_probe.gd")
	if G == null:
		_say("gear_probe.gd failed to compile", "warn")
		return
	var dir := _new_out("gear")
	var RR = api.load_script("lib/reflect.gd").new()
	var AA = api.load_script("lib/assets.gd").new()
	AA.setup(dir, RR, func(m): _logw(m))
	var sel := []
	var cmd = api.get_game().get("command")
	if cmd and cmd.get("selected_men") is Array:
		for m in cmd.get("selected_men"):
			var b = _body_of(m)
			if b:
				sel.append(b)
	var t0 := Time.get_ticks_msec()
	var res: Dictionary = G.new().run(api, RR, AA, dir, api.get_soldiers(), sel)
	var fa := FileAccess.open(dir.path_join("gear.json"), FileAccess.WRITE)
	if fa != null:
		fa.store_string(JSON.stringify(res, "	"))
		fa.close()
	_say("Gear dump: %d soldiers, %d meshes in %d ms -> %s" % [res["soldiers"].size(), int(res["meshes_exported"]), Time.get_ticks_msec() - t0, ProjectSettings.globalize_path(dir)])


func _air_dump() -> void:
	if not _in_match():
		_say("No soldiers found: start a match first", "warn")
		return
	if _air != null and _air.active:
		_air.finish("stopped by hand")
		_say("Air probe stopped -> " + ProjectSettings.globalize_path(_air.dir))
		return
	var S = api.load_script("lib/air_probe.gd")
	if S == null:
		_say("air_probe.gd failed to compile", "warn")
		return
	_air = S.new()
	var res: Dictionary = _air.start(api, api.load_script("lib/reflect.gd").new(), _new_out("air"), func(m): _logw(m))
	_say("Air probe: %d helicopters, %d Thunders. Recording 25 s: zoom in and out over them now." % [int(res["helicopters"]), int(res["thunders"])])


# Pause: the native UI surfaces (lib/ui_probe.gd). Takes a few seconds: it
# selects units in turn and shows each buy tab, then puts everything back.
func _ui_dump() -> void:
	if _ui != null and _ui.active:
		_say("UI probe already running", "warn")
		return
	if not _in_match():
		_say("No soldiers found: start a match first", "warn")
		return
	var S = api.load_script("lib/ui_probe.gd")
	if S == null:
		_say("ui_probe.gd failed to compile", "warn")
		return
	_ui = S.new()
	var dir := _new_out("ui")
	_say("UI probe running (about 10 s): leave the mouse still")
	var res: Dictionary = await _ui.run(api, api.load_script("lib/reflect.gd").new(), dir, func(m): _logw(m), _is_true(api.get_setting("ui_experiments", true)))
	var ex = res.get("sections", {}).get("experiments", {})
	_say("UI probe done in %.1f s -> %s" % [float(res.get("seconds", 0.0)), ProjectSettings.globalize_path(dir)], "success")
	if typeof(ex) == TYPE_DICTIONARY:
		for k in ex.keys():
			api.log_info("ui probe: %s: %s" % [k, str(ex[k])])


func _start_record() -> void:
	if _rec_target != null:
		_say("Already recording", "warn")
		return
	if not _in_match():
		_say("No soldiers found: start a match first", "warn")
		return
	R = api.load_script("lib/reflect.gd").new()
	var g = api.get_game()
	var target: Object = null
	var cmd = g.get("command")
	if cmd and cmd.get("selected_men") is Array and cmd.get("selected_men").size() > 0:
		# selected_men can hold soldier_brain nodes, not soldiers: map to bodies
		var sel := []
		for m in cmd.get("selected_men"):
			var b = _body_of(m)
			if b:
				sel.append(b)
		if sel.size() > 0:
			target = sel[0]
		for m in sel:  # selecting a whole squad is fine: prefer a plain rifleman
			if _kind_of(m) == 0 and not _is_true(m.get("is_leader")):
				target = m
				break
	if target == null:
		target = _rifleman(api.get_soldiers())
	if target == null:
		_say("No soldier to record", "warn")
		return
	# Set the output dir first: v0.2 crashed in the squad search below and the
	# recorder then wrote timeline.json to the game's install folder.
	_out = _new_out("behaviour")
	_rec_dir = _out
	_rec_brain = target.call("get_node_or_null", "Brain") if target is Node else null
	_rec_squad = null
	if _rec_brain and typeof(_rec_brain.get("squad")) == TYPE_OBJECT:
		_rec_squad = _rec_brain.get("squad")
	if _rec_squad == null:
		for sq in api.get_squads():
			for name in _script_vars(target):
				# is_same(): `==` throws in Godot 4 when types differ (Array vs Object)
				if is_same(target.get(name), sq):
					_rec_squad = sq
					break
			if _rec_squad:
				break
	_rec_t = 0.0
	_rec_acc = 0.0
	_rec_frames = []
	_rec_last = R.scalars(target)
	_rec_last_brain = R.scalars(_rec_brain) if _rec_brain else {}
	_rec_last_squad = R.scalars(_rec_squad) if _rec_squad else {}
	_write("start.json", {"soldier_class": _unit_key(target), "team": _team_of(target),
		"soldier": R.obj(target, 2, _blocked_ids()), "soldier_scalars": _rec_last,
		"brain_scalars": _rec_last_brain,
		"squad_class": _class_key(_rec_squad) if _rec_squad else "", "squad_scalars": _rec_last_squad})
	_rec_target = target  # start sampling only once setup has fully succeeded
	set_process(true)
	_say("Recording %s for %ds" % [_unit_key(target), int(RECORD_SECONDS)])


func _toggle_fight() -> void:
	if _fight != null and _fight.active:
		var sm: Dictionary = _fight.finish("stopped")
		_say_fight(sm)
		return
	if not _in_match():
		_say("No soldiers found: start a match first", "warn")
		return
	var S = api.load_script("lib/fight_rec.gd")
	var RS = api.load_script("lib/reflect.gd")
	if S == null or RS == null:
		_say("fight recorder failed to load", "error")
		return
	_fight = S.new()
	var why: String = _fight.start(api, RS.new(), _new_out("fight"), false)
	if why != "":
		_say(why, "warn")
		_fight = null
		return
	set_process(true)
	_say("Recording the fight (PgDn to stop; ends by itself after %ds or %ds without contact)" % [int(_fight.seconds()), 20])


# Starts a recording by itself on the first live datalink contact.
func _auto_fight() -> void:
	if not _is_true(api.get_setting("auto_fight", true)) or not _in_match():
		return
	var S = api.load_script("lib/fight_rec.gd")
	if S == null or not S.contact(api):
		return
	var RS = api.load_script("lib/reflect.gd")
	_fight = S.new()
	var why: String = _fight.start(api, RS.new(), _new_out("fight"), true)
	if why != "":
		_fight = null
		return
	api.log_info("probe: contact; recording the fight automatically (all Future Infantry + datalink enemies)")
	api.notify("Probe: recording fight", "info", 2.0)


func _say_fight(sm: Dictionary) -> void:
	var o: Dictionary = sm.get("sides", {}).get("ours", {})
	var e: Dictionary = sm.get("sides", {}).get("enemy", {})
	_say("Fight saved: ours %d men, %d shots, %d hit, %d down | enemy %d men, %d shots, %d hit, %d down" % [
		int(o.get("men", 0)), int(o.get("shots", 0)), int(o.get("hits_taken", 0)), int(o.get("down", 0)),
		int(e.get("men", 0)), int(e.get("shots", 0)), int(e.get("hits_taken", 0)), int(e.get("down", 0))], "success")


func _process(delta: float) -> void:
	if _air != null and _air.active and not _air.tick(delta):
		_say("Air probe finished -> " + ProjectSettings.globalize_path(_air.dir))
	if _fight != null and _fight.active:
		if not _fight.tick(delta):
			_say_fight(_fight._summary())
	else:
		_auto_t -= delta
		if _auto_t <= 0.0:
			_auto_t = 0.5
			_auto_fight()
	if _rec_target == null:
		return
	if not is_instance_valid(_rec_target):
		_finish_record("soldier freed (died/removed)")
		return
	_rec_t += delta
	_rec_acc += delta
	if _rec_acc < RECORD_STEP:
		return
	_rec_acc = 0.0
	var now: Dictionary = R.scalars(_rec_target)
	var changed := {}
	for k in now.keys():
		if not _rec_last.has(k) or _differs(_rec_last[k], now[k]):
			changed[k] = now[k]
	var br_changed := {}
	if _rec_brain and is_instance_valid(_rec_brain):
		var br_now: Dictionary = R.scalars(_rec_brain)
		for k in br_now.keys():
			if not _rec_last_brain.has(k) or _differs(_rec_last_brain[k], br_now[k]):
				br_changed[k] = br_now[k]
		_rec_last_brain = br_now
	var sq_changed := {}
	if _rec_squad and is_instance_valid(_rec_squad):
		var sq_now: Dictionary = R.scalars(_rec_squad)
		for k in sq_now.keys():
			if not _rec_last_squad.has(k) or _differs(_rec_last_squad[k], sq_now[k]):
				sq_changed[k] = sq_now[k]
		_rec_last_squad = sq_now
	if not changed.is_empty() or not br_changed.is_empty() or not sq_changed.is_empty():
		_rec_frames.append({"t": snappedf(_rec_t, 0.01), "soldier": changed, "brain": br_changed, "squad": sq_changed})
	_rec_last = now
	if _rec_t >= RECORD_SECONDS:
		_finish_record("done")


func _differs(a, b) -> bool:
	return typeof(a) != typeof(b) or a != b


func _finish_record(reason: String) -> void:
	var counts := {}
	for fr in _rec_frames:
		for k in fr["soldier"].keys():
			counts[k] = counts.get(k, 0) + 1
	_out = _rec_dir
	_write("timeline.json", {"reason": reason, "seconds": _rec_t, "step": RECORD_STEP,
		"change_counts": counts, "frames": _rec_frames})
	_rec_target = null
	_rec_squad = null
	_rec_brain = null
	_say("Behaviour recording saved (%s, %d changes)" % [reason, _rec_frames.size()], "success")


func _is_true(v) -> bool:
	return typeof(v) == TYPE_BOOL and v


# selected_men may hold soldier_brain nodes; their `body` is the soldier.
func _body_of(m):
	if m == null or typeof(m) != TYPE_OBJECT or not is_instance_valid(m):
		return null
	if _kind_of(m) >= 0:
		return m
	var b = m.get("body")
	if typeof(b) == TYPE_OBJECT and b != null and is_instance_valid(b):
		return b
	return null


# tools/check_mods.sh sets DEFILADE_MOD_CHECK=1: compile every lib script now,
# including the ones loaded only on demand (a hotkey), so their errors show.
func _check_all_libs() -> void:
	if OS.get_environment("DEFILADE_MOD_CHECK") != "1":
		return
	var lib: String = str(api.mod_dir).path_join("lib")
	for f in DirAccess.get_files_at(lib):
		if f.ends_with(".gd") and api.load_script("lib/" + f) == null:
			push_error("mod check: lib/%s failed to compile" % f)
