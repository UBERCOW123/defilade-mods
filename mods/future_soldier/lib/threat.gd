extends RefCounted
# Threat model: how dangerous each enemy on the datalink is to Future
# Infantry RIGHT NOW. One number per enemy (a stock rifleman in the open at
# 50 m, doing nothing, is about 1.0), plus the reasons, for fire control to
# rank targets and for the HUD.
#
#   weapon    from his class: sustained fire (damage / fire_interval against
#             the stock rifle), per-shot lethality (damage), suppression
#             weight, rockets. A gunner ~1.6, marksman ~1.3, rifle 1.0.
#   engaged   (live pings only: what the helmets can actually observe)
#             aiming at one of ours x1.5 (his target is a Future Infantry
#             man), fired in the last 1.5 s x1.25
#   exposure  how many of our men he can see (line of sight is mutual):
#             +12% per man, up to six
#   distance  up to x1.8 as he closes from 50 m to 0; closing speed +30%
#   state     reloading x0.7; pinned down: up to x0.65
#   staleness last-known-position tracks keep weapon and distance only,
#             fading to half over watch_s
#
# Weights live in balance.json "threat" so they can be tuned from the
# after-action numbers.

var B: Dictionary = {}
var link = null

var scores: Dictionary = {}     # enemy id -> {"e", "score", "kind", "why", "dist", "on"}
var ranked: Array = []          # [score, e] high to low

const KIND_NAMES := {0: "RIFLE", 1: "GUNNER", 2: "MARKSMAN", 3: "MEDIC", 4: "SUPPORT", 5: "SUPPORT"}


func setup(balance: Dictionary, datalink) -> void:
	B = balance
	link = datalink


func reset() -> void:
	scores.clear()
	ranked.clear()


func score_of(e) -> float:
	if e == null or not is_instance_valid(e):
		return 0.0
	var s = scores.get(e.get_instance_id())
	return float(s["score"]) if s != null else 0.0


# Recomputed by fire control each pass. members: our men; seen_by: enemy id
# -> how many of our men have line of sight to him.
func assess(members: Array, seen_by: Dictionary) -> void:
	scores.clear()
	ranked.clear()
	if members.is_empty():
		return
	var ours := {}
	for m in members:
		ours[m.get_instance_id()] = m
	var now_ms: int = _gnow()
	var watch_s: float = float(B.get("watch_s", 3.0))
	var live_s: float = link.live_s()
	for id in link.tracks.keys():
		var tr = link.tracks[id]
		var e = tr["body"]
		if not is_instance_valid(e):
			continue
		var age: float = link.now - float(tr["t"])
		if age > watch_s:
			continue
		var live := age <= live_s
		var pos: Vector3 = e.global_position if live else tr["pos"]
		var near = null
		var dist := INF
		for m in members:
			var d: float = m.global_position.distance_to(pos)
			if d < dist:
				dist = d
				near = m
		var why := []
		var w := _weapon(e)
		var s := w
		var kind := _kind_name(e)
		var on = null
		if live:
			var br = e.get_node_or_null("Brain")
			var tg = br.get("_target") if br != null else null
			if typeof(tg) == TYPE_OBJECT and tg != null and is_instance_valid(tg) and ours.has(tg.get_instance_id()):
				s *= float(B.get("aiming_at_us", 1.5))
				on = tg
				why.append("on us")
			var fired = e.get("fired_ms")
			if typeof(fired) == TYPE_INT and now_ms - int(fired) < 1500:
				s *= float(B.get("firing", 1.25))
				why.append("firing")
			var n: int = mini(int(seen_by.get(id, 0)), 6)
			s *= 1.0 + float(B.get("per_exposed_man", 0.12)) * n
			var rel = e.get("reloading")
			if typeof(rel) == TYPE_BOOL and rel:
				s *= 0.7
				why.append("reloading")
			var sup = e.get("suppression")
			if typeof(sup) == TYPE_FLOAT:
				s *= 1.0 - 0.35 * clampf(sup, 0.0, 1.0)
			if near != null:
				var vel: Vector3 = tr["vel"]
				var to: Vector3 = near.global_position - pos
				to.y = 0.0
				if to.length() > 0.5:
					var closing: float = vel.dot(to.normalized())
					s *= 1.0 + 0.3 * clampf(closing / 3.0, 0.0, 1.0)
					if closing > 1.0:
						why.append("closing")
		else:
			s *= 1.0 - 0.5 * clampf((age - live_s) / maxf(0.1, watch_s - live_s), 0.0, 1.0)
			why.append("last seen %.0fs" % age)
		var close_m: float = float(B.get("close_m", 50.0))
		s *= 1.0 + 0.8 * clampf((close_m - dist) / close_m, 0.0, 1.0)
		scores[id] = {"e": e, "score": s, "kind": kind, "why": why, "dist": dist, "on": on, "live": live}
		ranked.append([s, e])
	ranked.sort_custom(func(a, b): return a[0] > b[0])


# Multiply in an extra factor (fire control adds the flank angle).
func scale(e, k: float, reason: String) -> void:
	var s = scores.get(e.get_instance_id())
	if s == null:
		return
	s["score"] = float(s["score"]) * k
	s["why"].append(reason)


func resort() -> void:
	ranked.clear()
	for id in scores.keys():
		ranked.append([scores[id]["score"], scores[id]["e"]])
	ranked.sort_custom(func(a, b): return a[0] > b[0])


# "GUNNER 34m on REX, firing" for the HUD.
func describe(e) -> String:
	var s = scores.get(e.get_instance_id()) if e != null and is_instance_valid(e) else null
	if s == null:
		return ""
	var t := "%s %dm" % [s["kind"], int(s["dist"])]
	var on = s["on"]
	if on != null and is_instance_valid(on):
		var rec = on.get("record")
		if typeof(rec) == TYPE_OBJECT and rec != null:
			t += " on " + str(rec.get("first"))
	var rest := []
	for r in s["why"]:
		if r != "on us":
			rest.append(r)
	if not rest.is_empty():
		t += ", " + ", ".join(PackedStringArray(rest))
	return t


func _weapon(e) -> float:
	var c = e.get("cls")
	if c == null or typeof(c) != TYPE_OBJECT:
		return 1.0
	var dmg: float = _f(c.get("damage"), 15.0)
	var iv: float = maxf(0.05, _f(c.get("fire_interval"), 0.115))
	var sustained := (dmg / iv) / 130.0          # stock rifle: 15 / 0.115 = 130
	var per_shot := dmg / 30.0
	var w := 0.6 * sustained + 0.5 * per_shot
	w += 0.1 * maxf(0.0, _f(c.get("suppression_weight"), 1.0) - 1.0)
	var rockets = c.get("rockets")
	if typeof(rockets) == TYPE_INT and rockets > 0:
		w += float(B.get("rocket_bonus", 0.3))
	return w / 0.85                               # stock rifle = 1.0


func _kind_name(e) -> String:
	var c = e.get("cls")
	if c == null or typeof(c) != TYPE_OBJECT:
		return "ENEMY"
	var r = c.get("rockets")
	if typeof(r) == TYPE_INT and r > 0:
		return "AT"
	var k = c.get("kind")
	if typeof(k) == TYPE_INT and KIND_NAMES.has(k):
		return KIND_NAMES[k]
	return "ENEMY"


func _f(v, fallback: float) -> float:
	if typeof(v) == TYPE_FLOAT:
		return v
	if typeof(v) == TYPE_INT:
		return float(v)
	return fallback


# The game's own millisecond clock (fired_ms, _heard_at), learned by main.gd.
func _gnow() -> int:
	return Time.get_ticks_msec() + int(Engine.get_meta("fs_gclock_off", 0))
