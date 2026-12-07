extends Node
# Probe: modder tool for the Future Soldier squad (docs/plan-future-soldier-squad.md).
#
#   Home  : full probe (start a skirmish first, wait until units are fighting)
#   End   : record the selected soldier's behaviour for 30 s
#           (select one rifleman first; falls back to a player-team rifleman)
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
var _rec_t := 0.0
var _rec_acc := 0.0
var _rec_last := {}
var _rec_last_squad := {}
var _rec_frames := []
var _rec_dir := ""


func _mod_init(a) -> void:
	api = a
	api.register_hotkey("probe_run", KEY_HOME, "Probe: full dump", _start_probe)
	api.register_hotkey("probe_record", KEY_END, "Probe: record soldier behaviour 30 s", _start_record)
	if api.has_method("register_quick_button"):
		api.register_quick_button("probe_run", "Probe: full dump", "Home", _start_probe, 90)
		api.register_quick_button("probe_record", "Probe: record behaviour", "End", _start_record, 91)
	api.register_setting("run_btn", {"type": "action", "label": "Run full probe (in a match)", "callback": func(_v): _start_probe()})
	api.register_setting("rec_btn", {"type": "action", "label": "Record selected soldier 30 s", "callback": func(_v): _start_record()})
	api.log_info("Probe ready: Home = full dump, End = behaviour recording.")


func _mod_unload() -> void:
	_rec_target = null
	set_process(false)


# =====================================================================
# Helpers
# =====================================================================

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


func _rifleman(soldiers: Array) -> Object:
	var team: int = api.get_player_team()
	var best: Object = null
	for s in soldiers:
		if typeof(s) != TYPE_OBJECT or s == null or not is_instance_valid(s):
			continue
		var key := _class_key(s).to_lower()
		if _team_of(s) == team and key.contains("rifle") and not key.contains("leader=true"):
			return s
		if best == null and _team_of(s) == team:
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
	A = api.load_script("lib/assets.gd").new()
	A.setup(_out, R, func(m): _logw(m))
	var g = api.get_game()
	var t0 := Time.get_ticks_msec()
	_say("Probe started -> " + ProjectSettings.globalize_path(_out))
	var summary := {"dumped_at": Time.get_datetime_string_from_system(), "out": ProjectSettings.globalize_path(_out),
		"player_team": api.get_player_team(), "sections": {}}

	# 1. Soldiers: one full dump per distinct class, plus visuals ---------------
	var soldiers: Array = api.get_soldiers()
	var groups := _group(soldiers, 24)
	var s_index := {}
	var rifleman = _rifleman(soldiers)
	for key in groups.keys():
		var rep: Object = groups[key][0]
		var label := ("soldier_%d" % s_index.size())
		var visited := _blocked_ids()
		var dump = R.obj(rep, 3, visited)
		dump["$class_key"] = key
		dump["$count_of_this_class"] = groups[key].size()
		dump["$team"] = _team_of(rep)
		dump["$position"] = R.v(_pos_of(rep))
		dump["$is_rifleman_candidate"] = rep == rifleman
		_write("soldiers/%s.json" % label, dump)
		var found := {}
		A.collect(rep, 3, found, _blocked_ids())
		var vis = A.export_found(found, label)
		s_index[label] = {"class_key": key, "count": groups[key].size(), "team": _team_of(rep), "visuals": vis, "rifleman": rep == rifleman}
		await _frame()
	summary["sections"]["soldiers"] = {"total": soldiers.size(), "classes": s_index}
	_say("Soldiers: %d classes from %d men" % [groups.size(), soldiers.size()])

	# 2. Skeletons near the rifleman (if soldiers aren't nodes themselves) -----
	var sk_near := []
	var rpos = _pos_of(rifleman) if rifleman else null
	for sk in api.find_nodes("*", "Skeleton3D"):
		if not (sk is Skeleton3D):
			continue
		var d := 1.0e9
		if rpos is Vector3:
			d = sk.global_position.distance_to(rpos)
		sk_near.append({"node": str(sk.get_path()), "bones": sk.get_bone_count(), "dist_to_rifleman": snappedf(d, 0.01), "ref": sk})
	sk_near.sort_custom(func(a, b): return a["dist_to_rifleman"] < b["dist_to_rifleman"])
	var sk_out := []
	for i in range(sk_near.size()):
		var e: Dictionary = sk_near[i]
		var sk: Skeleton3D = e["ref"]
		e.erase("ref")
		if i < 3:
			e["bones_file"] = A.skeleton(sk, "near_rifleman_%d" % i)
			var root: Node = sk.get_parent() if sk.get_parent() else sk
			e["glb"] = A.scene(root, "rifleman_candidate_%d" % i)
			var found := {}
			A.collect(root, 3, found, _blocked_ids())
			e["visuals"] = A.export_found(found, "rifleman_candidate_%d" % i)
		sk_out.append(e)
		if sk_out.size() >= 40:
			break
	summary["sections"]["skeletons_in_scene"] = {"total": sk_near.size(), "list": sk_out}
	await _frame()

	# 3. Human-sized meshes in the scene (instanced soldier LODs, pose ghosts) --
	var human := []
	for mmi in api.find_nodes("*", "MultiMeshInstance3D") + api.find_nodes("*", "MeshInstance3D"):
		var m: Mesh = null
		var instances := 1
		if mmi is MultiMeshInstance3D and mmi.multimesh:
			m = mmi.multimesh.mesh
			instances = mmi.multimesh.instance_count
		elif mmi is MeshInstance3D:
			m = mmi.mesh
		if m == null:
			continue
		var sz: Vector3 = m.get_aabb().size
		if sz.y > 0.9 and sz.y < 2.4 and sz.x < 1.8 and sz.z < 1.8:
			var info = A.mesh(m, "human-sized: " + str(mmi.get_path()))
			human.append({"node": str(mmi.get_path()), "class": mmi.get_class(), "instances": instances,
				"script": mmi.get_script().resource_path if mmi.get_script() else "", "tris": info.get("tris", -1), "file": info.get("file", "")})
		if human.size() >= 60:
			break
	summary["sections"]["human_sized_meshes"] = human
	_say("Meshes: %d human-sized candidates" % human.size())
	await _frame()

	# 4. Animations -------------------------------------------------------------
	var anims := {}
	var lib = g.get("_anims")
	if lib is AnimationLibrary:
		anims["Main._anims"] = A.anim_library(lib, "main_anims")
	if rifleman and rifleman.get("look") != null:
		var r = _call_getter(g, "anims_for", [_team_of(rifleman), rifleman.get("look")])
		if r is AnimationLibrary:
			anims["anims_for(rifleman)"] = A.anim_library(r, "anims_for_rifleman")
		elif r != null:
			anims["anims_for(rifleman)"] = R.v(r, 2)
	summary["sections"]["animations"] = anims
	await _frame()

	# 5. Squads -----------------------------------------------------------------
	var squads: Array = api.get_squads()
	var sq_groups := _group(squads, 8)
	var sq_index := {}
	for key in sq_groups.keys():
		var rep = sq_groups[key][0]
		var label := "squad_%d" % sq_index.size()
		var dump = R.obj(rep, 3, _blocked_ids())
		dump["$class_key"] = key
		_write("squads/%s.json" % label, dump)
		sq_index[label] = {"class_key": key, "count": sq_groups[key].size()}
	summary["sections"]["squads"] = {"total": squads.size(), "classes": sq_index}
	await _frame()

	# 6. Drones, aircraft, vehicles (reference for squad sUAS + Reaper) --------
	var air := {}
	for prop in ["drones", "bombers", "mortars"]:
		var arr = g.get(prop)
		if arr is Array:
			air[prop] = {"count": arr.size()}
			if arr.size() > 0:
				_write("air/%s_0.json" % prop, R.obj(arr[0], 3, _blocked_ids()))
				var found := {}
				A.collect(arr[0], 3, found, _blocked_ids())
				air[prop]["visuals"] = A.export_found(found, prop)
	var vehicles: Array = api.get_vehicles()
	var v_groups := _group(vehicles, 16)
	var v_index := {}
	for key in v_groups.keys():
		var label := "vehicle_%d" % v_index.size()
		var rep = v_groups[key][0]
		_write("vehicles/%s.json" % label, R.obj(rep, 2, _blocked_ids()))
		v_index[label] = {"class_key": key, "count": v_groups[key].size()}
		var kl: String = str(key).to_lower()
		if "heli" in kl or "air" in kl or "drone" in kl:
			var found := {}
			A.collect(rep, 3, found, _blocked_ids())
			v_index[label]["visuals"] = A.export_found(found, label)
	air["vehicles"] = v_index
	summary["sections"]["air_and_vehicles"] = air
	if air.get("drones", {}).get("count", 0) == 0:
		_logw("No drones alive: fly a recon/FPV drone and re-run to capture drone data.")
	await _frame()

	# 7. Command (buy menu), drone panel, factions, commander ------------------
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

	var factions := {}
	for team in [0, 1]:
		factions["faction_of(%d)" % team] = R.v(_call_getter(g, "faction_of", [team]), 3)
	for p in g.get_property_list():
		var n: String = p.get("name", "").to_lower()
		if (p.get("usage", 0) & PROPERTY_USAGE_SCRIPT_VARIABLE) and (n.contains("faction") or n.contains("look") or n.contains("force") or n.contains("loadout") or n.contains("army") or n.contains("anim")):
			factions[p["name"]] = R.v(g.get(p["name"]), 3)
	_write("factions.json", factions)

	var commander = g.get("rts_commander")
	if commander:
		_write("rts_commander.json", R.obj(commander, 2, {}))
	await _frame()

	# 8. Scripts: signatures, constants (unit tables), source availability ----
	for s in [g.get_script(), cmd.get_script() if cmd else null, commander.get_script() if commander else null]:
		if s:
			R.note_script(s)
	var done := {}
	var script_list := []
	var guard := 0
	while guard < 10:  # script_info can discover more scripts (bases, inner classes)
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
			_write("scripts/%s.json" % k.replace("res://", "").replace("/", "__").validate_filename(), info)
			script_list.append({"script": k, "methods": info["methods"].size(), "constants": info["constants"].size(), "source": info["source_available"]})
			await _frame()
	summary["sections"]["scripts"] = script_list

	# 9. Summary ----------------------------------------------------------------
	summary["assets"] = {"meshes": A.index["meshes"].size(), "materials": A.index["materials"].size(),
		"textures": A.index["textures"].size(), "skeletons": A.index["skeletons"].size(),
		"animations": A.index["animations"].size(), "scenes": A.index["scenes"].size(), "errors": A.index["errors"]}
	summary["seconds"] = (Time.get_ticks_msec() - t0) / 1000.0
	summary["log"] = _log_lines
	_write("assets_index.json", A.index)
	_write("summary.json", summary)
	_busy = false
	_say("Probe done in %.1fs: %d soldier classes, %d meshes, %d textures, %d scripts" % [summary["seconds"], groups.size(), A.index["meshes"].size(), A.index["textures"].size(), script_list.size()], "success")


# =====================================================================
# Behaviour recorder
# =====================================================================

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
		target = cmd.get("selected_men")[0]
	if target == null:
		target = _rifleman(api.get_soldiers())
	if target == null:
		_say("No soldier to record", "warn")
		return
	_rec_target = target
	_rec_squad = null
	for sq in api.get_squads():
		for name in _script_vars(target):
			if target.get(name) == sq:
				_rec_squad = sq
				break
		if _rec_squad:
			break
	_out = _new_out("behaviour")
	_rec_dir = _out
	_rec_t = 0.0
	_rec_acc = 0.0
	_rec_frames = []
	_rec_last = R.scalars(target)
	_rec_last_squad = R.scalars(_rec_squad) if _rec_squad else {}
	_write("start.json", {"soldier_class": _class_key(target), "team": _team_of(target),
		"soldier": R.obj(target, 2, _blocked_ids()), "soldier_scalars": _rec_last,
		"squad_class": _class_key(_rec_squad) if _rec_squad else "", "squad_scalars": _rec_last_squad})
	set_process(true)
	_say("Recording %s for %ds" % [_class_key(target), int(RECORD_SECONDS)])


func _process(delta: float) -> void:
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
		if not _rec_last.has(k) or _rec_last[k] != now[k]:
			changed[k] = now[k]
	var sq_changed := {}
	if _rec_squad and is_instance_valid(_rec_squad):
		var sq_now: Dictionary = R.scalars(_rec_squad)
		for k in sq_now.keys():
			if not _rec_last_squad.has(k) or _rec_last_squad[k] != sq_now[k]:
				sq_changed[k] = sq_now[k]
		_rec_last_squad = sq_now
	if not changed.is_empty() or not sq_changed.is_empty():
		_rec_frames.append({"t": snappedf(_rec_t, 0.01), "soldier": changed, "squad": sq_changed})
	_rec_last = now
	if _rec_t >= RECORD_SECONDS:
		_finish_record("done")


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
	_say("Behaviour recording saved (%s, %d changes)" % [reason, _rec_frames.size()], "success")
