"""Recolours the knight's palette into royal outfits for the opening story.
Run from the project root: python3 tools/story_palettes.py"""
import colorsys
from PIL import Image
SRC = "assets/characters/knight_premium.png"
# name: (hair hue, sat, value gain), (cloth hue, sat, value gain), cape hue or None
LOOKS = {
    "king":     ((0.08, 0.06, 0.86), (0.97, 0.70, 1.15), 0.76),
    "queen":    ((0.045, 0.72, 0.62), (0.46, 0.62, 1.25), None),
    "princess": ((0.115, 0.50, 1.04), (0.93, 0.42, 1.9), None),
}
im = Image.open(SRC).convert("RGB").resize((256, 256), Image.LANCZOS)
for name, (hair, cloth, cape) in LOOKS.items():
    out = im.copy(); px = out.load()
    for y in range(256):
        for x in range(256):
            h, s, v = colorsys.rgb_to_hsv(*[c / 255 for c in px[x, y]])
            if 32 <= x < 64 and y < 64:
                h, s, v = hair[0], hair[1] + (s - 0.4) * 0.3, v * hair[2]
            elif 0.55 < h < 0.75 and s > 0.15:
                h, s, v = cloth[0], cloth[1], v * cloth[2]
            elif cape is not None and (h > 0.9 or h < 0.02) and s > 0.6:
                h = cape
            px[x, y] = tuple(int(255 * min(1, max(0, c))) for c in colorsys.hsv_to_rgb(h, min(1, max(0, s)), min(1, v)))
    out.save(f"assets/story/{name}.png")
