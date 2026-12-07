extends RefCounted
# Names for Future Infantry men, in the same format as the game's own
# soldiers: the service record's FIRST and LAST in capitals, nickname empty.
# (Seen in the probe: FINN SCHMIDT, MARCUS MARTIN, HUGO ROSSI...; record.role
# is the soldier kind and drives the role icon, so we leave it alone.)
#
#   squad leader : names.leaders[squad number]  (REX for the first squad)
#   M250 gunner  : names.gunners[squad number]  (BRUCE for the first squad)
#   everyone else: a first name from names.first
#   surnames     : names.last, never repeated in a match
#
# The pools are kept apart from the stock US names so Future Infantry are
# recognisable on cards, in the dossier and in radio chatter.

const META_NAMED := "fs_named"
const META_INDEX := "fs_index"
const META_COUNTER := "fs_squad_counter"
const META_USED := "fs_used_names"

var api = null
var N: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func setup(a, cfg: Dictionary) -> void:
	api = a
	N = cfg
	_rng.randomize()


# Number Future Infantry squads 0, 1, 2... per match (kept on Main, so it
# resets with every new match and survives Reload Mods).
func squad_index(g, sq) -> int:
	if sq.has_meta(META_INDEX):
		return int(sq.get_meta(META_INDEX))
	var n: int = int(g.get_meta(META_COUNTER, 0))
	g.set_meta(META_COUNTER, n + 1)
	sq.set_meta(META_INDEX, n)
	return n


func name_squad(g, sq, bodies: Array, leader_body) -> void:
	var idx := squad_index(g, sq)
	var used: Dictionary = g.get_meta(META_USED, {})
	var gunner_named := false
	if leader_body == null and not bodies.is_empty():
		leader_body = bodies[0]
	for b in bodies:
		if b.has_meta(META_NAMED):
			if _kind(b) == 1:
				gunner_named = true
			continue
		var rec = b.get("record")
		if rec == null or typeof(rec) != TYPE_OBJECT:
			continue
		var first := ""
		if is_same(b, leader_body):
			first = _from(N.get("leaders", ["REX"]), idx)
		elif _kind(b) == 1 and not gunner_named:
			first = _from(N.get("gunners", ["BRUCE"]), idx)
			gunner_named = true
		else:
			first = _random(N.get("first", []), "")
		var last := _surname(used)
		if first != "":
			rec.set("first", first)
		if last != "":
			rec.set("last", last)
			used[last] = true
		b.set_meta(META_NAMED, true)
		_clear_talk_cache(g, b, rec)
	g.set_meta(META_USED, used)
	api.log_info("future_soldier: named Future Infantry squad %d" % (idx + 1))


# ---------------------------------------------------------------------------

func _from(list, i: int) -> String:
	if typeof(list) != TYPE_ARRAY or list.is_empty():
		return ""
	return str(list[i % list.size()])


func _random(list, fallback: String) -> String:
	if typeof(list) != TYPE_ARRAY or list.is_empty():
		return fallback
	return str(list[_rng.randi_range(0, list.size() - 1)])


func _surname(used: Dictionary) -> String:
	var pool = N.get("last", [])
	if typeof(pool) != TYPE_ARRAY or pool.is_empty():
		return ""
	var free := []
	for s in pool:
		if not used.has(str(s)):
			free.append(str(s))
	if free.is_empty():
		return _random(pool, "")
	return str(free[_rng.randi_range(0, free.size() - 1)])


func _kind(b) -> int:
	var c = b.get("cls")
	if c == null:
		return -1
	var k = c.get("kind")
	return int(k) if typeof(k) == TYPE_INT else -1


# squad_talk caches names it has already used in radio chatter; drop any
# entry for this man so the new name is picked up.
func _clear_talk_cache(g, b, rec) -> void:
	var talk = g.get("squad_talk")
	if talk == null or typeof(talk) != TYPE_OBJECT:
		return
	var bid: int = b.get_instance_id()
	var rid = rec.get("id")
	for prop in ["_names", "_name_team"]:
		var d = talk.get(prop)
		if typeof(d) != TYPE_DICTIONARY:
			continue
		for k in d.keys():
			if typeof(k) == TYPE_OBJECT and is_same(k, b):
				d.erase(k)
			elif typeof(k) == TYPE_INT and (k == bid or (typeof(rid) == TYPE_INT and k == rid)):
				d.erase(k)
