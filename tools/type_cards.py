"""Card photos for our unit types (what the game's unit panel shows for a man,
cropped around his head and gun; lib/role_ui.gd, balance types.<type>.card).

    python -I tools/type_cards.py [gunner pusher rifle at_drone]
        -> mods/future_soldier/art/<type>_card.png   (512x424, like the stock cards)

Each card starts from the game's own card of the type's base kind (the mod
saves them to out/cards/ when the buy menu opens), so the framing matches the
panel's crop for that kind, and lays the type's real gun over the stock one:
models/<gun>.json (tools/gun_mesh.py) rendered flat-shaded in side view,
its grip on his rear hand and its muzzle along the stock gun's line. The
stock gun's barrel ahead of his front hand is cut away (cut), what still shows
of it (grey, low saturation) near the gun is tinted coyote (tint), and the
model's butt is left out (it is hidden by his shoulder on the stock card).

The grenadier's card is tools/grenadier_card.py (the grenadier thread's).
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
MOD = ROOT / "mods/future_soldier"
CARDS = MOD / "out/cards"
SS = 4

FRAMES = {"rifle": {"grip_z": -0.075, "hand_y": -0.03},
          "pkm": {"grip_z": 0.0, "hand_y": -0.045}}

# base card, gun model, his rear hand on the grip and a point on the stock
# gun's line past its muzzle (card pixels), stock gun pixels to cut
TYPES = {
    "pusher": {
        "base": "Assets_UI_cards_blue_rifleman.png", "gun": "m8",
        "grip": (276.0, 157.0), "muzzle": (323.0, 126.0),
        "cut": [[(299, 122), (322, 119), (322, 137), (301, 143)]],
        "tint": [(236, 112), (330, 112), (330, 185), (236, 185)],
    },
    "at_drone": {
        "base": "Assets_UI_cards_blue_rifleman.png", "gun": "m8",
        "grip": (276.0, 157.0), "muzzle": (323.0, 126.0),
        "cut": [[(299, 122), (322, 119), (322, 137), (301, 143)]],
        "tint": [(236, 112), (330, 112), (330, 185), (236, 185)],
    },
    "rifle": {
        "base": "Assets_UI_cards_blue_marksman.png", "gun": "m7",
        "grip": (278.0, 171.0), "muzzle": (372.0, 152.0),
        "cut": [[(324, 143), (372, 143), (372, 162), (324, 162)]],
        "tint": [(232, 140), (330, 140), (330, 200), (232, 200)],
    },
    "gunner": {
        "base": "Assets_UI_cards_blue_gunner.png", "gun": "m250",
        "grip": (246.0, 172.0), "muzzle": (360.0, 113.0),
        "cut": [[(310, 98), (372, 98), (372, 170), (318, 170), (310, 150)]],
        "tint": [(200, 110), (320, 110), (320, 190), (200, 190)],
        "tint_green": True,   # the PKM's olive ammo box and bipod
    },
}


def render(gun, grip_px, muzzle_px, keep_from=0.22):
    d = json.loads((MOD / f"models/{gun}.json").read_text())
    fr = FRAMES[d.get("frame", "rifle")]
    V = np.array(d["pos"]).reshape(-1, 3)
    N = np.array(d["nrm"]).reshape(-1, 3)
    C = np.array(d["col"]).reshape(-1, 3)
    F = np.array(d["idx"]).reshape(-1, 3)
    z0, z1 = V[:, 2].min(), V[:, 2].max()
    gx, gy = grip_px
    mx, my = muzzle_px
    span = np.hypot(mx - gx, my - gy)
    ang = np.arctan2(my - gy, mx - gx)
    ppm = span / (z1 - fr["grip_z"]) * SS
    F = F[V[F][:, :, 2].min(1) > z0 + keep_from * (z1 - z0)]   # the butt is behind his shoulder
    W, H = 512 * SS, 424 * SS
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    ca, sa = np.cos(ang), np.sin(ang)
    u = (V[:, 2] - fr["grip_z"]) * ppm
    v = -(V[:, 1] - fr["hand_y"]) * ppm
    X = gx * SS + u * ca - v * sa
    Y = gy * SS + u * sa + v * ca
    light = np.array([0.6, 0.6, 0.5])
    light /= np.linalg.norm(light)
    for i in np.argsort(V[F][:, :, 0].mean(1)):   # far side (-x) first
        f = F[i]
        sh = 0.45 + 0.55 * max(0.0, float(N[f].mean(0) @ light))
        col = tuple(int(255 * min(1.0, (c * sh) ** 0.8 * 1.25)) for c in C[f].mean(0)) + (255,)
        dr.polygon([(X[k], Y[k]) for k in f], fill=col)
    return img.resize((512, 424), Image.LANCZOS)


COYOTE = np.array([0.60, 0.49, 0.35])


def tint(a, poly, green=False):
    """Stock gun pixels left showing (grey, olive-grey, white: low saturation,
    unlike the camo and skin) inside poly turn coyote, keeping their shading,
    so they read as part of our gun."""
    m = Image.new("L", (a.shape[1], a.shape[0]), 0)
    ImageDraw.Draw(m).polygon(poly, fill=255)
    rgb = a[..., :3].astype(np.float64) / 255.0
    mx, mn = rgb.max(2), rgb.min(2)
    sat = (mx - mn) / np.maximum(mx, 1e-3)
    grey = (sat < 0.16) & (mx > 0.12)
    if green:
        grey |= rgb[..., 1] > rgb[..., 0] + 0.015
    sel = (np.asarray(m) > 0) & (a[..., 3] > 0) & grey
    lum = rgb.mean(2)
    new = np.clip(COYOTE[None, None, :] * (0.35 + 1.1 * lum[..., None]), 0, 1)
    out = a.copy()
    out[..., :3] = np.where(sel[..., None], (new * 255).astype(np.uint8), a[..., :3])
    return out


def build(name):
    t = TYPES[name]
    src = CARDS / t["base"]
    if not src.exists():
        sys.exit(f"no {src}: open the buy menu once with the mod on (it saves out/cards/)")
    base = Image.open(src).convert("RGBA")
    a = np.asarray(base).copy()
    cut = Image.new("L", base.size, 0)
    for poly in t["cut"]:
        ImageDraw.Draw(cut).polygon(poly, fill=255)
    a[..., 3] = np.where(np.asarray(cut) > 0, 0, a[..., 3])
    if t.get("tint"):
        a = tint(a, t["tint"], bool(t.get("tint_green", False)))
    card = Image.fromarray(a)
    card.alpha_composite(render(t["gun"], t["grip"], t["muzzle"]))
    out = MOD / f"art/{name}_card.png"
    card.save(out)
    print(f"wrote {out.relative_to(ROOT)} from {src.name} + models/{t['gun']}.json")


def main():
    for n in sys.argv[1:] or list(TYPES):
        build(n)


if __name__ == "__main__":
    main()
