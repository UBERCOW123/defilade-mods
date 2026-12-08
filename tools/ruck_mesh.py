"""The squad's rucksack: an image-to-3D GLB -> a game-ready mesh on the back.

    python -I tools/ruck_mesh.py
        -> mods/future_soldier/models/ruck.json     (skin.props.ruck.model)
        -> art/skin_work/guns/ruck_fit.png           (mesh laid over its photo)
        -> art/skin_work/guns/ruck_check.png         (views on a body outline)

Input (art/reference, reference only, never committed): ruck.glb, an
image-to-3D mesh of ruck.jpeg (positions only, one piece; outer face +z,
harness side -z, up +y), and that photo, a three-quarter front view.

    1. register the mesh on the photo: yaw (the photo's three-quarter turn),
       scale and shift by two-way chamfer distance (as tools/gun_mesh.py)
    2. cut the harness: shoulder straps and hip belt (everything behind the
       back panel). The pack hangs rigid on the chest bone, and loose straps
       would cut through his arms and hips as he moves
    3. into the body model's T-pose coordinates (metres, +y up, +z forward):
       turned 180 degrees so the back panel faces his back, panel at
       BACK_Z, bottom at BOTTOM_Y, HEIGHT tall
    4. vertex clustering down to about TRIS triangles, smooth normals
    5. colour per vertex from the photo: k-means paints, each vertex takes
       the paint at its pixel in the registered view, majority-smoothed over
       mesh neighbours (keeps the camouflage blotches, drops the noise); the
       paints, darkest to lightest, become MultiCam's colours to match the kit
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.optimize import minimize

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gun_mesh import decimate, load_glb, normals, smooth_votes  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
GLB = ROOT / "art/reference/ruck.glb"
PHOTO = ROOT / "art/reference/ruck.jpeg"
OUT = ROOT / "mods/future_soldier/models/ruck.json"
WORK = ROOT / "art/skin_work/guns"

HEIGHT = 0.62      # metres, bottom to top of the lid
BOTTOM_Y = 1.01    # body model: just above the belt
BACK_Z = -0.12     # where the back panel's face sits: 2 cm INTO the carrier (back face z -0.14),
                   # so the pack's curved panel stays against him when he bends and twists
PANEL_PCT = 85     # the panel's face = this percentile of z over its middle (not its most
                   # forward bulge, which left the rest of the panel standing off his back)

# MultiCam, darkest to lightest: the photo's camouflage blotches keep their
# shapes, each paint (sorted by brightness) takes one of these colours
MULTICAM = [(0.25, 0.20, 0.15), (0.38, 0.30, 0.22), (0.43, 0.42, 0.29),
            (0.56, 0.49, 0.37), (0.66, 0.59, 0.46), (0.76, 0.70, 0.57)]
CUT_Z = -0.33      # mesh units: harness side of the back panel
TRIS = 6000
PAINTS = 6


def photo_mask():
    rgb = np.asarray(Image.open(PHOTO).convert("RGB")).astype(np.float64) / 255.0
    mask = (rgb.min(2) < 0.9) | ((rgb.max(2) - rgb.min(2)) > 0.08)
    mask = ndimage.binary_fill_holes(ndimage.binary_opening(mask, iterations=2))
    return rgb, mask


def view(V, p):
    s, tx, ty, yaw = p
    c, sn = np.cos(yaw), np.sin(yaw)
    x = V[:, 0] * c + V[:, 2] * sn
    return np.c_[tx + x * s, ty - V[:, 1] * s]


def register(V, F, mask):
    ds = 4
    m = mask[::ds, ::ds]
    H, W = m.shape
    out_d = ndimage.distance_transform_edt(~m)
    ys, xs = np.nonzero(m)
    pick = np.random.default_rng(1).choice(len(xs), min(6000, len(xs)), replace=False)
    mp = np.c_[xs[pick], ys[pick]]
    P = np.vstack([V, V[F].mean(1)])

    def cost(p):
        q = view(P, p)
        qi = np.clip(q.round().astype(int), [0, 0], [W - 1, H - 1])
        g = np.zeros((H, W), bool)
        g[qi[:, 1], qi[:, 0]] = True
        return out_d[qi[:, 1], qi[:, 0]].mean() + ndimage.distance_transform_edt(~g)[mp[:, 1], mp[:, 0]].mean()

    s0 = (ys.max() - ys.min()) / (V[:, 1].max() - V[:, 1].min())
    best = None
    for yaw in np.radians([-40, -25, -10, 10, 25, 40]):
        p = np.array([s0, (xs.min() + xs.max()) / 2, ys.min() + V[:, 1].max() * s0, yaw])
        r = minimize(cost, p, method="Nelder-Mead", options={"xatol": 0.05, "fatol": 0.005, "maxiter": 500})
        if best is None or r.fun < best.fun:
            best = r
    s, tx, ty, yaw = best.x
    print(f"registered: yaw {np.degrees(yaw):.1f} deg, cost {best.fun:.2f}")
    return np.array([s * ds, tx * ds, ty * ds, yaw])


def cut_harness(V, F):
    keep = (V[F][:, :, 2] > CUT_Z).all(1)
    F = F[keep]
    used = np.unique(F)
    remap = -np.ones(len(V), np.int64)
    remap[used] = np.arange(len(used))
    print(f"harness cut: {len(used)} of {len(V)} vertices kept")
    return V[used], remap[F]


def to_body(V):
    k = HEIGHT / (V[:, 1].max() - V[:, 1].min())
    W = np.c_[-V[:, 0], V[:, 1], -V[:, 2]] * k   # 180 degrees about y: back panel forward (proper rotation)
    W[:, 0] -= (W[:, 0].max() + W[:, 0].min()) / 2
    W[:, 1] += BOTTOM_Y - W[:, 1].min()
    mid = (np.abs(W[:, 0]) < 0.1) & (W[:, 1] > BOTTOM_Y + 0.15) & (W[:, 1] < BOTTOM_Y + HEIGHT - 0.12)
    W[:, 2] += BACK_Z - np.percentile(W[mid, 2], PANEL_PCT)
    print(f"body: x {W[:, 0].min():.3f}..{W[:, 0].max():.3f}, y {W[:, 1].min():.3f}..{W[:, 1].max():.3f}, "
          f"z {W[:, 2].min():.3f}..{W[:, 2].max():.3f}")
    return W


def paints(rgb, mask):
    train = ndimage.binary_erosion(mask, iterations=4) & (rgb.min(2) < 0.86)
    px = rgb[train]
    px = px[np.random.default_rng(2).choice(len(px), min(40000, len(px)), replace=False)]
    lum = px.mean(1)
    cen = np.array([px[np.argsort(lum)[int(q * (len(px) - 1))]] for q in np.linspace(0.05, 0.95, PAINTS)])
    for _ in range(30):
        lab = np.argmin(((px[:, None] - cen[None]) ** 2).sum(2), 1)
        cen = np.array([px[lab == i].mean(0) if (lab == i).any() else cen[i] for i in range(PAINTS)])
    full = np.full(mask.shape, -1, np.int16)
    ys, xs = np.nonzero(mask & (rgb.min(2) < 0.86))
    full[ys, xs] = np.argmin(((rgb[ys, xs][:, None] - cen[None]) ** 2).sum(2), 1)
    _, (iy, ix) = ndimage.distance_transform_edt(full < 0, return_indices=True)
    return full[iy, ix], cen


def main():
    V, F = load_glb(GLB)
    rgb, mask = photo_mask()
    reg = register(V, F, mask)
    WORK.mkdir(parents=True, exist_ok=True)
    im = Image.fromarray((rgb * 255).astype(np.uint8))
    d = ImageDraw.Draw(im, "RGBA")
    q = view(V, reg)
    for t in F[::4]:
        d.polygon([tuple(q[i]) for i in t], outline=(0, 120, 255, 70))
    im.save(WORK / "ruck_fit.png")

    V, F = cut_harness(V, F)
    Vm = V.copy()
    G = to_body(V)
    G, F2, inv, remap = decimate(G, F, TRIS)
    lab, cen = paints(rgb, mask)
    q = view(Vm, reg)
    H, W = lab.shape
    votes = np.zeros((len(G), PAINTS))
    ok = remap[inv] >= 0
    for dx in (-3, 0, 3):
        for dy in (-3, 0, 3):
            qi = np.clip((q + [dx, dy]).round().astype(int), [0, 0], [W - 1, H - 1])
            np.add.at(votes, (remap[inv][ok], lab[qi[ok, 1], qi[ok, 0]]), 1.0)
    order = np.argsort(cen.mean(1))
    mc = np.zeros_like(cen)
    for rank, i in enumerate(order):
        mc[i] = MULTICAM[int(round(rank * (len(MULTICAM) - 1) / max(1, PAINTS - 1)))]
    C = mc[smooth_votes(votes, F2, rounds=1)]
    N = normals(G, F2)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({
        "_note": "Rucksack (tools/ruck_mesh.py from an image-to-3D mesh of its photo). Body model T-pose coordinates: "
                 "metres, +y up, +z forward, back panel against the carrier's back. glTF winding (counter-clockwise). "
                 "col = sRGB 0-1 per vertex.",
        "pos": np.round(G, 4).ravel().tolist(),
        "nrm": np.round(N, 3).ravel().tolist(),
        "col": np.round(C, 3).ravel().tolist(),
        "idx": F2.ravel().tolist(),
        "back_z": round(float(G[:, 2].min()), 4),
    }, separators=(",", ":")))
    print(f"wrote {OUT.relative_to(ROOT)} ({OUT.stat().st_size // 1024} KB), paints {np.round(cen, 2).tolist()}")

    # check: side and back views on a rough body outline
    img = Image.new("RGB", (900, 450), (200, 222, 238))
    dr = ImageDraw.Draw(img)
    light = np.array([0.4, 0.7, -0.6])
    light /= np.linalg.norm(light)
    sc = 220
    for (ox, a, sgn, title) in [(0, 2, 1, "side (+x)"), (450, 0, -1, "back (from -z)")]:
        cx, cy = ox + 225, 430
        # body: chest box and head circle
        if a == 2:
            dr.rectangle([cx - 0.14 * sc, cy - 1.45 * sc, cx + 0.12 * sc, cy - 0.95 * sc], outline=(90, 90, 90))
        else:
            dr.rectangle([cx - 0.2 * sc, cy - 1.45 * sc, cx + 0.2 * sc, cy - 0.95 * sc], outline=(90, 90, 90))
        dr.ellipse([cx - 0.1 * sc, cy - 1.75 * sc, cx + 0.1 * sc, cy - 1.52 * sc], outline=(90, 90, 90))
        t = G[F2]
        dep = 0 if a == 2 else 2
        order = np.argsort((t[:, :, dep].mean(1)) * (1 if a == 2 else -1))
        sh = 0.4 + 0.6 * np.clip(np.abs(N[F2].mean(1) @ light), 0, 1)
        fc = C[F2].mean(1)
        for i in order:
            pts = [(cx + p[a] * sc * sgn, cy - p[1] * sc) for p in t[i]]
            dr.polygon(pts, fill=tuple(int(255 * min(1, c * sh[i] * 1.3)) for c in fc[i]))
        dr.text((ox + 8, 8), title, fill=(0, 0, 0))
    img.save(WORK / "ruck_check.png")


if __name__ == "__main__":
    main()
