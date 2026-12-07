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

| kind | role (inferred) | mag | dmg | fire_interval | burst | spread | ideal / sight range | move_scale | reload | notes |
|---|---|---|---|---|---|---|---|---|---|---|
| **0** | **Rifleman** (`shot_rifleman`) | 30×8 | 15 | 0.115 | 3–5 | **1.0** | 15 / 64 | 1.0 | 2.3 | 2 grenades |
| 1 | LMG (PKM/drum, bipod) | 100×12 | 16.8 | 0.075 | 9–16 | 1.85 | 19 / 104 | 0.84 | 6.2 | shoots aircraft |
| 1 (heavy) | Heavy MG | 96×2 | 100 | 0.118 | 9–16 | 2.6 | 19 / 135 | 0.84 | 6.2 | `heavy_gun`, suppression 30 |
| 3 | Medic-type | 30×8 | 13 | 0.128 | 3–5 | 1.15 | 13 / 62 | 1.0 | 2.2 | `heal_scale` 0.52 |
| 4 | Ammo bearer | 30×8 | 14 | 0.12 | 3–5 | 1.1 | 14 / 62 | 0.92 | 2.0 | `crates` 1 |
| 5 | RPG gunner | 30×8 | 11 | 0.15 | 3–5 | 1.55 | 17 / 56 | 0.8 | 2.6 | 4 rockets |
| 9 | light (medic sound) | 30×8 | 12 | 0.13 | 3–5 | 1.2 | 12 / 56 | 1.04 | 2.2 | `heal_scale` 0.52, no nades |
| 12 | light (engineer?) | 30×8 | 12 | 0.13 | 3–5 | 1.3 | 12 / 53 | 0.96 | 2.2 | no nades |
| 17 | Marksman (scope) | 30×8 | 24 | 0.16 | 1–2 | **0.42** | 60 / 108 | 0.94 | 2.05 | `has_scope` |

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
