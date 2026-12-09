"""Thunder VTOL UAV: image-to-3D GLB -> game-ready textured model.

    python -I tools/thunder_mesh.py          (about 3 minutes)
        -> mods/future_soldier/models/thunder.json   (what lib/thunder_body.gd loads)
        -> mods/future_soldier/textures/thunder.png  (2048 atlas, sRGB)
    python -I tools/thunder_photo.py --check
        -> the card pictures + art/skin_work/thunder/thunder_views.png

Input (art/reference/vehicles/thunder.glb, reference only, never committed):
one welded mesh, about 1M triangles, no materials, arbitrary orientation,
scaled into a [-1, 1] box. Props, nacelles and airframe are all one piece.
Layout and paint follow docs/thunder-model-research.md.

    1. orient: find the mirror-symmetry plane (two-way nearest-point distance
       between the mesh and its reflection, Nelder-Mead). Its normal is the
       span axis; up is world +y made square to it; forward is span x up.
       Sign of forward: the side the tail fins are NOT on. x 0 is that plane.
    2. cut each prop off its nacelle: the spinner tip is the most forward
       point near the nacelle; everything within PROP_R of the nacelle axis
       and ahead of (tip - SPINNER_LEN) is that prop. Blade stubs the cut
       leaves standing on the nacelle are removed.
    3. scale so wingtip to wingtip (props excluded) is SPAN_M metres
    4. airframe: normal-aware vertex clustering to PRE_TRIS (only to make the
       next steps quick; the cells are ~2 cm), Taubin smoothing (takes the
       image-to-3D lumps off without shrinking), then quadric edge-collapse
       (tools/qem.py) to AIRFRAME_TRIS: flat panels get few big triangles,
       curves keep theirs. Normals smooth, split over CREASE_DEG.
    5. UV: each triangle is projected on the box face its normal points at
       (top, bottom, the two fuselage flanks, outboard sides, front, back),
       each into its own block of the atlas. The paint is a function of
       position, so it runs on across the seams: panel lines, the flank
       doors' outline with the dark bay behind, red stencil arrows,
       dark nose panel, flaperon and ruddervator lines, soft wear.
    6. parts the GLB has not: a gull-wing door a side cut from the flank
       (DOOR_Z x DOOR_Y, standing 12 mm proud, hinged along its top edge), a
       launcher a side with two Hellfire slots, the EO/IR ball under the chin
       and tricycle gear that folds aft into the belly in flight
       (tools/thunder_parts.py; one part per leg). The gear lifts
       everything by OFF: y 0 is the bottom of the wheels.
    7. each prop is stored about its own hub (hub at its origin, spin axis
       +z) so the game can spin it and tilt it for hover

Frame "thunder": metres, +z to the nose, +y up, +x to the left wing (glTF
right-handed, seen from behind: +x is left). glTF winding.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter
from scipy.optimize import minimize
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gun_mesh import load_glb, normals  # noqa: E402
import qem  # noqa: E402
import thunder_parts as tp  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art/reference/vehicles/thunder.glb"
MOD = ROOT / "mods/future_soldier"
OUT = MOD / "models/thunder.json"
TEX_REL = "textures/thunder.png"
TEX = MOD / TEX_REL

SPAN_M = 7.5          # wingtip to wingtip, props excluded (balance.json thunder.span_m)
PRE_TRIS = 160000
AIRFRAME_TRIS = 16000
PROP_TRIS = 1400
CREASE_DEG = 50
PROP_R = 0.5          # model units: blade tip radius bound (blade ~0.4)
SPINNER_LEN = 0.10    # model units: spinner tip back to the blade roots / nacelle face
OFF = 0.24            # gear height: wheel bottoms this far under the belly

# fitted to this GLB's fuselage (a rounded box, flat flanks |x| ~0.45,
# belly y ~0.15, top ~1.0 under the wing). Metres, before the OFF lift.
DOOR_Z = (-0.50, 1.30)
DOOR_Y = (0.40, 0.90)          # lower edge, hinge (just under the top corner)
SLOTS = (0.62, 0.32)           # outer, inner round: across from the launcher origin
LAUNCH_OUT = 0.72              # launcher slide, inboard to outboard
LAUNCH_X = 0.30                # launcher origin (beam inboard end) when out
SENSOR_Z = 2.40
NOSE_GEAR_Z = 1.85
MAIN_GEAR_Z = -0.25

# paint (sRGB 0-1): medium-dark neutral grey (darker than the renders' light grey: reads better on snow), darker lines
GREY = np.array([0.40, 0.42, 0.43])
LINE = GREY * 0.66
PAINT_PROP = (0.14, 0.14, 0.15)
PAINT_TIP = (0.86, 0.74, 0.16)
PAINT_PORT = (0.95, 0.10, 0.08)
PAINT_STBD = (0.10, 0.88, 0.30)
BAY = (0.07, 0.07, 0.08)
RIB = (0.13, 0.13, 0.14)
STENCIL_RED = (0.78, 0.16, 0.12)
LED = (0.96, 0.96, 0.92)
NOSE_DARK = (0.08, 0.08, 0.09)

ATLAS = 2048
XR, ZR, YR = 4.0, 3.0, 2.4     # chart extents: |x|, |z| (metres), y 0..YR (after OFF)
CHARTS = {                      # name: atlas rect (x0, y0, x1, y1)
    "top": (0, 0, 1024, 1024),
    "bot": (1024, 0, 2048, 1024),
    "sideL": (0, 1024, 1024, 1536),
    "sideR": (1024, 1024, 2048, 1536),
    "sideO": (0, 1536, 1024, 1792),
    "back": (1024, 1536, 2048, 1792),
    "front": (0, 1792, 1024, 2048),
    "doorL": (1024, 1792, 1536, 2048),
    "doorR": (1536, 1792, 2048, 2048),
}
WHITE_UV = (6 / ATLAS, 6 / ATLAS)   # top chart corner (x -4, z +3): nothing there, painted white


# ---------------------------------------------------------------------------
# 1-3: orient, props, scale (unchanged)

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
    ext = L.max(0) - L.min(0)
    if ext[2] > ext[0]:
        raise SystemExit("orient: symmetry plane found across the fuselage; widen the search")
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
        disc = P[np.abs(P[:, 1] - np.median(P[:, 1])) > 0.12]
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


def cluster(V, F, Nv, target):
    """Vertex clustering that keeps thin plates: vertices only merge when they
    share a cell AND face the same way (dominant axis and sign of their
    normal), so a wing's top and bottom skins never collapse into one sheet."""
    a = np.argmax(np.abs(Nv), 1)
    bucket = a * 2 + (Nv[np.arange(len(Nv)), a] < 0)

    def keyed(cell):
        k = np.c_[np.floor(V / cell).astype(np.int64), bucket]
        return np.unique(k, axis=0, return_inverse=True)[1].reshape(-1)

    def count(inv):
        G = inv[F]
        return int(((G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 2] != G[:, 0])).sum())

    lo, hi = 1e-4, 0.2
    for _ in range(28):
        cell = (lo + hi) / 2
        lo, hi = (cell, hi) if count(keyed(cell)) > target else (lo, cell)
    inv = keyed(hi)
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
    print(f"  clustered: cell {hi * 1000:.0f} mm, {len(used)} vertices, {len(G)} triangles")
    return W[used], remap[G]


def compact(V, F):
    used = np.unique(F)
    remap = -np.ones(len(V), np.int64)
    remap[used] = np.arange(len(used))
    return V[used], remap[F]


def drop_specks(V, F, keep_frac=0.02):
    n = len(V)
    A = coo_matrix((np.ones(len(F) * 3), (np.r_[F[:, 0], F[:, 1], F[:, 2]], np.r_[F[:, 1], F[:, 2], F[:, 0]])), shape=(n, n))
    k, lab = connected_components(A, directed=False)
    size = np.bincount(lab)
    good = size[lab] >= keep_frac * size.max()
    F = F[good[F].all(1)]
    if k > 1:
        print(f"  dropped {int((size < keep_frac * size.max()).sum())} specks")
    return compact(V, F)


def simplify(V, F, pre, target, smooth=6):
    V, F = compact(V, F)
    if len(F) > pre:
        V, F = cluster(V, F, normals(V, F), pre)
    Vs = qem.taubin(V, F, smooth) if smooth else V
    Vd, Fd = qem.decimate(Vs, F, target)
    Vd, Fd = drop_specks(Vd, Fd)
    return Vd, Fd, Vs


# ---------------------------------------------------------------------------
# 5: UV charts and paint

def chart_of(P, N):
    """Per triangle: the box face its normal points at."""
    a = np.argmax(np.abs(N), 1)
    s = N[np.arange(len(N)), a] > 0
    names = np.empty(len(N), object)
    names[(a == 1) & s] = "top"
    names[(a == 1) & ~s] = "bot"
    names[(a == 2) & s] = "front"
    names[(a == 2) & ~s] = "back"
    side = a == 0
    inner = np.abs(P[:, 0]) < 1.1
    names[side & ~inner] = "sideO"
    names[side & inner & s] = "sideL"
    names[side & inner & ~s] = "sideR"
    return names


def chart_ab(name, P):
    """Position -> the chart's two coordinates, 0..1 (u across, v down)."""
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    if name in ("top", "bot"):
        return (x + XR) / (2 * XR), (ZR - z) / (2 * ZR)
    if name in ("sideL", "sideR", "sideO"):
        return (ZR - z) / (2 * ZR), (YR - y) / YR
    if name in ("front", "back"):
        return (x + XR) / (2 * XR), (YR - y) / YR
    if name in ("doorL", "doorR"):
        return (DOOR_Z[1] - z) / (DOOR_Z[1] - DOOR_Z[0]), (DOOR_Y[1] + OFF - y) / (DOOR_Y[1] - DOOR_Y[0])
    raise KeyError(name)


def to_uv(name, P):
    x0, y0, x1, y1 = CHARTS[name]
    u, v = chart_ab(name, P)
    u, v = np.clip(u, 0, 1), np.clip(v, 0, 1)
    return np.stack([(x0 + 1 + u * (x1 - x0 - 2)) / ATLAS, (y0 + 1 + v * (y1 - y0 - 2)) / ATLAS], -1)


def unweld_charts(V, N, F, names):
    """Split vertices shared by triangles of different charts; uv per vertex."""
    order = sorted(set(names))
    cid = np.array([order.index(n) for n in names])
    key = np.c_[F.reshape(-1), np.repeat(cid, 3)]
    uk, inv = np.unique(key, axis=0, return_inverse=True)
    inv = inv.reshape(-1)
    V2, N2 = V[uk[:, 0]], N[uk[:, 0]]
    T = np.zeros((len(uk), 2))
    for i, n in enumerate(order):
        m = uk[:, 1] == i
        T[m] = to_uv(n, V2[m])
    return V2, N2, T, inv.reshape(-1, 3)


class Shape:
    """What the painter needs to know about this GLB's airframe (lifted frame)."""

    def __init__(self, Vs):
        P = Vs + [0, OFF, 0]
        self.P = P
        fl = P[(np.abs(P[:, 0]) < 0.75) & (P[:, 1] > 0.3 + OFF) & (P[:, 1] < 0.85 + OFF)]
        self.zb = np.linspace(-ZR, ZR, 121)
        self.hw = np.array([np.abs(fl[np.abs(fl[:, 2] - z) < 0.04, 0]).max() if (np.abs(fl[:, 2] - z) < 0.04).any() else 0 for z in self.zb])
        mid = P[np.abs(P[:, 0]) < 0.08]
        self.top = np.array([mid[np.abs(mid[:, 2] - z) < 0.04, 1].max() if (np.abs(mid[:, 2] - z) < 0.04).any() else 0 for z in self.zb])
        self.bot = np.array([mid[np.abs(mid[:, 2] - z) < 0.04, 1].min() if (np.abs(mid[:, 2] - z) < 0.04).any() else 0 for z in self.zb])
        # wing / tail planform from the top-facing high points
        hi_ = P[P[:, 1] > 0.85 + OFF]
        self.xb = np.linspace(-XR, XR, 161)
        le, te = [], []
        for x in self.xb:
            s = hi_[(np.abs(hi_[:, 0] - x) < 0.03) & (hi_[:, 2] > -1.4)]
            le.append(s[:, 2].max() if len(s) else np.nan)
            te.append(s[:, 2].min() if len(s) else np.nan)
        self.le, self.te = np.array(le), np.array(te)
        tl = P[(P[:, 2] < -1.4)]
        self.tail_te = np.array([tl[np.abs(tl[:, 0] - x) < 0.03, 2].min() if (np.abs(tl[:, 0] - x) < 0.03).any() else np.nan for x in self.xb])
        self.xmax, self.xmin = P[:, 0].max(), P[:, 0].min()

    def at(self, arr, z):
        return np.interp(z, self.zb, arr)


def paint_atlas(S):
    img = Image.new("RGB", (ATLAS, ATLAS), tuple(int(c * 255) for c in GREY))
    dr = ImageDraw.Draw(img)
    col = lambda c: tuple(int(round(float(x) * 255)) for x in c)

    def pix(name, P):
        x0, y0, x1, y1 = CHARTS[name]
        u, v = chart_ab(name, np.asarray(P, float))
        return (x0 + 1 + u * (x1 - x0 - 2), y0 + 1 + v * (y1 - y0 - 2))

    def line(name, a, b, c=LINE, w=2):
        dr.line([pix(name, a), pix(name, b)], fill=col(c), width=w)

    def rect(name, a, b, outline=LINE, fill=None, w=2):
        (xa, ya), (xb, yb) = pix(name, a), pix(name, b)
        dr.rectangle([min(xa, xb), min(ya, yb), max(xa, xb), max(ya, yb)], outline=col(outline) if outline is not None else None,
                     fill=col(fill) if fill is not None else None, width=w)

    def poly(name, pts, outline=None, fill=None, w=2):
        dr.polygon([pix(name, p) for p in pts], outline=col(outline) if outline is not None else None,
                   fill=col(fill) if fill is not None else None, width=w)

    Y = lambda y: y + OFF
    frames = (2.05, DOOR_Z[1] + 0.02, DOOR_Z[0] - 0.02, -1.25, -1.95)
    # --- top and bottom: frames across the fuselage, nose bay, spine panels, wing and tail lines
    for name in ("top", "bot"):
        for z in frames:
            hw = S.at(S.hw, z) + 0.03
            line(name, (-hw, 0, z), (hw, 0, z))
        for sgn in (1, -1):
            xs = S.xb[(sgn * S.xb > 0.75) & (sgn * S.xb < np.abs(S.xmax if sgn > 0 else S.xmin) - 0.25)]
            pts = [(x, 0, te + 0.30 * (le - te)) for x, le, te in zip(xs, np.interp(xs, S.xb, S.le), np.interp(xs, S.xb, S.te)) if np.isfinite(le)]
            for p0, p1 in zip(pts[:-1], pts[1:]):
                line(name, p0, p1)                                     # flaperon hinge line
            for xk in (0.75, 1.9, 3.2):
                x = sgn * xk
                te = np.interp(x, S.xb, S.te)
                le = np.interp(x, S.xb, S.le)
                if np.isfinite(te):
                    line(name, (x, 0, te), (x, 0, te + 0.30 * (le - te)))
            x = sgn * 0.62                                             # wing root fairing
            line(name, (x, 0, np.interp(x, S.xb, S.te) - 0.05), (x, 0, np.interp(x, S.xb, S.le) + 0.05))
            xs = S.xb[(sgn * S.xb > 0.2) & np.isfinite(S.tail_te)]
            pts = [(x, 0, t + 0.16) for x, t in zip(xs, S.tail_te[(sgn * S.xb > 0.2) & np.isfinite(S.tail_te)])]
            for p0, p1 in zip(pts[:-1], pts[1:]):
                line(name, p0, p1)                                     # ruddervators
    hw = S.at(S.hw, 2.0)
    rect("top", (-0.55 * hw, 0, 2.35), (0.55 * hw, 0, 1.70))           # nose bay (interceptors)
    line("top", (0, 0, 2.35), (0, 0, 1.70), w=1)
    rect("top", (-0.12, 0, -0.85), (0.12, 0, -1.20))                   # spine access panels
    rect("top", (-0.10, 0, -1.40), (0.10, 0, -1.75))
    rect("bot", (-0.16, 0, 2.20), (0.16, 0, 2.62))                     # sensor / avionics hatch
    rect("bot", (-0.10, 0, NOSE_GEAR_Z - 0.25), (0.10, 0, NOSE_GEAR_Z + 0.20), fill=GREY * 0.85)
    rect("bot", (-0.18, 0, -0.80), (0.18, 0, -1.30))
    # --- fuselage flanks
    for name in ("sideL", "sideR"):
        for z in frames:
            line(name, (0, Y(0) + S.at(S.bot, z) - OFF + 0.02, z), (0, S.at(S.top, z) - 0.02, z))
        rect(name, (0, Y(DOOR_Y[0]) + 0.02, DOOR_Z[0] + 0.02), (0, Y(DOOR_Y[1]) - 0.02, DOOR_Z[1] - 0.02), outline=None, fill=BAY)   # inside the door edge: no sliver shows round it
        for z in np.linspace(DOOR_Z[0] + 0.25, DOOR_Z[1] - 0.25, 5):
            line(name, (0, Y(DOOR_Y[0]), z), (0, Y(DOOR_Y[1]), z), c=RIB)
        yb = Y(DOOR_Y[1]) - 0.05                                       # red stencil arrows (renders)
        zf = DOOR_Z[1] + 0.12
        poly(name, [(0, yb - 0.02, zf), (0, yb - 0.02, zf + 0.30), (0, yb - 0.05, zf + 0.30), (0, yb, zf + 0.40),
                    (0, yb + 0.05, zf + 0.30), (0, yb + 0.02, zf + 0.30), (0, yb + 0.02, zf)], outline=STENCIL_RED)
        za = 2.0
        ya = Y(0.42)
        poly(name, [(0, ya, za - 0.02), (0, ya + 0.16, za - 0.02), (0, ya + 0.16, za - 0.05), (0, ya + 0.24, za),
                    (0, ya + 0.16, za + 0.05), (0, ya + 0.16, za + 0.02), (0, ya, za + 0.02)], outline=STENCIL_RED)
        rect(name, (0, Y(0.0), 2.74), (0, Y(1.2), ZR), outline=None, fill=NOSE_DARK)   # dark nose panel
        for z0 in (-1.6, -2.3):                                        # small stencils on the tail cone
            rect(name, (0, Y(0.55), z0), (0, Y(0.58), z0 + 0.16), outline=None, fill=(0.18, 0.18, 0.19))
    # --- front: dark nose panel
    hw = S.at(S.hw, 2.6)
    rect("front", (-hw - 0.05, Y(-0.05), 0), (hw + 0.05, Y(1.1), 0), outline=None, fill=NOSE_DARK)
    # --- doors (own blocks: the skin behind them is the dark bay)
    for name in ("doorL", "doorR"):
        x0, y0, x1, y1 = CHARTS[name]
        dr.rectangle([x0 + 1, y0 + 1, x1 - 2, y1 - 2], outline=col(LINE), width=2)
        dr.line([(x0 + 8, y0 + 12), (x1 - 8, y0 + 12)], fill=col(LINE), width=2)               # hinge line
        for u in (0.12, 0.5, 0.88):                                                              # latches
            cx = x0 + u * (x1 - x0)
            dr.rectangle([cx - 10, y1 - 26, cx + 10, y1 - 10], outline=col(LINE), fill=col(GREY * 0.8), width=2)
        dr.rectangle([x0 + 0.68 * (x1 - x0), y0 + 70, x0 + 0.84 * (x1 - x0), y0 + 84], fill=col(STENCIL_RED))
        dr.rectangle([x0 + 0.12 * (x1 - x0), y0 + 70, x0 + 0.32 * (x1 - x0), y0 + 77], fill=col((0.2, 0.2, 0.21)))
    # wear: soft low-frequency tone (smooth, so the PNG stays small)
    A = np.asarray(img, float) / 255
    rng = np.random.default_rng(7)
    tone = gaussian_filter(rng.normal(size=(ATLAS // 4, ATLAS // 4)), 6)
    tone = np.kron(tone / np.abs(tone).max(), np.ones((4, 4)))
    A = np.clip(A * (1 + 0.05 * tone)[..., None], 0, 1)
    A[:16, :16] = 1.0                                                  # white block (untextured parts)
    Image.fromarray((A * 255 + 0.5).astype(np.uint8)).save(TEX, optimize=True)


# ---------------------------------------------------------------------------
# 6: doors, launchers, sensor, gear

def flank_x(Vs, side, z, y):
    """Skin |x| on one flank at (z, y): the outermost dense vertex nearby."""
    P = Vs[(side * Vs[:, 0] > 0.1) & (np.abs(Vs[:, 0]) < 0.8)]
    tree = cKDTree(P[:, [2, 1]])
    zz, yy = np.broadcast_arrays(z, y)
    out = np.zeros(zz.shape)
    for idx in np.ndindex(zz.shape):
        nb = tree.query_ball_point([zz[idx], yy[idx]], 0.035)
        out[idx] = np.abs(P[nb, 0]).max() if nb else np.nan
    return out


def build_door(Vs, k):
    side = 1 if k == 0 else -1
    z = np.linspace(DOOR_Z[0], DOOR_Z[1], 18)
    y = np.linspace(DOOR_Y[1], DOOR_Y[0], 8)
    Zg, Yg = np.meshgrid(z, y, indexing="ij")
    X = flank_x(Vs, side, Zg, Yg)
    X = np.where(np.isfinite(X), X, np.nanmedian(X))
    X = gaussian_filter(X, 0.8, mode="nearest") + 0.012
    P = np.stack([side * X, Yg + OFF, Zg], -1)
    name = "doorL" if side > 0 else "doorR"
    m = tp.Mesh(WHITE_UV)
    m.grid(P, to_uv(name, P), (1, 1, 1), np.array([side, 0, 0]))
    h0, h1 = P[0, 0], P[-1, 0]           # top edge, aft and fore
    hinge = (h0 + h1) / 2
    axis = (h1 - h0) / np.linalg.norm(h1 - h0)
    if side < 0:
        axis = -axis                      # positive angle lifts the lower edge outboard on both sides
    return m, hinge, axis


def belly(Vs, z):
    s = Vs[(np.abs(Vs[:, 0]) < 0.06) & (np.abs(Vs[:, 2] - z) < 0.04)]
    return float(s[:, 1].min())


def r4(a):
    return [round(float(x), 4) for x in a]


# ---------------------------------------------------------------------------

def main():
    V, F = load_glb(SRC)
    print(f"  source: {len(V)} vertices, {len(F)} triangles")
    L = orient(V)
    props = find_props(L)
    rest = F
    prop_F = []
    for p in props:
        pf, rest = split(rest, p["sel"])
        prop_F.append(pf)
    # blade stubs the cut leaves standing on the nacelles
    for p in props:
        h = p["hub"]
        stub = (np.abs(L[:, 0] - h[0]) < 0.35) & (np.abs(L[:, 1] - h[1]) > 0.30) & (L[:, 2] > h[2] - 0.40)
        rest = rest[~stub[rest].any(1)]
    air_V = L[np.unique(rest)]
    span = air_V[:, 0].max() - air_V[:, 0].min()
    k = SPAN_M / span
    centre = np.array([0.0, air_V[:, 1].min(), (air_V[:, 2].max() + air_V[:, 2].min()) / 2])   # x 0: the symmetry plane
    M = (L - centre) * k
    print(f"  scale: {k:.3f} m per unit, length {np.ptp(air_V[:, 2]) * k:.2f} m")

    aV, aF, Vs = simplify(M, rest, PRE_TRIS, AIRFRAME_TRIS)
    aV = aV + [0, OFF, 0]
    S = Shape(Vs)
    # nav lights on the wingtips (vertex colour; the atlas is multiplied in)
    V2, N2, F2, src = qem.crease_normals(aV, aF, CREASE_DEG)
    fn = np.cross(V2[F2[:, 1]] - V2[F2[:, 0]], V2[F2[:, 2]] - V2[F2[:, 0]])
    names = chart_of(V2[F2].mean(1), fn)
    V3, N3, T3, F3 = unweld_charts(V2, N2, F2, names)
    C3 = np.ones((len(V3), 3))
    C3[V3[:, 0] > V3[:, 0].max() - 0.07] = PAINT_PORT      # +x = port (left)
    C3[V3[:, 0] < V3[:, 0].min() + 0.07] = PAINT_STBD
    air = tp.Mesh(WHITE_UV)
    air.add(V3, N3, T3, C3, F3)

    # retractable gear: one part per leg about its fold pivot (lifted frame)
    axle = -OFF + tp.WHEEL_R
    nb = belly(Vs, NOSE_GEAR_Z)
    mb = belly(Vs, MAIN_GEAR_Z)
    legs = [((0, nb + 0.04, NOSE_GEAR_Z), (0, axle, NOSE_GEAR_Z), 0.05)]
    legs += [((sd * 0.24, mb + 0.07, MAIN_GEAR_Z), (sd * 0.38, axle, MAIN_GEAR_Z), 0.06) for sd in (1, -1)]
    gear = []
    for att, wheel, width in legs:
        gm = tp.gear_leg(att, wheel, width, WHITE_UV)
        gear.append({"pivot": r4(np.asarray(att) + [0, OFF, 0]), "fold": [1.0, 0.0, 0.0], **tp.pack(gm)})
    # sensor neck (part of the airframe, untextured)
    ext = tp.Mesh(WHITE_UV)
    sb = belly(Vs, SENSOR_Z)
    mount = np.array([0.0, sb - 0.03, SENSOR_Z])
    ext.cyl((0, sb + 0.05, SENSOR_Z), mount, 0.065, 12, tp.DARK)
    eV, eN, eT, eC, eF = ext.done()
    air.add(eV + [0, OFF, 0], eN, eT, eC, eF)

    out = {
        "_note": "Thunder VTOL UAV (tools/thunder_mesh.py: image-to-3D GLB, smoothed, quadric-decimated, box-projected UV atlas; doors, launchers, sensor and gear from tools/thunder_parts.py). Frame 'thunder': metres, +z to the nose, +y up, +x left wing, y 0 under the wheels. glTF winding. col = sRGB 0-1 per vertex times the atlas at uv. Props: about their hub, spin axis +z (forward flight); the game tilts them up for hover.",
        "frame": "thunder",
        "span_m": SPAN_M,
        "texture": TEX_REL,
        "airframe": tp.pack(air),
        "props": [],
        "doors": [],
        "launchers": [],
        "bays": [],
        "gear": gear,
    }
    tris = tp.ntris(air)
    for p, pf in zip(props, prop_F):
        hub = (p["hub"] - centre) * k + [0, OFF, 0]
        pV, pF, _ = simplify(M + [0, OFF, 0], pf, 30000, PROP_TRIS, smooth=2)
        pV2, pN2, pF2, _ = qem.crease_normals(pV, pF, CREASE_DEG)
        r = np.hypot(pV2[:, 0] - hub[0], pV2[:, 1] - hub[1])
        pC = np.where((r > 0.92 * r.max())[:, None], np.array(PAINT_TIP), np.array(PAINT_PROP))
        pm = tp.Mesh(WHITE_UV)
        pm.add(pV2, pN2, None, pC, pF2)
        tris += tp.ntris(pm)
        out["props"].append({"hub": r4(hub), "side": p["side"], "spin": p["side"], **tp.pack(pm, hub)})

    for kd in (0, 1):
        dm, hinge, axis = build_door(Vs, kd)
        tris += tp.ntris(dm)
        out["doors"].append({"side": 1 if kd == 0 else -1, "hinge": r4(hinge), "axis": [round(float(a), 5) for a in axis], **tp.pack(dm, hinge)})
    zc = (DOOR_Z[0] + DOOR_Z[1]) / 2
    yl = DOOR_Y[1] - 0.17 + OFF
    for side in (1, -1):
        lm = tp.launcher(side, SLOTS, WHITE_UV)
        tris += tp.ntris(lm)
        stow = np.array([side * (LAUNCH_X - LAUNCH_OUT), yl, zc])
        slide = np.array([side * LAUNCH_OUT, -0.02, 0.0])
        out["launchers"].append({"side": side, "origin": r4(stow), "out": r4(slide),
                                 "rounds": [r4((side * sl, tp.ROUND_DY, 0.0)) for sl in SLOTS], **tp.pack(lm)})
    for i in range(4):                     # fired L-outer, R-outer, L-inner, R-inner
        side = 1 if i % 2 == 0 else -1
        out["bays"].append(r4((side * (LAUNCH_X + SLOTS[i // 2]), yl - 0.02 + tp.ROUND_DY, zc)))
    hf = tp.hellfire(WHITE_UV)
    out["hellfire"] = tp.pack(hf)
    yoke, ball = tp.sensor(WHITE_UV)
    out["sensor"] = {"mount": r4(mount + [0, OFF, 0]), "pitch_at": list(tp.PITCH_AT), "yoke": tp.pack(yoke), "ball": tp.pack(ball)}
    tris += tp.ntris(yoke) + tp.ntris(ball) + 4 * tp.ntris(hf)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(out, separators=(",", ":")))
    paint_atlas(S)
    print(f"  airframe {tp.ntris(air)} triangles, {tris} with every part")
    print(f"  wrote {OUT.relative_to(ROOT)} ({OUT.stat().st_size // 1024} KB), {TEX.relative_to(ROOT)} ({TEX.stat().st_size // 1024} KB)")
    print("  next: python -I tools/thunder_photo.py --check")


if __name__ == "__main__":
    main()
