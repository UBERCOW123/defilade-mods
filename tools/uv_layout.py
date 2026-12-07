"""Draw a mesh's UV layout over its texture atlas so you can see which
part of the image is which part of the soldier (for editing / AI inpainting).

Usage:
    python -I tools/uv_layout.py <model.glb> <mesh_index> <atlas.png> <out_prefix>

Writes:
    <out_prefix>_wire.png     atlas (dimmed) + UV wireframe
    <out_prefix>_regions.png  atlas + islands tinted by body part (skinned meshes)
    <out_prefix>_mask_<part>.png  white-on-black mask per body part
                                  (use as an inpainting mask)
"""
import json
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

COMP = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NCOMP = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}

REGIONS = {  # bone name fragment -> (part, RGBA)
    "Head": ("head", (255, 210, 60, 150)), "Neck": ("head", (255, 210, 60, 150)),
    "Hand": ("hands", (255, 120, 200, 150)),
    "Shoulder": ("arms", (90, 200, 255, 150)), "UpperArm": ("arms", (90, 200, 255, 150)),
    "LowerArm": ("arms", (90, 200, 255, 150)),
    "Foot": ("boots", (160, 100, 60, 170)), "Toes": ("boots", (160, 100, 60, 170)),
    "UpperLeg": ("legs", (120, 255, 120, 150)), "LowerLeg": ("legs", (120, 255, 120, 150)),
    "Hips": ("torso", (255, 90, 70, 150)), "Spine": ("torso", (255, 90, 70, 150)),
    "Chest": ("torso", (255, 90, 70, 150)),
}


def load_glb(path):
    b = Path(path).read_bytes()
    jlen = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + jlen])
    off = 20 + jlen
    blen = struct.unpack("<I", b[off:off + 4])[0]
    return j, b[off + 8:off + 8 + blen]


def accessor(j, binb, idx):
    a = j["accessors"][idx]
    bv = j["bufferViews"][a["bufferView"]]
    dt = np.dtype(COMP[a["componentType"]])
    n = NCOMP[a["type"]]
    start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    stride = bv.get("byteStride", 0) or dt.itemsize * n
    raw = np.frombuffer(binb, dtype=np.uint8, count=stride * (a["count"] - 1) + dt.itemsize * n, offset=start)
    out = np.lib.stride_tricks.as_strided(raw, shape=(a["count"], dt.itemsize * n), strides=(stride, 1)).copy()
    out = out.view(dt).reshape(a["count"], n)
    if a.get("normalized") and dt != np.float32:
        out = out.astype(np.float32) / np.iinfo(dt).max
    return out


def part_of(name):
    for frag, val in REGIONS.items():
        if frag in name:
            return val
    return ("other", (200, 200, 200, 120))


def main():
    glb, mesh_i, atlas, prefix = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
    j, binb = load_glb(glb)
    prim = j["meshes"][mesh_i]["primitives"][0]
    uv = accessor(j, binb, prim["attributes"]["TEXCOORD_0"])
    idx = accessor(j, binb, prim["indices"]).reshape(-1, 3) if "indices" in prim else np.arange(len(uv)).reshape(-1, 3)

    img = Image.open(atlas).convert("RGBA")
    W, H = img.size
    px = np.stack([uv[:, 0] * W, uv[:, 1] * H], axis=1)  # glTF UV origin = top-left

    # Wireframe
    wire = Image.blend(img, Image.new("RGBA", img.size, (0, 0, 0, 255)), 0.55)
    d = ImageDraw.Draw(wire)
    for t in idx:
        p = [tuple(px[k]) for k in t]
        d.line(p + [p[0]], fill=(0, 255, 255, 255), width=1)
    wire.save(f"{prefix}_wire.png")

    # Regions by dominant bone (skinned meshes only)
    if "JOINTS_0" not in prim["attributes"]:
        print("mesh not skinned: wireframe only")
        return
    joints = accessor(j, binb, prim["attributes"]["JOINTS_0"])
    weights = accessor(j, binb, prim["attributes"]["WEIGHTS_0"])
    skin = j["skins"][0]
    jnames = [j["nodes"][n].get("name", "") for n in skin["joints"]]
    dom = joints[np.arange(len(joints)), np.argmax(weights, axis=1)]
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    masks = {}
    for t in idx:
        votes = [part_of(jnames[int(dom[k])]) for k in t]
        part, col = max(set(votes), key=votes.count)
        p = [tuple(px[k]) for k in t]
        od.polygon(p, fill=col)
        if part not in masks:
            masks[part] = Image.new("L", img.size, 0)
        ImageDraw.Draw(masks[part]).polygon(p, fill=255)
    regions = Image.alpha_composite(img, overlay)
    rd = ImageDraw.Draw(regions)
    font = ImageFont.load_default(size=36)
    seen = {}
    for frag, (part, col) in REGIONS.items():
        seen.setdefault(part, col)
    y = 10
    for part, col in seen.items():
        rd.rectangle([10, y, 50, y + 36], fill=col[:3] + (255,))
        rd.text((60, y), part, fill=(255, 255, 255, 255), font=font, stroke_width=3, stroke_fill=(0, 0, 0, 255))
        y += 46
    regions.save(f"{prefix}_regions.png")
    for part, m in masks.items():
        m.save(f"{prefix}_mask_{part}.png")
    print("wrote", prefix + "_wire.png", prefix + "_regions.png", "masks:", sorted(masks))


if __name__ == "__main__":
    main()
