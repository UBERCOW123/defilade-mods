extends RefCounted
# Shooting through thin walls at datalink tracks.
#
# A Future Infantry man who has no visible target of his own may pick an
# enemy with a LIVE datalink ping (actually seen by a man or drone within the
# last datalink.live_s, 1 s: covers someone ducking between peeks) within
# range_m whose line of fire is blocked by ONE thin obstacle
# (front hit and back hit on the same collider, at most max_wall_m apart).
# He then fires a burst with the game's own fire_at() (tracer, sound, ammo,
# muzzle flash; the game round itself stops in the wall) and we roll the
# penetrating hit: hit_chance (falling off with range) for damage_k x his
# class damage, plus suppression on the target either way. The burst stops
# the moment the ping goes stale: nobody fires at a wall where someone was
# seconds ago.

const MASK := 9   # LAYER_WORLD | LAYER_ROOF

var api = null
var B: Dictionary = {}
var link = null
var fc = null   # fire control: a man's tasked target is tried first

var shots := 0
var hits := 0

var _t := 0.0
var _scan := 0.0
var _bursts: Dictionary = {}   # member id -> {"m", "e", "left", "next"}
var _cool: Dictionary = {}     # member id -> time when he may start another burst
var _warned := false


func setup(a, balance: Dictionary, datalink, fire_ctl = null) -> void:
	api = a
	B = balance
	link = datalink
	fc = fire_ctl


func stop() -> void:
	_bursts.clear()
	_cool.clear()


func tick(delta: float, members: Array) -> void:
	_t += delta
	_run_bursts(delta)
	_scan -= delta
	if _scan > 0.0 or members.is_empty():
		return
	_scan = 0.3
	var space = members[0].get_world_3d().direct_space_state
	for m in members:
		var id: int = m.get_instance_id()
		if _bursts.has(id) or float(_cool.get(id, 0.0)) > _t:
			continue
		if not _free_to_fire(m):
			continue
		if fc != null and fc.tac != null and fc.tac.firing(m):
			continue
		var e = _pick(space, m)
		if e == null:
			continue
		var c = m.get("cls")
		var lo := 3
		var hi := 5
		if c != null:
			lo = int(c.get("burst_lo"))
			hi = maxi(lo, int(c.get("burst_hi")))
		_bursts[id] = {"m": m, "e": e, "left": randi_range(lo, hi), "next": _t + float(B.get("reaction_s", 0.25))}


# ---------------------------------------------------------------------------

func _run_bursts(delta: float) -> void:
	for id in _bursts.keys():
		var b: Dictionary = _bursts[id]
		var m = b["m"]
		var e = b["e"]
		if not _alive(m) or not _alive(e) or not link.is_live(e):
			_bursts.erase(id)
			continue
		var at: Vector3 = e.chest_position()
		if m.has_method("hold_aim"):
			m.hold_aim(at, delta)
		if _t < float(b["next"]):
			continue
		if not m.can_fire() or not _fire(m, e, at):
			_end(id)
			continue
		b["left"] = int(b["left"]) - 1
		b["next"] = _t + _interval(m)
		if int(b["left"]) <= 0:
			_end(id)


func _end(id: int) -> void:
	_bursts.erase(id)
	_cool[id] = _t + randf_range(0.6, 1.4)


func _fire(m, e, at: Vector3) -> bool:
	var ammo0 = m.get("ammo")
	var ms0 = m.get("fired_ms")
	var reach: float = m.global_position.distance_to(at) + 5.0
	m.fire_at(at, float(B.get("wildness", 0.5)), reach)
	if not (_differs(m.get("ammo"), ammo0) or _differs(m.get("fired_ms"), ms0)):
		if not _warned:
			_warned = true
			api.log_warn("future_soldier: fire_at() did not fire for %s (ammo/fired_ms unchanged); through-wall bursts skip such men." % m.name)
		return false
	shots += 1
	var dist: float = m.global_position.distance_to(e.global_position)
	var rng: float = float(B.get("range_m", 55.0))
	var p: float = float(B.get("hit_chance", 0.45)) * (1.0 - 0.5 * clampf(dist / rng, 0.0, 1.0))
	if randf() < p:
		var dmg := 15.0
		var c = m.get("cls")
		if c != null and typeof(c.get("damage")) == TYPE_FLOAT:
			dmg = c.get("damage")
		e.take_damage(dmg * float(B.get("damage_k", 0.6)), m)
		hits += 1
	if e.has_method("add_suppression"):
		e.add_suppression(float(B.get("suppress", 0.35)))
	return true


func _interval(m) -> float:
	var c = m.get("cls")
	if c != null and typeof(c.get("fire_interval")) == TYPE_FLOAT:
		return maxf(0.05, c.get("fire_interval"))
	return 0.115


func _free_to_fire(m) -> bool:
	if not _alive(m):
		return false
	for k in ["reloading", "throwing", "downed", "firing_rpg", "being_dragged"]:
		var v = m.get(k)
		if typeof(v) == TYPE_BOOL and v:
			return false
	var hull = m.get("hull_body")
	if typeof(hull) == TYPE_OBJECT and is_instance_valid(hull):
		return false
	if not m.can_fire():
		return false
	var br = m.get_node_or_null("Brain")
	if br != null and br.has_target() and br.target_visible():
		return false   # he has a clean shot of his own; let the game fight
	return true


func _pick(space, m):
	var rng: float = float(B.get("range_m", 55.0))
	var mp: Vector3 = m.global_position
	var from: Vector3 = m.chest_position() + Vector3(0.0, 0.2, 0.0)
	var tasked = fc.target_for(m) if fc != null else null
	if tasked != null and _alive(tasked) and link.is_live(tasked) and mp.distance_to(tasked.global_position) <= rng:
		if _thin_wall_between(space, from, tasked.chest_position()):
			return tasked
	var cands := []
	for e in link.live_bodies():
		if not _alive(e):
			continue
		var d: float = mp.distance_to(e.global_position)
		if d <= rng:
			cands.append([d, e])
	if cands.is_empty():
		return null
	cands.sort_custom(func(x, y): return x[0] < y[0])
	for i in mini(3, cands.size()):
		var e = cands[i][1]
		var at: Vector3 = e.chest_position()
		if _thin_wall_between(space, from, at):
			return e
	return null


func _thin_wall_between(space, a: Vector3, b: Vector3) -> bool:
	var h1: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, MASK))
	if h1.is_empty():
		return false   # clear line: not our job
	var h2: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(b, a, MASK))
	if h2.is_empty():
		return false
	if not is_same(h1.get("collider"), h2.get("collider")):
		return false
	var p1: Vector3 = h1["position"]
	var p2: Vector3 = h2["position"]
	return p1.distance_to(p2) <= float(B.get("max_wall_m", 0.6))


func _alive(o) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	var d = o.get("dead")
	var r = o.get("retired")
	return not ((typeof(d) == TYPE_BOOL and d) or (typeof(r) == TYPE_BOOL and r))


func _differs(a, b) -> bool:
	return typeof(a) != typeof(b) or a != b
