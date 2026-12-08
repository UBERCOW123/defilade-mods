extends RefCounted
# Combat boost for Future Soldier men.
#
# Each soldier gets its OWN copy of its soldier_class (cls is per-man, but we
# never edit a shared instance), built from the original every time, so hot
# reloads never stack. The original class and brain traits are kept in node
# metadata and put back in restore_all() on unload.

const META_ORIG_CLS := "fs_orig_cls"
const META_ORIG_BRAIN := "fs_orig_brain"
const META_BOOSTED := "fs_boosted"
const META_KIT := "fs_kit_given"
const META_WEAPON := "fs_weapon"
const META_PREF := "fs_pref_range"    # preferred engagement range, read by fire control
const META_COVER := "fs_covering"     # covering-fire gunner (stays on the main front)
const META_ORIG_BODY := "fs_orig_body"  # body values we set (suppress_gain, jam_rate, spot_r)

var api = null
var B: Dictionary = {}
var W: Dictionary = {}      # weapon profiles from balance.json "weapons"
var _men: Dictionary = {}   # instance id -> soldier body
# Range-switched fire modes (M7: aimed at range, full auto up close):
# id -> {"b", "cls", "range", "far": {k: v}, "close": {k: v}, "on": bool}
var _modes: Dictionary = {}
var _mode_t := 0.0
var _clones: Dictionary = {}   # instance ids of our class copies
var _body_t := 0.0
var _real_logged: Dictionary = {}
var _overwritten: Dictionary = {}   # body value name -> true once the game was seen resetting it


var types = null   # lib/types.gd, set by main


func setup(a, balance: Dictionary, weapons: Dictionary) -> void:
	api = a
	B = balance
	W = weapons


# Weapon profile name for a man: role_weapon if it names one for his type,
# else his type's weapon (lib/types.gd), else his soldier_class kind ("" =
# stock gun).
func weapon_for(kind: int, role: String = "") -> String:
	var rmap: Dictionary = B.get("role_weapon", {})
	var rw = rmap.get(role, "")
	if role != "" and W.has(str(rw)):
		return str(rw)
	if role != "" and types != null and W.has(types.weapon(role)):
		return types.weapon(role)
	var map: Dictionary = B.get("kind_weapon", {})
	var w = map.get(str(kind), "")
	return str(w) if W.has(str(w)) else ""


func apply(body, brain) -> void:
	if body == null or not is_instance_valid(body):
		return
	var id: int = body.get_instance_id()
	if _men.has(id) and body.has_meta(META_BOOSTED):
		return
	_men[id] = body
	_boost_class(body)
	_give_kit(body)
	if brain != null and is_instance_valid(brain):
		_boost_brain(body, brain)
	_boost_body(body)
	body.set_meta(META_BOOSTED, true)


# Extra suppression decay on top of the game's own, every frame; fire-mode
# switching 4 times a second.
func tick(delta: float, members: Array) -> void:
	_mode_t -= delta
	if _mode_t <= 0.0:
		_mode_t = 0.25
		_switch_modes()
	_body_t -= delta
	if _body_t <= 0.0:
		_body_t = 1.0
		for m in members:
			_boost_body(m)
	var keep: float = pow(float(B.get("suppression_keep_per_s", 1.0)), delta)
	if keep >= 0.999:
		return
	for m in members:
		var s = m.get("suppression")
		if typeof(s) == TYPE_FLOAT and s > 0.0:
			m.set("suppression", s * keep)


func restore_all() -> void:
	for id in _men.keys():
		var body = _men[id]
		if body == null or not is_instance_valid(body):
			continue
		if body.has_meta(META_ORIG_CLS):
			body.set("cls", body.get_meta(META_ORIG_CLS))
			body.remove_meta(META_ORIG_CLS)
		if body.has_meta(META_ORIG_BRAIN):
			var brain = body.get_node_or_null("Brain")
			var orig: Dictionary = body.get_meta(META_ORIG_BRAIN)
			if brain != null:
				for k in orig.keys():
					brain.set(k, orig[k])
			body.remove_meta(META_ORIG_BRAIN)
		if body.has_meta(META_ORIG_BODY):
			var ob: Dictionary = body.get_meta(META_ORIG_BODY)
			for k in ob.keys():
				body.set(k, ob[k])
			body.remove_meta(META_ORIG_BODY)
		if body.has_meta(META_BOOSTED):
			body.remove_meta(META_BOOSTED)
	_men.clear()
	_modes.clear()


# Proof that the boost stays on Future Infantry: any soldier that is NOT a
# member but carries our class copy or markers is put back to normal and
# logged. Returns how many were fixed.
func audit(soldiers: Array, member_ids: Dictionary) -> int:
	var fixed := 0
	for s in soldiers:
		if typeof(s) != TYPE_OBJECT or not is_instance_valid(s) or member_ids.has(s.get_instance_id()):
			continue
		var c = s.get("cls")
		var ours: bool = s.has_meta(META_BOOSTED) or s.has_meta(META_ORIG_CLS)
		if typeof(c) == TYPE_OBJECT and c != null and _clones.has(c.get_instance_id()):
			ours = true
		if not ours:
			continue
		fixed += 1
		if s.has_meta(META_ORIG_CLS):
			s.set("cls", s.get_meta(META_ORIG_CLS))
		if s.has_meta(META_ORIG_BODY):
			var ob: Dictionary = s.get_meta(META_ORIG_BODY)
			for k in ob.keys():
				s.set(k, ob[k])
		for m in [META_ORIG_CLS, META_ORIG_BRAIN, META_ORIG_BODY, META_BOOSTED, META_KIT, META_WEAPON, META_PREF, META_COVER]:
			if s.has_meta(m):
				s.remove_meta(m)
		_men.erase(s.get_instance_id())
	if fixed > 0:
		api.log_warn("future_soldier: audit found %d non-Future-Infantry soldier(s) with the boost; restored." % fixed)
	return fixed


func count() -> int:
	return _men.size()


# ---------------------------------------------------------------------------

func _boost_class(body) -> void:
	var cur = body.get("cls")
	if cur == null or typeof(cur) != TYPE_OBJECT:
		return
	if not body.has_meta(META_ORIG_CLS):
		body.set_meta(META_ORIG_CLS, cur)
	var orig = body.get_meta(META_ORIG_CLS)
	var c = _clone(orig)
	if c == null:
		api.log_warn("future_soldier: could not copy soldier_class for %s" % body.name)
		return
	var wname := weapon_for(int(c.get("kind")), str(body.get_meta("fs_role", "")))
	var prof: Dictionary = W[wname] if wname != "" else {}
	for k in prof.keys():
		if not str(k).begins_with("_"):
			_assign(c, k, prof[k])
	_apply_real(c, wname, prof)
	body.set_meta(META_PREF, float(prof.get("pref_range_m", 30.0)))
	body.set_meta(META_COVER, bool(prof.get("covering_fire", false)))
	var mult: Dictionary = B.get("class_mult", {})
	for k in mult.keys():
		_scale(c, k, float(mult[k]))
	var add: Dictionary = B.get("class_add", {})
	for k in add.keys():
		var v = c.get(k)
		if typeof(v) == TYPE_INT:
			c.set(k, v + int(add[k]))
		elif typeof(v) == TYPE_FLOAT:
			c.set(k, v + float(add[k]))
	body.set("cls", c)
	_clones[c.get_instance_id()] = true
	_setup_modes(body, c, prof)


# A profile's "close" block: values used while the man's target is within
# close.range_m ("spread_k" multiplies the aimed spread). Everything else is
# the far (aimed) setting.
func _setup_modes(body, c, prof: Dictionary) -> void:
	var id: int = body.get_instance_id()
	_modes.erase(id)
	var close = prof.get("close")
	if typeof(close) != TYPE_DICTIONARY:
		return
	var far := {}
	var near := {}
	for k in close.keys():
		if k == "range_m":
			continue
		if k == "spread_k":
			var sp = c.get("spread")
			if typeof(sp) == TYPE_FLOAT:
				far["spread"] = sp
				near["spread"] = sp * float(close[k])
			continue
		var v = c.get(k)
		if typeof(v) == TYPE_FLOAT:
			far[k] = v
			near[k] = float(close[k])
		elif typeof(v) == TYPE_INT:
			far[k] = v
			near[k] = int(close[k])
	_modes[id] = {"b": body, "cls": c, "range": float(close.get("range_m", 25.0)), "far": far, "close": near, "on": false}


func _switch_modes() -> void:
	for id in _modes.keys():
		var md = _modes[id]
		var body = md["b"]
		if not is_instance_valid(body) or not is_same(body.get("cls"), md["cls"]):
			_modes.erase(id)
			continue
		var d := INF
		var br = body.get_node_or_null("Brain")
		if br != null:
			var t = br.get("_target")
			if typeof(t) == TYPE_OBJECT and is_instance_valid(t):
				d = body.global_position.distance_to(t.global_position)
		var r: float = md["range"]
		# 3 m of hysteresis so a man on the edge doesn't flicker between modes
		var want: bool = d <= (r + 3.0 if md["on"] else r)
		if want == md["on"]:
			continue
		md["on"] = want
		var vals: Dictionary = md["close"] if want else md["far"]
		for k in vals.keys():
			md["cls"].set(k, vals[k])


# Live changes, once per man: armour (hp) and extra grenades; and once per
# weapon: magazine in the gun and spare mags to match the new class.
func _give_kit(body) -> void:
	if not body.has_meta(META_KIT):
		body.set_meta(META_KIT, true)
		var hp = body.get("hp")
		if typeof(hp) == TYPE_FLOAT:
			body.set("hp", hp * float(B.get("hp_mult", 1.0)))
		var add: Dictionary = B.get("class_add", {})
		var nades = body.get("grenades")
		if typeof(nades) == TYPE_INT and add.has("grenades"):
			body.set("grenades", nades + int(add["grenades"]))
	var c = body.get("cls")
	if c == null:
		return
	var wname := weapon_for(int(c.get("kind")), str(body.get_meta("fs_role", "")))
	if wname == "" or str(body.get_meta(META_WEAPON, "")) == wname:
		return
	body.set_meta(META_WEAPON, wname)
	var mag = c.get("mag_size")
	var ammo = body.get("ammo")
	if typeof(mag) == TYPE_INT and typeof(ammo) == TYPE_INT:
		body.set("ammo", mini(ammo, mag) if ammo > 0 else ammo)
	var mags = c.get("mags")
	if typeof(mags) == TYPE_INT and typeof(body.get("spare_mags")) == TYPE_INT:
		body.set("spare_mags", mags)


func _boost_brain(body, brain) -> void:
	var mult: Dictionary = B.get("brain_mult", {})
	var mins: Dictionary = B.get("brain_min", {})
	var sets: Dictionary = B.get("brain_set", {})
	if not body.has_meta(META_ORIG_BRAIN):
		var orig := {}
		for k in mult.keys() + sets.keys():
			var v = brain.get(k)
			if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
				orig[k] = v
		body.set_meta(META_ORIG_BRAIN, orig)
	var base: Dictionary = body.get_meta(META_ORIG_BRAIN)
	for k in mult.keys():
		if base.has(k):
			var v: float = float(base[k]) * float(mult[k])
			if mins.has(k):
				v = maxf(v, float(mins[k]))
			brain.set(k, v)
	for k in sets.keys():
		if base.has(k):
			brain.set(k, float(sets[k]))


# Body values (balance: body_set = fixed value, body_mult = times the man's
# own value). Originals are kept in metadata; re-applied every second in
# case the game recomputes them, which is logged once per value.
func _boost_body(body) -> void:
	if body == null or not is_instance_valid(body):
		return
	var sets: Dictionary = B.get("body_set", {})
	var mult: Dictionary = B.get("body_mult", {})
	if sets.is_empty() and mult.is_empty():
		return
	var first: bool = not body.has_meta(META_ORIG_BODY)
	if first:
		var orig := {}
		for k in sets.keys() + mult.keys():
			var v = body.get(k)
			if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT or typeof(v) == TYPE_BOOL:
				orig[k] = v
		body.set_meta(META_ORIG_BODY, orig)
	var base: Dictionary = body.get_meta(META_ORIG_BODY)
	for k in sets.keys():
		if not base.has(k):
			continue
		var want = sets[k]
		if typeof(base[k]) == TYPE_BOOL:
			want = bool(want)
		else:
			want = float(want)
		_put(body, k, want, first)
	for k in mult.keys():
		if base.has(k) and typeof(base[k]) != TYPE_BOOL:
			_put(body, k, float(base[k]) * float(mult[k]), first)


func _put(body, k: String, want, first: bool) -> void:
	var cur = body.get(k)
	if typeof(cur) == TYPE_INT:
		want = int(round(want))
	if cur == want:
		return
	if not first and not _overwritten.has(k):
		_overwritten[k] = true
		api.log_info("future_soldier: the game resets %s on its own (was %s, setting %s again every second)" % [k, str(cur), str(want)])
	body.set(k, want)


func _clone(src):
	if src == null or not is_instance_valid(src):
		return null
	var S = src.get_script()
	if S == null:
		return null
	var c = S.new()
	if c == null:
		return null
	for p in src.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			c.set(p["name"], src.get(p["name"]))
	return c


# Real-world data, two separate effects (balance.json):
#   gun   weapons.<name>._real: the 6.8 mm weapon's real effective range vs
#         the real 5.56 mm weapon the game's stock soldier stands for.
#         gun ratio = real_m / base_real_m; spread = base_spread / ratio
#         (same hit odds at ratio x the distance).
#   optic boost.optic: the M157 fire control every man carries.
#         sight_range = base_sight_range x spot_k (laser rangefinder 1,000 m
#         vs ACOG reliable ~600 m), and spread x spread_k for the ballistic
#         computer (an estimate: no published figure).
# Base values are the stock 5.56 class's (rifleman or LMG).
func _apply_real(c, wname: String, prof: Dictionary) -> void:
	var r = prof.get("_real")
	if typeof(r) != TYPE_DICTIONARY or not bool(B.get("use_real_ranges", true)):
		return
	var base_m: float = float(r.get("base_real_m", 0.0))
	var real_m: float = float(r.get("real_m", 0.0))
	if base_m <= 0.0 or real_m <= 0.0:
		return
	var ratio := real_m / base_m
	var optic: Dictionary = B.get("optic", {})
	var spot_k: float = float(optic.get("spot_k", 1.0))
	var hit_k: float = float(optic.get("spread_k", 1.0))
	_assign(c, "sight_range", float(r.get("base_sight_range", 64.4)) * spot_k)
	_assign(c, "spread", float(r.get("base_spread", 1.0)) / ratio * hit_k)
	if not _real_logged.has(wname):
		_real_logged[wname] = true
		api.log_info("future_soldier: %s gun %d m vs %d m (x%.2f), optic spot x%.2f spread x%.2f: sight %.0f m, spread %.2f" % [wname, int(real_m), int(base_m), ratio, spot_k, hit_k, float(c.get("sight_range")), float(c.get("spread"))])


func _assign(o, key: String, v) -> void:
	var cur = o.get(key)
	if typeof(cur) == TYPE_FLOAT:
		o.set(key, float(v))
	elif typeof(cur) == TYPE_INT:
		o.set(key, int(v))
	elif typeof(cur) == TYPE_BOOL:
		o.set(key, bool(v))
	elif typeof(cur) == TYPE_STRING:
		o.set(key, str(v))


func _scale(o, key: String, k: float) -> void:
	var v = o.get(key)
	if typeof(v) == TYPE_FLOAT:
		o.set(key, v * k)
	elif typeof(v) == TYPE_INT:
		o.set(key, int(round(v * k)))
