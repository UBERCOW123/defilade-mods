# defilade-mods

My mods for Defilade (Godot 4.7.1), built on
[DefiladeSE](https://www.nexusmods.com/defilade/mods/3).

## Layout

```
mods/
  hello_defilade/   starter mod (mod.json + main.gd)
  probe/            modder tool: dumps game data (Home) / records a soldier (End)
  future_soldier/   Future Soldier squad: Insert = deploy, F6 = datalink overlay
                    (tuning in balance.json; plan in docs/plan-future-soldier-squad.md)
link-mods.ps1       links mods/ into the game's user-data mods folder
```

## Setup

1. Install DefiladeSE into the game folder (see its Nexus page). A Steam
   update or file verification restores the original
   `libsentry.windows.release.x86_64.dll`, so re-extract DefiladeSE after one.
2. Run `.\link-mods.ps1` once. It junctions `mods\` to
   `%APPDATA%\Godot\app_userdata\Defilade\mods`, outside the Steam folder, so
   verification never wipes it.
3. Launch the game, press **F9**, and check that "Hello Defilade" is listed.

## Making a mod

Copy `mods/hello_defilade` to a new folder, change `id` in `mod.json` to match
the folder name, edit `main.gd`, then use **Hot-Reload** in the F9 menu.

API reference: `vendor/DefiladeSE/docs/MODDER_SDK_GUIDE.md` (DefiladeSE zip is
kept, untracked, in `vendor/`).

Game internals: `docs/game-api.md`, generated from the F9 → Dump API file.
Take the dump **during a match** (economy, commander and unit objects are null
in menus), then regenerate:

```
python -I tools/dump_to_md.py "C:\Program Files (x86)\Steam\steamapps\common\Defilade Demo\mods\DefiladeSE\dumps\defilade_api_dump.json"
```

Logs: `mods/DefiladeSE/defiladese_runtime.log` in the game folder.

## Releasing on Nexus

Zip a single mod as `mods/<mod_id>/...` so players extract it into the
Defilade folder. List DefiladeSE as a requirement.
