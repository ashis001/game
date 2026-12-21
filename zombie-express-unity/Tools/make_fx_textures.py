"""
Bakes the art-pass textures (all procedural except the leaf and bark scans, Poly Haven CC0):
  SourceTextures/leaf_atlas_albedo.png   2x2 RGBA: broadleaf cluster A, B / fir bough, autumn cluster
  SourceTextures/bark_tree_albedo.jpg    tileable bark (+ normal)
  Resources/Textures/Fx/*.png            smoke puff, 4x4 flame sheet, light shaft, leaf, mist
Usage: python3 -I Tools/make_fx_textures.py [path to ph_downloads/models]
"""
import math, os, random, shutil, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
PH = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..", "ph_downloads", "models")
SRC = os.path.join(HERE, "..", "Assets", "ZombieExpress", "SourceTextures")
FX = os.path.join(HERE, "..", "Assets", "ZombieExpress", "Resources", "Textures", "Fx"); os.makedirs(FX, exist_ok=True)
rnd = random.Random(5); rng = np.random.default_rng(5)


def noise(n, cell, seed, periodic=True):
    g = np.random.default_rng(seed).random((cell, cell)); g = np.pad(g, (0, 1), mode="wrap")
    t = np.linspace(0, cell, n, endpoint=False); i = t.astype(int); f = t - i; f = f * f * (3 - 2 * f)
    a = g[i][:, i] * (1 - f)[None] + g[i][:, i + 1] * f[None]; b = g[i + 1][:, i] * (1 - f)[None] + g[i + 1][:, i + 1] * f[None]
    return a * (1 - f)[:, None] + b * f[:, None]
def fbm(n, cell, seed, o=5): return sum(noise(n, cell * 2 ** k, seed + k) * 0.5 ** k for k in range(o)) / sum(0.5 ** k for k in range(o))
def save(rgb, a, name):
    n = a.shape[0]; im = np.zeros((n, a.shape[1], 4)); im[..., :3] = rgb; im[..., 3] = a
    Image.fromarray((im.clip(0, 1) * 255).astype(np.uint8), "RGBA").save(os.path.join(FX, name))


# --- leaves cut out of the scan (black background becomes alpha)
leaf_src = Image.open(os.path.join(PH, "island_tree_01/textures/island_tree_01_leaves_diff_1k.jpg")).convert("RGB")
def leaf(box):
    c = np.asarray(leaf_src.crop(box)).astype(float) / 255
    a = np.clip((c.max(-1) - 0.10) / 0.10, 0, 1)
    ys, xs = np.where(a > 0.5); y0, y1, x0, x1 = ys.min(), ys.max(), xs.min(), xs.max()
    out = np.dstack([c, a])[y0:y1 + 1, x0:x1 + 1]
    return Image.fromarray((out * 255).astype(np.uint8), "RGBA")
LEAVES = [leaf(b) for b in ((16, 20, 135, 365), (165, 15, 350, 400), (365, 30, 495, 375), (520, 40, 665, 355), (700, 15, 835, 425),
                            (15, 635, 190, 960), (215, 585, 365, 1015), (430, 615, 575, 1000))]
N = 512
def cluster(tint, count, seed):
    """A leafy twig seen side-on: stems fan from the bottom centre, leaves along them, darker inside the clump."""
    q = random.Random(seed); im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    spots = []
    for s in range(17):
        a = math.radians(q.uniform(-80, 80)); L = q.uniform(0.55, 0.9) * N * (1 - 0.25 * abs(math.sin(a)))
        px, py = N / 2, N * 0.97
        for k in range(1, 15):
            t = k / 14; x = N / 2 + math.sin(a * (0.5 + 0.5 * t)) * L * t; y = N * 0.97 - math.cos(a * (0.5 + 0.5 * t)) * L * t
            d.line((px, py, x, y), fill=(62, 50, 36, 255), width=max(1, int(4 * (1 - t)) + 1)); px, py = x, y
            if k > 2: spots += [(x, y, a + side * q.uniform(0.5, 1.2), t) for side in (-1, 1)]
    q.shuffle(spots); spots = spots[:count]; spots.sort(key=lambda s: s[3])
    for x, y, a, t in spots:
        lf = q.choice(LEAVES); h = q.uniform(0.065, 0.105) * N; lf = lf.resize((max(4, int(lf.width * h / lf.height)), int(h)), Image.LANCZOS)
        shade = (0.5 + 0.5 * t) * q.uniform(0.75, 1.2)
        arr = np.asarray(lf).astype(float); arr[..., :3] = (arr[..., :3] * np.array(tint) * shade).clip(0, 255)
        lf = Image.fromarray(arr.astype(np.uint8), "RGBA")
        pad = Image.new("RGBA", (int(h * 2), int(h * 2)), (0, 0, 0, 0)); pad.paste(lf, (int(h - lf.width / 2), 0))   # pivot = leaf foot at centre
        pad = pad.rotate(-math.degrees(a), Image.BICUBIC)
        im.alpha_composite(pad, (int(np.clip(x - h, 0, N - pad.width)), int(np.clip(y - h, 0, N - pad.height))))
    return im
def fir():
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im); q = random.Random(8)
    def spray(x, y, a, L, lvl):
        n = int(L / 5)
        for k in range(n):
            t = k / n; px, py = x + math.sin(a) * L * t, y - math.cos(a) * L * t
            d.line((px, py, px + math.sin(a) * 6, py - math.cos(a) * 6), fill=(58, 45, 33, 255), width=3 if lvl == 0 else 2)
            for s in (-1, 1):
                for _ in range(2):
                    b = a + s * q.uniform(0.6, 1.15); nl = q.uniform(13, 23) * (1 - 0.45 * t); g = q.uniform(0.65, 1.25) * (0.7 + 0.4 * t)
                    d.line((px, py, px + math.sin(b) * nl, py - math.cos(b) * nl), fill=(int(50 * g), int(72 * g), int(44 * g), 255), width=2)
            if lvl < 1 and k % 6 == 3:
                for s in (-1, 1): spray(px, py, a + s * q.uniform(0.75, 0.95), L * 0.46 * (1 - t * 0.75), lvl + 1)
    spray(N / 2, N * 0.98, 0, N * 0.9, 0)
    return im
atlas = Image.new("RGBA", (2 * N, 2 * N))
cells = [cluster((0.72, 0.82, 0.62), 420, 1), cluster((0.62, 0.76, 0.55), 360, 2), fir(), cluster((1.15, 0.8, 0.42), 260, 3)]
for i, c in enumerate(cells):
    a = np.asarray(c).astype(float); m = a[..., 3:] / 255                      # bleed colour under the alpha so mips stay green
    mean = (a[..., :3] * m).sum((0, 1)) / m.sum(); a[..., :3] = a[..., :3] * m + mean * (1 - m)
    atlas.paste(Image.fromarray(a.astype(np.uint8), "RGBA"), ((i % 2) * N, (i // 2) * N))
atlas.save(os.path.join(SRC, "leaf_atlas_albedo.png"))
Image.new("RGB", (4, 4), (128, 128, 255)).save(os.path.join(SRC, "leaf_atlas_normal.png"))
b = Image.open(os.path.join(PH, "island_tree_01/textures/island_tree_01_branches_diff_1k.jpg")).convert("RGB").resize((512, 512), Image.LANCZOS)
b.save(os.path.join(SRC, "bark_tree_albedo.jpg"), quality=90)
Image.open(os.path.join(PH, "island_tree_01/textures/island_tree_01_branches_nor_gl_1k.jpg")).convert("RGB").resize((512, 512), Image.LANCZOS).save(os.path.join(SRC, "bark_tree_normal.jpg"), quality=90)

# --- smoke puff: lit lumps, soft erosion at the rim
n = 256; yy, xx = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; rr = np.hypot(xx, yy)
f = fbm(n, 4, 40); a = np.clip(1.15 - rr - (1 - f) * 0.75, 0, 1) * 1.5; a = np.clip(a, 0, 1) ** 1.2 * np.clip((1 - rr) * 4, 0, 1)
gy, gx = np.gradient(f); lum = np.clip(0.78 + (-gx - gy) * 14, 0.45, 1)
save(lum[..., None], a, "smoke_soft.png")
# --- mist: wide, streaky, very soft
f = fbm(n, 3, 60); save(1.0, np.clip(f * 1.5 - 0.4, 0, 1) * np.clip(1 - rr, 0, 1) ** 1.3, "mist.png")
# --- light shaft: soft sides, fades along its length (v=1 top)
v = 1 - np.linspace(0, 1, n)[:, None]; u = np.abs(np.linspace(-1, 1, n))[None]
streak = 0.65 + 0.35 * np.interp(np.linspace(0, 16, n), np.arange(17), rng.random(17))[None]
save(1.0, np.clip(1 - u, 0, 1) ** 1.5 * np.clip(v * 3, 0, 1) * np.clip((1 - v) * 6, 0, 1) * (0.35 + 0.65 * v) * streak, "shaft.png")
# --- flame: 4x4 looping sheet, scrolling noise eroded toward the tip
c = 128; sheet = np.zeros((4 * c, 4 * c, 4)); tex = fbm(256, 4, 90, 4); tex2 = fbm(256, 8, 77, 3)
fy, fx = np.mgrid[0:c, 0:c] / (c - 1); up = 1 - fy
for k in range(16):
    off = int(k * 256 / 16); ii = (fy * 110 + off).astype(int) % 256; jj = (fx * 110).astype(int)
    nz = tex[ii, jj] * 0.65 + tex2[(fy * 110 + off * 2).astype(int) % 256, jj + 60] * 0.35
    body = np.zeros((c, c)); ph = k / 16 * math.tau                       # five licking tongues, periodic over the sheet
    for j, (cx, hh, ww) in enumerate(((0.5, 1.0, 0.2), (0.34, 0.72, 0.15), (0.66, 0.78, 0.15), (0.22, 0.46, 0.11), (0.79, 0.5, 0.11))):
        top = hh * (0.8 + 0.2 * math.sin(ph * (1 + j % 2) + j * 2.1)); t = np.clip(up / top, 0, 1)
        x0 = cx + (nz - 0.5) * 0.55 * up + 0.07 * t * np.sin(t * 5 - ph + j)
        body = np.maximum(body, np.clip(1 - np.abs(fx - x0) / (ww * np.sqrt(1 - t) * (0.6 + 0.9 * np.sin(np.clip(t * 2.2, 0, 1) * 1.57)) + 1e-3), 0, 1) * (up < top))
    heat = np.clip(body ** 0.7 * (1.25 - 0.6 * up) - (1 - nz) * 0.55 * up * 1.6, 0, 1) * np.clip(up * 14, 0, 1) * np.clip(fx * 12, 0, 1) * np.clip((1 - fx) * 12, 0, 1)
    col = np.dstack([np.clip(heat * 3, 0, 1), np.clip(heat * 1.9 - 0.25, 0, 1) ** 1.3, np.clip(heat * 2 - 1.15, 0, 1) ** 1.5])
    r0, c0 = (k // 4) * c, (k % 4) * c; sheet[r0:r0 + c, c0:c0 + c, :3] = col; sheet[r0:r0 + c, c0:c0 + c, 3] = np.clip(heat * 2.2, 0, 1)
Image.fromarray((sheet.clip(0, 1) * 255).astype(np.uint8), "RGBA").save(os.path.join(FX, "flame_sheet.png"))
lf = LEAVES[2]; box = Image.new("RGBA", (128, 128), (120, 90, 30, 0)); l2 = lf.resize((int(lf.width * 120 / lf.height), 120), Image.LANCZOS); box.alpha_composite(l2, (64 - l2.width // 2, 4)); box.save(os.path.join(FX, "leaf.png"))
print("fx textures ok")
