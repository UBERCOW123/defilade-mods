extends RefCounted
# The Future Infantry unit types: one registry (balance.json "types") that
# every module reads, so a type is defined in one place instead of being
# spread over squad, boost, role_ui, posture and skin.
#
# A type is the man's fs_role meta (gunner, pusher, rifle, grenadier,
# at_drone). Each entry gives:
#   title, tag      what the game's unit panel, roster rows and squad pips
#                   show instead of his game kind's NAME / TAG (lib/role_ui.gd)
#   weapon_word     replaces the kind's weapon word on the squad pips (AR,
#                   LMG); optional
#   card            his photo in the unit panel (512x424 like the stock
#                   cards; tools/type_cards.py)
#   kind            the game soldier_class kind his body is built on. The game
#                   switches on kind all over (AI, animation, buy menu), so
#                   a type keeps one and is cloned from it (boost.gd gives
#                   every man his own copy of that class) rather than being
#                   a new kind number the game has never heard of
#   weapon          weapon profile (balance "weapons") he carries
#   base_of_fire    true: he stays back as the base of fire when the squad
#                   bounds (posture.gd)
#   rank            garrison order: lower posts first (posture.gd)
#   short           his word in the mod's own squad panel ("MG", "M8")
#
# squad.roles lists the nine men by type; the kinds sent to the game's
# _spawn_squad come from it, so the two can't drift apart.

var B: Dictionary = {}
var T: Dictionary = {}


func setup(_api, balance: Dictionary) -> void:
	B = balance
	T.clear()
	for k in balance.keys():
		if str(k).begins_with("_") or typeof(balance[k]) != TYPE_DICTIONARY:
			continue
		T[str(k)] = balance[k]
	Engine.set_meta("fs_types", self)


func release() -> void:
	if Engine.has_meta("fs_types") and Engine.get_meta("fs_types") == self:
		Engine.remove_meta("fs_types")


func has(r: String) -> bool:
	return T.has(r)


func names() -> Array:
	return T.keys()


func of(r: String) -> Dictionary:
	return T.get(r, {})


func get_field(r: String, key: String, d = null):
	return (T.get(r, {}) as Dictionary).get(key, d)


func role_of(m) -> String:
	if typeof(m) != TYPE_OBJECT or m == null or not is_instance_valid(m) or not m.has_meta("fs_role"):
		return ""
	return str(m.get_meta("fs_role"))


func has_trait(m, key: String) -> bool:
	return bool(get_field(role_of(m), key, false))


func rank(m) -> int:
	return int(get_field(role_of(m), "rank", 3))


func kind(r: String) -> int:
	return int(get_field(r, "kind", 0))


func weapon(r: String) -> String:
	return str(get_field(r, "weapon", ""))


func short(r: String) -> String:
	return str(get_field(r, "short", r))


# The game kind of each slot of a squad, from its list of types; types not in
# the registry fall back to fallback[i] (squad.kinds), else rifleman.
func kinds_for(roles: Array, fallback: Array = []) -> Array:
	var out := []
	for i in roles.size():
		var r := str(roles[i])
		if T.has(r):
			out.append(kind(r))
		elif i < fallback.size():
			out.append(int(fallback[i]))
		else:
			out.append(0)
	return out


# The type a body of game kind k gets when nothing else says: the first type
# in squad order built on that kind.
func default_for_kind(k: int, roles: Array) -> String:
	for r in roles:
		if T.has(str(r)) and kind(str(r)) == k:
			return str(r)
	for r in T:
		if kind(r) == k:
			return r
	return "drone_op" if k == 6 else ""


# Hand out the squad's types to its bodies: per game kind, the bodies (in
# squad order) take that kind's types in squad.roles order, so the specials
# listed last (grenadier, AT drone operator) go to the last rifleman bodies,
# as before. Bodies beyond the list get their kind's default type.
func assign(bodies: Array, roles: Array) -> void:
	var queue := {}
	for r in roles:
		var rs := str(r)
		if not T.has(rs):
			continue
		var k := kind(rs)
		if not queue.has(k):
			queue[k] = []
		queue[k].append(rs)
	for b in bodies:
		var k := body_kind(b)
		var q: Array = queue.get(k, [])
		if q.size() > 0:
			b.set_meta("fs_role", q.pop_front())
		else:
			b.set_meta("fs_role", default_for_kind(k, roles))


static func body_kind(b) -> int:
	var c = b.get("cls")
	return int(c.get("kind")) if c != null and typeof(c) == TYPE_OBJECT else 0
