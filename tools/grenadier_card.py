"""The grenadier's card photo (what the unit panel shows for him).

    python -I tools/grenadier_card.py [stock_rifleman_card.png]
        -> mods/future_soldier/art/grenadier_card.png  (512x424, like the stock cards)

Starts from the game's rifleman card (the mod saves it to
out/cards/shown_rifleman_card.png; it is also looked for in the game folder)
so the framing matches the panel's crop for riflemen. Adds:
    rucksack  a coyote assault pack drawn BEHIND the figure (the card's alpha
              keeps the man in front): its top shows above the shoulders and
              its side beyond the arm, shoulder straps over the shoulders
    PGS       models/pgs.json rendered flat-shaded, muzzle right, laid along
              the stock rifle's line (grip on his hand, muzzle at the
              rifle's muzzle); the stock part is left out, as the rifle's
              is hidden by the shoulder
For a polished version, run the result through an image-edit model with the
brief in docs/card-art-brief.md and save over the same file.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "mods/future_soldier/art/grenadier_card.png"
GAME = Path(r"C:/Program Files (x86)/Steam/steamapps/common/Defilade Demo")
CANDIDATES = [ROOT / "mods/future_soldier/out/cards/shown_rifleman_card.png",
              GAME / "shown_rifleman_card.png", GAME / "Assets_UI_cards_blue_rifleman.png"]

GRIP_PX = (276.0, 157.0)     # his hand on the stock rifle's grip
MUZZLE_PX = (321.0, 127.0)   # a little past the stock rifle's muzzle: the PGS is the longer, bulkier gun
SS = 4                       # supersampling for the gun render
RIFLE_FRONT = [(299, 122), (320, 120), (320, 137), (301, 143)]   # rifle barrel ahead of the hand (card px)

COYOTE = (150, 126, 92)
COYOTE_DARK = (112, 92, 66)
STRAP = (70, 60, 46)


def render_pgs():
    d = json.loads((ROOT / "mods/future_soldier/models/pgs.json").read_text())
    V = np.array(d["pos"]).reshape(-1, 3)
    N = np.array(d["nrm"]).reshape(-1, 3)
    C = np.array(d["col"]).reshape(-1, 3)
    F = np.array(d["idx"]).reshape(-1, 3)
    z0, z1 = V[:, 2].min(), V[:, 2].max()
    L = z1 - z0
    grip_z, grip_y = -0.075, -0.03
    # pixels per metre so grip -> muzzle spans the rifle's grip -> muzzle on the card
    gx, gy = GRIP_PX
    mx, my = MUZZLE_PX
    span_px = np.hypot(mx - gx, my - gy)
    ang = np.arctan2(my - gy, mx - gx)            # screen angle of the gun line
    ppm = span_px / (z1 - grip_z) * SS
    keep = V[F][:, :, 2].min(1) > z0 + 0.22 * L   # leave the stock out (behind the shoulder)
    F = F[keep]
    W, H = 512 * SS, 424 * SS
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    ca, sa = np.cos(ang), np.sin(ang)
    # side view from +x: screen u along the gun (+z), v down (-y); then rotate by ang
    u = (V[:, 2] - grip_z) * ppm
    v = -(V[:, 1] - grip_y) * ppm
    X = gx * SS + u * ca - v * sa
    Y = gy * SS + u * sa + v * ca
    light = np.array([0.6, 0.6, 0.5])
    light /= np.linalg.norm(light)
    order = np.argsort(V[F][:, :, 0].mean(1))   # far side (-x) first
    for i in order:
        f = F[i]
        n = N[f].mean(0)
        sh = 0.45 + 0.55 * max(0.0, float(n @ light))
        col = tuple(int(255 * min(1.0, (c * sh) ** 0.8 * 1.25)) for c in C[f].mean(0)) + (255,)
        dr.polygon([(X[k], Y[k]) for k in f], fill=col)
    img = img.resize((512, 424), Image.LANCZOS)
    return img


def rucksack(fig_alpha):
    """A pack worn on the back: from the card's front three-quarter view only
    its top shows above the shoulders and a sliver beside his right arm."""
    W, H = 512 * SS, 424 * SS
    pack = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(pack)

    def box(x0, y0, x1, y1, col, r=6):
        # vertical shading: lighter top, darker bottom, for volume
        for k in range(int(y0 * SS), int(y1 * SS)):
            t = (k / SS - y0) / max(1.0, y1 - y0)
            f = 1.12 - 0.35 * t
            c = tuple(int(min(255, v * f)) for v in col) + (255,)
            d.line([(x0 * SS, k), (x1 * SS, k)], fill=c)
        m = Image.new("L", (W, H), 0)
        ImageDraw.Draw(m).rounded_rectangle([x0 * SS, y0 * SS, x1 * SS, y1 * SS], radius=r * SS, fill=255)
        return m

    mask = Image.new("L", (W, H), 0)
    for (x0, y0, x1, y1, col, r) in [
        (224, 124, 288, 184, COYOTE, 8),        # main bag
        (228, 119, 286, 131, COYOTE_DARK, 6),   # lid
        (214, 140, 226, 184, COYOTE_DARK, 4),   # side pouch (PGS rounds)
    ]:
        m = box(x0, y0, x1, y1, col, r)
        mask.paste(255, (0, 0), m)
    d.line([(224 * SS, 133 * SS), (288 * SS, 133 * SS)], fill=STRAP + (255,), width=2 * SS)   # lid buckle strap
    a = np.asarray(pack).copy()
    a[..., 3] = np.minimum(a[..., 3], np.asarray(mask))
    pack = Image.fromarray(a).resize((512, 424), Image.LANCZOS)
    a = np.asarray(pack).copy()
    a[..., 3] = (a[..., 3].astype(np.float64) * (1.0 - fig_alpha / 255.0)).astype(np.uint8)
    return Image.fromarray(a)


def straps():
    s = Image.new("RGBA", (512, 424), (0, 0, 0, 0))
    d = ImageDraw.Draw(s)
    d.line([(246, 133), (240, 150)], fill=STRAP + (230,), width=4)   # strap over his right shoulder
    d.line([(296, 136), (300, 150)], fill=STRAP + (230,), width=4)   # strap over his left shoulder
    return s.filter(ImageFilter.GaussianBlur(0.5))


def main():
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else next((p for p in CANDIDATES if p.exists()), None)
    if src is None:
        sys.exit("no stock rifleman card found: open the buy menu once with the mod on (it saves out/cards/)")
    base = Image.open(src).convert("RGBA")
    # the stock rifle's barrel ahead of his front hand would show beside the PGS
    a = np.asarray(base).copy()
    cut = Image.new("L", base.size, 0)
    ImageDraw.Draw(cut).polygon(RIFLE_FRONT, fill=255)
    a[..., 3] = np.where(np.asarray(cut) > 0, 0, a[..., 3])
    base = Image.fromarray(a)
    fig_a = np.asarray(base)[..., 3].astype(np.float64)
    card = Image.new("RGBA", base.size, (0, 0, 0, 0))
    card.alpha_composite(rucksack(fig_a))
    card.alpha_composite(base)
    card.alpha_composite(straps())
    card.alpha_composite(render_pgs())
    OUT.parent.mkdir(parents=True, exist_ok=True)
    card.save(OUT)
    print(f"wrote {OUT} from {src}")


if __name__ == "__main__":
    main()
