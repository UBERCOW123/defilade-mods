"""Mesh clean-up for image-to-3D meshes: Taubin smoothing, quadric-error
edge-collapse decimation (Garland & Heckbert), and crease-aware normals.
numpy + scipy only (no mesh libraries in this repo's Python).

    from qem import taubin, decimate, crease_normals
    V = taubin(V, F, 8)              # takes the AI-mesh lumps off, keeps size
    V, F = decimate(V, F, 16000)     # keeps curvature, unlike vertex clustering
    V, N, F, src = crease_normals(V, F, 45)   # smooth inside, sharp over 45 degrees
"""
import heapq

import numpy as np
import scipy.sparse as sp


def _faces_ok(F):
    return F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 2] != F[:, 0])]


def taubin(V, F, iters=8, lam=0.5, mu=-0.53):
    """Smoothing without shrinkage (Taubin 1995), umbrella weights."""
    n = len(V)
    i = np.r_[F[:, 0], F[:, 1], F[:, 2], F[:, 1], F[:, 2], F[:, 0]]
    j = np.r_[F[:, 1], F[:, 2], F[:, 0], F[:, 0], F[:, 1], F[:, 2]]
    A = sp.coo_matrix((np.ones(len(i)), (i, j)), shape=(n, n)).tocsr()
    A.data[:] = 1.0
    deg = np.asarray(A.sum(1)).reshape(-1)
    deg[deg == 0] = 1
    W = sp.diags(1 / deg) @ A
    V = V.copy()
    for _ in range(iters):
        V = V + lam * (W @ V - V)
        V = V + mu * (W @ V - V)
    return V


def _plane_quadrics(V, F):
    t = V[F]
    n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    a = np.linalg.norm(n, axis=1)
    n = n / np.maximum(a, 1e-15)[:, None]
    p = np.c_[n, -(n * t[:, 0]).sum(1)]
    return (a / 2)[:, None, None] * p[:, :, None] * p[:, None, :]


def decimate(V, F, target, boundary_w=50.0, max_flip_cos=0.2, verbose=True):
    """Edge collapse to `target` triangles by quadric error. Collapses that
    flip a face, make a sliver or break the link condition are refused."""
    V = np.asarray(V, float).copy()
    F = _faces_ok(np.asarray(F, np.int64).copy())
    nv, nf = len(V), len(F)
    Q = np.zeros((nv, 4, 4))
    K = _plane_quadrics(V, F)
    for k in range(3):
        np.add.at(Q, F[:, k], K)
    # boundary edges: a plane through the edge, square to its face
    E = np.sort(np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]], 1)
    fid = np.r_[np.arange(nf), np.arange(nf), np.arange(nf)]
    _, inv, cnt = np.unique(E, axis=0, return_inverse=True, return_counts=True)
    bnd = cnt[inv.reshape(-1)] == 1
    if bnd.any():
        be, bf = E[bnd], fid[bnd]
        t = V[F[bf]]
        fn = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
        fn /= np.maximum(np.linalg.norm(fn, axis=1), 1e-15)[:, None]
        ed = V[be[:, 1]] - V[be[:, 0]]
        el = np.linalg.norm(ed, axis=1)
        m = np.cross(ed, fn)
        m /= np.maximum(np.linalg.norm(m, axis=1), 1e-15)[:, None]
        p = np.c_[m, -(m * V[be[:, 0]]).sum(1)]
        Kb = (boundary_w * el ** 2)[:, None, None] * p[:, :, None] * p[:, None, :]
        np.add.at(Q, be[:, 0], Kb)
        np.add.at(Q, be[:, 1], Kb)

    vf = [set() for _ in range(nv)]
    for fi, f in enumerate(F.tolist()):
        for v in f:
            vf[v].add(fi)
    Fl = F.tolist()
    alive = np.ones(nf, bool)
    nalive = nf
    ver = np.zeros(nv, np.int64)

    def best(a, b):
        Qs = Q[a] + Q[b]
        A = Qs[:3, :3]
        try:
            if np.linalg.cond(A) < 1e7:
                x = np.linalg.solve(A, -Qs[:3, 3])
                # stay near the edge: a far optimum on near-flat patches is noise
                mid = (V[a] + V[b]) / 2
                if np.linalg.norm(x - mid) < 2.0 * np.linalg.norm(V[a] - V[b]) + 1e-9:
                    h = np.r_[x, 1.0]
                    return float(h @ Qs @ h), x
        except np.linalg.LinAlgError:
            pass
        bestc, bestx = None, None
        for x in (V[a], V[b], (V[a] + V[b]) / 2):
            h = np.r_[x, 1.0]
            c = float(h @ Qs @ h)
            if bestc is None or c < bestc:
                bestc, bestx = c, x.copy()
        return bestc, bestx

    def nbrs(a):
        s = set()
        for fi in vf[a]:
            s.update(Fl[fi])
        s.discard(a)
        return s

    heap = []
    for a, b in np.unique(E, axis=0).tolist():
        c, x = best(a, b)
        heap.append((c, a, b, 0, 0))
    heapq.heapify(heap)

    refused = 0
    while nalive > target and heap:
        c, a, b, va, vb = heapq.heappop(heap)
        if ver[a] != va or ver[b] != vb or not vf[a] or not vf[b]:
            continue
        shared = vf[a] & vf[b]
        if not shared:
            continue
        na, nb = nbrs(a), nbrs(b)
        if len((na & nb) - {a, b}) != len(shared):
            refused += 1
            continue
        _, x = best(a, b)
        rest = list((vf[a] | vf[b]) - shared)
        if rest:
            T = np.array([Fl[fi] for fi in rest])
            P0 = V[T]
            P1 = P0.copy()
            P1[(T == a) | (T == b)] = x
            n0 = np.cross(P0[:, 1] - P0[:, 0], P0[:, 2] - P0[:, 0])
            n1 = np.cross(P1[:, 1] - P1[:, 0], P1[:, 2] - P1[:, 0])
            l0 = np.linalg.norm(n0, axis=1)
            l1 = np.linalg.norm(n1, axis=1)
            cosv = (n0 * n1).sum(1) / np.maximum(l0 * l1, 1e-20)
            # sliver: area tiny for its longest edge
            e = np.stack([P1[:, 1] - P1[:, 0], P1[:, 2] - P1[:, 1], P1[:, 0] - P1[:, 2]], 1)
            emax = np.linalg.norm(e, axis=2).max(1)
            thin = l1 / np.maximum(emax ** 2, 1e-20) < 0.02
            if (cosv < max_flip_cos).any() or (thin & (l0 / np.maximum(emax ** 2, 1e-20) >= 0.02)).any():
                refused += 1
                continue
        # collapse b into a
        V[a] = x
        Q[a] += Q[b]
        for fi in shared:
            alive[fi] = False
            nalive -= 1
            for v in Fl[fi]:
                if v != a and v != b:
                    vf[v].discard(fi)
        vf[a] -= shared
        for fi in vf[b] - shared:
            f = Fl[fi]
            f[f.index(b)] = a
            vf[a].add(fi)
        vf[b] = set()
        ver[a] += 1
        ver[b] += 1
        for n in nbrs(a):
            cc, _ = best(a, n)
            lo_, hi_ = (a, n) if a < n else (n, a)
            heapq.heappush(heap, (cc, lo_, hi_, ver[lo_], ver[hi_]))
    F2 = np.array([Fl[i] for i in np.flatnonzero(alive)], np.int64)
    F2 = _faces_ok(F2)
    used = np.unique(F2)
    remap = -np.ones(nv, np.int64)
    remap[used] = np.arange(len(used))
    if verbose:
        print(f"  qem: {nf} -> {len(F2)} triangles, {len(used)} vertices ({refused} collapses refused)")
    return V[used], remap[F2]


def crease_normals(V, F, crease_deg=45.0):
    """Per-corner normals: the area-weighted mean of the faces round the
    vertex that lie within crease_deg of this face; then corners with the
    same vertex and normal are welded. Returns V', N', F', src (V' = V[src])."""
    t = V[F]
    fn = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    fu = fn / np.maximum(np.linalg.norm(fn, axis=1), 1e-15)[:, None]
    cos_c = np.cos(np.radians(crease_deg))
    nf = len(F)
    corner_v = F.reshape(-1)
    corner_f = np.repeat(np.arange(nf), 3)
    order = np.argsort(corner_v, kind="stable")
    cv, cf = corner_v[order], corner_f[order]
    starts = np.r_[0, np.flatnonzero(np.diff(cv)) + 1, len(cv)]
    CN = np.zeros((nf * 3, 3))
    for s, e in zip(starts[:-1], starts[1:]):
        fs = cf[s:e]
        U = fu[fs]
        Wn = fn[fs]
        M = (U @ U.T) >= cos_c
        Nn = M.astype(float) @ Wn
        Nn /= np.maximum(np.linalg.norm(Nn, axis=1), 1e-15)[:, None]
        CN[order[s:e]] = Nn
    key = np.c_[corner_v, np.round(CN * 64).astype(np.int64)]
    uk, inv = np.unique(key, axis=0, return_inverse=True)
    inv = inv.reshape(-1)
    nn = len(uk)
    Nout = np.zeros((nn, 3))
    np.add.at(Nout, inv, CN)
    Nout /= np.maximum(np.linalg.norm(Nout, axis=1), 1e-15)[:, None]
    src = np.zeros(nn, np.int64)
    src[inv] = corner_v
    return V[src], Nout, inv.reshape(-1, 3), src
