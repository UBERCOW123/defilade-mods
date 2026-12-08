"""Future Infantry skin: cut the US atlas into AI-editable tiles and paste
the edits back.

    python -I tools/skin_tiles.py cut      # masks + tiles -> art/skin_work/
    python -I tools/skin_tiles.py paste    # *_edit.png -> mods/future_soldier/textures/
    python -I tools/skin_tiles.py guns     # rifle tile, mask, wireframe, side views
    python -I tools/skin_tiles.py paste_guns   # rifle[_M8|_M7|_MCX]_edit.png -> textures/future_rifle_*.png
    python -I tools/skin_tiles.py align RAW TILE [x0,y0,x1,y1 ...]
                                           # fit an AI output onto its tile -> TILE_edit.png
                                           # (boxes, in RAW pixels: watermarks to paint out)

align
    Image tools return the edit at their own size and aspect (1024x1024,
    1280x720, ...) and often shift it a little. This fits it back: edge
    maps of both images are matched over a range of x/y scales and offsets
    (normalised cross-correlation), and the best fit is cropped to the
    tile's exact size. Boxes given after TILE are inpainted first (text and
    watermarks); anything the edit does not cover keeps the tile's pixels.

guns
    The game draws every US rifle on two models that share one texture area:
    blue_ac_g0 (carbine: our M8 and MCX Rattler) and blue_ac_g3 (marksman:
    our M7, the carbine plus a scope). Writes art/skin_work/guns/rifle.png
    (the tile), rifle_mask.png, rifle_wire.png (the tile with every UV edge,
    to show an image model what is where) and view_<model>_stock.png (side
    views of each gun with the stock texture). Save edits as rifle_edit.png
    (every weapon) or rifle_M8_edit.png / rifle_M7_edit.png /
    rifle_MCX_edit.png (one weapon each: they share a model but can look
    different), then paste_guns: it writes the textures and a side view of
    each edited gun (view_<weapon>_edit.png). Needs the two rifle .glb in
    art/reference/meshes (copied from a probe gear dump, PgUp).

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

SHRINK_PX = 2      # keep edits this far inside the UV islands (6 erased small helmet and pouch islands)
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
    render_body(atlas, WORK / "view_body_stock.png")
    _, wire = build_masks(atlas.size)
    full = atlas.copy()
    fd = ImageDraw.Draw(full)
    for p in wire:
        fd.line(p + [p[0]], fill=(0, 255, 255, 255), width=1)
    for t in manifest["tiles"]:
        if t["area"] < 20000:
            continue   # scraps: not worth a sheet
        d = WORK / t["part"]
        full.crop(tuple(t["box"])).save(d / f"{t['name']}_wire.png")
        context_sheet(d / f"{t['name']}.png", d / f"{t['name']}_wire.png", WORK / "view_body_stock.png",
                      d / f"{t['name']}_context.png", "US soldier atlas: " + t["part"])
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
    render_body(out, WORK / "view_body_edit.png")
    print(f"pasted {n} tiles -> {OUT} (check view_body_edit.png)")


# ---------------------------------------------------------------- guns

RIFLE_ATLAS = ROOT / "art/reference/textures/blue_ac_atlas.png"
RIFLES = {"carbine": ROOT / "art/reference/meshes/blue_ac_g0.glb",   # M8, MCX Rattler
          "marksman": ROOT / "art/reference/meshes/blue_ac_g3.glb"}  # M7 (adds the scope)
GUN_DIR = WORK / "guns"
# weapon -> (game model it is drawn on, output file)
GUN_OUT = {"all": ("marksman", "future_rifle_atlas.png"), "M8": ("marksman", "future_rifle_M8.png"),   # every rifleman: scoped model (skin.model_swap "*")
           "MCX": ("carbine", "future_rifle_MCX.png"), "M7": ("marksman", "future_rifle_M7.png")}


def _mesh_tris(path):
    j, b = U.load_glb(path)
    for m in j["meshes"]:
        for p in m["primitives"]:
            pos = U.accessor(j, b, p["attributes"]["POSITION"])
            uv = U.accessor(j, b, p["attributes"]["TEXCOORD_0"])
            idx = U.accessor(j, b, p["indices"]).reshape(-1, 3)
            yield pos, uv, idx


def _uv_mask(paths, size):
    W, H = size
    m = Image.new("L", size, 0)
    d = ImageDraw.Draw(m)
    wire = []
    for path in paths:
        for pos, uv, idx in _mesh_tris(path):
            px = np.stack([uv[:, 0] * W, uv[:, 1] * H], axis=1)
            for t in idx:
                poly = [tuple(px[k]) for k in t]
                d.polygon(poly, fill=255)
                # parts like the scope and grip sample thin palette strips (no
                # UV area): the edges keep them in the mask
                d.line(poly + [poly[0]], fill=255, width=3)
                wire.append(poly)
    return np.array(m) > 0, wire


def render_side(path, tex, out_png, width=1600):
    """Side view of a gun with a texture (flat colour per triangle, simple
    light), both sides stacked: to see what a texture edit does to the gun."""
    T = np.array(tex.convert("RGB"), dtype=np.float32)
    TH, TW = T.shape[:2]
    tris = []
    for pos, uv, idx in _mesh_tris(path):
        for t in idx:
            p = pos[t]
            n = np.cross(p[1] - p[0], p[2] - p[0])
            ln = np.linalg.norm(n)
            if ln < 1e-12:
                continue
            n /= ln
            u = uv[t].mean(axis=0)
            # mean colour over the triangle's UV area (3 corners + centre)
            pts = list(uv[t]) + [u]
            col = np.mean([T[min(TH - 1, max(0, int(q[1] * TH))), min(TW - 1, max(0, int(q[0] * TW)))] for q in pts], axis=0)
            tris.append((p, n, col))
    allp = np.concatenate([t[0] for t in tris])
    z0, z1 = allp[:, 2].min(), allp[:, 2].max()
    y0, y1 = allp[:, 1].min(), allp[:, 1].max()
    sc = (width - 40) / (z1 - z0)
    h = int((y1 - y0) * sc) + 40
    sheet = Image.new("RGB", (width, h * 2 + 10), (40, 40, 44))
    light = np.array([0.3, 0.8, 0.5])
    for k, side in enumerate((1.0, -1.0)):
        img = Image.new("RGB", (width, h), (58, 60, 66))
        d = ImageDraw.Draw(img)
        order = sorted(tris, key=lambda t: side * t[0][:, 0].mean())   # far first
        for p, n, col in order:
            if side * n[0] < -0.05:
                continue   # facing away
            shade = 0.55 + 0.45 * max(0.0, float(np.dot(n * np.array([side, 1, 1]), light)))
            c = tuple(int(min(255, v * shade)) for v in col)
            zz = p[:, 2] if side > 0 else (z1 + z0) - p[:, 2]
            poly = [(20 + (zz[i] - z0) * sc, 20 + (y1 - p[i, 1]) * sc) for i in range(3)]
            d.polygon(poly, fill=c)
        sheet.paste(img, (0, k * (h + 10)))
    sheet.save(out_png)


def render_body(tex, out_png, look="mc_3_Body_002", height=1400):
    """Front and back view of a US body (T-pose) with a texture, plus the
    separate helmet for the looks that have one: to see a skin edit."""
    T = np.array(tex.convert("RGB"), dtype=np.float32)
    TH, TW = T.shape[:2]
    tris = []
    parts = [MESHES / f"{look}.glb"]
    for extra in sorted(glob(str(MESHES / (look + " (helmet).glb")))):
        parts.append(Path(extra))
    for path in parts:
        for pos, uv, idx in _mesh_tris(path):
            if "(helmet)" in path.name:
                pos = pos + np.array([0.0, 1.70, 0.02])   # helmet model sits at the head
            for t in idx:
                p = pos[t]
                n = np.cross(p[1] - p[0], p[2] - p[0])
                ln = np.linalg.norm(n)
                if ln < 1e-12:
                    continue
                pts = list(uv[t]) + [uv[t].mean(axis=0)]
                col = np.mean([T[min(TH - 1, max(0, int(q[1] * TH))), min(TW - 1, max(0, int(q[0] * TW)))] for q in pts], axis=0)
                tris.append((p, n / ln, col))
    allp = np.concatenate([t[0] for t in tris])
    x0, x1 = allp[:, 0].min(), allp[:, 0].max()
    y0, y1 = allp[:, 1].min(), allp[:, 1].max()
    sc = (height - 40) / (y1 - y0)
    w = int((x1 - x0) * sc) + 40
    sheet = Image.new("RGB", (w * 2 + 10, height), (40, 40, 44))
    light = np.array([0.3, 0.6, 0.75])
    for k, side in enumerate((1.0, -1.0)):   # front (+z), back
        img = Image.new("RGB", (w, height), (58, 60, 66))
        d = ImageDraw.Draw(img)
        for p, n, col in sorted(tris, key=lambda t: side * t[0][:, 2].mean()):
            if side * n[2] < -0.05:
                continue
            shade = 0.55 + 0.45 * max(0.0, float(np.dot(n * np.array([side, 1, side]), light)))
            c = tuple(int(min(255, v * shade)) for v in col)
            xx = p[:, 0] if side > 0 else -p[:, 0]
            d.polygon([(20 + (xx[i] - x0) * sc, 20 + (y1 - p[i, 1]) * sc) for i in range(3)], fill=c)
        sheet.paste(img, (k * (w + 10), 0))
    sheet.save(out_png)


def context_sheet(tile_png, wire_png, view_png, out_png, title):
    """One image for an image model: the tile to edit, the same tile with
    its UV edges, and the 3D view of what it paints."""
    tile = Image.open(tile_png).convert("RGB")
    wire = Image.open(wire_png).convert("RGB")
    view = Image.open(view_png).convert("RGB")
    h = 900
    ims = [im.resize((int(im.width * h / im.height), h)) for im in (tile, wire, view)]
    sheet = Image.new("RGB", (sum(i.width for i in ims) + 40, h + 50), (30, 30, 34))
    d = ImageDraw.Draw(sheet)
    x = 10
    for im, lab in zip(ims, ("TEXTURE TILE (edit this)", "UV LAYOUT (cyan = edges)", "3D VIEW (what it paints)")):
        sheet.paste(im, (x, 40))
        d.text((x, 12), lab, fill=(230, 230, 230))
        x += im.width + 10
    d.text((x - 380, 12), title, fill=(255, 200, 120))
    sheet.save(out_png)


def guns():
    atlas = Image.open(RIFLE_ATLAS).convert("RGBA")
    a, wire = _uv_mask(RIFLES.values(), atlas.size)
    ys, xs = np.nonzero(a)
    x0, y0 = max(0, xs.min() - PAD_PX), max(0, ys.min() - PAD_PX)
    x1, y1 = min(atlas.size[0], xs.max() + PAD_PX), min(atlas.size[1], ys.max() + PAD_PX)
    GUN_DIR.mkdir(parents=True, exist_ok=True)
    crop = atlas.crop((x0, y0, x1, y1))
    crop.save(GUN_DIR / "rifle.png")
    shrunk = a   # gun islands are tiny and some are palette strips: no shrink
    Image.fromarray((shrunk[y0:y1, x0:x1] * 255).astype(np.uint8)).save(GUN_DIR / "rifle_mask.png")
    w = crop.copy()
    wd = ImageDraw.Draw(w)
    for p in wire:
        wd.line([(x - x0, y - y0) for x, y in p] + [(p[0][0] - x0, p[0][1] - y0)], fill=(0, 255, 255, 255), width=1)
    w.save(GUN_DIR / "rifle_wire.png")
    for name, path in RIFLES.items():
        render_side(path, atlas, GUN_DIR / f"view_{name}_stock.png")
    (GUN_DIR / "manifest.json").write_text(json.dumps({"box": [int(x0), int(y0), int(x1), int(y1)], "out": GUN_OUT}, indent=1))
    # M8 (with its optic, on the scoped model) is the one to paint: the same
    # tile under M8 names, a context sheet with the 3D view, and a plain one
    # (tile + UV layout only) for image tools that refuse a picture of a gun
    for f in ("rifle.png", "rifle_mask.png", "rifle_wire.png"):
        Image.open(GUN_DIR / f).save(GUN_DIR / f.replace("rifle", "rifle_M8"))
    context_sheet(GUN_DIR / "rifle_M8.png", GUN_DIR / "rifle_M8_wire.png", GUN_DIR / "view_marksman_stock.png",
                  GUN_DIR / "rifle_M8_context.png", "equipment prop texture atlas")
    tile = Image.open(GUN_DIR / "rifle_M8.png").convert("RGB")
    wire_i = Image.open(GUN_DIR / "rifle_M8_wire.png").convert("RGB")
    plain = Image.new("RGB", (tile.width * 2 + 30, tile.height + 50), (30, 30, 34))
    plain.paste(tile, (10, 40))
    plain.paste(wire_i, (tile.width + 20, 40))
    pd = ImageDraw.Draw(plain)
    pd.text((10, 12), "TEXTURE TILE (edit this)", fill=(230, 230, 230))
    pd.text((tile.width + 20, 12), "UV LAYOUT (cyan = edges of each painted part)", fill=(230, 230, 230))
    plain.save(GUN_DIR / "rifle_M8_context_plain.png")
    print("wrote", GUN_DIR)


def paste_guns():
    man = json.loads((GUN_DIR / "manifest.json").read_text())
    x0, y0, x1, y1 = man["box"]
    atlas = Image.open(RIFLE_ATLAS).convert("RGBA")
    mask = Image.open(GUN_DIR / "rifle_mask.png").convert("L")
    hard = np.array(mask) > 0
    soft = np.array(mask.filter(ImageFilter.GaussianBlur(1.5)), dtype=np.float32) / 255.0
    alpha = Image.fromarray((np.minimum(soft, hard) * 255).astype(np.uint8))
    n = 0
    for weapon, (model, fname) in man["out"].items():
        ed = GUN_DIR / ("rifle_edit.png" if weapon == "all" else f"rifle_{weapon}_edit.png")
        if not ed.exists():
            continue
        img = Image.open(ed).convert("RGBA")
        if img.size != (x1 - x0, y1 - y0):
            print(f"{ed.name}: size {img.size} != {(x1 - x0, y1 - y0)}; resizing (check alignment)")
            img = img.resize((x1 - x0, y1 - y0), Image.LANCZOS)
        img.putalpha(255)
        out = atlas.copy()
        out.paste(Image.composite(img, out.crop((x0, y0, x1, y1)), alpha), (x0, y0))
        dst = OUT.parent / fname
        dst.parent.mkdir(parents=True, exist_ok=True)
        out.convert("RGB").save(dst)
        render_side(RIFLES[model], out, GUN_DIR / f"view_{weapon}_edit.png")
        print(f"{ed.name} -> {dst.name} (check {GUN_DIR.name}/view_{weapon}_edit.png)")
        n += 1
    if n == 0:
        print("no rifle_*_edit.png in", GUN_DIR)


def _edges(a):
    import cv2
    g = cv2.cvtColor(a, cv2.COLOR_RGB2GRAY).astype(np.float32)
    e = cv2.magnitude(cv2.Sobel(g, cv2.CV_32F, 1, 0), cv2.Sobel(g, cv2.CV_32F, 0, 1))
    return cv2.GaussianBlur(e, (0, 0), 2.0)


def align():
    import cv2
    raw_p, tile_p = Path(sys.argv[2]), Path(sys.argv[3])
    raw = np.array(Image.open(raw_p).convert("RGB"))
    tile = np.array(Image.open(tile_p).convert("RGB"))
    for b in sys.argv[4:]:
        x0, y0, x1, y1 = (int(v) for v in b.split(","))
        m = np.zeros(raw.shape[:2], np.uint8)
        m[y0:y1, x0:x1] = 255
        raw = cv2.inpaint(raw, m, 9, cv2.INPAINT_TELEA)
    th, tw = tile.shape[:2]
    pad = max(th, tw) // 12
    te = _edges(tile)

    def fit(sx, sy, k):
        # score of RAW scaled so the tile maps to (sx, sy) of its size; k = work scale
        r = cv2.resize(raw, (round(tw * sx * k), round(th * sy * k)), interpolation=cv2.INTER_AREA)
        r = cv2.copyMakeBorder(r, round(pad * k), round(pad * k), round(pad * k), round(pad * k), cv2.BORDER_REPLICATE)
        t = cv2.resize(te, (round(tw * k), round(th * k)), interpolation=cv2.INTER_AREA)
        res = cv2.matchTemplate(_edges(r), t, cv2.TM_CCOEFF_NORMED)
        _, v, _, loc = cv2.minMaxLoc(res)
        return v, loc, r

    best = (-1, 1, 1)
    for sx in np.arange(0.88, 1.18, 0.02):
        for sy in np.arange(0.88, 1.18, 0.02):
            v = fit(sx, sy, 0.35)[0]
            if v > best[0]:
                best = (v, sx, sy)
    _, bx, by = best
    for sx in np.arange(bx - 0.02, bx + 0.021, 0.005):
        for sy in np.arange(by - 0.02, by + 0.021, 0.005):
            v = fit(sx, sy, 0.6)[0]
            if v > best[0]:
                best = (v, sx, sy)
    _, bx, by = best
    v, (lx, ly), r = fit(bx, by, 1.0)
    out = r[ly:ly + th, lx:lx + tw]
    plain = float(cv2.matchTemplate(_edges(cv2.resize(raw, (tw, th))), te, cv2.TM_CCOEFF_NORMED)[0, 0])
    dst = tile_p.with_name(tile_p.stem + "_edit.png")
    Image.fromarray(out).save(dst)
    print(f"{raw_p.name} -> {dst.name}: scale {bx:.3f} x {by:.3f}, offset {lx - pad},{ly - pad}; "
          f"edge match {v:.2f} (plain resize {plain:.2f})")


if __name__ == "__main__":
    {"cut": cut, "paste": paste, "guns": guns, "paste_guns": paste_guns, "align": align}.get(sys.argv[1] if len(sys.argv) > 1 else "", lambda: print(__doc__))()
