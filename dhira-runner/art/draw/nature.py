from ink import *
from trees import G1, G2, OL, GOLD, RED, PINK, BARK, PALE, RUST, roots
def fern(x, y, L, cols, n=9, spread=1.25):
    o = ""
    for i in sorted(range(n), key=lambda i: -abs(i - (n - 1) / 2)):
        a = -math.pi / 2 + (i / (n - 1) - .5) * 2 * spread + R.uniform(-.08, .08); l = L * R.uniform(.8, 1.05); p = [(x + math.cos(a) * l * k, y + math.sin(a) * l * k + k * k * l * .34 * (abs(math.cos(a)) + .15)) for k in [j / 10 for j in range(11)]]
        for j in range(1, 11):
            for m in (0, .5):
                k = min(9.99, j - 1 + m); q = int(k); u = k - q; px, py = p[q][0] + (p[q + 1][0] - p[q][0]) * u, p[q][1] + (p[q + 1][1] - p[q][1]) * u; t = math.atan2(p[q + 1][1] - p[q][1], p[q + 1][0] - p[q][0]); w = l * .26 * math.sin(math.pi * (k / 10 * .86 + .12))
                for s in (-1, 1): c = jit(ramp(cols, .60 + (.2 if (s < 0) == (math.cos(a) > 0) else -.18)), .01, .05, .05); o += leaf(px, py, w + 5, t + s * 1.05, .17, c, mix(c, INK, .65), 1.8)
        o += taper(p, 6, 1, mix(cols[1], INK, .4))
    return o
def broad(x, y, L, cols, n=6, spread=1.05, stripe=True, wide=.21): # banana-like leaves
    o = ""
    for i in sorted(range(n), key=lambda i: -abs(i - (n - 1) / 2) + R.uniform(-.4, .4)):
        a = -math.pi / 2 + (i / max(1, n - 1) - .5) * 2 * spread + R.uniform(-.1, .1); l = L * R.uniform(.75, 1.05); b = .20 * (1 if math.cos(a) > 0 else -1); c = jit(ramp(cols, R.uniform(.38, .72)), .012, .05, .04); ink = mix(cols[0], INK, .7); ca, sa = math.cos(a), math.sin(a)
        P = lambda u, v: (x + (u * ca - v * sa) * l, y + (u * sa + v * ca) * l); mid = lambda u: b * u * u
        up = [P(u, mid(u) - wide * math.sin(math.pi * min(1, u * 1.02) ** .75) * (1 if u < 1 else 0)) for u in [j / 9 for j in range(10)]]; dn = [P(u, mid(u) + wide * math.sin(math.pi * min(1, u * 1.02) ** .75)) for u in [j / 9 for j in range(10)]]; md = [P(u, mid(u)) for u in [j / 9 for j in range(10)]]
        o += taper([(x, y), P(.05, 0)], 12, 9, ink) + path(smooth(up + dn[::-1]), c, ink, 5); lit = up if ca * 1 >= 0 else dn; o += path(smooth(lit + md[::-1]), mix(c, cols[4], .38))
        if stripe:
            for j in range(3, 19): u = j / 20; m0 = P(u, mid(u)); g = min(1, u + .10); s = wide * math.sin(math.pi * g ** .75) * .92; o += line([m0, P(g, mid(g) - s)], ink, 1.6, .5) + line([m0, P(g, mid(g) + s)], ink, 1.6, .5)
        o += taper(md, 8, 1.5, mix(cols[4], "#ffffff", .15))
    return o
def heart(x, y, L, a, c, ink): # a round lotus or taro leaf seen from the side
    return leaf(x, y, L, a, .5, c, ink, 4, mix(c, "#fff6c0", .4)) + "".join(line([(x + math.cos(a) * L * .15, y + math.sin(a) * L * .15), (x + math.cos(a + s) * L * .62, y + math.sin(a + s) * L * .62)], ink, 1.5, .45) for s in (-.45, -.22, .22, .45))
def main():
    seed(1); save("fern", 1000, 480, fern(500, 460, 330, G1)); seed(2); save("fern2", 1000, 480, fern(500, 460, 320, OL, 8))
    seed(3); save("broad", 1800, 1000, broad(900, 980, 860, G2, 8, .95)); seed(4); save("broad2", 1500, 800, broad(750, 780, 640, G1, 7, 1.2))
    seed(5); save("bush", 800, 520, clump(400, 300, 350, 200, G1, 26, 1, .28)); seed(6); save("bush2", 800, 480, clump(400, 280, 350, 180, OL, 22, 1, .3, fruit=(lambda x, y: flower(x, y, 17, R.choice(["#e9738d", "#f3a6b5", "#f6d9dc"])), 26)))
    seed(7); save("bush3", 640, 420, clump(320, 240, 270, 150, GOLD, 22, 1, .3))
    for i, c in enumerate((G1, OL, ["#38491f", "#5f7a2e", "#93a944", "#c9cf6e", "#f0eaa6"])): seed(9 + i); save("grass%d" % i, 560, 300, "".join(grass(x, 290, R.uniform(130, 230), c, 12, .5, 7) for x in range(70, 520, 62)))
    seed(14); o = ""
    for i in range(15): x = 60 + i * 34 + R.uniform(-10, 10); h = R.uniform(170, 330); b = R.uniform(-30, 30); o += line([(x, 400), (x + b * .3, 400 - h * .5), (x + b, 400 - h)], "#4d6b35", 5) + "".join(leaf(x + b * k, 400 - h * k, 46, -1.5 + R.choice((-.9, .9)), .16, jit("#6d9247"), INK, 2) for k in (.2, .4, .6)) + flower(x + b, 400 - h, R.uniform(24, 36), R.choice(["#e8622f", "#f4a62a", "#f7cf4d", "#e88aa6", "#f5ecd8"]), 7)
    save("flowers", 600, 420, o + "".join(grass(x, 410, 110, G1, 9, .6, 6) for x in range(60, 580, 70)))
    seed(15); o = ""
    for i in range(9): x = 250 + i * 60; h = R.uniform(130, 330); b = R.uniform(-60, 60); o += taper([(x, 430), (x + b * .3, 430 - h * .5), (x + b, 430 - h)], 9, 6, "#54733c") + heart(x + b - 6, 430 - h, R.uniform(110, 170), R.choice([.5, 2.6, .2, 2.9]), jit(ramp(G2, R.uniform(.45, .8))), INK)
    save("taro", 960, 440, o)
    seed(16); o = ""
    for i in range(12): x, y, r = 60 + i * 62 + R.uniform(-20, 20), R.uniform(150, 200), R.uniform(46, 78); c = jit(ramp(G2, R.uniform(.45, .8))); o += '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" stroke="%s" stroke-width="4"/>' % (f(x), f(y), f(r), f(r * .3), c, INK) + "".join(line([(x, y), (x + math.cos(t) * r * .85, y + math.sin(t) * r * .25)], INK, 1.5, .4) for t in [k * .7 for k in range(9)])
    for x, y, s in ((170, 150, 1), (420, 160, 1.25), (640, 145, .9)): o += "".join(leaf(x, y, 74 * s, -math.pi / 2 + a, .26, mix("#f6dfe4", "#d9668c", abs(a) / 1.6), "#6a2c48", 3) for a in (-1.4, 1.4, -1, 1, -.55, .55, 0)) + ""
    save("lotus", 800, 240, o)
    for i, (w, h) in enumerate(((190, 210), (260, 170), (130, 120))): seed(20 + i); save("rock%d" % i, 640, 330, rock(320, 300, w, h, iw=5) + grass(320 - w * .8, 312, 70, G1, 9, .6, 6) + grass(320 + w * .7, 312, 90, G1, 11, .6, 6))
    seed(24); save("crag", 900, 1300, rock(500, 1280, 330, 1180, ("#4c4640", "#786c5e", "#a59880", "#d6c8a4")) + rock(270, 1290, 220, 700, ("#4c4640", "#786c5e", "#a59880", "#d6c8a4")) + clump(480, 130, 190, 90, G1, 22) + clump(230, 610, 150, 60, G1, 20))
    # ---- things on the path
    seed(30); log = wood([(230, 190, 24), (205, 95, 18), (165, 60, 10)], BARK, None, 1) + wood([(60, 210, 74), (330, 204, 70), (600, 212, 66)], BARK, "#7c9a45") + '<ellipse cx="604" cy="212" rx="30" ry="67" fill="#d2ab78" stroke="%s" stroke-width="7"/>' % INK + "".join('<ellipse cx="604" cy="212" rx="%d" ry="%d" fill="none" stroke="#8a5d3c" stroke-width="3"/>' % (30 * k, 67 * k) for k in (.75, .5, .25)) + clump(160, 60, 60, 38, G1, 20)
    for x, r in ((380, 30), (430, 22), (345, 18)): log += path("M%d 140q%d -%d %d 0Z" % (x - r, r, r * 1.9, r * 2), "#d9683f", INK, 5) + path("M%d 140h%dv22h-%dz" % (x - r * .28, r * .56, r * .56), "#f1e2bd", INK, 4) + "".join('<circle cx="%d" cy="%d" r="3.5" fill="#fbeccb"/>' % (x + d, 130 - abs(d) * -.2) for d in (-8, 4))
    save("log", 720, 300, log + grass(120, 296, 80, G1) + grass(520, 296, 90, G1))
    seed(31); o = ""
    for i in range(15):
        x = 330 + R.uniform(-60, 60); a = -math.pi / 2 + (i / 14 - .5) * 2.5; L = R.uniform(210, 330); p = [(x + math.cos(a) * L * k, 330 + math.sin(a) * L * k + k * k * 120) for k in (0, .25, .5, .75, 1)]; o += taper(p, 24, 6, INK) + taper(p, 15, 2.5, R.choice(["#7c3f3a", "#94553f", "#6d4a3a"]))
        for j in range(8): u = R.uniform(.15, .95) * 4; q = min(3, int(u)); u -= q; px, py = p[q][0] + (p[q + 1][0] - p[q][0]) * u, p[q][1] + (p[q + 1][1] - p[q][1]) * u; o += leaf(px, py, 38, R.random() * 6.3, .09, "#efdcb0", INK, 2.5)
        for j in range(3): u = R.uniform(.3, 1); o += leaf(p[2][0] + (p[4][0] - p[2][0]) * u, p[2][1] + (p[4][1] - p[2][1]) * u, 40, R.random() * 6.3, .3, jit("#7f9145"), INK, 2.5)
    save("thorn", 680, 350, o)
    seed(32); o = "".join(wood([(80 + i * 72 + R.uniform(-5, 5), 640, 30), (80 + i * 72, 330, 28), (80 + i * 72 + R.uniform(-8, 8), 40 + R.uniform(0, 60), 27)], ["#55552a", "#8b8a3c", "#bdb255", "#ece1a0"], None, .3, True, iw=4) for i in range(6)); rope = lambda y: "".join(line([(40, y + d), (250, y + d + 10), (480, y + d)], INK if k == 0 else "#d9b679", 12 if k == 0 else 6) for d in (0, 14, 28) for k in (0, 1))
    save("gate", 540, 660, o + rope(190) + rope(440) + path("M205 250l110 90m0 -90l-110 90", "none", INK, 26) + path("M205 250l110 90m0 -90l-110 90", "none", "#d8533a", 14))
    seed(33); o = wood([(30, 130, 66), (420, 110, 54), (820, 160, 40), (1180, 120, 22)], BARK, "#7c9a45") + "".join(wood([(x + R.uniform(-20, 20), 130 + L, 4), (x + R.uniform(-9, 9), 130 + L * .5, 7), (x, 140, 10)], PALE, None, .5, iw=3) for x, L in ((130, 230), (230, 300), (330, 210), (470, 290), (560, 330), (690, 240), (800, 280), (930, 190)))
    save("branch", 1240, 480, o + clump(330, 60, 200, 56, G1, 24) + clump(900, 80, 230, 66, G1, 24))
    # ---- people live here
    seed(40)
    def hut(name, wall, W=1100, H=900):
        o = "".join(wood([(x, 860, 20), (x, 480, 17)], BARK, None, 1, iw=4) for x in (210, 890)); o += path("M250 860L262 470L840 470L852 860Z", wall[1], INK, 8) + path("M250 860L262 470L430 470L420 860Z", wall[2], None) + path("M260 470L840 470L842 540L262 540Z", wall[0], op=.55)
        for i in range(90): x, y = R.uniform(270, 830), R.uniform(490, 850); o += taper([(x, y), (x + R.uniform(8, 40), y + R.uniform(-3, 3))], 3, 1, R.choice([wall[0], wall[3]]), .45)
        o += path("M470 860L474 610Q550 540 626 610L630 860Z", "#2f2a2c", INK, 9) + path("M474 612Q550 542 626 612L618 640Q550 575 482 640Z", "#c9793f", INK, 4) + "".join(path("M%d %dh70v80h-70z" % (x, 610), "#3a3236", INK, 8) + "".join(line([(x + 17 * k, 612), (x + 17 * k, 688)], "#a5794c", 7) for k in (1, 2, 3)) for x in (330, 720))
        for i in range(17): x = 262 + i * 34.5; o += '<circle cx="%s" cy="800" r="8" fill="#f6ead0" opacity=".9"/><path d="M%s 822l16 14l-16 14l-16 -14z" fill="none" stroke="#f6ead0" stroke-width="4" opacity=".9"/>' % (f(x), f(x)) if not 440 < x < 660 else ""
        o += path("M120 520Q300 250 550 90Q800 250 980 520Q760 560 550 548Q330 560 120 520Z", "#6b4c2a", INK, 9)
        for r in range(13):
            y = 130 + r * 32; hw = 40 + r * 31
            for i in range(int(hw / 7)): x = 550 + R.uniform(-1, 1) * hw; L = R.uniform(44, 76); d = (x - 550) / 430; c = ramp(["#7a5830", "#a37a40", "#d0a458", "#eccb84"], .55 - d * .5 + R.uniform(-.25, .25)); o += taper([(x, y), (x + d * L * .55, y + L * .6), (x + d * L * 1.0, y + L)], 11, 5, mix(c, INK, .5)) + taper([(x, y), (x + d * L * .55, y + L * .6), (x + d * L * 1.0, y + L)], 7, 3, c)
        o += path(smooth([(500, 112), (550, 66), (600, 112), (550, 150)]), "#c98f4b", INK, 6) + line([(505, 116), (550, 132), (596, 116)], INK, 6)
        save(name, W, H, o + broad(960, 880, 330, G2, 6, .9) + grass(180, 885, 110, G1, 14) + "".join(path(smooth([(x - 40, 800), (x - 24, 760), (x + 24, 760), (x + 40, 800), (x + 34, 850), (x, 872), (x - 34, 850)]), "#b8623a", INK, 6) + path("M%d 752h56v14h-56z" % (x - 28), "#d98450", INK, 5) + line([(x - 34, 806), (x, 814), (x + 34, 806)], "#f3ddb0", 5) for x in (690, 775)))
    hut("hut", ("#8d5a3c", "#c58a5c", "#dba677", "#f0cfa2")); seed(41); hut("hut2", ("#5f7482", "#8fa6a8", "#b4c5bd", "#e4e6d0"))
    ST = ("#5a524c", "#8a7e6f", "#b7a98e", "#e3d5b0"); seed(43)
    def block(x, y, w, h): c = jit(ramp(ST, R.uniform(.35, .75))); o = path("M%s %sh%sv%sh-%sz" % (f(x), f(y), f(w), f(h), f(w)), c, INK, 6) + path("M%s %sh%sl-8 8h-%sv%sl-8 8z" % (f(x + 3), f(y + 3), f(w - 6), f(w - 22), f(h - 22)), mix(c, "#fff2cf", .4)); return o + "".join(taper([(x + R.uniform(.1, .8) * w, y + R.uniform(.1, .9) * h), (x + R.uniform(.1, .9) * w, y + R.uniform(.1, .9) * h)], 2.5, .5, INK, .3) for _ in range(3))
    def col(x, top, w=110): o = "".join(block(x + R.uniform(-5, 5), y, w, 78) for y in range(top, 1000, 80)); return o + block(x - 18, 1000, w + 36, 60)
    arch = col(90, 380) + col(800, 330)
    for i in range(13): t = math.pi + i / 12 * math.pi; cx, cy = 500 + math.cos(t) * 355, 380 + math.sin(t) * 300; a = math.degrees(t) + 90; arch += '<g transform="translate(%s %s) rotate(%s)">%s</g>' % (f(cx), f(cy), f(a), block(-50, -52, 100, 104))
    lot = "".join(leaf(500, 96, 60, -math.pi / 2 + a, .3, "#d8c69a", INK, 5) for a in (-1.1, 1.1, -.55, .55, 0)); vines = "".join("".join(leaf(x + math.sin(k * .5) * 10, y0 + k * 17, 34, R.uniform(.3, 2.8), .32, jit(ramp(G1, R.uniform(.4, .8))), INK, 2.4) for k in range(n)) for x, y0, n in ((170, 330, 18), (250, 220, 15), (420, 130, 9), (690, 170, 14), (850, 330, 22), (900, 340, 13)))
    save("arch", 1000, 1080, arch + lot + vines + clump(210, 260, 110, 54, G1, 20) + grass(110, 1070, 120, G1, 14) + grass(880, 1070, 130, G1, 14)); seed(44)
    save("pillar", 420, 900, "".join(block(150 + R.uniform(-5, 5), y, 120, 78) for y in range(230, 800, 80)) + block(110, 800, 200, 80) + block(120, 160, 180, 66) + "".join(leaf(210, 160, 56, -math.pi / 2 + a, .3, "#d8c69a", INK, 5) for a in (-1.1, 1.1, -.5, .5, 0)) + "".join(leaf(170 + math.sin(k * .5) * 12, 200 + k * 18, 36, R.uniform(.3, 2.8), .32, jit(ramp(G1, R.uniform(.4, .8))), INK, 2.4) for k in range(26)) + grass(110, 890, 110, G1) + grass(320, 890, 100, G1))
    seed(45); o = wood([(120, 980, 22), (128, 500, 18), (118, 90, 14)], BARK, None) + wood([(120, 120, 11), (300, 96, 7)], BARK, None) + line([(270, 100), (272, 190)], INK, 5) + path("M225 190h94l18 40l-24 120h-82l-24 -120z", "#e8a63c", INK, 8) + path("M240 236h64l-12 96h-40z", "#fff0b0") + path("M214 190h116l-30 -34h-56z", "#8a4a30", INK, 7); save("lamp", 400, 1000, o + grass(120, 995, 90, G1))
    # ---- comb with honey, and the big honey tree
    def comb(x, y, w, h):
        o = path(smooth([(x - w, y), (x - w * .4, y - h * .1), (x + w * .5, y - h * .08), (x + w, y), (x + w * .75, y + h * .6), (x + w * .1, y + h), (x - w * .7, y + h * .62)]), "#c9791f", INK, 7); s = w * .17
        for r in range(int(h / s / .87)):
            for c in range(-6, 7):
                px, py = x + (c + (r % 2) * .5) * s * 1.0, y + r * s * .87 + s * .2; k = (py - y) / h
                if abs(px - x) < w * (.93 - k * k * .85) and k < .88: o += '<path d="M%s" fill="%s" stroke="#8a4b14" stroke-width="2.5"/>' % ("L".join("%s %s" % (f(px + math.sin(t) * s * .52), f(py + math.cos(t) * s * .52)) for t in [j * math.pi / 3 for j in range(6)]) + "Z", ramp(["#e08a1e", "#f6b83a", "#ffe08a"], .85 - k * .6 - (px - x) / w * .3 + R.uniform(-.15, .15)))
        return o + path(smooth([(x - w * .1, y + h * .8), (x + w * .12, y + h * .8), (x + w * .08, y + h * 1.25), (x, y + h * 1.34), (x - w * .06, y + h * 1.2)]), "#f9b52c", INK, 5) + '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="#fff3bd" opacity=".8"/>' % (f(x - w * .02), f(y + h * 1.1), f(w * .03), f(h * .1))
    seed(50); save("comb", 420, 480, comb(210, 60, 170, 280)); seed(51); save("combs", 1100, 480, wood([(20, 60, 40), (560, 50, 32), (1080, 66, 24)], BARK, "#7c9a45") + comb(200, 84, 120, 220) + comb(480, 80, 150, 270) + comb(790, 80, 130, 200) + comb(970, 84, 70, 120))
    # ---- close to the lens, dark and soft
    seed(60); D = [mix(c, "#10201f", .62) for c in G2]; save("near0", 1900, 700, broad(950, 900, 800, D, 6, .8, True, .2), .6); seed(61); save("near1", 1500, 520, fern(750, 640, 520, D, 11), .6); seed(62); save("near2", 1200, 560, wood([(-30, 60, 60), (600, 40, 40), (1240, 90, 20)], [mix(c, "#10201f", .6) for c in BARK]) + clump(330, 130, 300, 120, D, 40) + clump(860, 120, 280, 110, D, 40), .6)
    # ---- clouds
    for i in range(3):
        seed(70 + i); o = ""; W = 1300; L = [(R.uniform(200, 1100), R.uniform(230, 330), R.uniform(70, 170)) for _ in range(16)] + [(650 + R.uniform(-160, 160), R.uniform(150, 230), R.uniform(110, 160)) for _ in range(5)]
        for c, dx, dy, s in (("#a9bccb", 10, 16, 1.0), ("#d5dfe2", 0, 0, .97), ("#f6f3ea", -14, -18, .86), ("#ffffff", -26, -34, .62)): o += "".join('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"/>' % (f(x + dx), f(y + dy), f(r * s * 1.25), f(r * s * .8), c) for x, y, r in L)
        save("cloud%d" % i, W, 520, o, .7)
if __name__ == "__main__": main(); render()
