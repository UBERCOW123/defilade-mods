extends RefCounted
# Thunder VTOL UAV (v0.14): buying, basing and orders for the mod's own
# tilt-rotor drones (lib/thunder_body.gd). A Thunder is the Eagle Eye
# datalink's eye in the sky: while it flies, lib/datalink.gd uses it as a UAV
# with sight_m reach (enemies and vehicles it has a clear line down to go on
# every Future Infantry man's display).
#
#   buying   its own card in the buy menu's Vehicles tab (lib/shop.gd with
#            the thunder section of balance.json): price, build_s, max_active,
#            same lock as buy-menu tool unlock_like_tool (Apache by default)
#   basing   it lands and refuels at home: the nearest friendly helipad, else
#            the first friendly base building, else the camera centre at the
#            moment it was bought
#   orders   F5: orbit the ground point under the cursor (the airborne Thunder
#            nearest that point, or a parked one takes off). F4: all return
#            and land. It returns by itself when fuel drops to reserve_s.
#
# Later (not in v0.14): Hellfires off the Apache's launcher, and enemy AA
# shooting back. Until then it can't be shot down.

var api = null
var B: Dictionary = {}
var link = null
var Body = null

var bodies: Array = []
var queue: Array = []          # {"left", "total", "price"}
var last_event := ""
var _model = null              # parsed models/thunder.json (false: tried, missing)
var _meshes: Dictionary = {}
var _mat: StandardMaterial3D = null
var _team := 0


func setup(a, balance: Dictionary, datalink, body_script) -> void:
	api = a
	B = balance
	link = datalink
	Body = body_script


func price() -> int:
	return int(B.get("price", 900))


func cap() -> int:
	return int(B.get("max_active", 2))


func reset() -> void:
	for b in bodies:
		if is_instance_valid(b):
			b.queue_free()
	bodies.clear()
	if link != null:
		link.extra_uavs.clear()


func new_match() -> void:
	refund_queue()
	reset()


# ---------------------------------------------------------------------------
# Frame

func tick(delta: float, sdt: float, team: int) -> void:
	_team = team
	bodies = bodies.filter(func(b): return is_instance_valid(b))
	_tick_queue(sdt)
	if link != null:
		var eyes := []
		for b in bodies:
			if b.flying():
				eyes.append([b, float(B.get("sight_m", 220.0))])
		link.extra_uavs = eyes


func flying_count() -> int:
	var n := 0
	for b in bodies:
		if b.flying():
			n += 1
	return n


func hud_line() -> String:
	if bodies.is_empty():
		return ""
	var parts := []
	for b in bodies:
		parts.append("%s %s %d%%" % [b.callsign, b.word(), int(100.0 * b.fuel / maxf(1.0, b.endurance()))])
	return "UAV: " + "  ".join(parts)


func note(b, msg: String) -> void:
	last_event = "%s: %s" % [b.callsign, msg]
	api.notify(last_event, "info", 2.5)


# ---------------------------------------------------------------------------
# Orders

func order_orbit(at: Vector3) -> String:
	if at == Vector3.INF:
		return "Thunder: no ground under the cursor."
	var best = null
	var bd := INF
	for b in bodies:
		if b.flying() and not b.busy_landing():
			var d: float = b.global_position.distance_to(at)
			if d < bd:
				bd = d
				best = b
	if best == null:
		for b in bodies:
			if not b.flying() or b.busy_landing():
				best = b
				break
	if best == null:
		return "Thunder: none bought yet (Vehicles tab)." if queue.is_empty() else "Thunder: still being built."
	var launching: bool = not best.flying()
	if not best.go(at):
		return "%s: not enough fuel to launch (%d s)." % [best.callsign, int(best.fuel)]
	return "%s: %s, orbiting %d m out." % [best.callsign, "launching" if launching else "re-tasked",
		int(Vector2(at.x - best.home.x, at.z - best.home.z).length())]


func recall_all() -> String:
	var n := 0
	for b in bodies:
		if b.recall():
			n += 1
	return "Thunder: %d returning to land." % n if n > 0 else "Thunder: nothing airborne."


# ---------------------------------------------------------------------------
# Buying (same shape as main.gd's squad queue)

func order(free: bool) -> void:
	var g = api.get_game()
	if not free:
		var why := lock_reason()
		if why != "":
			api.notify("Thunder: " + why, "warn", 3.0)
			return
	if bodies.size() + queue.size() >= cap():
		api.notify("Thunder limit reached (%d)." % cap(), "warn", 3.0)
		return
	var charged := 0
	if not free:
		var cmd = g.get("command")
		if cmd == null or not cmd.has_method("charge"):
			api.notify("Cannot reach the buy menu; purchase cancelled.", "error", 3.0)
			return
		if int(cmd.budget()) < price():
			api.notify("Need %d for a Thunder (have %d)." % [price(), int(cmd.budget())], "warn", 3.0)
			return
		if not cmd.charge(price()):
			api.notify("Purchase refused.", "warn", 3.0)
			return
		charged = price()
	var secs: float = 0.0 if free else float(B.get("build_s", 40.0))
	queue.append({"left": secs, "total": maxf(secs, 0.001), "price": charged, "free": free})
	if secs > 0.0:
		api.notify("Thunder being prepared (%d s)." % int(secs), "info", 2.5)


func cancel() -> void:
	if queue.is_empty():
		return
	var it: Dictionary = queue.pop_back()
	_refund(int(it["price"]))
	api.notify("Thunder order cancelled; refunded.", "info", 2.0)


func refund_queue() -> void:
	for it in queue:
		_refund(int(it["price"]))
	queue.clear()


func lock_reason() -> String:
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd == null or typeof(cmd) != TYPE_OBJECT:
		return ""
	var t: int = int(B.get("unlock_like_tool", 23))
	var why := ""
	if cmd.has_method("tool_locked"):
		why = str(cmd.tool_locked(t))
	if why == "" and cmd.has_method("tool_available"):
		var av = cmd.tool_available(t)
		if typeof(av) == TYPE_BOOL and not av:
			why = "Unavailable"
	return why


func card_state(free: bool, mod_text: bool) -> Dictionary:
	var have := 0
	var cmd = api.get_game().get("command")
	if cmd != null and cmd.has_method("budget"):
		have = int(cmd.budget())
	var progress := -1.0
	var left := 0
	if not queue.is_empty():
		var head: Dictionary = queue[0]
		progress = 1.0 - float(head["left"]) / float(head["total"])
		left = int(ceil(maxf(0.0, float(head["left"]))))
	return {"price": price(), "affordable": free or have >= price(),
		"locked": "" if free else lock_reason(), "progress": progress,
		"secs_left": left, "queued": queue.size(), "active": bodies.size(),
		"cap": cap(), "mod_text": mod_text}


func _tick_queue(sdt: float) -> void:
	if queue.is_empty():
		return
	var head: Dictionary = queue[0]
	if float(head["left"]) > 0.0:
		if not bool(head.get("free", false)) and lock_reason() != "":
			return
		head["left"] = float(head["left"]) - sdt
		if float(head["left"]) > 0.0:
			return
	queue.pop_front()
	_spawn()


func _refund(amount: int) -> void:
	if amount <= 0:
		return
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd != null and cmd.has_method("refund"):
		cmd.refund(amount)


func _spawn() -> void:
	var g = api.get_game()
	var at := _home_point(g)
	if at == Vector3.INF:
		api.notify("Thunder: no place to base it (no helipad or base found).", "warn", 3.0)
		return
	# a second Thunder parks beside the first
	at += Vector3(float(bodies.size()) * float(B.get("park_gap_m", 8.0)), 0, 0)
	at.y = _ground_at(g, at)
	var b = Body.new()
	b.setup(api, B, self, _team, at, _model_data())
	var names: Array = B.get("callsigns", ["THUNDER 1", "THUNDER 2", "THUNDER 3"])
	b.callsign = str(names[bodies.size() % names.size()]) if not names.is_empty() else "THUNDER"
	g.add_child(b)
	b.place()
	bodies.append(b)
	api.notify("%s ready at base. F5: orbit the point under the cursor, F4: return." % b.callsign, "info", 4.0)


func _home_point(g) -> Vector3:
	var near := _camera_ground()
	var hp = g.get("helipad")
	if typeof(hp) == TYPE_OBJECT and hp != null and is_instance_valid(hp) and hp.has_method("nearest"):
		var r = hp.nearest(near if near != Vector3.INF else Vector3.ZERO, _team)
		if typeof(r) == TYPE_VECTOR3 and r.is_finite():
			return r
		if typeof(r) == TYPE_OBJECT and r != null and is_instance_valid(r) and r is Node3D:
			return r.global_position
	var supply = g.get_node_or_null("Supply")
	if supply != null:
		for c in supply.get_children():
			var t = c.get("team")
			if typeof(t) == TYPE_INT and int(t) == _team and c.has_method("spawn_point"):
				var sp = c.spawn_point()
				if typeof(sp) == TYPE_VECTOR3 and sp.is_finite():
					return sp
	return near


func _camera_ground() -> Vector3:
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return Vector3.INF
	var c: Vector2 = cam.get_viewport().get_visible_rect().size * 0.5
	return _ray_ground(cam, c)


func cursor_ground() -> Vector3:
	var cam = api.get_camera()
	if cam == null or not is_instance_valid(cam):
		return Vector3.INF
	return _ray_ground(cam, cam.get_viewport().get_mouse_position())


func _ray_ground(cam, px: Vector2) -> Vector3:
	var o: Vector3 = cam.project_ray_origin(px)
	var d: Vector3 = cam.project_ray_normal(px)
	var hit: Dictionary = cam.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 3000.0, 1))
	if not hit.is_empty():
		return hit["position"]
	if absf(d.y) > 0.001:
		var k := -o.y / d.y
		if k > 0.0:
			return o + d * k
	return Vector3.INF


func _ground_at(g, p: Vector3) -> float:
	var w = g.get_world_3d() if g is Node3D else api.get_camera().get_world_3d()
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 50, 0), p - Vector3(0, 200, 0), 1)
	var hit: Dictionary = w.direct_space_state.intersect_ray(q)
	return float(hit["position"].y) if not hit.is_empty() else p.y


# ---------------------------------------------------------------------------
# Model (models/thunder.json, tools/thunder_mesh.py)

func _model_data():
	if _model == null:
		_model = false
		var d = api.load_json(str(B.get("model", "models/thunder.json")), {})
		if typeof(d) == TYPE_DICTIONARY and d.has("airframe"):
			_model = d
		else:
			api.log_warn("future_soldier: no models/thunder.json (run tools/thunder_mesh.py); the Thunder flies as boxes")
	return _model if _model is Dictionary else null


func mesh_of(key: String, d: Dictionary) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	var pos: Array = d["pos"]
	var nrm: Array = d["nrm"]
	var col: Array = d["col"]
	var idx: Array = d["idx"]
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	for i in range(0, pos.size(), 3):
		P.append(Vector3(pos[i], pos[i + 1], pos[i + 2]))
		N.append(Vector3(nrm[i], nrm[i + 1], nrm[i + 2]))
		C.append(Color(col[i], col[i + 1], col[i + 2]))
	var I := PackedInt32Array()
	for i in range(0, idx.size(), 3):   # glTF counter-clockwise -> Godot clockwise
		I.append(int(idx[i]))
		I.append(int(idx[i + 2]))
		I.append(int(idx[i + 1]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = P
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.resource_name = "fi_thunder_" + key
	_meshes[key] = am
	return am


func material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.vertex_color_is_srgb = true
		_mat.roughness = float(B.get("roughness", 0.6))
		_mat.metallic = float(B.get("metallic", 0.2))
		_mat.cull_mode = BaseMaterial3D.CULL_DISABLED   # image-to-3D mesh: some faces wound inward
	return _mat
