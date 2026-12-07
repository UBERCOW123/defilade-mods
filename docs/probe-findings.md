# Probe findings (run 1, 2026-12-07)

Source: `mods/probe/out/probe_2026-12-07T15-58-22/`. This was probe v0.1,
which froze the game after the soldier step; see "Probe incident". The key
reference files were copied to `art/reference/` (git-ignored game assets:
reference only, never redistribute).

## Soldiers

- **What a soldier is:** a `CharacterBody3D` node running
  `res://scripts/units/soldier.gd`, held in `Main.soldiers`. It has 500+
  script variables.
- **Children:** `CollisionShape3D`, `Fall` (Node3D model root:
  `Fall/<model>/Armature/GeneralSkeleton` + skinned meshes),
  `AnimationTree`, 2× `MeshInstance3D`, `VisibleOnScreenNotifier3D`,
  `Tag` (Label3D), **`Brain`** (AI node), `NadeInHand`.
- **Class:** `soldier.cls`, a `res://scripts/units/soldier_class.gd`
  RefCounted. Its `kind` field is the unit type.
- **`look`:** visual variation only (1–8), not the class.
- **Useful live fields:**
  - aim and steadiness: `aim_spread`, `steady_rate`, `squad_steady`
  - morale and stress: `nerve`, `suppression`
  - health, ammo and gear: `hp`, `ammo`, `spare_mags`, `grenades`,
    `smokes`, `jam_rate`
  - stance and orders: `posture`, `fire_rule`, `run_style`, `is_leader`,
    `team`
- **Behaviour bodies** (RefCounted helpers): `rifle_loco_body`,
  `cover_body`, `wall_body`, `crouch_body`, `prone_body`, `idle_body`,
  `run_cover_body`, `blind_body`, `service_record`.
- **Built-in x-ray:** `_xray_mat` (StandardMaterial3D), `_xray_meshes`
  (18), `_xray_on`, `_xray_tint`. The game can already draw a soldier
  through walls with a tint. Use this for the datalink "see-through" look
  (§3.1 of the plan), on top of our boxes and wireframes.

## Classes (`cls.kind`): stats from `soldier_class.gd`

Names come from `soldier_class.NAME` / `Kind` (run 2). Rows are live stats seen in run 1.

| kind | role (inferred) | mag | dmg | fire_interval | burst | spread | ideal / sight range | move_scale | reload | notes |
|---|---|---|---|---|---|---|---|---|---|---|
| **0** | **Rifleman** (`shot_rifleman`) | 30×8 | 15 | 0.115 | 3–5 | **1.0** | 15 / 64 | 1.0 | 2.3 | 2 grenades |
| 1 | GUNNER / LMG | 100×12 | 16.8 | 0.075 | 9–16 | 1.85 | 19 / 104 | 0.84 | 6.2 | shoots aircraft |
| 1 (heavy) | Heavy MG | 96×2 | 100 | 0.118 | 9–16 | 2.6 | 19 / 135 | 0.84 | 6.2 | `heavy_gun`, suppression 30 |
| 3 | MEDIC | 30×8 | 13 | 0.128 | 3–5 | 1.15 | 13 / 62 | 1.0 | 2.2 | `heal_scale` 0.52 |
| 4 | SUPPORT (ammo) | 30×8 | 14 | 0.12 | 3–5 | 1.1 | 14 / 62 | 0.92 | 2.0 | `crates` 1 |
| 5 | ROCKET (RPG) | 30×8 | 11 | 0.15 | 3–5 | 1.55 | 17 / 56 | 0.8 | 2.6 | 4 rockets |
| 9 | MEDEVAC | 30×8 | 12 | 0.13 | 3–5 | 1.2 | 12 / 56 | 1.04 | 2.2 | `heal_scale` 0.52, no nades |
| 12 | PORTER | 30×8 | 12 | 0.13 | 3–5 | 1.3 | 12 / 53 | 0.96 | 2.2 | no nades |
| 17 | SPOTTER (recon, scoped) | 30×8 | 24 | 0.16 | 1–2 | **0.42** | 60 / 108 | 0.94 | 2.05 | `has_scope` |

Other class fields: `recoil`, `settle_time`, `settle_gain`, `muzzle_energy`,
`suppress_radius`, `suppression_weight`, `air_damage`, `ballistic`,
`tracer_*`, `barrel_len`, `sound_stem`.

**Future Soldier rifleman = a copy of the kind-0 class with changed
numbers.** For example, the marksman's 0.42 spread shows the engine
already supports very accurate men.

## Visuals

- **Skeleton:** `GeneralSkeleton`, Godot's standard **SkeletonProfileHumanoid**
  (22 bones): Hips, Spine, Chest, UpperChest, Neck, Head, L/R Shoulder,
  UpperArm, LowerArm, Hand, UpperLeg, LowerLeg, Foot, Toes. Any Blender
  model rigged or retargeted to this profile can use the game's
  animations.
- **Animations:** 367 clips in one library, driven by an `AnimationTree`:
  aim-down-sights in 8 directions, fire 1–5, crouched/standing jog with
  start/stop, blind fire, aid, hits from 4 sides, prone, wall cover and
  more. Index: `art/reference/animations_index.json`. Library:
  `soldier_animations.res`.
- **US soldiers** use the `mc_1..mc_5` bodies (MultiCam), each
  **~20,000 triangles**, with `(helmet)` (~5k) and `(bare)` head variants
  and a blood-overlay copy.
- **Atlases:** `west_mc_atlas` is 2048×2560, plus a 2048² squad-tape sheet.
  The Russian atlases are 2048×3072.
- **Weapons:** PKM ~1.7k tris, RPG-7 ~1k tris.
- **Shaders:** `soldier_blood.gdshader`, `dressing.gdshader`, and the
  vehicle and trench shaders.
- **Reference rig:** `art/reference/us_rifleman_rigged.glb` is a posed,
  skinned US rifleman with Armature, ~23k tris. Import it into Blender as
  the base for scale, proportions and weighting.

→ **The plan's art budget (§4.1) was too low.** Match the game: body
**≤20k tris**, helmet ≤5k, on a **2048×2560-class atlas**.

## Probe incident

v0.1 grouped soldiers by fast-changing combat state, so it saw 23 "classes"
instead of ~9. For each one, `assets.collect()` followed property links
(squad → squadmates) and exported every soldier it reached: 151 scene .glb
files and 2 GB in a few frames. The game froze and closed.

v0.2 fixes this:
- it groups by `cls.kind` + team
- it is data-only by default, with an opt-in visuals setting
- each (team, look) model is exported at most once, from its own subtree
  only
- it yields a frame between steps

Still to capture with v0.2 (never reached in run 1): the `Brain` AI node,
squads, drones/air, the buy-menu tool table, factions, the AI commander,
and the script constants/signatures. The behaviour recording (End) has not
run yet either.


# Run 2 (probe v0.2, 2026-12-07 16:17): 46 men, 254 scripts, 3–4 s, no freeze

No GDScript source ships (release build). All 254 scripts have method
signatures, variables and **constants**, in `mods/probe/out/.../scripts/`.

## `soldier_class.gd`: the unit table
- `make(k)` builds a class for `Kind`: RIFLEMAN 0, LMG 1, MARKSMAN 2,
  MEDIC 3, SUPPORT 4, ROCKET 5, DRONE (FPV op) 6, MORTAR 7/8, MEDEVAC 9,
  ENGINEER 10, CREW 11, PORTER 12, MANPADS 13, ATGM 14/15, SNIPER 16,
  SPOTTER 17.
- `NAME`, `TAG` (RFL, LMG, DMR, …), `COLOUR`, per-kind `OLD_MAGS`.
- `SQUAD_TEMPLATE` = [LMG, MEDIC, RIFLEMAN, MARKSMAN, SUPPORT].
  `OLD_RIFLE_SQUAD` = 9 men.
- Constants: `SIGHT_K` 1.4, `GUNNER_DAMAGE_K` 1.4, `MARKSMAN_SIGHT` 74,
  `SPARES` 8.

## `soldier.gd` (751 methods): hooks we will use
- `set_xray(on, tint)`: built-in see-through rendering (datalink visual).
- `fire_at(at, wildness, reach)` → `_fire_round` → `_fire_flight` /
  `_fire_land`: firing with spread ("wildness") and range.
- `take_damage(amount, from)`, `add_suppression(v)`, `can_fire()`,
  `aim(at, delta, known_clear)`, `hold_aim`, `stop_aiming`.
- Constant `BASE_SPREAD` 0.031 is multiplied by class `spread`.

## `soldier_brain.gd` (419 methods): the rifleman's AI
- `State`: ADVANCE 0, MOVE_TO_COVER 1, IN_COVER 2, PEEK 3, REPOSITION 4,
  LAST_STAND 5, MANOEUVRE 6, … PRONE 23 (27 states).
- `Stance`: ATTACK_MOVE 0, DEFEND 1, AMBUSH 2.
- Targeting: `_pick_target(now)`, `_adopt_target(who)`, `has_target()`,
  `target_visible()`, `_forget_unseen(now)`, `contacts`, `fire_reach`,
  `peek_through`.
- Personality per brain: `reaction` (0.41), `aggression` (0.9),
  `discipline` (0.93), `patience`, `mind_rate`. These are tuning knobs for
  our squad.
- `brain.body` is the soldier and `brain.squad` is the squad.
  `Command.selected_men` holds **brains**.

## `squad.gd` (240 methods): shared knowledge = the datalink hook
- `report_contact(enemy, pos, t, by)`, `contact_ids()`, `known`,
  `known_ttl()`, `threat_positions(storey)`, `recent_threats(...)`.
- The datalink pushes every tracked enemy into each networked squad with
  `report_contact`, and keeps them fresh longer than `known_ttl()`.
- It also handles breaching, stacking, flanking, the council (squad
  decisions), cohesion and `radio_delay()`.

## `scout_drone.gd`: the sniper's drone = base for our squad sUAS
- `make(g, p, puppet)`, `go(at)`, `recall()`, `flying()`, `can_go()`,
  `eyes_of(for_team)`, `any_up(for_team)`, `far_seen(body)`, `seen`,
  `battery`, `jammed`, `take_round(from)`, `_shot_down(...)`.
- Constants: `SIGHT` 100 m, `ALT` 35 m, `ORBIT_R` 24, `SPEED` 14,
  `BATTERY` 180 s, `HIDDEN_R` 25.
- It is owned by `recon_team.gd` (`the_drone(make)`, `drone_go(at)`,
  `drone_home()`, `DRONE_REACH` 340), not `Main.drones`. That's why the
  probe reported "no drones".

## Buy menu (`Command` tools, index → price)
RIFLEMAN 9 → 33 · GUNNER 10 → 44 · MEDIC 11 → 41 · MARKSMAN 12 → 61 ·
DRONE OP 13 → 100 · RPG 27 → 55 · ENGINEER 31 → 44 · RECON SQUAD 59 → 294 ·
MECH SQUAD 60 → 952 · ATGM TEAM 56 → 1000 · BLACK HAWK 52 → 1261 ·
APACHE 23 → 1521 · AIR STRIKE 46 → 1960 · NUKE 54 → 15000. There are 64 tools
in total (`command/tools.json`). Labels and prices come from
`tool_label(t)` / `price_of(t)`.

## Behaviour recording (30 s, rifleman's brain)
1. **ADVANCE** for 0–12.8 s, stepping in and out of formation.
2. **Contact** at 13 s (`_target_conf` → 1.0), with gunfire heard from
   ~21 s (`_heard_dir`).
3. **MOVE_TO_COVER** from 12.8 s, then **IN_COVER** at 24.4 s.
4. A **PEEK ↔ IN_COVER** cycle every 0.3–1.1 s. Each peek fires a 14–19
   round burst (`_burst_left`) and stays exposed for about 1.1 s
   (`_exposed_t`).
5. **MOVE_TO_COVER** (reposition) at 28.1 s, then back in cover.

The recorder captured the brain because `selected_men` holds brains. It now
maps the selection to the soldier and records soldier + brain + squad
together. A squad-search bug that wrote `timeline.json` into the game
folder is fixed.
