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
#   Hellfires (v0.15) four in internal bays, two a side
#            (lib/thunder_hellfire.gd: the game's Hellfire numbers, laser
#            guided by the Thunder itself). Fired at enemy vehicles the
#            Thunder can see itself or that are live on Eagle Eye, hf_min_m
#            to hf_max_m away, with a clear line from the Thunder. One
#            missile in the air per Thunder (it must keep lasing), hf_lay_s
#            to lay the laser, hf_gap_s between shots. Auto picks the vehicle
#            that matters most; F3 orders a shot at the vehicle under the
#            cursor. Rearms on the ground at home (rearm_s).
#
# v0.16: enemies see it and shoot back, mainly with explosives
# (lib/thunder_threat.gd, lib/thunder_incoming.gd); it has hp, heads home
# when badly hit and falls when shot down. It only fires once settled in its
# orbit (weapons_ready) and not within hf_grace_s of take-off. Bay doors open
# while the laser is laid. Selection: its own tile next to the unit roster
# (lib/thunder_ui.gd); selected, right click orders it like a unit.

var api = null
var B: Dictionary = {}
var link = null
var Body = null

var bodies: Array = []
var Missile = null
var threat = null              # lib/thunder_threat.gd
var Flares = null              # lib/thunder_flares.gd
var Fog = null                 # lib/thunder_fog.gd (script)
var _fog_node = null
var incoming: Array = []       # SAMs in flight at our Thunders (thunder_incoming.gd adds itself)
var flares: Array = []         # flare salvos burning (their seekers look at these)
var _flared: Dictionary = {}   # thunder id -> clock of its last salvo
var selected: Array = []       # thunder bodies picked on their roster tiles
var lost := 0
var hf_mode := "Auto"          # "Auto", "Orders", "Off" (setting)
var stats := {"fired": 0, "hits": 0, "kills": 0, "missed": 0, "lost": 0}
var _missiles: Array = []
var _orders: Dictionary = {}   # thunder id -> {"v", "until"}
var _lay: Dictionary = {}      # thunder id -> {"v", "t"}
var _next_ok: Dictionary = {}  # thunder id -> earliest next shot (s, our clock)
var _clock := 0.0
var _hf_mesh = null            # {"mesh", "mat", "xf"} from the Apache model (false: none)
var queue: Array = []          # {"left", "total", "price"}
var last_event := ""
var _model = null              # parsed models/thunder.json (false: tried, missing)
var _meshes: Dictionary = {}
var _mat: StandardMaterial3D = null
var _team := 0
var peer = null                # lib/at_drones.gd (main sets it): auto Hellfires skip vehicles its drones are homing on


func setup(a, balance: Dictionary, datalink, body_script, missile_script = null, threat_script = null, incoming_script = null, flares_script = null, fog_script = null) -> void:
	Flares = flares_script
	Fog = fog_script
	api = a
	B = balance
	link = datalink
	Body = body_script
	Missile = missile_script
	if threat_script != null:
		threat = threat_script.new()
		threat.setup(api, B.get("enemy_fire", {}), self, incoming_script)


func price() -> int:
	return int(B.get("price", 900))


func cap() -> int:
	return int(B.get("max_active", 2))


func reset() -> void:
	if _fog_node != null and is_instance_valid(_fog_node):
		_fog_node.queue_free()
	_fog_node = null
	for b in bodies:
		if is_instance_valid(b):
			b.queue_free()
	bodies.clear()
	for m in _missiles:
		if is_instance_valid(m):
			m.queue_free()
	_missiles.clear()
	for n in incoming + flares:
		if is_instance_valid(n):
			n.queue_free()
	incoming.clear()
	flares.clear()
	_flared.clear()
	_orders.clear()
	_lay.clear()
	_next_ok.clear()
	selected.clear()
	lost = 0
	for k in stats:
		stats[k] = 0
	if threat != null:
		threat.reset()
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
	selected = selected.filter(func(b): return is_instance_valid(b) and b.alive())
	_tick_queue(sdt)
	if link != null:
		var eyes := []
		for b in bodies:
			if b.flying():
				eyes.append([b, float(B.get("sight_m", 220.0))])
		link.extra_uavs = eyes
	_clock += delta
	_missiles = _missiles.filter(func(m): return is_instance_valid(m))
	if Missile != null and hf_mode != "Off":
		for b in bodies:
			_weapons(b)
	if threat != null and bool(B.get("enemy_fire_on", true)):
		threat.tick(delta, bodies, _team)
	_countermeasures()
	if Fog != null and (_fog_node == null or not is_instance_valid(_fog_node)) and not bodies.is_empty():
		var g = api.get_game()
		if g != null:
			_fog_node = Fog.new()
			_fog_node.setup(api, self)
			g.add_child(_fog_node)


# helicopter.gd's flare logic: a missile warning when an inbound SAM's time to
# go drops to FLARE_TTG 1.7 s, then one salvo of heli_flares.gd (8 flares);
# FLARE_SALVOS 2 a sortie, refilled with the Hellfires on the ground.
func _countermeasures() -> void:
	incoming = incoming.filter(func(m): return is_instance_valid(m) and not m._done)
	flares = flares.filter(func(f): return is_instance_valid(f))
	if Flares == null:
		return
	var ttg_fire: float = float(B.get("flare_ttg_s", 1.7))
	for m in incoming:
		var b = m.target
		if b == null or not is_instance_valid(b) or not b.alive() or not b.flying() or b.flare_salvos <= 0:
			continue
		var id: int = b.get_instance_id()
		if _clock - float(_flared.get(id, -99.0)) < float(B.get("flare_rearm_gap_s", 2.0)):
			continue
		if m.ttg() > ttg_fire:
			continue
		_flared[id] = _clock
		b.flare_salvos -= 1
		var f = Flares.new()
		f.setup(api, B, _team, b)
		api.get_game().add_child(f)
		f.global_position = b.global_position
		flares.append(f)
		note(b, "missile warning, flares! (%d salvo%s left)" % [b.flare_salvos, "" if b.flare_salvos == 1 else "s"])


# Enemy fire landed (lib/thunder_threat.gd, lib/thunder_incoming.gd).
func hit(b, amount: float, from: Vector3, kind: String, _by) -> void:
	if b == null or not is_instance_valid(b):
		return
	if threat != null:
		threat.stats["hits"] += 1
	var words := {"sam": "hit by a SAM", "rpg": "hit by an RPG", "flak": "hit by flak", "mg": "taking MG fire"}
	if b.take_hit(amount, from):
		note(b, "SHOT DOWN (%s)" % kind)
	elif kind != "mg" or b.hp < b.max_hp() * 0.5:
		note(b, "%s, %d%% left" % [str(words.get(kind, "hit")), int(100.0 * b.hp / b.max_hp())])


func on_lost(b) -> void:
	lost += 1
	bodies.erase(b)
	selected.erase(b)

# ---------------------------------------------------------------------------
# Hellfires

func _weapons(b) -> void:
	var id: int = b.get_instance_id()
	if b.hellfires <= 0 and b.auto_rearm and not _missiles.any(func(m): return is_instance_valid(m) and is_same(m.shooter, b)):
		if b.rearm_run():
			note(b, "out of Hellfires, rearming")
	if b.weapons == "hold":
		_lay.erase(id)
		return
	if not b.weapons_ready() or b.hellfires <= 0:
		_lay.erase(id)
		return
	for m in _missiles:
		if is_same(m.shooter, b):
			return   # still lasing the last one
	if _clock < float(_next_ok.get(id, 0.0)):
		return
	var lay = _lay.get(id)
	if lay != null:
		var lv = lay["v"]
		if not _engageable(b, lv):
			_lay.erase(id)
			return
		if _clock >= float(lay["t"]) and b.door_open(b.carry() - b.hellfires):
			_lay.erase(id)
			_fire(b, lv)
		return
	var v = null
	var o = _orders.get(id)
	if o != null:
		if _clock > float(o["until"]) or not _alive(o["v"]):
			_orders.erase(id)
			if o != null and _alive(o["v"]):
				note(b, "Hellfire order lapsed (no clear shot)")
		elif _engageable(b, o["v"]):
			v = o["v"]
			_orders.erase(id)
	if v == null and hf_mode == "Auto" and b.weapons == "auto" and b.air_t >= float(B.get("hf_grace_s", 20.0)):
		v = _pick(b)
	if v != null:
		_lay[id] = {"v": v, "t": _clock + float(B.get("hf_lay_s", 0.9))}
		var lay_s: float = float(B.get("hf_lay_s", 0.9))
		b.open_door(b.carry() - b.hellfires, lay_s + float(B.get("hf_drop_s", 0.35)) + float(B.get("door_hold_s", 1.6)))


func _pick(b):
	var best = null
	var bs := -INF
	var taken := homing_ids()
	if peer != null and peer.has_method("homing_ids"):
		taken.merge(peer.homing_ids())   # an AT drone is already on it
	for v in _hostiles():
		if taken.has(v.get_instance_id()) or not _engageable(b, v):
			continue
		var score: float = _value(v) / (1.0 + b.global_position.distance_to(v.global_position) / 200.0)
		if score > bs:
			bs = score
			best = v
	return best


# Vehicles a Hellfire is in flight at or being laid on (the overlay's homing
# mark; the AT drones leave them alone, as auto Hellfires leave theirs).
func homing_ids() -> Dictionary:
	var out := {}
	for m in _missiles:
		if is_instance_valid(m) and _alive(m.target):
			out[m.target.get_instance_id()] = true
	for id in _lay:
		var v = _lay[id]["v"]
		if _alive(v):
			out[v.get_instance_id()] = true
	return out


func _value(v) -> float:
	if v.get("heli") != null:
		return float(B.get("hf_heli_value", 5.0))
	var mh := 100.0
	if v.has_method("max_hp"):
		mh = float(v.max_hp())
	var val := 1.0 + mh / 100.0
	if v.get("_turret") == null and v.get("_mg") == null:
		val *= float(B.get("hf_unarmed_k", 0.3))
	return val


# In range, alive, hostile, and the Thunder can see it (own camera, clear
# line) or it is live on Eagle Eye with a clear line for the laser.
func _engageable(b, v) -> bool:
	if not _alive(v) or not b.weapons_ready():
		return false
	var d := Vector2(v.global_position.x - b.global_position.x, v.global_position.z - b.global_position.z).length()
	if d < float(B.get("hf_min_m", 45.0)) or d > float(B.get("hf_max_m", 235.0)):
		return false
	var own: bool = d <= float(B.get("sight_m", 220.0))
	var eagle: bool = link != null and link.has_vehicle(v) and link.vehicle_age(v) <= float(B.get("hf_track_fresh_s", 3.0))
	if not (own or eagle):
		return false
	return _clear(b, v)


func _clear(b, v) -> bool:
	var c: Vector3 = link._veh_centre(v) if link != null else v.global_position + Vector3(0, 1.6, 0)
	var q := PhysicsRayQueryParameters3D.create(b.global_position, c, 9)
	if v is CollisionObject3D:
		q.exclude = [v.get_rid()]
	return b.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _hostiles() -> Array:
	var out := []
	var g = api.get_game()
	var list = g.get("vehicles") if g != null else null
	if typeof(list) != TYPE_ARRAY:
		return out
	for v in list:
		if typeof(v) != TYPE_OBJECT or not is_instance_valid(v) or not (v is Node3D):
			continue
		var t = v.get("team")
		if typeof(t) == TYPE_INT and int(t) != _team and _alive(v):
			out.append(v)
	return out


func _alive(v) -> bool:
	if v == null or typeof(v) != TYPE_OBJECT or not is_instance_valid(v):
		return false
	var d = v.get("dead")
	return not (typeof(d) == TYPE_BOOL and d)


func _fire(b, v) -> void:
	var i: int = b.carry() - b.hellfires
	var bay: Array = b.bay(i)
	b.hellfires -= 1
	var m = Missile.new()
	m.setup(api, B, self, b, v, _team, _hellfire_mesh())
	api.get_game().add_child(m)
	m.launch(bay[0], b.velocity_now(), bay[1])
	_missiles.append(m)
	_next_ok[b.get_instance_id()] = _clock + float(B.get("hf_gap_s", 2.4))
	stats["fired"] += 1
	b.tally["fired"] += 1
	note(b, "Hellfire away (%d left)" % b.hellfires)


func on_hellfire_end(m) -> void:
	var r: String = m.result
	match r:
		"kill":
			stats["kills"] += 1
			stats["hits"] += 1
		"hit":
			stats["hits"] += 1
		"lost":
			stats["lost"] += 1
		_:
			stats["missed"] += 1
	if m.shooter != null and is_instance_valid(m.shooter):
		if r == "kill":
			m.shooter.tally["kills"] += 1
		if r in ["kill", "hit"]:
			m.shooter.tally["hits"] += 1
		var words := {"kill": "Hellfire: target destroyed", "hit": "Hellfire: hit", "miss": "Hellfire: missed", "lost": "Hellfire: lost the laser"}
		note(m.shooter, str(words.get(r, "Hellfire: " + r)))


# The enemy vehicle nearest a camera ray (within pick_r_m of it), or null.
func vehicle_under(o: Vector3, dir: Vector3):
	var best = null
	var bd: float = float(B.get("pick_r_m", 12.0))
	for v in _hostiles():
		var c: Vector3 = link._veh_centre(v) if link != null else v.global_position
		var along: float = (c - o).dot(dir)
		if along <= 0.0:
			continue
		var d: float = (o + dir * along).distance_to(c)
		if d < bd:
			bd = d
			best = v
	return best


# F3: Hellfire on the enemy vehicle nearest the cursor's line of sight, by the
# armed airborne Thunder nearest it. Waits hf_order_wait_s for a clear shot.
func order_hellfire(o: Vector3, dir: Vector3) -> String:
	if Missile == null:
		return "Thunder: Hellfires failed to load."
	if hf_mode == "Off":
		return "Thunder Hellfires are off in Settings."
	var best = vehicle_under(o, dir)
	if best == null:
		return "Thunder: no enemy vehicle under the cursor."
	return order_hellfire_vehicle(best)


# A Hellfire on this vehicle by the armed airborne Thunder nearest it (from
# the selected ones if any are selected).
func order_hellfire_vehicle(best) -> String:
	if Missile == null or hf_mode == "Off":
		return "Thunder Hellfires are off in Settings."
	if not _alive(best):
		return ""
	var shooter = null
	var sd := INF
	var pool: Array = selected if not selected.is_empty() else bodies
	for b in pool:
		if b.flying() and not b.busy_landing() and b.hellfires > 0:
			var d: float = b.global_position.distance_to(best.global_position)
			if d < sd:
				sd = d
				shooter = b
	if shooter == null:
		return "Thunder: none airborne with Hellfires left."
	return _order_hf(shooter, best)


# A Hellfire order for one Thunder on one vehicle (right click, or the unit
# card's TARGET pick). An order clears weapons "hold" to "orders".
func order_hellfire_on(b, v) -> String:
	if Missile == null or hf_mode == "Off":
		return "Thunder Hellfires are off in Settings."
	if b == null or not is_instance_valid(b) or not _alive(v):
		return ""
	if b.hellfires <= 0:
		return "%s: no Hellfires left." % b.callsign
	if not b.flying() or b.busy_landing():
		return "%s: not airborne." % b.callsign
	return _order_hf(b, v)


func _order_hf(shooter, best) -> String:
	if shooter.weapons == "hold":
		shooter.weapons = "orders"
	var sd: float = shooter.global_position.distance_to(best.global_position)
	_orders[shooter.get_instance_id()] = {"v": best, "until": _clock + float(B.get("hf_order_wait_s", 40.0))}
	_lay.erase(shooter.get_instance_id())
	if not shooter.weapons_ready():
		var at: Vector3 = best.global_position
		if not shooter.orbit_on:
			# hovering: take station short of it, not over it
			var back := Vector3(shooter.global_position.x - at.x, 0, shooter.global_position.z - at.z)
			if back.length() < 1.0:
				back = Vector3(0, 0, 1)
			at += back.normalized() * minf(back.length(), float(B.get("hf_hover_standoff_m", 120.0)))
		shooter.go(at)   # get on station first
	return "%s: Hellfire ordered (%d m)%s." % [shooter.callsign, int(sd),
		"" if _engageable(shooter, best) else ", fires once on station with a clear shot"]


# The Apache's own Hellfire mesh, from its model (Model/Hellfire0).
func _hellfire_mesh():
	if _hf_mesh == null:
		_hf_mesh = false
		var path := str(B.get("hf_model", "res://Assets/Helicopter/apache/apache.gltf"))
		if ResourceLoader.exists(path):
			var ps = load(path)
			if ps is PackedScene:
				var inst = ps.instantiate()
				var n = inst.find_child("Hellfire0", true, false)
				if n is MeshInstance3D and n.mesh != null:
					_hf_mesh = {"mesh": n.mesh, "mat": n.get_active_material(0),
						"xf": Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(float(B.get("hf_mesh_yaw_deg", 0.0))), 0)), Vector3.ZERO)}
				inst.free()
		if not (_hf_mesh is Dictionary):
			api.log_warn("future_soldier: Apache Hellfire mesh not found; Thunder Hellfires drawn as cylinders")
	return _hf_mesh if _hf_mesh is Dictionary else null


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
		parts.append("%s %s fuel %d%% hp %d%% HF %d" % [b.callsign, b.word(), int(100.0 * b.fuel / maxf(1.0, b.endurance())), int(100.0 * b.hp / b.max_hp()), b.hellfires])
		parts[parts.size() - 1] += " FL %d" % b.flare_salvos
	return "UAV: " + "  ".join(parts)


func note(b, msg: String) -> void:
	last_event = "%s: %s" % [b.callsign, msg]
	api.notify(last_event, "info", 2.5)


# ---------------------------------------------------------------------------
# Orders

func order_orbit(at: Vector3) -> String:
	if at == Vector3.INF:
		return "Thunder: no ground under the cursor."
	if not selected.is_empty():
		var said := []
		for b in selected:
			if b.go(at):
				said.append(b.callsign)
		return "%s: orbiting there." % ", ".join(said) if not said.is_empty() else "Thunder: not enough fuel."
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
	_spawn(int(head.get("price", 0)))


func _refund(amount: int) -> void:
	if amount <= 0:
		return
	var g = api.get_game()
	var cmd = g.get("command") if g != null else null
	if cmd != null and cmd.has_method("refund"):
		cmd.refund(amount)


func _spawn(charged: int = 0) -> void:
	var g = api.get_game()
	var at := _home_point(g)
	if at == Vector3.INF:
		_refund(charged)
		api.notify("Thunder: no place to base it (no helipad or base found); refunded.", "warn", 3.0)
		return
	# a second Thunder parks beside the first: the first parking slot and
	# callsign no living Thunder holds (a lost one frees both)
	var gap: float = float(B.get("park_gap_m", 8.0))
	var slot := 0
	while bodies.any(func(o): return is_instance_valid(o) and int(o.get_meta("fi_slot", -1)) == slot):
		slot += 1
	at += Vector3(float(slot) * gap, 0, 0)
	at.y = _ground_at(g, at)
	var b = Body.new()
	b.setup(api, B, self, _team, at, _model_data())
	b.set_meta("fi_slot", slot)
	b.weapons = "orders" if hf_mode == "Orders" else "auto"
	var names: Array = B.get("callsigns", ["THUNDER 1", "THUNDER 2", "THUNDER 3"])
	var used := {}
	for o in bodies:
		if is_instance_valid(o):
			used[str(o.callsign)] = true
	b.callsign = "THUNDER %d" % (slot + 1)
	for nm in names:
		if not used.has(str(nm)):
			b.callsign = str(nm)
			break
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
	var T := PackedVector2Array()
	var uv: Array = d.get("uv", [])
	for i in range(0, uv.size(), 2):
		T.append(Vector2(uv[i], uv[i + 1]))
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
	if T.size() == P.size():
		arr[Mesh.ARRAY_TEX_UV] = T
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
		# Casts its shadow on the ground but takes none: double-sided faces
		# self-shadow, and as the zoom sharpens the shadow map that turned
		# the paint dark and flat ("textures gone" on zoom-in).
		_mat.disable_receive_shadows = not bool(B.get("self_shadow", false))
		# Paint atlas (tools/thunder_mesh.py): multiplied with the vertex
		# colour; untextured parts point their uv at its white corner. Mipmaps
		# made here (api.load_texture gives none), so it doesn't shimmer when
		# zoomed out.
		var md = _model_data()
		var tex_path: String = str(md.get("texture", "")) if md != null else ""
		if tex_path != "":
			var t = api.load_texture(tex_path)
			if t != null:
				var img: Image = t.get_image()
				if img != null and not img.has_mipmaps():
					img.generate_mipmaps()
					t = ImageTexture.create_from_image(img)
				_mat.albedo_texture = t
				_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			else:
				api.log_warn("future_soldier: Thunder atlas %s not found; flat paint" % tex_path)
	return _mat


# Where a Thunder's EO/IR ball looks (lib/thunder_body.gd _pose_sensor): the
# target of its Hellfire in flight, else the one it is laying on or has been
# ordered onto. INF: nothing; the body watches its station.
func sensor_target(b) -> Vector3:
	for m in _missiles:
		if is_instance_valid(m) and is_same(m.shooter, b) and _alive(m.target):
			return m.target.global_position
	var id: int = b.get_instance_id()
	for e in [_lay.get(id), _orders.get(id)]:
		if e != null and _alive(e["v"]):
			return e["v"].global_position
	return Vector3.INF
