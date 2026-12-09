# Native UI integration and a universal unit system: plan

**Goal (the user's words):** "full functionality and freedom whilst maintaining full native system and ui integration."

Mod units (squads, single troops, vehicles, aircraft) should look and work
like the game's own in every place the game shows a unit, while their
behaviour stays mod-owned. The user prefers mod-owned systems over hijacking
game ones, but native look and feel is the point.

## The four native surfaces

| Surface | Game script (from the probe) | What we know |
|---|---|---|
| 1. **Selected-unit card**, bottom left | `res://scripts/ui/hull_card.gd` (Control) for vehicles; `squad_card.gd` / `dossier.gd` likely for infantry | `show_hull(v: Dictionary)` takes a view-model built by `hull_readout.gd` `vm(v, game)`. Layout constants: PAD 16, PHOTO 160x104, PLAN 64x30, ROW_H 20, CREW_H 18, STATUS_H 26, STATS_Y 126, BAR_W 54, CELL 6x11, DOT_R 1.7, DOT_PITCH 5. Drawing helpers: `draw_face`, `_arms`, `_store`, `_crew`, `_status`, `draw_plan`, `_plan_air`. Stores: `hull_readout.gd` `arms(v, st)`, `stores(v)`, `harm(v)`, `KICKER` list, `PHOTO_TOOL`. Panel look: `hud_look.gd` `pane(c, r, density, inner)`, `tile(c, r, state)`, `cap`, `hair`. Ammo: `ammo_readout.gd` `draw_cells`, `ammo_chips.gd`. **Unknown: the vm dict keys.** |
| 2. **Roster tile**, top left | `unit_roster.gd`; inner class `_Item` (Control: `bar`, `e`, `units`, `sig`, `hot`); `entries(fold)`, `_layout`, `picked(it, additive, again)` | Rebuilt every REFRESH 0.25 s. STEP 47x40, KIND_GAP 7, LEFT 18, TOP 66, ROOM 348, ROWS_MOST 4; tile 44x30. Entry `e` keys (vehicle): col, count, faction, fig, group, held, hull, id, key, kind, load, men, mine, order, sq, str, theirs, tone. `sig` is a 12-item change signature whose last item is the icon texture. Icons come from `unit_figures.gd` `texture(faction, fig, hull_kind)`, `DIR` `res://Assets/UI/marks/%s/%s.png`, `BOOK`, `HULL_ORDER`, `hull_name(kind)`. |
| 3. **World mark** over each unit | `unit_marks.gd` (CanvasLayer), inner `Mark`, `_Painter` | `paint(ci, e, hot)` / `paint_on(ci, e, hot)` take the same entry dict as the roster. PLATE 44x30, FIG_BOX 36x17, FIG_MID 22,11.5, FOOT_LINE 24.5, FOOT_BASE 27.5, LIFT_HULL 3.6, LIFT_MEN 2.6, RISE 6, FAR_SCALE 0.82 (96 to 150 zoom), stacking (STACK_*), `_look_scale`, `_look_alpha`, `at(p)`, `rects()`, `entry_of(o)`, `fig_key(faction, fig, kind)`, `_bake(px)` (marks are baked to textures). |
| 4. **Buy-menu card** | `rts_panel.gd` / `rts_sidebar.gd` (to confirm) | The mod has `lib/shop.gd` + `lib/buy_card.gd` (generalised for the squad and the Thunder: category, art_tool, style_tool, count_word, ...). The game's card art: `Assets_UI_cards_*.png` in the game folder. Find out how the native card is built, and whether a mod entry can be added to the game's own buy list. |

Also native: **selection** (`command.select_units(men, hulls, additive)`,
`selected_men`, `selected_vehicles`), **orders** (right-click), **control
groups** (`control_groups.gd`, `hull_groups.gd`), and **hover plates**
(`hover_plate.gd`).

**Key technique, already in use:** `lib/role_ui.gd` compiles a runtime
subclass of the game's `dossier.gd` and `set_script`s it onto
`Main/Command/Dossier`. It overrides `_class_word`, `photo_for`, `_man_row`,
`_card_vm` and `_pips_vm`, and that is how the grenadier and drone operator
get native roster rows, pips and cards. The same approach could subclass
`hull_card.gd` (vm), `unit_roster.gd` (`entries`), `unit_marks.gd`
(`entry_of` / `paint`) and `unit_figures.gd` (`texture`). Mod units would
then flow through the game's own drawing.

Two catches:
- Several mods swapping the same node's script collide. The shared layer must own each subclass, with mods registering into it (the grenadier thread asks for exactly this).
- Overridden signatures must match the live script, so the probe dumps them.

Probe outputs so far: `mods/probe/out/scripts_boot/*.json` (every script's
constants, methods, properties); `mods/probe/out/air_*/snapshot.json`
(roster entries, `roster.png`, `screen.png`). Runtime notes:
- Scripts are compiled from source by DefiladeSE (`compile_script_file`), so `resource_path` is empty: use `api.mod_dir`.
- Game script sources are not available (`source_available: false`), so behaviour is learned by calling and dumping.

## Step 1: a UI probe

Extend `mods/probe` with a UI dump: a hotkey, plus a settings action. It
should be run with game units of each kind selected one at a time: a squad,
a single man, a ground vehicle, the Apache, and our mod units. For each
surface, dump:

- **Card:** the `hull_card` node, its `vm` dict deep (all keys, nested dicts and arrays, textures as resource paths), `level`, `hover`, `_y`, `_chips`. Also the result of `hull_readout.vm(v, game)` called directly for every vehicle kind present, the infantry card's equivalent, and a PNG crop of the card.
- **Roster:** every `_Item`'s `e` and `sig`, plus `entries()` output (this thread already dumps `e`; also check whether `_Item._draw` reads its icon from `sig[11]` or from `unit_figures`).
- **Marks:** `unit_marks` `ours` / `theirs` / `_nodes` entries, a `Mark` instance's props, `_look_scale` / `_look_alpha`, and a PNG of a few marks.
- **Buy menu:** the panel nodes, their entries, the card textures and how a card is built.
- **Icons:** `unit_figures.texture()` for every fig and hull kind. Write the PNGs out, to learn the native icon size and style.
- **Experiments:** each run separately, guarded and reversible:
  - a mod `_Item` / `unit_marks.paint` / `hull_card.show_hull` fed a copied game entry, to see whether the game's own painters can be driven with mod data;
  - whether `unit_figures` caches textures in a way a mod icon can be registered in.

Each experiment writes a PNG so the result can be judged without guessing.

## Step 2: a universal unit layer (scaffolding)

Design one shared library (say `mods/future_soldier/lib/native/` or a
separate library mod other mods can depend on). Any mod unit registers once
and gets every native surface:

```
register_unit({
  id, kind: "squad" | "man" | "vehicle" | "air",
  fig / icon texture, photo texture, title, kicker,
  nodes: () -> Array,            # the 3D bodies / soldiers
  stats: () -> Dictionary,       # card view-model fields (hp, stores, crew rows, status)
  on_select, on_order(at, target), on_recall, ...
})
```

- **Where possible,** feed the game's own painters and cards with entries built from that.
- **Elsewhere,** draw pixel-matched copies from the probe's constants and screenshots.
- **One selection model** that interlocks with `command` (mod units deselect game units and vice versa), shift-add, double-click, control groups, and box select if it can be done.
- **One buy-card path** for squads, single troops and vehicles.

Then move the existing mod units onto it: the FI squad, the grenadier, the AT
drone operator, the Thunder (`lib/thunder_ui.gd`, `thunder_card.gd`), and the
Eagle Eye panels where they show units.

## Step 1 as built: the UI probe

`mods/probe/lib/ui_probe.gd`, run with **Pause** (or F9 → Probe → "UI dump",
or the Mod Dock). The user's run note is [probe-ui-howto.md](probe-ui-howto.md).
One press:

1. **Card tour.** Selects one of our squads, one man, the FI squad and its grenadier and AT drone operator, a ground vehicle, a helicopter and two hulls in turn, using the game's own `select_units`. For each it dumps and crops the dossier's card parts (`_hull_card`, `_card`, `_squad`, `_pips`...). Then it puts the player's selection back.
2. **Direct calls.** `hull_readout.vm(v, game)` and its helpers for every vehicle kind on the map; dossier `_card_vm`, `_man_row`, `_squad_vm` and `_pips_vm` for one man of each kind and one squad of each figure.
3. **Surfaces.** The roster (every `_Item`'s variables, `entries()`), the marks (entries, `Mark` nodes, look scale and alpha, bake caches), the icons (`unit_figures.texture()` for every fig and hull kind, both sides, as PNGs) and the buy menu (each tab via `show_category`, each card's variables, children, art and crop).
4. **Experiments**, each undone straight after and written as a PNG with a one-line verdict: `icon_register`, `paint`, `item`, `item_live`, `card`, `card_live`, `buy_card` (what each tries is in the file header).

It also dumps every UI script's inner classes (`_Item`, `Mark`, `_Painter`,
`_Face`, `ProductionCard`...), which the boot dump couldn't reach.

## Step 2 as built: the native unit layer

Code: `mods/future_soldier/lib/native/` (`units.gd` hub, `tiles.gd`,
`marks.gd`, `card.gd`, `look.gd`, `buy.gd`). The Thunder is on it through
`lib/thunder_native.gd`. It lives in future_soldier for now, but nothing in it
is FI-specific. Mods find it with `Engine.get_meta("native_units")`, and the
first mod to make one owns it, so it can move into its own library mod later
without changing callers.

### Register once

A mod defines a **type** once, then hands over its bodies:

```gdscript
var hub = Engine.get_meta("native_units")
hub.define_type("thunder", {
	"kind": "air",                       # air | vehicle | man | squad | munition
	"title": "Thunder UAV", "kicker": "TILT-ROTOR UAV",
	"icon": mark_tex, "photo": photo_tex, "lift_m": 3.6,
	"tile_vm": func(b): return {"count": str(b.hellfires), "str": hp_frac, "lit": b.flying(), "line": fuel_or_-1},
	"card_vm": func(b): return {...},    # see card.gd header
	"tip": func(b): return "...",
	"on_order": func(nodes, ctx): ...,   # right click; ctx has screen, ray_o, ray_dir, shift, target
	"on_button": func(b, id): ...,       # card buttons; "watch" is built in
	"on_select": func(nodes): ...,       # this type's selection changed
	"draw_selected": func(ci, b, cam): ...,
})
hub.sync("thunder", bodies)              # each tick: add new, drop gone (or add / remove)
hub.buy.add("thunder", card_cfg, on_buy, on_cancel, state_fn, enabled_fn)
```

Surfaces per kind: everything but `munition` gets a tile, mark, card and
selection; `munition` gets a mark only (the AT drone in flight). Any surface
can be switched off in the spec.

### What each surface does

| Surface | How | Native or copy |
|---|---|---|
| Roster tile | Own Controls laid on the roster's grid (STEP, KIND_GAP, LEFT, TOP, ROOM) after its last vehicle tile, one KIND_GAP between types | Copy, painted by `look.plate()` |
| World mark | A plate over the unit, scaled and faded with the game's `_look_scale` / `_look_alpha`, hidden with the game's marks layer, on the same canvas layer | Copy, same `look.plate()` as the tile, so the two always match |
| Unit card | Bottom left where the game's hull card sits, drawn from the type's `card_vm` (kicker, title, gold line, track, stats, plan word, store cells or dots, switch chips, crew-style rows, order buttons, status, buttons) | Copy, laid out on `hull_card.gd` constants |
| Order lines | While selected, the type's `order_line(node)` lines go through **our own instance of the game's `order_ink.gd`** (begin / order / flush / end each frame), so they get the game's darts, edge, grow-in and goal marks. Self-check on its `strokes` counter; if it never draws, or `begin()` takes over `command._ink`, the type's 2D `draw_selected` is used instead | Game's own |
| Panel look | `hud_look.gd` `pane` / `tile` when they're static functions | Game's own |
| Buy card | `lib/shop.gd` + `buy_card.gd` (game card look when found); every entry of a tab shares one row `NativeBuyRow_<tab>` | Mod card in the game's look |
| HUD strip | `hub.strip_y()`: bottom of roster plus our tiles, for the DATALINK line and panels | n/a |

### One selection, interlocked with the game's

- **Picking ours:** click a tile, a mark or the model (within 26 px of it on screen). Shift adds or toggles, a double-click looks at it, Esc clears.
- **Interlock:** picking ours without shift clears the game's selection (`select_units([], [], false)`). The game picking anything without shift clears ours (watched every 0.25 s). So a mixed selection only comes from shift, as in the game.
- **Box select:** the game's own drag box. While `command._boxing` is true the hub reads `_box_from` / `_box_to`; on release it selects ours inside the box too.
- **Control groups:** Ctrl+1..9 stores ours, 1..9 recalls them (shift adds), double tap looks. The game's own groups are left to the game, so one number can hold both.
- **Orders:** right click goes to each selected type's `on_order` once, with all its selected nodes. The click is swallowed only when no game unit is selected, so a mixed selection orders both.
- **Clicks on game panels** (dossier, roster and sidebar, from their own `used_rect()`) and on our tiles and card are left alone.
- **Signals:** `selection_changed(nodes)` and `game_selection_changed(men, hulls)`, which Eagle Eye asked for instead of polling `selected_men`.

### Card controls and target pick

Every unit's card can carry controls (card_vm keys, `lib/native/card.gd`):

- **`orders`**: rows of order buttons, laid out like `hull_card.gd`'s own (`_auto_btn` 268 x 22 at PAD 16). Each is `{id, label, lit, off, pick}`. `lit` (gold) means the unit is doing it now, and `off` greys it out. A click goes to `on_button(node, id)`.
- **`switches`**: `ammo_chips.gd`-style switch chips under the stores (GAP 8, H 22, ROW 30, switch 17 x 9), as `{id, label, on, off}`. A click goes to `on_switch(node, id, !on)`, or else to `on_button`.
- **Stores**: cells and the count take the game's ammo ink (`ammo_readout.gd` `band_of` / `ink`) when those are static functions, else white / orange / red by level.
- **Target pick** (`hub.begin_pick(id, button)`, armed by a `pick: true` order button):
  - The cursor becomes the OS cross, and every frame the hub offers the game's attack pointer (`command._pointer_marks.offer(ATTACK_MOVE)`).
  - The type's `pick_mark(node, button, ctx)` gets red brackets, and "TARGET · ESC" shows by the cursor.
  - The next left click in the world goes to `on_pick(node, button, ctx)`. `ctx` is as for `on_order`, plus `under` = `command.hover_target()`.
  - A message ends the pick; `""` keeps it armed.
  - Esc, a right click, losing the unit or its selection, or the game selecting anything cancels it.
  - Clicking the button again cancels it too.

**Placement:** the card sits where the game's hull card sits.
- With no game unit selected, the dossier can still show panels down there, such as its command strip and chips. Those draw on a canvas layer over ours.
- So the card stands on top of whichever of the dossier's parts are visible (`card.gd` `DOSSIER_PARTS`).
- It logs once which parts it moved above ("native card: moved above...").

**Thunder pictures:** `python tools/thunder_photo.py` renders both from `models/thunder.json`:
- `art/thunder_photo.png` is the unit-card photo.
- `art/thunder_card.png` is the buy art: 512 x 424, nose right, lit warm, as the game's vehicle buy art.
- Re-run it after any model change.

The Thunder uses all of them:

- **Order rows:** ORBIT (a toggle, `set_orbit`), HOVER (`hover_here`, lit while HOLD) and TARGET (pick → `order_hellfire_on`). Then a second row: FIRE AT WILL / ORDERS / HOLD FIRE (`b.weapons`).
  - All are greyed when Hellfires are Off in Settings.
  - FIRE AT WILL is also greyed when the setting is Orders, because it only acts on Auto.
- **AUTO RE-ARM** switch (`b.auto_rearm`).
- **HOLD state:** status "HOVERING", ORBIT step on the track.

### Probe results (the user's run, `out/ui_2026-12-09T20-29-42`)

| Experiment | Verdict | Means |
|---|---|---|
| `icon_register` | `take_over_path` on `res://Assets/UI/marks/<blue\|red\|rebels>/<fig>.png` works: `unit_figures.texture()` returns our texture, `has_own` is true | A mod fig can be registered for every icon surface |
| `paint` | 36 of 36 cells drew, mod fig included | `unit_marks.paint` / `paint_on` can draw mod entries |
| `item`, `item_live` | new `_Item`s draw; a live tile's icon follows `sig` (its last item) | The roster's own tile can be driven |
| `card` | a fresh `hull_card.gd` draws both the game vm and a mod vm | Our card can be the game's card on our own instance |
| `card_live` | the live card did not change with a mod vm | Don't feed the live card; use our own instance |
| `buy_card` | a copied card alone was blank; inside the grid it showed | Buy cards must live in the game's grid (or be built by it) |

That run had no Apache or Thunder selected and no order lines, so the next
run adds `order_ink.json` and the `order_ink` experiment.

### Switches waiting on the probe

The copies are behind one painter each, so each can be switched once the
probe's experiments answer:

- `exp_paint` / `exp_item` show `unit_marks.paint` or `_Item` drawing a mod entry, and `exp_icon_register` shows a mod icon registered with `unit_figures`: then `look.plate()` hands tiles and marks to the game's painter, with an entry built from `tile_vm` (keys from `roster.json`).
- `exp_card` / `exp_card_live` show `hull_card.show_hull` drawing a mod vm: then `card.gd` becomes an adapter from `card_vm` to the game's vm keys (from `vm_direct.json`), on our own `hull_card.gd` instance.
- `exp_buy` shows a copied `ProductionCard` living in the game's grid: then `buy.gd` can put cards in the grid itself rather than a row under it.
- `look.gd` colours and offsets get matched against the crops either way.

### Not done yet (next steps on the layer)

- **One owner per hooked game script.** `role_ui.gd`'s `dossier.gd` swap moves under the layer as `native/dossier_hook.gd`. Mods register `word`, `photo`, `row`, `card` and `pips` handlers rather than swapping the script themselves (the grenadier and modding guide answers).
- **Badges over game units.** `type_badges.gd` becomes a `badge(node, icon)` surface on the marks layer.
- **Sensor and target registry** for Eagle Eye: team, AABB or centre, sight and alive for each registered unit, plus a shared cursor-ray picker for F3 / F7. Today the Thunder still feeds `link.extra_uavs` itself.
- **Enemy engagement** (AA, MANPADS and missile warning seeing mod air units): game-side lists, not UI. Out of this layer's scope.
- **Placement:** mod tiles always go after the game's last tile. Mod infantry tiles can't sit among game infantry without moving game tiles.

### Order for the rest

1. **Thunder:** done (tile, mark, card, selection, box, groups, buy card on the layer). `thunder_ui.gd` and `thunder_card.gd` are no longer loaded; delete them once the user is happy.
2. **The dossier hook** (`native/dossier_hook.gd`, with `role_ui.gd` moved onto it). All three FI items below show through the game's own dossier, so this comes first. Card handler keys come from the probe's `infantry_direct.json`.
3. **AT drone operator.** Most missing surfaces, and his drone is already a mod body: register the drone as a `munition` type (mark while flying, optional camera follow), and put "AT DRONES n/3" plus the drone in the air on his native card via a card handler. F7 can become a card button later.
4. **Grenadier.** Launcher rounds as a store row on his native card (same handler), and his badge on the layer's badge surface instead of `type_badges.gd`.
5. **FI squad.** Already game-native, so only polish: its buy card through `hub.buy` (shared Infantry row), and the Eagle Eye tactics panel as a section of the squad card, with the HUD placed by `strip_y()`.

## Inputs from the other threads

The Eagle Eye, modding guide, grenadier and drone operator threads were each
asked to write how their feature hooks into the game's UI, selection, cards
and buying (native, hijacked or mod-owned), and what they'd want from a
universal system. Their answers go in
[native-integration-survey.md](native-integration-survey.md). Read it
before designing step 2.

## Rules

- Don't launch the game to verify each change: the user playtests. Compile with `bash tools/check_mods.sh`.
- The probe is a modder tool: it can call game methods, but must not change a match in ways a player would notice, unless an experiment is meant to.
- Leave other threads' uncommitted edits alone (`lib/overlay.gd`, `lib/overlay_cpu.gd`, `lib/datalink.gd`, `lib/posture.gd` have some).
