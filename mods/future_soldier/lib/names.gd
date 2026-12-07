extends RefCounted
# Names for Future Infantry men, in the same format as the game's own
# soldiers: the service record's FIRST and LAST in capitals, nickname empty.
# (Seen in the probe: FINN SCHMIDT, MARCUS MARTIN, HUGO ROSSI...; record.role
# is the soldier kind and drives the role icon, so we leave it alone.)
#
#   first rifleman : names.leaders[squad number]  (REX for the first squad)
#   M250 gunner    : names.gunners[squad number]  (BRUCE for the first squad)
#   everyone else  : a first name from names.first
#   surnames       : names.last, never repeated in a match
#
# Each man's intended name is stored on him (meta fs_name) and re-applied
# whenever his service record doesn't show it: records can be created after
# the spawn frame or replaced when squads are re-formed.

const META_NAME := "fs_name"
const META_INDEX := "fs_index"
const META_COUNTER := "fs_squad_counter"
const META_USED := "fs_used_names"

var api = null
var N: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _late := 0      # names applied after the spawn frame (diagnostic)


func setup(a, cfg: Dictionary) -> void:
	api = a
	N = cfg
	_rng.randomize()


# Future Infantry squad numbers 0, 1, 2... per match (kept on Main, so it
# resets with each new match and survives Reload Mods).
func next_index(g) -> int:
	var n: int = int(g.get_meta(META_COUNTER, 0))
	g.set_meta(META_COUNTER, n + 1)
	return n


# Choose names for a freshly spawned squad (bodies in spawn order).
func assign(g, bodies: Array, idx: int) -> void:
	var used: Dictionary = g.get_meta(META_USED, {})
	var leader_done := false
	var gunner_done := false
	var applied := 0
	for b in bodies:
		if b.has_meta(META_NAME):
			continue
		var k := _kind(b)
		var first := ""
		if k == 0 and not leader_done:
			first = _from(N.get("leaders", ["REX"]), idx)
			leader_done = true
		elif k == 1 and not gunner_done:
			first = _from(N.get("gunners", ["BRUCE"]), idx)
			gunner_done = true
		else:
			first = _random(N.get("first", []))
		var last := _surname(used)
		used[last] = true
		b.set_meta(META_NAME, [first, last])
		if _apply(g, b):
			applied += 1
	g.set_meta(META_USED, used)
	api.log_info("future_soldier: Future Infantry squad %d named (%d/%d records ready)" % [idx + 1, applied, bodies.size()])


# Re-apply stored names where a record is missing them. Returns how many
# were (re)written this call.
func ensure(g, members: Array) -> int:
	var n := 0
	for b in members:
		if b.has_meta(META_NAME) and _apply(g, b):
			n += 1
	if n > 0:
		_late += n
		if _late <= 30:
			api.log_info("future_soldier: re-applied %d Future Infantry name(s) (records created or replaced after spawn)" % n)
	return n


func name_of(b) -> String:
	if not b.has_meta(META_NAME):
		return ""
	var nm: Array = b.get_meta(META_NAME)
	return "%s %s" % [nm[0], nm[1]]


# ---------------------------------------------------------------------------

# Writes the stored name into the man's service record if it differs.
func _apply(g, b) -> bool:
	var rec = b.get("record")
	if rec == null or typeof(rec) != TYPE_OBJECT or not is_instance_valid(rec):
		return false
	var nm: Array = b.get_meta(META_NAME)
	var first := str(nm[0])
	var last := str(nm[1])
	if str(rec.get("first")) == first and str(rec.get("last")) == last:
		return false
	if first != "":
		rec.set("first", first)
	if last != "":
		rec.set("last", last)
	_clear_talk_cache(g, b, rec)
	return true


func _from(list, i: int) -> String:
	if typeof(list) != TYPE_ARRAY or list.is_empty():
		return ""
	return str(list[i % list.size()])


func _random(list) -> String:
	if typeof(list) != TYPE_ARRAY or list.is_empty():
		return ""
	return str(list[_rng.randi_range(0, list.size() - 1)])


func _surname(used: Dictionary) -> String:
	var pool = N.get("last", [])
	if typeof(pool) != TYPE_ARRAY or pool.is_empty():
		return ""
	var open := []
	for s in pool:
		if not used.has(str(s)):
			open.append(str(s))
	if open.is_empty():
		return _random(pool)
	return str(open[_rng.randi_range(0, open.size() - 1)])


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
