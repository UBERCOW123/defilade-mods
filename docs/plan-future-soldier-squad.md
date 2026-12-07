# Plan: "Future Soldier" rifle squad mod

A new buyable US rifle squad for Defilade, modelled on the US Army's 2025–27
soldier modernisation and Anduril's EagleEye/SBMC AR helmet. It has its own
high-quality models and textures and new mechanics built on what the game
already does.

Status: **plan, 2026-12-07.** Section 3 (mechanics) is a proposal to be
confirmed. Mod id: `future_soldier` (working title).

---

## 1. Research summary (what we're modelling)

### 1.1 Anduril EagleEye / Army SBMC (formerly IVAS)
- **Program:** The Army moved IVAS from Microsoft to Anduril in 2025 and
  renamed it **Soldier Borne Mission Command (SBMC)**. In Sept 2025 competing
  prototype contracts went to Anduril and Rivet. Anduril planned ~100
  prototypes for soldier testing in spring 2026 and scaled delivery in 2027.
  Its hardware is **EagleEye**, built on its **Lattice** software and
  developed with Meta.
- **Form factors:** a full helmet, a visor, or glasses. There are two display
  modules: **see-through AR by day** and **passthrough mixed reality by
  night**, with thermal and low-light views.
- **Function:** It combines ballistic protection, hearing protection, night
  vision, power, compute and radio. It shares a **live map of teammates**,
  has **rear and side sensors that warn of threats**, and shows **live drone
  video picture-in-picture** with heading and altitude. Lattice warned
  soldiers of **incoming drones** in early trials. Highlighting enemies
  "behind cover" from shared sensor data has been shown in concept material.
- **Weak points (useful for balance):** A GAO report says ~$1.8B was spent on
  IVAS headsets that caused motion sickness and weren't fielded. EagleEye has
  no independent evaluation yet. Direct drone *control* from the helmet is
  unconfirmed. It depends on batteries and networks, so it is vulnerable to
  jamming.

### 1.2 US Army future soldier / squad modernisation
- **M7 rifle (6.8mm):** type-classified May 2025 (formerly XM7), now issued to
  combat units. It has more range and better barrier penetration than the M4.
  The **M250** automatic rifle replaces the M249.
- **XM157 fire-control optic:** a laser rangefinder, ballistic calculator and
  digital display overlay. Testing flagged reliability problems on 72-hour
  missions and poor usability ratings.
- **Drones in every squad:** A July 2025 directive ordered unmanned systems
  (including small one-way attack drones) into every Army squad by end-2026.
  Companies are gaining drone platoons.
- **Squad counter-drone:** The rifle squad is now part of the air-defence
  chain. **SMASH 2000L** fire-control optics let riflemen hit small drones,
  wearable counter-drone kit is being funded (~$108M), and a dedicated
  counter-drone round is under study.

### 1.3 What that means for the squad
A squad that **sees more** (shared map, drone feed, threat sensors), **hits
harder at range** (M7 + fire-control optic), **owns its own drone**, and can
**defend against drones**. It is also **expensive and fragile**: it relies on
the network, the battery and the drone.

> **IP note:** Use generic in-game names ("AR Combat Helmet", "Squad sUAS").
> Use no Anduril/Meta/SIG logos or trademarks on textures. Model the *look*
> of current US kit, not branded products.

---

## 2. What the game gives us (from the in-match API dump)

Squads and soldiers are **script objects in `Main.soldiers` / `Main.squads`**,
not scene nodes, so the dump didn't record their properties. A probe is
needed (Phase 0).

| Need | Hook found in dump |
| --- | --- |
| Spawn a squad | `Main.spawn_squad_card(team, at, tool, rally)`, `_spawn_squad(team, index, from, kinds, records)`, `_make_soldier(team, id, at, facing, in_class, leader)`, `spawn_rts_infantry(team, at, kind)` |
| Buy menu / cost | `Command`: `tool`, `price_of(t)`, `tool_label(t)`, `ring_items()`, `charge(amount)`, `refund(amount)`, `budget()`, `_post_train(f, role)` |
| Visual look / anims | `Main.anims_for(team, look)`, `_anims` (AnimationLibrary), `_build_shared_anims()`, `apply_factions(fs)`, `faction_of(team)`, `_loadout_for(team)`, `_dump_meshes()` |
| Spawn events | DefiladeSE `soldier_spawned`, `squad_spawned` |
| Recon / drones | `spawn_recon(team, at)`, `drone_panel.gd`, `rts_radar.gd` (`report_fob`, enemy marks) |
| See-through outlines | `net_outline.gd`, `men_mask.gd` (screen-space soldier mask) |
| Instanced rendering | 118 `MultiMeshInstance3D`, `StanceGhosts` (per-faction pose MultiMesh) |
| AI economy | `RtsCommander` (`_queued_class(team, kind)`, `_can_buy`) |

Rendering scale: `soldier_px = 45` at default zoom. A soldier is **~45 px
tall** on a 1080p screen in normal play. That shapes the art budget (§4.1).

---

## 3. Mechanics (PROPOSED: confirm or replace)

Each one names the hook it uses. They're ordered by build order, from least to
most risk.

1. **New buyable squad: "Future Soldier Rifle Squad".** It has 9 men: squad
   leader, 2 fire teams (team leader, automatic rifleman with M250,
   grenadier, rifleman), and 1 counter-drone rifleman. Its own buy entry
   costs ~1.6–2× a standard rifle squad, with a per-match cap.
   *Hooks:* Command tool list, `price_of`, `spawn_squad_card`.
2. **M7 + fire-control optic.** Better accuracy and range at long distance,
   better penetration through cover and light vehicles. Slightly slower ADS
   and reload (6.8mm weight). An optional "optic fault" chance shows the
   reliability findings. *Hooks:* per-soldier weapon properties (Phase 0
   probe).
3. **AR shared picture.** Enemies seen by any member of the squad are pushed
   to the team radar and stay marked for N seconds after line of sight is
   lost. *Hooks:* `rts_radar`, fog/visibility on soldiers.
4. **"Through cover" outlines.** While the squad's drone is up, enemies it
   spots show as outlines through buildings and trenches for the player.
   *Hooks:* `net_outline.gd`/`men_mask.gd`, or our own overlay shader.
5. **Organic squad sUAS.** It is deployable from the squad. It flies ahead of
   the squad's facing, spots, and can be shot down or jammed, then recharges
   on a cooldown. *Hooks:* `spawn_recon`, `drone_panel`, or our own Node3D
   flying actor.
6. **Rear/side threat sensors.** Being flanked causes less suppression and
   the squad reacts faster when shot from behind. *Hooks:* suppression/morale
   properties (probe).
7. **Counter-drone.** The counter-drone rifleman (SMASH-style optic) gets a
   high hit chance against enemy FPV and recon drones within ~150 m.
8. **Weakness: network/battery.** Near EW or a nuke, or after a long time
   without a FOB resupply, the AR effects (3–5) switch off and the squad
   fights like a normal rifle squad.

Everything is off in online multiplayer unless all players run the mod. Check
`NetGame` like the cheat menu does.

---

## 4. Art: models and textures

### 4.1 Art budget (why "very good" ≠ "4K textures")
At ~45 px tall, detail beyond **silhouette, colour blocking and value
contrast** isn't visible, and the zoomed-in camera tops out at a few hundred
px. Get the **proper method** right instead of maximum resolution:

| Asset | Tris (LOD0 / LOD1 / LOD2) | Textures |
| --- | --- | --- |
| Soldier body + uniform | 6–8k / 2.5k / 800 | 2048² atlas: albedo, normal, ORM (AO-rough-metal) |
| Helmet + AR visor | 1.5k / 500 / 150 | in the gear atlas: 2048², with emissive mask for the visor HUD glow |
| Plate carrier, pouches, radio, battery | 3k / 1k / 300 | gear atlas |
| M7 / M250 + optic | 2.5k / 800 / 200 | 1024² weapon atlas |
| Squad drone | 1.5k / 400 | 512² |

Compare against the game's own soldier meshes from Phase 0 and **match their
tri count within ~2×**. 200 soldiers at 3× the cost will drop the frame rate.
Godot 4 can generate LODs automatically, but check that it does so for
runtime-loaded glTF. If not, author LODs by hand in Blender.

### 4.2 Toolchain (all free except one option)
- **Blender 4.x/5.x** for modelling, UVs, rigging, baking and glTF export.
- **Godot 4.7 editor** (matching version) to preview models with the game's
  skeleton and animations and test materials before going in-game.
- Texturing, pick one:
  - **Substance 3D Painter** (paid, industry standard)
  - **Blender texture paint + bakes** (free)
  - **ArmorPaint** (cheap)
- **Reference:** Army photos of M7/M250/ENVG-B/current helmets (DVIDS is
  public domain) and Anduril's public EagleEye images for the visor shape
  only.

### 4.3 Pipeline (the proper method)
1. **Extract the game's soldier as a reference glb (Phase 0).** Use
   `GLTFDocument.append_from_scene()` on a live soldier at runtime, then
   `write_to_filesystem()`. This gives the **exact skeleton (bone names,
   rest pose), scale, proportions and tri count**. Reference only: never
   redistribute it.
2. **Blockout** in Blender over the reference: silhouette first, checked
   from the game's camera angle (pitch 35°, ortho-ish).
3. **High-poly sculpt** of uniform folds, pouches, helmet and visor (for
   baking only).
4. **Low-poly retopo** to the §4.1 budget. Clean edge flow at elbows,
   shoulders and knees for deformation.
5. **UVs:** one body atlas plus one gear atlas, a consistent texel density
   of ~512 px/m, 8–16 px padding, mirrored where invisible.
6. **Bake** high → low: normal (OpenGL Y+, which is what Godot uses),
   AO, curvature, ID.
7. **Texture** PBR: albedo with no baked lighting, roughness, metal. Use OCP
   camo scaled up to read at distance and team-colour mask channels if the
   game tints by team. Add an emissive mask for the AR visor glow.
8. **Rig:** **skin to the game's own skeleton** (same bone names, same rest
   pose), so the game's AnimationLibrary (`anims_for(team, look)`) drives it
   with no new animations. Weight-paint, then test the game's run, prone,
   fire and death clips in the Godot editor.
9. **Export glTF 2.0 (.glb):** +Y up, apply transforms, embed textures as
   PNG, one mesh per LOD.
10. **Load in-mod** with `api.load_gltf()` / `load_texture()`, or pack a
    `.pck` with the Godot editor and use `api.mount_pack()` for compressed
    textures (VRAM-compressed BPTC/S3TC). Use `.pck` for the final release.

### 4.4 Getting it on screen (decided in Phase 0)
The game probably draws men through **shared meshes and AnimationLibrary per
faction "look"**, possibly with MultiMesh for distant LODs. Options, best
first:
- **A. Register a new "look"** that `anims_for(team, look)` and
  `apply_factions` understand, then point our squad at it. This is cleanest
  if the look table is a reachable Dictionary.
- **B. Swap the mesh/material on our soldiers** in `soldier_spawned` after
  the game builds them. This works if each soldier has its own
  MeshInstance3D/Skeleton3D.
- **C. Own render node.** Hide our men's game mesh and drive our own
  skinned MeshInstance3D from each soldier's transform and animation state.
  This is the most work but always possible.

---

## 5. Code architecture (mod repo)

```
mods/future_soldier/
  mod.json            depends: [] (DefiladeSE), packs: ["future_soldier.pck"]
  main.gd             wiring: settings, events, MP guard
  squad_def.gd        roster, cost, cap, buy-menu registration
  kit.gd              per-soldier stat changes (M7/XM157, sensors)
  ar_picture.gd       shared spotting + radar + outlines
  suas.gd             squad drone actor
  counter_drone.gd    drone engagement
  visuals.gd          look registration / mesh swap (4.4)
  balance.json        every number in one file, hot-reloadable
art/                  .blend sources (Git LFS), textures (LFS), exports
tools/
  dump_to_md.py
  export_reference.gd probe that writes the reference glb + soldier/squad dumps
```

Rules: every number lives in `balance.json`. Revert everything in
`_mod_unload()` (hot-reload). Use `api.load_script()` for helpers (no
`class_name`). Lock out in multiplayer. Put art sources in **Git LFS**, since
.blend files and textures will bloat normal git.

---

## 6. Phases and done criteria

| # | Phase | Done when |
| --- | --- | --- |
| 0 | **Probe** (`probe` mod): dump one soldier's and one squad's properties and methods, its node and mesh structure, skeleton bones, the "look"/faction tables and Command's tool list; export a reference .glb | `docs/soldier-api.md` + `art/reference/soldier_ref.glb` exist; 4.4 option chosen |
| 1 | **Squad spawns**: buyable, correct roster, cost, cap, default visuals | Buy it in skirmish, 9 men spawn and fight; cost deducted |
| 2 | **Stats**: M7/XM157 and sensors via `balance.json` | A/B test against standard squad: measurable range/accuracy edge; no errors on hot-reload |
| 3 | **Art v1**: blockout soldier in game on the real skeleton | Our mesh animates correctly through run/prone/fire/death |
| 4 | **AR mechanics**: shared picture, outlines, drone, counter-drone, EW weakness | Each toggle works on its own in F9; no FPS drop >5% with 4 squads |
| 5 | **Art final**: sculpt, bake, textures, LODs, weapons, drone | Reads clearly at default zoom; passes the tri/texture budget; ≥60 fps in a full battle |
| 6 | **Balance & release**: AI can buy it (`RtsCommander`), playtest, Nexus page | 5 full skirmishes without errors; Nexus upload with DefiladeSE requirement |

Rough effort for one person learning Blender: Phases 0–2 take days. Art
(3+5) takes weeks: it's the long pole, so start learning Blender in
parallel with Phase 0–2 code.

---

## 7. Risks
- **The game has no "look" table we can reach.** Fall back to option 4.4 B
  or C.
- **Game updates rename internals.** Check property names with
  `has_prop()` and fail soft: log, disable the feature, keep the game
  running.
- **Performance** with custom skinned meshes at scale. Hold the budget and
  profile with DefiladeSE's telemetry tab.
- **Multiplayer desync.** Single player and skirmish only.
- **Encrypted .pck:** we never unpack it. All reference comes from runtime
  export.

## Sources
- [Defense Daily: Anduril EagleEye, SBMC variant](https://www.defensedaily.com/anduril-unveils-eagleeye-ai-powered-headsets-building-variant-for-armys-sbmc-program/army/)
- [National Defense: Army's second shot at mixed-reality headsets](https://www.nationaldefensemagazine.org/articles/2025/11/19/army-takes-second-shot-at-fielding-mixed-reality-headsets)
- [TechCrunch: EagleEye](https://techcrunch.com/2025/10/13/andurils-new-eagleeye-mr-helmet-sees-palmer-luckey-return-to-his-vr-roots)
- [Road to VR: EagleEye capabilities](https://roadtovr.com/anduril-first-look-eagleeye-military-xr-headset/)
- [UploadVR: EagleEye interface mockups](https://uploadvr.com/anduril-eagleye-headset-design-reveal-interface-mockups)
- [MIT Technology Review: Anduril and Meta](https://www.technologyreview.com/2026/05/18/1137412/inside-anduril-and-metas-quest-to-make-smart-glasses-for-warfare/amp/)
- [Tech Times: GAO on IVAS headsets](https://www.techtimes.com/articles/320165/20260711/army-ar-goggles-gao-confirms-18b-spent-headsets-too-sick-field.htm)
- [Wikipedia: M7 rifle](https://en.wikipedia.org/wiki/M7_rifle)
- [Army Recognition: M7 deployment 2026](https://www.armyrecognition.com/news/army-news/2026/u-s-army-officially-deploys-m7-6-8mm-rifle-to-replace-m4a1-in-combat-units)
- [Defence Blog: XM7/XM157 reliability](https://defence-blog.com/us-next-gen-rifle-shows-reliability-issues-in-combat-simulation/)
- [Military.com: Ukraine's drone war and Army doctrine](https://www.military.com/feature/2025/10/19/how-ukraines-drone-war-forcing-us-army-rewrite-its-battle-doctrine.html)
- [Army Recognition: SMASH 2000LE for soldiers](https://armyrecognition.com/news/army-news/2026/u-s-army-expands-smash-2000le-fire-control-systems-to-give-soldiers-final-layer-defense-against-drone-threats)
- [Breaking Defense: Army small counter-drone spending](https://breakingdefense.com/2026/05/heres-how-the-army-plans-to-spend-nearly-1-billion-in-procuring-small-counter-drone-tech/)
