extends RefCounted
# The grenadier's precision launcher (v0.12; v0.13 loadout and fuzes).
#
# v0.13: the PGS is his main weapon. 36 rounds in 3-round magazines (one in
# the launcher, mag_reload_s to change; a part-empty mag is topped up after
# tac_reload_s without a shot). His only other gun is an M18 sidearm
# (weapons.M18) for close quarters: with a live enemy inside cqb_m he leaves
# the launcher (inside its minimum range anyway) to the pistol.
# The fuze is picked by where the enemy is (lib/datalink.gd structure_of):
#   building / bunker / post   PENETRATE: the round goes through the wall or
#                              window and bursts pen_past_m inside the room
#   trench, or behind cover    AIRBURST over him (three heights), never a
#   and hidden too long        contact burst on the cover itself
#   in the open, unseen        the best of airburst / contact, as before
# "Hidden too long": a man no Future Infantry man has had a line to for
# hidden_s who is still tracked (live from a UAV, or held in cover / a
# structure for up to hidden_stale_s) is engaged even if he isn't shooting.
#
# The squad's answer to enemies it can see but can't hit. Rifles lose to
# defilade: men lying in a trench, behind a wall or at a window only show
# themselves briefly. The launcher reaches about as far as the rifles and
# acts on what the DATALINK knows instead of waiting for a clear shot.
#
# He fires only when all of these hold (checked every period_s):
#   defilade   the enemy has a datalink ping no older than stale_s, and NO
#              Future Infantry man has a clear line to him right now
#   stalemate  he has been tracked for min_track_s and the squad is already
#              fighting him: he is pinning our men, or we fired at him within
#              engaged_s (the rifles tried and couldn't finish it)
#   effect     the fire computer finds a burst point (airburst over him,
#              higher airburst, or point detonation at the first surface on
#              the way) whose simulated fragments reach him; or, if nothing
#              reaches and he is close behind a solid wall, a breach round on
#              the wall so the rifles get a line
#   safe       no friendly (any squad) within safe_m of the burst point, and
#              the burst point at least min_range_m from the grenadier
#   ammo       rounds left, keeping reserve_air for aircraft
# Air defence comes first: an enemy helicopter within air_range_m, or an
# enemy drone closing within drone_range_m, gets an airburst at its lead
# point (same friendly-safety rule, in 3D).
#
# Sparingly: max_per_target rounds per enemy, then he is left alone for
# target_rest_s; follow_up_s between rounds on the same enemy, engage_cool_s
# before a new engagement. He stops and lases for aim_s before each round.
#
# The round: visible trail, flight time from muzzle_mps over the real-world
# distance, the game's own explosion effect (on_explosion) and structure
# damage (_damage_structures, placed walls' take_blast). Fragment damage is
# rolled here per man with a line from the burst point to his chest, so the
# AAR can show exactly what each round did (rounds_log, per man: distance, clear,
# lying, damage, downed).

const MASK := 9   # LAYER_WORLD | LAYER_ROOF: what stops fragments and rounds
const CHEST := Vector3(0.0, 1.25, 0.0)
const LOW_CHEST := Vector3(0.0, 0.35, 0.0)
const META_ROUNDS := "fs_gl_rounds"   # rounds he carries, the loaded magazine included
const META_MAG := "fs_gl_mag"         # rounds in the launcher's magazine
const META_RELOAD := "fs_gl_reload"   # _t his magazine change finishes (absent: not reloading)
const META_LAST := "fs_gl_last"       # _t of his last round (tactical reload)
const RESCUE_STATES := [7, 8, 9]

var api = null
var B: Dictionary = {}
var link = null
var tac = null
var wall = null

var stats := {"rounds": 0, "airburst": 0, "point": 0, "pen": 0, "breach": 0, "breach_opened": 0,
	"air": 0, "air_hits": 0, "enemy_hit": 0, "enemy_down": 0, "friendly_hit": 0,
	"held_unsafe": 0, "held_no_effect": 0, "held_reserve": 0, "held_cqb": 0, "dry": 0,
	"reloads": 0, "hidden_long": 0}
var rounds_log: Array = []   # one entry per round, newest last (AAR reads it)

var _t := 0.0
var _next := 0.0
var _team := -1
var _aim: Dictionary = {}    # grenadier id -> {"m", "plan", "fire_t"}
var _flight: Array = []      # rounds in the air
var _cool: Dictionary = {}   # grenadier id -> _t when he may start another engagement
var _done: Dictionary = {}   # enemy id -> {"n": rounds at him, "until": _t he is left alone until}
var _checks: Array = []      # breach follow-ups: {"e", "t"}
var _hidden: Dictionary = {} # enemy id -> _t since when no Future Infantry man has had a line to him
var _warned := {}


func setup(a, balance: Dictionary, datalink, tactics, wallshot) -> void:
	api = a
	B = balance
	link = datalink
	tac = tactics
	wall = wallshot


func reset() -> void:
	_aim.clear()
	_flight.clear()
	_cool.clear()
	_done.clear()
	_checks.clear()
	_hidden.clear()


func rounds_left(men: Array) -> int:
	var n := 0
	for m in men:
		if is_instance_valid(m) and str(m.get_meta("fs_role", "")) == "grenadier" and _up(m):
			n += _rounds(m)
	return n


func hud() -> String:
	if stats["rounds"] == 0 and _aim.is_empty():
		return ""
	var s := "GL %d fired" % int(stats["rounds"])
	if int(stats["enemy_down"]) > 0:
		s += ", %d down" % int(stats["enemy_down"])
	if int(stats["breach"]) > 0:
		s += ", breach %d/%d" % [int(stats["breach_opened"]), int(stats["breach"])]
	if not _aim.is_empty():
		s += " (lasing)"
	return s


# Panel text for these men's grenadiers: "PGS 2/3, 26 rds" or "PGS reloading, 24 rds".
func rounds_text(men: Array) -> String:
	var parts := []
	for m in men:
		if not is_instance_valid(m) or str(m.get_meta("fs_role", "")) != "grenadier" or not _up(m):
			continue
		if m.has_meta(META_RELOAD):
			parts.append("PGS reloading, %d rds" % _rounds(m))
		else:
			parts.append("PGS %d/%d, %d rds" % [_mag(m), _mag_size(), _rounds(m)])
	return ", ".join(PackedStringArray(parts))


func tick(delta: float, members: Array, team: int) -> void:
	_t += delta
	_team = team
	_fly(delta)
	_run_checks(members)
	_run_aims(delta)
	_next -= delta
	if _next > 0.0 or members.is_empty():
		return
	_next = float(B.get("period_s", 0.5))
	var space = members[0].get_world_3d().direct_space_state
	var friends := _friendlies()
	for m in members:
		if str(m.get_meta("fs_role", "")) != "grenadier" or not _up(m):
			continue
		if not m.has_meta(META_ROUNDS):
			m.set_meta(META_ROUNDS, int(B.get("rounds", 36)))
			m.set_meta(META_MAG, mini(_mag_size(), _rounds(m)))
		var id: int = m.get_instance_id()
		if _aim.has(id):
			continue
		if _reloading(m):
			continue
		if _rounds(m) <= 0:
			continue
		if float(_cool.get(id, -1.0)) > _t or not _free(m):
			continue
		if _close_fight(m):
			stats["held_cqb"] += 1
			continue   # sidearm range: the M18 is his gun now
		var plan := _air_plan(space, m, friends)
		if plan.is_empty():
			if _rounds(m) <= int(B.get("reserve_air", 2)):
				if _ground_plan(space, m, friends, members, true).size() > 0:
					stats["held_reserve"] += 1
				continue
			plan = _ground_plan(space, m, friends, members, false)
		if plan.is_empty():
			_tac_reload(m)
			continue
		_aim[id] = {"m": m, "plan": plan, "fire_t": _t + float(B.get("aim_s", 0.8))}
		_hold_others(m, float(B.get("aim_s", 0.8)) + 0.5)


# ---------------------------------------------------------------------------
# Magazine

func _mag_size() -> int:
	return maxi(1, int(B.get("mag_size", 3)))


func _mag(m) -> int:
	return int(m.get_meta(META_MAG, mini(_mag_size(), _rounds(m))))


# True while his magazine change runs. An empty launcher with rounds left
# starts one; a finished one loads min(mag_size, rounds carried).
func _reloading(m) -> bool:
	if m.has_meta(META_RELOAD):
		if _t < float(m.get_meta(META_RELOAD)):
			return true
		m.remove_meta(META_RELOAD)
		m.set_meta(META_MAG, mini(_mag_size(), _rounds(m)))
		return false
	if _mag(m) <= 0 and _rounds(m) > 0:
		_start_reload(m)
		return true
	return false


func _start_reload(m) -> void:
	m.set_meta(META_RELOAD, _t + float(B.get("mag_reload_s", 4.0)))
	stats["reloads"] += 1


# A part-empty magazine is changed for a full one once he has had
# tac_reload_s without a round and no enemy inside cqb_m.
func _tac_reload(m) -> void:
	if _mag(m) >= _mag_size() or _rounds(m) <= _mag(m) or m.has_meta(META_RELOAD):
		return
	if _t - float(m.get_meta(META_LAST, -INF)) < float(B.get("tac_reload_s", 8.0)) or _close_fight(m):
		return
	_start_reload(m)


# A live enemy inside cqb_m of him: pistol range, and inside the launcher's
# own minimum range.
func _close_fight(m) -> bool:
	var r: float = float(B.get("cqb_m", 12.0))
	var r2 := r * r
	var mp: Vector3 = m.global_position
	for id in link.tracks.keys():
		var tr: Dictionary = link.tracks[id]
		if link.now - float(tr["t"]) > link.live_s() or not _up(tr["body"]):
			continue
		if mp.distance_squared_to(tr["body"].global_position) <= r2:
			return true
	return false


# ---------------------------------------------------------------------------
# Air defence

func _air_plan(space, m, friends: Array) -> Dictionary:
	var g = api.get_game()
	if g == null:
		return {}
	var from: Vector3 = _muzzle(m)
	var best := {}
	var best_d := INF
	var air_r: float = float(B.get("air_range_m", 106.0))
	var vl = g.get("vehicles")
	if typeof(vl) == TYPE_ARRAY:
		for v in vl:
			if typeof(v) != TYPE_OBJECT or not is_instance_valid(v) or _b(v.get("dead")):
				continue
			if _team_of(v) == _team or _team_of(v) < 0:
				continue
			var heli = v.get("heli")
			if typeof(heli) != TYPE_OBJECT or heli == null:
				continue
			var p: Vector3 = v.air_centre() if v.has_method("air_centre") else v.global_position + Vector3(0.0, 2.0, 0.0)
			var d := from.distance_to(p)
			if d <= air_r and d < best_d:
				best_d = d
				best = {"kind": "air", "obj": v, "heli": true, "p": p, "vel": _vel_of(v)}
	var dr_r: float = float(B.get("drone_range_m", 35.0))
	var dl = g.get("drones")
	if typeof(dl) == TYPE_ARRAY:
		for dr in dl:
			if typeof(dr) != TYPE_OBJECT or not is_instance_valid(dr) or not _b(dr.get("live")):
				continue
			if _team_of(dr) == _team or _team_of(dr) < 0 or _b(dr.get("_wreck")):
				continue
			if dr.has_method("flying") and not _b(dr.flying()):
				continue
			var p: Vector3 = dr.global_position
			if p.y < m.global_position.y + 1.5:
				continue   # on the ground or landing: not an air shot
			var d := from.distance_to(p)
			if d > dr_r or d >= best_d:
				continue
			var vel := _vel_of(dr)
			var closing: bool = vel.dot(m.global_position - p) > 0.0 or d <= dr_r * 0.5
			if not closing:
				continue
			best_d = d
			best = {"kind": "air", "obj": dr, "heli": false, "p": p, "vel": vel}
	if best.is_empty():
		return {}
	var tof := _tof(best_d)
	var at: Vector3 = best["p"] + (best["vel"] as Vector3) * tof
	if not _clear(space, from, at):
		return {}
	if _near_friend(at, friends, float(B.get("air_safe_m", 8.0)), m) < INF:
		stats["held_unsafe"] += 1
		return {}
	best["at"] = at
	best["mode"] = "air"
	return best


# ---------------------------------------------------------------------------
# Ground: defilade and breach

func _ground_plan(space, m, friends: Array, members: Array, dry_run: bool) -> Dictionary:
	var from: Vector3 = _muzzle(m)
	var mp: Vector3 = m.global_position
	var r_point: float = float(B.get("range_point_m", 76.0))
	var r_area: float = float(B.get("range_area_m", 106.0))
	var r_min: float = float(B.get("min_range_m", 10.0))
	var stale: float = float(B.get("stale_s", 4.0))
	var hidden_stale: float = float(B.get("hidden_stale_s", 12.0))
	var hidden_s: float = float(B.get("hidden_s", 8.0))
	var min_track: float = float(B.get("min_track_s", 6.0))
	var engaged: float = float(B.get("engaged_s", 12.0))
	var best := {}
	var best_score := 0.0
	var unsafe := false
	var no_effect := false
	for id in _hidden.keys():
		if not link.tracks.has(id):
			_hidden.erase(id)
	for id in link.tracks.keys():
		var tr: Dictionary = link.tracks[id]
		var e = tr["body"]
		if not _up(e) or not link.hostile(e):
			continue
		var age: float = link.now - float(tr["t"])
		# a man held in cover or a structure stays a target longer than one
		# last seen in the open (he is still there, hunkered)
		var held: bool = str(tr.get("hold", "")) in ["cover", "struct"]
		if age > (hidden_stale if held else stale) or link.now - float(tr.get("first", tr["t"])) < min_track:
			continue
		var dn = _done.get(id)
		if dn != null and float(dn["until"]) > _t and int(dn["n"]) >= int(B.get("max_per_target", 3)):
			continue
		var pos: Vector3 = tr["pos"]
		var d := mp.distance_to(pos)
		if d < r_min or d > r_area:
			continue
		var place := _place_of(e, pos, tr)
		var seen := _anyone_sees(space, members, e)
		if seen:
			_hidden.erase(id)
		elif not _hidden.has(id):
			_hidden[id] = _t
		var hidden_long: bool = not seen and _t - float(_hidden.get(id, _t)) >= hidden_s
		if age > stale and not hidden_long:
			continue   # an old held track is only worth a round once he has stayed hidden
		var pinning: bool = tac != null and tac._pinners.has(id) and float(tac._pinners[id]["until"]) > tac._t
		var fought: bool = tac != null and tac._hit_on.has(id) and tac._t - float(tac._hit_on[id]) <= engaged
		if not (pinning or fought or hidden_long):
			continue
		var inside: bool = place == "building" or place == "post"
		if seen and not inside:
			continue   # a rifle has a line: their job, not ours (a man at a window still gets a round through it)
		var pick := {}
		if inside:
			pick = _pen_plan(space, from, e, pos, friends)
			if bool(pick.get("unsafe", false)):
				unsafe = true
		if typeof(pick.get("at")) != TYPE_VECTOR3:
			# in a trench or kept hidden behind cover: over him, never into the cover
			var air_only: bool = place == "trench" or held or hidden_long
			pick = _best_burst(space, m, from, e, pos, friends, air_only)
		if bool(pick.get("unsafe", false)):
			unsafe = true
		if typeof(pick.get("at")) != TYPE_VECTOR3:
			var br := _breach(space, m, from, e, pos, friends)
			if br.is_empty():
				no_effect = true
				continue
			pick = br
		elif d > r_point and int(pick["n"]) < 2 and not hidden_long and not inside:
			continue   # beyond point range: only a group (or a man dug in) is worth a round
		var score: float = float(pick["effect"]) * (2.0 if pinning else 1.0) * (1.5 if hidden_long or inside else 1.0)
		pick["hidden_long"] = hidden_long
		pick["place"] = place
		if score > best_score:
			best_score = score
			pick["e"] = e
			pick["eid"] = id
			pick["kind"] = "ground"
			best = pick
	if best.is_empty() and not dry_run:
		if unsafe:
			stats["held_unsafe"] += 1
		elif no_effect:
			stats["held_no_effect"] += 1
	return best


# Tries an airburst over him, a higher airburst and a direct burst at his
# chest; each flies until the first surface on the way. Keeps the burst with
# the best simulated effect on every tracked enemy near it.
func _best_burst(space, _m, from: Vector3, e, pos: Vector3, friends: Array, air_only: bool = false) -> Dictionary:
	var out := {"at": null, "effect": 0.0, "n": 0}
	var r_min: float = float(B.get("min_range_m", 10.0))
	var safe: float = float(B.get("safe_m", 10.0))
	var aims := [pos + Vector3(0.0, float(B.get("burst_h", 1.2)), 0.0),
		pos + Vector3(0.0, float(B.get("burst_high_h", 2.2)), 0.0),
		pos + Vector3(0.0, float(B.get("burst_top_h", 3.2)), 0.0)]
	if not air_only:
		aims.append(pos + _chest(e))
	for aim in aims:
		var at: Vector3 = aim
		var mode := "airburst"
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, aim, MASK))
		if not hit.is_empty():
			if air_only:
				continue   # the line to that height hits the cover: try higher
			var dir: Vector3 = (aim - from).normalized()
			at = (hit["position"] as Vector3) - dir * 0.3
			mode = "point"
		if from.distance_to(at) < r_min:
			continue
		if _near_friend(at, friends, safe, null) < INF:
			out["unsafe"] = true
			continue
		var eff := _expect(space, at, aim.y - pos.y)
		if float(eff[0]) > float(out["effect"]):
			out = {"at": at, "effect": eff[0], "n": eff[1], "mode": mode}
	if typeof(out.get("at")) == TYPE_VECTOR3 and float(out["effect"]) < float(B.get("min_effect", 0.3)):
		return {"at": null, "effect": 0.0, "n": 0, "unsafe": out.get("unsafe", false)}
	return out


# Expected hits from a burst at `at` on the enemies the datalink knows,
# at their tracked positions: [sum of hit chances, men with >= 0.2].
func _expect(space, at: Vector3, burst_h: float) -> Array:
	var sum := 0.0
	var n := 0
	var frag_r: float = float(B.get("frag_r", 9.0))
	var stale: float = float(B.get("stale_s", 4.0))
	var hidden_stale: float = float(B.get("hidden_stale_s", 12.0))
	for id in link.tracks.keys():
		var tr: Dictionary = link.tracks[id]
		var e = tr["body"]
		var held: bool = str(tr.get("hold", "")) in ["cover", "struct"]
		if not _up(e) or link.now - float(tr["t"]) > (hidden_stale if held else stale):
			continue
		var c: Vector3 = (tr["pos"] as Vector3) + _chest(e)
		var d := at.distance_to(c)
		if d > frag_r:
			continue
		var p := _hit_p(d, _clear(space, at, c), _lying(e), burst_h)
		sum += p
		if p >= 0.2:
			n += 1
	return [sum, n]


# Where he is: "building", "post" (bunker, tower, nest, fort, pit, FOB),
# "trench" or "open" (lib/datalink.gd structure keys b / p / t).
func _place_of(e, pos: Vector3, tr: Dictionary) -> String:
	var k := ""
	if link.has_method("structure_of"):
		k = str(link.structure_of(e, pos))
	elif str(tr.get("hold", "")) == "struct":
		return "building"
	match k.substr(0, 1):
		"b": return "building"
		"p": return "post"
		"t": return "trench"
	return "open"


# Penetrating burst for a man in a building or post: the round goes through
# the first wall (or window) on its way to him and the delay fuze bursts it
# pen_past_m inside, so the room takes the fragments the wall would have
# stopped. A clear line (a window): it bursts just short of him. Tried at his
# chest and at the room's mid-height, keeps the better.
func _pen_plan(space, from: Vector3, e, pos: Vector3, friends: Array) -> Dictionary:
	var out := {"at": null, "effect": 0.0, "n": 0}
	var r_min: float = float(B.get("min_range_m", 10.0))
	var past: float = float(B.get("pen_past_m", 1.2))
	var depth: float = float(B.get("pen_depth_m", 6.0))
	for aim in [pos + _chest(e), pos + Vector3(0.0, float(B.get("pen_room_h", 1.5)), 0.0)]:
		var dir: Vector3 = (aim - from).normalized()
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, aim, MASK))
		var at: Vector3
		var entry = null
		if hit.is_empty():
			at = aim - dir * 0.6
		else:
			var hp: Vector3 = hit["position"]
			var behind := hp.distance_to(aim)
			if behind > depth:
				continue   # more than one room away: that wall isn't his
			at = hp + dir * minf(past, maxf(0.3, behind - 0.3))
			entry = hp
		if from.distance_to(at) < r_min:
			continue
		if _near_friend(at, friends, float(B.get("safe_m", 10.0)), null) < INF:
			out["unsafe"] = true
			continue
		var eff := _expect(space, at, 1.2)
		if float(eff[0]) > float(out["effect"]):
			out = {"at": at, "effect": eff[0], "n": eff[1], "mode": "pen", "entry": entry,
				"collider": hit.get("collider") if not hit.is_empty() else null}
	if typeof(out.get("at")) == TYPE_VECTOR3 and float(out["effect"]) < float(B.get("min_effect", 0.3)):
		return {"at": null, "effect": 0.0, "n": 0, "unsafe": out.get("unsafe", false)}
	return out


# A solid wall close in front of him: knock a hole so the rifles have a line.
func _breach(space, _m, from: Vector3, e, pos: Vector3, friends: Array) -> Dictionary:
	if not _b(B.get("breach", true)):
		return {}
	var c: Vector3 = pos + _chest(e)
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, c, MASK))
	if hit.is_empty():
		return {}
	var hp: Vector3 = hit["position"]
	if hp.distance_to(c) > float(B.get("breach_behind_m", 5.0)):
		return {}
	if from.distance_to(hp) < float(B.get("min_range_m", 10.0)):
		return {}
	if _near_friend(hp, friends, float(B.get("safe_m", 10.0)), null) < INF:
		return {}
	var dir: Vector3 = (c - from).normalized()
	return {"at": hp - dir * 0.1, "effect": float(B.get("breach_value", 0.35)), "n": 1, "mode": "breach",
		"collider": hit.get("collider")}


# ---------------------------------------------------------------------------
# Aim, launch, flight, burst

func _run_aims(delta: float) -> void:
	for id in _aim.keys():
		var a: Dictionary = _aim[id]
		var m = a["m"]
		var plan: Dictionary = a["plan"]
		if not _up(m) or not _free(m) or _rounds(m) <= 0:
			_aim.erase(id)
			continue
		var at: Vector3 = plan["at"]
		if plan["kind"] == "air":
			var o = plan["obj"]
			if not is_instance_valid(o) or _b(o.get("dead")) or (o.get("live") != null and not _b(o.get("live"))):
				_aim.erase(id)
				continue
			var p: Vector3 = o.air_centre() if o.has_method("air_centre") else o.global_position
			at = p + _vel_of(o) * _tof(_muzzle(m).distance_to(p))
			plan["at"] = at
		if m.has_method("hold_aim"):
			m.hold_aim(at, delta)
		if _t < float(a["fire_t"]):
			continue
		_aim.erase(id)
		_launch(m, plan)


func _launch(m, plan: Dictionary) -> void:
	var from: Vector3 = _muzzle(m)
	var at: Vector3 = plan["at"]
	var d := from.distance_to(at)
	m.set_meta(META_ROUNDS, _rounds(m) - 1)
	m.set_meta(META_MAG, maxi(0, _mag(m) - 1))
	m.set_meta(META_LAST, _t)
	stats["rounds"] += 1
	if plan.get("hidden_long", false):
		stats["hidden_long"] += 1
	if _rounds(m) <= 0:
		stats["dry"] += 1
	if plan["kind"] == "air":
		stats["air"] += 1
	else:
		stats[str(plan["mode"])] = int(stats.get(str(plan["mode"]), 0)) + 1
		var eid: int = int(plan["eid"])
		var dn: Dictionary = _done.get(eid, {"n": 0, "until": 0.0})
		if float(dn["until"]) <= _t:
			dn = {"n": 0, "until": 0.0}
		dn["n"] = int(dn["n"]) + 1
		dn["until"] = _t + float(B.get("target_rest_s", 20.0))
		_done[eid] = dn
	var id: int = m.get_instance_id()
	var again: bool = plan["kind"] == "ground" and int(_done[int(plan["eid"])]["n"]) < int(B.get("max_per_target", 3))
	_cool[id] = _t + float(B.get("follow_up_s", 2.5) if again else B.get("engage_cool_s", 8.0))
	var g = api.get_game()
	var dir: Vector3 = (at - from).normalized()
	if g != null and g.has_method("spawn_gun_smoke"):
		g.spawn_gun_smoke(from, dir, 3, 0.6, 1.5, Color(0.82, 0.82, 0.8, 0.55))
	_flight.append({"m": m, "from": from, "at": at, "t0": _t, "tof": _tof(d), "plan": plan,
		"puff": 0.0, "dist": d, "team": _team})


func _fly(delta: float) -> void:
	if _flight.is_empty():
		return
	var g = api.get_game()
	var i := 0
	while i < _flight.size():
		var f: Dictionary = _flight[i]
		var k: float = clampf((_t - float(f["t0"])) / float(f["tof"]), 0.0, 1.0)
		var from: Vector3 = f["from"]
		var to: Vector3 = f["at"]
		var p: Vector3 = from.lerp(to, k) + Vector3(0.0, 4.0 * k * (1.0 - k) * float(f["dist"]) * float(B.get("arc_k", 0.06)), 0.0)
		f["puff"] = float(f["puff"]) - delta
		if float(f["puff"]) <= 0.0 and g != null and g.has_method("spawn_trail_puff"):
			f["puff"] = 0.05
			g.spawn_trail_puff(p, 0.1, Color(0.85, 0.85, 0.82, 0.5), 0.7)
		if k >= 1.0:
			_flight.remove_at(i)
			_burst(f)
			continue
		i += 1


func _burst(f: Dictionary) -> void:
	var g = api.get_game()
	var m = f["m"]
	var plan: Dictionary = f["plan"]
	var at: Vector3 = f["at"]
	var air: bool = plan["kind"] == "air"
	# fire-control error: laser range and fuze timing, grows with distance
	var err: float = float(B.get("err_k", 0.015)) * float(f["dist"])
	if plan["mode"] == "pen":
		# aimed at a wall it hits: the error is the delay fuze along the line
		# (a short burst goes off in the wall, a long one deeper in the room)
		var line: Vector3 = (at - (f["from"] as Vector3)).normalized()
		at += line * randfn(0.0, err * float(B.get("pen_err_k", 0.4)))
	elif plan["mode"] != "breach":
		at += Vector3(randfn(0.0, err), randfn(0.0, err * 0.4), randfn(0.0, err))
	if g == null or not is_instance_valid(g):
		return
	var space = g.get_world_3d().direct_space_state
	var entry := {"t": snappedf(link.now, 0.01), "mode": plan["mode"], "range_m": snappedf(float(f["dist"]), 0.1),
		"at": [snappedf(at.x, 0.1), snappedf(at.y, 0.1), snappedf(at.z, 0.1)], "men": []}
	_fx(g, at, air or plan["mode"] == "airburst", int(f["team"]))
	if air:
		_air_hit(plan, m, at, float(f["dist"]), entry)
	if plan["mode"] == "breach":
		_breach_wall(g, plan, at, entry)
	elif plan["mode"] == "pen" and typeof(plan.get("entry")) == TYPE_VECTOR3:
		_pen_hole(g, plan, entry)
	var ground_y := at.y
	var gh: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.2, at + Vector3.DOWN * 6.0, MASK))
	if not gh.is_empty():
		ground_y = (gh["position"] as Vector3).y
	_frag(space, at, at.y - ground_y, m, entry)
	rounds_log.append(entry)
	if rounds_log.size() > 60:
		rounds_log.pop_front()


func _frag(space, at: Vector3, burst_h: float, shooter, entry: Dictionary) -> void:
	var frag_r: float = float(B.get("frag_r", 9.0))
	var lethal_r: float = float(B.get("lethal_r", 3.0))
	var supp_r: float = float(B.get("suppress_r", 14.0))
	var dl: Array = B.get("dmg_lethal", [55.0, 110.0])
	var df: Array = B.get("dmg_frag", [8.0, 30.0])
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or _b(s.get("dead")) or _b(s.get("retired")):
			continue
		var c: Vector3 = s.global_position + _chest(s)
		var d := at.distance_to(c)
		if d > supp_r:
			continue
		var clear := _clear(space, at, c)
		var friend: bool = _team_of(s) == _team
		if not friend and s.has_method("add_suppression"):
			s.add_suppression(float(B.get("suppress", 0.6)) * (1.0 - d / supp_r))
		if d > frag_r:
			continue
		var was_down: bool = _b(s.get("downed"))
		var dmg := 0.0
		if randf() < _hit_p(d, clear, _lying(s), burst_h):
			dmg = randf_range(float(dl[0]), float(dl[1])) if d <= lethal_r else randf_range(float(df[0]), float(df[1]))
			if s.has_method("take_damage"):
				s.take_damage(dmg, shooter if is_instance_valid(shooter) else null)
		var down_now: bool = _b(s.get("downed")) or _b(s.get("dead"))
		if dmg > 0.0:
			stats["friendly_hit" if friend else "enemy_hit"] += 1
			if not friend and down_now and not was_down:
				stats["enemy_down"] += 1
		entry["men"].append({"team": _team_of(s), "d": snappedf(d, 0.1), "clear": clear, "lying": _lying(s),
			"dmg": snappedf(dmg, 0.1), "downed": down_now})


# Chance a man at distance d (burst to chest) is hit. Airbursts (burst_h over
# airburst_min_h) come down into trenches: lying gives little cover from them.
func _hit_p(d: float, clear: bool, lying: bool, burst_h: float) -> float:
	if not clear:
		return 0.0
	var lethal_r: float = float(B.get("lethal_r", 3.0))
	var frag_r: float = float(B.get("frag_r", 9.0))
	var p := 0.0
	if d <= lethal_r:
		p = float(B.get("p_lethal", 0.8))
	elif d <= frag_r:
		var k := 1.0 - (d - lethal_r) / maxf(0.1, frag_r - lethal_r)
		p = float(B.get("p_frag", 0.3)) * k * k
	if lying:
		p *= float(B.get("lying_k_air", 0.9)) if burst_h >= float(B.get("airburst_min_h", 0.8)) else float(B.get("lying_k_ground", 0.45))
	return p


func _air_hit(plan: Dictionary, m, at: Vector3, dist: float, entry: Dictionary) -> void:
	var o = plan["obj"]
	if not is_instance_valid(o) or _b(o.get("dead")):
		return
	var p: Vector3 = o.air_centre() if o.has_method("air_centre") else o.global_position
	var miss := p.distance_to(at)
	var heli: bool = bool(plan["heli"])
	var reach: float = float(B.get("air_burst_r", 4.0))
	var chance: float = float(B.get("heli_hit_p", 0.45) if heli else B.get("drone_hit_p", 0.75))
	chance *= clampf(1.0 - miss / reach, 0.0, 1.0) * (1.0 - 0.4 * clampf(dist / float(B.get("air_range_m", 106.0)), 0.0, 1.0))
	var hit := randf() < chance
	entry["air"] = {"heli": heli, "miss_m": snappedf(miss, 0.1), "p": snappedf(chance, 0.01), "hit": hit}
	if not hit:
		return
	stats["air_hits"] += 1
	var dir: Vector3 = (p - at).normalized() if miss > 0.01 else Vector3.DOWN
	if heli:
		var mx: float = float(o.max_hp()) if o.has_method("max_hp") else 300.0
		var amount: float = mx * float(B.get("heli_dmg_frac", 0.2))
		if o.has_method("take_blast"):
			o.take_blast(amount, at, false, dir, Vector3.ZERO)
			entry["air"]["dmg"] = snappedf(amount, 0.1)
		return
	# drones: the game's own ways of losing one, first that exists
	if o.has_method("flak_hit"):
		o.flak_hit(dir * 30.0)
		entry["air"]["via"] = "flak_hit"
	elif o.has_method("take_round"):
		o.take_round(m if is_instance_valid(m) else null)
		entry["air"]["via"] = "take_round"
	elif o.has_method("_shot_down"):
		o._shot_down(m if is_instance_valid(m) else null, dir, "airburst")
		entry["air"]["via"] = "_shot_down"
	else:
		_warn("drone", "future_soldier: grenadier hit a drone (%s) with no known damage method." % str(o.get_script()))


func _breach_wall(g, plan: Dictionary, at: Vector3, entry: Dictionary) -> void:
	var r: float = float(B.get("breach_radius_m", 1.0))
	var pw: float = float(B.get("breach_power", 4.0))
	var via := []
	var col = plan.get("collider")
	var n = col
	for _i in 4:   # placed walls (wall_net.gd): take_blast(at, radius, power)
		if typeof(n) != TYPE_OBJECT or n == null or not is_instance_valid(n):
			break
		if n.has_method("demolish") and n.has_method("take_blast"):
			n.take_blast(at, r, pw)
			via.append("wall_net")
			break
		n = n.get_parent() if n is Node else null
	if g.has_method("_damage_structures"):
		g._damage_structures(at, r, pw)
		via.append("structures")
	entry["breach"] = via
	var e = plan.get("e")
	if is_instance_valid(e):
		_checks.append({"e": e, "t": _t + float(B.get("breach_check_s", 0.8))})


# A penetrating round's way in: a small hole where it went through the wall
# (the burst itself is inside).
func _pen_hole(g, plan: Dictionary, entry: Dictionary) -> void:
	var at: Vector3 = plan["entry"]
	var r: float = float(B.get("pen_hole_r_m", 0.5))
	var pw: float = float(B.get("pen_power", 2.0))
	var n = plan.get("collider")
	for _i in 4:
		if typeof(n) != TYPE_OBJECT or n == null or not is_instance_valid(n):
			break
		if n.has_method("demolish") and n.has_method("take_blast"):
			n.take_blast(at, r, pw)
			break
		n = n.get_parent() if n is Node else null
	if g.has_method("_damage_structures"):
		g._damage_structures(at, r, pw)
	entry["pen_entry"] = [snappedf(at.x, 0.1), snappedf(at.y, 0.1), snappedf(at.z, 0.1)]


# After a breach round: did any of our men get a line to him?
func _run_checks(members: Array) -> void:
	if _checks.is_empty() or members.is_empty():
		return
	var space = members[0].get_world_3d().direct_space_state
	var i := 0
	while i < _checks.size():
		var c: Dictionary = _checks[i]
		if _t < float(c["t"]):
			i += 1
			continue
		_checks.remove_at(i)
		if _up(c["e"]) and _anyone_sees(space, members, c["e"]):
			stats["breach_opened"] += 1


func _fx(g, at: Vector3, air: bool, team: int) -> void:
	if not _b(B.get("game_fx", true)) or not g.has_method("on_explosion"):
		return
	var fx: Dictionary = B.get("fx", {})
	g.on_explosion(at, team, Vector3.UP, float(fx.get("size", 0.6)), int(fx.get("kind", 0)),
		float(fx.get("sound_db", 0.0)), false, air, randi(), false, Color(1.0, 0.8, 0.55), false)


# ---------------------------------------------------------------------------
# Helpers

# Keeps the rifle layers off him while he lases, so he doesn't swap to the
# carbine mid-aim.
func _hold_others(m, secs: float) -> void:
	var id: int = m.get_instance_id()
	if tac != null:
		tac._cool["%d:burst" % id] = tac._t + secs
	if wall != null:
		wall._cool[id] = wall._t + secs


func _anyone_sees(space, members: Array, e) -> bool:
	var c: Vector3 = e.global_position + _chest(e)
	var near := []
	for m in members:
		if _up(m):
			near.append([m.global_position.distance_squared_to(c), m])
	near.sort_custom(func(x, y): return x[0] < y[0])
	for i in mini(int(B.get("los_checks", 6)), near.size()):
		var m = near[i][1]
		if _clear(space, m.global_position + Vector3(0.0, 1.5 if not _lying(m) else 0.4, 0.0), c):
			return true
	return false


func _free(m) -> bool:
	if not _up(m):
		return false
	for k in ["reloading", "throwing", "firing_rpg", "being_dragged"]:
		if _b(m.get(k)):
			return false
	var hull = m.get("hull_body")
	if typeof(hull) == TYPE_OBJECT and hull != null:
		return false
	if m.velocity.length() > float(B.get("max_move_mps", 1.2)):
		return false   # he stops to lase
	var br = m.get_node_or_null("Brain")
	var st = br.get("state") if br != null else null
	if typeof(st) == TYPE_INT and RESCUE_STATES.has(int(st)):
		return false
	if wall != null and wall._bursts.has(m.get_instance_id()):
		return false
	return true


func _friendlies() -> Array:
	var out := []
	for s in api.get_soldiers():
		if typeof(s) == TYPE_OBJECT and is_instance_valid(s) and _team_of(s) == _team and not _b(s.get("dead")) and not _b(s.get("retired")):
			out.append(s)
	return out


# Distance from p to the nearest friendly inside r (INF if none). `skip` is
# left out (the grenadier himself for air shots, whose min range covers him).
func _near_friend(p: Vector3, friends: Array, r: float, skip) -> float:
	var best := INF
	for s in friends:
		if skip != null and is_same(s, skip):
			continue
		var d: float = (s.global_position + Vector3(0.0, 1.0, 0.0)).distance_to(p)
		if d <= r and d < best:
			best = d
	return best


func _muzzle(m) -> Vector3:
	return m.global_position + Vector3(0.0, 1.45 if not _lying(m) else 0.4, 0.0)


# Flight time from the real-world distance (game metres / range_scale).
func _tof(game_m: float) -> float:
	var real_m: float = game_m / maxf(0.01, float(B.get("range_scale", 0.1515)))
	return clampf(real_m / maxf(1.0, float(B.get("muzzle_mps", 210.0))), 0.25, 4.0)


func _vel_of(o) -> Vector3:
	if o.has_method("velocity_now"):
		var v = o.velocity_now()
		if typeof(v) == TYPE_VECTOR3:
			return v
	var v2 = o.get("velocity")
	if typeof(v2) == TYPE_VECTOR3:
		return v2
	var v3 = o.get("_vel")
	if typeof(v3) == TYPE_VECTOR3:
		return v3
	if typeof(v3) == TYPE_ARRAY and v3.size() == 3:
		return Vector3(float(v3[0]), float(v3[1]), float(v3[2]))
	return Vector3.ZERO


func _rounds(m) -> int:
	return int(m.get_meta(META_ROUNDS, int(B.get("rounds", 36))))


func _clear(space, a: Vector3, b: Vector3) -> bool:
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, MASK)).is_empty()


func _chest(b) -> Vector3:
	return LOW_CHEST if _lying(b) else CHEST


func _lying(b) -> bool:
	if b == null or not is_instance_valid(b):
		return false
	var pr = b.get("prone")
	if typeof(pr) == TYPE_OBJECT and pr != null and pr.has_method("lying"):
		return _b(pr.lying())
	return false


func _team_of(o) -> int:
	var t = o.get("team")
	return int(t) if typeof(t) == TYPE_INT else -99


func _up(o) -> bool:
	if o == null or typeof(o) != TYPE_OBJECT or not is_instance_valid(o):
		return false
	return not (_b(o.get("dead")) or _b(o.get("downed")) or _b(o.get("retired")))


func _b(v) -> bool:
	return typeof(v) == TYPE_BOOL and v


func _warn(k: String, msg: String) -> void:
	if _warned.has(k):
		return
	_warned[k] = true
	api.log_warn(msg)
