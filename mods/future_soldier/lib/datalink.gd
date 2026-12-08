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


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance


func reset() -> void:
	tracks.clear()
	casualties.clear()
	vtracks.clear()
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
	var ttl: float = float(B.get("ttl_s", 6.0))
	for id in tracks.keys():
		var tr = tracks[id]
		if not is_instance_valid(tr["body"]):
			continue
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
	var ttl: float = float(B.get("ttl_s", 6.0))
	for id in tracks.keys():
		var tr = tracks[id]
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
			"seen": {src: t_obs}, "eyes_by": by if src == "eyes" else null}
		return
	# Per-source last sighting, kept even when this report is older than the
	# track: the overlay draws a track as its best recent source (lib/overlay.gd _tier).
	var seen: Dictionary = tr["seen"]
	if t_obs > float(seen.get(src, -INF)):
		seen[src] = t_obs
		if src == "eyes":
			tr["eyes_by"] = by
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
		elif now - float(tr["t"]) > ttl:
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
				_mark_vehicle(v, "game", float(st))
				continue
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
