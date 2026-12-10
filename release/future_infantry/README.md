# Future Infantry 0.14.1

A near-future US infantry squad and a tilt-rotor UAV for Defilade, built as
their own units on top of the game: they train, fight and show in the game's
own UI like stock units, with their own weapons, sensors and tactics.

**Requires** [DefiladeSE](https://www.nexusmods.com/defilade/mods/3) 1.1.0 or
later (the mod loader; nothing else). Single-player, or co-op where everyone
agrees. Everything stands down in a live online match.

## Install

1. Install DefiladeSE first, as its page describes. It creates a `mods`
   folder next to `Defilade.exe`.
2. Unzip this download into that `mods` folder, so you have
   `...\Defilade Demo\mods\future_infantry\mod.json`.
   (`%APPDATA%\Godot\app_userdata\Defilade\mods` works too.)
3. Start the game. **Future Infantry** shows in DefiladeSE's Mods menu, with
   its settings under it.

Everything it needs is in the folder: scripts, models, textures and unit
cards. To uninstall, delete the `future_infantry` folder.

## The squad

Buy it on the **FUTURE INFANTRY** card in the buy menu's Infantry tab, or
press **Insert**. It needs the same research as the marksman and a built
barracks, costs supply and 9 men of manpower like the game's own cards,
trains at the barracks, then walks out of it. Right click the card cancels
the last one in training (full refund).

| Role | Men | Weapon |
|---|---|---|
| Autorifleman | 2 | M250 belt-fed 6.8 mm: covering fire |
| Assaulter | 3 | M8 carbine, 6.8 mm |
| Squad marksman | 2 | M7 rifle: aimed fire at range, full auto up close |
| Grenadier | 1 | Precision grenade launcher (main weapon) + M18 pistol |
| AT drone operator | 1 | M8 carbine + 3 anti-vehicle drones |

The riflemen and gunners carry the XM157 fire-control optic and suppressors.

- **Eagle Eye datalink:** what any of them, a friendly drone or the Thunder
  sees is shared with the whole squad. Enemies show as boxes and wireframes
  through walls (**F6** turns the overlay on and off).
- **Fire control:** men spread their fire across the enemies that matter
  most, turn onto flankers and keep a gunner on the main front.
- **Posture:** select the squad for its tactics panel: overwatch, standoff,
  garrison and smoke-screened moves, or AUTO.
- **Grenadier:** 36 rounds in 3-round magazines. He fires at enemies the
  rifles can't reach: airbursts over men in trenches or kept behind cover,
  rounds that go through the wall and burst inside the room for men in
  buildings, a breach round on a wall so the rifles get a line, and airbursts
  at helicopters and incoming drones. He never fires with a friendly near the
  burst. Up close he uses his pistol.
- **AT drone operator:** launches heat-homing top-attack drones at enemy
  vehicles on Eagle Eye, from cover. **F7** orders a strike on the vehicle
  under the cursor.

## Thunder UAV

Buy it in the Vehicles tab (same research as the Apache). It lands and
refuels at your helipad or base.

- **F5:** orbit the point under the cursor (launches if none is up).
  **F4:** all return and land. It comes home by itself when fuel runs low.
- It is a 220 m camera on Eagle Eye while airborne.
- **Hellfires:** 4, laser-guided by the Thunder itself. Auto fires at the
  enemy vehicle that matters most; **F3** orders one on the vehicle under the
  cursor. It doesn't double up on a vehicle an AT drone is already hitting.
- Select it on its roster tile or by clicking it: right click on an enemy
  vehicle = Hellfire, elsewhere = orbit there. Its card has ORBIT, HOVER,
  TARGET, the weapons mode and RECALL.
- Enemies shoot back (MANPADS, RPGs, AA guns, MGs); it carries flares.

## Keys

| Key | |
|---|---|
| Insert | Buy a Future Infantry squad |
| F6 | Datalink overlay on/off |
| F7 | AT drone strike on the vehicle under the cursor |
| F5 / F4 / F3 | Thunder: orbit here / return and land / Hellfire |

Everything else is in DefiladeSE's Settings under Future Infantry: the
overlay (on/off, which friendlies it shows, x-ray silhouettes), wall shots,
the tactics panel, AT drone and Hellfire modes, type icons, where squads
deploy, and a free-deploy switch for trying things out (off by default).

## Changes in 0.14.1

- Fixed: "DATALINK OFFLINE (online match)" in some single-player matches,
  which switched the whole mod off. It now stands down only when there are
  other players in the match.

## Changes in 0.14

- Fixed: the FUTURE INFANTRY and THUNDER buy cards showed but did nothing
  when clicked. Insert and the Mod Dock button still buy as before.
- No limit on Future Infantry squads (was 3 at a time).
