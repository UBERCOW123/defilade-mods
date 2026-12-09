extends RefCounted
# Native units: buy cards (lib/native/units.gd). One path for every mod buy
# card: each entry is a lib/shop.gd + lib/buy_card.gd card (the game's card
# look when it can be found), and every entry of one buy tab shares one row
# under the game's card grid ("NativeBuyRow_<category>"), so cards from
# different units or mods sit side by side instead of stacking rows.
#
#   add(id, cfg, on_buy, on_cancel, state, enabled)
#     cfg      the shop.gd card config (card_title, card_note, card_art,
#              art_tool, style_tool, category, men, is_unit, count_word...)
#     state    Callable() -> shop.gd state {price, affordable, locked,
#              progress, secs_left, queued, active, cap, mod_text}
#     enabled  Callable() -> bool (a Settings switch); off: the card goes away

var api = null
var entries: Array = []   # {"id", "shop", "state", "enabled"}
var _shop = null
var _card = null


func setup(a, shop_script, card_script) -> void:
	api = a
	_shop = shop_script
	_card = card_script


func add(id: String, cfg: Dictionary, on_buy: Callable, on_cancel: Callable, state: Callable, enabled: Callable = Callable()) -> bool:
	if _shop == null or _card == null:
		return false
	for e in entries:
		if e["id"] == id:
			return true
	var c := cfg.duplicate()
	c["row_name"] = "NativeBuyRow_%d" % int(c.get("category", 2))
	if not c.has("card_name"):
		c["card_name"] = "NativeBuyCard_" + id
	var s = _shop.new()
	s.setup(api, c, _card, on_buy, on_cancel)
	entries.append({"id": id, "shop": s, "state": state, "enabled": enabled})
	return true


func tick(g) -> void:
	for e in entries:
		var on: bool = not e["enabled"].is_valid() or bool(e["enabled"].call())
		if on:
			e["shop"].tick(g, e["state"].call())
		else:
			e["shop"].release()


func release() -> void:
	for e in entries:
		e["shop"].release()
