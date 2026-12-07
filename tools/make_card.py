"""Turn painted card art on a black background into a game-style card PNG.

usage: python tools/make_card.py SRC OUT [REF_CARD]

With REF_CARD (one of the game's own cards, exported to out/cards/), the
figures' brightness is matched to it with a gamma curve, so the card doesn't
read darker than its neighbours in the buy menu.

The game's infantry cards are 512x424 RGBA: figures on transparency with
soft grey ground shadows, framed inside roughly x 74-439, y 101-353 (the
rifle squad card). Black background pixels connected to the border become
transparent; the dark navy ground shadows become translucent black; the
soldiers' dark outline pixels next to the background are feathered.
"""
import sys
from collections import deque

import numpy as np
from PIL import Image

W, H = 512, 424
BOX = (74, 101, 439, 353)          # x0, y0, x1, y1 of the game's squad card figures


def key(src: Image.Image) -> Image.Image:
    a = np.asarray(src.convert("RGB")).astype(np.int32)
    h, w, _ = a.shape
    mx = a.max(2)
    navy = (a[:, :, 2] - np.maximum(a[:, :, 0], a[:, :, 1]) >= 4) & (mx <= 40)
    bg = np.zeros((h, w), bool)
    shadow = np.zeros((h, w), bool)
    q = deque()
    for x in range(w):
        q.append((0, x)); q.append((h - 1, x))
    for y in range(h):
        q.append((y, 0)); q.append((y, w - 1))
    seen = np.zeros((h, w), bool)
    while q:
        y, x = q.popleft()
        if seen[y, x]:
            continue
        seen[y, x] = True
        if mx[y, x] <= 10:
            bg[y, x] = True
        elif navy[y, x]:
            shadow[y, x] = True
        else:
            continue
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and not seen[ny, nx]:
                q.append((ny, nx))
    out = np.zeros((h, w, 4), np.float32)
    out[:, :, :3] = a
    out[:, :, 3] = 255.0
    out[bg, 3] = 0.0
    # shadows: translucent black, strength from their brightness over the bg
    s = np.clip((mx[shadow] - 6) / 24.0, 0.0, 1.0)
    out[shadow, :3] = 0.0
    out[shadow, 3] = s * 120.0
    # feather dark outline pixels that touch background or shadow
    clear = bg | shadow
    ring = np.zeros((h, w), bool)
    ring[1:, :] |= clear[:-1, :]; ring[:-1, :] |= clear[1:, :]
    ring[:, 1:] |= clear[:, :-1]; ring[:, :-1] |= clear[:, 1:]
    ring &= ~clear
    dark = ring & (mx < 70)
    al = np.clip(mx[dark] / 70.0, 0.35, 1.0)
    out[dark, 3] = al * 255.0
    out[dark, :3] = np.clip(a[dark] / al[:, None], 0, 255)
    return Image.fromarray(out.round().astype(np.uint8), "RGBA")


def frame(im: Image.Image) -> Image.Image:
    alpha = np.asarray(im)[:, :, 3]
    ys, xs = np.nonzero(alpha > 24)
    crop = im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    bw, bh = BOX[2] - BOX[0], BOX[3] - BOX[1]
    k = min(bw / crop.width, bh / crop.height)
    nw, nh = round(crop.width * k), round(crop.height * k)
    crop = crop.resize((nw, nh), Image.LANCZOS)
    card = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    x = BOX[0] + (bw - nw) // 2
    y = BOX[3] - nh                      # stand on the same ground line
    card.alpha_composite(crop, (x, y))
    return card


def _lum(a: np.ndarray, m: np.ndarray) -> float:
    rgb = a[:, :, :3][m] / 255.0
    return float((rgb @ np.array([0.2126, 0.7152, 0.0722])).mean())


def match(card: Image.Image, ref: Image.Image) -> Image.Image:
    a = np.asarray(card).astype(np.float32)
    r = np.asarray(ref.convert("RGBA")).astype(np.float32)
    fig = a[:, :, 3] > 200            # solid figure pixels (not shadows)
    want, have = _lum(r, r[:, :, 3] > 200), _lum(a, fig)
    g = float(np.log(want) / np.log(have))
    g = min(1.0, max(0.55, g))        # only ever brighten, and gently
    a[:, :, :3][fig] = 255.0 * (a[:, :, :3][fig] / 255.0) ** g
    print("brightness %.3f -> target %.3f, gamma %.2f" % (have, want, g))
    return Image.fromarray(a.round().clip(0, 255).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]
    card = frame(key(Image.open(src)))
    if len(sys.argv) > 3:
        card = match(card, Image.open(sys.argv[3]))
    card.save(out)
    print(out, card.size, card.getbbox())
