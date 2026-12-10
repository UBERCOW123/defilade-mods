extends RefCounted
# After-action numbers for every Future Infantry engagement.
#
# An engagement opens with the first live datalink ping and closes when there
# has been no live ping and no Future Infantry shot for quiet_s. Then one
# report goes to <mod>/out/aar/aar_<time>.json, one line to the log and a
# short notice on screen.
#
# Measured (sampled every 0.2 s):
#   ping to first shot  for each enemy, seconds from his first live ping to
#                       the first Future Infantry shot at him (median, mean)
#   ambush shots        shots at an enemy the shooter was pre-aiming at
#                       (datalink watch) in the 2 s before
#   rounds / shots      per man, from ammo and the game's fired_ms
#   pinned              share of man-seconds with suppression over 0.5
#   damage              taken by our men; done to tracked enemies while one
#                       of our men had him as target (approximate: other
#                       friendlies may have been shooting too)
#   enemies             pinged, engaged, downed or killed; our men downed
#   fire control        forced target switches, wall shots and hits

var api = null
var B: Dictionary = {}
var link = null
var fc = null
var wall = null
var names = null
var tac = null    # tactics layer, set by main

var active := false
var reports := 0

var _t0 := 0.0
var _now := 0.0
var _last_contact := 0.0
var _men: Dictionary = {}       # id -> record
var _foes: Dictionary = {}      # id -> record
var _watched: Dictionary = {}   # "man_id:enemy_id" -> last time he was pre-aiming at him
var _ambush := 0
var _base := {}
var _base_tac := {}
var extras: Dictionary = {}     # name -> module with a `stats` dict (posture, suppressor), set by main
var _base_x: Dictionary = {}
var _stamp := ""
var _saved_at := 0.0                 # fire control / wall counters at the start


func setup(a, balance: Dictionary, datalink, fire_control, wallshot, name_book) -> void:
	api = a
	names = name_book
	B = balance
	link = datalink
	fc = fire_control
	wall = wallshot


func tick(dt: float, now: float, members: Array) -> void:
	_now = now
	var live: Array = link.live_bodies()
	if not active:
		if live.is_empty() or members.is_empty():
			return
		_open(now)
	if not live.is_empty():
		_last_contact = now
	for m in members:
		_sample_man(m, dt)
	for e in live:
		var id: int = e.get_instance_id()
		if not _foes.has(id):
			_foes[id] = {"kind": _kind(e), "first_ping": now, "first_shot": -1.0, "hp": _f(e.get("hp")), "dmg_by_us": 0.0, "down": false}
	_sample_foes(members)
	for id in fc.tasks.keys():
		var tk = fc.tasks[id]
		if tk["why"] == "watch" or tk["why"] == "flank":
			if is_instance_valid(tk["e"]):
				_watched["%d:%d" % [id, tk["e"].get_instance_id()]] = now
	if now - _last_contact > float(B.get("quiet_s", 15.0)):
		close("quiet")
		return
	# saved every save_s while the fight goes on, so quitting loses nothing
	if now - _saved_at >= float(B.get("save_s", 30.0)):
		_saved_at = now
		_write(_report("in progress"))


func close(reason: String) -> void:
	if not active:
		return
	active = false
	var rep := _report(reason)
	reports += 1
	var path := _write(rep)
	var s: Dictionary = rep["summary"]
	var td: Dictionary = rep["tactics"]
	var line := "AAR %ds: enemies %d seen, %d down | ours %d down | ping->shot median %s s | ambush shots %d | rounds %d | pinned %d%% | switches %d | wall %d/%d" % [
		int(s["duration_s"]), int(s["enemies_seen"]), int(s["enemies_down"]), int(s["ours_down"]),
		str(s["ping_to_shot_median_s"]), int(s["ambush_shots"]), int(s["rounds"]), int(round(float(s["pinned_share"]) * 100.0)),
		int(s["switches"]), int(s["wall_hits"]), int(s["wall_shots"])]
	if not td.is_empty():
		line += " | prone %d, unpin %d, counter %d, fire-plan %d bursts (%d rounds, %d misfires), gunner kept %d, moves %d" % [int(td.get("prone", 0)), int(td.get("unpin", 0)), int(td.get("counter_bursts", 0)), int(td.get("fire_bursts", 0)), int(td.get("burst_rounds", 0)), int(td.get("burst_misfires", 0)), int(td.get("gunner_kept", 0)), int(td.get("spread", 0)) + int(td.get("fire_pos", 0))]
	var xd: Dictionary = rep.get("systems", {})
	if xd.has("posture"):
		var pd: Dictionary = xd["posture"]
		line += " | posts %d (overwatch %d, standoff %d, garrison %d), smoke %d" % [int(pd.get("posts", 0)), int(pd.get("overwatch", 0)), int(pd.get("standoff", 0)), int(pd.get("garrison", 0)), int(pd.get("smokes", 0))]
	if xd.has("suppressor"):
		var sd: Dictionary = xd["suppressor"]
		line += " | heard %d: masked %d, blurred %d, crack %d" % [int(sd.get("heard", 0)), int(sd.get("masked", 0)), int(sd.get("blurred", 0)), int(sd.get("crack_blurred", 0))]
	if xd.has("grenadier") and int(xd["grenadier"].get("rounds", 0)) > 0:
		var gd: Dictionary = xd["grenadier"]
		line += " | PGS %d rds (air %d, pen %d, breach %d/%d): %d hit, %d down, air hits %d, friendly hit %d" % [int(gd.get("rounds", 0)), int(gd.get("airburst", 0)), int(gd.get("pen", 0)), int(gd.get("breach_opened", 0)), int(gd.get("breach", 0)), int(gd.get("enemy_hit", 0)), int(gd.get("enemy_down", 0)), int(gd.get("air_hits", 0)), int(gd.get("friendly_hit", 0))]
	api.log_info("future_soldier: " + line + "  (" + path + ")")
	if reason != "quit":
		if bool(B.get("notify_full", true)):
			api.notify("Datalink " + line, "info", 6.0)
		else:   # release build: the headline only
			api.notify("After action (%d s): %d enemies down, %d of ours down." % [int(s["duration_s"]), int(s["enemies_down"]), int(s["ours_down"])], "info", 4.0)


# ---------------------------------------------------------------------------

func _write(rep: Dictionary) -> String:
	if not bool(B.get("write", true)):
		return "not saved"   # release build: no report files
	var dir: String = api.mod_dir.path_join("out").path_join("aar")
	DirAccess.make_dir_recursive_absolute(dir)
	var path: String = dir.path_join("aar_%s.json" % _stamp)
	var fa := FileAccess.open(path, FileAccess.WRITE)
	if fa != null:
		fa.store_string(JSON.stringify(rep, "	"))
		fa.close()
	return path


func _open(now: float) -> void:
	active = true
	_stamp = Time.get_datetime_string_from_system().replace(":", "-")
	_saved_at = now
	_t0 = now
	_last_contact = now
	_men.clear()
	_foes.clear()
	_watched.clear()
	_ambush = 0
	_base = {"friendly_purged": link.friendly_purged, "switches": fc.switches, "retargets": fc.retargets, "wall_shots": wall.shots, "wall_hits": wall.hits, "alerts": fc.alerts}
	_base_tac = tac.stats.duplicate() if tac != null else {}
	_base_x.clear()
	for k in extras:
		_base_x[k] = extras[k].stats.duplicate()


func _sample_man(m, dt: float) -> void:
	var id: int = m.get_instance_id()
	var ammo = m.get("ammo")
	var fired = m.get("fired_ms")
	var hp: float = _f(m.get("hp"))
	if not _men.has(id):
		var nm: String = names.name_of(m)
		if nm == "":
			nm = str(m.name)
		_men[id] = {"name": nm, "weapon": str(m.get_meta("fs_weapon", "")), "rounds": 0, "shots": 0,
			"ambush_shots": 0, "dmg_taken": 0.0, "pinned_s": 0.0, "down": false,
			"_ammo": ammo, "_fired": fired, "_hp": hp}
		return
	var r: Dictionary = _men[id]
	if typeof(ammo) == TYPE_INT and typeof(r["_ammo"]) == TYPE_INT and int(ammo) < int(r["_ammo"]):
		r["rounds"] = int(r["rounds"]) + int(r["_ammo"]) - int(ammo)
	r["_ammo"] = ammo
	if typeof(fired) == TYPE_INT and typeof(r["_fired"]) == TYPE_INT and int(fired) != int(r["_fired"]):
		r["shots"] = int(r["shots"]) + 1
		_on_shot(m, id, r)
	r["_fired"] = fired
	if hp < float(r["_hp"]) - 0.01:
		r["dmg_taken"] = float(r["dmg_taken"]) + float(r["_hp"]) - hp
	r["_hp"] = hp
	var sup = m.get("suppression")
	if typeof(sup) == TYPE_FLOAT and sup > 0.5:
		r["pinned_s"] = float(r["pinned_s"]) + dt
	if _down(m):
		r["down"] = true


func _on_shot(m, mid: int, r: Dictionary) -> void:
	var t = _target(m)
	if t == null:
		return
	var eid: int = t.get_instance_id()
	var f = _foes.get(eid)
	if f != null and float(f["first_shot"]) < 0.0:
		f["first_shot"] = _now
	var w = _watched.get("%d:%d" % [mid, eid])
	if w != null and _now - float(w) <= 2.0:
		_ambush += 1
		r["ambush_shots"] = int(r["ambush_shots"]) + 1


func _sample_foes(members: Array) -> void:
	var targeted := {}
	for m in members:
		var t = _target(m)
		if t != null:
			targeted[t.get_instance_id()] = true
	for id in _foes.keys():
		var f: Dictionary = _foes[id]
		var e = instance_from_id(id)
		if e == null or not is_instance_valid(e):
			continue
		var hp: float = _f(e.get("hp"))
		if hp < float(f["hp"]) - 0.01 and targeted.has(id):
			f["dmg_by_us"] = float(f["dmg_by_us"]) + float(f["hp"]) - hp
		f["hp"] = hp
		if _down(e) and not f["down"]:
			f["down"] = true
			f["down_at"] = _now


func _report(reason: String) -> Dictionary:
	var lat := []
	var engaged := 0
	var down := 0
	var dmg := 0.0
	var foes := []
	for id in _foes.keys():
		var f: Dictionary = _foes[id]
		if float(f["first_shot"]) >= 0.0:
			engaged += 1
			lat.append(float(f["first_shot"]) - float(f["first_ping"]))
		if f["down"]:
			down += 1
		dmg += float(f["dmg_by_us"])
		foes.append({"kind": f["kind"], "first_ping_s": snappedf(float(f["first_ping"]) - _t0, 0.1),
			"ping_to_shot_s": snappedf(float(f["first_shot"]) - float(f["first_ping"]), 0.1) if float(f["first_shot"]) >= 0.0 else null,
			"down": f["down"], "dmg_by_us": snappedf(float(f["dmg_by_us"]), 0.1)})
	lat.sort()
	var dur: float = maxf(0.1, _now - _t0)
	var rounds := 0
	var pinned := 0.0
	var ours_down := 0
	var taken := 0.0
	var men := []
	for id in _men.keys():
		var r: Dictionary = _men[id]
		rounds += int(r["rounds"])
		pinned += float(r["pinned_s"])
		taken += float(r["dmg_taken"])
		if r["down"]:
			ours_down += 1
		men.append({"name": r["name"], "weapon": r["weapon"], "rounds": r["rounds"], "shots": r["shots"],
			"ambush_shots": r["ambush_shots"], "dmg_taken": snappedf(float(r["dmg_taken"]), 0.1),
			"pinned_s": snappedf(float(r["pinned_s"]), 0.1), "down": r["down"]})
	var med = null
	var mean = null
	if not lat.is_empty():
		med = snappedf(float(lat[lat.size() / 2]), 0.01)
		var sum := 0.0
		for x in lat:
			sum += float(x)
		mean = snappedf(sum / lat.size(), 0.01)
	return {"reason": reason, "summary": {
		"duration_s": snappedf(dur, 0.1), "men": _men.size(),
		"enemies_seen": _foes.size(), "enemies_engaged": engaged, "enemies_down": down, "ours_down": ours_down,
		"ping_to_shot_median_s": med, "ping_to_shot_mean_s": mean, "ambush_shots": _ambush,
		"rounds": rounds, "dmg_taken": snappedf(taken, 0.1), "dmg_on_targets": snappedf(dmg, 0.1),
		"pinned_share": snappedf(pinned / (dur * maxf(1.0, float(_men.size()))), 0.01),
		"switches": fc.switches - int(_base["switches"]), "retargets": fc.retargets - int(_base["retargets"]),
		"flank_alerts": fc.alerts - int(_base["alerts"]),
		"friendlies_refused": link.friendly_purged - int(_base.get("friendly_purged", 0)),
		"wall_shots": wall.shots - int(_base["wall_shots"]), "wall_hits": wall.hits - int(_base["wall_hits"])},
		"tactics": _tac_delta(),
		"systems": _x_delta(),
		"grenadier_rounds": _gl_rounds(),
		"men": men, "enemies": foes}


func _x_delta() -> Dictionary:
	var out := {}
	for k in extras:
		var d := {}
		var base: Dictionary = _base_x.get(k, {})
		for s in extras[k].stats.keys():
			d[s] = int(extras[k].stats[s]) - int(base.get(s, 0))
		out[k] = d
	return out


# Every launcher round fired in this engagement: mode, range, burst point and
# what it did to each man within suppress range (lib/grenadier.gd).
func _gl_rounds() -> Array:
	var gl = extras.get("grenadier")
	if gl == null:
		return []
	var out := []
	for r in gl.rounds_log:
		if float(r["t"]) >= _t0 - 0.01:
			out.append(r)
	return out


func _tac_delta() -> Dictionary:
	var out := {}
	if tac == null:
		return out
	for k in tac.stats.keys():
		out[k] = int(tac.stats[k]) - int(_base_tac.get(k, 0))
	return out


func _target(m):
	var br = m.get_node_or_null("Brain")
	if br == null:
		return null
	var t = br.get("_target")
	if typeof(t) == TYPE_OBJECT and t != null and is_instance_valid(t):
		return t
	return null


func _down(o) -> bool:
	var d = o.get("dead")
	var dn = o.get("downed")
	return (typeof(d) == TYPE_BOOL and d) or (typeof(dn) == TYPE_BOOL and dn)


func _kind(e) -> int:
	var c = e.get("cls")
	if c == null or typeof(c) != TYPE_OBJECT:
		return -1
	var k = c.get("kind")
	return int(k) if typeof(k) == TYPE_INT else -1


func _f(v) -> float:
	if typeof(v) == TYPE_FLOAT:
		return v
	if typeof(v) == TYPE_INT:
		return float(v)
	return 0.0
