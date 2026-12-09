"""Small hand-built parts for the Thunder model (tools/thunder_mesh.py): mesh
assembly helpers and the parts the image-to-3D mesh does not have, namely
the Hellfire launchers, a Hellfire round, the EO/IR gimbal (yoke + ball) and
the landing gear. Frame and winding as tools/thunder_mesh.py: metres, +z to
the nose, +y up, +x left; glTF (counter-clockwise from outside).
"""
import numpy as np

# paint, sRGB 0-1 (docs/thunder-model-research.md)
DARK = (0.20, 0.21, 0.22)
TYRE = (0.07, 0.07, 0.07)
GLASS = (0.03, 0.045, 0.07)
NOSE = (0.07, 0.07, 0.08)
HF_BODY = (0.34, 0.35, 0.25)
HF_BAND = (0.80, 0.66, 0.12)
BALL = (0.30, 0.31, 0.32)


def vnormals(V, F, fallback):
    fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    N = np.zeros_like(V)
    for k in range(3):
        np.add.at(N, F[:, k], fn)
    bad = np.linalg.norm(N, axis=1) < 1e-12
    N[bad] = fallback[bad]
    return N / np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]


class Mesh:
    """Accumulates parts: positions, normals, uv, sRGB colours, triangles."""

    def __init__(self, white_uv=(0.0, 0.0)):
        self.V, self.N, self.T, self.C, self.F = [], [], [], [], []
        self.n = 0
        self.white = np.asarray(white_uv, float)

    def add(self, V, N, T, C, F):
        V = np.asarray(V, float).reshape(-1, 3)
        Ca = np.asarray(C, float)
        C = np.broadcast_to(Ca, V.shape) if Ca.ndim == 1 else Ca.reshape(-1, 3)
        T = np.broadcast_to(self.white, (len(V), 2)) if T is None else np.asarray(T, float).reshape(-1, 2)
        F = np.asarray(F, np.int64).reshape(-1, 3)
        fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
        F = F[np.linalg.norm(fn, axis=1) > 1e-12]
        self.V.append(V)
        self.N.append(np.asarray(N, float).reshape(-1, 3))
        self.T.append(T)
        self.C.append(C)
        self.F.append(F + self.n)
        self.n += len(V)

    def grid(self, P, T, C, hint):
        """P (nu, nv, 3) -> quads; winding and smooth normals point along hint."""
        nu, nv = P.shape[:2]
        idx = np.arange(nu * nv).reshape(nu, nv)
        a, b, c, d = idx[:-1, :-1], idx[1:, :-1], idx[1:, 1:], idx[:-1, 1:]
        F = np.concatenate([np.stack([a, b, c], -1).reshape(-1, 3), np.stack([a, c, d], -1).reshape(-1, 3)])
        V = P.reshape(-1, 3)
        H = np.broadcast_to(np.asarray(hint, float), P.shape).reshape(-1, 3)
        fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
        if (fn * H[F].mean(1)).sum() < 0:
            F = F[:, [0, 2, 1]]
        Cc = np.asarray(C, float)
        self.add(V, vnormals(V, F, H), None if T is None else T.reshape(-1, 2), Cc if Cc.ndim == 1 else Cc.reshape(-1, 3), F)

    def fan(self, loop, centre, normal, C):
        loop = np.asarray(loop, float)
        V = np.vstack([centre, loop])
        n = len(loop)
        F = np.array([[0, 1 + i, 1 + (i + 1) % n] for i in range(n)])
        fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
        if (fn @ np.asarray(normal, float)).sum() < 0:
            F = F[:, [0, 2, 1]]
        N = np.tile(np.asarray(normal, float) / np.linalg.norm(normal), (len(V), 1))
        self.add(V, N, None, C, F)

    def lathe(self, prof, nseg, C):
        """Surface of revolution about +z: prof [(z, r)]."""
        prof = np.asarray(prof, float)
        a = np.linspace(0, 2 * np.pi, nseg + 1)
        P = np.stack([prof[:, 1, None] * np.cos(a)[None], prof[:, 1, None] * np.sin(a)[None],
                      np.broadcast_to(prof[:, 0, None], (len(prof), nseg + 1))], -1)
        H = P * np.array([1, 1, 0]) + np.array([0, 0, 1e-3])
        self.grid(P, None, C, H)

    def cyl(self, p0, p1, r, nseg, C, caps=True):
        p0, p1 = np.asarray(p0, float), np.asarray(p1, float)
        ax = p1 - p0
        ax /= np.linalg.norm(ax)
        t = np.cross(ax, [0, 1, 0] if abs(ax[1]) < 0.9 else [1, 0, 0])
        t /= np.linalg.norm(t)
        b = np.cross(ax, t)
        a = np.linspace(0, 2 * np.pi, nseg + 1)
        ring = np.cos(a)[:, None] * t + np.sin(a)[:, None] * b
        self.grid(np.stack([p0 + r * ring, p1 + r * ring]), None, C, np.stack([ring, ring]))
        if caps:
            self.fan(p0 + r * ring[:-1], p0, -ax, C)
            self.fan(p1 + r * ring[:-1], p1, ax, C)

    def box(self, lo, hi, C):
        lo, hi = np.asarray(lo, float), np.asarray(hi, float)
        for ax in range(3):
            for s in (0, 1):
                n = np.zeros(3)
                n[ax] = 1 if s else -1
                u, v = [k for k in range(3) if k != ax]
                q = []
                for a, b in ((0, 0), (1, 0), (1, 1), (0, 1)):
                    p = lo.copy()
                    p[ax] = hi[ax] if s else lo[ax]
                    p[u] = hi[u] if a else lo[u]
                    p[v] = hi[v] if b else lo[v]
                    q.append(p)
                F = np.array([[0, 1, 2], [0, 2, 3]])
                V = np.array(q)
                if np.cross(V[1] - V[0], V[2] - V[0]) @ n < 0:
                    F = F[:, [0, 2, 1]]
                self.add(V, np.tile(n, (4, 1)), None, C, F)

    def done(self):
        return (np.vstack(self.V), np.vstack(self.N), np.vstack(self.T), np.vstack(self.C), np.vstack(self.F))


def pack(m, origin=(0, 0, 0)):
    V, N, T, C, F = m.done() if isinstance(m, Mesh) else m
    r = lambda a, k=4: [round(float(x), k) for x in np.asarray(a).reshape(-1)]
    return {"pos": r(np.asarray(V) - np.asarray(origin)), "nrm": r(N, 3), "col": r(np.clip(C, 0, 1), 3), "uv": r(T, 5),
            "idx": [int(i) for i in np.asarray(F).reshape(-1)]}


def ntris(m):
    return len(m.done()[4])


def launcher(side, slots, white):
    """Beam + one rail per slot, about the beam's inboard end; the rounds hang
    0.19 m under the beam at x = side * slot."""
    m = Mesh(white)
    m.box((min(0, side * (max(slots) + 0.17)), -0.03, -0.55), (max(0, side * (max(slots) + 0.17)), 0.03, 0.55), DARK)
    for sl in slots:
        x = side * sl
        m.box((x - 0.03, -0.10, -0.45), (x + 0.03, -0.03, 0.45), DARK)
    return m


ROUND_DY = -0.19


def hellfire(white):
    """AGM-114: 1.63 m, 0.178 m across; olive body, yellow HE band, dark seeker."""
    m = Mesh(white)
    m.lathe([(0.815, 0.0), (0.80, 0.03), (0.74, 0.062), (0.64, 0.084), (0.55, 0.089)], 12, NOSE)
    m.lathe([(0.55, 0.089), (0.46, 0.089)], 12, HF_BAND)
    m.lathe([(0.46, 0.089), (-0.80, 0.089), (-0.815, 0.07), (-0.815, 0.0)], 12, HF_BODY)
    for k in range(4):
        a = k * np.pi / 2 + np.pi / 4
        d = np.array([np.cos(a), np.sin(a), 0])
        nrm = np.cross(d, [0, 0, 1])
        for z0, z1, span in ((0.10, 0.36, 0.10), (-0.80, -0.62, 0.09)):
            q = np.array([d * 0.085 + [0, 0, z0], d * 0.085 + [0, 0, z1], d * (0.085 + span) + [0, 0, z1 - 0.04], d * (0.085 + span) + [0, 0, z0]])
            m.add(q, np.tile(nrm, (4, 1)), None, HF_BODY, [[0, 1, 2], [0, 2, 3]])
    return m


PITCH_AT = (0.0, -0.10, 0.0)


def sensor(white):
    """EO/IR gimbal: the yoke yaws about the mount (+y); the ball pitches
    about x at PITCH_AT and looks along +z (two windows)."""
    yoke = Mesh(white)
    yoke.cyl((0, 0.0, 0), (0, -0.035, 0), 0.065, 14, DARK)
    for s in (1, -1):
        yoke.box((s * 0.075 - 0.009, -0.13, -0.04), (s * 0.075 + 0.009, -0.025, 0.04), DARK)
    ball = Mesh(white)
    th = np.linspace(0, np.pi, 13)
    ph = np.linspace(0, 2 * np.pi, 21)
    D = np.stack([np.cos(th)[:, None] * np.ones_like(ph)[None], np.sin(th)[:, None] * np.cos(ph)[None], np.sin(th)[:, None] * np.sin(ph)[None]], -1)
    C = np.tile(np.array(BALL), D.shape[:2] + (1,))
    for c, cosr in (((-0.20, 0.02, 0.98), 0.90), ((0.55, 0.05, 0.83), 0.975)):
        cv = np.asarray(c) / np.linalg.norm(c)
        C[(D @ cv) > cosr] = GLASS
    ball.grid(D * 0.082, None, C, D)
    return yoke, ball


WHEEL_R = 0.075


def gear_leg(att, wheel, width, white):
    """One retractable leg: a strut from att (its fold pivot) to the wheel
    centre and a wheel across x, as a mesh about att. The game folds it aft
    about +x into the belly (lib/thunder_body.gd _pose_gear)."""
    m = Mesh(white)
    d = np.asarray(wheel, float) - np.asarray(att, float)
    m.cyl((0, 0, 0), d, 0.02, 8, DARK, caps=False)
    hw = np.array([width / 2, 0, 0])
    m.cyl(d - hw, d + hw, WHEEL_R, 12, TYRE)
    return m
