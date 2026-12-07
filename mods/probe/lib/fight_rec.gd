extends RefCounted
# Whole-fight recorder (probe, Page Down): one squad of ours and every enemy
# within RADIUS of it, sampled every STEP seconds for SECONDS.
#
# Unlike the one-man behaviour recorder (End), this samples the SAME fixed
# fields for every man, so fights can be replayed and measured:
#   position, facing, velocity, health, ammo, spare mags, suppression,
#   stance (posture, crouch), aiming, reloading, concealed, downed/dead,
#   who his brain is targeting and whether he can see him, brain state,
#   and the squad's tactic/plan/bounding/fire team.
# Plus events: shots (fired_ms / ammo), hits (hp drops), down/dead, target
# switches, and men entering or leaving the recording radius.
#
# Squad choice: the selected men's squad, else the first squad with Future
# Infantry men (meta fs_member), else the first player squad.
# Output: <probe>/out/fight_<time>/fight.json (+ enemy_fields.json: every
# scalar on one enemy soldier and brain, to confirm what enemies expose).

const SECONDS := 60.0
const STEP := 0.2
const RADIUS := 120.0

var api = null
var R = null
var active := false
var dir := ""

var _squad = null
var _team := 0
var _t := 0.0
var _acc := 0.0
var _men: Dictionary = {}      # id -> body (everyone ever recorded)
var _info: Dictionary = {}     # id -> static info
var _last: Dictionary = {}     # id -> last sample (for events)
var _samples := []
var _events := []
var _enemy_dumped := false


func seconds() -> float:
	return SECONDS


func start(a, reflect, out_dir: String) -> String:
	api = a
	R = reflect
	dir = out_dir
	_squad = _pick_squad()
	if _squad == null:
		return "No squad to record: select one of your squads"
	_team = int(_squad.get("team")) if typeof(_squad.get("team")) == TYPE_INT else api.get_player_team()
	_t = 0.0
	_acc = STEP
	_men.clear()
	_info.clear()
	_last.clear()
	_samples = []
	_events = []
	_enemy_dumped = false
	active = true
	return ""


func tick(delta: float) -> bool:
	if not active:
		return false
	_t += delta
	_acc += delta
	if _acc < STEP:
		return true
	_acc = 0.0
	if _squad == null or not is_instance_valid(_squad):
		finish("squad gone")
		return false
	_sample()
	if _t >= SECONDS:
		finish("done")
		return false
	return true


func finish(reason: String) -> Dictionary:
	active = false
	var summary := _summary()
	var data := {"reason": reason, "seconds": snappedf(_t, 0.01), "step": STEP, "radius": RADIUS,
		"squad": {"name": str(_squad.name) if _squad != null and is_instance_valid(_squad) else "",
			"team": _team, "callsign": _squad.get("callsign") if _squad != null and is_instance_valid(_squad) else null},
		"men": _info, "summary": summary, "events": _events, "samples": _samples}
	_save("fight.json", data)
	return summary


# ---------------------------------------------------------------------------

func _pick_squad():
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd != null:
		var sel = cmd.get("selected_men")
		if typeof(sel) == TYPE_ARRAY:
			for m in sel:
				var br = _brain_of(m)
				if br != null and typeof(br.get("squad")) == TYPE_OBJECT and br.get("squad") != null:
					return br.get("squad")
	var team: int = api.get_player_team()
	var first = null
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or _team_of(s) != team:
			continue
		var br = s.get_node_or_null("Brain")
		if br == null or typeof(br.get("squad")) != TYPE_OBJECT or br.get("squad") == null:
			continue
		if s.has_meta("fs_member"):
			return br.get("squad")
		if first == null:
			first = br.get("squad")
	return first


func _sample() -> void:
	var ours := []
	var list = _squad.get("members")
	if typeof(list) == TYPE_ARRAY:
		for br in list:
			var b = _body_of(br)
			if b != null:
				ours.append(b)
	if ours.is_empty():
		return
	var c := Vector3.ZERO
	for b in ours:
		c += b.global_position
	c /= float(ours.size())
	var now_ids := {}
	var frame := {"t": snappedf(_t, 0.01), "men": {}}
	for b in ours:
		now_ids[b.get_instance_id()] = true
		frame["men"][str(b.get_instance_id())] = _state(b, "ours")
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s):
			continue
		var tm := _team_of(s)
		if tm == _team or tm < 0:
			continue
		if s.global_position.distance_to(c) > RADIUS:
			continue
		now_ids[s.get_instance_id()] = true
		frame["men"][str(s.get_instance_id())] = _state(s, "enemy")
		if not _enemy_dumped:
			_enemy_dumped = true
			var br = s.get_node_or_null("Brain")
			_save("enemy_fields.json", {"soldier": R.scalars(s), "brain": R.scalars(br) if br != null else {}})
	for id in _last.keys():
		if not now_ids.has(id):
			_events.append({"t": frame["t"], "id": id, "ev": "left"})
			_last.erase(id)
	frame["squad"] = _squad_state()
	_samples.append(frame)


func _state(b, side: String) -> Dictionary:
	var id: int = b.get_instance_id()
	if not _info.has(str(id)):
		_men[id] = b
		var rec = b.get("record")
		var nm := str(b.name)
		if typeof(rec) == TYPE_OBJECT and rec != null:
			nm = "%s %s" % [str(rec.get("first")), str(rec.get("last"))]
		var c = b.get("cls")
		_info[str(id)] = {"side": side, "node": str(b.name), "name": nm, "team": _team_of(b),
			"kind": int(c.get("kind")) if c != null else -1,
			"fs": b.has_meta("fs_member"), "fs_index": b.get_meta("fs_index", -1),
			"weapon": str(b.get_meta("fs_weapon", "")),
			"cls": _cls(c)}
	var p: Vector3 = b.global_position
	var fwd: Vector3 = -b.global_transform.basis.z
	var vel: Vector3 = b.velocity if b is CharacterBody3D else Vector3.ZERO
	var br = b.get_node_or_null("Brain")
	var tgt = br.get("_target") if br != null else null
	var tid := 0
	if typeof(tgt) == TYPE_OBJECT and tgt != null and is_instance_valid(tgt):
		tid = tgt.get_instance_id()
	var sees = br.target_visible() if br != null and br.has_method("target_visible") and tid != 0 else false
	var team_i := -1
	var sq = br.get("squad") if br != null else null
	if typeof(sq) == TYPE_OBJECT and sq != null and sq.has_method("team_index"):
		var ti = sq.team_index(br)
		team_i = int(ti) if typeof(ti) == TYPE_INT else -1
	var st := {
		"p": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)],
		"yaw": snappedf(atan2(fwd.x, fwd.z), 0.01),
		"v": snappedf(Vector2(vel.x, vel.z).length(), 0.01),
		"hp": _n(b.get("hp")), "ammo": _n(b.get("ammo")), "mags": _n(b.get("spare_mags")),
		"sup": _n(b.get("suppression")), "posture": _n(b.get("posture")), "crouch": _n(b.get("crouch_amount")),
		"aim": _b(b.get("aiming")), "rel": _b(b.get("reloading")), "hid": _b(b.get("concealed")),
		"down": _b(b.get("downed")), "dead": _b(b.get("dead")),
		"fired_ms": _n(b.get("fired_ms")),
		"tgt": tid, "sees": typeof(sees) == TYPE_BOOL and sees,
		"state": _n(br.get("state")) if br != null else null,
		"why": str(br.get("_why")) if br != null else "",
		"pinned": _b(br.get("_pinned")) if br != null else false,
		"team_i": team_i,
	}
	_events_for(id, st)
	_last[id] = st
	return st


func _events_for(id: int, st: Dictionary) -> void:
	var t: float = snappedf(_t, 0.01)
	var prev = _last.get(id)
	if prev == null:
		_events.append({"t": t, "id": id, "ev": "joined"})
		return
	if st["fired_ms"] != prev["fired_ms"] or (typeof(st["ammo"]) == TYPE_INT and typeof(prev["ammo"]) == TYPE_INT and int(st["ammo"]) < int(prev["ammo"])):
		var used := 0
		if typeof(st["ammo"]) == TYPE_INT and typeof(prev["ammo"]) == TYPE_INT and int(st["ammo"]) < int(prev["ammo"]):
			used = int(prev["ammo"]) - int(st["ammo"])
		_events.append({"t": t, "id": id, "ev": "shot", "rounds": used, "tgt": st["tgt"], "sees": st["sees"]})
	if typeof(st["hp"]) == TYPE_FLOAT and typeof(prev["hp"]) == TYPE_FLOAT and float(st["hp"]) < float(prev["hp"]) - 0.01:
		_events.append({"t": t, "id": id, "ev": "hit", "dmg": snappedf(float(prev["hp"]) - float(st["hp"]), 0.1), "hp": st["hp"]})
	if st["down"] and not prev["down"]:
		_events.append({"t": t, "id": id, "ev": "downed"})
	if st["dead"] and not prev["dead"]:
		_events.append({"t": t, "id": id, "ev": "dead"})
	if st["tgt"] != prev["tgt"]:
		_events.append({"t": t, "id": id, "ev": "target", "from": prev["tgt"], "to": st["tgt"], "sees": st["sees"]})
	if st["rel"] and not prev["rel"]:
		_events.append({"t": t, "id": id, "ev": "reload"})


func _squad_state() -> Dictionary:
	var out := {}
	for k in ["tactic", "plan", "bounding", "flank_side", "flank_stage", "enemy_pinned", "team_count", "formation", "standing", "_pin_n", "_pin_live", "contact_last", "return_fire_t", "area_fire_t", "fight_xp"]:
		out[k] = R.v(_squad.get(k), 1)
	var known = _squad.get("known")
	out["known_n"] = known.size() if typeof(known) == TYPE_DICTIONARY else -1
	return out


func _summary() -> Dictionary:
	var per := {}
	for ev in _events:
		var id := str(ev["id"])
		if not per.has(id):
			per[id] = {"shots": 0, "rounds": 0, "blind_shots": 0, "hits_taken": 0, "dmg_taken": 0.0, "switches": 0, "downed": false, "dead": false}
		var p: Dictionary = per[id]
		match str(ev["ev"]):
			"shot":
				p["shots"] += 1
				p["rounds"] += int(ev["rounds"])
				if not ev["sees"]:
					p["blind_shots"] += 1
			"hit":
				p["hits_taken"] += 1
				p["dmg_taken"] = snappedf(float(p["dmg_taken"]) + float(ev["dmg"]), 0.1)
			"target":
				p["switches"] += 1
			"downed":
				p["downed"] = true
			"dead":
				p["dead"] = true
	var sides := {"ours": {"men": 0, "shots": 0, "rounds": 0, "hits_taken": 0, "down": 0}, "enemy": {"men": 0, "shots": 0, "rounds": 0, "hits_taken": 0, "down": 0}}
	for id in _info.keys():
		var s: Dictionary = sides[_info[id]["side"]]
		s["men"] += 1
		if per.has(id):
			s["shots"] += per[id]["shots"]
			s["rounds"] += per[id]["rounds"]
			s["hits_taken"] += per[id]["hits_taken"]
			if per[id]["downed"] or per[id]["dead"]:
				s["down"] += 1
	return {"sides": sides, "per_man": per}


func _cls(c) -> Dictionary:
	if c == null or typeof(c) != TYPE_OBJECT:
		return {}
	var out := {}
	for k in ["damage", "fire_interval", "burst_lo", "burst_hi", "mag_size", "spread", "recoil", "settle_time", "ideal_range", "sight_range", "suppression_weight", "muzzle_energy", "rockets", "move_scale"]:
		out[k] = R.v(c.get(k), 0)
	return out


func _save(rel: String, data) -> void:
	var path := dir.path_join(rel)
	DirAccess.make_dir_recursive_absolute(dir)
	var fa := FileAccess.open(path, FileAccess.WRITE)
	if fa == null:
		api.log_warn("probe: cannot write " + path)
		return
	fa.store_string(JSON.stringify(data, "\t"))
	fa.close()


func _n(v):
	if typeof(v) == TYPE_FLOAT:
		return snappedf(v, 0.01)
	if typeof(v) == TYPE_INT:
		return v
	return null


func _b(v) -> bool:
	return typeof(v) == TYPE_BOOL and v


func _team_of(o) -> int:
	var t = o.get("team")
	return int(t) if typeof(t) == TYPE_INT else -99


func _brain_of(m):
	if m == null or typeof(m) != TYPE_OBJECT or not is_instance_valid(m):
		return null
	if m is CharacterBody3D:
		return m.get_node_or_null("Brain")
	return m


func _body_of(m):
	if m == null or typeof(m) != TYPE_OBJECT or not is_instance_valid(m):
		return null
	if m is CharacterBody3D:
		return m
	var b = m.get("body")
	if typeof(b) == TYPE_OBJECT and b != null and is_instance_valid(b):
		return b
	return null
