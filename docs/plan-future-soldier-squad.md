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
2. **Combat boost (M7 + fire-control + datalink).** The squad is **much more
   accurate, faster, and fires through walls** at enemies the datalink
   tracks. See §3.2 for how it's built.
3. **Datalink overlay (signature visual).** See §3.1. It replaces the
   earlier "outlines" idea.
4. **AR shared picture.** Enemies seen by any member of the squad are pushed
   to the team radar and stay tracked for N seconds after line of sight is
   lost. The overlay in §3.1 draws exactly this tracked set.
   *Hooks:* `rts_radar`, fog/visibility on soldiers.
5. **Organic squad sUAS, a datalink node.** It is deployable from the
   squad. It flies ahead of the squad's facing and can be shot down or
   jammed, then recharges on a cooldown. **The drone is part of the
   datalink:** everything it sees joins the squad's tracked set, so its
   spots get grey boxes and wireframes through walls and enable wall-shots
   (§3.2). The overlay draws the drone itself as a blue box with a thin line
   back to its squad leader and a faint sensor-footprint ring on the
   ground. If the drone goes down, its tracks fade and the squad loses
   through-wall targets it hasn't seen itself. *Hooks:* `Main.drones`,
   `register_drone(d)`, `Command.recon_drone(op, at)`, `_fly_fpv`,
   `DronePanel`, or our own flying Node3D (Phase 0 probe captures a live
   drone).
9. **MQ-9 Reaper overwatch (support call-in).** Bought from the command
   menu, it orbits a chosen area at high altitude for a few minutes. Its
   wide-area sensor **feeds every Future Soldier squad's datalink**: every
   enemy inside the orbit ring is tracked and boxed. **Hellfire strike:**
   click a red-boxed enemy or vehicle to fire a precision missile (limited
   load, e.g. 4), with a short flight time and a small blast. It can be shot
   down by enemy AA, leaves when its time runs out, and has a long cooldown
   and high cost. *Hooks:* `_spawn_bought_aircraft(team, n, kind, from)`,
   `spawn_bomber` / `spawn_helicopter`, `call_airstrike(team, from, to)`,
   `bombers`, `on_explosion(...)`, `RtsCommander._answer_air` (so enemy AI
   reacts to it). Realism note: the Air Force flies the MQ-9. The Army's
   equivalent is the MQ-1C Gray Eagle, which has the same role and look, and
   that fits an Army squad's datalink if you prefer.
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

### 3.1 Datalink overlay: how it's drawn

**Look**
- **Friendlies:** a translucent grey box around each friendly soldier, with
  a blue wireframe skeleton (limbs) inside.
- **Enemies:** a grey box with a red wireframe skeleton inside, drawn
  **through walls, trenches and smoke**. Only enemies the datalink is
  tracking (§3, mechanic 4) are drawn, so the overlay shows what the squad
  network knows rather than an all-seeing wallhack.
- **Box edges:** thin, slightly brighter outlines on the boxes so they still
  read at 45 px.
- **Last-known positions:** these fade out over ~4 s once the datalink loses
  a target, leaving a ghost at the last known position.

**Datalink sources** (the tracked enemy set is the union of all of these):
- line of sight of any Future Soldier
- the squad sUAS sensor footprint (mechanic 5)
- the Reaper orbit ring while one is up (mechanic 9)

Each track remembers which source saw it last. The box colour stays red,
but a small icon above it (eye / drone / Reaper) shows who's feeding it,
so it's obvious the drone is doing the work. Drones and the Reaper appear in
the overlay as blue boxes with a link line to the nearest squad leader. The
Reaper's orbit ring is drawn on the ground.

**Which friendlies:** By default only men inside the datalink network: the
Future Soldier squads, plus friendlies within ~60 m of one. An MCM setting
offers "all friendlies". The network radius is what the mechanic means, so it
should be visible.

**Rendering** (one draw call each, cheap at 200+ men)
- **Boxes:** one `MultiMeshInstance3D` of a unit `BoxMesh` with a grey
  material: unshaded, alpha ~0.25, with `no_depth_test` on enemy instances
  (a second MultiMesh) so they show through geometry. Use a box per stance:
  standing 0.6×1.8×0.6, crouched ~1.2 tall, prone 1.8 long × 0.5 tall.
- **Limbs:** one `ImmediateMesh` rebuilt each update as `PRIMITIVE_LINES`,
  with vertex colours (blue/red), unshaded, `no_depth_test`, and a slight
  emissive glow. Each soldier contributes about 13 line segments: spine,
  neck to head, 2×(shoulder–elbow–hand), 2×(hip–knee–foot), shoulder bar,
  hip bar.
- **Updates:** 30 Hz, not every frame. Interpolate positions between
  updates. Skip men off-screen. Hide everything when zoomed past a
  threshold.
- All nodes go through `api.add_overlay()` so hot-reload cleans them up.

**Where limb positions come from**
- **Real bones, preferred.** The dump shows the game poses a limited set of
  men on the CPU each frame (`frame_posed_n`, `frame_pose_eligible`,
  `_frame_pose_ring`), and the code has `Skeleton3D` handling
  (`_skeleton_in`, `_aim_chain`). For men with a live `Skeleton3D`, read
  `get_bone_global_pose()` for ~14 named bones, so the wireframe exactly
  follows their running, prone and firing animation.
- **Fallback, a procedural mannequin.** For men without a CPU skeleton
  (distant or instanced LOD), build a stick figure from the soldier's
  position, facing, stance and moving/firing state, with a simple walk
  cycle. At distance, or through a wall, nobody can tell the difference.
- The Phase 0 probe confirms which bones exist and how often each man has
  one.

**Feel:** a short "lock-on" animation when a new enemy is acquired (the box
scales in from 1.3× with a flash). There's an MCM opacity slider and a toggle
hotkey, default **F6**. When EW or battery loss cuts the datalink, the boxes
flicker and drop out (mechanic 8).

### 3.2 Combat boost: accuracy, speed, shooting through walls

All values live in `balance.json`. They're applied in `soldier_spawned` to
men of our squad type, and the originals are recorded so `_mod_unload()` can
restore them.

| Effect | Method | Fallback if the property isn't exposed |
| --- | --- | --- |
| **Much more accurate** | Scale the soldier's spread/accuracy/aim-time properties (names from the probe), e.g. spread ×0.35, aim time ×0.5 | Reduce suppression/panic properties, which drive inaccuracy in most RTS soldier AI |
| **Faster** | Scale move/run speed ~×1.3 and reload/ready time ×0.7 | Scale the animation playback speed for our men only |
| **Fires through walls** | Two parts. **(1) Permission:** let our men pick targets the datalink tracks even without line of sight, within ~150 m, through *soft* cover (walls, sandbags, hedges, not bunkers or terrain). **(2) Effect:** shots at those targets go through the cover and do damage, scaled down by cover thickness. | If the game's target selection can't be changed, the mod runs its own fire loop for our men: every rifle cycle, if a tracked enemy is behind soft cover, play the man's fire animation and muzzle flash and apply damage through the game's own damage function, so kills, morale and the stats sheet stay consistent |

For balance, wall-shots need a datalink lock (drone up, or a squadmate with
line of sight), so smoke plus a downed drone blinds them. The squad is also
expensive and capped. Wall-shots carry a damage falloff and can't go through
hard cover.

Phase 0 must find: the soldier's weapon/accuracy/speed fields, how a soldier
chooses a target (`target`, line-of-sight or visibility checks), and the
function that applies a bullet hit.

---

## 4. Art: models and textures

### 4.1 Art budget (why "very good" ≠ "4K textures")
At ~45 px tall, detail beyond **silhouette, colour blocking and value
contrast** isn't visible, and the zoomed-in camera tops out at a few hundred
px. Get the **proper method** right instead of maximum resolution:

| Asset | Tris (LOD0 / LOD1 / LOD2) | Textures |
| --- | --- | --- |
| Soldier body + uniform (game's own: ~20k, see probe-findings.md) | ≤20k / 7k / 2k | 2048×2560 atlas like `west_mc_atlas`: albedo, normal, ORM (AO-rough-metal) |
| Helmet + AR visor (game's helmet variant ~5k) | ≤5k / 1.5k / 400 | in the gear atlas: 2048², with emissive mask for the visor HUD glow |
| Plate carrier, pouches, radio, battery | 3k / 1k / 300 | gear atlas |
| M7 / M250 + optic | 2.5k / 800 / 200 | 1024² weapon atlas |
| Squad drone | 1.5k / 400 | 512² |
| MQ-9 Reaper (≈11 m long, 20 m span) | 5k / 1.5k / 400 | 2048² (albedo, normal, ORM); Hellfire missile 300 tris on the same sheet |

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
8. **Rig:** **skin to the game's own skeleton** (`GeneralSkeleton`, Godot's
   SkeletonProfileHumanoid with 22 bones: start from
   `art/reference/us_rifleman_rigged.glb`), with the same bone names and
   rest pose, so the game's AnimationLibrary (`anims_for(team, look)`) drives it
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
  ar_picture.gd       datalink tracking set + radar
  datalink_overlay.gd grey boxes + blue/red wireframe limbs (§3.1)
  combat_boost.gd     accuracy, speed, through-wall fire (§3.2)
  suas.gd             squad drone actor (datalink source)
  reaper.gd           MQ-9 orbit, sensor ring, Hellfire strikes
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
| 0 | **Probe** (`mods/probe`, built; Home = full dump, End = record a selected rifleman's behaviour 30 s; output in `mods/probe/out/`, never committed): dump one soldier's and one squad's properties and methods, its node and mesh structure, skeleton bones (and how many men have a live `Skeleton3D`), stance/target/visibility fields, accuracy/speed fields, the hit/damage function, the "look"/faction tables and Command's tool list; export a reference .glb | `docs/soldier-api.md` + `art/reference/soldier_ref.glb` exist; 4.4 option chosen |
| 1 | **Squad spawns**: buyable, correct roster, cost, cap, default visuals | Buy it in skirmish, 9 men spawn and fight; cost deducted |
| 2 | **Stats + overlay**: §3.2 boosts via `balance.json`; §3.1 datalink overlay | A/B test against standard squad: clearly more accurate and faster, scores kills through soft walls; boxes and wireframes track men at 200+ soldiers with <3% FPS cost |
| 3 | **Art v1**: blockout soldier in game on the real skeleton | Our mesh animates correctly through run/prone/fire/death |
| 4 | **AR mechanics**: shared picture, squad drone as datalink source, Reaper overwatch + Hellfire, counter-drone, EW weakness | Each toggle works on its own in F9; no FPS drop >5% with 4 squads |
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
