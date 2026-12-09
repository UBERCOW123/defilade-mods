# Thunder UAV thread: where it stands (2026-12-08)

The Thunder VTOL UAV is a mod-owned aircraft in `mods/future_soldier`.
Scripts: `lib/thunder*.gd`. Tools: `tools/thunder_mesh.py`, `tools/thunder_mark.py`, `tools/thunder_photo.py`.
None of it is committed yet: check `git status`.

The native-UI and universal-unit work that grew out of this thread is in
[plan-native-integration.md](plan-native-integration.md). The Thunder should
move onto that system once it exists, and the open items below say where.

## Done (compiles; the user is playtesting)

- **Model and flight:**
  - Model from `art/reference/vehicles/thunder.glb`: mirror-symmetry orient, props cut off and spinning, normal-aware decimation, painted.
  - Kinematic VTOL flight: lift, convert, cruise, orbit at 30 m (kept under the camera's ~61 m closest zoom), return, land.
- **Eagle Eye:** feeds the datalink as a UAV sensor (`link.extra_uavs`).
- **Buy card:** its own card in the Vehicles tab (a second `lib/shop.gd`).
- **Hellfires:**
  - 4 in belly bays, 2 a side. Mod-owned missile using the game's Hellfire numbers.
  - Laser lay, bay doors, grace period after take-off, settle time in orbit.
  - Auto / orders-only (F3) / off.
- **Enemy fire:** MANPADS, RPGs, flak and MGs, with the game's numbers.
  - The SAM uses the game's 9M336 numbers: flight, seeker, fuse and damage.
- **Flares:** like the game's helicopter, 2 salvos of 8, fired when a SAM is 1.7 s out; each burning flare can seduce the seeker. Refilled on the ground.
- **Roster tile and selection:**
  - A mod-owned tile laid on the game roster's grid (`unit_roster.gd` constants), after the vehicle tiles, drawn like `_Item`.
  - Plan-view icon `art/thunder_mark.png`.
  - Click / shift / double-click, right-click orders, Esc.
  - DATALINK HUD text moved under the roster.
- **Probe:**
  - The air probe (ScrollLock) dumps helicopters, Hellfire, camera, the roster tiles' `e` dicts, `roster.png` and `screen.png`.
  - `tools/check_mods.sh` now compiles every `lib/*.gd` (the `DEFILADE_MOD_CHECK=1` env var).

## Consolidation pass (2026-12-09)

- A player recall (F4, RECALL) or a new orbit order now cancels the pending return-to-station of an auto rearm or damage run; before, it relaunched to the old point once repaired.
- A Thunder that can't be based (no helipad, base or camera ground) refunds its price instead of eating it.
- A replacement Thunder takes the first free callsign and parking slot, not `bodies.size()` (a lost THUNDER 1 used to give two THUNDER 2s parked on one spot).
- Hellfire / AT drone deconfliction (`thunder.peer`, `atd.peer`, `homing_ids()`); Hellfire targets get the overlay's homing mark.
- Right click with a Thunder selected uses the game's hover target first, like the TARGET pick (`order_hellfire_vehicle`).
- The UAV HUD line shows without a Future Infantry squad; Thunder stats reset each match; reference cycles (thunder <-> atd, thunder <-> threat) broken on unload.

## Open

**2026-12-09, native-integration thread:** the Thunder now runs on the
native unit layer (`lib/native/`, wired by `lib/thunder_native.gd`;
design in [plan-native-integration.md](plan-native-integration.md), "Step 2
as built"). That covers items 1, 2, 3 and 5 below:
- the card is wired (generic `native/card.gd`, fed by `thunder_native._card_vm`);
- it has a world mark;
- the roster tile is on the layer;
- clicking the model selects it.

It also gets box select and control groups. Its buy card goes through
`native/buy.gd`. `lib/thunder_ui.gd` and `lib/thunder_card.gd` are no
longer loaded; they're kept until the user has playtested the layer. The
game-painter switch (items 2 and 3) still waits on the UI probe's results.

1. **Unit card**
   - `lib/thunder_card.gd` and `art/thunder_photo.png` are written but **not wired in** (`main.gd` doesn't load the card; `thunder_ui.gd` doesn't create it).
   - Superseded if the native-integration work can drive the game's own `hull_card.gd` with a Thunder view-model. Decide there; wire or delete it.
2. **World mark**
   - Missing: the plate above the Thunder, like `unit_marks.gd`.
   - Constants are known (`PLATE` 44x30, `FIG_BOX` 36x17 at `FIG_MID` 22,11.5, `FOOT_LINE` 24.5, `FOOT_BASE` 27.5, `FOOT_IN` 5, `LIFT_HULL` 3.6, `RISE` 6). Its zoom scale and fade are on `marks._look_scale` / `_look_alpha`.
   - `unit_marks.gd` has `paint(ci, e, hot)` / `paint_on(ci, e, hot)`: the game's own painter, taking an entry dict. It may draw our plate natively. Native-integration work.
3. **Roster tile**
   - Switch it to the game painter (`unit_marks.paint`), or the game's `_Item`, once the probe shows whether a mod icon can be given to it. `unit_figures.gd` loads `res://Assets/UI/marks/%s/%s.png` by `fig`.
4. **Playtest checks** (nothing here was seen in-game yet):
   - belly bay doors (`doors`, `belly_slope`, `door_open_rad` in balance)
   - nacelle pods / prop pivot (`tilt_pivot_back_m`, `nacelle_len_m`, `nacelle_r_m`)
   - flares vs SAMs (`sam_seduce`, `flare_salvos`)
   - Hellfire mesh orientation (`hf_mesh_yaw_deg`)
5. **Clicks on the Thunder in the world:** they reach the helipad under it (the HELIPAD panel opened). Picking the Thunder by clicking its model belongs to the universal selection work.
6. **Evasion:** the game's helicopters also jink and break on a missile warning (`air_evade.gd`: NONE, JINK, BREAK, MASK, OUT). Not done for the Thunder.
7. **Commit:** commit the Thunder once the user has playtested it (no commits yet).
