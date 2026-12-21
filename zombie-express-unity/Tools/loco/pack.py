"""Finishes the baked maps: smoothness into the mask's alpha (Unity's layout). Usage: pack.py <bake dir> <model dir>"""
import sys, os
from PIL import Image
src, dst = sys.argv[1:3]; os.makedirs(dst, exist_ok=True)
for k in ("albedo", "normal"): Image.open(f"{src}/loco_{k}.png").convert("RGB").save(f"{dst}/loco_{k}.png", optimize=True)
r, g, b = Image.open(f"{src}/loco_mask.png").convert("RGB").split()
Image.merge("RGBA", (r, g, b, b)).save(f"{dst}/loco_mask.png", optimize=True)
