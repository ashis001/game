from ink import *
from trees import G1, G2, OL, GOLD, RED, PINK, BARK
W = 4096
def tiled(body): return '<defs><g id="b">%s</g></defs><use href="#b" x="-%d"/><use href="#b" x="%d"/><use href="#b"/>' % (body, W, W)
def peak(cx, by, w, h, cols, ink, iw, steep=1.5, green=None, fall=False, det=1.):
    """one mountain: a rough outline, a lit left side, a shaded right side, ribs and small ink strokes"""
    n = 26; top = []
    for i in range(n + 1): u = i / n * 2 - 1; y = (1 - abs(u) ** (1 / steep)) if steep > 1 else 1 - abs(u); top.append((cx + u * w, by - max(0, (1 - abs(u) ** steep)) * h * (1 + R.uniform(-.05, .05)) + 0))
    d = "M" + "L".join("%s %s" % (f(x), f(y)) for x, y in top) + "L%s %sL%s %sZ" % (f(cx + w * 1.7), f(by + 420), f(cx - w * 1.7), f(by + 420)); _g[0] += 1; c = "c%d" % _g[0]; a = min(top, key=lambda p: p[1])
    o = '<defs><clipPath id="%s"><path d="%s"/></clipPath></defs>' % (c, d) + path(d, cols[1], ink, iw) + '<g clip-path="url(#%s)">' % c
    rg = [a]; 
    while rg[-1][1] < by + 200: rg.append((rg[-1][0] + R.uniform(-.09, .13) * w, rg[-1][1] + h * R.uniform(.07, .13)))
    o += path("M" + "L".join("%s %s" % (f(x), f(y)) for x, y in rg + [(cx + w * 1.2, by + 300), (cx + w * 1.2, by - h * 1.3)]) + "Z", cols[0])
    for i in range(int(13 * det)): # ribs running down: bright on the lit side, dark on the shaded one
        u = R.uniform(-.9, .85); y0 = by - max(0, 1 - abs(u) ** steep) * h * R.uniform(.55, .98); x0 = cx + u * w; L = h * R.uniform(.25, .7); s = .25 if u > 0 else -.25; lit = u < .05; p = [(x0 + s * L * k + R.uniform(-.02, .02) * w, y0 + L * k) for k in (0, .3, .6, 1)]; q = [(x + R.uniform(.03, .10) * w * k, y) for (x, y), k in zip(p, (0, .9, 1.2, .3))]
        o += path("M" + "L".join("%s %s" % (f(x), f(y)) for x, y in p + q[::-1]) + "Z", (cols[2] if R.random() < .65 else cols[3]) if lit else (mix(cols[0], ink, .3) if R.random() < .6 else cols[1]), op=.85) + taper(p, iw * .8, .5, ink, .5)
    for i in range(int(60 * det)): x, y = cx + R.uniform(-1, 1) * w, by - R.random() * h; o += taper([(x, y), (x + R.uniform(-8, 8), y + R.uniform(14, 44))], 2.4, .4, ink, .35)
    if fall:
        x = cx - w * .16; y = by - h * .62; p = [(x + R.uniform(-6, 6), y + k * h * .11) for k in range(9)]; o += taper(p, 9, 26, cols[3]) + taper(p, 5, 17, "#ffffff", .9)
    if green:
        for i in range(int(110 * det)):
            u = R.uniform(-1, 1); k = R.random() ** .6; x, y = cx + u * w, by - max(0, 1 - abs(u) ** steep) * h * (1 - k * .8) + 4; r = R.uniform(9, 24); g = green[2] if u < 0 else green[1]; o += path(smooth(blob(x, y + r * .4, r * 1.3, r * .8, .12, 8)), jit(green[0], .01, .03, .02)) + path(smooth(blob(x - r * .2, y, r, r * .55, .12, 8)), jit(g, .01, .04, .03))
    return o + "</g>"
from ink import _g
def puff(x, y, r, cols, ink, trunk=None, by=0, n=5):
    o = ""
    if trunk: o += taper([(x + R.uniform(-8, 8), by), (x, y + r * .3)], r * .20, r * .10, ink) + taper([(x + 2, by), (x, y + r * .3)], r * .12, r * .06, trunk)
    L = [(x + R.uniform(-.6, .6) * r, y + R.uniform(-.45, .35) * r, r * R.uniform(.45, .7)) for _ in range(n)]
    for a, b, c in L: o += path(smooth(blob(a, b, c, c * .85, .1, 10)), ink, ink, max(2, r * .05))
    for a, b, c in L: o += path(smooth(blob(a, b, c, c * .85, .1, 10)), cols[1])
    for a, b, c in sorted(L, key=lambda t: t[1] - t[0] * -.2, reverse=True):
        o += path(smooth(blob(a - c * .16, b - c * .18, c * .8, c * .64, .12, 10)), cols[2]) + path(smooth(blob(a - c * .3, b - c * .36, c * .48, c * .34, .14, 9)), cols[3])
        for i in range(int(c / 1.0)): t = R.random() * math.tau; z = R.random() ** .5 * 1.06; k = .5 - (math.cos(t) * .3 + math.sin(t) * .6) * z * .75; o += leaf(a + math.cos(t) * c * z, b + math.sin(t) * c * .85 * z, max(11, r * .19), R.uniform(.4, 2.7), .34, jit(ramp(cols, k + R.uniform(-.1, .1)), .01, .03, .02))
    return o
def main():
    air = lambda c, k, a="#a9c6cf": mix(c, a, k)
    seed(1); C = [air(c, .62, "#b9cfd8") for c in ("#4b6072", "#6b8292", "#93a6a8", "#e0d9c2")]; o = ""
    for i in sorted(range(13), key=lambda i: -(i % 3)): o += peak(i / 13 * W + R.uniform(-60, 60), 940, R.uniform(230, 420), R.uniform(420, 860) * (.75 if i % 3 else 1), C, air("#33495c", .45, "#b9cfd8"), 4, R.uniform(.75, 1.3), None, False, .8)
    save("mount0", W, 1100, tiled(o), tile=True, crop=False)
    seed(2); C = [air(c, .36) for c in ("#3f5a5c", "#5d7c72", "#8aa384", "#d3d3a4")]; o = ""
    for i in sorted(range(10), key=lambda i: -(i % 2)): o += peak(i / 10 * W + R.uniform(-90, 90), 960, R.uniform(300, 520), R.uniform(360, 720), C, air("#284244", .3), 5, R.uniform(1.0, 2.3), [air(c, .34) for c in ("#2a4d44", "#40705a", "#719a68")], i in (3, 7), 1.2)
    save("mount1", W, 1100, tiled(o), tile=True, crop=False)
    # the far forest: many small crowns in the mist
    seed(3); o = ""
    pals = [G1, G2, G1, OL, G2, GOLD, G1, G2, G2, OL, G1, G2, OL, G1, G2, G2, G1, G2, OL, G1, PINK, G2, G1, OL]
    o += path(smooth([(0, 430)] + [(x, 400 + R.uniform(-30, 30)) for x in range(128, W, 128)] + [(W, 430)], False) + "L%d 760L0 760Z" % W, air("#2f5d52", .35))
    for row, (y, k, r0, m) in enumerate(((330, .55, 60, 62), (430, .42, 74, 54), (550, .30, 92, 46))):
        for i in R.sample(range(m), m): c = R.choice(pals); o += puff(i / m * W + R.uniform(-30, 30), y + R.uniform(-70, 60), r0 * R.uniform(.8, 1.35), [air(v, k) for v in c], air("#1f3b3a", k * .9), None, 0, 5)
    save("wood0", W, 760, tiled(o), tile=True, crop=False)
    # the middle forest: crowns on trunks, dark and cool between the trunks
    seed(4); i1, g1 = grad([(0, "#2f5a57ff"), (.55, "#24494aff"), (1, "#1d3a3cff")], 0, 0, 0, 1); o = g1 + '<rect x="0" y="330" width="%d" height="880" fill="url(#%s)"/>' % (W, i1)
    for i in range(70): x = R.uniform(0, W); w = R.uniform(8, 30); c = air("#2b4a49", R.uniform(.1, .4)); o += taper([(x, 1200), (x + R.uniform(-20, 20), 800), (x + R.uniform(-30, 30), 440)], w * 1.4, w * .8, c)
    for i in range(16): x = R.uniform(0, W); i2, g2 = grad([(0, "#e9efb8aa"), (1, "#e9efb800")], 0, 0, 0, 1); o += g2 + path("M%d 480l%d 0l-160 640l-%d 0Z" % (x, 60, 90), "url(#%s)" % i2, op=.35)
    for y, k, r0, m in ((230, .30, 130, 34), (330, .22, 135, 30), (440, .14, 150, 26)):
        for i in R.sample(range(m), m): c = R.choice(pals); o += puff(i / m * W + R.uniform(-50, 50), y + R.uniform(-90, 80), r0 * R.uniform(.8, 1.3), [air(v, k) for v in c], air("#16302f", k * .8), air("#8a7358", k) if R.random() < .6 else None, 1190, 7)
    for i in R.sample(range(60), 60): c = R.choice((G1, G2, OL, G1)); o += puff(i / 60 * W + R.uniform(-30, 30), 1080 + R.uniform(-60, 70), R.uniform(60, 120), [air(v, .10) for v in c], "#16302f", None, 0, 5)
    save("wood1", W, 1200, tiled(o), tile=True, crop=False)
    # the path seen from above: grass, trodden earth, grass (2048 x 1024)
    global_w = 2048
    def t2(b): return '<defs><g id="b">%s</g></defs><use href="#b" x="-2048"/><use href="#b" x="2048"/><use href="#b"/>' % b
    seed(5); E = ["#6e4b33", "#946844", "#b98a5a", "#dcb583", "#f0d6a6"]; o = '<rect x="0" y="0" width="2048" height="1024" fill="#5f8a3c"/>'
    for i in range(900): y = R.uniform(0, 1024); c = jit(ramp(G1, R.uniform(.35, .75))); x = R.uniform(0, 2048); o += '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" opacity=".6"/>' % (f(x), f(y), f(R.uniform(20, 70)), f(R.uniform(8, 26)), c)
    ed = lambda y, s: [(x, y + math.sin(x / 2048 * math.tau * 3) * 26 * s + math.sin(x / 2048 * math.tau * 7 + 1) * 15 + (0 if x in (0, 2048) else R.uniform(-12, 12))) for x in range(0, 2049, 64)]
    a, b = ed(300, 1), ed(790, -1); o += path("M" + smooth(a, False)[1:] + "L" + smooth(b[::-1], False)[1:] + "Z", E[1], "#4f3a29", 12)
    a2, b2 = [(x, y + 26) for x, y in a], [(x, y - 22) for x, y in b]; o += path("M" + smooth(a2, False)[1:] + "L" + smooth(b2[::-1], False)[1:] + "Z", E[2])
    for i in range(420): x, y = R.uniform(0, 2048), R.uniform(345, 750); o += '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" opacity=".45"/>' % (f(x), f(y), f(R.uniform(16, 90)), f(R.uniform(4, 15)), R.choice(E[1:]))
    for i in range(200): x, y = R.uniform(0, 2048), R.uniform(335, 760); r = R.uniform(4, 17); c = jit(R.choice(("#a89a86", "#8d8376", "#c7b699", "#7e6a55"))); o += '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" stroke="#4a3a2e" stroke-width="2.5"/><ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="#fff3d4" opacity=".5"/>' % (f(x), f(y), f(r * 1.4), f(r * .8), c, f(x - r * .3), f(y - r * .28), f(r * .6), f(r * .25))
    for i in range(90): x, y = R.uniform(0, 2048), R.uniform(340, 750); o += line([(x, y), (x + R.uniform(20, 60), y + R.uniform(-6, 6)), (x + R.uniform(70, 130), y + R.uniform(-10, 10))], "#5b4130", 2, .5)
    for i in range(70): x, y = R.uniform(0, 2048), R.uniform(330, 770); c = jit(R.choice(("#c9822f", "#a8b04a", "#d9573a", "#7f9a45", "#e6bd55"))); o += leaf(x, y, R.uniform(20, 38), R.random() * 6.3, .26, c, mix(c, INK, .6), 2)
    for y0, y1, n in ((0, 330, 620), (760, 1024, 520)):
        for y in sorted(R.uniform(y0, y1) for _ in range(n)): o += grass(R.uniform(0, 2048), y + 14, R.uniform(24, 52), G1, 6, .7, 4)
    for i in range(60): o += flower(R.uniform(0, 2048), R.choice((R.uniform(10, 260), R.uniform(840, 1010))), R.uniform(8, 13), R.choice(("#f4e3b0", "#f0b8c4", "#f6cf5a", "#ffffff")))
    save("path", 2048, 1024, t2(o), tile=True, crop=False)
    # the cut side of the ground
    seed(6); i1, g1 = grad([(0, "#7c5437ff"), (.35, "#5f4030ff"), (1, "#2c2a30ff")], 0, 0, 0, 1); o = ""
    for y, c in ((150, "#8a5e3c"), (270, "#6a4735"), (420, "#533a33"), (560, "#3f3233")):
        p = [(x, y + math.sin(x / 2048 * math.tau * 2 + y) * 20 + math.sin(x / 2048 * math.tau * 9 + y) * 8) for x in range(0, 2049, 64)]; o += path(smooth(p, False) + "L2048 720L0 720Z", c, "#33262a", 5)
    for i in range(230):
        x, y = R.uniform(0, 2048), R.uniform(70, 690); r = R.uniform(8, 46) * (1.2 - y / 1100); c = mix(jit(R.choice(("#9a8b78", "#b8a685", "#7d6d62"))), "#2f2c33", y / 850); p = blob(x, y, r * 1.35, r, .16, 9); o += path(smooth(p), c, "#2c2226", 4) + path(smooth([(a - r * .15, b - r * .2) for a, b in blob(x, y, r * .85, r * .5, .16, 8)]), mix(c, "#f6e4bd", .3 * (1 - y / 900)))
    for i in range(34):
        x = R.uniform(0, 2048); y = 40; p = []
        for k in range(8): p.append((x, y)); x += R.uniform(-34, 34); y += R.uniform(20, 62)
        o += taper(p, R.uniform(10, 22), 2, "#2c2226") + taper(p, R.uniform(5, 13), 1, "#a9794e")
    o += '<rect width="2048" height="74" fill="#4d7a37"/>'
    for i in range(520): x = R.uniform(0, 2048); c = jit(ramp(G1, R.uniform(.15, .8))); L = R.uniform(40, 120); p = [(x, 40), (x + R.uniform(-12, 12), 40 + L * .5), (x + R.uniform(-26, 26), 40 + L)]; o += taper(p, 15, 2, mix(G1[0], INK, .6)) + taper(p, 10, 1, c)
    save("earth", 2048, 720, t2(o), tile=True, crop=False)
    seed(7); o = "".join(grass(R.uniform(0, 2048), 196, R.uniform(70, 165), R.choice((G1, G1, OL)), 9, .5, 6) for _ in range(170)) + "".join(flower(R.uniform(0, 2048), R.uniform(60, 150), R.uniform(11, 17), R.choice(("#f4e3b0", "#f0b8c4", "#f6cf5a", "#ffffff"))) for _ in range(26)); save("fringe", 2048, 200, t2(o), tile=True, crop=False)
    # water with light on it
    seed(8); o = '<rect width="2048" height="1024" fill="#2f7f86"/>'
    for i in range(420): x, y = R.uniform(0, 2048), R.uniform(0, 1024); L = R.uniform(40, 260); o += taper([(x, y), (x + L * .3, y - R.uniform(2, 9)), (x + L * .7, y + R.uniform(2, 9)), (x + L, y)], R.uniform(3, 12), 1, R.choice(("#246a75", "#3f98990", "#5fb7ac", "#a9dfc9", "#256f7c"))[:7], .7)
    save("water", 2048, 1024, t2('<g>%s</g>' % o), .5, tile=True, crop=False)
if __name__ == "__main__": main(); render()
