"""Our squad's guns: image-to-3D GLBs of the real weapons -> game-ready meshes.

    python -I tools/gun_mesh.py [m8 m7 m250]      (default: all three)
        -> mods/future_soldier/models/<gun>.json    (what lib/skin.gd loads)
        -> art/skin_work/guns/<gun>_check.png        (views to check the result)
        -> art/skin_work/guns/<gun>_fit.png          (mesh laid over its photo)

Inputs (art/reference/guns, reference only, never committed): <gun>.glb, an
image-to-3D mesh made from the side-view photo next to it (positions only,
one piece, muzzle +x, up +y), and that photo.

    1. register the mesh on its photo: scale, shift and a small rotation that
       lay the mesh's side view on the photo's silhouette (two-way chamfer
       distance, Nelder-Mead), so every photo pixel has a place on the mesh
    2. clean: triangles inside a gun's CUT polygons (photo pixels: slings,
       a deployed bipod) and long sliver triangles go, then every piece
       smaller than KEEP_FRAC of the biggest
    3. into the game frame it hangs in, by the photo's own landmarks: the
       bore line (two photo points) levelled onto the frame's bore height,
       the pistol grip (one photo point) onto the frame's grip, scaled so
       butt to muzzle is LENGTH metres. Frames: "rifle" = blue_ac_g0/g3
       (metres, +z to the muzzle, grip z -0.075, bore y 0.0625); "pkm" =
       the gunner's PKM node (grip z 0, bore y 0.065, divided by its 0.8945
       scale so the result is LENGTH metres in the world)
    4. ADD: parts the mesh lacks, built from boxes and cylinders in the same
       frame (M8: holographic sight and flip-to-side magnifier; M7: the
       suppressor the mesh lost)
    5. vertex clustering down to about TRIS triangles, smooth normals
    6. colour per vertex from the photo: the photo's gun pixels are reduced
       to a few paints (k-means) and each is snapped by brightness to one of
       the squad's paints (black, dark coyote, coyote); each vertex takes the
       paint at its
       side-view pixel (majority over a small window), then a majority pass
       over mesh neighbours removes speckle
"""
import json
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.optimize import minimize
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

ROOT = Path(__file__).resolve().parent.parent
REF = ROOT / "art/reference/guns"
OUT = ROOT / "mods/future_soldier/models"
WORK = ROOT / "art/skin_work/guns"

FRAMES = {
    "rifle": {"grip_z": -0.075, "bore_y": 0.0625, "unit": 1.0},
    "pkm": {"grip_z": 0.0, "bore_y": 0.065, "unit": 0.8945},
}

# Paints a gun's photo is reduced to: k-means centres, then each snapped to
# the nearest of these names for the check image. Colours are sRGB 0-1.
COYOTE = (0.60, 0.49, 0.35)
COYOTE_DARK = (0.42, 0.33, 0.23)
BLACK = (0.09, 0.09, 0.10)
STEEL = (0.30, 0.30, 0.31)
LENS = (0.10, 0.16, 0.20)
GLASS_RED = (0.55, 0.12, 0.10)

GUNS = {
    "m8": {
        "photo": "M8.jpg", "glb": "m8.glb", "frame": "rifle",
        "length": 0.88,                       # butt to suppressor tip
        "bore": [(700, 108), (1140, 110)],    # two photo points on the bore line
        "ends": (35, 1168),                   # photo x of the butt and the muzzle (LENGTH apart)
        "grip": (395, 221),                   # photo point: hand on the pistol grip
        "cut": [],
        "paints": 4, "tris": 6500,
        "add": "holo_magnifier",
    },
    "m7": {
        "photo": "M7_Rifle.png", "glb": "m7.glb", "frame": "rifle",
        "length": 0.97,
        "bore": [(1060, 197), (1250, 197)],
        "ends": (28, 1262),
        "grip": (390, 315),
        "cut": [   # the sling: hanging loop, front strap and buckle, rear loop at the butt
            [(0, 400), (1280, 400), (1280, 492), (0, 492)],
            [(860, 232), (980, 232), (980, 410), (860, 410)],
            [(20, 300), (95, 300), (95, 420), (20, 420)],
            [(700, 118), (860, 118), (860, 150), (700, 150)],   # the optic's cable
        ],
        "paints": 5, "tris": 7500,
        "add": "suppressor_if_missing",
    },
    "m250": {
        "photo": "m250.jpeg", "glb": "m250.glb", "frame": "pkm",
        "length": 1.22,
        "bore": [(300, 362), (870, 313)],
        "ends": (55, 942),
        "grip": (228, 440),
        "cut": [   # the sling, the deployed bipod legs, the sling's front strap
            [(40, 462), (200, 462), (200, 600), (40, 600)],
            [(190, 520), (378, 520), (378, 600), (190, 600)],
            [(378, 556), (700, 556), (700, 600), (378, 600)],
            [(480, 520), (700, 520), (700, 556), (480, 556)],
            [(540, 395), (660, 395), (660, 530), (540, 530)],
            [(620, 360), (720, 360), (720, 570), (620, 570)],
        ],
        "paints": 5, "tris": 9000,
        "add": "",
        "force": [   # photo regions too thin for the photo sampling: barrel and gas block, bipod head
            ([(640, 318), (800, 304), (800, 350), (640, 362)], "black"),
        ],
    },
}

KEEP_FRAC = 0.04


# ----------------------------------------------------------------------------- io

def load_glb(path):
    f = Path(path).read_bytes()
    n = struct.unpack("<I", f[12:16])[0]
    j = json.loads(f[20:20 + n])
    binb = f[20 + n + 8:]

    def acc(i):
        a = j["accessors"][i]
        bv = j["bufferViews"][a["bufferView"]]
        k = {"SCALAR": 1, "VEC3": 3}[a["type"]]
        dt = {5126: np.float32, 5125: np.uint32, 5123: np.uint16}[a["componentType"]]
        o = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        x = np.frombuffer(binb, dt, a["count"] * k, o)
        return x.reshape(-1, k) if k > 1 else x

    p = j["meshes"][0]["primitives"][0]
    return acc(p["attributes"]["POSITION"]).astype(np.float64), acc(p["indices"]).reshape(-1, 3).astype(np.int64)


def photo(cfg):
    im = Image.open(REF / cfg["photo"])
    rgb = np.asarray(im.convert("RGB")).astype(np.float64) / 255.0
    if im.mode in ("RGBA", "LA") or "transparency" in im.info:
        mask = np.asarray(im.convert("RGBA"))[..., 3] > 128
    else:
        mask = (rgb.min(2) < 0.88) | ((rgb.max(2) - rgb.min(2)) > 0.08)
    mask = ndimage.binary_opening(mask, iterations=1)
    mask = ndimage.binary_fill_holes(mask)
    return rgb, mask


# ----------------------------------------------------------------------------- 1. register

def _pix(V2, p):
    s, tx, ty, th = p
    c, sn = np.cos(th), np.sin(th)
    x = V2[:, 0] * c - V2[:, 1] * sn
    y = V2[:, 0] * sn + V2[:, 1] * c
    return np.c_[tx + x * s, ty - y * s]


def register(V, F, mask):
    ds = 3
    m = mask[::ds, ::ds]
    H, W = m.shape
    out_d = ndimage.distance_transform_edt(~m)            # 0 on the gun
    ys, xs = np.nonzero(m)
    pick = np.random.default_rng(1).choice(len(xs), min(6000, len(xs)), replace=False)
    mpts = np.c_[xs[pick], ys[pick]]
    P = np.vstack([V[:, :2], V[F].mean(1)[:, :2]])
    # start: bounding boxes laid on each other
    x0, x1 = xs.min(), xs.max()
    y0, y1 = ys.min(), ys.max()
    s0 = (x1 - x0) / (P[:, 0].max() - P[:, 0].min())
    start = np.array([s0, x0 - P[:, 0].min() * s0, y0 + P[:, 1].max() * s0, 0.0])

    def cost(p):
        q = _pix(P, p)
        qi = np.clip(q.round().astype(int), [0, 0], [W - 1, H - 1])
        a = out_d[qi[:, 1], qi[:, 0]].mean()
        grid = np.zeros((H, W), bool)
        grid[qi[:, 1], qi[:, 0]] = True
        b = ndimage.distance_transform_edt(~grid)[mpts[:, 1], mpts[:, 0]].mean()
        return a + b

    best = None
    for ds_s in (0.9, 1.0, 1.1):
        for th in (-0.06, 0.0, 0.06):
            p = start.copy()
            p[0] *= ds_s
            p[3] = th
            r = minimize(cost, p, method="Nelder-Mead",
                         options={"xatol": 0.05, "fatol": 0.005, "maxiter": 600, "initial_simplex": None})
            if best is None or r.fun < best.fun:
                best = r
    s, tx, ty, th = best.x
    print(f"  registered: {s * ds:.1f} px/unit, rotation {np.degrees(th):.2f} deg, cost {best.fun:.2f}")
    return np.array([s * ds, tx * ds, ty * ds, th])


def to_photo(V, reg):
    return _pix(V[:, :2], reg)


def from_photo(pt, reg):
    """photo pixel -> mesh (x, y) in the mesh's side plane"""
    s, tx, ty, th = reg
    x = (pt[0] - tx) / s
    y = -(pt[1] - ty) / s
    c, sn = np.cos(-th), np.sin(-th)
    return np.array([x * c - y * sn, x * sn + y * c])


# ----------------------------------------------------------------------------- 2. clean

def _inside(pts, poly):
    poly = np.asarray(poly, float)
    x, y = pts[:, 0], pts[:, 1]
    ins = np.zeros(len(pts), bool)
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        hit = ((yi > y) != (yj > y)) & (x < (xj - xi) * (y - yi) / (yj - yi + 1e-12) + xi)
        ins ^= hit
        j = i
    return ins


def clean(V, F, cfg, reg, mask):
    q = to_photo(V, reg)
    kill_v = np.zeros(len(V), bool)
    for poly in cfg["cut"]:
        kill_v |= _inside(q, poly)
    # vertices that land well off the photo's gun (debris, stray strands)
    qi = np.clip(q.round().astype(int), [0, 0], [mask.shape[1] - 1, mask.shape[0] - 1])
    off = ndimage.distance_transform_edt(~mask)[qi[:, 1], qi[:, 0]] > 12
    kill_v |= off
    keep = ~kill_v[F].any(1)
    # slivers: an edge far longer than the mesh's usual edge
    t = V[F]
    el = np.max(np.linalg.norm(t - np.roll(t, 1, axis=1), axis=2), axis=1)
    keep &= el < np.median(el) * 8
    F = F[keep]
    # small pieces
    n = len(V)
    e = np.vstack([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    k, lab = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)), directed=False)
    fl = lab[F[:, 0]]
    sizes = np.bincount(fl, minlength=k)
    F = F[sizes[fl] >= sizes.max() * KEEP_FRAC]
    used = np.unique(F)
    remap = -np.ones(n, np.int64)
    remap[used] = np.arange(len(used))
    print(f"  cleaned: {len(used)} of {n} vertices, {len(F)} triangles, {(sizes >= sizes.max() * KEEP_FRAC).sum()} pieces kept")
    return V[used], remap[F]


# ----------------------------------------------------------------------------- 3. game frame

def to_frame(V, cfg, reg):
    fr = FRAMES[cfg["frame"]]
    b0 = from_photo(cfg["bore"][0], reg)
    b1 = from_photo(cfg["bore"][1], reg)
    g = from_photo(cfg["grip"], reg)
    d = (b1 - b0) / np.linalg.norm(b1 - b0)
    # level the bore: rotate the side plane so d points along +x
    ang = -np.arctan2(d[1], d[0])
    c, s = np.cos(ang), np.sin(ang)
    R = np.array([[c, -s], [s, c]])
    xy = V[:, :2] @ R.T
    b0r = R @ b0
    gr = R @ g
    # mesh x (muzzle) -> +z, y up, mesh z -> -x (a proper rotation: winding kept)
    W = np.c_[-V[:, 2], xy[:, 1], xy[:, 0]]
    zc = W[:, 0].mean()
    # LENGTH is butt to muzzle in the photo (the mesh may lack a part)
    e0 = R @ from_photo((cfg["ends"][0], _bore_y_at(cfg, cfg["ends"][0])), reg)
    e1 = R @ from_photo((cfg["ends"][1], _bore_y_at(cfg, cfg["ends"][1])), reg)
    k = cfg["length"] / abs(e1[0] - e0[0]) / fr["unit"]
    W = W * k
    off = np.array([-zc * k, fr["bore_y"] - b0r[1] * k, fr["grip_z"] - gr[0] * k])
    W = W + off
    print(f"  frame {cfg['frame']}: scale {k:.4f}, z {W[:, 2].min():.3f}..{W[:, 2].max():.3f}, "
          f"y {W[:, 1].min():.3f}..{W[:, 1].max():.3f}, hand y {gr[1] * k + off[1]:.3f}")
    return W, (R, k, off)


def _bore_y_at(cfg, x):
    (x0, y0), (x1, y1) = cfg["bore"]
    return y0 + (y1 - y0) * (x - x0) / (x1 - x0)


def photo_to_frame(pt, reg, tf):
    R, k, off = tf
    p = R @ from_photo(pt, reg)
    return np.array([0.0, p[1] * k + off[1], p[0] * k + off[2]])


# ----------------------------------------------------------------------------- 4. added parts

class Parts:
    def __init__(self):
        self.V, self.F, self.C = [], [], []

    def _add(self, V, F, col):
        base = sum(len(v) for v in self.V)
        self.V.append(np.asarray(V, float))
        self.F.append(np.asarray(F, np.int64) + base)
        self.C.append(np.tile(col, (len(V), 1)))

    def box(self, c, size, col):
        c = np.asarray(c, float)
        h = np.asarray(size, float) / 2
        V = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)], float) * h + c
        # counter-clockwise seen from outside (glTF winding)
        F = [[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1],
             [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]]
        self._add(V, F, col)

    def cyl(self, c, r, length, col, seg=14, axis="z"):
        c = np.asarray(c, float)
        a = np.linspace(0, 2 * np.pi, seg, endpoint=False)
        ring = np.c_[np.cos(a) * r, np.sin(a) * r]
        V = []
        for zz in (-length / 2, length / 2):
            for x, y in ring:
                V.append([x, y, zz])
        V.append([0, 0, -length / 2])
        V.append([0, 0, length / 2])
        V = np.array(V)
        F = []
        for i in range(seg):
            j = (i + 1) % seg
            F += [[i, j, seg + j], [i, seg + j, seg + i]]
            F += [[2 * seg, j, i], [2 * seg + 1, seg + i, seg + j]]
        if axis == "x":
            V = V[:, [2, 1, 0]] * [1, 1, -1]
        elif axis == "y":
            V = V[:, [0, 2, 1]] * [1, 1, -1]
        self._add(V + c, F, col)

    def merge(self, V, F, C):
        if not self.V:
            return V, F, C
        base = len(V)
        return (np.vstack([V] + self.V), np.vstack([F] + [f + base for f in self.F]),
                np.vstack([C] + self.C))


def rail_top(V, z0, z1):
    s = (V[:, 2] > z0) & (V[:, 2] < z1) & (np.abs(V[:, 0]) < 0.02)
    return float(np.percentile(V[s, 1], 98)) if s.any() else 0.1


def add_parts(name, V, cfg, reg, tf):
    P = Parts()
    if cfg["add"] == "holo_magnifier":
        # on the receiver's top rail, the sight forward and the magnifier
        # behind it, as issued with the M7/M8: an EOTech-style box sight with a
        # hood and a G33-style 3x magnifier on a flip-to-side mount
        rz0 = float(photo_to_frame((420, 0), reg, tf)[2])
        rz1 = float(photo_to_frame((620, 0), reg, tf)[2])
        top = rail_top(V, rz0, rz1)
        zs = rz0 + 0.62 * (rz1 - rz0)      # sight centre
        zm = rz0 + 0.12 * (rz1 - rz0)      # magnifier centre
        P.box([0, top + 0.012, zs], [0.036, 0.024, 0.082], COYOTE_DARK)      # base and battery housing
        P.box([0, top + 0.040, zs + 0.004], [0.036, 0.032, 0.012], COYOTE)   # rear window frame
        P.box([0, top + 0.040, zs + 0.032], [0.036, 0.032, 0.008], COYOTE)   # front window frame
        P.box([0.016, top + 0.040, zs + 0.018], [0.004, 0.032, 0.036], COYOTE)
        P.box([-0.016, top + 0.040, zs + 0.018], [0.004, 0.032, 0.036], COYOTE)
        P.box([0, top + 0.058, zs + 0.018], [0.036, 0.004, 0.036], COYOTE)   # hood
        P.box([0, top + 0.040, zs + 0.018], [0.026, 0.024, 0.002], GLASS_RED)
        P.box([0.019, top + 0.014, zs - 0.01], [0.006, 0.012, 0.03], BLACK)  # buttons
        P.box([0, top + 0.008, zm], [0.03, 0.016, 0.04], COYOTE_DARK)        # magnifier mount
        P.box([0.012, top + 0.022, zm], [0.012, 0.02, 0.03], COYOTE_DARK)    # flip hinge
        P.cyl([0, top + 0.040, zm], 0.017, 0.105, COYOTE)                    # body
        P.cyl([0, top + 0.040, zm - 0.054], 0.019, 0.016, BLACK)             # eyepiece
        P.cyl([0, top + 0.040, zm + 0.054], 0.0185, 0.008, COYOTE_DARK)      # objective ring
        P.cyl([0, top + 0.040, zm + 0.0585], 0.014, 0.002, LENS)
    elif cfg["add"] == "suppressor_if_missing":
        # the M7's suppressor: the photo has it, the mesh may stop at the handguard
        tip = photo_to_frame((cfg["bore"][1][0], cfg["bore"][1][1]), reg, tf)
        start = photo_to_frame((1032, 197), reg, tf)
        have = V[:, 2].max()
        if have < tip[2] - 0.03:
            z0 = max(have - 0.01, start[2])
            P.cyl([0, FRAMES["rifle"]["bore_y"], (z0 + tip[2]) / 2], 0.021, tip[2] - z0, COYOTE, seg=16)
            P.cyl([0, FRAMES["rifle"]["bore_y"], z0 + 0.02], 0.023, 0.04, BLACK, seg=16)
            print(f"  added the suppressor: z {z0:.3f}..{tip[2]:.3f}")
        else:
            print("  the mesh has its suppressor")
    return P


# ----------------------------------------------------------------------------- 5. decimate

def decimate(V, F, target):
    lo, hi = 0.0005, 0.03
    for _ in range(25):
        cell = (lo + hi) / 2
        inv = np.unique(np.floor(V / cell).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1)
        G = inv[F]
        n = ((G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 2] != G[:, 0])).sum()
        lo, hi = (cell, hi) if n > target else (lo, cell)
    cell = hi
    inv = np.unique(np.floor(V / cell).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1)
    nv = inv.max() + 1
    W = np.zeros((nv, 3))
    np.add.at(W, inv, V)
    W /= np.bincount(inv, minlength=nv)[:, None]
    G = inv[F]
    G = G[(G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 2] != G[:, 0])]
    _, first = np.unique(np.sort(G, 1), axis=0, return_index=True)
    G = G[np.sort(first)]
    used = np.unique(G)
    remap = -np.ones(nv, np.int64)
    remap[used] = np.arange(len(used))
    print(f"  decimated: cell {cell * 1000:.1f} mm, {len(used)} vertices, {len(G)} triangles")
    return W[used], remap[G], inv, remap


def normals(V, F):
    t = V[F]
    fn = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    N = np.zeros_like(V)
    for i in range(3):
        np.add.at(N, F[:, i], fn)
    return N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-12)


# ----------------------------------------------------------------------------- 6. colour

def paints(rgb, mask, k):
    # the paints come from the gun's own pixels: off the silhouette's edge
    # and not blown-out highlights or background showing through
    train = ndimage.binary_erosion(mask, iterations=3) & (rgb.min(2) < 0.82) & (rgb.max(2) > 0.04)
    mask = mask & (rgb.min(2) < 0.82) & (rgb.max(2) > 0.04)   # thin parts (a barrel) are labelled too
    px = rgb[train]
    px = px[np.random.default_rng(2).choice(len(px), min(40000, len(px)), replace=False)]
    # k-means, seeded from luminance quantiles
    lum = px.mean(1)
    cen = np.array([px[np.argsort(lum)[int(q * (len(px) - 1))]] for q in np.linspace(0.05, 0.95, k)])
    for _ in range(30):
        lab = np.argmin(((px[:, None, :] - cen[None]) ** 2).sum(2), 1)
        cen = np.array([px[lab == i].mean(0) if (lab == i).any() else cen[i] for i in range(k)])
    full = np.full(mask.shape, -1, np.int16)
    ys, xs = np.nonzero(mask)
    full[ys, xs] = np.argmin(((rgb[ys, xs][:, None, :] - cen[None]) ** 2).sum(2), 1)
    # every off-gun pixel takes its nearest gun pixel's paint
    _, (iy, ix) = ndimage.distance_transform_edt(full < 0, return_indices=True)
    return full[iy, ix], cen


def colour(V_orig, inv, remap, nv, reg, rgb, mask, k):
    lab, cen = paints(rgb, mask, k)
    q = to_photo(V_orig, reg)
    H, W = lab.shape
    votes = np.zeros((nv, k))
    for dx in (-2, 0, 2):
        for dy in (-2, 0, 2):
            qi = np.clip((q + [dx, dy]).round().astype(int), [0, 0], [W - 1, H - 1])
            li = lab[qi[:, 1], qi[:, 0]]
            ok = remap[inv] >= 0
            np.add.at(votes, (remap[inv][ok], li[ok]), 1.0)
    return votes, cen


# Each photo paint becomes one of the squad's paints by its brightness, so
# highlights and shadows in the photo don't end up painted on the gun and
# the three guns match each other and the kit.
def snap(cen):
    out = []
    for c in cen:
        lum = float(np.mean(c))
        out.append(BLACK if lum < 0.22 else COYOTE_DARK if lum < 0.42 else COYOTE)
    return np.array(out)


def smooth_votes(votes, F, rounds=2):
    n = len(votes)
    e = np.vstack([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    A = coo_matrix((np.ones(2 * len(e)), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(n, n)).tocsr()
    v = votes / (votes.sum(1, keepdims=True) + 1e-9)
    for _ in range(rounds):
        v = v + A @ v * 0.5
        v /= v.sum(1, keepdims=True) + 1e-9
    return v.argmax(1)


# ----------------------------------------------------------------------------- check images

def fit_png(V, F, reg, rgb, mask, cfg, out):
    im = Image.fromarray((rgb * 255).astype(np.uint8)).convert("RGB")
    d = ImageDraw.Draw(im, "RGBA")
    q = to_photo(V, reg)
    for t in F[:: max(1, len(F) // 12000)]:
        d.polygon([tuple(q[i]) for i in t], outline=(0, 120, 255, 90))
    for poly in cfg["cut"]:
        d.polygon(poly, outline=(255, 0, 0, 255))
    for p in cfg["bore"]:
        d.ellipse([p[0] - 5, p[1] - 5, p[0] + 5, p[1] + 5], outline=(0, 200, 0, 255), width=2)
    g = cfg["grip"]
    d.ellipse([g[0] - 6, g[1] - 6, g[0] + 6, g[1] + 6], outline=(255, 0, 255, 255), width=3)
    im.save(out)


def check_png(V, F, C, cfg, out):
    W_, H_ = 1400, 900
    img = Image.new("RGB", (W_, H_), (200, 222, 238))
    d = ImageDraw.Draw(img)
    N = normals(V, F)
    light = np.array([0.4, 0.7, 0.6])
    light /= np.linalg.norm(light)
    fr = FRAMES[cfg["frame"]]
    views = [("left (+x)", 2, 1, 0, 1, (0, 0)), ("right (-x)", 2, 1, 0, -1, (0, 450)),
             ("top", 2, 0, 1, 1, (700, 0)), ("frame: grip / bore", 2, 1, 0, 1, (700, 450))]
    sc = 640 / (V[:, 2].max() - V[:, 2].min())
    for title, a, b, dep, sgn, (ox, oy) in views:
        cx = ox + 30 - V[:, a].min() * sc
        cy = oy + 225
        t = V[F]
        order = np.argsort(sgn * t[:, :, dep].mean(1))
        fc = C[F].mean(1)
        sh = 0.35 + 0.65 * np.clip(np.abs(N[F].mean(1) @ light), 0, 1)
        for i in order:
            pts = [(cx + p[a] * sc, cy - p[b] * sc) for p in t[i]]
            d.polygon(pts, fill=tuple(int(255 * min(1, c * sh[i] * 1.2)) for c in fc[i]))
        d.text((ox + 10, oy + 8), title, fill=(0, 0, 0))
        if "frame" in title:
            gz = fr["grip_z"]
            d.ellipse([cx + gz * sc - 6, cy + 0.03 * sc - 6, cx + gz * sc + 6, cy + 0.03 * sc + 6], outline=(255, 0, 0), width=3)
            d.line([ox, cy - fr["bore_y"] * sc, ox + 700, cy - fr["bore_y"] * sc], fill=(255, 0, 0))
    img.save(out)


# ----------------------------------------------------------------------------- main

def build(name):
    cfg = GUNS[name]
    print(name)
    V, F = load_glb(REF / cfg["glb"])
    rgb, mask = photo(cfg)
    reg = register(V, F, mask)
    WORK.mkdir(parents=True, exist_ok=True)
    fit_png(V, F, reg, rgb, mask, cfg, WORK / f"{name}_fit.png")
    V, F = clean(V, F, cfg, reg, mask)
    Vp = V.copy()                              # mesh space, for the photo lookups
    G, tf = to_frame(V, cfg, reg)
    G, F2, inv, remap = decimate(G, F, cfg["tris"])
    votes, cen = colour(Vp, inv, remap, len(G), reg, rgb, mask, cfg["paints"])
    C = snap(cen)[smooth_votes(votes, F2)]
    if cfg.get("force"):
        q = to_photo(Vp, reg)
        ok = remap[inv] >= 0
        qd = np.zeros((len(G), 2))
        np.add.at(qd, remap[inv][ok], q[ok])
        qd /= np.maximum(np.bincount(remap[inv][ok], minlength=len(G)), 1)[:, None]
        for poly, nm in cfg["force"]:
            C[_inside(qd, poly)] = {"black": BLACK, "coyote": COYOTE, "coyote_dark": COYOTE_DARK, "steel": STEEL}[nm]
    extra = add_parts(name, G, cfg, reg, tf)
    G, F2, C = extra.merge(G, F2, C)
    N = normals(G, F2)
    OUT.mkdir(parents=True, exist_ok=True)
    fr = FRAMES[cfg["frame"]]
    data = {
        "_note": f"{name.upper()} for Future Infantry (tools/gun_mesh.py from an image-to-3D mesh of its photo). "
                 f"Frame '{cfg['frame']}': metres, +z to the muzzle, +y up, grip z {fr['grip_z']}, bore y {fr['bore_y']}. "
                 "glTF winding (counter-clockwise). col = sRGB 0-1 per vertex.",
        "frame": cfg["frame"],
        "pos": np.round(G, 4).ravel().tolist(),
        "nrm": np.round(N, 3).ravel().tolist(),
        "col": np.round(C, 3).ravel().tolist(),
        "idx": F2.ravel().tolist(),
        "muzzle_z": round(float(G[:, 2].max()), 4),
    }
    out = OUT / f"{name}.json"
    out.write_text(json.dumps(data, separators=(",", ":")))
    print(f"  wrote {out.relative_to(ROOT)} ({out.stat().st_size // 1024} KB), paints {np.round(cen, 2).tolist()}")
    check_png(G, F2, C, cfg, WORK / f"{name}_check.png")


def main():
    names = sys.argv[1:] or list(GUNS)
    for n in names:
        build(n)


if __name__ == "__main__":
    main()
