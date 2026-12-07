extends RefCounted
# Squad posture: where the men stand, using what the datalink knows.
#
# Data behind it (fights of 7 Dec 2026): men the player put on a roof fired
# 41% more rounds per minute and were lost at half the rate of men on the
# ground; with no roof team every man stayed at ground level and fought at
# 84 m median, inside the enemy's own range, while our optics see 107-173 m.
#
# Per game squad (so two Future Infantry squads can run different postures,
# and merging them in the game's squad UI gives one shared setting), only
# while the datalink has enemies:
#   AUTO       picks the postures below from the ground and the order:
#              hold order + a building with a view -> GARRISON; otherwise the
#              gun team takes OVERWATCH if there are high posts with a view and
#              the rest take STANDOFF posts; nothing if the enemy is already
#              inside too_close_m (the game's close fight takes over)
#   OVERWATCH  gun team (2x M250, 2x M7) take upper-floor, roof and window
#              posts that see the most known enemies from outside their reach
#   STANDOFF   every man takes a post at least standoff_m from the nearest
#              known enemy (outside the 5.56 rifle's reach), inside his own
#   GARRISON   the whole squad occupies the best building: the cluster of
#              window/upper posts that sees the most known enemies; the
#              building is kept for building_keep_s
#   SMOKE      a move across ground a known enemy can see is screened first
#              (the game's own squad smoke screen), then the men go
#
# A man keeps his post for at least hold_s and only moves for a post that is
# clearly better (better_by); v0.10 re-scored random point samples every
# second and men in garrison ran back and forth.
# The player stays in charge: posts are picked inside leash_m of the squad's
# move/hold order spot, and a new order from the player drops every post.

const MASK := 9
const EYE := Vector3(0.0, 1.5, 0.0)
const CHEST := Vector3(0.0, 1.2, 0.0)
const MODES := ["overwatch", "standoff", "garrison"]

var api = null
var B: Dictionary = {}
var link = null
var tac = null

var stats := {"posts": 0, "overwatch": 0, "standoff": 0, "garrison": 0, "smokes": 0, "released": 0, "orders_cleared": 0, "kept": 0}
var units: Dictionary = {}      # squad key -> {"auto", "overwatch", "standoff", "garrison", "smoke"} (panel switches)
var status: Dictionary = {}     # squad key -> short text for the panel
var picked: Dictionary = {}     # squad key -> {"overwatch": bool, ...} what AUTO chose (panel shows it)

var _t := 0.0
var _next := 0.0
var _posts: Dictionary = {}     # man id -> {"m", "pos", "pt", "why", "since", "arrived", "unit"}
var _cmd_seen: Dictionary = {}  # squad key -> last order spot seen (player orders)
var _smoke_t: Dictionary = {}   # squad key -> _t of the last screen
var _queued: Array = []         # [{"m", "pos", "pt", "at"}] moves waiting for smoke
var _cool: Dictionary = {}      # man id -> _t when he may be posted again
var _house: Dictionary = {}     # squad key -> {"k": cluster key, "t": _t chosen}
var _auto_t: Dictionary = {}    # squad key -> _t AUTO last changed its pick
var _man_unit: Dictionary = {}  # man id -> squad key he was last in (settings follow men on split)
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
	_house.clear()
	status.clear()
	picked.clear()


# Squad key: the game squad the man is in (instance id), else his FI index.
func key_of(m) -> int:
	var br = m.get_node_or_null("Brain")
	var sq = br.get("squad") if br != null else null
	if typeof(sq) == TYPE_OBJECT and sq != null and is_instance_valid(sq):
		return sq.get_instance_id()
	return -1 - int(m.get_meta("fs_index", 0))


# Panel switches for one squad. A squad seen for the first time takes the
# switches of the squad most of its men came from (a split keeps the setting).
func unit(k: int, men: Array = []) -> Dictionary:
	if not units.has(k):
		var from := {}
		for m in men:
			var was = _man_unit.get(m.get_instance_id())
			if was != null and units.has(was):
				from[was] = int(from.get(was, 0)) + 1
		var best = null
		var n := 0
		for w in from:
			if int(from[w]) > n:
				n = int(from[w])
				best = w
		if best != null:
			var src: Dictionary = units[best]
			units[k] = src.duplicate()
		else:
			units[k] = {"auto": bool(B.get("auto", true)), "overwatch": bool(B.get("overwatch", false)), "standoff": false,
				"garrison": false, "smoke": bool(B.get("smoke_moves", true))}
	return units[k]


func posted(m) -> bool:
	return _posts.has(m.get_instance_id())


func post_count(k: int) -> int:
	var n := 0
	for id in _posts:
		if int(_posts[id]["unit"]) == k:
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
		var k := key_of(m)
		if not by_unit.has(k):
			by_unit[k] = []
		by_unit[k].append(m)
	_check_posts()
	if members.is_empty():
		return
	var space = members[0].get_world_3d().direct_space_state
	for k in by_unit.keys():
		var men: Array = by_unit[k]
		unit(int(k), men)
		for m in men:
			var id: int = m.get_instance_id()
			if _posts.has(id) and int(_posts[id]["unit"]) != int(k):
				_release(id, "changed squad")
			_man_unit[id] = int(k)
		_unit_pass(int(k), men, cover, space)


# ---------------------------------------------------------------------------

func _unit_pass(k: int, men: Array, cover, space) -> void:
	var sw: Dictionary = unit(k)
	var sq = _squad_of(men)
	var order_at := _order_spot(sq)
	if _player_moved(k, order_at):
		_release_unit(k, "new order")
		if bool(sw["smoke"]) and order_at != Vector3.INF:
			_smoke_if_exposed(k, sq, _centroid(men), order_at, space)
	var threats := _threats(_centroid(men), float(B.get("threat_radius_m", 220.0)))
	if threats.is_empty():
		status[k] = "no contacts"
		picked[k] = {}
		return
	var anchor: Vector3 = order_at if order_at != Vector3.INF else _centroid(men)
	var leash := float(B.get("leash_m", 45.0))
	var want: Dictionary = sw
	if bool(sw["auto"]):
		want = _auto_pick(k, sq, men, cover, space, threats, anchor, leash)
		picked[k] = want
	else:
		picked[k] = {}
	if bool(want.get("garrison", false)):
		if _garrison(k, men, sq, cover, space, threats, anchor, leash):
			return
	var gun := []
	var rest := []
	for m in men:
		var r := str(m.get_meta("fs_role", ""))
		if r == "gunner" or r == "rifle":
			gun.append(m)
		else:
			rest.append(m)
	var parts := []
	if bool(want.get("overwatch", false)):
		var high := _score_points(_candidates(cover, anchor, leash, men, true), threats, space, "overwatch")
		if not high.is_empty():
			_assign(k, sq, gun, high, "overwatch", space, threats)
			parts.append("overwatch")
		elif bool(want.get("standoff", false)):
			rest = men
	if bool(want.get("standoff", false)):
		var who: Array = rest if bool(want.get("overwatch", false)) else men
		var far := _score_points(_candidates(cover, anchor, leash, men, false), threats, space, "standoff")
		_assign(k, sq, who, far, "standoff", space, threats)
		parts.append("standoff")
	var label := " + ".join(PackedStringArray(parts)) if not parts.is_empty() else "game AI"
	status[k] = "%s%s  %d posted" % ["AUTO: " if bool(sw["auto"]) else "", label, post_count(k)]


# AUTO: decide from the order, the ground and the enemy. Kept for at least
# auto_keep_s once chosen so the squad doesn't flip between postures.
func _auto_pick(k: int, sq, men: Array, cover, space, threats: Array, anchor: Vector3, leash: float) -> Dictionary:
	var last = picked.get(k)
	if typeof(last) == TYPE_DICTIONARY and not last.is_empty() and _t - float(_auto_t.get(k, -999.0)) < float(B.get("auto_keep_s", 20.0)):
		return last
	var pick := {"overwatch": false, "standoff": false, "garrison": false}
	var c := _centroid(men)
	var close := 0
	for t in threats:
		if t["p"].distance_to(c) < float(B.get("too_close_m", 35.0)):
			close += 1
	if close >= int(B.get("auto_close_n", 2)):
		pick["why"] = "enemy close"
	else:
		var holding: bool = sq != null and typeof(sq.get("cmd")) == TYPE_INT and int(sq.get("cmd")) == 2
		var high := _score_points(_candidates(cover, anchor, leash, men, true), threats, space, "overwatch")
		var best_high: float = float(high[0]["sees"]) if not high.is_empty() else 0.0
		if holding and high.size() >= mini(men.size(), int(B.get("garrison_min_posts", 4))):
			pick["garrison"] = true
			pick["why"] = "hold order, building in view"
		else:
			pick["overwatch"] = best_high >= float(B.get("auto_high_sees", 1.0))
			pick["standoff"] = true
			pick["why"] = "high ground" if pick["overwatch"] else "range"
	if typeof(last) != TYPE_DICTIONARY or str(last.get("why", "")) != str(pick.get("why", "")):
		_auto_t[k] = _t
	return pick


# Known enemies near the squad: live datalink tracks plus recent last-known spots.
func _threats(c: Vector3, r: float) -> Array:
	var out := []
	var keep := float(B.get("track_age_s", 20.0))
	for id in link.tracks.keys():
		var tr: Dictionary = link.tracks[id]
		var e = tr.get("body")
		if e == null or not is_instance_valid(e) or not _up(e) or not link.hostile(e):
			continue
		if link.age(e) > keep:
			continue
		var p: Vector3 = e.global_position if link.is_live(e) else tr.get("pos", e.global_position)
		if p.distance_to(c) <= r:
			out.append({"e": e, "p": p})
	out.sort_custom(func(a, b): return a["p"].distance_squared_to(c) < b["p"].distance_squared_to(c))
	return out.slice(0, int(B.get("max_threats", 10)))


# Cover points near the anchor, nearest first (deterministic: the same
# points every pass, so scores are comparable from one second to the next).
func _candidates(cover, anchor: Vector3, leash: float, men: Array, high_only: bool) -> Array:
	var list = cover.near(anchor, leash, _team_of(men[0]))
	var out := []
	if typeof(list) != TYPE_ARRAY:
		return out
	for p in list:
		if p == null:
			continue
		var pos = p.get("position")
		if typeof(pos) != TYPE_VECTOR3:
			continue
		var high: bool = _b(p.get("upper")) or _b(p.get("window")) or pos.y - anchor.y > float(B.get("high_m", 2.2))
		if high_only and not high:
			continue
		out.append({"pt": p, "pos": pos, "high": high})
	out.sort_custom(func(a, b): return a["pos"].distance_squared_to(anchor) < b["pos"].distance_squared_to(anchor))
	var cap := int(B.get("max_points", 60))
	# keep the posts our men already hold in the list
	for id in _posts:
		var hp: Vector3 = _posts[id]["pos"]
		var found := false
		for c in out.slice(0, cap):
			if c["pos"].distance_to(hp) < 0.5:
				found = true
				break
		if not found and hp.distance_to(anchor) <= leash * 1.5:
			out.push_front({"pt": _posts[id]["pt"], "pos": hp, "high": true})
	return out.slice(0, cap + _posts.size())


# Each point: how many known enemies it sees inside our reach and outside
# theirs, how high it is, how well it is covered from them.
func _score_points(pts: Array, threats: Array, space, why: String) -> Array:
	var lo := float(B.get("standoff_m", 70.0))
	var reach := float(B.get("reach_m", 150.0))
	var too_close := float(B.get("too_close_m", 35.0))
	var out := []
	for c in pts:
		var eye: Vector3 = c["pos"] + EYE
		var pt = c["pt"]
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
			if d > reach or not _clear(space, eye, tp):
				continue
			sees += 1.0 if d >= lo else 0.55
			if pt != null and pt.has_method("protection_from"):
				prot += clampf(float(pt.protection_from(t["p"])), 0.0, 1.0)
		if sees <= 0.0:
			continue
		if why == "standoff" and dmin < lo:
			continue
		var h := clampf((c["pos"].y - threats[0]["p"].y) / 10.0, 0.0, 1.0)
		var s := sees + float(B.get("height_k", 1.5)) * h + float(B.get("cover_k", 0.6)) * prot / sees - float(B.get("close_k", 1.5)) * near
		out.append({"pt": pt, "pos": c["pos"], "s": s, "sees": sees, "high": c["high"]})
	out.sort_custom(func(a, b): return a["s"] > b["s"])
	return out


func _assign(k: int, sq, who: Array, scored: Array, why: String, space, threats: Array) -> void:
	if scored.is_empty():
		return
	var taken := {}
	for id in _posts:
		taken[_key(_posts[id]["pos"])] = id
	var travel_k := float(B.get("travel_k", 0.02))
	var better := float(B.get("better_by", 1.5))
	var hold := float(B.get("hold_s", 25.0))
	for m in who:
		var id: int = m.get_instance_id()
		if _busy(m) or float(_cool.get(id, -1.0)) > _t:
			continue
		var cur_s := -1e9
		if _posts.has(id):
			var p: Dictionary = _posts[id]
			if _t - float(p["since"]) < hold or (not bool(p["arrived"]) and _t - float(p["since"]) < float(B.get("give_up_s", 40.0))):
				stats["kept"] += 1
				continue
			cur_s = _score_here(p["pos"], scored)
		var best = null
		var best_s := -1e9
		for c in scored:
			var owner = taken.get(_key(c["pos"]))
			if owner != null and int(owner) != id:
				continue
			var pt = c["pt"]
			if pt != null and pt.has_method("is_free") and owner == null and not _b(pt.is_free(m.get_node_or_null("Brain"))):
				continue
			var s: float = float(c["s"]) - travel_k * m.global_position.distance_to(c["pos"])
			if s > best_s:
				best_s = s
				best = c
		if best == null:
			continue
		if _posts.has(id):
			if best["pos"].distance_to(_posts[id]["pos"]) < 0.5 or best_s < cur_s + better:
				continue
			taken.erase(_key(_posts[id]["pos"]))
		taken[_key(best["pos"])] = id
		_go(k, sq, m, best, why, space, threats)


func _score_here(pos: Vector3, scored: Array) -> float:
	for c in scored:
		if c["pos"].distance_to(pos) < 0.5:
			return float(c["s"])
	return -2.0   # post no longer sees anything


# Picks a building (cluster of window/upper posts) and keeps it for
# building_keep_s; false when there is no building with a view.
func _garrison(k: int, men: Array, sq, cover, space, threats: Array, anchor: Vector3, leash: float) -> bool:
	var scored := _score_points(_candidates(cover, anchor, leash * 1.4, men, true), threats, space, "garrison")
	if scored.is_empty():
		status[k] = "garrison: no building with a view"
		return false
	var cell := float(B.get("building_cell_m", 12.0))
	var clusters := {}
	for c in scored:
		var ck := Vector2i(int(floor(c["pos"].x / cell)), int(floor(c["pos"].z / cell)))
		if not clusters.has(ck):
			clusters[ck] = []
		clusters[ck].append(c)
	var keep = _house.get(k)
	var best_k = null
	if keep != null and clusters.has(keep["k"]) and _t - float(keep["t"]) < float(B.get("building_keep_s", 90.0)):
		best_k = keep["k"]
	else:
		var best_v := -1e9
		var c0 := _centroid(men)
		for ck in clusters:
			var list: Array = clusters[ck]
			var v := 0.0
			for i in range(mini(list.size(), men.size())):
				v += float(list[i]["s"])
			v -= 0.01 * c0.distance_to(list[0]["pos"])
			if v > best_v:
				best_v = v
				best_k = ck
		_house[k] = {"k": best_k, "t": _t}
	var house: Array = clusters[best_k]
	var ranked := men.duplicate()
	ranked.sort_custom(func(a, b): return _role_rank(a) < _role_rank(b))
	_assign(k, sq, ranked, house, "garrison", space, threats)
	status[k] = "%sgarrison  %d/%d posted" % ["AUTO: " if bool(unit(k)["auto"]) else "", post_count(k), men.size()]
	return true


func _role_rank(m) -> int:
	match str(m.get_meta("fs_role", "")):
		"gunner": return 0
		"rifle": return 1
		"grenadier": return 2
		"drone_op": return 4
	return 3


# Move a man to a post, screening the crossing with smoke first if a known
# enemy can see the ground between.
func _go(k: int, sq, m, c: Dictionary, why: String, space, threats: Array) -> void:
	var to: Vector3 = c["pos"]
	var wait := 0.0
	if bool(unit(k)["smoke"]) and m.global_position.distance_to(to) >= float(B.get("smoke_min_m", 12.0)):
		if _exposed_route(m.global_position, to, threats, space) >= float(B.get("smoke_exposed", 0.35)):
			if _screen(k, sq, _centroid_p(threats)):
				wait = float(B.get("smoke_wait_s", 3.0))
	_posts[m.get_instance_id()] = {"m": m, "pos": to, "pt": c["pt"], "why": why, "since": _t, "arrived": false, "unit": k}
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


func _smoke_if_exposed(k: int, sq, from: Vector3, to: Vector3, space) -> void:
	if from.distance_to(to) < float(B.get("smoke_min_m", 12.0)) * 1.5:
		return
	var threats := _threats(from, float(B.get("threat_radius_m", 220.0)))
	if threats.is_empty():
		return
	if _exposed_route(from, to, threats, space) >= float(B.get("smoke_exposed", 0.35)):
		_screen(k, sq, _centroid_p(threats))


func _screen(k: int, sq, toward: Vector3) -> bool:
	if sq == null or not sq.has_method("call_screen"):
		return false
	if _t - float(_smoke_t.get(k, -999.0)) < float(B.get("smoke_cool_s", 25.0)):
		return false
	_smoke_t[k] = _t
	sq.call_screen(toward)
	stats["smokes"] += 1
	return true


# Posts end when the man is down, the post is overrun (an enemy inside
# too_close_m), or he can't get there within give_up_s.
func _check_posts() -> void:
	for id in _posts.keys():
		var p: Dictionary = _posts[id]
		var m = p["m"]
		if not is_instance_valid(m) or not _up(m):
			_posts.erase(id)
			continue
		if not bool(p["arrived"]) and m.global_position.distance_to(p["pos"]) < 2.0:
			p["arrived"] = true
		if bool(p["arrived"]) and not _threats(p["pos"], float(B.get("too_close_m", 35.0))).is_empty():
			_release(id, "overrun")
			_cool[id] = _t + float(B.get("repost_cool_s", 15.0))
			continue
		if not bool(p["arrived"]) and _t - float(p["since"]) > float(B.get("give_up_s", 40.0)):
			_release(id, "no route")
			_cool[id] = _t + float(B.get("repost_cool_s", 15.0))


func _release(id: int, _why: String) -> void:
	var p = _posts.get(id)
	_posts.erase(id)
	stats["released"] += 1
	if p != null and is_instance_valid(p["m"]):
		p["m"].remove_meta("fs_post")


func _release_unit(k: int, why: String) -> void:
	for id in _posts.keys():
		if int(_posts[id]["unit"]) == k:
			_release(id, why)


# Panel switched postures: let the game's squad AI have the men back.
func drop_unit(k: int) -> void:
	_house.erase(k)
	picked.erase(k)
	_auto_t.erase(k)
	for id in _posts.keys():
		if int(_posts[id]["unit"]) == k:
			var m = _posts[id]["m"]
			_release(id, "switched")
			var br = m.get_node_or_null("Brain") if is_instance_valid(m) else null
			if br != null and br.has_method("clear_order"):
				br.clear_order(true)
				stats["orders_cleared"] += 1


func _player_moved(k: int, at: Vector3) -> bool:
	var was = _cmd_seen.get(k)
	_cmd_seen[k] = at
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
	for m in men:
		var br = m.get_node_or_null("Brain")
		var sq = br.get("squad") if br != null else null
		if typeof(sq) == TYPE_OBJECT and sq != null and is_instance_valid(sq):
			return sq
	return null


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
