# UI probe: how to run it

The UI probe dumps the game's four native unit surfaces (bottom-left unit card,
roster tiles, world marks, buy menu) and every unit icon, then runs a few
experiments that feed the game's own painters with mod data. It's the input
for the universal unit layer ([plan-native-integration.md](plan-native-integration.md)).

## Before you press it

Start a skirmish and get these on the map, all on your side:

- **a plain rifle squad** (any game infantry squad of 2+ men);
- **a ground vehicle** (tank, APC, anything);
- **an Apache** (flying or on the pad);
- **the Future Infantry squad** (Insert or its buy card), if you can;
- **a Thunder**, flying, so its roster tile is up.

Then:

- have the **buy menu (sidebar) open**;
- point the camera so a few of **your units' marks are on screen**;
- **park the mouse** in an empty bit of the map, away from the panels.

You don't need to select anything. The probe selects units itself.

## Press it

Press **Pause / Break**. You can also use F9 → Probe → "UI dump", or the
Mod Dock button "Probe: UI dump".

It takes about 10 seconds. A toast says "UI probe done" and gives the folder.
While it runs you'll see:

- the selection jump between a squad, one man, the FI men, a vehicle and the Apache;
- the buy menu flick through its tabs;
- some plates, tiles and cards flash for a frame or two near the top of the screen (those are the experiments).

Your selection and your buy tab are put back when it ends. Don't click
during the run.

To skip the experiments, untick "UI dump: also run the experiments" in
F9 → Probe.

## Send me

The folder `mods/probe/out/ui_<date-time>/` (zip it). The PNGs are what matter
most, so include `tex/` too.

If something looks broken on screen afterwards (a card stuck, a tile with
the wrong icon), select something else: the game redraws them within a
quarter of a second. Tell me what you saw.

## What's in the folder

| File | What |
|---|---|
| `summary.json` | sections, notes, how long it took |
| `tour_<stop>.json` / `.png` | the dossier's card parts for each selection (squad, man, fi_*, ground_vehicle, helicopter, two_hulls): vm dicts, crops |
| `vm_direct.json` | `hull_readout.vm(v, game)` and its helpers for every vehicle kind on the map |
| `infantry_direct.json` | dossier `_card_vm`, `_man_row`, `_squad_vm`, `_pips_vm` for one man of each kind and one squad of each figure |
| `roster.json` / `roster.png` | every roster `_Item` (`e`, `sig`, all its variables) and `entries()` |
| `marks.json` / `mark_*.png` | `unit_marks` entries, `Mark` nodes, `_look_scale` / `_look_alpha`, bake caches |
| `icons.json` / `tex/*icon*.png` | `unit_figures.texture()` for every fig and hull kind, both sides |
| `buy.json` / `buy_cat*.png` | each buy tab, each card's variables, children, art and crop |
| `experiments.json` / `exp_*.png` | the experiments, each with a one-line verdict |
| `scripts.json` | methods, properties and constants of the UI scripts **and their inner classes** (`_Item`, `Mark`, `_Painter`, `_Face`, `ProductionCard`...) |
| `assets.json` | the file lists of `res://Assets/UI/marks`, `cards`, `units UI` |
