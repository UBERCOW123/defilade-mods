# Soldier values we can reach (and what Future Infantry changes)

Defilade's scripts are encrypted, so we can't read or change the game's
logic. What a mod **can** do is read and write the values a soldier carries,
and call a few public methods. Everything below comes from the probe dumps
(`mods/probe/out/`, one rifleman read in a live match) and `balance.json`.
Meanings marked *(inferred)* are worked out from names and play, not from
source.

There are three places values live:

| Where | What it is | How we change it |
|---|---|---|
| **Class** (`soldier.cls`) | The soldier's weapon and kit profile. Shared by kind in the stock game. | Each Future Infantry man gets **his own copy**, so normal troops are never touched. |
| **Brain** (`soldier/Brain`) | The AI's personality and timers, per man. | Set per man and put back on unload. |
| **Body** (`soldier`) | Live state: health, ammo, suppression, speed. | Set once (health, grenades, ammo) or nudged every frame (suppression). |

---

## 1. Class: weapon and kit

Stock values per kind, then what each Future Infantry weapon ends up with
(the weapon profile is applied first, then the smart-optic and training
multipliers: spread ×0.35, settle time ×0.5, recoil ×0.5, +1 grenade).

| Value | Meaning | Rifleman (0) | **M8** (FI kind 0) | Marksman (2) | **M7** (FI kind 2) | Gunner (1) | **M250** (FI kind 1) |
|---|---|---|---|---|---|---|---|
| damage | per hit | 15 | **22** | 58 | **26** | 16.8 | **24** |
| fire_interval | s between shots | 0.115 | **0.14** | 1.6 | **0.32** (0.12 close) | 0.075 | **0.09** |
| burst_lo–hi | rounds per burst | 3–5 | 3–5 | 1–2 | **1–3** (3–6 close) | 9–16 | **8–14** |
| mag_size × mags | magazine × spares | 30 × 8 | **20 × 10** | 5 × 8 | **20 × 9** | 100 × 12 | **100 × 6** |
| reload_time | s | 2.3 | **2.4** | 3.4 | **2.6** | 6.2 | **5.5** |
| spread | aim cone, lower = tighter | 1.0 | **0.35** | 0.3 | **0.105** (0.16 close) | 1.85 | **0.65** |
| recoil | climb per shot | 0.3 | **0.225** | 0.48 | **0.25** | 0.95 | **0.55** |
| settle_time | s to settle the aim | 1.6 | **0.8** | 2.6 | **1.3** | 2.4 | **1.2** |
| settle_gain | how fast aim settles *(inferred)* | 0.48 | 0.48 | 0.22 | 0.22 | 0.72 | 0.72 |
| ideal_range | m, where he likes to fight | 15 | **18** | 30 | **40** | 19 | **35** |
| sight_range | m, how far he spots | 64.4 | **85** | 103.6 | **110** | 103.6 | **110** |
| suppression_weight | suppression his fire causes | 1.0 | **1.3** | 1.5 | **1.4** | 2.4 | **3.0** |
| suppress_radius | m, around each round | 1.9 | 1.9 | 2.2 | 2.2 | 2.9 | 2.9 |
| muzzle_energy | penetration and effects *(inferred)* | 2.2 | **2.6** | 3.0 | **2.9** | 3.4 | **3.6** |
| grenades | at spawn | 2 | **3** | 1 | **2** | 1 | **2** |
| move_scale | walking speed multiplier | 1.0 | 1.0 | 0.96 | 0.96 | 0.84 | 0.84 |

Also on the class but unchanged: `has_scope`, `has_bipod`, `has_drum`,
`shoots_aircraft`/`air_damage` (the stock gunner can fire at helicopters; so
does our M250), `heal_scale`, tracer look (`tracer_every`, colour, length),
`sound_stem`, barrel and stock lengths for the gun model, `muzzle_scale`.

**Speed:** no Future Infantry value changes movement. M7 men walk at the
marksman's 0.96 and the M250 gunner at the gunner's 0.84, the same as stock.

---

## 2. Brain: how he responds

Values from one stock rifleman; the game rolls these per man, so they vary
a little between soldiers.

| Value | Meaning | Stock sample | Future Infantry |
|---|---|---|---|
| reaction | delay before reacting, s *(inferred)* | 0.455 (0.29–0.46 seen) | **×0.5, at least 0.12** (≈0.15–0.23) |
| aggression | push forward vs hang back | 0.68 | **×1.1** (≈0.74) |
| discipline | holds orders and fire under stress *(inferred)* | 0.925 | **1.0** |
| patience | waits before moving or peeking *(inferred)* | 1.31 | unchanged |
| react_k | reaction multiplier | 1.0 | unchanged |
| mind_rate | thinking speed *(inferred)* | 1.0 | unchanged |
| think_dt | s between AI decisions | 0.166 | unchanged |
| ears | hearing range multiplier *(inferred)* | 1.0 | unchanged |
| fire_reach | how far he'll engage, multiplier *(inferred)* | 1.0 | unchanged |
| roof_k | rooftop preference *(inferred)* | 2.0 | unchanged |
| cover_hold_min | s he stays in a cover spot | 2.7 | unchanged |

Methods we use: `_adopt_target(enemy)` (fire control hands a man his
target), `has_target()`, `target_visible()`.

---

## 3. Body: live state

| Value | Meaning | Stock | Future Infantry |
|---|---|---|---|
| hp | health | 100 | **125** (body armour) |
| suppression | how pinned he is right now | 0 | **decays faster**: keeps 35% per second on top of the game's own decay |
| suppress_gain | how much incoming fire suppresses him *(inferred)* | 1.0 | unchanged |
| nerve | morale *(inferred)* | 1.0 | unchanged |
| steady_rate / squad_steady | how fast he steadies, alone / with his squad *(inferred)* | 1.0 / 1.06 | unchanged |
| aim_spread | live aim spread multiplier | 1.0 | unchanged |
| jam_rate | weapon jam chance multiplier | 1.0 | unchanged |
| move_speed | current walking speed, m/s | 4.48 | unchanged (set by the game from move_scale) |
| terrain_scale | speed over rough ground | 1.0 | unchanged |
| spot_r | m, close-range spotting radius *(inferred)* | 15 | unchanged |
| thermal_on | thermal sight (sees through smoke and dark) *(inferred)* | false | unchanged |
| ammo / spare_mags / grenades / smokes / kit_nades | ammunition and kit | 30 / 8 / 2 / 1 / 4 | matched to the new weapon |

Methods we use: `fire_at(point, wildness, reach)` (through-wall bursts),
`take_damage(amount, from)`, `add_suppression`, `chest_position()`,
`set_xray(on, tint)`.

---

## Squad

`squad.known` (the squad's shared contacts), `report_contact(enemy, pos,
time)` (how the datalink tells the squad), `members`, `leader`, `formed`,
`callsign`.

---

## Levers added in v0.6

`suppress_gain` 0.7, `jam_rate` 0.5, `spot_r` ×1.3 (body); `ears` ×1.5,
`patience` ×1.3, `aggression` ×0.95 (brain); spread ×0.25; damage M8 24,
M7 30, M250 27; muzzle energy 3.0 / 3.3 / 3.8. `thermal_on` was left off:
the soldier script pairs it with `_apply_thermal()`, which looks like the
thermal-camera rendering of the man, not his own sight.

## The original list of levers

- **suppress_gain** below 1: a real way to make them harder to pin than our
  extra decay. Body armour and training would justify about 0.7.
- **jam_rate** below 1: the M7 and M250 are new weapons; reliability is a
  fair tweak.
- **thermal_on**: the ENVG-B night and thermal goggles the US Army fields now.
  The datalink helmet would justify it in smoke and at night.
- **ears** and **spot_r**: helmet sensors that pick up gunfire direction
  (real: acoustic shot detection on soldiers and vehicles).
- **patience** and **cover_hold_min**: how cautious the squad plays.

How much work each takes:
- **Class values** (section 1) and **brain values** (section 2, through
  `boost.brain_mult` / `brain_set`): `balance.json` only.
- **Body values** (`suppress_gain`, `jam_rate`, `thermal_on`, `spot_r`): need
  a small addition to `lib/boost.gd` to set them per man and put them back.
