"""Builds the premium character palettes from the KayKit atlases (originals are left as is).

    python3 tools/premium_palette.py

Hero: polished blue-steel armour, deep crimson cloth, rich gold trim, warm leather.
Skeletons: warm ivory bone, darker gunmetal, deeper jewel-tone cloth.
"""
import colorsys
import sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent


def smooth(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def grade(rgb, role):
    r, g, b = (c / 255.0 for c in rgb)
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    # blend neutral and colour treatments so gradients never band at the cut-off
    w = smooth(0.08, 0.22, s) * smooth(0.05, 0.14, l)
    n = neutral(r, g, b, l, role)
    c = colour(h, l, s, role)
    return tuple(n[i] * (1 - w) + c[i] * w for i in range(3))


def neutral(r, g, b, l, role):
    if True:
        # neutral: armour steel / bone / blacks
        warm = r > b + 0.02
        if role == "skeleton" and l > 0.55 and warm:  # noqa
            # bone: warm ivory with a little more depth in the lower gradient
            t = (1.0, 0.95, 0.84)
            l2 = 0.08 + l * 0.92
            return tuple(min(1.0, l2 * c * 1.02) for c in t)
        if l < 0.12:
            return (0.05 + l * 0.6, 0.06 + l * 0.65, 0.10 + l * 0.8)  # inky navy blacks
        # armour is painted, not left grey: a 3-stop ramp keyed on the swatch's brightness
        #   hero: deep navy -> royal blue steel -> silver-blue highlight
        #   skeleton: blackened iron -> dark bronze -> worn brass edge
        if role == "hero":
            stops = [(0.05, 0.06, 0.14), (0.17, 0.24, 0.47), (0.54, 0.61, 0.78)]
        elif role == "blade":
            stops = [(0.10, 0.11, 0.14), (0.52, 0.55, 0.60), (0.93, 0.95, 0.98)]
        else:
            stops = [(0.09, 0.08, 0.08), (0.40, 0.31, 0.22), (0.78, 0.66, 0.46)]
        t = min(1.0, max(0.0, (l - 0.12) / 0.8))
        if t < 0.55:
            k = t / 0.55; a, b = stops[0], stops[1]
        else:
            k = (t - 0.55) / 0.45; a, b = stops[1], stops[2]
        return tuple(a[i] + (b[i] - a[i]) * k for i in range(3))


def colour(h, l, s, role):
    hd = h * 360.0
    if hd >= 340 or hd < 12:
        # reds -> deep crimson, saturated
        s = min(1.0, s * 1.2); l = l * 0.94
        h = (352.0 if role == "hero" else 348.0) / 360.0 if hd >= 300 or hd < 12 else h
    elif 38 <= hd < 62:
        # gold: warmer, richer
        h = 44.0 / 360.0; s = min(1.0, s * 1.15); l = min(0.92, l * 1.02)
    elif 12 <= hd < 38:
        if l > 0.62:
            s = min(1.0, s * 1.05)  # skin: barely touched
        else:
            s = min(1.0, s * 1.18); l = l * 0.95  # leather / wood: rich chestnut
    else:
        s = min(1.0, s * 1.15)
    return colorsys.hls_to_rgb(h, l, s)


def build(src, dst, role):
    im = Image.open(src).convert("RGBA")
    px = im.load()
    cache = {}
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            k = (r, g, b)
            if k not in cache:
                cache[k] = tuple(int(round(c * 255)) for c in grade(k, role))
            px[x, y] = cache[k] + (a,)
    im.save(dst)
    print("wrote", dst)


if __name__ == "__main__":
    c = ROOT / "assets" / "characters"
    build(c / "knight_texture.png", c / "knight_premium.png", "hero")
    build(c / "skeleton_texture.png", c / "skeleton_premium.png", "skeleton")
    build(c / "knight_texture.png", c / "weapon_premium.png", "blade")
