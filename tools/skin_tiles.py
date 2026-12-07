"""Future Infantry skin: cut the US atlas into AI-editable tiles and paste
the edits back.

    python -I tools/skin_tiles.py cut      # masks + tiles -> art/skin_work/
    python -I tools/skin_tiles.py paste    # *_edit.png -> mods/future_soldier/textures/

cut
    Reads every US body (art/reference/meshes/mc_*.glb: all five looks plus
    the separate helmet meshes) and sorts each triangle by where it sits in
    the T-pose:
        helmet  the separate helmet meshes, and the top of the head on
                bodies whose helmet is part of the body
        torso   hips to shoulders, arms excluded: plate carrier, pouches,
                shirt under them
    Their UV triangles become masks on west_mc_atlas.png (all looks
    together, so the skin is universal). Nearby islands are grouped into
    tiles; each tile is written as
        art/skin_work/<part>/<part>_NN.png        the atlas crop: edit this
        art/skin_work/<part>/<part>_NN_mask.png   white = may change (shrunk
                                                  6 px inside the UV islands)
    plus art/skin_work/manifest.json (tile offsets) and
    art/skin_work/<part>_overview.png (where the tiles are).

    Edit a tile with any masked image model (Photoshop Generative Fill, Flux
    Fill, SDXL inpainting...) and save it beside the original as
    <part>_NN_edit.png, same size. Ask for a flat, unlit texture: no
    shadows, no perspective.

paste
    Every *_edit.png is blended back inside its mask (soft 2 px edge, never
    outside the islands) onto a copy of the stock atlas, written to
    mods/future_soldier/textures/future_soldier_atlas.png (git-ignored: it
    is a derivative of the game's art). The mod loads it on our men only;
    in game, F9 -> Reload Mods shows a new paste. Also writes
    art/skin_work/check_wire.png: the result with every UV edge drawn, to
    spot paint crossing an island edge (it shows as a seam on the model).
"""
import json
import sys
from glob import glob
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).parent))
import uv_layout as U  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ATLAS = ROOT / "art/reference/textures/west_mc_atlas.png"
MESHES = ROOT / "art/reference/meshes"
WORK = ROOT / "art/skin_work"
OUT = ROOT / "mods/future_soldier/textures/future_soldier_atlas.png"

SHRINK_PX = 6      # keep edits this far inside the UV islands
GROUP_PX = 14      # islands closer than this form one tile
PAD_PX = 16        # context around each tile for the image model
MIN_AREA = 1500    # ignore specks


def part_of(c, helmet_mesh, top):
    """Part of a triangle from its centroid c (T-pose, metres, y up)."""
    x, y, _z = c
    if helmet_mesh:
        return "helmet"
    if abs(x) < 0.2 and y > top - 0.2:
        return "helmet"
    if abs(x) < 0.24 and 0.95 < y <= top - 0.3:
        return "torso"
    return None


def build_masks(size):
    W, H = size
    masks = {p: Image.new("L", size, 0) for p in ("helmet", "torso")}
    wire = []
    for f in sorted(glob(str(MESHES / "mc_*.glb"))):
        j, b = U.load_glb(f)
        helmet_mesh = "(helmet)" in Path(f).name
        for m in j["meshes"]:
            for prim in m["primitives"]:
                pos = U.accessor(j, b, prim["attributes"]["POSITION"])
                uv = U.accessor(j, b, prim["attributes"]["TEXCOORD_0"])
                idx = U.accessor(j, b, prim["indices"]).reshape(-1, 3) if "indices" in prim else np.arange(len(uv)).reshape(-1, 3)
                top = float(pos[:, 1].max())
                px = np.stack([uv[:, 0] * W, uv[:, 1] * H], axis=1)
                for t in idx:
                    poly = [tuple(px[k]) for k in t]
                    wire.append(poly)
                    part = part_of(pos[t].mean(axis=0), helmet_mesh, top)
                    if part:
                        ImageDraw.Draw(masks[part]).polygon(poly, fill=255)
    return masks, wire


def cut():
    atlas = Image.open(ATLAS).convert("RGBA")
    masks, _ = build_masks(atlas.size)
    manifest = {"atlas": str(ATLAS.relative_to(ROOT)), "size": list(atlas.size), "tiles": []}
    for part, m in masks.items():
        a = np.array(m) > 0
        grouped, n = ndimage.label(ndimage.binary_dilation(a, iterations=GROUP_PX))
        shrunk = ndimage.binary_erosion(a, iterations=SHRINK_PX)
        d = WORK / part
        d.mkdir(parents=True, exist_ok=True)
        over = Image.blend(atlas, Image.new("RGBA", atlas.size, (0, 0, 0, 255)), 0.6)
        tint = Image.new("RGBA", atlas.size, (255, 80, 60, 0))
        tint.putalpha(Image.fromarray((a * 140).astype(np.uint8)))
        over = Image.alpha_composite(over, tint)
        od = ImageDraw.Draw(over)
        k = 0
        for (x0, y0, x1, y1) in _boxes(ndimage.find_objects(grouped), a.shape):
            area = int(a[y0:y1, x0:x1].sum())
            if area < MIN_AREA:
                continue
            name = f"{part}_{k:02d}"
            atlas.crop((x0, y0, x1, y1)).save(d / f"{name}.png")
            Image.fromarray((shrunk[y0:y1, x0:x1] * 255).astype(np.uint8)).save(d / f"{name}_mask.png")
            manifest["tiles"].append({"name": name, "part": part, "box": [x0, y0, x1, y1], "area": area})
            od.rectangle([x0, y0, x1, y1], outline=(0, 255, 255, 255), width=4)
            od.text((x0 + 6, y0 + 4), name, fill=(255, 255, 255, 255))
            k += 1
        over.save(WORK / f"{part}_overview.png")
        print(f"{part}: {k} tiles")
    (WORK / "manifest.json").write_text(json.dumps(manifest, indent=1))
    print("wrote", WORK)


# Padded tile boxes; a box mostly inside another is merged into it.
def _boxes(slices, shape):
    boxes = []
    for sl in slices:
        boxes.append([max(0, sl[1].start - PAD_PX), max(0, sl[0].start - PAD_PX),
                      min(shape[1], sl[1].stop + PAD_PX), min(shape[0], sl[0].stop + PAD_PX)])
    merged = True
    while merged:
        merged = False
        for i in range(len(boxes)):
            for j in range(i + 1, len(boxes)):
                a, b = boxes[i], boxes[j]
                ix = min(a[2], b[2]) - max(a[0], b[0])
                iy = min(a[3], b[3]) - max(a[1], b[1])
                small = min((a[2] - a[0]) * (a[3] - a[1]), (b[2] - b[0]) * (b[3] - b[1]))
                if ix > 0 and iy > 0 and ix * iy > 0.5 * small:   # mostly inside the other
                    boxes[i] = [min(a[0], b[0]), min(a[1], b[1]), max(a[2], b[2]), max(a[3], b[3])]
                    del boxes[j]
                    merged = True
                    break
            if merged:
                break
    return sorted(boxes, key=lambda b: (b[1], b[0]))


def paste():
    man = json.loads((WORK / "manifest.json").read_text())
    atlas = Image.open(ATLAS).convert("RGBA")
    out = atlas.copy()
    n = 0
    for t in man["tiles"]:
        d = WORK / t["part"]
        ed = d / f"{t['name']}_edit.png"
        if not ed.exists():
            continue
        x0, y0, x1, y1 = t["box"]
        img = Image.open(ed).convert("RGBA")
        if img.size != (x1 - x0, y1 - y0):
            print(f"{ed.name}: size {img.size} != {(x1 - x0, y1 - y0)}; resizing (check alignment)")
            img = img.resize((x1 - x0, y1 - y0), Image.LANCZOS)
        mask = Image.open(d / f"{t['name']}_mask.png").convert("L")
        hard = np.array(mask) > 0
        soft = np.array(mask.filter(ImageFilter.GaussianBlur(2.0)), dtype=np.float32) / 255.0
        alpha = Image.fromarray((np.minimum(soft, hard) * 255).astype(np.uint8))
        img.putalpha(255)
        base = out.crop((x0, y0, x1, y1))
        out.paste(Image.composite(img, base, alpha), (x0, y0))
        n += 1
    OUT.parent.mkdir(parents=True, exist_ok=True)
    out.convert("RGB").save(OUT)
    _, wire = build_masks(atlas.size)
    chk = out.copy()
    cd = ImageDraw.Draw(chk)
    for p in wire:
        cd.line(p + [p[0]], fill=(0, 255, 255, 255), width=1)
    chk.save(WORK / "check_wire.png")
    print(f"pasted {n} tiles -> {OUT}")


if __name__ == "__main__":
    {"cut": cut, "paste": paste}.get(sys.argv[1] if len(sys.argv) > 1 else "", lambda: print(__doc__))()
