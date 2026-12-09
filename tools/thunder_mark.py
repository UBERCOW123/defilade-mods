"""Roster icon for the Thunder: a white plan-view silhouette in the style of
the game's unit marks (res://Assets/UI/marks/<faction>/<fig>.png, drawn on
each unit_roster.gd tile at about 26 x 16 UI units).

Reads mods/future_soldier/models/thunder.json (tools/thunder_mesh.py) and
writes mods/future_soldier/art/thunder_mark.png: the airframe from above,
nose up, with a rotor ring and hub round each proprotor (as in the hover),
so it reads as a tilt-rotor and not a plain aeroplane even at tile size.
White on transparent, supersampled for smooth edges.

usage: python -I tools/thunder_mark.py
"""
import json
import math
import os

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "mods", "future_soldier", "models", "thunder.json")
OUT = os.path.join(ROOT, "mods", "future_soldier", "art", "thunder_mark.png")
W, H = 104, 64        # 4x the tile's icon box (26 x 16)
SS = 4                # supersampling
PAD = 2               # pixels clear on every side (at W x H)
RING_W = 0.30         # rotor ring stroke, metres (about 1 px on the tile)
HUB_R = 0.26          # hub disc, metres


def main():
    d = json.load(open(SRC))
    a = d["airframe"]
    P = np.array(a["pos"], float).reshape(-1, 3)
    F = np.array(a["idx"], int).reshape(-1, 3)
    # plan view: mirror x so it reads as seen from above, nose up the image
    u, v = -P[:, 0], -P[:, 2]
    rings = []
    for pr in d.get("props", []):
        Q = np.array(pr["pos"], float).reshape(-1, 3)
        h = pr["hub"]
        rings.append((-h[0], -h[2], float(np.hypot(Q[:, 0], Q[:, 1]).max())))
    lo = np.array([min(u.min(), *[c[0] - c[2] for c in rings]), min(v.min(), *[c[1] - c[2] for c in rings])])
    hi = np.array([max(u.max(), *[c[0] + c[2] for c in rings]), max(v.max(), *[c[1] + c[2] for c in rings])])
    k = min((W - 2 * PAD) / (hi[0] - lo[0]), (H - 2 * PAD) / (hi[1] - lo[1]))
    mid = (lo + hi) / 2
    to = lambda x, y: (((x - mid[0]) * k + W / 2) * SS, ((y - mid[1]) * k + H / 2) * SS)
    big = Image.new("L", (W * SS, H * SS), 0)
    dr = ImageDraw.Draw(big)
    for f in F:
        dr.polygon([to(u[i], v[i]) for i in f], fill=255)
    for cx, cy, r in rings:
        dr.ellipse([to(cx - r, cy - r), to(cx + r, cy + r)], outline=255, width=max(1, int(round(RING_W * k * SS))))
        dr.ellipse([to(cx - HUB_R, cy - HUB_R), to(cx + HUB_R, cy + HUB_R)], fill=255)
    mask = big.resize((W, H), Image.LANCZOS)
    img = Image.new("RGBA", (W, H), (255, 255, 255, 0))
    img.putalpha(mask)
    img.save(OUT)
    print("wrote", OUT, img.size)


if __name__ == "__main__":
    main()
