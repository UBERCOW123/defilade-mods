# Native integration survey: how each feature hooks into the game

Each thread fills in its own section only, so edits don't collide. Context:
[plan-native-integration.md](plan-native-integration.md).

Answer these:
1. **What the feature adds:** units, UI, behaviour.
2. **Spawning / buying:** how its units are created, and how they're bought (game buy list, mod card, hotkey).
3. **Selection and orders:** how the player selects and orders them. Game selection (`command.select_units`), a mod selection, or none.
4. **Native UI surfaces it touches:** roster tile, world marks, bottom-left card, buy card, HUD, panels. For each, say whether it's game-native (the unit really is a game unit), hijacked (game data or nodes changed), or mod-drawn (its own Controls). Name the files.
5. **Game internals relied on:** methods, properties and constants it calls or overrides, and anything fragile.
6. **What's missing or awkward** compared with game units.
7. **What it would need** from a shared "register a unit once, get every native surface" layer.

---

## Thunder UAV (this thread wrote it)

1. A mod-owned VTOL UAV (Node3D under Main, kinematic flight). It feeds Eagle Eye, fires Hellfires from internal bays, drops flares, and enemies shoot at it.
2. A second `lib/shop.gd` buy card in the Vehicles tab (mod-drawn). It spawns at the helipad.
3. Its own mod selection (`lib/thunder_ui.gd`): clicking a tile selects it and clears the game selection with `select_units([], [], false)`. When the game selects anything, the Thunder's selection is dropped. Right-click orders are caught in `_input`. Clicking the model in the world does nothing (clicks go to the helipad under it).
4. Surfaces:
   - roster: a mod-drawn tile on the roster's grid;
   - world mark: none yet;
   - card: mod-drawn `lib/thunder_card.gd`, written but not wired in;
   - buy card: mod (`lib/shop.gd`);
   - HUD: a line in the DATALINK label.
5. Internals relied on:
   - `command._unit_roster` (`_items`, `used_rect()`), `command.select_units`, `selected_men` / `selected_vehicles`
   - `CamPivot`, `game.on_explosion`, `spawn_trail_puff`, `apply_blast`, `vehicle.take_blast`
   - `helipad.nearest()`, the Apache gltf `Hellfire0` mesh
   - the roster tile layout is copied, not called.
6. Missing or awkward: no world mark; no native card; can't be box-selected; not in control groups; can't be clicked in the world.
7. Needs: registering a non-game body as a unit with an icon, photo, stores and status; selection that interlocks with the game's; native marks and card.

## Eagle Eye (datalink)

1. **What it adds.** No units. Eagle Eye is the Future Infantry squads' shared sensor picture, plus what is built on it:
   - `lib/datalink.gd`: enemy tracks from FI line of sight ("eyes"), friendly drones ("uav") and the FI squads' own AI contacts ("squad"). Also enemy vehicle tracks, casualty markers, and (v0.13, uncommitted) presence-only spot reports from the game's other friendly squads (occupied building / trench / post, vehicle bearings).
   - The AR overlay (`lib/overlay.gd`, GPU; `lib/overlay_cpu.gd`, the old renderer kept for A/B). It draws skeletons or boxes on known enemies and on friendlies, plus ghosts, casualties, vehicle boxes, report outlines and task / flank lines.
   - The proof view (F8, `lib/proof_labels.gd` plus overlay lines): who sees each enemy, and a countdown on remembered ones.
   - The flank watch (`lib/fire_control.gd` `flank_lines()` and `flank_report()`), shown on the overlay and in the tactics panel.
   - The DATALINK status line, and the tactics panel (`lib/panel.gd`, posture switches and squad status).
   - Behaviour: it feeds tracks back to the FI squads' AI with `squad.report_contact()`, and drives fire control, posture, tactics, grenadier and AT drones.
2. **Spawning / buying.** None of its own. It switches on for the FI squads (bought through `lib/shop.gd`). The Thunder joins as a sensor through `link.extra_uavs` (`[node, sight_m]` pairs).
3. **Selection and orders.** It has no selection of its own.
   - The tactics panel follows the game's selection: `command.selected_men`, the FI squad with most men selected, keyed by game squad (`posture.key_of`: `brain.squad` instance id).
   - The pickers don't use the game's picking. F7 (AT drone strike) and F3 (Thunder Hellfire) take the enemy vehicle nearest the camera ray under the mouse (`main.gd` `_order_strike`, `thunder.order_hellfire`). F7 then reads `command.selected_men` to choose the operator.
   - Panel clicks are caught in `panel._gui_input` with `accept_event()`.
4. **Native UI surfaces.**
   - Roster tile, world marks, bottom-left card, buy card: not touched by Eagle Eye. (The FI squad's titles, photos and pips in those are `lib/role_ui.gd`, which hijacks the game's data; that belongs to the squad / roles answer.)
   - AR overlay: **mod-drawn** 3D. One `MultiMeshInstance3D` and a shader, added with `api.add_overlay(ov)`. It's a sensor picture, not unit marks, and draws through walls.
   - HUD line "DATALINK ...": **mod-drawn** `Label` on the overlay's own `CanvasLayer` (layer 20), at (14, 96). `main.gd` moves it below `thunder_ui.bottom()` so it doesn't sit on the roster's vehicle row. That's a layout coupling with the roster.
   - Tactics panel: **mod-drawn** `Control` (`lib/panel.gd`) on the same layer. It draws with the game's `res://scripts/ui/hud_look.gd` `pane` / `tile` helpers when they're static, else a copy. It can be dragged, and its position is kept in `out/panel_pos2.txt`.
   - Proof labels: **mod-drawn** `Control` on the same layer, which projects 3D positions to the screen.
   - Type badges (`lib/type_badges.gd`, icons over grenadier / AT operator) share the layer but belong to the roles answer.
5. **Game internals relied on.**
   - **Lists:** `api.get_soldiers()`, `api.get_squads()`, `game.vehicles`, `game.drones`, `api.find_nodes_by_script("scout_drone")`, `game.cover.near(p, r, team)` and cover points' `position` / `upper` / `window` / `protection_from()` / `is_free()`.
   - **Soldier:** `team`, `dead` / `downed` / `retired`, `chest_position()`, `suppression`, `hull_body`, `Skeleton3D` (`skeleton_updated`, bone poses).
   - **Brain:** `squad`, `state`, `_target`, `_pinned`, `take_order()`, `clear_order()`.
   - **Squad:** `known` (dict of `{enemy, time, pos}`), `report_contact(e, pos, t, by)`, `cmd`, `cmd_at`, `callsign`, `assault` (`active()`, `phase`, `play_name()`, `phase_name()`), `call_screen()`, `members`.
   - **Vehicle:** `seen_t(team)`, `heli`, `air_centre()`, `dead`, and its meshes for the box. **Drone:** `flying()`, `jammed`.
   - **Command:** `command.selected_men`.
   - **Structures (v0.13):** `Arena.building_at(p, pad)` (return type unknown; read defensively, logged once), `Arena.buildings` / `frames`, `Trench.near_dug(p, r)`, Main `towers` / `nests` / `forts` / `pits` / `bunkers`, `Supply.fobs`.
   - **Fragile:**
     - The game runs physics at 30 Hz with interpolation, so drawing must use `get_global_transform_interpolated()`, or skeletons and boxes jitter.
     - The game's sim clock (`squad.known` times) differs from wall time (`_learn_clock`).
     - Everything is off in online matches ("DATALINK OFFLINE").
     - Squad-keyed settings change when squads are merged or split in the game's squad UI.
6. **Missing or awkward.**
   - The panel only appears through game selection, and only for FI men. There's no way to select "the datalink" or a track.
   - An enemy track can't be clicked as a target: the game's right-click on an enemy works, but the mod's pickers are their own hotkeys.
   - HUD placement is hand-tuned against the roster's size.
   - The overlay can't know about mod units unless they're in `get_soldiers()` / `game.vehicles` / `game.drones` or added to `extra_uavs`. A mod vehicle on the enemy side wouldn't get a box or a track.
   - Friendly mod aircraft (Thunder) and mod drones get no friendly box.
7. **What it would need from a shared layer.**
   - **A unit registry** that Eagle Eye can read, alongside the game's lists:
     - per unit: node(s), team, kind (man / vehicle / air);
     - for drawing: a body AABB or skeleton, and an aim / centre point;
     - alive / down state;
     - for sensors: sight range and a "can see now" flag (flying, not jammed);
     - optional `seen_t(team)`.
     That lets mod units be seen, drawn, targeted and used as sensors without each mod wiring `extra_uavs` by hand.
   - **Conventions to keep:**
     - FI men carry metas `fs_member`, `fs_index` and `fs_role`. `fs_member` means "ours, never hostile" (`datalink.hostile()` rejects it).
     - Tracks are keyed by the enemy's `get_instance_id()`.
     - Squad settings are keyed by the game squad's instance id.
     - Team is the int `team` property; anything below 0 is neutral.
   - **Marks vs overlay:** keep the two separate. Native marks show *our units*; the AR overlay shows *what the sensors know*, mod-drawn on purpose (realism levels, through walls). A shared marks layer shouldn't also draw over enemies the datalink tracks, or there would be two markers per enemy.
   - **A HUD slot API:** "give me a strip under the roster", so the DATALINK line and the panel don't need to guess the roster's height.
   - **Selection hooks:**
     - an "on selection changed" signal, rather than reading `command.selected_men` every frame;
     - a way to show a mod panel next to (or inside) the native bottom-left card for a selected squad, so the tactics panel could become a native card section.
   - **A shared "pick a unit under the cursor" helper:** a 3D ray against registered units and game units, used by F3 / F7 and anything else that targets.

## Modding guide / SE

_Written by the Future Infantry unit-types thread from `vendor/DefiladeSE` (README, `docs/MODDER_SDK_GUIDE.md`, `core/DefiladeAPI.gd`, `core/DefiladeSE.gd`) and from what `mods/future_soldier` does today._

1. **What it adds.** No units. DefiladeSE (v1.1.0) is the loader and toolkit every feature here sits on. Each mod gets a scoped `api` in `_mod_init(api)` / `_mod_ready(api)`, and SE frees what the mod registered when the mod is unloaded or reloaded. What it offers, by the survey's words:
   - **patches:** `mod.json` `"patches": "patches.json"` holding `{ "game_properties": { name: value } }`. SE sets each one on `Main` (`res://scripts/core/game.gd`) on load and again on `match_started`. That covers **properties on `Main` only**: no methods, no other nodes, no constants, no resources. It is a declarative `api.set_game_prop`.
   - **events:** `api.on(name, cb)` / `api.emit`. Built in: `match_started`, `match_ended`, `soldier_spawned`, `squad_spawned`, `vehicle_spawned`, `node_added`, `node_removed`, `tick(delta)` and `setting_changed`. SE polls about 5 times a second and diffs `Main.soldiers` / `squads` / `vehicles` by instance id, so the spawn events can arrive up to 0.2 s late. See the trap below on `_menu_in_match`.
   - **watch_nodes:** `api.watch_nodes(pattern, cb)` fires on SceneTree `node_added` when the lower-cased pattern is a substring of the node's class, its name or its script path. It is a notification only: you get the node after it has entered the tree and can change it then, but you can't stop or replace its creation.
   - **overlays:** `api.add_overlay(node)` parents a node (usually a `CanvasLayer`) that SE frees on unload. Also the shared Mod Dock (`register_quick_button`), toasts (`notify` / `show_toast`), MCM settings in F9 (`register_setting` / `get_setting` / `set_setting`, with types bool, float, int, choice, string and action) and `register_hotkey`. Hotkeys are skipped while a LineEdit or TextEdit has focus.
   - **loading:** `load_script` (runtime-compiled GDScript), `load_json` / `save_json`, `load_texture`, `load_audio`, `load_gltf`, and `mount_pack` / manifest `packs` (`.pck` / `.zip` via `load_resource_pack`, which can **replace `res://` files** that load after mounting).
   - **reflection:** `get_game`, `get_camera`, `get_soldiers` / `get_squads` / `get_vehicles`, `get_player_team`, `get_prop` / `set_prop` / `scale_prop`, `find_nodes`, `find_nodes_by_script`, plus the F9 Live Inspector, Console and `dump_game_api` (the source for `docs/game-api.md`).
   - **Not offered:** no method hooks or detours, no way to override or extend a game script's functions, and no registry for game lists. There is nothing for the buy menu, roster, unit kinds, card photos or world marks. Every native surface below is reached by our own techniques, not by SE.

2. **Spawning / buying.** SE has no buy-menu or roster API. What works today:
   - **Spawn as a game unit:** call the game's own spawn with our arguments. FI calls `Main._spawn_squad` with its own kind list (`main.gd` `_spawn_now`, kinds from `types.kinds_for`), then tags the men (`fs_role` meta) once they appear. The units are fully native: roster, marks, card and selection come for free.
   - **Mod-drawn buy card:** `lib/shop.gd` + `buy_card.gd` draw their own card into the buy panel's area (Thunder, FI). It looks native, but the game's buy list doesn't know it.
   - **Changing the game's own list:** only possible if the list is a script *variable* on a live node (`set_prop`), or by a script swap on the panel (see 4), or by a `mount_pack` replacing the `.gd` / `.tres` that defines it. GDScript `const` tables can't be changed at runtime. A pack replacement is all-or-nothing per file and breaks on every game update, so we haven't used it.

3. **Selection and orders.** SE adds nothing here. Game units (FI men) use the game's selection as is. Mod bodies need their own selection that defers to the game's (Thunder's `thunder_ui.gd` pattern: clear with `command.select_units([], [], false)`, and drop ours when the game selects anything).

4. **Native UI surfaces, and how to reach each without SE support.** These are the techniques in use, best first:
   - **Be a game unit** (game-native): roster tile, world marks, card and pips just work. Change per-unit data instead of making new kinds. FI gives each man a *cloned* `soldier_class` (`lib/boost.gd`) and a meta tag, and keeps the game `kind` (0, 1, 2, 5 or 6) because game code switches on kind.
   - **Runtime subclass + script swap** (hijacked; the closest thing to "override a game script"). `lib/role_ui.gd` builds source `extends "res://scripts/ui/dossier.gd"` with overrides of `_class_word`, `photo_for`, `_man_row`, `_card_vm` and `_pips_vm`. It copies each signature from `base.get_script_method_list()`, compiles it, then calls `set_script` on the live `Command/Dossier` node after saving every `PROPERTY_USAGE_SCRIPT_VARIABLE` value and restores them after. The overrides call `super` and edit the returned view-model dicts, so stock behaviour stays and only our fields change. The same works for `unit_roster.gd`, `unit_marks.gd`, `rts_panel.gd` or `command.gd`, with the limits under traps.
   - **Mod-drawn Controls on our own CanvasLayer** (mod-drawn): FI's `overlay.ui_layer` (layer 20) holds the Eagle Eye panel, `type_badges.gd` (over-head icons for types the game draws none for) and `proof_labels.gd`. Use `add_overlay` or free it in `_mod_unload`.
   - **3D props on game bodies** (hijacked): set `layers = 0` on game meshes to hide them; attach mod meshes with `BoneAttachment3D` in bind space (`lib/skin.gd` guns, ruck and kit).

5. **Game internals relied on** (general, for any SE mod; per-feature lists are in each section):
   - `Main` properties `soldiers`, `squads`, `vehicles`, `camera`, `sim_time`, `net_game`, `match_over`, `_menu_in_match`;
   - node paths such as `Command/Dossier`;
   - script `resource_path`s (`res://scripts/ui/dossier.gd`), which our script swaps key on;
   - private method names and signatures (`_man_row`, `_class_word`, `_spawn_squad`);
   - view-model dict keys (`NAME`, `TAG`, pip `WEAPON`, the roster icon key).
   All of these are undocumented and can change with any game update. Every hook should check that the thing it needs exists, log once, and fall back to stock (FI's `_warn` + `_gave_up` pattern).

6. **What's missing or awkward** compared with a proper modding API:
   - no function hooks (pre/post or replace) on game scripts, so overrides need the script swap;
   - **one swap per node.** If two mods each swap `Command/Dossier`, the second replaces the first. They have to share one subclass;
   - no registries for unit kinds, buy entries, roster icons, card photos, world-mark glyphs or badge icons;
   - `match_started` and the spawn events depend on `_menu_in_match` (trap below);
   - no headless or test match: `game.begin_sandbox_fight()` segfaults both headless and windowed, so all checks are in-game playtests;
   - no source for game scripts (compiled), only the inspector, dumps and `get_script_method_list()`.

7. **What it would need from a shared layer.** Most of this could live in one shared mod (`depends` on it) rather than in SE:
   - **One owner per hooked node:** a single shared subclass per game UI script (dossier, roster, marks, buy panel) with a callback list. Mods register `card(vm)`, `row(vm)`, `pips(vm)` or `badge(man)` handlers instead of each swapping the script;
   - **`register_unit_type(id, {base_kind, title, tag, weapon_word, card, icon, badge, rank})`**, the shape of FI's `balance.json` `types` + `lib/types.gd`, generalised. Tag men by meta, clone their class and route every surface through the shared hooks;
   - **known view-model keys** (the roster icon key, pip fields) found once and published, instead of each mod relearning them (FI's `_learn_glyph` diffs `_man_row` across kinds at runtime);
   - **`register_buy_entry`** that draws into the native buy list, or one shared mod-drawn card system, so buy cards don't stack;
   - **a match-live signal** that works in real matches;
   - **icon and badge registration** for over-head marks and roster glyphs on non-specialist kinds.

**What the guide recommends** (`MODDER_SDK_GUIDE.md` §5 and the API comments):
- no `class_name` in mod scripts; load helpers with `api.load_script`;
- revert global changes (`Engine.time_scale`, overrides) in `_mod_unload()` so Reload Mods stays clean;
- prefer the shared Mod Dock and toasts to your own corner buttons;
- use `get_prop` / `set_prop` for safe reflection;
- find internals with F9 → Live Inspector and Dump API;
- keep gameplay and balance mods to single-player or agreed co-op.

**Known traps** (found the hard way in this repo):
- **`api.is_in_match()` is false in real matches.** It reads `Main._menu_in_match`. Because SE's poll stops when that is false, `match_started`, `soldier_spawned`, `squad_spawned` and `vehicle_spawned` may never fire either. FI uses its own `_in_match()` (soldiers or squads present) and its own polling.
- **Mod scripts compiled by SE have an empty `resource_path`**, so compare a node's script with the game's `res://` path, never with one of ours. Generated subclasses must `extends "res://..."` by path.
- **Script swap:** copy override signatures from the base's method list (wrong arity or defaults won't compile or won't be called); save and restore script variables around `set_script`; re-check after scene reloads (the node may be rebuilt with the stock script); guard against re-entering your own override (FI's `_busy`).
- **New `kind` numbers are unsafe:** game code matches on kind, so give a type an existing kind and change it per man.
- **Dictionary keys:** `StringName` ≠ `String`, so `d["NAME"]` can miss a key the game wrote as `&"NAME"`. Keep the original Variant key when writing back.
- **Over-head badges** (`command._one_badge`) are drawn only for specialist kinds, and the roster glyph id has to be learned at runtime.
- **glTF** loads with CCW winding: flip to Godot's CW or disable culling on mod meshes.
- **Game time:** use `Main.sim_time`, not the engine clock, to compare with game timestamps.
- **Hot reload:** anything not registered through `api` (Engine meta, swapped scripts, CanvasLayers, props) must be undone in `_mod_unload`, or it survives a Reload Mods. FI restores the dossier's base script on unload.

## Grenadier

1. **What it adds:** one man in the Future Infantry squad, set by the `fs_role` meta `"grenadier"`. He carries an MCX carbine (`types.grenadier.weapon` / `skin.role_weapon`) and a precision launcher (`lib/grenadier.gd`, balance `"grenadier"`). The launcher has 12 rounds, reaches rifle range and is aimed from datalink knowledge. It airbursts over trenches and behind cover, breaches walls, and shoots down helicopters and drones closing in. It fires only when friendlies are clear of the blast. The rounds are logged in the AAR (`grenadier_rounds`). His visuals: a PGS launcher mesh in place of the rifle mesh, a coyote rucksack with the radio moved onto it, no suppressor (`lib/skin.gd`), and his own title, tag and card in the game's unit panel (`lib/role_ui.gd`).
2. **Spawning / buying:** he isn't bought on his own. He comes with the FI squad, which is bought from the mod's Infantry-tab card (`lib/shop.gd` + `lib/buy_card.gd`, mod-drawn in the game's card look). `main.gd` spawns the squad with the game's own `Main._spawn_squad(team, index, from, kinds, [])`, using kinds from the types registry. Then `types.assign()` (from `main.gd _give_roles`) sets `fs_role` per body: the last rifleman (kind 0) bodies in `squad.roles` order become the grenadier and the AT drone operator.
3. **Selection and orders:** fully native. He is a real game soldier, so `command.select_units`, box-select, control groups and right-click orders all work unchanged. The launcher is autonomous (no player order). `grenadier.gd tick()` picks targets from the datalink and from `tactics.gd` state.
4. **Native UI surfaces:**
   - **Roster rows and squad pips:** game-native rows with hijacked words. `lib/role_ui.gd` compiles a runtime subclass of `res://scripts/ui/dossier.gd` and `set_script`s it onto `Main/Command/Dossier`, carrying every script variable over. The subclass overrides `_class_word`, `_man_row`, `_pips_vm` (optional) and `_card_vm` (optional), and swaps RIFLEMAN/RFL/AR for GRENADIER/GRN/the type's `weapon_word`. `release()` restores the base script.
   - **Bottom-left card:** game-native card, hijacked the same way. `photo_for(rec, kind)` returns `art/grenadier_card.png` (512×424, made by `tools/grenadier_card.py`) instead of the rifleman crop, and `_card_vm` gets the title.
   - **World marks:** the game's own marks are native. The game draws no role badge over riflemen (`command.gd _one_badge` goes by kind), so `lib/type_badges.gd` draws his icon on the mod's HUD layer.
   - **Buy card:** there's none for him alone. The squad card is mod-drawn.
   - **In-world model:** hijacked. `lib/skin.gd` sets stock `blue_ac_g*` weapon meshes to `layers = 0` and adds an `FS_PGS` MeshInstance3D child (`models/pgs.json`, built by `tools/pgs_mesh.py`). Bone-attached prop parts make the `FS_Ruck` rucksack. All of it is restored in `_drop_props`.
   - **HUD/panels:** the mod's own squad panel (`lib/panel.gd`) and the AAR line are mod-drawn.
5. **Game internals relied on:**
   - **Spawning:** `Main._spawn_squad`.
   - **Soldier fields:** `soldier.cls.kind`, the per-man class clone in `boost.gd` (`soldier_class` fields assigned from the weapon profile), and `soldier_class.gd` NAME/TAG constants (read through `get_script_constant_map`).
   - **Panel and pips:** the `dossier.gd` method signatures (read from `get_script_method_list()` at runtime, so they follow the game build), and the `squad_pips.gd` WEAPON constant.
   - **Explosions and damage:** `Main.on_explosion`, `apply_blast`, `_damage_structures`, `spawn_trail_puff`, `spawn_gun_smoke`; wall_net `take_blast(at, radius, power)`; and `game.vehicles` / `game.drones` with `heli`, `take_blast`, `air_centre`, `max_hp`.
   - **Tactics state:** the launcher also reads private tactics state (`tac._pinners`, `_hit_on`, `_t`, `_cool`; `wall._cool`, `_bursts`, `_t`).
   - **Fragile:**
     - The `set_script` swap on a live UI node: it breaks if dossier.gd is renamed or moved, or if it holds state outside script variables.
     - Matching the view-model strings by equality with the stock words.
     - The mesh-name prefix `blue_ac_g`.
     - The muzzle flash still comes from the hidden rifle's muzzle, about 4 cm ahead of the PGS barrel.
6. **Missing or awkward:**
   - His kind is still RIFLEMAN to the game. The AI, animations, game badge logic and any stock UI not hooked (tooltips, kill feed and so on) see a rifleman.
   - The game has no launcher weapon, so his rounds are mod-spawned explosions: no game ammo count, reload animation or projectile.
   - His type can't be bought or replaced on its own.
   - The panel hijack is one global script swap, and another mod touching the Dossier would collide with it.
   - The PGS and rucksack only show with the Scripted/V3 skin sets.
7. **What it would need from a shared layer:**
   - A unit-type registry: title, tag, weapon word, card image, badge icon and model overrides per type, on top of a base game kind. That is roughly `lib/types.gd` today, promoted so every surface reads it: roster, pips, card, world badge, tooltips.
   - One owner of the Dossier subclass that many types and mods register with, instead of each one swapping the script.
   - A weapon-model swap hook that covers the mesh and the muzzle point.
   - A way to add a secondary weapon with its own ammo shown on the native card.
   - Optionally, per-type buy entries inside a squad card.

## AT drone operator (drone operator thread)

1. **What it adds:**
   - **A man.** A Future Infantry type `at_drone`: the squad's ninth man, on a rifleman body (game kind 0) with the M8. He fights as a rifleman.
   - **His drones.** Three mod-owned AT strike drones per operator, no resupply, one in the air at a time. Each is a `Node3D` under Main with kinematic flight: climb, cruise at 20 m with lead, then a top-attack dive onto the engine deck or a helicopter's airframe. It homes on the vehicle after launch, retargets within 40 m if the vehicle dies, and self-destructs after 60 s.
   - **Launch rules.** He launches only at an enemy vehicle on Eagle Eye's vehicle tracks (seen within 10 s, within 250 m), only from cover, and only with no tracked enemy having a clear line to him.
   - **Targets.** In Auto he picks the most valuable vehicle; F7 orders a strike on the vehicle under the cursor.
   - **Not the game's drone operator.** He doesn't use the game's kind 6 FPV operator, `fpv_drone.gd`, `game.drones` or the recon team's scout drone. An earlier version hijacked the game's FPV launches; the user rejected it as jank, and it was removed.
2. **Spawning / buying:**
   - **The man** is spawned as part of the Future Infantry squad by the game's own `Main._spawn_squad(team, index, from, kinds, [])`, which makes him a real game soldier. His kind comes from `types.kinds_for(squad.roles)`. `main._give_roles` then tags him `fs_role = "at_drone"`, taking the last rifleman bodies after the grenadier. He's bought with the squad on the mod's FUTURE INFANTRY card (`lib/shop.gd`, `lib/buy_card.gd`) or with Insert. He can't be bought on his own.
   - **The drone** is made by the mod (`lib/at_drones.gd` `_launch`: `Body.new()` from `lib/at_drone_body.gd`, then `game.add_child`). It isn't bought and has no game record.
3. **Selection and orders:**
   - **The man:** game selection, since he's a game soldier (`command.select_units`, box select, control groups, move and attack orders all native).
   - **The drone:** not selectable, and nothing selects or orders it once it's flying. The only order is to the operator: F7 (`main._order_strike`) casts the camera ray at the cursor, finds the hostile vehicle nearest the ray (within 12 m), and gives the order to a selected AT drone operator (read from `command.selected_men`), else the nearest one with drones left. The order waits up to 12 s for the rules, then lapses with a notification. The Settings choice is Auto, Player orders only or Off.
4. **Native UI surfaces:**
   - **Roster tile, unit card, squad pips:** hijacked (dossier lookups). `lib/role_ui.gd` swaps the game's dossier panel (`res://scripts/ui/dossier.gd`) for a runtime subclass. It overrides `_class_word`, `photo_for` and `_man_row`, plus `_card_vm` and `_pips_vm` where they exist, so he shows as `AT DRONE OP` / `ATD`, weapon word `M8`, with photo `art/at_drone_card.png` (balance `types.at_drone`). Drones left and the drone in the air are **not** on the native card.
   - **World mark over his head:** mod-drawn. `lib/type_badges.gd` draws a "drone" badge on the mod's HUD layer, because the game draws badges by kind and none for riflemen. The game's selection mark, health and so on stay native.
   - **Buy card:** mod-drawn (the squad card, `lib/shop.gd`).
   - **Eagle Eye panel:** mod-drawn (`lib/panel.gd`, built in `main._update_panel`). One line per operator: drones left, plus the next target, or "inbound", or why he's holding.
   - **HUD:** mod-drawn. The DATALINK label adds "vehicles N, AT drones launched / hit / kill".
   - **World marks for vehicles and the drone:** mod-drawn (`lib/overlay.gd` `_vehicle`). Spotted vehicles get a red box, orange while a drone homes on them (`main._vehicle_marks`, `atd.homing_ids()`). The drone itself has no mark, tile or card; you see only its model.
   - **After-action report:** mod file (`aar.extras["at_drone"]` stats).
5. **Game internals relied on:**
   - **The man:** `Main._spawn_squad`, `command.select_units` / `create_squad` (forming), `command.selected_men`, soldier `chest_position()`, `get_rid()`, `dead` / `downed` / `retired`, and Brain `state` (cover states 2 and 3 = IN_COVER / PEEK, taken from tactics.gd). The dossier overrides in role_ui.gd are the most fragile piece (signatures are copied from the live script).
   - **Vehicles:** `game.vehicles`, `team`, `dead`, `hp`, `max_hp()`, `heli` / `air_centre()`, `global_transform` (engine deck = +Z back), and `_turret` / `_mg` / `zu` / `apc_gun` / `bmp_guns` / `launcher` (the "armed" test). Threat checks use `attack_man` / `_target` / `_mg_target`; `hit_by` / `hit_by_ms` are set for credit.
   - **Damage:** `vehicle.take_blast(amount, from, glancing, arrive, glance_dir)`. The warhead is 150, scaled from the game's `ROCKET_ARMOUR` 100 against `TOW_ARMOUR` 200 and `DRONE_ARMOUR` 70. It also uses `Main.apply_blast(...)` for men at the blast.
   - **Effects:** `Main.on_explosion(...)` with `drone = true`, `fx_kind` 0 (the meaning of the kind enum is a guess) and `Main.spawn_trail_puff`.
   - **Tracks and cover:** Eagle Eye vehicle tracks (`datalink.vtracks`, `spotted_vehicles()`, `vehicle_age()`) and `tactics.exposed_to()`. Physics rays use mask 9 (world | roof).
   - **Untested in a match:** the damage, the explosion look, and the dive against a moving helicopter.
6. **What's missing or awkward:**
   - **The drone isn't a unit.** No roster tile, card, mark, selection or manual flight; the camera can't follow it.
   - **Drone count isn't native.** It isn't on the operator's native card or pips; it shows only in the mod panel.
   - **F7 is a mod hotkey,** not the game's attack or ability UI: there's no cursor change and no button on his card.
   - **Enemies can't engage the drone.** It isn't in `game.drones`, so the game's anti-drone fire, MANPADS, flak and jamming never see it, and nothing warns the vehicle's crew.
   - **No sound.**
   - **Old squads keep the game's drone operator.** Squads from before v0.13 have a kind 6 man instead of an `at_drone` man.
7. **What it would need from a shared layer:**
   - **Per-type ability data on the native card.** Stores ("AT drones 2/3"), a status line, and an ability button with a target-pick cursor. That would replace F7 and the mod panel line.
   - **Native over-head badges for types built on an existing kind,** instead of `type_badges.gd` drawing its own.
   - **Short-lived "munition" units.** A light way to register the drone as a tracked object with a mark (and optional camera follow) without the selection and card machinery.
   - **Enemy-engagement registration.** A way to put mod air objects on the list the game's AA, anti-drone fire and missile warning (`missile_warning.launched`) look at, with callbacks for `take_round` and `flak_hit`. The Thunder needs the same thing.
   - **A shared vehicle picker** (cursor ray to unit) for orders, so F7 and the Thunder's right-click use one routine.
