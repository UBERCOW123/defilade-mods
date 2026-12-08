"""Future Infantry "Scripted" skin: the whole skin made by script, no image AI.

    python -I tools/skin_auto.py          # -> mods/future_soldier/textures/scripted/

Look (from the reference photos: IVAS-style helmet, OCP plate carrier, M7):
    helmet   MultiCam cover over the shell, coyote rails and hardware, black
             fittings kept black, the grey goggle lenses smoked dark
    carrier  the green-grey plate carrier, pouches and belt become MultiCam
             with their stitching, MOLLE and folds kept (the stock texture's
             light and shade is laid over the new colours)
    uniform  unchanged (it is already OCP)
    rifle    every part by where it sits on the scoped rifle model: coyote
             receiver, handguard, stock and magazines, dark coyote grip, black
             barrel, a coyote optic with black ends
The game-side extras (helmet sensor bar, visor, suppressor) are 3D props
built by lib/skin.gd; they need no texture.

How parts are found
    body   every UV island inside the helmet / torso masks of skin_tiles.py
           is sorted by its stock colour: green-grey (gear), tan camo,
           neutral black, skin, light grey (lenses)
    rifle  every triangle of blue_ac_g3 by its 3D position (metres, +z to
           the muzzle, +y up)
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).parent))
import skin_tiles as T  # noqa: E402

OUT = T.ROOT / "mods/future_soldier/textures/scripted"
VIEW = T.WORK / "scripted"

# OCP / MultiCam, a little lighter than cloth (the game's light darkens all)
MC_BASE = (160, 148, 110)
MC_LAYERS = [   # colour, blob size (sx, sy px), share of the area, seed
    ((118, 116, 74), (26, 44), 0.34, 1),    # green
    ((96, 92, 60), (18, 30), 0.20, 2),      # olive
    ((112, 84, 56), (14, 26), 0.20, 3),     # brown
    ((200, 188, 152), (6, 10), 0.08, 4),    # light flecks
    ((62, 48, 36), (5, 11), 0.07, 5),       # dark brown flecks
]
COYOTE = (140, 118, 86)
COYOTE_DARK = (96, 80, 60)
SMOKE = (26, 28, 32)


def _rgb(c):
    return np.array(c, dtype=np.float32) / 255.0


def multicam(h, w, scale=1.0):
    out = np.ones((h, w, 3), np.float32) * _rgb(MC_BASE)
    for col, (sx, sy), share, seed in MC_LAYERS:
        rng = np.random.default_rng(seed)
        n = ndimage.gaussian_filter(rng.standard_normal((h, w)).astype(np.float32), (sy * scale, sx * scale))
        # a second, finer noise breaks the blobs into MultiCam's ragged shapes
        n2 = ndimage.gaussian_filter(rng.standard_normal((h, w)).astype(np.float32), (sy * scale / 3, sx * scale / 3))
        n = n / (n.std() + 1e-6) + 0.35 * n2 / (n2.std() + 1e-6)
        m = n > np.quantile(n, 1.0 - share)
        out[m] = _rgb(col)
    return out


def detail(L, sigma):
    """The stock texture's own light and shade, about 1.0 on average: seams,
    stitching, folds and MOLLE survive a recolour."""
    base = ndimage.gaussian_filter(L, sigma) + 1e-3
    return np.clip(L / base, 0.55, 1.5)


def lum(A):
    return A[..., 0] * 0.3 + A[..., 1] * 0.59 + A[..., 2] * 0.11


# ---------------------------------------------------------------- body

def classify_islands(A, mask):
    """label image of the mask's islands -> class per island"""
    lab, n = ndimage.label(mask)
    idx = np.arange(1, n + 1)
    mean = np.stack([ndimage.mean(A[..., c], lab, idx) for c in range(3)], 1)
    cls = np.empty(n + 1, dtype=object)
    cls[0] = None
    for i, (r, g, b) in enumerate(mean, start=1):
        rg, gb, L = r - g, g - b, 0.3 * r + 0.59 * g + 0.11 * b
        if L < 0.17 and abs(gb) < 0.02:
            cls[i] = "black"
        elif rg > 0.09 and gb < 0.07:
            cls[i] = "skin"
        elif abs(rg) < 0.03 and gb < 0.03 and L > 0.45:
            cls[i] = "lens"
        elif rg < 0.015:
            cls[i] = "gear"
        else:
            cls[i] = "camo"
    return lab, cls


def body():
    atlas = Image.open(T.ATLAS).convert("RGB")
    A = np.asarray(atlas).astype(np.float32) / 255.0
    H, W = A.shape[:2]
    masks, _ = T.build_masks(atlas.size)
    L = lum(A)
    D = detail(L, 6)
    cam = multicam(H, W)
    out = A.copy()
    counts = {}
    for part in ("torso", "helmet"):
        m = np.asarray(masks[part]) > 0
        lab, cls = classify_islands(A, m)
        cmap = np.array([c or "" for c in cls])
        C = cmap[lab]
        for k in set(cmap):
            counts[(part, k)] = int((C == k).sum())
        if part == "torso":
            sel = C == "gear"   # plate carrier, pouches, belt
            out[sel] = cam[sel] * D[sel, None] * 0.92
        else:
            sel = C == "camo"   # the helmet cover
            out[sel] = cam[sel] * D[sel, None]
            sel = C == "gear"   # rails, mounts, straps
            out[sel] = _rgb(COYOTE) * D[sel, None]
            sel = C == "lens"   # goggle lenses: smoked
            out[sel] = _rgb(SMOKE) * np.clip(D[sel, None], 0.8, 1.4)
    for k, v in sorted(counts.items()):
        if k[1]:
            print(f"  {k[0]:6s} {k[1]:5s} {v:8d} px")
    img = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))
    OUT.mkdir(parents=True, exist_ok=True)
    img.save(OUT / "future_soldier_atlas.png")
    VIEW.mkdir(parents=True, exist_ok=True)
    T.render_body(img, VIEW / "view_body.png")
    T.render_body(img, VIEW / "view_body_look5.png", look="mc_5_Body_004")
    print("body ->", OUT / "future_soldier_atlas.png")


# ---------------------------------------------------------------- rifle

def rifle_part(c, n):
    x, y, z = c
    if z > 0.425:
        return "barrel"
    if y > 0.133 and -0.12 < z < 0.36:
        # the optic; its end faces (normal along the bore) are the lenses
        return "lens" if abs(n[2]) > 0.8 else "optic"
    if z < -0.12:
        return "stock"
    if y < 0.0 and z < 0.0:
        return "grip"
    if y < 0.02:
        return "mag"
    return "body"


RIFLE_COL = {"body": (156, 132, 97), "stock": (150, 126, 92), "mag": (140, 122, 92),
             "grip": COYOTE_DARK, "barrel": (34, 34, 34), "optic": (138, 118, 90), "lens": SMOKE}
RIFLE_ORDER = ["body", "stock", "mag", "grip", "optic", "barrel", "lens"]   # later wins on shared texels


def rifle():
    atlas = Image.open(T.RIFLE_ATLAS).convert("RGB")
    A = np.asarray(atlas).astype(np.float32) / 255.0
    W, H = atlas.size
    layers = {p: Image.new("L", (W, H), 0) for p in RIFLE_ORDER}
    draw = {p: ImageDraw.Draw(im) for p, im in layers.items()}
    tally = {}
    for pos, uv, idx in T._mesh_tris(T.RIFLES["marksman"]):
        px = np.stack([uv[:, 0] * W, uv[:, 1] * H], axis=1)
        for t in idx:
            p = pos[t]
            nrm = np.cross(p[1] - p[0], p[2] - p[0])
            ln = np.linalg.norm(nrm)
            nrm = nrm / ln if ln > 1e-12 else np.zeros(3)
            part = rifle_part(p.mean(axis=0), nrm)
            tally[part] = tally.get(part, 0) + 1
            poly = [tuple(px[k]) for k in t]
            draw[part].polygon(poly, fill=255)
            draw[part].line(poly + [poly[0]], fill=255, width=3)   # palette strips
    D = detail(lum(A), 3)
    out = A.copy()
    for part in RIFLE_ORDER:
        sel = np.asarray(layers[part]) > 0
        out[sel] = _rgb(RIFLE_COL[part]) * D[sel, None]
    # the optic, red dot, laser box and foregrip have no UV layout of their
    # own: every vertex sits at UV (0, 1), one corner texel, which the
    # texture repeat blends with the other three corners. Paint all four
    # corners (a block, so mipmaps keep the colour at a distance).
    k = 16
    for ys in (slice(0, k), slice(H - k, H)):
        for xs in (slice(0, k), slice(W - k, W)):
            out[ys, xs] = _rgb(RIFLE_COL["optic"])
    print("  rifle triangles:", tally)
    img = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))
    OUT.mkdir(parents=True, exist_ok=True)
    img.save(OUT / "future_rifle_atlas.png")
    T.render_side(T.RIFLES["marksman"], img, VIEW / "view_rifle.png")
    print("rifle ->", OUT / "future_rifle_atlas.png")


if __name__ == "__main__":
    body()
    rifle()
