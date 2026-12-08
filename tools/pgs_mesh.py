"""The grenadier's PGS launcher: an AI-generated GLB -> a game-ready mesh.

    python -I tools/pgs_mesh.py <white_mesh.glb>
        -> mods/future_soldier/models/pgs.json   (what lib/skin.gd loads)
        -> art/skin_work/pgs/pgs_check.png       (views to check the result)

The input is an image-to-3D mesh of art/reference/guns/PGS.jpg: positions
only (no normals, UVs or material), the sheet's two views as two copies of
the weapon (upper: stock -x, muzzle +x; lower: mirrored) and some debris.

    1. keep the upper copy (largest connected piece above y 0)
    2. turn it into the rifle model's axes (blue_ac_g3: metres, +z to the
       muzzle, +y up), so it can hang in the rifle node like the M250 does
    3. scale and place it: its pistol grip on the rifle's grip (z -0.08,
       hand at y -0.03) and its bore on the rifle's bore height (y 0.0625),
       length LENGTH_M
    4. vertex clustering down to about TARGET_TRIS triangles, smooth normals
    5. colour per vertex from the reference photo: the upper weapon in
       PGS.jpg is the same side view, so each vertex samples the photo at its
       side-view position; the photo is reduced to three paints first
       (black polymer/metal, tan polymer, bare steel)
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

ROOT = Path(__file__).resolve().parent.parent
PHOTO = ROOT / "art/reference/guns/PGS.jpg"
OUT = ROOT / "mods/future_soldier/models/pgs.json"
CHECK = ROOT / "art/skin_work/pgs/pgs_check.png"

LENGTH_M = 0.92        # game metres, butt to muzzle (the scoped rifle is 0.84; puts the muzzle near the rifle's flash marker)
RIFLE_GRIP = np.array([0.0, -0.03, -0.075])   # where the rifle's pistol grip is held
RIFLE_BORE_Y = 0.0625
TARGET_TRIS = 7000

# upper weapon in PGS.jpg (1200x800): butt plate left edge .. muzzle right edge,
# top rail .. magazine bottom (pixels, measured on the photo)
PHOTO_BOX = (128, 120, 1052, 346)

PAINT = {   # name: (photo test, game colour 0-1)
    "black": (0.10, 0.10, 0.11),
    "tan": (0.56, 0.47, 0.34),
    "steel": (0.42, 0.42, 0.43),
}


def load_glb(path):
    import struct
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


def upper_copy(V, F):
    n = len(V)
    e = np.vstack([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    g = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n))
    k, lab = connected_components(g, directed=False)
    best, best_n = -1, 0
    for c in range(k):
        m = lab == c
        if V[m, 1].mean() > 0.0 and m.sum() > best_n:
            best, best_n = c, m.sum()
    keep = lab == best
    fk = keep[F].all(1)
    remap = -np.ones(n, np.int64)
    remap[keep] = np.arange(keep.sum())
    print(f"pieces {k}, kept {keep.sum()} of {n} vertices")
    return V[keep], remap[F[fk]]


def to_rifle_axes(V):
    # x (muzzle) -> +z, y up, z -> -x: a proper rotation (det +1), winding kept
    return np.c_[-V[:, 2], V[:, 1], V[:, 0]]


def place(V):
    z0, z1 = V[:, 2].min(), V[:, 2].max()
    s = LENGTH_M / (z1 - z0)
    V = V * s
    # grip: the lowest point 28-40 % along (pistol grip, behind the magazine)
    z0, z1 = V[:, 2].min(), V[:, 2].max()
    L = z1 - z0
    rear = (V[:, 2] > z0 + 0.28 * L) & (V[:, 2] < z0 + 0.40 * L)
    gi = np.argmin(np.where(rear, V[:, 1], np.inf))
    low = rear & (V[:, 1] < V[gi, 1] + (V[:, 1].max() - V[:, 1].min()) * 0.18)
    grip_z = float(np.median(V[low, 2]))
    # bore: the receiver's mid-height just ahead of the magazine
    fwd = (V[:, 2] > z0 + 0.62 * L) & (V[:, 2] < z0 + 0.80 * L)
    bore_y = 0.5 * (V[fwd, 1].min() + V[fwd, 1].max())
    grip_y = V[gi, 1] + 0.06   # hold a little above the grip's bottom
    off = np.array([-V[:, 0].mean(), RIFLE_BORE_Y - bore_y, RIFLE_GRIP[2] - grip_z])
    V = V + off
    print(f"scale {s:.4f}, muzzle z {V[:, 2].max():.3f} (rifle 0.566), grip z {grip_z + off[2]:.3f} (rifle {RIFLE_GRIP[2]}), hand y {grip_y + off[1]:.3f}, "
          f"bore y {RIFLE_BORE_Y}, z {V[:, 2].min():.3f}..{V[:, 2].max():.3f}")
    return V


def decimate(V, F, target):
    lo, hi = 0.0005, 0.03
    for _ in range(25):
        cell = (lo + hi) / 2
        key = np.floor(V / cell).astype(np.int64)
        _, inv = np.unique(key, axis=0, return_inverse=True)
        inv = inv.reshape(-1)
        G = inv[F]
        ok = (G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 2] != G[:, 0])
        n = ok.sum()
        if n > target:
            lo = cell
        else:
            hi = cell
    cell = hi
    key = np.floor(V / cell).astype(np.int64)
    _, inv = np.unique(key, axis=0, return_inverse=True)
    inv = inv.reshape(-1)
    nv = inv.max() + 1
    W = np.zeros((nv, 3))
    np.add.at(W, inv, V)
    W /= np.bincount(inv, minlength=nv)[:, None]
    G = inv[F]
    G = G[(G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 2] != G[:, 0])]
    G = np.unique(np.sort(G, 1), axis=0, return_index=True)[1]
    G = inv[F][(inv[F][:, 0] != inv[F][:, 1]) & (inv[F][:, 1] != inv[F][:, 2]) & (inv[F][:, 2] != inv[F][:, 0])]
    _, first = np.unique(np.sort(G, 1), axis=0, return_index=True)
    G = G[np.sort(first)]
    used = np.unique(G)
    remap = -np.ones(nv, np.int64)
    remap[used] = np.arange(len(used))
    print(f"decimated: cell {cell * 1000:.1f} mm, {len(used)} vertices, {len(G)} triangles")
    return W[used], remap[G]


def normals(V, F):
    t = V[F]
    fn = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    N = np.zeros_like(V)
    for i in range(3):
        np.add.at(N, F[:, i], fn)
    N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
    return N


def paint_map():
    im = np.asarray(Image.open(PHOTO).convert("RGB")).astype(np.float64) / 255.0
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    lum = im.mean(2)
    sat = im.max(2) - im.min(2)
    lab = np.zeros(lum.shape, np.int8)                 # 0 background
    lab[(lum < 0.36)] = 1                               # black
    lab[(sat > 0.12) & (r > b + 0.08) & (lum >= 0.30)] = 2   # tan
    lab[(lab == 0) & (lum < 0.80) & (sat < 0.10)] = 3   # bare steel (muzzle device, rods)
    # every background pixel takes its nearest paint, so slightly-off samples still land
    _, (iy, ix) = ndimage.distance_transform_edt(lab == 0, return_indices=True)
    return lab[iy, ix]


def colours(V):
    lab = paint_map()
    x0, y0, x1, y1 = PHOTO_BOX
    z0, z1 = V[:, 2].min(), V[:, 2].max()
    ytop, ybot = V[:, 1].max(), V[:, 1].min()
    px = x0 + (V[:, 2] - z0) / (z1 - z0) * (x1 - x0)
    py = y0 + (ytop - V[:, 1]) / (ytop - ybot) * (y1 - y0)
    px = np.clip(px.round().astype(int), 0, lab.shape[1] - 1)
    py = np.clip(py.round().astype(int), 0, lab.shape[0] - 1)
    k = lab[py, px]
    pal = np.array([PAINT["black"], PAINT["black"], PAINT["tan"], PAINT["steel"]])
    C = pal[k]
    for i, nm in [(1, "black"), (2, "tan"), (3, "steel")]:
        print(f"  {nm}: {(k == i).sum()} vertices")
    return C


def check_png(V, F, C, out):
    out.parent.mkdir(parents=True, exist_ok=True)
    W, H = 1400, 900
    img = Image.new("RGB", (W, H), (200, 222, 238))
    d = ImageDraw.Draw(img)
    N = normals(V, F)
    light = np.array([0.4, 0.7, 0.6])
    light /= np.linalg.norm(light)
    views = [("left (+x)", 2, 1, 0, 1, (0, 0)), ("right (-x)", 2, 1, 0, -1, (0, 450)),
             ("top", 2, 0, 1, 1, (700, 0)), ("rifle overlay: grip/bore", 2, 1, 0, 1, (700, 450))]
    for title, a, b, dep, sgn, (ox, oy) in views:
        sc = 640 / (V[:, a].max() - V[:, a].min())
        cx = ox + 30 - V[:, a].min() * sc
        cy = oy + 225
        t = V[F]
        order = np.argsort(sgn * t[:, :, dep].mean(1))
        fc = C[F].mean(1)
        fn = N[F].mean(1)
        sh = 0.35 + 0.65 * np.clip(np.abs(fn @ light), 0, 1)
        for i in order:
            pts = [(cx + p[a] * sc, cy - p[b] * sc) for p in t[i]]
            col = tuple(int(255 * min(1, c * sh[i] * 1.6)) for c in fc[i])
            d.polygon(pts, fill=col)
        d.text((ox + 10, oy + 8), title, fill=(0, 0, 0))
        if "overlay" in title:
            gz, gy = RIFLE_GRIP[2], RIFLE_GRIP[1]
            d.ellipse([cx + gz * sc - 6, cy - gy * sc - 6, cx + gz * sc + 6, cy - gy * sc + 6], outline=(255, 0, 0), width=3)
            d.line([ox, cy - RIFLE_BORE_Y * sc, ox + 700, cy - RIFLE_BORE_Y * sc], fill=(255, 0, 0))
            d.line([cx + 0.566 * sc, oy + 60, cx + 0.566 * sc, oy + 400], fill=(0, 0, 255))
    img.save(out)


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else str(Path.home() / "Downloads/white_mesh.glb")
    V, F = load_glb(src)
    V, F = upper_copy(V, F)
    V = place(to_rifle_axes(V))
    V, F = decimate(V, F, TARGET_TRIS)
    C = colours(V)
    N = normals(V, F)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    data = {
        "_note": "PGS launcher for the grenadier (tools/pgs_mesh.py). Rifle-model coordinates: metres, +z to the muzzle, +y up; glTF winding (counter-clockwise). col = linear-ish RGB 0-1 per vertex.",
        "pos": np.round(V, 4).ravel().tolist(),
        "nrm": np.round(N, 3).ravel().tolist(),
        "col": np.round(C, 3).ravel().tolist(),
        "idx": F.ravel().tolist(),
        "muzzle_z": round(float(V[:, 2].max()), 4),
    }
    OUT.write_text(json.dumps(data, separators=(",", ":")))
    print(f"wrote {OUT} ({OUT.stat().st_size // 1024} KB)")
    check_png(V, F, C, CHECK)

    print(f"check image {CHECK}")


if __name__ == "__main__":
    main()
