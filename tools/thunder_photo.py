"""The Thunder's two pictures, both rendered from its model:

  art/thunder_photo.png  unit-card photo, like the game's hull photos
                         (hull_card.gd PHOTO 160 x 104, here at 2x: 320 x 208):
                         nose to the left as the Apache's
  art/thunder_card.png   buy-card art, like the game's vehicle buy art
                         (512 x 424 RGBA, the vehicle across the middle band,
                         y ~106..342 for the Apache, nose to the right, warm
                         light): the buy card (balance.json thunder.card_art)

Reads mods/future_soldier/models/thunder.json and its atlas (made by
tools/thunder_build.py): every part in its rest pose (props forward, doors
shut, sensor ball looking ahead and down). Z-buffered, textured, smooth
shaded, supersampled. Re-run after any change to the model; both files are
overwritten.

usage: python -I tools/thunder_photo.py           the two pictures
       python -I tools/thunder_photo.py --check   + art/skin_work/thunder/thunder_views.png
                                                    (top, side, front, quarter, hover with bays open)
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MOD = os.path.join(ROOT, "mods", "future_soldier")
SRC = os.path.join(MOD, "models", "thunder.json")
OUT = os.path.join(MOD, "art", "thunder_photo.png")
CARD_OUT = os.path.join(MOD, "art", "thunder_card.png")
CHECK_OUT = os.path.join(ROOT, "art", "skin_work", "thunder", "thunder_views.png")
W, H = 320, 208
CARD_W, CARD_H = 512, 424
CARD_BOX = (14, 104, 498, 344)   # x0, y0, x1, y1 the model is fitted into (the Apache's band)
CARD_GRADE = np.array([1.06, 1.0, 0.86])
CARD_YAW = math.radians(58)      # nose to the right and towards us, as the Apache's buy art
CARD_PITCH = math.radians(12)   # the game's buy art is lit warm (Apache mean RGB 108, 102, 88)
SS = 3
PAD = 10
YAW = math.radians(-62)    # nose to the left and a little towards us
PITCH = math.radians(16)   # looking down a little
LIGHT = np.array([-0.45, 0.8, 0.4])
AMBIENT = 0.42
DOOR_OPEN_RAD = 1.65       # balance.json thunder.door_open_rad


def srgb_to_lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def lin_to_srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def part(d, xf=None):
    P = np.array(d["pos"], float).reshape(-1, 3)
    N = np.array(d["nrm"], float).reshape(-1, 3)
    C = np.array(d["col"], float).reshape(-1, 3)
    T = np.array(d["uv"], float).reshape(-1, 2) if "uv" in d else np.full((len(P), 2), 0.005)
    F = np.array(d["idx"], int).reshape(-1, 3)
    if xf is not None:
        R, t = xf
        P = P @ R.T + t
        N = N @ R.T
    return P, N, C, T, F


def rot(axis, a):
    axis = np.asarray(axis, float) / np.linalg.norm(axis)
    x, y, z = axis
    c, s = math.cos(a), math.sin(a)
    C = 1 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s],
                     [y * x * C + z * s, c + y * y * C, y * z * C - x * s],
                     [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])


def assemble(d, nacelle=0.0, door=0.0, slide=0.0, sensor=(0.0, 0.35), gear=1.0):
    """Every part in model space, posed as lib/thunder_body.gd poses them.
    nacelle 0 props forward .. 1 props up; door / slide 0..1 (bays);
    sensor (yaw, pitch; pitch + looks down)."""
    parts = [part(d["airframe"])]
    for pr in d["props"]:
        hub = np.array(pr["hub"])
        back = float(pr.get("pivot_back", 0.0))
        pivot = hub - [0, 0, back]
        R = rot([1, 0, 0], -math.pi / 2 * nacelle)
        t = pivot + R @ np.array([0, 0, back])
        parts.append(part(pr, (R, t)))
        if "pod" in pr:
            parts.append(part(pr["pod"], (R, t)))
    for dr in d.get("doors", []):
        R = rot(dr["axis"], DOOR_OPEN_RAD * door)
        parts.append(part(dr, (R, np.array(dr["hinge"]))))
    if slide > 0:
        for ln in d.get("launchers", []):
            o = np.array(ln["origin"]) + np.array(ln["out"]) * slide
            parts.append(part(ln, (np.eye(3), o)))
            for r in ln["rounds"]:
                parts.append(part(d["hellfire"], (np.eye(3), o + np.array(r))))
    for g in d.get("gear", []):
        if gear > 0.02:
            parts.append(part(g, (rot([1, 0, 0], 1.75 * (1 - gear)), np.array(g["pivot"]))))
    s = d.get("sensor")
    if s:
        m = np.array(s["mount"])
        Ry = rot([0, 1, 0], sensor[0])
        parts.append(part(s["yoke"], (Ry, m)))
        Rp = Ry @ rot([1, 0, 0], sensor[1])
        parts.append(part(s["ball"], (Rp, m + Ry @ np.array(s["pitch_at"]))))
    return parts


def load_atlas(d):
    p = os.path.join(MOD, d.get("texture", ""))
    if d.get("texture") and os.path.exists(p):
        return srgb_to_lin(np.asarray(Image.open(p).convert("RGB"), float) / 255)
    return None


def render(d, w, h, box, grade=None, yaw=YAW, pitch=PITCH, parts=None, atlas=None, bg=(0, 0, 0, 0)):
    """The model fitted into box (x0, y0, x1, y1) of a w x h image."""
    if parts is None:
        parts = assemble(d)
    cy, sy = math.cos(yaw), math.sin(yaw)
    cp, sp = math.cos(pitch), math.sin(pitch)
    Ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rx = np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]])
    R = Rx @ Ry
    light = LIGHT / np.linalg.norm(LIGHT)
    P = np.vstack([p[0] for p in parts]) @ R.T
    N = np.vstack([p[1] for p in parts]) @ R.T
    C = srgb_to_lin(np.vstack([p[2] for p in parts]))
    T = np.vstack([p[3] for p in parts])
    F, n0 = [], 0
    for p in parts:
        F.append(p[4] + n0)
        n0 += len(p[0])
    F = np.vstack(F)
    lo, hi = P[:, :2].min(0), P[:, :2].max(0)
    bx0, by0, bx1, by1 = box
    k = min((bx1 - bx0) / (hi[0] - lo[0]), (by1 - by0) / (hi[1] - lo[1])) * SS
    mid = (lo + hi) / 2
    cx, cyy = (bx0 + bx1) / 2 * SS, (by0 + by1) / 2 * SS
    X = (P[:, 0] - mid[0]) * k + cx
    Y = (mid[1] - P[:, 1]) * k + cyy
    Z = P[:, 2]                      # larger z is nearer the camera
    WW, HH = w * SS, h * SS
    zbuf = np.full((HH, WW), -np.inf)
    out = np.zeros((HH, WW, 3))
    alpha = np.zeros((HH, WW))
    ah, aw = (atlas.shape[:2] if atlas is not None else (1, 1))
    for f in F:
        xs, ys = X[f], Y[f]
        x0, x1 = int(max(0, math.floor(xs.min()))), int(min(WW - 1, math.ceil(xs.max())))
        y0, y1 = int(max(0, math.floor(ys.min()))), int(min(HH - 1, math.ceil(ys.max())))
        if x1 < x0 or y1 < y0:
            continue
        den = (ys[1] - ys[2]) * (xs[0] - xs[2]) + (xs[2] - xs[1]) * (ys[0] - ys[2])
        if abs(den) < 1e-9:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        l0 = ((ys[1] - ys[2]) * (gx - xs[2]) + (xs[2] - xs[1]) * (gy - ys[2])) / den
        l1 = ((ys[2] - ys[0]) * (gx - xs[2]) + (xs[0] - xs[2]) * (gy - ys[2])) / den
        l2 = 1 - l0 - l1
        inside = (l0 >= -1e-6) & (l1 >= -1e-6) & (l2 >= -1e-6)
        if not inside.any():
            continue
        z = l0 * Z[f[0]] + l1 * Z[f[1]] + l2 * Z[f[2]]
        sub = zbuf[y0:y1 + 1, x0:x1 + 1]
        m = inside & (z > sub)
        if not m.any():
            continue
        L = np.stack([l0[m], l1[m], l2[m]], -1)
        n = L @ N[f]
        n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]
        n[n[:, 2] < 0] *= -1                       # two-sided: face the camera
        lit = AMBIENT + (1 - AMBIENT) * np.clip(n @ light, 0, None)
        col = L @ C[f]
        if atlas is not None:
            uv = L @ T[f]
            tx = np.clip((uv[:, 0] * aw).astype(int), 0, aw - 1)
            ty = np.clip((uv[:, 1] * ah).astype(int), 0, ah - 1)
            col = col * atlas[ty, tx]
        col = col * lit[:, None]
        if grade is not None:
            col = col * grade
        sub[m] = z[m]
        out[y0:y1 + 1, x0:x1 + 1][m] = col
        alpha[y0:y1 + 1, x0:x1 + 1][m] = 1
    rgb = lin_to_srgb(out)
    if bg[3] > 0:
        b = np.array(bg[:3], float) / 255
        rgb = rgb * alpha[..., None] + b * (1 - alpha[..., None])
        a = np.ones_like(alpha)
    else:
        a = alpha
    img = Image.fromarray((np.dstack([rgb, a]) * 255 + 0.5).astype(np.uint8), "RGBA")
    return img.resize((w, h), Image.LANCZOS)


def main():
    d = json.load(open(SRC))
    atlas = load_atlas(d)
    img = render(d, W, H, (PAD, PAD, W - PAD, H - PAD), atlas=atlas)
    img.save(OUT)
    print("wrote", OUT, img.size)
    card = render(d, CARD_W, CARD_H, CARD_BOX, CARD_GRADE, CARD_YAW, CARD_PITCH, atlas=atlas)
    card.save(CARD_OUT)
    print("wrote", CARD_OUT, card.size)
    if "--check" in sys.argv:
        bg = (70, 72, 70, 255)
        box = (10, 10, 490, 390)
        hover = assemble(d, nacelle=1.0, door=1.0, slide=1.0, sensor=(0.6, 0.6), gear=0.0)
        views = [
            render(d, 500, 400, box, yaw=0, pitch=math.radians(89.9), atlas=atlas, bg=bg),
            render(d, 500, 400, box, yaw=math.radians(-90), pitch=0, atlas=atlas, bg=bg),
            render(d, 500, 400, box, yaw=math.radians(180), pitch=math.radians(2), atlas=atlas, bg=bg),
            render(d, 500, 400, box, yaw=math.radians(-140), pitch=math.radians(25), atlas=atlas, bg=bg),
            render(d, 500, 400, box, yaw=math.radians(-150), pitch=math.radians(10), atlas=atlas, bg=bg, parts=hover),
            render(d, 500, 400, box, yaw=math.radians(160), pitch=math.radians(55), atlas=atlas, bg=bg, parts=hover),
        ]
        sheet = Image.new("RGBA", (1500, 800))
        for i, v in enumerate(views):
            sheet.paste(v, ((i % 3) * 500, (i // 3) * 400))
        os.makedirs(os.path.dirname(CHECK_OUT), exist_ok=True)
        sheet.save(CHECK_OUT)
        print("wrote", CHECK_OUT)


if __name__ == "__main__":
    main()
