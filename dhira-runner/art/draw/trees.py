from ink import *
G1 = ["#16382f", "#24573a", "#3f7f42", "#7fae4a", "#cfd96c"]; G2 = ["#1b3a35", "#2c5c4c", "#4f8a5c", "#8fbb70", "#d6e29a"]; OL = ["#2b3a22", "#4a5a2a", "#7a8636", "#aeb04a", "#e2d77c"]
GOLD = ["#5a3216", "#8f5220", "#c98a2c", "#e8b94a", "#f8e59a"]; RED = ["#5a1a1c", "#96281f", "#cf4a2a", "#ec7f3f", "#fbc77a"]; PINK = ["#5c2446", "#94406a", "#c96e92", "#e8a3b6", "#fbdcdc"]
BARK = ["#3a2a22", "#65493a", "#8e6a50", "#bf9a74"]; PALE = ["#4a4640", "#77705f", "#a59b82", "#d8cba6"]; RUST = ["#40251c", "#73412c", "#a4623f", "#d59a63"]
def limb(x, y, a, L, w, bend=0., n=5):
    p = []
    for i in range(n): p.append((x, y, w * (1 - .55 * i / (n - 1)))); a += bend / n + R.uniform(-.06, .06); x += math.cos(a) * L / (n - 1); y += math.sin(a) * L / (n - 1)
    return p
def roots(x, y, w, cols, n=5):
    o = ""
    for i in range(n): s = (i / (n - 1) - .5) * 2; o += wood([(x + s * w * .5, y - w * 1.3, w * .32), (x + s * w * 1.1, y - w * .4, w * .3), (x + s * w * 2.1, y + R.uniform(-6, 8), w * .1)], cols, None, 1, iw=4)
    return o
def tree(name, s, W, H, leafc, bark, trunk, clumps, size=30, wide=.24, moss="#7c9a45", fruit=None, extra="", droop=.35, rootn=5): # clumps: (x, y, rx, ry, layer) layer 0 behind the trunk, 1 and 2 in front
    seed(s); x0, w0 = trunk[0][0], trunk[0][2]; back = "".join(clump(*c[:4], [mix(k, "#2c5560", .28) for k in leafc], size, .8, wide, droop, rib=False) for c in clumps if c[4] == 0); save(name + "_0", W, H, back)
    y0 = trunk[0][1]; t = roots(x0, y0, w0, bark, rootn) if rootn else ""; trunk = [(x0, y0 + 6, w0 * 1.75), (x0, y0 - w0 * .7, w0 * 1.15)] + [(a, b, c * (.95 if i == 0 else 1)) for i, (a, b, c) in enumerate(trunk[1:])]
    for c in clumps: # a branch to every clump
        k = min(.96, max(.35, 1 - (c[1] - trunk[-1][1] + c[3] * .3) / (trunk[0][1] - trunk[-1][1]))); x, y, a, w = along(trunk, k * .92); e = (c[0], c[1] + c[3] * .2); t += wood([(x, y, w * .55), ((x + e[0]) / 2, (y + e[1]) / 2 + 20, w * .38), (e[0], e[1], w * .15)], bark, None, .8, iw=4)
    save(name + "_1", W, H, t + wood(trunk, bark, moss) + extra)
    for l in (1, 2):
        g = "".join(clump(*c[:4], leafc, size, 1, wide, droop, fruit=fruit) for c in clumps if c[4] == l)
        if g: save(name + "_%d" % (l + 1), W, H, g)
def mango(x, y): c = R.choice(["#e9a23a", "#dd7a35", "#c9b13e"]); return line([(x, y - 26), (x + 2, y - 8)], "#3c4a26", 3) + path(smooth([(x - 12, y - 4), (x, y - 13), (x + 13, y - 3), (x + 11, y + 13), (x - 2, y + 20), (x - 13, y + 9)]), c, INK, 3) + '<ellipse cx="%s" cy="%s" rx="4" ry="6" fill="#fff2b8" opacity=".7"/>' % (f(x - 5), f(y))
def blossom(x, y): return flower(x, y, R.uniform(13, 20), R.choice(["#f7a13c", "#f0703a", "#fbd26a"]))
def main():
    tree("sal", 3, 1100, 1700, G1, BARK, [(560, 1640, 66), (545, 1300, 50), (575, 950, 42), (550, 620, 30), (565, 380, 16)], [(360, 700, 230, 150, 0), (790, 640, 220, 160, 0), (560, 250, 240, 170, 0), (300, 520, 210, 140, 1), (800, 430, 210, 150, 1), (560, 380, 250, 170, 2), (420, 860, 150, 90, 2), (760, 860, 140, 80, 2)])
    tree("mango", 5, 1400, 1350, G2, BARK, [(700, 1290, 84), (680, 1080, 66), (720, 860, 56), (700, 640, 40), (706, 500, 16)], [(330, 640, 260, 180, 0), (1070, 630, 260, 180, 0), (700, 280, 330, 190, 0), (300, 470, 230, 170, 1), (1080, 440, 240, 170, 1), (700, 420, 330, 220, 2), (480, 720, 190, 110, 2), (930, 720, 190, 110, 2)], 32, .2, fruit=(mango, 7), droop=.7)
    tree("flame", 8, 1500, 1200, RED, PALE, [(760, 1140, 58), (720, 940, 46), (760, 760, 40), (730, 560, 26)], [(380, 520, 300, 120, 0), (1120, 500, 300, 120, 0), (740, 300, 330, 130, 0), (330, 410, 250, 105, 1), (1150, 400, 260, 110, 1), (740, 390, 360, 140, 2)], 24, .3, fruit=(blossom, 9), droop=.2)
    tree("gold", 11, 900, 1500, GOLD, PALE, [(450, 1440, 40), (470, 1160, 32), (440, 860, 26), (455, 560, 16)], [(300, 640, 170, 130, 0), (620, 600, 170, 130, 0), (450, 280, 190, 160, 0), (270, 470, 160, 120, 1), (640, 420, 160, 130, 1), (450, 420, 200, 170, 2), (520, 760, 130, 80, 2)], 24, .3)
    tree("rose", 14, 1000, 1150, PINK, BARK, [(500, 1090, 44), (470, 900, 36), (520, 720, 30), (500, 520, 18)], [(270, 560, 200, 130, 0), (740, 540, 200, 130, 0), (500, 270, 230, 150, 0), (260, 410, 180, 120, 1), (750, 390, 180, 120, 1), (500, 390, 240, 160, 2)], 20, .34, fruit=(lambda x, y: flower(x, y, 13, "#fbe3e6"), 12))
    # banyan: a wide roof on many hanging roots
    seed(21); W, H = 2200, 1500; hang = ""
    for i in range(26):
        x = R.uniform(260, 1940); top = R.uniform(560, 720)
        if abs(x - 1100) < 190: continue
        thick = R.choice([4, 6, 9, 22, 30]); bot = 1440 if thick > 15 else R.uniform(900, 1300); hang += wood([(x + R.uniform(-20, 20), bot, thick * (1.2 if thick > 15 else .6)), (x + R.uniform(-16, 16), (top + bot) / 2, thick * .8), (x, top, thick)], PALE if thick < 15 else BARK, None, .8, iw=3)
    limbs = ""; tr = roots(1100, 1440, 150, BARK, 7) + "".join(wood([(1100 + s * 60, 1440, 50), (1100 + s * 95, 1150, 44), (1100 + s * 60, 880, 40), (1100 + s * 150, 640, 30)], BARK, "#7c9a45", iw=4) for s in (-1.4, 1.4, -.7, .7)) + wood([(1100, 1446, 230), (1096, 1330, 135), (1080, 1150, 100), (1120, 900, 96), (1100, 640, 66), (1110, 460, 30)], BARK, "#7c9a45")
    for s in (-1, 1): limbs += wood([(1100 + s * 10, 900, 74), (1100 + s * 380, 700, 50), (1100 + s * 800, 640, 20)], BARK, "#7c9a45") + wood([(1100 + s * 10, 760, 54), (1100 + s * 300, 540, 34), (1100 + s * 620, 420, 12)], BARK)
    save("banyan_0", W, H, "".join(clump(x, y, rx, ry, [mix(k, "#2c5560", .28) for k in G1], 32, .8, .3, rib=False) for x, y, rx, ry in [(420, 560, 330, 190), (1780, 560, 330, 190), (800, 400, 380, 210), (1400, 400, 380, 210), (1100, 260, 400, 180)])); save("banyan_1", W, H, hang + limbs + tr)
    save("banyan_2", W, H, "".join(clump(x, y, rx, ry, G1, 32, 1, .3) for x, y, rx, ry in [(330, 520, 270, 160), (1870, 520, 270, 160)])); save("banyan_3", W, H, "".join(clump(x, y, rx, ry, G1, 32, 1, .3) for x, y, rx, ry in [(700, 430, 310, 180), (1500, 430, 310, 180), (1100, 330, 400, 210)]))
    # palm
    def frond(x, y, a, L, cols):
        o = []; p = [];
        for i in range(12): k = i / 11; p.append((x + math.cos(a) * L * k, y + math.sin(a) * L * k + (k * k) * L * .62))
        for i in range(34):
            k = .08 + i / 34 * .92; j = min(10, int(k * 11)); u = k * 11 - j; px = p[j][0] + (p[j + 1][0] - p[j][0]) * u; py = p[j][1] + (p[j + 1][1] - p[j][1]) * u; t = math.atan2(p[j + 1][1] - p[j][1], p[j + 1][0] - p[j][0]); l = L * .30 * math.sin(math.pi * (k * .85 + .12)) + 14
            for s in (-1, 1): c = ramp(cols, .62 - s * .22 * (1 if math.cos(a) > 0 else -1) + R.uniform(-.1, .1)); o.append(leaf(px, py, l, t + s * .75 + .25 * (1 if math.cos(t) > 0 else -1), .07, c, mix(c, INK, .7), 2.4))
        return "".join(o) + taper(p, 11, 2, mix(cols[1], INK, .5)) + taper(p, 6, 1, cols[3])
    seed(31); T = [(300, 1540, 40), (330, 1200, 28), (390, 850, 24), (480, 480, 20)]; save("palm_0", 1000, 1600, "".join(frond(480, 480, a, R.uniform(330, 400), [mix(k, "#2c5560", .3) for k in G2]) for a in (-2.6, -.6, -1.6, .1, 3.0)))
    save("palm_1", 1000, 1600, roots(300, 1540, 34, PALE, 5) + wood(T, PALE, None, .5, True)); save("palm_2", 1000, 1600, "".join(frond(480, 480, a, R.uniform(340, 420), G2) for a in (-2.95, -.2, -2.2, -.95, -1.5, 2.75, .4)) + "".join('<circle cx="%d" cy="%d" r="30" fill="%s" stroke="%s" stroke-width="5"/>' % (480 + dx, 500 + dy, c, INK) + '<circle cx="%d" cy="%d" r="8" fill="#e9d48a" opacity=".7"/>' % (470 + dx, 490 + dy) for dx, dy, c in ((-34, 14, "#8a6a34"), (30, 20, "#7a5a2c"), (0, 40, "#a07f3e"))))
    # bamboo
    for v in (0, 1):
        seed(41 + v); o = ""
        for i in range(7):
            x = 200 + i * 62 + R.uniform(-24, 24); b = R.uniform(-150, 150); w = R.uniform(13, 21); cs = R.choice([["#2f4a2a", "#55783a", "#86a24c", "#d5d98a"], ["#4a4a22", "#7f7a34", "#b7a94e", "#ecdf9a"]]); T = [(x + b * k * k, 1650 - 1560 * k, w * (1 - .55 * k)) for k in [j / 10 for j in range(11)]]; o += wood(T, cs if not v else [mix(c, "#2c5560", .3) for c in cs], None, .2, iw=3)
            for j in range(1, 11): px, py, a, ww = along(T, j / 11); o += line([(px - ww * 1.15, py), (px, py + 5), (px + ww * 1.15, py)], INK, 5) + line([(px - ww, py - 5), (px, py - 1), (px + ww, py - 5)], cs[3], 3)
            for j in range(26):
                k = R.uniform(.35, 1); px, py, a, ww = along(T, k); s = R.choice([-1, 1]); q = (px + s * R.uniform(40, 120), py - R.uniform(0, 50)); o += line([(px, py), ((px + q[0]) / 2, q[1] - 6), q], "#4a5a2a", 3)
                for m in range(6): c = jit(ramp(G2 if not v else OL, R.uniform(.35, .95))); o += leaf(q[0] - s * m * 9, q[1] + R.uniform(-4, 4), R.uniform(42, 74), (0.5 if s > 0 else 2.6) + R.uniform(-.7, .7), .1, c, mix(c, INK, .7), 2)
        save("bamboo%d" % v, 800, 1700, o)
if __name__ == "__main__": main(); render()
