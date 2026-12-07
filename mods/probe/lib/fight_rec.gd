extends RefCounted
# Whole-fight recorder (probe). Starts by itself on the first datalink
# contact (setting "Auto-record Future Infantry fights", on by default) or
# with Page Down, and records:
#   ours    every Future Infantry man on the map (meta fs_member), wherever
#           he is, including the wounded
#   enemies every enemy the Future Infantry datalink has seen in the last
#           DL_KEEP_MS (meta fs_dl_ms, set by future_soldier/lib/datalink.gd),
#           and any enemy already recorded while he stays within RADIUS
# If there are no Future Infantry men (manual start only) it falls back to
# the selected squad (else the first player squad) and every enemy within
# RADIUS of it, as before.
#
# Every STEP seconds, the same fields for every man:
#   position, facing, velocity, health, ammo, spare mags, suppression,
#   stance (posture, crouch, lying prone), aiming, reloading, concealed,
#   downed/dead, his brain's target and whether he sees it, brain state and
#   reason, pinned, fire team, the game's prone reason, fire-first mode,
#   his cover point, and for Future Infantry the mod's own tactic tag
#   (meta fs_tac) and how many known enemies have a clear shot at him
#   (meta fs_exp). Enemies also get their datalink age.
# Events: shots, hits, down/dead, target switches, reloads, joined/left,
# tactic changes. Each Future Infantry squad's tactic/plan is sampled too.
#
# Added for the suppressor, drone and datalink work:
#   enemy hearing  per enemy: _heard_at / _heard_dir, far_at / far_dir /
#                  far_try, ears, and how many Future Infantry men are in his
#                  contacts (kn), seen (kv) or from radio (kr). "heard" and
#                  "far" events when those change, with the bearing error to
#                  each Future Infantry man who fired in the last second.
#   clocks         every frame (clk): ticks and the game's clock fields, to
#                  tell which clock the brain's timestamps use
#   drones         every second: every drone (game.drones + scout drones):
#                  team, state, flying, battery, jammed, how much it sees, its
#                  operator; drone_seen / drone_state events
#   vehicles       every second: team, kind, hp, dead, helicopter, position,
#                  and when each side last spotted it (seen_t)
#   grenades       every frame: live grenades (game.grenades) and positions
#   blast events   a grenade leaving game.grenades: everyone within BLAST_R
#                  (distance, clear line from the blast, lying, damage taken,
#                  downed, dead) and vehicles in range (hp before/after),
#                  read BLAST_WAIT later
#   veh_hit events every vehicle hp drop, with the nearest recent blast
#   (function reference: docs/game-hooks-blasts-vehicles-drones.md)
#   objects.json   all fields of the first drone, vehicle and grenade seen
#
# An automatic recording ends after QUIET_S with no live datalink ping, or
# after MAX_S (a new one starts at once if the fight is still on). A manual
# one ends on Page Down, after MAX_S, or when quiet.
# Output: <probe>/out/fight_<time>/fight.json (+ enemy_fields.json).

const STEP := 0.2
const RADIUS := 150.0
const MAX_S := 300.0
const QUIET_S := 20.0
const LIVE_MS := 1500
const DL_KEEP_MS := 20000
const SAVE_S := 30.0

var api = null
var R = null
var active := false
var auto := false
var dir := ""

var _fs_mode := true
var _squad = null              # fallback mode only
var _team := 0
var _t := 0.0
var _acc := 0.0
var _quiet := 0.0
var _men: Dictionary = {}      # id -> body (everyone ever recorded)
var _info: Dictionary = {}     # id -> static info
var _last: Dictionary = {}     # id -> last sample (for events)
var _samples := []
var _events := []
var _enemy_dumped := false
var _save_t := 0.0
var _frame_n := 0
var _drone_last: Dictionary = {}  # drone id -> last state
var _objs: Dictionary = {}        # "drone"/"vehicle"/"grenade" -> fields of the first one
var _nades_prev: Dictionary = {}  # grenade id -> [last pos, team]
var _blasts: Array = []           # pending blast watches: {"at", "t", "team", "men", "vehs"}
var _veh_hp: Dictionary = {}      # vehicle id -> last hp
const BLAST_R := 20.0             # look this far around a grenade blast
const BLAST_WAIT := 0.6           # then read the damage this long after
const CLOCK_KEYS := ["sim_time", "clock", "now", "match_time", "time", "elapsed", "_now", "game_time"]


func seconds() -> float:
	return MAX_S


# Is there contact worth recording? (a live datalink ping and at least one
# Future Infantry man)
static func contact(a) -> bool:
	var now := Time.get_ticks_msec()
	var fs := false
	var live := false
	for s in a.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s):
			continue
		if s.has_meta("fs_member"):
			fs = true
		elif s.has_meta("fs_dl_ms") and now - int(s.get_meta("fs_dl_ms")) <= LIVE_MS:
			live = true
		if fs and live:
			return true
	return false


func start(a, reflect, out_dir: String, is_auto: bool) -> String:
	api = a
	R = reflect
	dir = out_dir
	auto = is_auto
	_team = api.get_player_team()
	_fs_mode = _fs_men().size() > 0
	_squad = null
	if not _fs_mode:
		if auto:
			return "No Future Infantry on the map"
		_squad = _pick_squad()
		if _squad == null:
			return "No squad to record: select one of your squads"
		if typeof(_squad.get("team")) == TYPE_INT:
			_team = int(_squad.get("team"))
	_t = 0.0
	_acc = STEP
	_quiet = 0.0
	_men.clear()
	_info.clear()
	_last.clear()
	_samples = []
	_events = []
	_enemy_dumped = false
	_save_t = 0.0
	_frame_n = 0
	_drone_last.clear()
	_objs.clear()
	_nades_prev.clear()
	_blasts.clear()
	_veh_hp.clear()
	active = true
	return ""


# Returns false when the recording has ended (and was saved).
func tick(delta: float) -> bool:
	if not active:
		return false
	_t += delta
	_acc += delta
	if _acc < STEP:
		return true
	var dt := _acc
	_acc = 0.0
	if not _fs_mode and (_squad == null or not is_instance_valid(_squad)):
		finish("squad gone")
		return false
	var live := _sample()
	_save_t += dt
	if _save_t >= SAVE_S:
		_save_t = 0.0
		_save_all("in progress")
		if not _objs.is_empty():
			_save("objects.json", _objs)
	_quiet = 0.0 if live > 0 else _quiet + dt
	if _t >= MAX_S:
		finish("max length")
		return false
	if _quiet >= QUIET_S and (_fs_mode or auto):
		finish("quiet")
		return false
	return true


func finish(reason: String) -> Dictionary:
	active = false
	return _save_all(reason)


# Written every SAVE_S during the recording too, so quitting loses nothing.
func _save_all(reason: String) -> Dictionary:
	var summary := _summary()
	var data := {"reason": reason, "auto": auto, "mode": "future_infantry" if _fs_mode else "squad",
		"seconds": snappedf(_t, 0.01), "step": STEP, "radius": RADIUS,
		"squad": {"name": str(_squad.name), "team": _team, "callsign": _squad.get("callsign")} if _squad != null and is_instance_valid(_squad) else {"team": _team},
		"men": _info, "summary": summary, "events": _events, "samples": _samples}
	_save("fight.json", data)
	return summary


# ---------------------------------------------------------------------------

func _fs_men() -> Array:
	var out := []
	for s in api.get_soldiers():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and s.has_meta("fs_member") and not _b(s.get("retired")):
			out.append(s)
	return out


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
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or _team_of(s) != team:
			continue
		var br = s.get_node_or_null("Brain")
		if br != null and typeof(br.get("squad")) == TYPE_OBJECT and br.get("squad") != null:
			return br.get("squad")
	return null


# Samples everyone; returns how many enemies are live on the datalink.
func _sample() -> int:
	var ours := []
	if _fs_mode:
		ours = _fs_men()
	else:
		var list = _squad.get("members")
		if typeof(list) == TYPE_ARRAY:
			for br in list:
				var b = _body_of(br)
				if b != null:
					ours.append(b)
	var frame := {"t": snappedf(_t, 0.01), "men": {}}
	_frame_n += 1
	_world(frame, _frame_n % 5 == 1)
	var now_ids := {}
	var squads := {}
	for b in ours:
		now_ids[b.get_instance_id()] = true
		frame["men"][str(b.get_instance_id())] = _state(b, "ours")
		var br = b.get_node_or_null("Brain")
		var sq = br.get("squad") if br != null else null
		if typeof(sq) == TYPE_OBJECT and sq != null and is_instance_valid(sq):
			squads[str(sq.get("callsign"))] = sq
	var now_ms := Time.get_ticks_msec()
	var live := 0
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s):
			continue
		var tm := _team_of(s)
		if tm == _team or tm < 0:
			continue
		var dl_ms := int(s.get_meta("fs_dl_ms", -100000000))
		var on_link := now_ms - dl_ms <= DL_KEEP_MS
		if now_ms - dl_ms <= LIVE_MS and not _b(s.get("dead")) and not _b(s.get("downed")):
			live += 1
		var want := on_link if _fs_mode else false
		if not want and (_info.has(str(s.get_instance_id())) or not _fs_mode):
			want = _near(s, ours)
		if not want:
			continue
		now_ids[s.get_instance_id()] = true
		var st := _state(s, "enemy")
		st["dl"] = snappedf(float(now_ms - dl_ms) / 1000.0, 0.1) if dl_ms > 0 else null
		frame["men"][str(s.get_instance_id())] = st
		if not _enemy_dumped:
			_enemy_dumped = true
			var ebr = s.get_node_or_null("Brain")
			_save("enemy_fields.json", {"soldier": R.scalars(s), "brain": R.scalars(ebr) if ebr != null else {}})
	for id in _last.keys():
		if not now_ids.has(id):
			_events.append({"t": frame["t"], "id": id, "ev": "left"})
			_last.erase(id)
	if _fs_mode:
		var sqs := {}
		for k in squads.keys():
			sqs[k] = _squad_state(squads[k])
		frame["squads"] = sqs
	else:
		frame["squad"] = _squad_state(_squad)
	_samples.append(frame)
	return live


func _near(s, ours: Array) -> bool:
	var p: Vector3 = s.global_position
	for b in ours:
		if b.global_position.distance_to(p) <= RADIUS:
			return true
	return false


func _state(b, side: String) -> Dictionary:
	var id: int = b.get_instance_id()
	if not _info.has(str(id)):
		_men[id] = b
		var rec = b.get("record")
		var nm := str(b.name)
		if b.has_meta("fs_name"):
			var fnm = b.get_meta("fs_name")
			if typeof(fnm) == TYPE_ARRAY and fnm.size() >= 2:
				nm = "%s %s" % [fnm[0], fnm[1]]
		elif typeof(rec) == TYPE_OBJECT and rec != null:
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
	var lying := false
	var pr = b.get("prone")
	if typeof(pr) == TYPE_OBJECT and pr != null and pr.has_method("lying"):
		lying = _b(pr.lying())
	var pwhy := 0
	var pai = br.get("prone_ai") if br != null else null
	if typeof(pai) == TYPE_OBJECT and pai != null:
		var w = pai.get("why")
		pwhy = int(w) if typeof(w) == TYPE_INT else 0
	var ff := false
	if br != null and br.has_method("_fire_first_live"):
		ff = _b(br._fire_first_live())
	var cov = null
	var cp = br.get("cover") if br != null else null
	if typeof(cp) == TYPE_OBJECT and cp != null and is_instance_valid(cp):
		var cpp = cp.get("position")
		if typeof(cpp) == TYPE_VECTOR3:
			cov = [snappedf(cpp.x, 0.1), snappedf(cpp.z, 0.1)]
	var st := {
		"p": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)],
		"yaw": snappedf(atan2(fwd.x, fwd.z), 0.01),
		"v": snappedf(Vector2(vel.x, vel.z).length(), 0.01),
		"hp": _n(b.get("hp")), "ammo": _n(b.get("ammo")), "mags": _n(b.get("spare_mags")),
		"sup": _n(b.get("suppression")), "posture": _n(b.get("posture")), "crouch": _n(b.get("crouch_amount")),
		"lying": lying, "pwhy": pwhy, "ff": ff, "cov": cov,
		"aim": _b(b.get("aiming")), "rel": _b(b.get("reloading")), "hid": _b(b.get("concealed")),
		"down": _b(b.get("downed")), "dead": _b(b.get("dead")),
		"fired_ms": _n(b.get("fired_ms")),
		"tgt": tid, "sees": typeof(sees) == TYPE_BOOL and sees,
		"state": _n(br.get("state")) if br != null else null,
		"why": str(br.get("_why")) if br != null else "",
		"pinned": _b(br.get("_pinned")) if br != null else false,
		"team_i": team_i,
	}
	if side == "ours":
		st["tac"] = str(b.get_meta("fs_tac", ""))
		st["exp"] = int(b.get_meta("fs_exp", 0))
		st["desp"] = _n(b.get("surrender"))
		st["role"] = str(b.get_meta("fs_role", ""))
		st["post"] = b.has_meta("fs_post")
		var dop = b.get("drone_op")
		st["drone"] = str(dop.get_instance_id()) if typeof(dop) == TYPE_OBJECT and dop != null and is_instance_valid(dop) else null
	elif br != null:
		st["ha"] = _n(br.get("_heard_at"))
		st["hd"] = _v2(br.get("_heard_dir"))
		st["fa"] = _n(br.get("far_at"))
		st["fd"] = _v2(br.get("far_dir"))
		st["ft"] = _n(br.get("far_try"))
		st["ears"] = _n(br.get("ears"))
		var kn := 0
		var kv := 0
		var kr := 0
		var cs = br.get("contacts")
		if typeof(cs) == TYPE_DICTIONARY:
			for ck in cs:
				var c = cs[ck]
				var ce = c.get("enemy") if typeof(c) == TYPE_OBJECT and c != null else null
				if typeof(ce) == TYPE_OBJECT and ce != null and is_instance_valid(ce) and ce.has_meta("fs_member"):
					kn += 1
					if _b(c.get("visible")):
						kv += 1
					if _b(c.get("from_radio")):
						kr += 1
		st["kn"] = kn
		st["kv"] = kv
		st["kr"] = kr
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
		_events.append({"t": t, "id": id, "ev": "shot", "rounds": used, "tgt": st["tgt"], "sees": st["sees"], "tac": st.get("tac", "")})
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
	if st.has("ha") and st["ha"] != prev.get("ha"):
		_events.append(_hear_ev(t, id, "heard", st.get("hd"), st.get("ha")))
	if st.has("fa") and st["fa"] != prev.get("fa"):
		_events.append(_hear_ev(t, id, "far", st.get("fd"), st.get("fa")))
	if st.get("tac", "") != prev.get("tac", ""):
		_events.append({"t": t, "id": id, "ev": "tac", "from": prev.get("tac", ""), "to": st.get("tac", "")})


# A hearing event: the recorded bearing, and how far off it is from each
# Future Infantry man who fired in the last second (smallest error first).
func _hear_ev(t: float, id: int, kind: String, d, at = null) -> Dictionary:
	var ev := {"t": t, "id": id, "ev": kind, "dir": d}
	var me = _men.get(id)
	if me == null or not is_instance_valid(me) or typeof(d) != TYPE_ARRAY:
		return ev
	var dv := Vector2(float(d[0]), float(d[1]))
	# fired_ms and _heard_at / far_at run on the game's clock (about
	# sim_time + 150 s), not ticks: match shooters against the event's own time.
	var now_ms := Time.get_ticks_msec() + int(Engine.get_meta("fs_gclock_off", 0))
	if typeof(at) == TYPE_FLOAT or typeof(at) == TYPE_INT:
		now_ms = int(float(at) * 1000.0)
	var best := []
	for oid in _men:
		var o = _men[oid]
		if not is_instance_valid(o) or not o.has_meta("fs_member"):
			continue
		var ms = o.get("fired_ms")
		if typeof(ms) != TYPE_INT or now_ms - int(ms) > 1000 or now_ms - int(ms) < -150:
			continue
		var to: Vector3 = o.global_position - me.global_position
		var tv := Vector2(to.x, to.z)
		var err := 999.0
		if dv.length() > 0.001 and tv.length() > 0.01:
			err = rad_to_deg(absf(dv.angle_to(tv)))
		best.append([snappedf(err, 0.1), snappedf(tv.length(), 0.1), str(oid), now_ms - int(ms)])
	best.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	ev["shooters"] = best.slice(0, 3)   # [bearing error deg (999 = no bearing), distance m, id, ms since he fired]
	return ev


# Clocks and grenades every frame; drones and vehicles every second.
func _world(frame: Dictionary, slow: bool) -> void:
	var g = api.get_game()
	if g == null:
		return
	var clk := {"ticks": snappedf(float(Time.get_ticks_msec()) / 1000.0, 0.001)}
	for k in CLOCK_KEYS:
		var v = g.get(k)
		if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
			clk[k] = _n(v)
	frame["clk"] = clk
	var gl = g.get("grenades")
	var now_nades := {}
	if typeof(gl) == TYPE_ARRAY and not gl.is_empty():
		var nades := []
		for n in gl:
			if typeof(n) == TYPE_OBJECT and n != null and is_instance_valid(n) and n is Node3D:
				var nid := str(n.get_instance_id())
				nades.append([nid, _p3(n.global_position), _n(n.get("team")), _b(n.get("smoke"))])
				now_nades[nid] = [n.global_position, _n(n.get("team")), _b(n.get("smoke"))]
				_obj("grenade", n)
		frame["nades"] = nades
	for nid in _nades_prev:
		if not now_nades.has(nid):
			_blast_start(g, nid, _nades_prev[nid])
	_nades_prev = now_nades
	_blast_finish(frame)
	if not slow:
		return
	var drones := {}
	var all := []
	var dl = g.get("drones")
	if typeof(dl) == TYPE_ARRAY:
		all.append_array(dl)
	all.append_array(api.find_nodes_by_script("scout_drone"))
	all.append_array(api.find_nodes_by_script("at_drone_body"))   # Future Infantry AT drones
	for d in all:
		if typeof(d) != TYPE_OBJECT or d == null or not is_instance_valid(d) or not (d is Node3D):
			continue
		var did := str(d.get_instance_id())
		if drones.has(did):
			continue
		var dsc = d.get_script()
		_obj("drone:" + (str(dsc.resource_path).get_file() if dsc != null else "?"), d)
		var op = d.get("operator")
		if typeof(op) == TYPE_OBJECT and op != null and is_instance_valid(op):
			var dop = op.get("drone_op")
			if typeof(dop) == TYPE_OBJECT and dop != null and is_instance_valid(dop):
				_obj("drone_op", dop)
				_objs["drone_op"]["owner_kind"] = _n(op.get("cls").get("kind")) if typeof(op.get("cls")) == TYPE_OBJECT else -1
		var sd = d.get("seen")
		var st := {"team": _n(d.get("team")), "p": _p3(d.global_position), "state": _n(d.get("state")),
			"fly": _b(d.call("flying")) if d.has_method("flying") else null,
			"batt": _n(d.get("battery")), "jam": _b(d.get("jammed")), "live": _b(d.get("live")),
			"seen": sd.size() if typeof(sd) == TYPE_DICTIONARY else null, "flights": _n(d.get("flights")),
			"op": str(op.get_instance_id()) if typeof(op) == TYPE_OBJECT and op != null and is_instance_valid(op) else null,
			"script": str(d.get_script().resource_path) if d.get_script() != null else "",
			"tgt": _id_of(d.get("_target") if d.get("_target") != null else d.get("target")), "ord": _id_of(d.get("ordered")),
			"res": str(d.get("result")) if d.get("result") != null else null}
		drones[did] = st
		var was = _drone_last.get(did)
		if was == null:
			_events.append({"t": frame["t"], "id": did, "ev": "drone_seen", "team": st["team"], "op": st["op"], "script": st["script"]})
		elif was["state"] != st["state"] or was["fly"] != st["fly"]:
			_events.append({"t": frame["t"], "id": did, "ev": "drone_state", "from": was["state"], "to": st["state"], "fly": st["fly"]})
		_drone_last[did] = st
	frame["drones"] = drones
	var vehs := {}
	var vl = g.get("vehicles")
	if typeof(vl) == TYPE_ARRAY:
		for v in vl:
			if typeof(v) != TYPE_OBJECT or v == null or not is_instance_valid(v) or not (v is Node3D):
				continue
			_obj("vehicle", v)
			var hv = v.get("heli")
			var vs := {"team": _n(v.get("team")), "kind": _n(v.get("kind")), "hp": _n(v.get("hp")), "dead": _b(v.get("dead")),
				"heli": typeof(hv) == TYPE_OBJECT and hv != null, "p": _p3(v.global_position)}
			if v.has_method("seen_t"):
				vs["seen_us"] = _n(v.seen_t(_team))
				vs["seen_them"] = _n(v.seen_t(1 if _team == 0 else 0))
			var vid := str(v.get_instance_id())
			vehs[vid] = vs
			var hp = v.get("hp")
			if typeof(hp) == TYPE_FLOAT:
				var was = _veh_hp.get(vid)
				if was != null and float(hp) < float(was) - 0.01:
					_events.append({"t": frame["t"], "id": vid, "ev": "veh_hit", "dmg": snappedf(float(was) - float(hp), 0.1),
						"hp": snappedf(float(hp), 0.1), "dead": _b(v.get("dead")), "kind": vs["kind"], "team": vs["team"], "heli": vs["heli"],
						"near_blast": _recent_blast(v.global_position)})
				_veh_hp[vid] = float(hp)
	frame["vehicles"] = vehs


# A grenade left game.grenades: note who was around it (distance, whether
# the blast point had a clear line to his chest, lying, hp), then BLAST_WAIT
# later write a blast event with what happened to each of them.
func _blast_start(g, nid: String, rec: Array) -> void:
	var at: Vector3 = rec[0]
	var space = g.get_world_3d().direct_space_state if g is Node3D else null
	var men := {}
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or not (s is Node3D):
			continue
		var d: float = s.global_position.distance_to(at)
		if d > BLAST_R:
			continue
		var chest: Vector3 = s.global_position + Vector3(0, 1.1, 0)
		var clear := true
		if space != null:
			var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.3, 0), chest, 9)
			clear = space.intersect_ray(q).is_empty()
		var lying := false
		var pr = s.get("prone")
		if typeof(pr) == TYPE_OBJECT and pr != null and pr.has_method("lying"):
			lying = _b(pr.lying())
		men[str(s.get_instance_id())] = {"team": _team_of(s), "d": snappedf(d, 0.1), "clear": clear, "lying": lying,
			"hp0": _n(s.get("hp")), "down0": _b(s.get("downed")), "s": s}
	var vehs := {}
	var vl = g.get("vehicles")
	if typeof(vl) == TYPE_ARRAY:
		for v in vl:
			if typeof(v) == TYPE_OBJECT and v != null and is_instance_valid(v) and v is Node3D and v.global_position.distance_to(at) <= BLAST_R:
				vehs[str(v.get_instance_id())] = {"d": snappedf(v.global_position.distance_to(at), 0.1), "hp0": _n(v.get("hp")), "v": v}
	_blasts.append({"id": nid, "at": at, "t": _t, "team": rec[1], "smoke": rec[2], "men": men, "vehs": vehs})


func _blast_finish(frame: Dictionary) -> void:
	var keep := []
	for bl in _blasts:
		if _t - float(bl["t"]) < BLAST_WAIT:
			keep.append(bl)
			continue
		var out := []
		for id in bl["men"]:
			var m: Dictionary = bl["men"][id]
			var s = m["s"]
			var hp1 = _n(s.get("hp")) if is_instance_valid(s) else 0.0
			var dmg := 0.0
			if typeof(m["hp0"]) == TYPE_FLOAT and typeof(hp1) == TYPE_FLOAT:
				dmg = snappedf(maxf(0.0, float(m["hp0"]) - float(hp1)), 0.1)
			out.append({"id": id, "team": m["team"], "d": m["d"], "clear": m["clear"], "lying": m["lying"], "dmg": dmg,
				"downed": is_instance_valid(s) and _b(s.get("downed")) and not m["down0"], "dead": not is_instance_valid(s) or _b(s.get("dead"))})
		out.sort_custom(func(a, b): return float(a["d"]) < float(b["d"]))
		var vout := []
		for vid in bl["vehs"]:
			var vr: Dictionary = bl["vehs"][vid]
			var v = vr["v"]
			var vh = _n(v.get("hp")) if is_instance_valid(v) else null
			vout.append({"id": vid, "d": vr["d"], "hp0": vr["hp0"], "hp1": vh})
		_events.append({"t": snappedf(float(bl["t"]), 0.01), "id": bl["id"], "ev": "blast", "at": _p3(bl["at"]), "team": bl["team"],
			"smoke": bl["smoke"], "men": out, "vehicles": vout})
	_blasts = keep


func _recent_blast(p: Vector3):
	for i in range(_events.size() - 1, maxi(-1, _events.size() - 200), -1):
		var e: Dictionary = _events[i]
		if str(e.get("ev")) == "blast" and _t - float(e["t"]) < 3.0:
			var a: Array = e["at"]
			var d := Vector3(float(a[0]), float(a[1]), float(a[2])).distance_to(p)
			if d < BLAST_R:
				return [snappedf(d, 0.1), e["id"]]
	return null


func _obj(kind: String, o) -> void:
	if _objs.has(kind):
		return
	_objs[kind] = {"script": str(o.get_script().resource_path) if o.get_script() != null else "", "class": o.get_class(), "fields": R.scalars(o)}
	# Drones and the drone operator's controller: their scripts load late (not
	# in scripts_boot), so keep the full method / property / constant list.
	if (kind.begins_with("drone") or kind == "drone_op") and o.get_script() != null:
		_objs[kind]["api"] = R.script_info(o.get_script())


func _p3(p: Vector3) -> Array:
	return [snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(p.z, 0.1)]


func _v2(v):
	if typeof(v) != TYPE_VECTOR3:
		return null
	return [snappedf(v.x, 0.001), snappedf(v.z, 0.001)]


func _squad_state(sq) -> Dictionary:
	var out := {}
	for k in ["tactic", "plan", "bounding", "flank_side", "flank_stage", "enemy_pinned", "team_count", "formation", "standing", "_pin_n", "_pin_live", "contact_last", "return_fire_t", "area_fire_t", "fight_xp", "cmd"]:
		out[k] = R.v(sq.get(k), 1)
	var known = sq.get("known")
	out["known_n"] = known.size() if typeof(known) == TYPE_DICTIONARY else -1
	var resc = sq.get("rescuer")
	out["rescuers"] = resc.size() if typeof(resc) == TYPE_DICTIONARY else -1
	# the game's assault play (the ASSAULT row: DEFAULT, AUTO, PINCER, ...)
	var a = sq.get("assault")
	if typeof(a) == TYPE_OBJECT and a != null and a.has_method("active"):
		out["play_on"] = bool(a.active())
		out["play"] = R.v(a.get("play"), 1)
		out["pick"] = R.v(a.get("pick"), 1)
		out["phase"] = R.v(a.get("phase"), 1)
		if a.has_method("play_name"):
			out["play_name"] = str(a.play_name())
		if a.has_method("phase_name"):
			out["phase_name"] = str(a.phase_name())
		if a.has_method("waiting"):
			out["waiting"] = str(a.waiting())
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
	fa.store_string(JSON.stringify(data))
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


func _id_of(o):
	return str(o.get_instance_id()) if typeof(o) == TYPE_OBJECT and o != null and is_instance_valid(o) else null
