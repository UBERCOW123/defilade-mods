"""Package the release build of Future Infantry.

    python tools/build_release.py             # -> dist/future_infantry/ and dist/future_infantry-<version>.zip
    python tools/build_release.py --install   # also copy it into the game's mods folder (for testing)

Copies only what the mod needs at runtime from mods/future_soldier (the dev
mod, untouched), then lays release/future_infantry/ over it: release.json
(fixed settings, hidden dev switches, no research output: see main.gd
_load_release), the player README and the release mod.json (id
future_infantry, so it sits beside the dev mod future_soldier in the Mods
menu; main.gd lets only one copy run at a time, the first to load, so disable
one of them there). --install copies the build to <game>/mods/future_infantry,
the folder next to Defilade.exe where players put it too.

Left out: out/ (probe and AAR output), the skin research sets (only V3 ships,
the skin is fixed to V3 in release.json), unused scripts, docs and tools.
"""
import json
import os
import shutil
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "mods" / "future_soldier"
OVER = ROOT / "release" / "future_infantry"
DIST = ROOT / "dist"
OUT = DIST / "future_infantry"
GAME = Path(os.environ.get("DEFILADE_DIR", r"C:\Program Files (x86)\Steam\steamapps\common\Defilade Demo"))

# lib scripts kept for the dev mod but not loaded any more
SKIP_LIB = {"thunder_ui.gd", "thunder_card.gd"}

# runtime files that must exist (made locally by tools/*.py, not in git)
NEED = [
    "models/m8.json", "models/m7.json", "models/m250.json", "models/pgs.json",
    "models/ruck.json", "models/thunder.json",
    "textures/v3/future_soldier_atlas.png", "textures/v3/future_rifle_atlas.png",
    "textures/thunder.png", "art/thunder_mark.png", "art/thunder_photo.png",
]


def copy(rel: str) -> None:
    src = SRC / rel
    dst = OUT / rel
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)


def main() -> int:
    missing = [r for r in NEED if not (SRC / r).exists()]
    if missing:
        print("missing runtime files (run the tools that make them first):")
        for r in missing:
            print("  " + r)
        return 1
    if OUT.exists():
        shutil.rmtree(OUT)
    OUT.mkdir(parents=True)

    for rel in ["main.gd", "balance.json"]:
        copy(rel)
    for f in sorted((SRC / "lib").rglob("*.gd")):
        if f.name not in SKIP_LIB:
            copy(str(f.relative_to(SRC)))
    for f in sorted((SRC / "art").glob("*.png")):
        copy(str(f.relative_to(SRC)))
    for f in sorted((SRC / "models").glob("*.json")):
        copy(str(f.relative_to(SRC)))
    for f in sorted((SRC / "textures" / "v3").rglob("*")):
        if f.is_file():
            copy(str(f.relative_to(SRC)))
    copy("textures/thunder.png")

    for f in sorted(OVER.rglob("*")):
        if f.is_file():
            dst = OUT / f.relative_to(OVER)
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dst)

    # every JSON must still parse, and the release must keep the dev code's version
    for f in OUT.rglob("*.json"):
        json.loads(f.read_text(encoding="utf-8"))
    dev_v = json.loads((SRC / "mod.json").read_text(encoding="utf-8"))["version"]
    rel_v = json.loads((OUT / "mod.json").read_text(encoding="utf-8"))["version"]
    if dev_v != rel_v:
        print(f"warning: release mod.json is {rel_v}, dev mod.json is {dev_v}")

    zpath = DIST / f"future_infantry-{rel_v}.zip"
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(OUT.rglob("*")):
            if f.is_file():
                z.write(f, Path("future_infantry") / f.relative_to(OUT))
    n = sum(1 for f in OUT.rglob("*") if f.is_file())
    mb = sum(f.stat().st_size for f in OUT.rglob("*") if f.is_file()) / 1e6
    print(f"built {OUT} ({n} files, {mb:.1f} MB) and {zpath.name}")
    if "--install" in sys.argv:
        mods = GAME / "mods"
        if not (mods / "DefiladeSE").is_dir():
            print(f"not installed: no DefiladeSE in {mods}")
            return 1
        dst = mods / "future_infantry"
        if dst.exists():
            shutil.rmtree(dst)
        shutil.copytree(OUT, dst)
        print(f"installed to {dst}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
