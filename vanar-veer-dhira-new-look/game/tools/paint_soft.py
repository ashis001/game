#!/usr/bin/env python3
# tools/paint_soft.py: paints the smooth leaves of the jungle -> assets/jungle/soft_*.png (colour) and soft_*_bump.png. Every leaf is drawn by itself: dark where it starts, light at its tip, a soft shadow on the leaf below.
import numpy as np, sys
from PIL import Image
from scipy.ndimage import gaussian_filter as blur, distance_transform_edt as edt
D = __file__.rsplit('/', 2)[0] + '/assets/jungle/'; rng = np.random.default_rng(5); ss = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
class Pic:
    def __init__(s, w, h, k=2): s.k = k; s.w = w * k; s.h = h * k; s.c = np.zeros((s.h, s.w, 3), np.float32); s.a = np.zeros((s.h, s.w), np.float32); s.n = np.zeros((s.h, s.w, 2), np.float32)
    def leaf(s, x, y, ang, long, wide, dark, light, bend=0., tip=1.6, belly=.42, rib=.10, veins=0, gloss=.10, shadow=.35):
        """x, y root in 0..1 of the width; ang 0 = up; long and wide in shares of the width"""
        W = s.w; r = long * W * 1.15; cx, cy = x * W, y * W; x0, x1, y0, y1 = [int(v) for v in (max(cx - r, 0), min(cx + r, s.w), max(cy - r, 0), min(cy + r, s.h))]
        if x1 - x0 < 3 or y1 - y0 < 3: return
        Y, X = np.mgrid[y0:y1, x0:x1].astype(np.float32); dx, dy = X - cx, Y - cy; f = np.array([np.sin(ang), -np.cos(ang)]); u = (dx * f[0] + dy * f[1]) / (long * W); v = (-dx * f[1] + dy * f[0]) / (long * W); v = v - bend * u * u
        t = np.clip(u, 0, 1); half = (wide / long) * .5 * np.where(t < belly, np.sin(t / belly * np.pi / 2) ** .8, np.cos((t - belly) / (1 - belly) * np.pi / 2) ** (1 / tip * 1.35)); e = (half - np.abs(v)) * long * W; m = np.clip(e / 1.2 + .5, 0, 1) * (u > 0) * (u < 1)
        if m.max() <= 0: return
        q = v / np.maximum(half, 1e-4); c = np.array(dark)[None, None] + (np.array(light) - np.array(dark))[None, None] * (ss(t, -.05, 1.0) * .78 + .22 * (1 - np.abs(q)))[..., None]; side = np.where(v * (1 if f[0] >= 0 else -1) > 0, 1.0, 0.86)[..., None]; c = c * side
        if veins: c = c * (1 + .07 * np.cos((t * veins - np.abs(q) * veins * .16) * 2 * np.pi))[..., None]
        c = c + (np.array(light) * .55)[None, None] * (np.exp(-(v * long * W / (rib * wide * W * .5 + .6)) ** 2) * (1 - t * .7))[..., None] * .55; c = c + gloss * np.exp(-((q - .45) / .3) ** 2)[..., None] * ss(t, .15, .6)[..., None] * np.array([.8, 1., .7])
        if shadow: # what lies below gets darker round this leaf
            sh = blur(m, W * .008); g = s.c[y0:y1, x0:x1]; g *= (1 - shadow * sh)[..., None]
        m3 = m[..., None]; s.c[y0:y1, x0:x1] = s.c[y0:y1, x0:x1] * (1 - m3) + np.clip(c, 0, 1) * m3; s.a[y0:y1, x0:x1] = np.maximum(s.a[y0:y1, x0:x1], m); nn = np.stack([-f[1] * np.clip(q, -1, 1), f[0] * np.clip(q, -1, 1)], -1) * .55; s.n[y0:y1, x0:x1] = s.n[y0:y1, x0:x1] * (1 - m3) + nn * m3
    def save(s, name, size=None):
        a = s.a; i = edt(a < .5, return_distances=False, return_indices=True); c = np.where((a < .5)[..., None], s.c[i[0], i[1]], s.c); fill = blur(c, (6, 6, 0)); far = edt(a < .5)[..., None]; c = np.where(far > 3, fill, c)
        im = Image.fromarray((np.dstack([c, a]) * 255).clip(0, 255).astype(np.uint8), 'RGBA').resize(size or (s.w // s.k, s.h // s.k), Image.LANCZOS); im.save(D + 'soft_%s.png' % name)
        n = np.dstack([s.n[..., 0] * .5 + .5, s.n[..., 1] * -.5 + .5, np.ones_like(a)]); Image.fromarray((n * 255).clip(0, 255).astype(np.uint8)).resize([v // 2 for v in im.size], Image.LANCZOS).save(D + 'soft_%s_bump.png' % name)
C = lambda *v: np.array(v) / 255.
def crown(name, seed, long, wide, n):
    global rng; rng = np.random.default_rng(seed); p = Pic(1024, 1024); L = []
    for i in range(n): r = np.sqrt((i + .5) / n) * .40; a = i * 2.39996 + rng.normal() * .15; L.append((r, a))
    for r, a in sorted(L, key=lambda q: -q[0] + rng.normal() * .035): # the outer leaves first, the middle on top
        x, y = .5 + r * np.sin(a) * .92, .5 - r * np.cos(a) * .92; up = ss(-y, -.95, -.1); k = .62 + .50 * up + rng.normal() * .05; h = rng.random(); d = C(34, 72, 28) * (1 - h) + C(44, 82, 26) * h; l = C(104, 152, 54) * (1 - h) + C(134, 166, 60) * h
        p.leaf(x - np.sin(a) * long * .35, y + np.cos(a) * long * .35, a + rng.normal() * .38, long * rng.uniform(.8, 1.15), wide * rng.uniform(.85, 1.15), d * k, l * k, bend=rng.normal() * .12, veins=7, shadow=.42)
    p.save(name)
crown('crown0', 1, .205, .100, 120); crown('crown1', 2, .165, .098, 170)
def frond(name, n, wide, dark, light): # one feather leaf: root below, tip above
    p = Pic(384, 1024); H = 1024 / 384
    for i in range(n):
        t = i / (n - 1); y = H * (.97 - .93 * t); l = .60 * (np.sin(np.pi * min(t * .86 + .16, 1)) ** .7) + .03; k = .75 + .35 * t
        for s in (-1, 1): p.leaf(.5, y, s * (1.12 - .72 * t), min(l, .56), wide * (1 - .35 * t), dark * k, light * k, bend=-s * .16, belly=.35, rib=.12, shadow=.25, gloss=.06)
    Y, X = np.mgrid[0:p.h, 0:p.w]; t = 1 - Y / p.h; m = np.clip((p.w * (.013 * (1 - t) + .004) - abs(X - p.w / 2)) + .5, 0, 1) * (t < .97); p.c = p.c * (1 - m[..., None]) + C(140, 158, 78) * m[..., None]; p.a = np.maximum(p.a, m); p.save(name)
frond('palm', 26, .115, C(36, 80, 34), C(104, 154, 62)); frond('fern', 21, .135, C(40, 88, 34), C(122, 170, 66))
def banana():
    p = Pic(384, 1024); H = 1024 / 384; Y, X = np.mgrid[0:p.h, 0:p.w].astype(np.float32); t = 1 - Y / p.h; q = (X / p.w - .5) * 2; half = .93 * np.sin(np.clip(t * .955 + .045, 0, 1) * np.pi) ** .45; ribs = t * 30 - np.abs(q) * 3.2; e = half - np.abs(q)
    for s, at, deep in ((1, .34, .5), (-1, .5, .42), (1, .66, .55), (-1, .78, .4), (1, .2, .3), (-1, .24, .35)): e = np.where((q * s > 0) & (np.abs(t - at - np.abs(q) * .10) < .010 * ss(np.abs(q), 1 - deep, 1.)), -1, e)
    m = np.clip(e * p.w * .4 + .5, 0, 1) * (t > .01) * (t < .99); c = C(44, 96, 34)[None, None] + (C(128, 172, 66) - C(44, 96, 34))[None, None] * (ss(t, -.1, 1.05) * .65 + .35 * np.abs(q) ** 1.5)[..., None]; c = c * (1 + .075 * np.cos(ribs * 2 * np.pi))[..., None] * np.where(q > 0, 1.0, .90)[..., None]; rb = np.exp(-(q / (.05 * (1.15 - t))) ** 2)[..., None]; c = c * (1 - rb) + C(168, 192, 104) * rb
    p.c = np.clip(c, 0, 1).astype(np.float32); p.a = m; p.n = np.dstack([np.clip(q, -1, 1) * .35 + .12 * np.sin(ribs * 2 * np.pi) * 0, .16 * np.sin(ribs * 2 * np.pi)]); p.save('banana')
banana()
def bamboo():
    global rng; rng = np.random.default_rng(8); p = Pic(1024, 1024)
    for b in range(7):
        a = (b - 3) * .24 + rng.normal() * .06; x, y = .5, .93
        for j in range(9):
            x += np.sin(a) * .078; y -= np.cos(a) * .078; a += rng.normal() * .09 + (.03 if a > 0 else -.03)
            for s in (-1, 1): k = .7 + .4 * (j / 8) + rng.normal() * .05; p.leaf(x, y, a + s * rng.uniform(.45, 1.0), rng.uniform(.13, .20), .040, C(52, 92, 32) * k, C(142, 172, 72) * k, bend=s * .1, belly=.3, shadow=.3)
    p.save('bamboo')
bamboo()
def vine():
    global rng; rng = np.random.default_rng(9); p = Pic(256, 1024); Y, X = np.mgrid[0:p.h, 0:p.w]; m = np.clip(p.w * .022 - abs(X - p.w * (.5 + .04 * np.sin(Y / p.h * 4 * np.pi))) + .5, 0, 1); p.c += C(70, 78, 40) * m[..., None]; p.a = np.maximum(p.a, m)
    for i in range(20): s = 1 if i % 2 else -1; k = rng.uniform(.8, 1.1); p.leaf(.5, .1 + i * 3.75 / 20, s * rng.uniform(1.7, 2.3), rng.uniform(.30, .44), .22, C(38, 82, 32) * k, C(112, 158, 58) * k, bend=s * .1, belly=.35, veins=5)
    p.save('vine')
vine()
def turf(name, n, seed): # a tuft of soft wide blades; its colour is only light and dark, the ground gives the green
    global rng; rng = np.random.default_rng(seed); p = Pic(512, 512)
    for i in range(n): x = rng.uniform(.22, .78); l = rng.uniform(.45, .93) * (1 - .55 * abs(x - .5)); k = rng.uniform(.82, 1.05); p.leaf(x, 1.0, (x - .5) * 1.0 + rng.normal() * .12, l, rng.uniform(.045, .075), C(118, 118, 118) * k, C(250, 250, 250) * k, bend=rng.normal() * .16 + (x - .5) * .3, belly=.18, rib=.02, shadow=.22, gloss=.0, tip=1.1)
    p.save(name)
turf('turf', 34, 3)
def fallen(): # single dry leaves lying about
    global rng; rng = np.random.default_rng(12); p = Pic(512, 512)
    for i in range(17): a = rng.random() * 6.283; r = np.sqrt(rng.random()) * .36; k = rng.uniform(.75, 1.1); c = [C(128, 84, 44), C(166, 122, 58), C(112, 70, 48), C(150, 134, 66)][i % 4]; p.leaf(.5 + r * np.cos(a), .5 + r * np.sin(a), rng.random() * 6.283, rng.uniform(.10, .15), .062, c * .62 * k, c * k, bend=rng.normal() * .25, veins=5, gloss=.02)
    p.save('fallen')
fallen()
def flower(): # five round petals and a yellow heart, seen from above; white, the plant gives the colour
    p = Pic(128, 128, 4)
    for i in range(5): p.leaf(.5, .5, i * 2 * np.pi / 5, .46, .40, C(190, 185, 190), C(255, 255, 255), belly=.62, rib=.03, shadow=.15, gloss=0, tip=3.)
    Y, X = np.mgrid[0:p.h, 0:p.w]; m = np.clip(p.w * .10 - np.hypot(X - p.w / 2, Y - p.h / 2), 0, 1)[..., None]; p.c = p.c * (1 - m) + C(250, 196, 60) * m; p.save('flower')
flower()
# quiet clouds of light and dark for ground, grass and moss: R wide, G middle, B fine brush strokes; joins at its edges
def cloud(n, lo, hi, seed): g = np.random.default_rng(seed); f = np.fft.fftfreq(n) * n; r = np.hypot(f[:, None], f[None]); w = np.exp(-((r - lo) / hi) ** 2) * (r > 0); x = np.real(np.fft.ifft2(np.fft.fft2(g.normal(size=(n, n))) * w)); x = (x - x.mean()) / x.std(); return np.clip(x * .19 + .5, 0, 1)
Image.fromarray((np.dstack([cloud(512, 2, 4, 1), cloud(512, 9, 9, 2), cloud(512, 34, 30, 3)]) * 255).astype(np.uint8)).save(D + 'soft_noise.png')
