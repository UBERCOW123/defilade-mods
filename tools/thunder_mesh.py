"""Thunder VTOL UAV: image-to-3D GLB -> game-ready airframe + two spinning props.

    python -I tools/thunder_mesh.py
        -> mods/future_soldier/models/thunder.json   (what lib/thunder_body.gd loads)
        -> art/skin_work/thunder/thunder_check.png    (top / side / front views, props in red)

Input (art/reference/vehicles/thunder.glb, reference only, never committed):
one welded mesh, about 1M triangles, no materials, arbitrary orientation,
scaled into a [-1, 1] box. Props, nacelles and airframe are all one piece.

    1. orient: find the mirror-symmetry plane (two-way nearest-point distance
       between the mesh and its reflection, Nelder-Mead). Its normal is the
       span axis; up is world +y made square to it; forward is span x up.
       Sign of forward: the side the tail fins are NOT on.
    2. cut each prop off its nacelle: the spinner tip is the most forward
       point near the nacelle; everything within PROP_R of the nacelle axis
       and ahead of (tip - SPINNER_LEN) is that prop
    3. scale so wingtip to wingtip (props excluded) is SPAN_M metres; ground
       datum: the lowest airframe point sits at y = 0
    4. vertex clustering (gun_mesh.decimate) per part, smooth normals,
       one paint per part
    5. each prop is stored about its own hub (hub at its origin, spin axis
       +z) so the game can spin it and tilt it for hover

Frame "thunder": metres, +z to the nose, +y up, +x to the left wing (glTF
right-handed, seen from behind: +x is left). glTF winding.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.optimize import minimize
from scipy.spatial import cKDTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gun_mesh import decimate, load_glb, normals  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art/reference/vehicles/thunder.glb"
OUT = ROOT / "mods/future_soldier/models/thunder.json"
WORK = ROOT / "art/skin_work/thunder"

SPAN_M = 4.4          # wingtip to wingtip, props excluded. Placeholder: set from real specs.
AIRFRAME_TRIS = 9000
PROP_TRIS = 900
PROP_R = 0.5          # model units: blade tip radius bound (blade ~0.4)
SPINNER_LEN = 0.10    # model units: spinner tip back to the blade roots / nacelle face
PAINT_AIR = (0.47, 0.49, 0.50)
PAINT_PROP = (0.16, 0.16, 0.17)


def orient(V):
    rng = np.random.default_rng(0)
    S = V[rng.choice(len(V), min(20000, len(V)), replace=False)]
    tree = cKDTree(S)

    def nvec(th, ph):
        return np.array([np.cos(ph) * np.cos(th), np.sin(ph), np.cos(ph) * np.sin(th)])

    def cost(p):
        n = nvec(p[0], p[1])
        R = S - 2 * ((S @ n) - p[2])[:, None] * n
        return np.mean(np.minimum(tree.query(R)[0], 0.05))

    # coarse search over horizontal span directions, then refine
    best = None
    for th in np.radians(np.arange(0, 180, 3)):
        for ph in np.radians([-15, -5, 0, 5, 15]):
            d = float(np.median(S @ nvec(th, ph)))
            c = cost([th, ph, d])
            if best is None or c < best[0]:
                best = (c, th, ph, d)
    r = minimize(cost, best[1:], method="Nelder-Mead", options={"xatol": 1e-6, "fatol": 1e-8})
    lat = nvec(r.x[0], r.x[1])
    up = np.array([0.0, 1.0, 0.0]) - lat[1] * lat
    up /= np.linalg.norm(up)
    fw = np.cross(lat, up)
    L = np.c_[V @ lat - r.x[2], V @ up, V @ fw]
    # a reflection about a plane perpendicular to the fuselage can also look
    # symmetric (wing roughly fore/aft balanced): the span axis must be the
    # longest one
    ext = L.max(0) - L.min(0)
    if ext[2] > ext[0]:
        raise SystemExit("orient: symmetry plane found across the fuselage; widen the search")
    # tail fins stick up at the back: more high points behind the centre
    hi = L[L[:, 1] > np.percentile(L[:, 1], 97)]
    if np.mean(hi[:, 2]) > np.median(L[:, 2]):
        L[:, 0] *= -1
        L[:, 2] *= -1
    print(f"  orient: symmetry residual {r.fun:.4f}, extent {ext.round(3)}")
    return L


def find_props(L):
    props = []
    for side in (1, -1):
        m = side * L[:, 0] > 0.4
        P = L[m]
        disc = P[np.abs(P[:, 1] - np.median(P[:, 1])) > 0.12]   # blades well off the wing plane
        hx = float(np.median(disc[:, 0]))
        near = m & (np.abs(L[:, 0] - hx) < 0.06)
        tip_i = np.flatnonzero(near)[np.argmax(L[near, 2])]
        tip = L[tip_i]
        hub = np.array([tip[0], tip[1], tip[2] - SPINNER_LEN])
        r = np.hypot(L[:, 0] - hub[0], L[:, 1] - hub[1])
        sel = (L[:, 2] > hub[2]) & (r < PROP_R)
        props.append({"side": side, "hub": hub, "sel": sel})
        print(f"  prop {'L' if side > 0 else 'R'}: hub {hub.round(3)}, {sel.sum()} vertices")
    return props


def split(F, sel):
    k = sel[F].sum(1)
    return F[k >= 2], F[k < 2]


def part(V, F, target, paint):
    used = np.unique(F)
    remap = -np.ones(len(V), np.int64)
    remap[used] = np.arange(len(used))
    Vp, Fp = V[used], remap[F]
    # gun_mesh.decimate searches cell sizes up to 30 mm: work at gun scale
    q = 1.0 / max(1e-9, np.ptp(Vp, axis=0).max())
    Vd, Fd, _, _ = decimate(Vp * q, Fp, target)
    Vd = Vd / q
    N = normals(Vd, Fd)
    C = np.tile(np.array(paint), (len(Vd), 1))
    return Vd, Fd, N, C


def pack(V, F, N, C):
    r = lambda a: [round(float(x), 4) for x in a.reshape(-1)]
    return {"pos": r(V), "nrm": r(N), "col": r(C), "idx": [int(i) for i in F.reshape(-1)]}


def check_png(parts, out):
    W, H = 1500, 520
    img = Image.new("RGB", (W, H), (20, 20, 22))
    dr = ImageDraw.Draw(img)
    allv = np.vstack([p[0] for p in parts])
    lo, hi = allv.min(0), allv.max(0)
    s = 460 / (hi - lo).max()
    views = [(0, 2, 10, "top"), (2, 1, 510, "side"), (0, 1, 1010, "front")]
    for a, b, ox, name in views:
        dr.text((ox, 5), name, fill=(200, 200, 200))
        for V, F, col in parts:
            t = V[F]
            for tri in t[:: max(1, len(t) // 6000)]:
                pts = [(ox + (p[a] - lo[a]) * s, H - 20 - (p[b] - lo[b]) * s) for p in tri]
                dr.polygon(pts, outline=col)
    img.save(out)


def main():
    WORK.mkdir(parents=True, exist_ok=True)
    V, F = load_glb(SRC)
    print(f"  source: {len(V)} vertices, {len(F)} triangles")
    L = orient(V)
    props = find_props(L)
    rest = F
    prop_F = []
    for p in props:
        pf, rest = split(rest, p["sel"])
        prop_F.append(pf)
    air_V = L[np.unique(rest)]
    span = air_V[:, 0].max() - air_V[:, 0].min()
    k = SPAN_M / span
    floor = air_V[:, 1].min()
    centre = np.array([(air_V[:, 0].max() + air_V[:, 0].min()) / 2, floor, (air_V[:, 2].max() + air_V[:, 2].min()) / 2])
    M = (L - centre) * k
    print(f"  scale: {k:.3f} m per unit, length {np.ptp(air_V[:, 2]) * k:.2f} m")

    aV, aF, aN, aC = part(M, rest, AIRFRAME_TRIS, PAINT_AIR)
    out = {
        "_note": "Thunder VTOL UAV (tools/thunder_mesh.py from an image-to-3D mesh). Frame 'thunder': metres, +z to the nose, +y up, lowest airframe point at y 0. glTF winding. col = sRGB 0-1 per vertex. Props: about their hub, spin axis +z (forward flight); the game tilts them up for hover.",
        "frame": "thunder",
        "span_m": SPAN_M,
        "airframe": pack(aV, aF, aN, aC),
        "props": [],
    }
    shown = [(aV, aF, (150, 150, 155))]
    for p, pf in zip(props, prop_F):
        hub = (p["hub"] - centre) * k
        pV, pF, pN, pC = part(M, pf, PROP_TRIS, PAINT_PROP)
        out["props"].append({"hub": [round(float(x), 4) for x in hub], "side": p["side"], "spin": p["side"],
                             **pack(pV - hub, pF, pN, pC)})
        shown.append((pV, pF, (220, 60, 50)))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(out, separators=(",", ":")))
    print(f"  wrote {OUT.relative_to(ROOT)} ({OUT.stat().st_size // 1024} KB)")
    check_png(shown, WORK / "thunder_check.png")
    print(f"  wrote {(WORK / 'thunder_check.png').relative_to(ROOT)}")


if __name__ == "__main__":
    main()
