extends RefCounted
# The squad datalink: one shared track picture for every Future Infantry man.
#
# A track is a PING: who, where he was, and WHEN he was last actually
# observed. Sources:
#   eyes  : line of sight from any FS man (360 deg, sight_m, world+roof rays),
#           checked round-robin over los_frames frames to stay cheap
#   uav   : a friendly flying drone (recon drone, Main.drones) with line of
#           sight down to the enemy: roofs and walls block it
#   squad : contacts the FS squads' own AI holds (squad.known), at the time
#           and place the game recorded, unless we fed that entry in
# A ping is LIVE while it is at most live_s old (1 s: covers a man ducking
# between peeks). Only live pings drive the skeleton overlay, x-ray, wall
# shots and flank tasks. Older pings show as a last-known-position marker
# until ttl_s, then drop. Live eyes/uav pings are fed back into every FS squad
# with squad.report_contact() so the AI fights on the shared picture.
#
# Vehicles (v0.12): enemy vehicles and helicopters get their own tracks
# (vtracks) from the same eyes and drones, out to veh_sight_m: a vehicle is
# big and loud. They last veh_ttl_s after the last sighting. A vehicle on
# vtracks is "spotted on Eagle Eye": the only thing the drone operator's
# strike drones may be launched at (lib/strike.gd).
#
# Spot reports (v0.13): the other friendly squads (the game's own riflemen,
# no Eagle Eye kit) only pass on PRESENCE: "enemy in that building / trench /
# bunker / outpost" (reports), and the BEARING of an enemy vehicle from where
# they are (vreports). No count, no position inside, no range. Enemies they
# see in the open are not passed on. FI tactics avoid the structure's sight
# lines and clear it before pushing past (lib/posture.gd); a report lapses
# after report_ttl_s or is cleared when FI men get inside / see into it and
# find nobody.
#
# Expiry by cover (v0.13): a stale track lasts ttl_s in the open, but
# hold_cover_ttl_s if he was last seen still and next to hard cover, and
# hold_struct_ttl_s inside a structure (he has nowhere else to go). A track
# last seen in a structure also reports that structure.
#
# Casualties: a tracked enemy who goes down (downed: wounded and writhing, or
# dead) leaves the track list at once, so nobody keeps shooting or tasking
# onto him, and becomes a faint casualty marker (box with an X) where he fell
# for casualty_s.

const MASK_LOS := 9   # soldier.gd BODY_MASK: LAYER_WORLD (1) | LAYER_ROOF (8)

var api = null
var B: Dictionary = {}

var tracks: Dictionary = {}   # enemy id -> {"body", "t", "src", "pos", "vel", "first", "by"}
# "by": who made the last sighting (the FS man with the line of sight, or the
# drone), null for squad contacts. The proof lines (main.gd, F8) draw from
# him to the enemy, so every live track shows its actual observer.
var casualties: Dictionary = {}   # enemy id -> {"body", "pos", "t"} (time he went down)
var vtracks: Dictionary = {}   # vehicle id -> {"body", "t", "src", "pos", "first", "heli"}
var drones_linked := 0
var now := 0.0
var team := -1
var friendly_purged := 0   # friendlies refused or removed from tracks / squad contact lists

var _rr := 0
var _drone_t := 0.0
var _drones: Array = []
var extra_uavs: Array = []    # [node, sight m]: the mod's own UAVs (lib/thunder.gd sets this)
var _uav_t := 0.0
var _squad_t := 0.0
var _feed_t := 0.0
var _fed: Dictionary = {}     # enemy id -> sim time we last reported it
var _vrr := 0
var _vehicles: Array = []     # hostile, not wrecked; refreshed every 0.5 s
var _veh_t := 0.0

var reports: Dictionary = {}   # key -> {"kind", "box": AABB, "c", "t", "first", "src", "men": {id: body}, "look", "fed_t"}
var vreports: Dictionary = {}  # vehicle id -> {"from", "dir", "t", "body"}
var report_stats := {"made": 0, "cleared": 0, "lapsed": 0, "vehicle": 0, "probe": ""}
var _rep_t := 0.0
var _cls: Dictionary = {}      # enemy id -> [time classified, key or ""]
var _bbox: Dictionary = {}     # structure key -> AABB (cached)


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance


func reset() -> void:
	tracks.clear()
	casualties.clear()
	vtracks.clear()
	reports.clear()
	vreports.clear()
	_cls.clear()
	_vrr = 0
	_fed.clear()
	_drones.clear()
	drones_linked = 0


func bodies() -> Array:
	var out := []
	for id in tracks.keys():
		out.append(tracks[id]["body"])
	return out


func live_s() -> float:
	return float(B.get("live_s", 1.0))


# Seconds since the enemy was last actually observed (INF if not tracked).
func age(e) -> float:
	if e == null or not is_instance_valid(e):
		return INF
	var tr = tracks.get(e.get_instance_id())
	return INF if tr == null else now - float(tr["t"])


func is_live(e) -> bool:
	return age(e) <= live_s()


# Enemies with a live ping.
func live_bodies() -> Array:
	var out := []
	var lim := live_s()
	for id in tracks.keys():
		var tr = tracks[id]
		if now - float(tr["t"]) <= lim:
			out.append(tr["body"])
	return out


# Every track for the proof view: [enemy, age s, seconds left before it
# drops, source, observer or null, last known position].
func proof() -> Array:
	var out := []
	for id in tracks.keys():
		var tr = tracks[id]
		if not is_instance_valid(tr["body"]):
			continue
		var ttl := ttl_of(tr)
		var a: float = now - float(tr["t"])
		var by = tr.get("by")
		if by != null and not is_instance_valid(by):
			by = null
		out.append([tr["body"], a, maxf(0.0, ttl - a), str(tr["src"]), by, tr["pos"]])
	return out


# Stale pings: [last known position, 0..1 how far towards expiry].
func ghosts() -> Array:
	var out := []
	var lim := live_s()
	for id in tracks.keys():
		var tr = tracks[id]
		var ttl := ttl_of(tr)
		var a: float = now - float(tr["t"])
		if a > lim:
			out.append([tr["pos"], clampf((a - lim) / maxf(0.1, ttl - lim), 0.0, 1.0)])
	return out


# Casualty markers: [body, where he fell, 0..1 how far towards fading out].
func casualty_marks() -> Array:
	var out := []
	var keep: float = float(B.get("casualty_s", 20.0))
	for id in casualties.keys():
		var c = casualties[id]
		out.append([c["body"], c["pos"], clampf((now - float(c["t"])) / keep, 0.0, 1.0)])
	return out


# How long this track lasts after its last sighting: by where he was last
# seen (hold: "open", "cover", "struct"; unset while live).
func ttl_of(tr: Dictionary) -> float:
	match str(tr.get("hold", "open")):
		"cover": return float(B.get("hold_cover_ttl_s", 20.0))
		"struct": return float(B.get("hold_struct_ttl_s", 45.0))
	return float(B.get("ttl_s", 6.0))


func count_src(src: String) -> int:
	var n := 0
	var lim := live_s()
	for id in tracks.keys():
		if tracks[id]["src"] == src and now - float(tracks[id]["t"]) <= lim:
			n += 1
	return n


func has_track(e) -> bool:
	return e != null and is_instance_valid(e) and tracks.has(e.get_instance_id())


func tick(delta: float, t_now: float, t_team: int, members: Array, fs_squads: Array, enemies: Array) -> void:
	now = t_now
	team = t_team
	if members.is_empty():
		reset()
		return
	var space = members[0].get_world_3d().direct_space_state
	_eyes(space, members, enemies, now)

	_drone_t -= delta
	if _drone_t <= 0.0:
		_drone_t = 2.0
		_drones = _find_drones(t_team)
	_uav_t -= delta
	if _uav_t <= 0.0:
		_uav_t = 0.2
		_uav(space, enemies, now)

	_squad_t -= delta
	if _squad_t <= 0.0:
		_squad_t = 0.25
		_from_squads(fs_squads, now)
		_purge_friendlies(fs_squads)

	_veh_t -= delta
	if _veh_t <= 0.0:
		_veh_t = 0.5
		_vehicles = _hostile_vehicles()
	_vehicle_eyes(space, members, now)
	_rep_t -= delta
	if _rep_t <= 0.0:
		_rep_t = 0.5
		if bool(B.get("reports", true)):
			_reports_tick(space, members, fs_squads, now, 0.5)
	_expire(now)
	_expire_vehicles(now)

	_feed_t -= delta
	if _feed_t <= 0.0:
		_feed_t = 0.5
		if bool(B.get("feed_squads", true)):
			_feed(fs_squads, members, now)


# ---------------------------------------------------------------------------

# One observation of enemy e by src at time t_obs, where he was seen.
func _mark(e, src: String, t_obs: float, pos: Vector3, by = null) -> void:
	if not hostile(e):
		friendly_purged += 1
		_note_friendly(e, src)
		return
	var id: int = e.get_instance_id()
	e.set_meta("fs_dl_ms", Time.get_ticks_msec())   # for the probe's fight recorder
	var tr = tracks.get(id)
	if tr == null:
		tracks[id] = {"body": e, "t": t_obs, "src": src, "pos": pos, "vel": Vector3.ZERO, "first": t_obs, "by": by,
			"seen": {src: t_obs}, "eyes_by": by if src == "eyes" else null, "uav_by": by if src == "uav" else null}
		return
	# Per-source last sighting and observer, kept even when this report is
	# older than the track: the overlay draws a track as its best recent
	# source (lib/overlay.gd _tier) at that observer's range.
	var seen: Dictionary = tr["seen"]
	if t_obs >= float(seen.get(src, -INF)):
		seen[src] = t_obs
		if src == "eyes":
			tr["eyes_by"] = by
		elif src == "uav":
			tr["uav_by"] = by
	var dt: float = t_obs - float(tr["t"])
	if dt < 0.0 or (dt == 0.0 and src != "eyes"):
		return   # older than what we have
	if dt > 0.05:
		var v: Vector3 = (pos - tr["pos"]) / dt
		v.y = 0.0
		var old: Vector3 = tr["vel"]
		tr["vel"] = old.lerp(v, 0.5)
	tr["t"] = t_obs
	tr["pos"] = pos
	tr["src"] = src
	tr["by"] = by
	tr.erase("hold")


func _eyes(space, members: Array, enemies: Array, now: float) -> void:
	var n := enemies.size()
	if n == 0:
		return
	var frames: int = maxi(1, int(B.get("los_frames", 6)))
	var per: int = maxi(1, ceili(float(n) / float(frames)))
	var r: float = float(B.get("sight_m", 90.0))
	var r2 := r * r
	for k in per:
		_rr = (_rr + 1) % n
		var e = enemies[_rr]
		var to: Vector3 = e.chest_position()
		for m in members:
			var from: Vector3 = m.chest_position() + Vector3(0.0, 0.35, 0.0)
			if from.distance_squared_to(to) > r2:
				continue
			var q := PhysicsRayQueryParameters3D.create(from, to, MASK_LOS)
			if space.intersect_ray(q).is_empty():
				_mark(e, "eyes", now, e.global_position, m)
				break


func _find_drones(team: int) -> Array:
	var out := []
	for d in api.find_nodes_by_script("scout_drone"):
		if is_instance_valid(d) and d is Node3D and _team_of(d) == team:
			out.append([d, float(B.get("uav_sight_m", 100.0))])
	var g = api.get_game()
	var list = g.get("drones") if g != null else null
	if typeof(list) == TYPE_ARRAY:
		for d in list:
			if typeof(d) == TYPE_OBJECT and is_instance_valid(d) and d is Node3D and _team_of(d) == team:
				var dup := false
				for x in out:
					if is_same(x[0], d):
						dup = true
				if not dup:
					out.append([d, float(B.get("fpv_sight_m", 40.0))])
	for pair in extra_uavs:
		if is_instance_valid(pair[0]):
			out.append(pair)
	return out


func _uav(space, enemies: Array, now: float) -> void:
	drones_linked = 0
	for pair in _drones:
		var d = pair[0]
		if not is_instance_valid(d):
			continue
		if d.has_method("flying") and not d.flying():
			continue
		var jam = d.get("jammed")
		if typeof(jam) == TYPE_BOOL and jam:
			continue
		drones_linked += 1
		var r: float = pair[1]
		var r2 := r * r
		var dp: Vector3 = d.global_position
		for e in enemies:
			var ep: Vector3 = e.global_position
			var dx := ep.x - dp.x
			var dz := ep.z - dp.z
			if dx * dx + dz * dz > r2:
				continue
			# the camera needs a clear line down to him: roofs and walls block it
			var q := PhysicsRayQueryParameters3D.create(dp, e.chest_position(), MASK_LOS)
			if space.intersect_ray(q).is_empty():
				_mark(e, "uav", now, ep, d)
		for v in _vehicles:
			if not is_instance_valid(v):
				continue
			var vp: Vector3 = _veh_centre(v)
			var vr: float = maxf(r, float(B.get("uav_veh_sight_m", r)))
			if Vector2(vp.x - dp.x, vp.z - dp.z).length_squared() > vr * vr:
				continue
			var vq := PhysicsRayQueryParameters3D.create(dp, vp, MASK_LOS)
			vq.exclude = [v.get_rid()]
			if space.intersect_ray(vq).is_empty():
				_mark_vehicle(v, "uav", now)


func _from_squads(fs_squads: Array, now: float) -> void:
	for sq in fs_squads:
		var known = sq.get("known")
		if typeof(known) != TYPE_DICTIONARY:
			continue
		for key in known.keys():
			var rec = known[key]
			if typeof(rec) != TYPE_DICTIONARY:
				continue
			var e = rec.get("enemy")
			var t = rec.get("time")
			if typeof(e) != TYPE_OBJECT or not is_instance_valid(e) or typeof(t) != TYPE_FLOAT:
				continue
			if typeof(e) == TYPE_OBJECT and is_instance_valid(e) and not hostile(e):
				_note_friendly(e, "squad.known of " + str(sq.name))
				continue
			if _dead(e) or now - t > 1.5:
				continue
			# Skip entries that only exist because we reported them.
			if t <= float(_fed.get(e.get_instance_id(), -INF)) + 0.01:
				continue
			var p = rec.get("pos")
			_mark(e, "squad", t, p if typeof(p) == TYPE_VECTOR3 else e.global_position)


func _expire(now: float) -> void:
	var ttl: float = float(B.get("ttl_s", 6.0))
	for id in tracks.keys():
		var tr = tracks[id]
		var e = tr["body"]
		if not is_instance_valid(e):
			tracks.erase(id)
		elif _dead(e):
			if not _gone(e):
				casualties[id] = {"body": e, "pos": e.global_position, "t": now}
			tracks.erase(id)
		else:
			var a: float = now - float(tr["t"])
			if a > live_s() and not tr.has("hold"):
				tr["hold"] = _hold_class(e, tr)
			if a > (ttl_of(tr) if tr.has("hold") else ttl):
				tracks.erase(id)
	var keep: float = float(B.get("casualty_s", 20.0))
	for id in casualties.keys():
		var c = casualties[id]
		var b = c["body"]
		if now - float(c["t"]) > keep or not is_instance_valid(b) or _gone(b):
			casualties.erase(id)
		elif not _dead(b):
			casualties.erase(id)   # revived by a medic: back to a normal target


func _feed(fs_squads: Array, members: Array, now: float) -> void:
	var r: float = float(B.get("feed_range_m", 160.0))
	var r2 := r * r
	var anchors := []
	for sq in fs_squads:
		anchors.append(_squad_anchor(sq, members))
	for id in tracks.keys():
		var tr = tracks[id]
		if tr["src"] == "squad" or now - float(tr["t"]) > live_s():
			continue
		var e = tr["body"]
		if not hostile(e):
			continue
		var pos: Vector3 = tr["pos"]
		for i in fs_squads.size():
			var sq = fs_squads[i]
			if not sq.has_method("report_contact"):
				continue
			var lead = anchors[i]
			if lead != null and lead.global_position.distance_squared_to(pos) > r2:
				continue
			sq.report_contact(e, pos, now, null)
		_fed[id] = now
	# Spot reports: the squad AI is told "enemy at that structure" (its centre,
	# not where the man is) so the game's own plays bound and suppress onto it.
	if not bool(B.get("report_feed", true)):
		return
	for key in reports.keys():
		var rep: Dictionary = reports[key]
		if float(rep["t"]) <= float(rep.get("fed_t", -INF)):
			continue
		rep["fed_t"] = rep["t"]
		var c: Vector3 = rep["c"]
		for eid in rep["men"].keys():
			var e = rep["men"][eid]
			if not is_instance_valid(e) or not hostile(e) or _dead(e) or is_live(e):
				continue
			for i in fs_squads.size():
				var sq = fs_squads[i]
				if not sq.has_method("report_contact"):
					continue
				var lead = anchors[i]
				if lead != null and lead.global_position.distance_squared_to(c) > r2:
					continue
				sq.report_contact(e, c, float(rep["t"]), null)
			_fed[eid] = now


func _squad_anchor(sq, members: Array):
	for m in members:
		var br = m.get_node_or_null("Brain")
		if br != null and is_same(br.get("squad"), sq):
			return m
	return null


func _team_of(o) -> int:
	var t = o.get("team")
	return int(t) if typeof(t) == TYPE_INT else -99


# Only the other side is ever a track. v0.10 bug: a friendly reached a
# squad's contact list (squad.known, most likely via the drone operator's
# drone feed), _from_squads took it without a team check and _feed shared it
# with every squad: our fire plan and the game's own AI then shot him.
func hostile(e) -> bool:
	if e == null or not is_instance_valid(e) or e.has_meta("fs_member"):
		return false
	var t := _team_of(e)
	return t >= 0 and t != team


var _noted := {}
func _note_friendly(e, src: String) -> void:
	if _noted.size() > 20 or _noted.has(e.get_instance_id()):
		return
	_noted[e.get_instance_id()] = true
	api.log_warn("future_soldier: datalink refused a friendly as a contact: %s (team %d, FI %s) from %s" % [e.name, _team_of(e), str(e.has_meta("fs_member")), src])


# Drops friendlies from our tracks and from every Future Infantry squad's
# contact list, and clears any of our men's targets that point at a friendly.
func _purge_friendlies(fs_squads: Array) -> void:
	for id in tracks.keys():
		if not hostile(tracks[id]["body"]):
			tracks.erase(id)
			friendly_purged += 1
	for sq in fs_squads:
		var known = sq.get("known")
		if typeof(known) == TYPE_DICTIONARY:
			for key in known.keys():
				var rec = known[key]
				var e = rec.get("enemy") if typeof(rec) == TYPE_DICTIONARY else null
				if typeof(e) == TYPE_OBJECT and is_instance_valid(e) and not hostile(e):
					known.erase(key)
					friendly_purged += 1
		var list = sq.get("members")
		if typeof(list) != TYPE_ARRAY:
			continue
		for br in list:
			if typeof(br) != TYPE_OBJECT or not is_instance_valid(br):
				continue
			var tg = br.get("_target")
			if typeof(tg) == TYPE_OBJECT and is_instance_valid(tg) and tg is CharacterBody3D and (_team_of(tg) == team or tg.has_meta("fs_member")):
				br.set("_target", null)
				friendly_purged += 1


# Out of the fight: dead, downed (wounded on the ground) or removed.
func _dead(e) -> bool:
	var d = e.get("dead")
	var dn = e.get("downed")
	var r = e.get("retired")
	return (typeof(d) == TYPE_BOOL and d) or (typeof(dn) == TYPE_BOOL and dn) or (typeof(r) == TYPE_BOOL and r)


func _gone(e) -> bool:
	var r = e.get("retired")
	return typeof(r) == TYPE_BOOL and r


# ---------------------------------------------------------------------------
# Vehicle tracks

func vehicle_age(v) -> float:
	if v == null or not is_instance_valid(v):
		return INF
	var tr = vtracks.get(v.get_instance_id())
	return INF if tr == null else now - float(tr["t"])


func has_vehicle(v) -> bool:
	return v != null and is_instance_valid(v) and vtracks.has(v.get_instance_id())


func vehicle_live(v) -> bool:
	return vehicle_age(v) <= float(B.get("veh_live_s", 1.5))


# Spotted vehicles: [body, age s, src], freshest first.
func spotted_vehicles() -> Array:
	var out := []
	for id in vtracks.keys():
		var tr = vtracks[id]
		if is_instance_valid(tr["body"]):
			out.append([tr["body"], now - float(tr["t"]), tr["src"]])
	out.sort_custom(func(a, b): return a[1] < b[1])
	return out


func is_heli(v) -> bool:
	var h = v.get("heli")
	return typeof(h) == TYPE_OBJECT and h != null


func vehicle_dead(v) -> bool:
	if v == null or not is_instance_valid(v):
		return true
	var d = v.get("dead")
	return typeof(d) == TYPE_BOOL and d


func _veh_centre(v) -> Vector3:
	if is_heli(v) and v.has_method("air_centre"):
		var c = v.air_centre()
		if typeof(c) == TYPE_VECTOR3:
			return c
	return v.global_position + Vector3(0.0, float(B.get("veh_aim_h", 1.6)), 0.0)


func _hostile_vehicles() -> Array:
	var out := []
	var g = api.get_game()
	var list = g.get("vehicles") if g != null else null
	if typeof(list) != TYPE_ARRAY:
		return out
	for v in list:
		if typeof(v) != TYPE_OBJECT or not is_instance_valid(v) or not (v is Node3D):
			continue
		var t := _team_of(v)
		if t < 0 or t == team or vehicle_dead(v):
			continue
		out.append(v)
	return out


func _mark_vehicle(v, src: String, t_obs: float) -> void:
	var id: int = v.get_instance_id()
	var pos: Vector3 = v.global_position
	var tr = vtracks.get(id)
	if tr == null:
		vtracks[id] = {"body": v, "t": t_obs, "src": src, "pos": pos, "first": t_obs, "heli": is_heli(v)}
		return
	if t_obs < float(tr["t"]):
		return
	tr["t"] = t_obs
	tr["pos"] = pos
	tr["src"] = src


# A few vehicles a frame: the first Future Infantry man with a clear line to
# the hull (or airframe) within veh_sight_m spots it. The game's own spotting
# (vehicle.seen_t) counts too when it is fresh.
func _vehicle_eyes(space, members: Array, now: float) -> void:
	var n := _vehicles.size()
	if n == 0:
		return
	var r: float = float(B.get("veh_sight_m", 150.0))
	var r2 := r * r
	for k in mini(n, 2):
		_vrr = (_vrr + 1) % n
		var v = _vehicles[_vrr]
		if not is_instance_valid(v) or vehicle_dead(v):
			continue
		if v.has_method("seen_t"):
			var st = v.seen_t(team)
			if typeof(st) == TYPE_FLOAT and st > -1.0e8 and now - float(st) >= 0.0 and now - float(st) <= 1.0:
				if bool(B.get("veh_game_full", false)):
					_mark_vehicle(v, "game", float(st))
					continue
				# the game's spotting is the other squads' eyes: a bearing only
				_vehicle_bearing(v, float(st))
		var to: Vector3 = _veh_centre(v)
		for m in members:
			var from: Vector3 = m.chest_position() + Vector3(0.0, 0.35, 0.0)
			if from.distance_squared_to(to) > r2:
				continue
			var q := PhysicsRayQueryParameters3D.create(from, to, MASK_LOS)
			q.exclude = [v.get_rid()]
			if space.intersect_ray(q).is_empty():
				_mark_vehicle(v, "eyes", now)
				break


func _expire_vehicles(now: float) -> void:
	var ttl: float = float(B.get("veh_ttl_s", 20.0))
	for id in vtracks.keys():
		var tr = vtracks[id]
		var v = tr["body"]
		if not is_instance_valid(v) or vehicle_dead(v) or now - float(tr["t"]) > ttl:
			vtracks.erase(id)


# ---------------------------------------------------------------------------
# Spot reports from the other friendly squads, and where a stale track hid.

func _reports_tick(space, members: Array, fs_squads: Array, t_now: float, dt: float) -> void:
	var g = api.get_game()
	if g == null:
		return
	var mine := {}
	for sq in fs_squads:
		mine[sq.get_instance_id()] = true
	var fresh: float = float(B.get("report_fresh_s", 2.0))
	for sq in api.get_squads():
		if typeof(sq) != TYPE_OBJECT or not is_instance_valid(sq) or mine.has(sq.get_instance_id()):
			continue
		if _squad_team(sq) != team:
			continue
		var known = sq.get("known")
		if typeof(known) != TYPE_DICTIONARY:
			continue
		for key in known.keys():
			var rec = known[key]
			if typeof(rec) != TYPE_DICTIONARY:
				continue
			var e = rec.get("enemy")
			var t = rec.get("time")
			if typeof(e) != TYPE_OBJECT or not is_instance_valid(e) or typeof(t) != TYPE_FLOAT:
				continue
			if t_now - float(t) > fresh or not hostile(e) or _dead(e):
				continue
			var p = rec.get("pos")
			var at: Vector3 = p if typeof(p) == TYPE_VECTOR3 else e.global_position
			var sk := _classify(e, at, t_now)
			if sk != "":
				_report(sk, e, float(t), "squad")
	_clear_reports(space, members, t_now, dt)
	var ttl: float = float(B.get("report_ttl_s", 60.0))
	for k in reports.keys():
		if t_now - float(reports[k]["t"]) > ttl:
			reports.erase(k)
			report_stats["lapsed"] += 1
	var vttl: float = float(B.get("veh_report_ttl_s", 20.0))
	for vid in vreports.keys():
		var vr = vreports[vid]
		if t_now - float(vr["t"]) > vttl or vehicle_dead(vr["body"]) or vehicle_live(vr["body"]):
			vreports.erase(vid)


# Structure key for an enemy at "at" ("" in the open), cached report_cls_s
# per enemy: the structure lookups are not free.
func _classify(e, at: Vector3, t_now: float) -> String:
	var id: int = e.get_instance_id()
	var c = _cls.get(id)
	if c != null and t_now - float(c[0]) < float(B.get("report_cls_s", 1.0)):
		return str(c[1])
	var k := _structure_at(at, _team_of(e))
	_cls[id] = [t_now, k]
	return k


# Public: the structure an enemy at "at" is in ("b..." building, "p..." post,
# "t..." trench, "" open), cached per enemy (lib/grenadier.gd picks its fuze by it).
func structure_of(e, at: Vector3) -> String:
	if e == null or not is_instance_valid(e):
		return ""
	return _classify(e, at, now)


func _report(key: String, e, t: float, src: String) -> void:
	var rep = reports.get(key)
	if rep == null:
		var box = _bbox.get(key)
		if box == null:
			return
		rep = {"kind": key.substr(0, 1), "box": box, "c": (box as AABB).get_center(), "t": t, "first": t, "src": src, "men": {}, "look": 0.0}
		reports[key] = rep
		report_stats["made"] += 1
	if t > float(rep["t"]):
		rep["t"] = t
	if src == "fi":
		rep["src"] = "fi"   # Future Infantry saw him there: confirmed
	rep["men"][e.get_instance_id()] = e
	rep["look"] = 0.0


# A report is cleared once Future Infantry men are inside it (or, for a
# trench or post, within clear_look_m with a clear line onto it) for
# clear_s with no live track inside it.
func _clear_reports(space, members: Array, _t_now: float, dt: float) -> void:
	var look_m: float = float(B.get("clear_look_m", 15.0))
	var need: float = float(B.get("clear_s", 3.0))
	for key in reports.keys():
		var rep: Dictionary = reports[key]
		var box: AABB = rep["box"]
		var big := box.grow(1.0)
		var occupied := false
		for id in tracks.keys():
			var tr = tracks[id]
			if now - float(tr["t"]) <= live_s() and big.has_point(tr["pos"] + Vector3(0.0, 0.5, 0.0)):
				occupied = true
				_report(key, tr["body"], float(tr["t"]), "fi")
				break
		if occupied:
			continue
		var c: Vector3 = rep["c"]
		var looking := false
		for m in members:
			if not is_instance_valid(m):
				continue
			var mp: Vector3 = m.global_position
			if big.has_point(mp + Vector3(0.0, 0.5, 0.0)):
				looking = true
				break
			if rep["kind"] != "b" and mp.distance_to(c) <= look_m:
				var to := Vector3(c.x, box.position.y + 0.8, c.z)
				var q := PhysicsRayQueryParameters3D.create(m.chest_position() + Vector3(0.0, 0.35, 0.0), to, MASK_LOS)
				if space.intersect_ray(q).is_empty():
					looking = true
					break
		if not looking:
			rep["look"] = 0.0
			continue
		rep["look"] = float(rep["look"]) + dt
		if float(rep["look"]) >= need:
			reports.erase(key)
			report_stats["cleared"] += 1


# Where a track that just went stale was last seen: in a structure ("struct",
# and the structure is reported), still and next to hard cover ("cover"), or
# in the open.
func _hold_class(e, tr: Dictionary) -> String:
	if not bool(B.get("hold_by_cover", true)):
		return "open"
	var pos: Vector3 = tr["pos"]
	var k := _structure_at(pos, _team_of(e))
	if k != "":
		_report(k, e, float(tr["t"]), "fi")
		return "struct"
	var v: Vector3 = tr.get("vel", Vector3.ZERO)
	if v.length() > float(B.get("hold_still_mps", 1.2)):
		return "open"
	var g = api.get_game()
	var cover = g.get("cover") if g != null else null
	if cover == null or not is_instance_valid(cover) or not cover.has_method("near"):
		return "open"
	var r: float = float(B.get("hold_cover_m", 1.8))
	var list = cover.near(pos, r, _team_of(e))
	if typeof(list) == TYPE_ARRAY:
		for pt in list:
			if pt == null:
				continue
			var pp = pt.get("position")
			if typeof(pp) == TYPE_VECTOR3 and (pp as Vector3).distance_to(pos) <= r:
				return "cover"
	return "open"


# Structure at p: "b<id>" building, "p<id>" bunker / tower / nest / fort /
# pit / FOB, "t<cell>" trench; "" in the open. Fills _bbox[key].
func _structure_at(p: Vector3, _eteam: int) -> String:
	var g = api.get_game()
	if g == null:
		return ""
	# fortifications first: they sit in and next to buildings and trenches
	var hit = null
	if true:
		var r: float = float(B.get("post_r_m", 6.0))
		for list_name in ["towers", "nests", "forts", "pits", "bunkers"]:
			var list = g.get(list_name)
			if typeof(list) != TYPE_ARRAY:
				continue
			for x in list:
				var xp = _pos_of(x)
				if typeof(xp) == TYPE_VECTOR3 and Vector2(xp.x - p.x, xp.z - p.z).length() <= r:
					hit = x
					break
			if hit != null:
				break
	if hit == null:
		var sup = g.get_node_or_null("Supply")
		var fobs = sup.get("fobs") if sup != null else null
		if typeof(fobs) == TYPE_ARRAY:
			var fr: float = float(B.get("fob_r_m", 12.0))
			for x in fobs:
				var xp = _pos_of(x)
				if typeof(xp) == TYPE_VECTOR3 and Vector2(xp.x - p.x, xp.z - p.z).length() <= fr:
					hit = x
					break
	if hit != null:
		var key := "p" + _key_of(hit, p)
		if not _bbox.has(key):
			_bbox[key] = _box_of(hit, p, Vector3(6.0, 3.0, 6.0))
		return key
	var arena = g.get_node_or_null("Arena")
	if arena != null and arena.has_method("building_at"):
		var b = arena.building_at(p, 0.3)
		_probe("building_at", b)
		if _is_thing(b):
			var idx := -1
			if typeof(b) == TYPE_INT:
				idx = int(b)
				var list = arena.get("buildings")
				b = list[idx] if typeof(list) == TYPE_ARRAY and idx < list.size() else null
			if b != null:
				var key := "b" + (str(idx) if idx >= 0 else _key_of(b, p))
				if not _bbox.has(key):
					var box = _box_of(b, p, Vector3.ZERO)
					if box == null and idx >= 0:
						var frames = arena.get("frames")
						if typeof(frames) == TYPE_ARRAY and idx < frames.size():
							box = _box_of(frames[idx], p, Vector3.ZERO)
					if box == null:
						box = AABB(Vector3(p.x - 6.0, p.y - 0.5, p.z - 6.0), Vector3(12.0, 7.0, 12.0))
					_bbox[key] = box
				return key
	var tr = g.get_node_or_null("Trench")
	if tr != null and tr.has_method("near_dug"):
		var d = tr.near_dug(p, float(B.get("trench_r_m", 1.2)))
		if (typeof(d) == TYPE_BOOL and d) or (typeof(d) != TYPE_BOOL and _is_thing(d)):
			var cell: float = float(B.get("trench_cell_m", 10.0))
			var ck := Vector2i(floori(p.x / cell), floori(p.z / cell))
			var key := "t%d_%d" % [ck.x, ck.y]
			if not _bbox.has(key):
				_bbox[key] = AABB(Vector3(ck.x * cell, p.y - 1.6, ck.y * cell), Vector3(cell, 2.4, cell))
			return key
	return ""


func _is_thing(x) -> bool:
	match typeof(x):
		TYPE_NIL: return false
		TYPE_BOOL: return x
		TYPE_INT: return int(x) >= 0
		TYPE_OBJECT: return x != null and is_instance_valid(x)
		TYPE_DICTIONARY: return not (x as Dictionary).is_empty()
		TYPE_VECTOR3: return (x as Vector3).is_finite()
	return false


func _key_of(x, p: Vector3) -> String:
	if typeof(x) == TYPE_OBJECT and x != null:
		return str(x.get_instance_id())
	var c = _pos_of(x)
	var at: Vector3 = c if typeof(c) == TYPE_VECTOR3 else p
	return "%d_%d" % [roundi(at.x), roundi(at.z)]


func _pos_of(x):
	if typeof(x) == TYPE_OBJECT and x != null and is_instance_valid(x) and x is Node3D:
		return (x as Node3D).global_position
	if typeof(x) == TYPE_VECTOR3:
		return x
	if typeof(x) == TYPE_DICTIONARY:
		for k in ["pos", "position", "at", "c", "center", "centre", "origin"]:
			var v = x.get(k)
			if typeof(v) == TYPE_VECTOR3:
				return v
			if typeof(v) == TYPE_VECTOR2:
				return Vector3(v.x, 0.0, v.y)
	return null


# World box of a structure: a node's meshes, or a record's rect / centre and
# size; null if nothing usable (then dflt round p if dflt is not zero).
func _box_of(x, p: Vector3, dflt: Vector3):
	var box = null
	if typeof(x) == TYPE_OBJECT and x != null and is_instance_valid(x) and x is Node3D:
		box = _mesh_box(x, 0)
	elif typeof(x) == TYPE_DICTIONARY:
		var a = x.get("aabb")
		if typeof(a) == TYPE_AABB:
			box = a
		var rc = x.get("rect")
		if box == null and typeof(rc) == TYPE_RECT2:
			var h: float = 3.0 * float(x.get("storeys", 2))
			box = AABB(Vector3(rc.position.x, p.y - 0.5, rc.position.y), Vector3(rc.size.x, h, rc.size.y))
		if box == null:
			var c = _pos_of(x)
			var s = null
			for k in ["s", "size", "ext", "half"]:
				if x.has(k):
					s = x[k]
					break
			if typeof(c) == TYPE_VECTOR3 and (typeof(s) == TYPE_VECTOR2 or typeof(s) == TYPE_VECTOR3):
				var sx: float = s.x
				var sz: float = s.y if typeof(s) == TYPE_VECTOR2 else s.z
				var h: float = 3.0 * float(x.get("storeys", 2))
				box = AABB(Vector3(c.x - sx * 0.5, p.y - 0.5, c.z - sz * 0.5), Vector3(sx, h, sz))
	if box == null and dflt != Vector3.ZERO:
		var c = _pos_of(x)
		var at: Vector3 = c if typeof(c) == TYPE_VECTOR3 else p
		box = AABB(at - Vector3(dflt.x * 0.5, 0.5, dflt.z * 0.5), dflt)
	return box


func _mesh_box(n: Node, depth: int):
	var out = null
	if n is VisualInstance3D:
		var vi := n as VisualInstance3D
		var b: AABB = vi.global_transform * vi.get_aabb()
		if b.size.length() > 0.1 and b.size.length() < 200.0:
			out = b
	if depth < 4:
		for ch in n.get_children():
			var cb = _mesh_box(ch, depth + 1)
			if cb != null:
				out = cb if out == null else (out as AABB).merge(cb)
	return out


# Logged once: what the game's building lookup hands back, so a playtest log
# shows whether the outline came from the game or the fallback square.
func _probe(what: String, v) -> void:
	if report_stats["probe"] != "" or not _is_thing(v):
		return
	report_stats["probe"] = "%s -> %s" % [what, type_string(typeof(v))]
	var extra := ""
	if typeof(v) == TYPE_DICTIONARY:
		extra = " keys " + str((v as Dictionary).keys())
	elif typeof(v) == TYPE_OBJECT:
		extra = " " + str(v)
	api.log_info("future_soldier: datalink spot reports: %s%s" % [report_stats["probe"], extra])


# Bearing of an enemy vehicle the game spotted, from the nearest friendly
# soldier outside Future Infantry (the man who would call it in).
func _vehicle_bearing(v, t: float) -> void:
	if vehicle_live(v):
		return
	var vp: Vector3 = v.global_position
	var best = null
	var bd: float = float(B.get("veh_report_m", 300.0))
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or s.has_meta("fs_member"):
			continue
		if _team_of(s) != team or _dead(s):
			continue
		var d: float = s.global_position.distance_to(vp)
		if d < bd:
			bd = d
			best = s
	if best == null:
		return
	var from: Vector3 = best.global_position
	var dir := Vector3(vp.x - from.x, 0.0, vp.z - from.z)
	if dir.length() < 1.0:
		return
	var id: int = v.get_instance_id()
	if not vreports.has(id):
		report_stats["vehicle"] += 1
	vreports[id] = {"from": from, "dir": dir.normalized(), "t": t, "body": v}


func _squad_team(sq) -> int:
	var t = sq.get("team")
	if typeof(t) == TYPE_INT:
		return int(t)
	var list = sq.get("members")
	if typeof(list) == TYPE_ARRAY:
		for br in list:
			if typeof(br) == TYPE_OBJECT and is_instance_valid(br):
				var s = br.get_parent()
				if s != null:
					return _team_of(s)
	return -99


# Reports for posture and the overlay: [{"key", "kind", "box", "c", "age"}].
func report_list() -> Array:
	var out := []
	for k in reports.keys():
		var r: Dictionary = reports[k]
		out.append({"key": k, "kind": r["kind"], "box": r["box"], "c": r["c"], "age": now - float(r["t"])})
	return out


# Vehicle bearings: [{"from", "dir", "age"}].
func vehicle_bearings() -> Array:
	var out := []
	for vid in vreports.keys():
		var r: Dictionary = vreports[vid]
		out.append({"from": r["from"], "dir": r["dir"], "age": now - float(r["t"])})
	return out
