extends RefCounted
# Enemies see and shoot at the Thunder (v0.15). The game's own AI only aims
# at what is in game.vehicles; the Thunder is the mod's own aircraft, so this
# plays the enemy's side for it, with the weapons the game turns on its own
# helicopters: mainly explosives.
#
#   spotting  an enemy soldier or vehicle sees a Thunder with a clear line
#             from his eyes within spot_m (more when it is low: low_spot_k
#             below low_agl_m). He reacts after react_s (random in range).
#   sam       MANPADS gunners (soldier kind 13): homing missile, sam_range_m,
#             sam_ammo each, sam_cool_s between shots
#   rpg       rocket men (kind 5): unguided, only inside rpg_range_m
#   flak      vehicles with an AA mount (zu / aad / flak guns): air bursts
#             round the Thunder, error flak_err_m, damage inside flak_r_m
#   mg        gunners (kind 1) and vehicle MGs: short bursts, small damage,
#             hit odds falling with range. Not explosive, a minor threat.
# Each kind tries at most once per try_every_s per shooter, with odds per
# try (balance: *_odds). Projectiles: lib/thunder_incoming.gd.

const MASK_LOS := 9
const K_LMG := 1
const K_ROCKET := 5
const K_MANPADS := 13

var api = null
var B: Dictionary = {}
var ctl = null
var Proj = null

var stats := {"sam": 0, "rpg": 0, "flak": 0, "mg": 0, "hits": 0}
var _t := 0.0
var _list_t := 0.0
var _men: Array = []
var _hulls: Array = []
var _seen: Dictionary = {}     # "shooter id:thunder id" -> time he can fire from
var _next: Dictionary = {}     # shooter id -> next try
var _ammo: Dictionary = {}     # shooter id -> SAMs left
var _clock := 0.0
var _warned: Dictionary = {}   # thunder id -> clock of the last SAM warning


func setup(a, cfg: Dictionary, controller, proj_script) -> void:
	api = a
	B = cfg
	ctl = controller
	Proj = proj_script


func reset() -> void:
	_seen.clear()
	_next.clear()
	_ammo.clear()
	_men.clear()
	_hulls.clear()


func tick(delta: float, bodies: Array, team: int) -> void:
	_clock += delta
	_list_t -= delta
	if _list_t <= 0.0:
		_list_t = 1.0
		_refresh(team)
	_t -= delta
	if _t > 0.0:
		return
	_t = float(B.get("try_every_s", 0.5))
	var space = null
	for b in bodies:
		if not is_instance_valid(b) or not b.flying():
			continue
		if space == null:
			space = b.get_world_3d().direct_space_state
		for s in _men:
			if is_instance_valid(s):
				_consider(space, s, _soldier_role(s), b, team)
		for v in _hulls:
			if is_instance_valid(v):
				_consider(space, v, _hull_role(v), b, team)


func _refresh(team: int) -> void:
	_men.clear()
	for s in api.get_soldiers():
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s):
			continue
		var t = s.get("team")
		if typeof(t) != TYPE_INT or int(t) == team or not _up(s):
			continue
		if _soldier_role(s) != "":
			_men.append(s)
	_hulls.clear()
	var g = api.get_game()
	var list = g.get("vehicles") if g != null else null
	if typeof(list) == TYPE_ARRAY:
		for v in list:
			if typeof(v) != TYPE_OBJECT or not is_instance_valid(v) or not (v is Node3D):
				continue
			var t = v.get("team")
			if typeof(t) != TYPE_INT or int(t) == team or not _up(v):
				continue
			if _hull_role(v) != "":
				_hulls.append(v)


func _soldier_role(s) -> String:
	var c = s.get("cls")
	var k = c.get("kind") if typeof(c) == TYPE_OBJECT and c != null else null
	if typeof(k) != TYPE_INT:
		return ""
	match int(k):
		K_MANPADS:
			return "sam"
		K_ROCKET:
			return "rpg"
		K_LMG:
			return "mg"
	return ""


func _hull_role(v) -> String:
	for k in ["zu", "aad"]:
		var o = v.get(k)
		if typeof(o) == TYPE_OBJECT and o != null:
			return "flak"
	var mg = v.get("_mg")
	if typeof(mg) == TYPE_OBJECT and mg != null:
		return "mg"
	return ""


func _up(o) -> bool:
	for k in ["dead", "downed", "retired"]:
		var x = o.get(k)
		if typeof(x) == TYPE_BOOL and x:
			return false
	return true


func _eye(o) -> Vector3:
	if o.has_method("chest_position"):
		return o.chest_position() + Vector3(0, 0.4, 0)
	return o.global_position + Vector3(0, 2.5, 0)


func _consider(space, o, role: String, b, team: int) -> void:
	if role == "" or not _up(o):
		return
	var oid: int = o.get_instance_id()
	var key := "%d:%d" % [oid, b.get_instance_id()]
	var eye := _eye(o)
	var bp: Vector3 = b.global_position
	var d := eye.distance_to(bp)
	var agl: float = bp.y - eye.y
	var spot: float = float(B.get("spot_m", 260.0))
	if agl < float(B.get("low_agl_m", 20.0)):
		spot *= float(B.get("low_spot_k", 1.3))
	var reach: float = float(B.get(role + "_range_m", 200.0))
	if d > minf(spot, reach) or d < float(B.get(role + "_min_m", 0.0)):
		_seen.erase(key)
		return
	var q := PhysicsRayQueryParameters3D.create(eye, bp, MASK_LOS)
	if o is CollisionObject3D:
		q.exclude = [o.get_rid()]
	if not space.intersect_ray(q).is_empty():
		_seen.erase(key)
		return
	if not _seen.has(key):
		var r: Array = B.get("react_s", [1.5, 4.0])
		# plus the seeker lock (manpads_gunner.gd AIM 2.4 s) before a SAM goes
		_seen[key] = _clock + randf_range(float(r[0]), float(r[1])) + float(B.get(role + "_lock_s", 0.0))
		return
	if _clock < float(_seen[key]) or _clock < float(_next.get(oid, 0.0)):
		return
	if randf() > float(B.get(role + "_odds", 0.3)):
		return
	_next[oid] = _clock + float(B.get(role + "_cool_s", 8.0))
	match role:
		"sam":
			var left: int = int(_ammo.get(oid, int(B.get("sam_ammo", 2))))
			if left <= 0:
				return
			_ammo[oid] = left - 1
			_launch("sam", o, eye, b, team)
			if _clock - float(_warned.get(b.get_instance_id(), -99.0)) > 6.0:
				_warned[b.get_instance_id()] = _clock
				ctl.note(b, "SAM launch!")
		"rpg":
			_launch("rpg", o, eye, b, team)
		"flak":
			_flak(o, b, d)
		"mg":
			_mg(o, b, d, reach)


func _launch(k: String, o, eye: Vector3, b, team: int) -> void:
	if Proj == null:
		return
	stats[k] += 1
	var p = Proj.new()
	p.setup(api, B, ctl, k, b, o, 1 - team if team in [0, 1] else -1)
	api.get_game().add_child(p)
	p.launch(eye + (b.global_position - eye).normalized() * 0.8)
	_turn_to(o, b.global_position)


# Air bursts round the Thunder; error grows with range.
func _flak(o, b, d: float) -> void:
	stats["flak"] += 1
	var g = api.get_game()
	var n: int = int(B.get("flak_bursts", 4))
	var err: float = float(B.get("flak_err_m", 7.0)) * (0.5 + d / 300.0)
	var r: float = float(B.get("flak_r_m", 5.0))
	for i in n:
		var at: Vector3 = b.global_position + b.velocity_now() * randf_range(0.0, 0.3) + Vector3(randfn(0.0, err), randfn(0.0, err * 0.6), randfn(0.0, err))
		if g != null and g.has_method("on_explosion"):
			g.on_explosion(at, -1, Vector3.UP, 0.45, 0, -6.0, false, true, randi(), false, Color(1.0, 0.75, 0.45), false)
		var miss: float = at.distance_to(b.global_position)
		if miss < r:
			ctl.hit(b, float(B.get("flak_damage", 22.0)) * (1.0 - miss / r), at, "flak", o)
	_turn_to(o, b.global_position)


# MG bursts: a few rounds, each hitting with odds that fall off with range.
func _mg(o, b, d: float, reach: float) -> void:
	stats["mg"] += 1
	var g = api.get_game()
	var rounds: int = int(B.get("mg_burst", 8))
	var odds: float = float(B.get("mg_hit_odds", 0.25)) * clampf(1.0 - d / maxf(reach, 1.0), 0.05, 1.0)
	var dmg := 0.0
	for i in rounds:
		if randf() < odds:
			dmg += float(B.get("mg_damage", 2.5))
	if dmg > 0.0:
		if g != null and g.has_method("spawn_impact_sparks"):
			var bp: Vector3 = b.global_position
			var inc: Vector3 = (bp - _eye(o)).normalized()
			g.spawn_impact_sparks(bp, inc, -inc, 0.6, Vector3.ZERO)
		ctl.hit(b, dmg, _eye(o), "mg", o)
	_turn_to(o, b.global_position)


# The shooter looks the right way (soldiers only; the game turns him back
# when it next aims him at something).
func _turn_to(o, at: Vector3) -> void:
	if bool(B.get("turn_shooters", true)) and o.has_method("hold_aim"):
		o.hold_aim(at, 0.1)
