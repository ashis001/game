"""Ink-and-gouache drawing tools: every picture is an SVG made of thousands of small strokes, then rendered by Chrome."""
import math, random, os, subprocess, json, colorsys
from concurrent.futures import ThreadPoolExecutor
CH = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "../../game/assets/world"); TMP = os.path.join(HERE, "_svg")
os.makedirs(OUT, exist_ok=True); os.makedirs(TMP, exist_ok=True)
INK = "#22302b"; R = random.Random(1)
def seed(n): R.seed(n)
def rgb(h): return tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))
def hx(c): return "#%02x%02x%02x" % tuple(max(0, min(255, round(v * 255))) for v in c)
def mix(a, b, k): a, b = rgb(a), rgb(b); return hx([x + (y - x) * k for x, y in zip(a, b)])
def jit(c, h=.02, s=.08, v=.07):
    a = colorsys.rgb_to_hsv(*rgb(c)); return hx(colorsys.hsv_to_rgb((a[0] + R.uniform(-h, h)) % 1, max(0, min(1, a[1] + R.uniform(-s, s))), max(0, min(1, a[2] + R.uniform(-v, v)))))
def ramp(cols, k): k = max(0, min(.9999, k)) * (len(cols) - 1); i = int(k); return mix(cols[i], cols[i + 1], k - i)
f = lambda v: ("%.1f" % v)
def smooth(p, closed=True): # a soft curve through the points
    n = len(p); s = "M%s %s" % (f(p[0][0]), f(p[0][1])); m = n if closed else n - 1
    for i in range(m):
        g = (lambda k: p[k % n]) if closed else (lambda k: p[max(0, min(n - 1, k))])
        a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2)
        s += "C%s %s %s %s %s %s" % tuple(f(v) for v in (b[0] + (c[0] - a[0]) / 6, b[1] + (c[1] - a[1]) / 6, c[0] - (d[0] - b[0]) / 6, c[1] - (d[1] - b[1]) / 6, c[0], c[1]))
    return s + ("Z" if closed else "")
def path(d, fill="none", stroke=None, w=0, op=1, extra=""): return '<path d="%s" fill="%s"%s%s %s/>' % (d, fill, ' stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round"' % (stroke, f(w)) if stroke else "", ' opacity="%.2f"' % op if op < 1 else "", extra)
def line(p, c=INK, w=2, op=1): return path(smooth(p, False), "none", c, w, op)
def taper(p, w0, w1, c, op=1): # an ink line that gets thinner
    l, r = [], []
    for i, (x, y) in enumerate(p):
        a = p[max(0, i - 1)]; b = p[min(len(p) - 1, i + 1)]; t = math.atan2(b[1] - a[1], b[0] - a[0]) + math.pi / 2; w = (w0 + (w1 - w0) * i / (len(p) - 1)) / 2; l.append((x + math.cos(t) * w, y + math.sin(t) * w)); r.append((x - math.cos(t) * w, y - math.sin(t) * w))
    return path(smooth(l + r[::-1]), c, op=op)
def blob(cx, cy, rx, ry, rough=.08, n=14): return [(cx + math.cos(i / n * math.tau) * rx * (1 + R.uniform(-rough, rough)), cy + math.sin(i / n * math.tau) * ry * (1 + R.uniform(-rough, rough))) for i in range(n)]
# ---------------------------------------------------------------- leaves
def leaf(x, y, L, a, wide, col, ink=None, iw=1.2, rib=None, bend=0.):
    c, s = math.cos(a), math.sin(a); P = lambda u, v: (f(x + (u * c - v * s) * L), f(y + (u * s + v * c) * L)); b = bend
    d = "M%s %sC%s %s %s %s %s %sC%s %s %s %s %s %sZ" % (*P(0, 0), *P(.25, -wide), *P(.7, -wide * .9 + b), *P(1, b), *P(.7, wide * .7 + b), *P(.25, wide), *P(0, 0))
    o = path(d, col, ink, iw)
    if rib: o += '<path d="M%s %sQ%s %s %s %s" stroke="%s" stroke-width="%s" fill="none"/>' % (*P(.08, 0), *P(.5, b * .2), *P(.88, b * .9), rib, f(max(.7, iw * .7)))
    return o
def clump(cx, cy, rx, ry, cols, size=26, dens=1., wide=.24, droop=.35, light=(-.45, -.8), fruit=None, edge=True, rib=True):
    """a mass of leaves lit from the upper left: many small puffs, each dark below and bright on its lit shoulder"""
    o = []; ink = mix(cols[0], INK, .62); c0 = math.sqrt(rx * ry); m = max(7, min(15, int(rx / size * 1.15))); L = []
    for i in range(m): t = i / m * math.tau + R.uniform(-.2, .2); L.append((cx + math.cos(t) * rx * .70, cy + math.sin(t) * ry * .62, c0 * R.uniform(.34, .46)))
    for i in range(m // 2 + 1): t = i / (m // 2 + 1) * math.tau + R.uniform(-.3, .3); L.append((cx + math.cos(t) * rx * .34, cy + math.sin(t) * ry * .28 - ry * .05, c0 * R.uniform(.36, .48)))
    L.sort(key=lambda l: -((l[1] - cy) / ry * 1. + (l[0] - cx) / rx * .35) + R.uniform(-.15, .15))
    L.sort(key=lambda l: (l[1] - cy) / ry > .3, reverse=True)
    for x, y, r in L: o.append(path(smooth(blob(x, y, r, r * .86, .06)), ink, ink, size * .3))
    if edge:
        for x0, y0, r in L:
            for i in range(int(r / size * 7)):
                t = R.random() * math.tau; x, y = x0 + math.cos(t) * r * .95, y0 + math.sin(t) * r * .82; o.append(leaf(x, y, size * R.uniform(.8, 1.3), math.atan2(math.sin(t) + droop, math.cos(t)) + R.uniform(-.6, .6), wide, ramp(cols, .24 + .3 * max(0, -math.sin(t) * .8 - math.cos(t) * .4)), ink, size * .11))
    o.append(path(smooth(blob(cx, cy, rx * .72, ry * .68, .05)), cols[0]))
    for x0, y0, r in L:
        g = ((x0 - cx) / rx * light[0] + (y0 - cy) / ry * light[1]) * .30; q = r * .86
        for off, sc, k in ((0, .98, .20), (.13, .82, .40), (.27, .58, .60), (.38, .33, .76)): # soft steps of light
            x, y = x0 - off * r * .75, y0 - off * q * 1.0; col = ramp(cols, k + g); o.append(path(smooth(blob(x, y, r * sc, q * sc, .10, 11)), col))
            for i in range(int(r * sc / size * 5.5)): t = R.random() * math.tau; o.append(leaf(x + math.cos(t) * r * sc * .86, y + math.sin(t) * q * sc * .86, size * R.uniform(.7, 1.1), math.atan2(math.sin(t) + droop, math.cos(t)) + R.uniform(-.5, .5), wide, jit(col, .008, .03, .02)))
        pts = []
        for i in range(int(r * r / size / size * 3.4 * dens)):
            t = R.random() * math.tau; z = math.sqrt(R.random()) * .97; ux, uy = math.cos(t) * z, math.sin(t) * z; pts.append((ux * light[0] + uy * light[1] + math.sqrt(1 - z * z) * .30 + R.uniform(-.16, .16), ux, uy))
        for lum, ux, uy in sorted(pts):
            k = lum * .50 + .50 + g; c = jit(ramp(cols, k), .012, .05, .03); o.append(leaf(x0 + ux * r, y0 + uy * q, size * R.uniform(.65, 1.1), math.atan2(uy + droop * 1.4, ux + R.uniform(-.3, .3)) + R.uniform(-.7, .7), wide * R.uniform(.85, 1.15), c, mix(c, ink, .42), size * .04, mix(c, "#f6f2c0", .3) if rib and k > .6 else None, R.uniform(-.1, .1)))
    if fruit:
        for i in range(fruit[1]): t = R.random() * math.tau; r = math.sqrt(R.random()) * .85; o.append(fruit[0](cx + math.cos(t) * rx * r, cy + math.sin(t) * ry * r))
    return "".join(o)
def flower(x, y, r, col, n=5, core="#f3c64b"):
    o = ""; t0 = R.random() * 6
    for i in range(n): o += leaf(x, y, r, t0 + i / n * math.tau, .42, jit(col, .01, .05, .05), mix(col, INK, .6), r * .07)
    return o + '<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="%s"/>' % (f(x), f(y), f(r * .22), core, mix(core, INK, .6), f(r * .06))
# ---------------------------------------------------------------- wood and stone
_g = [0]
def grad(cols, x1=0, y1=0, x2=1, y2=0, kind="linearGradient", box=None):
    _g[0] += 1; i = "g%d" % _g[0]; b = ' gradientUnits="userSpaceOnUse"' if box else ""; st = "".join('<stop offset="%.3f" stop-color="%s" stop-opacity="%.2f"/>' % (k, c[:7], int(c[7:9], 16) / 255 if len(c) > 7 else 1) for k, c in cols)
    return i, '<defs><linearGradient id="%s" x1="%s" y1="%s" x2="%s" y2="%s"%s>%s</linearGradient></defs>' % (i, x1, y1, x2, y2, b, st)
def along(p, k): # point and direction on a centre line
    k = max(0, min(.9999, k)) * (len(p) - 1); i = int(k); u = k - i; a, b = p[i], p[i + 1]; return a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, math.atan2(b[1] - a[1], b[0] - a[0]), a[2] + (b[2] - a[2]) * u
def wood(p, cols, moss=None, lines=1., ring=False, iw=5): # p: (x, y, half width) from the foot to the top
    q = []; n = max(12, len(p) * 5)
    pp = p
    for i in range(n + 1): x, y, a, w = along(pp, i / n); q.append((x, y, a, w * R.uniform(.96, 1.05)))
    l = [(x + math.cos(a + math.pi / 2) * w, y + math.sin(a + math.pi / 2) * w) for x, y, a, w in q]; r = [(x - math.cos(a + math.pi / 2) * w, y - math.sin(a + math.pi / 2) * w) for x, y, a, w in q]
    body = smooth(l + r[::-1]); _g[0] += 1; cid = "c%d" % _g[0]; up = abs(p[-1][1] - p[0][1]) > abs(p[-1][0] - p[0][0]); xs = [t[0] for t in l + r]; ys = [t[1] for t in l + r]
    ink = mix(cols[0], INK, .75); o = '<defs><clipPath id="%s"><path d="%s"/></clipPath></defs>' % (cid, body) + path(body, cols[0], ink, iw * 2) + path(body, cols[0]) + '<g clip-path="url(#%s)">' % cid
    # broad light, then streaks that follow the wood
    for s0, s1, c, op in [(-1, 1, cols[1], .75), (-.95, .25, cols[2], .7), (-.9, -.25, cols[3], .65)]:
        m = 16; A = []; B = []
        for i in range(m + 1):
            x, y, a, w = along(pp, i / m); nx, ny = -math.sin(a), math.cos(a); sg = 1 if (nx * -1 + ny * -.6) > 0 else -1; k0, k1 = s0 * w * R.uniform(.9, 1), s1 * w + R.uniform(-.22, .22) * w; A.append((x - nx * sg * k0, y - ny * sg * k0)); B.append((x - nx * sg * k1, y - ny * sg * k1))
        o += path(smooth(A + B[::-1]), c, op=op)
    tot = sum(math.dist(p[i][:2], p[i + 1][:2]) for i in range(len(p) - 1)); aw = sum(t[2] for t in p) / len(p)
    for i in range(int(tot * aw / 420 * lines) + 6):
        k = R.random(); L = R.uniform(.05, .16); s = R.uniform(-.95, .95); pts = []; wob = R.uniform(.0, .09)
        for j in range(5):
            x, y, a, w = along(pp, min(1, k + L * j / 4)); v = (s + math.sin(j * 1.7 + i) * wob) * w; pts.append((x - math.sin(a) * v, y + math.cos(a) * v))
        dark = R.random() < .62; o += taper(pts, R.uniform(1.5, max(2.2, aw * .1)), .5, ink if dark else mix(cols[3], "#fff3cf", .35), R.uniform(.35, .8) if dark else .55)
    if ring:
        m = int(tot / (aw * 1.1))
        for i in range(m):
            x, y, a, w = along(pp, i / m); o += line([(x - math.sin(a) * w * v - math.cos(a) * (1 - v * v) * w * .3, y + math.cos(a) * w * v - math.sin(a) * (1 - v * v) * w * .3) for v in (-1, -.5, 0, .5, 1)], ink, max(1.5, aw * .09), .55)
    if moss:
        for i in range(int(tot * aw / 260)):
            x, y, a, w = along(pp, R.random() ** 1.5 * .8); v = R.uniform(-1, .1); nx, ny = -math.sin(a), math.cos(a); sg = 1 if (nx * -1 + ny * -.6) > 0 else -1; o += '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" opacity=".8"/>' % (f(x - nx * sg * v * w), f(y - ny * sg * v * w), f(R.uniform(2, aw * .22 + 3)), f(R.uniform(2, aw * .14 + 3)), jit(moss, .02, .08, .1))
    return o + "</g>"
def rock(cx, by, w, h, cols=("#4a4f56", "#6f757a", "#979a98", "#c5c2b4"), moss="#6d8a3e", iw=5):
    n = 11; pts = []
    for i in range(n + 1): t = math.pi + i / n * math.pi; pts.append((cx + math.cos(t) * w * R.uniform(.88, 1.05), by + math.sin(t) * h * R.uniform(.82, 1.06)))
    pts += [(cx + w * .8, by + h * .06), (cx - w * .8, by + h * .06)]; d = "M" + "L".join("%s %s" % (f(x), f(y)) for x, y in pts) + "Z"; _g[0] += 1; cid = "c%d" % _g[0]; ink = mix(cols[0], INK, .7)
    o = '<defs><clipPath id="%s"><path d="%s"/></clipPath></defs>' % (cid, d) + path(d, cols[0], ink, iw * 2) + '<g clip-path="url(#%s)">' % cid
    mid = [(cx + (x - cx) * R.uniform(.35, .6) - w * .05, by - h * .42 + (y - by + h * .42) * R.uniform(.3, .6)) for x, y in pts[:n + 1]]
    for i in range(n): # facets
        a, b, c, e = pts[i], pts[i + 1], mid[i + 1], mid[i]; nx = (a[0] + b[0]) / 2 - cx; ny = (a[1] + b[1]) / 2 - by; lum = .5 - nx / w * .38 - (ny / h + .55) * .42; o += path("M" + "L".join("%s %s" % (f(x), f(y)) for x, y in (a, b, c, e)) + "Z", jit(ramp(cols, lum), .01, .03, .03), None)
    o += path("M" + "L".join("%s %s" % (f(x), f(y)) for x, y in mid) + "Z", jit(ramp(cols, .62)))
    for i in range(int(w * h / 500) + 8):
        x = cx + R.uniform(-1, 1) * w; y = by - R.random() * h; L = R.uniform(.05, .2) * w; a = R.choice([.5, 1.1, 2.4]) + R.uniform(-.2, .2); o += taper([(x, y), (x + math.cos(a) * L * .5 + R.uniform(-3, 3), y + math.sin(a) * L * .5), (x + math.cos(a) * L, y + math.sin(a) * L)], R.uniform(1.5, 4), .4, ink if R.random() < .6 else mix(cols[3], "#ffffff", .3), .5)
    for i in range(int(w * h / 90)): o += '<circle cx="%s" cy="%s" r="%s" fill="%s" opacity=".3"/>' % (f(cx + R.uniform(-1, 1) * w), f(by - R.random() * h), f(R.uniform(.8, 2.6)), R.choice([ink, cols[3]]))
    if moss:
        for i in range(int(w * 1.6)):
            t = math.pi + (R.random() ** 1.2) * math.pi * .8; k = R.uniform(.72, 1.); x, y = cx + math.cos(t) * w * k, by + math.sin(t) * h * k; o += '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" opacity=".85"/>' % (f(x), f(y), f(R.uniform(3, 11)), f(R.uniform(2, 7)), jit(moss, .03, .1, .12))
    return o + "</g>"
def grass(x, y, h, cols, n=14, spread=.6, w=5):
    o = ""
    b = []
    for i in range(n): a = R.uniform(-spread, spread); b.append((abs(a) * -1 + R.uniform(-.2, .2), a))
    for _, a in sorted(b):
        L = h * R.uniform(.55, 1.05); bx = x + R.uniform(-.25, .25) * h * spread; c = jit(ramp(cols, R.uniform(.2, .95) - a * .2), .015, .06, .05); p = [(bx + math.sin(a * k * 1.5) * L * k, y - math.cos(a * k * 1.1) * L * k) for k in (0, .35, .7, 1)]; o += taper(p, w + 3, 1.2, mix(cols[0], INK, .7)) + taper(p, w, .4, c)
    return o
# ---------------------------------------------------------------- rendering
JOBS = []
def save(name, w, h, body, scale=1., tile=False, crop=True):
    p = os.path.join(TMP, name + ".svg"); open(p, "w").write('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">%s</svg>' % (w * scale, h * scale, w, h, body)); JOBS.append((name, int(w * scale), int(h * scale), tile, crop))
def _one(j):
    n, w, h, tile, crop = j; import tempfile; d = tempfile.mkdtemp(); o = os.path.join(TMP, n + ".png")
    subprocess.run([CH, "--headless", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1", "--user-data-dir=" + d, "--default-background-color=00000000", "--window-size=%d,%d" % (w, h), "--screenshot=" + o, "file://" + os.path.join(TMP, n + ".svg")], capture_output=True, timeout=120); return j
def render():
    """turn the drawings into textures: gouache grain, no dark halo at the edges, cropped, with their place in meta.json"""
    import numpy as np; from PIL import Image; from scipy import ndimage as nd
    mp = os.path.join(OUT, "meta.json"); meta = json.load(open(mp)) if os.path.exists(mp) else {}
    with ThreadPoolExecutor(5) as ex: L = list(ex.map(_one, JOBS))
    rs = np.random.RandomState(4)
    for n, w, h, tile, crop in L:
        a = np.asarray(Image.open(os.path.join(TMP, n + ".png")).convert("RGBA")).astype(np.float32)[:h, :w]
        g = sum(nd.zoom(rs.rand(h // s + 2, w // s + 2), s, order=1)[:h, :w] * k for s, k in ((2, .35), (7, .3), (31, .35))) if not tile else sum(nd.gaussian_filter(rs.rand(h, w), s, mode="wrap") * s * 2.2 * k for s, k in ((1, .5), (5, .5)))
        g = (g - g.mean()); a[..., :3] *= (1 + g * .20)[..., None]
        al = a[..., 3]; idx = nd.distance_transform_edt(al < 128, return_distances=False, return_indices=True); solid = a[..., :3][idx[0], idx[1]]; k = np.clip(al / 255, 0, 1)[..., None]; a[..., :3] = a[..., :3] * k + solid * (1 - k)
        x0, y0, x1, y1 = 0, 0, w, h
        if crop:
            ys, xs = np.where(al > 6); x0, x1, y0, y1 = max(0, xs.min() - 4), min(w, xs.max() + 5), max(0, ys.min() - 4), min(h, ys.max() + 5)
        Image.fromarray(np.clip(a[y0:y1, x0:x1], 0, 255).astype(np.uint8)).save(os.path.join(OUT, n + ".png")); meta[n] = [int(x0), int(y0), int(x1 - x0), int(y1 - y0), w, h]
    json.dump(meta, open(mp, "w"), indent=0, sort_keys=True); JOBS.clear(); print("drew", len(L))
