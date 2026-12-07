extends RefCounted
# Squad posture: where the men stand, using what the datalink knows.
#
# Data behind it (fights of 7 Dec 2026): men the player put on a roof fired
# 41% more rounds per minute and were lost at half the rate of men on the
# ground; with no roof team every man stayed at ground level and fought at
# 84 m median, inside the enemy's own range, while our optics see 107-173 m.
#
# Per Future Infantry unit (fs_index), only while the datalink has enemies:
#   OVERWATCH  gun team (2x M250, 2x M7) take upper-floor, roof and window
#              posts that see the most known enemies from outside their reach
#   STANDOFF   every man takes a post at least standoff_m from the nearest
#              known enemy (outside the 5.56 rifle's reach), inside his own
#   GARRISON   the whole unit occupies the best building: the cluster of
#              window/upper posts that sees the most known enemies
#   SMOKE      a move across ground a known enemy can see is screened first
#              (the game's own squad smoke screen), then the men go
#
# The player stays in charge: posts are picked inside leash_m of the squad's
# move/hold order spot, and a new order from the player drops every post.
# Toggled per unit from the in-game panel (lib/panel.gd).

const MASK := 9
const EYE := Vector3(0.0, 1.5, 0.0)
const CHEST := Vector3(0.0, 1.2, 0.0)

var api = null
var B: Dictionary = {}
var link = null
var tac = null

var stats := {"posts": 0, "overwatch": 0, "standoff": 0, "garrison": 0, "smokes": 0, "released": 0, "orders_cleared": 0}
var units: Dictionary = {}      # fs_index -> {"overwatch", "standoff", "garrison", "smoke"} (panel switches)
var status: Dictionary = {}     # fs_index -> short text for the panel

var _t := 0.0
var _next := 0.0
var _posts: Dictionary = {}     # man id -> {"m", "pos", "why", "since", "arrived", "unit"}
var _cmd_seen: Dictionary = {}  # fs_index -> last order spot seen (player orders)
var _smoke_t: Dictionary = {}   # fs_index -> _t of the last screen
var _queued: Array = []         # [{"m", "pos", "pt", "why", "at"}] moves waiting for smoke
var _cool: Dictionary = {}      # man id -> _t when he may be posted again
var _warned := {}


func setup(a, balance: Dictionary, datalink, tactics) -> void:
	api = a
	B = balance
	link = datalink
	tac = tactics


func reset() -> void:
	_posts.clear()
	_queued.clear()
	_cmd_seen.clear()
	_cool.clear()
	status.clear()


# Panel switches for one unit (defaults from balance).
func unit(idx: int) -> Dictionary:
	if not units.has(idx):
		units[idx] = {"overwatch": bool(B.get("overwatch", true)), "standoff": bool(B.get("standoff", false)),
			"garrison": false, "smoke": bool(B.get("smoke_moves", true))}
	return units[idx]


func posted(m) -> bool:
	return _posts.has(m.get_instance_id())


func post_count(idx: int) -> int:
	var n := 0
	for id in _posts:
		if int(_posts[id]["unit"]) == idx:
			n += 1
	return n


func tick(delta: float, members: Array) -> void:
	_t += delta
	_run_queue()
	if _t < _next:
		return
	_next = _t + float(B.get("period_s", 1.0))
	var g = api.get_game()
	var cover = g.get("cover") if g != null else null
	if cover == null or not is_instance_valid(cover) or not cover.has_method("near"):
		_warn("cover", "future_soldier: posture: game.cover not found; posture layer idle.")
		return
	var by_unit := {}
	for m in members:
		if not _up(m):
			continue
		var idx := int(m.get_meta("fs_index", -1))
		if not by_unit.has(idx):
			by_unit[idx] = []
		by_unit[idx].append(m)
	_check_posts()
	var space = members[0].get_world_3d().direct_space_state if not members.is_empty() else null
	if space == null:
		return
	for idx in by_unit.keys():
		_unit_pass(int(idx), by_unit[idx], cover, space)


# ---------------------------------------------------------------------------

func _unit_pass(idx: int, men: Array, cover, space) -> void:
	var sw := unit(idx)
	var sq = _squad_of(men)
	var order_at := _order_spot(sq)
	if _player_moved(idx, order_at):
		_release_unit(idx, "new order")
		if bool(sw["smoke"]) and order_at != Vector3.INF:
			_smoke_if_exposed(idx, sq, _centroid(men), order_at, space)
	var threats := _threats(_centroid(men), float(B.get("threat_radius_m", 220.0)))
	if threats.is_empty():
		status[idx] = "no contacts"
		return
	var anchor: Vector3 = order_at if order_at != Vector3.INF else _centroid(men)
	var leash := float(B.get("leash_m", 45.0))
	if bool(sw["garrison"]):
		_garrison(idx, men, sq, cover, space, threats, anchor, leash)
		return
	var who: Array = []
	var why := ""
	if bool(sw["standoff"]):
		who = men
		why = "standoff"
	elif bool(sw["overwatch"]):
		for m in men:
			var r := str(m.get_meta("fs_role", ""))
			if r == "gunner" or r == "rifle":
				who.append(m)
		why = "overwatch"
	if who.is_empty():
		status[idx] = "auto (game AI)"
		return
	var pts := _candidates(cover, anchor, leash, men, why == "overwatch")
	var scored := _score_points(pts, threats, space, why)
	_assign(idx, sq, who, scored, why, space, threats)
	status[idx] = "%s %d/%d" % [why, post_count(idx), who.size()]


# Known enemies near the unit: live datalink tracks plus recent last-known spots.
func _threats(c: Vector3, r: float) -> Array:
	var out := []
	var keep := float(B.get("track_age_s", 20.0))
	for id in link.tracks.keys():
		var tr: Dictionary = link.tracks[id]
		var e = tr.get("body")
		if e == null or not is_instance_valid(e) or not _up(e):
			continue
		if link.age(e) > keep:
			continue
		var p: Vector3 = e.global_position if link.is_live(e) else tr.get("pos", e.global_position)
		if p.distance_to(c) <= r:
			out.append({"e": e, "p": p})
	out.sort_custom(func(a, b): return a["p"].distance_squared_to(c) < b["p"].distance_squared_to(c))
	var cap := int(B.get("max_threats", 10))
	return out.slice(0, cap)


func _candidates(cover, anchor: Vector3, leash: float, men: Array, high_only: bool) -> Array:
	var team := _team_of(men[0])
	var list = cover.near(anchor, leash, team)
	var out := []
	if typeof(list) != TYPE_ARRAY:
		return out
	var ground := anchor.y
	for p in list:
		if p == null:
			continue
		var pos = p.get("position")
		if typeof(pos) != TYPE_VECTOR3:
			continue
		var high: bool = _b(p.get("upper")) or _b(p.get("window")) or pos.y - ground > float(B.get("high_m", 2.2))
		if high_only and not high:
			continue
		out.append({"pt": p, "pos": pos, "high": high})
	var cap := int(B.get("max_points", 60))
	if out.size() > cap:
		out.shuffle()
		out = out.slice(0, cap)
	return out


# Each point: how many known enemies it sees inside our reach and outside
# theirs, how high it is, how well it is covered from them.
func _score_points(pts: Array, threats: Array, space, why: String) -> Array:
	var lo := float(B.get("standoff_m", 70.0))
	var reach := float(B.get("reach_m", 150.0))
	var too_close := float(B.get("too_close_m", 35.0))
	var out := []
	for c in pts:
		var eye: Vector3 = c["pos"] + EYE
		var sees := 0.0
		var near := 0
		var prot := 0.0
		var dmin := 1e9
		for t in threats:
			var tp: Vector3 = t["p"] + CHEST
			var d := eye.distance_to(tp)
			dmin = minf(dmin, d)
			if d < too_close:
				near += 1
			if d > reach:
				continue
			if not _clear(space, eye, tp):
				continue
			sees += 1.0 if d >= lo else 0.55
			var pt = c["pt"]
			if pt.has_method("protection_from"):
				prot += clampf(float(pt.protection_from(t["p"])), 0.0, 1.0)
		if sees <= 0.0:
			continue
		if why == "standoff" and dmin < lo:
			continue
		var h := clampf((c["pos"].y - (threats[0]["p"].y)) / 10.0, 0.0, 1.0)
		var s := sees + float(B.get("height_k", 1.5)) * h + float(B.get("cover_k", 0.6)) * prot / sees - float(B.get("close_k", 1.5)) * near
		out.append({"pt": c["pt"], "pos": c["pos"], "s": s, "sees": sees, "high": c["high"]})
	out.sort_custom(func(a, b): return a["s"] > b["s"])
	return out


func _assign(idx: int, sq, who: Array, scored: Array, why: String, space, threats: Array) -> void:
	if scored.is_empty():
		return
	var taken := {}
	for id in _posts:
		taken[_key(_posts[id]["pos"])] = true
	var travel_k := float(B.get("travel_k", 0.02))
	var better := float(B.get("better_by", 0.8))
	for m in who:
		var id: int = m.get_instance_id()
		if _busy(m) or float(_cool.get(id, -1.0)) > _t:
			continue
		var cur_s := -1e9
		if _posts.has(id):
			cur_s = _score_here(_posts[id]["pos"], scored)
		var best = null
		var best_s := -1e9
		for c in scored:
			if taken.has(_key(c["pos"])):
				continue
			var pt = c["pt"]
			if pt.has_method("is_free") and not _b(pt.is_free(m.get_node_or_null("Brain"))):
				continue
			var s: float = float(c["s"]) - travel_k * m.global_position.distance_to(c["pos"])
			if s > best_s:
				best_s = s
				best = c
		if best == null:
			continue
		if _posts.has(id) and best_s < cur_s + better:
			continue
		taken[_key(best["pos"])] = true
		_go(idx, sq, m, best, why, space, threats)


func _score_here(pos: Vector3, scored: Array) -> float:
	for c in scored:
		if c["pos"].distance_to(pos) < 1.0:
			return float(c["s"])
	return 0.0


func _garrison(idx: int, men: Array, sq, cover, space, threats: Array, anchor: Vector3, leash: float) -> void:
	var pts := _candidates(cover, anchor, leash * 1.4, men, true)
	var scored := _score_points(pts, threats, space, "garrison")
	if scored.is_empty():
		status[idx] = "garrison: no building with a view"
		return
	var cell := float(B.get("building_cell_m", 12.0))
	var clusters := {}
	for c in scored:
		var k := Vector2i(int(floor(c["pos"].x / cell)), int(floor(c["pos"].z / cell)))
		if not clusters.has(k):
			clusters[k] = []
		clusters[k].append(c)
	var best_k = null
	var best_v := -1e9
	for k in clusters:
		var list: Array = clusters[k]
		var v := 0.0
		for i in range(mini(list.size(), men.size())):
			v += float(list[i]["s"])
		v -= 0.01 * _centroid(men).distance_to(list[0]["pos"])
		if v > best_v:
			best_v = v
			best_k = k
	var house: Array = clusters[best_k]
	var ranked := men.duplicate()
	ranked.sort_custom(func(a, b): return _role_rank(a) < _role_rank(b))
	_assign(idx, sq, ranked, house, "garrison", space, threats)
	status[idx] = "garrison %d/%d" % [post_count(idx), men.size()]


func _role_rank(m) -> int:
	match str(m.get_meta("fs_role", "")):
		"gunner": return 0
		"rifle": return 1
		"grenadier": return 2
		"drone_op": return 4
	return 3


# Move a man to a post, screening the crossing with smoke first if a known
# enemy can see the ground between.
func _go(idx: int, sq, m, c: Dictionary, why: String, space, threats: Array) -> void:
	var to: Vector3 = c["pos"]
	var wait := 0.0
	if bool(unit(idx)["smoke"]) and m.global_position.distance_to(to) >= float(B.get("smoke_min_m", 12.0)):
		if _exposed_route(m.global_position, to, threats, space) >= float(B.get("smoke_exposed", 0.35)):
			if _screen(idx, sq, _centroid_p(threats)):
				wait = float(B.get("smoke_wait_s", 3.0))
	_posts[m.get_instance_id()] = {"m": m, "pos": to, "why": why, "since": _t, "arrived": false, "unit": idx}
	stats["posts"] += 1
	stats[why] = int(stats.get(why, 0)) + 1
	if wait > 0.0:
		_queued.append({"m": m, "pos": to, "pt": c["pt"], "at": _t + wait})
	else:
		_order(m, to, c["pt"])


func _order(m, to: Vector3, pt) -> void:
	var br = m.get_node_or_null("Brain")
	if br == null or not br.has_method("take_order"):
		return
	br.take_order(to, pt, float(B.get("post_radius_m", 1.2)), false, -1)
	m.set_meta("fs_post", true)


func _run_queue() -> void:
	var keep := []
	for q in _queued:
		var m = q["m"]
		if not is_instance_valid(m) or not _up(m) or not _posts.has(m.get_instance_id()):
			continue
		if _t < float(q["at"]):
			keep.append(q)
			continue
		_order(m, q["pos"], q["pt"])
	_queued = keep


# Share of sample points on the straight route that a known enemy sees.
func _exposed_route(a: Vector3, b: Vector3, threats: Array, space) -> float:
	var n := 5
	var seen := 0
	for i in range(1, n + 1):
		var p: Vector3 = a.lerp(b, float(i) / float(n + 1)) + CHEST
		for t in threats.slice(0, 5):
			if _clear(space, t["p"] + CHEST, p):
				seen += 1
				break
	return float(seen) / float(n)


func _smoke_if_exposed(idx: int, sq, from: Vector3, to: Vector3, space) -> void:
	if from.distance_to(to) < float(B.get("smoke_min_m", 12.0)) * 1.5:
		return
	var threats := _threats(from, float(B.get("threat_radius_m", 220.0)))
	if threats.is_empty():
		return
	if _exposed_route(from, to, threats, space) >= float(B.get("smoke_exposed", 0.35)):
		_screen(idx, sq, _centroid_p(threats))


func _screen(idx: int, sq, toward: Vector3) -> bool:
	if sq == null or not sq.has_method("call_screen"):
		return false
	if _t - float(_smoke_t.get(idx, -999.0)) < float(B.get("smoke_cool_s", 25.0)):
		return false
	_smoke_t[idx] = _t
	sq.call_screen(toward)
	stats["smokes"] += 1
	return true


# Posts end when the man is hurt, rescuing, the post is overrun (an enemy
# inside too_close_m), or after hold_s once nothing is in view.
func _check_posts() -> void:
	for id in _posts.keys():
		var p: Dictionary = _posts[id]
		var m = p["m"]
		if not is_instance_valid(m) or not _up(m):
			_posts.erase(id)
			continue
		if not bool(p["arrived"]) and m.global_position.distance_to(p["pos"]) < 2.0:
			p["arrived"] = true
		var close := _threats(p["pos"], float(B.get("too_close_m", 35.0)))
		if not close.is_empty() and bool(p["arrived"]):
			_release(id, "overrun")
			_cool[id] = _t + float(B.get("repost_cool_s", 15.0))
			continue
		if _t - float(p["since"]) > float(B.get("give_up_s", 40.0)) and not bool(p["arrived"]):
			_release(id, "no route")
			_cool[id] = _t + float(B.get("repost_cool_s", 15.0))


func _release(id: int, _why: String) -> void:
	var p = _posts.get(id)
	_posts.erase(id)
	stats["released"] += 1
	if p != null and is_instance_valid(p["m"]):
		p["m"].remove_meta("fs_post")


func _release_unit(idx: int, why: String) -> void:
	for id in _posts.keys():
		if int(_posts[id]["unit"]) == idx:
			_release(id, why)


func drop_unit(idx: int) -> void:
	# Panel switched a mode off: let the game's squad AI have them back.
	for id in _posts.keys():
		if int(_posts[id]["unit"]) == idx:
			var m = _posts[id]["m"]
			_release(id, "switched off")
			var br = m.get_node_or_null("Brain") if is_instance_valid(m) else null
			if br != null and br.has_method("clear_order"):
				br.clear_order(true)
				stats["orders_cleared"] += 1


func _player_moved(idx: int, at: Vector3) -> bool:
	var was = _cmd_seen.get(idx)
	_cmd_seen[idx] = at
	if typeof(was) != TYPE_VECTOR3 or at == Vector3.INF:
		return false
	var w: Vector3 = was
	return w == Vector3.INF or w.distance_to(at) > 3.0


func _order_spot(sq) -> Vector3:
	if sq == null:
		return Vector3.INF
	var c = sq.get("cmd")
	var at = sq.get("cmd_at")
	if typeof(c) == TYPE_INT and int(c) in [1, 2] and typeof(at) == TYPE_VECTOR3:
		return at
	return Vector3.INF


func _squad_of(men: Array):
	var count := {}
	var best = null
	var n := 0
	for m in men:
		var br = m.get_node_or_null("Brain")
		var sq = br.get("squad") if br != null else null
		if typeof(sq) != TYPE_OBJECT or sq == null or not is_instance_valid(sq):
			continue
		var k: int = sq.get_instance_id()
		count[k] = int(count.get(k, 0)) + 1
		if int(count[k]) > n:
			n = int(count[k])
			best = sq
	return best


func _busy(m) -> bool:
	var br = m.get_node_or_null("Brain")
	if br == null:
		return true
	var st = br.get("state")
	if typeof(st) == TYPE_INT and int(st) in [5, 7, 8, 9, 10, 11, 12, 14]:
		return true
	return tac != null and tac.firing(m)


func _key(p: Vector3) -> Vector3i:
	return Vector3i(roundi(p.x), roundi(p.y), roundi(p.z))


func _clear(space, a: Vector3, b: Vector3) -> bool:
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, MASK)).is_empty()


func _centroid(list: Array) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for m in list:
		if is_instance_valid(m):
			c += m.global_position
			n += 1
	return c / float(n) if n > 0 else c


func _centroid_p(threats: Array) -> Vector3:
	var c := Vector3.ZERO
	for t in threats:
		c += t["p"]
	return c / float(maxi(1, threats.size()))


func _team_of(o) -> int:
	var t = o.get("team")
	return int(t) if typeof(t) == TYPE_INT else -1


func _up(o) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	return not (_b(o.get("dead")) or _b(o.get("downed")) or _b(o.get("retired")))


func _b(v) -> bool:
	return typeof(v) == TYPE_BOOL and v


func _warn(k: String, msg: String) -> void:
	if _warned.has(k):
		return
	_warned[k] = true
	api.log_warn(msg)
