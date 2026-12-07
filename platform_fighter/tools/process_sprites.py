#!/usr/bin/env python3
"""Turn raw green-screen poses into game-ready sprites.

    python3 tools/process_sprites.py art/raw/fighter art/sprites/fighter

For each <pose>.png in the raw folder:
  1. Key out the green background (soft edge) and remove green spill.
  2. Rescale so every pose matches the reference pose's size. Gemini draws
     some poses bigger than others, so each pose gets a correction factor
     (SCALE_FIX below, measured from head size against idle.png).
  3. Place it on a fixed CANVAS with the feet (bottom of the figure,
     horizontally centred) at FEET, so the game can use one offset for all.

Needs Pillow and numpy.
"""
import os
import sys

import numpy as np
from PIL import Image

CANVAS = (256, 256)
FEET = (128, 248)          # where the feet land on the canvas
REF_HEIGHT = 192           # idle figure height on the canvas, in pixels
REF_POSE = "idle"

# Per-pose size correction against idle (1.0 = drawn at the same scale).
SCALE_FIX = {
    "crouch": 191 / 234,
    "jump": 191 / 234,
    "run": 191 / 234,
}

# Green dominance (G minus max(R, B)) above KEY_HI is background, below
# KEY_LO is character; in between is a soft edge.
KEY_HI, KEY_LO = 150.0, 60.0


def key(img: Image.Image) -> Image.Image:
    a = np.asarray(img.convert("RGB")).astype(float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    dom = g - np.maximum(r, b)
    alpha = np.clip((KEY_HI - dom) / (KEY_HI - KEY_LO), 0.0, 1.0)
    # Despill: the character has no green, so green above max(R, B) is spill.
    a[..., 1] = np.minimum(g, np.maximum(r, b))
    rgba = np.dstack([a, alpha * 255.0]).clip(0, 255).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def figure_height(img: Image.Image) -> int:
    bbox = img.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()
    return bbox[3] - bbox[1]


def place(img: Image.Image, scale: float) -> Image.Image:
    bbox = img.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()
    fig = img.crop(bbox)
    w, h = max(1, round(fig.width * scale)), max(1, round(fig.height * scale))
    fig = fig.resize((w, h), Image.LANCZOS)
    out = Image.new("RGBA", CANVAS, (0, 0, 0, 0))
    x = FEET[0] - w // 2
    y = FEET[1] - h
    if x < 0 or y < 0 or x + w > CANVAS[0]:
        print(f"  warning: figure {w}x{h} does not fit the canvas")
    out.alpha_composite(fig, (max(x, 0), max(y, 0)))
    return out


def main(src: str, dst: str) -> None:
    os.makedirs(dst, exist_ok=True)
    poses = {}
    for name in sorted(os.listdir(src)):
        if name.lower().endswith(".png"):
            pose = os.path.splitext(name)[0].replace("project_new_dawn_", "")
            poses[pose] = key(Image.open(os.path.join(src, name)))
    if REF_POSE not in poses:
        sys.exit(f"need {REF_POSE}.png as the size reference")
    base = REF_HEIGHT / figure_height(poses[REF_POSE])
    for pose, img in poses.items():
        scale = base * SCALE_FIX.get(pose, 1.0)
        place(img, scale).save(os.path.join(dst, pose + ".png"))
        print(f"{pose}: scale {scale:.3f}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
