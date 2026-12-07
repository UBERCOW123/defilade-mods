# defilade-mods

My mods for Defilade (Godot 4.7.1), built on
[DefiladeSE](https://www.nexusmods.com/defilade/mods/3).

## Layout

```
mods/
  hello_defilade/   starter mod (mod.json + main.gd)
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

Use F9 → API dump (`mods/DefiladeSE/dumps/defilade_api_dump.json`) to find
real game property and method names.

Logs: `mods/DefiladeSE/defiladese_runtime.log` in the game folder.

## Releasing on Nexus

Zip a single mod as `mods/<mod_id>/...` so players extract it into the
Defilade folder. List DefiladeSE as a requirement.
