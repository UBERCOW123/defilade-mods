extends RefCounted
# The squad datalink: one shared track picture for every Future Soldier man.
#
# Sources (each refreshes a track's time):
#   eyes  : line of sight from any FS man (360 deg, sight_m, world+roof rays),
#           checked round-robin over los_frames frames to stay cheap
#   uav   : enemies under a friendly flying scout drone (the recon team's
#           drone) or a friendly drone in Main.drones
#   squad : contacts the FS squads' own AI already holds (squad.known) that
#           we did not feed in ourselves
# Tracks expire after ttl_s. Fresh eyes/uav tracks are fed back into every FS
# squad with squad.report_contact() so the AI fights on the shared picture.

const MASK_LOS := 9   # soldier.gd BODY_MASK: LAYER_WORLD (1) | LAYER_ROOF (8)

var api = null
var B: Dictionary = {}

var tracks: Dictionary = {}   # enemy id -> {"body", "t", "src", "pos", "vel", "first"}
var drones_linked := 0

var _rr := 0
var _drone_t := 0.0
var _drones: Array = []
var _uav_t := 0.0
var _squad_t := 0.0
var _feed_t := 0.0
var _fed: Dictionary = {}     # enemy id -> sim time we last reported it


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance


func reset() -> void:
	tracks.clear()
	_fed.clear()
	_drones.clear()
	drones_linked = 0


func bodies() -> Array:
	var out := []
	for id in tracks.keys():
		out.append(tracks[id]["body"])
	return out


func count_src(src: String) -> int:
	var n := 0
	for id in tracks.keys():
		if tracks[id]["src"] == src:
			n += 1
	return n


func has_track(e) -> bool:
	return e != null and is_instance_valid(e) and tracks.has(e.get_instance_id())


func tick(delta: float, now: float, team: int, members: Array, fs_squads: Array, enemies: Array) -> void:
	if members.is_empty():
		reset()
		return
	var space = members[0].get_world_3d().direct_space_state
	_eyes(space, members, enemies, now)

	_drone_t -= delta
	if _drone_t <= 0.0:
		_drone_t = 2.0
		_drones = _find_drones(team)
	_uav_t -= delta
	if _uav_t <= 0.0:
		_uav_t = 0.2
		_uav(enemies, now)

	_squad_t -= delta
	if _squad_t <= 0.0:
		_squad_t = 0.25
		_from_squads(fs_squads, now)

	_expire(now)

	_feed_t -= delta
	if _feed_t <= 0.0:
		_feed_t = 0.5
		if bool(B.get("feed_squads", true)):
			_feed(fs_squads, members, now)


# ---------------------------------------------------------------------------

func _mark(e, src: String, now: float) -> void:
	var id: int = e.get_instance_id()
	var tr = tracks.get(id)
	var pos: Vector3 = e.global_position
	if tr == null:
		tracks[id] = {"body": e, "t": now, "src": src, "pos": pos, "vel": Vector3.ZERO, "first": now}
		return
	var dt: float = now - float(tr["t"])
	if dt > 0.05:
		var v: Vector3 = (pos - tr["pos"]) / dt
		v.y = 0.0
		var old: Vector3 = tr["vel"]
		tr["vel"] = old.lerp(v, 0.5)
	tr["t"] = now
	tr["pos"] = pos
	# Prefer showing the "best" sensor: own eyes over drone over squad report.
	if src == "eyes" or (src == "uav" and tr["src"] == "squad"):
		tr["src"] = src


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
				_mark(e, "eyes", now)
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
	return out


func _uav(enemies: Array, now: float) -> void:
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
			if dx * dx + dz * dz <= r2:
				_mark(e, "uav", now)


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
			if _dead(e) or now - t > 1.5:
				continue
			# Skip entries that only exist because we reported them.
			if t <= float(_fed.get(e.get_instance_id(), -INF)) + 0.01:
				continue
			_mark(e, "squad", now)


func _expire(now: float) -> void:
	var ttl: float = float(B.get("ttl_s", 6.0))
	for id in tracks.keys():
		var tr = tracks[id]
		var e = tr["body"]
		if not is_instance_valid(e) or _dead(e) or now - float(tr["t"]) > ttl:
			tracks.erase(id)


func _feed(fs_squads: Array, members: Array, now: float) -> void:
	var r: float = float(B.get("feed_range_m", 160.0))
	var r2 := r * r
	var anchors := []
	for sq in fs_squads:
		anchors.append(_squad_anchor(sq, members))
	for id in tracks.keys():
		var tr = tracks[id]
		if tr["src"] == "squad" or now - float(tr["t"]) > 1.0:
			continue
		var e = tr["body"]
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


func _dead(e) -> bool:
	var d = e.get("dead")
	var r = e.get("retired")
	return (typeof(d) == TYPE_BOOL and d) or (typeof(r) == TYPE_BOOL and r)
