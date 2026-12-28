from ink import *
from trees import G1, G2
def main():
    seed(4); F = 'font-family="Arial Rounded MT Bold" text-anchor="middle"'
    def word(t, y, s, c0, c1, c2, sp=0):
        i, g = grad([(0, c0), (.5, c1), (1, c2)], 0, 0, 0, 1); a = '<text x="800" y="%d" font-size="%d" letter-spacing="%d" %s ' % (y, s, sp, F)
        return g + a.replace('y="%d"' % y, 'y="%d"' % (y + 14)) + 'fill="#14231f" stroke="#14231f" stroke-width="46" stroke-linejoin="round">%s</text>' % t + a + 'fill="#2a4a3c" stroke="#2a4a3c" stroke-width="26" stroke-linejoin="round">%s</text>' % t + a + 'fill="url(#%s)" stroke="#fff3cf" stroke-width="5" stroke-linejoin="round" paint-order="stroke">%s</text>' % (i, t)
    o = "".join(clump(x, y, rx, ry, p, 30) for x, y, rx, ry, p in ((330, 250, 210, 90, G2), (1270, 240, 210, 90, G2), (800, 160, 330, 90, G1)))
    o += word("Dhira", 330, 300, "#fffdf2", "#f3e6c4", "#d9bf88", 6) + word("RUNNER", 540, 196, "#ffe795", "#f8b72d", "#d87a18", 8)
    for x, L in ((452, 70), (640, 44), (905, 96), (1090, 52), (1200, 80)): o += taper([(x, 528), (x, 540 + L * .6), (x, 540 + L)], 15, 15, "#2a4a3c") + taper([(x, 520), (x, 540 + L * .6), (x, 536 + L)], 9, 10, "#ef9f22") + '<ellipse cx="%d" cy="%d" rx="3" ry="9" fill="#fff0b5"/>' % (x - 3, 530 + L)
    o += "".join(flower(x, y, r, c) for x, y, r, c in ((300, 190, 44, "#f0a5b8"), (372, 150, 32, "#fbe9b0"), (1290, 180, 46, "#f7c233"), (1216, 140, 30, "#f0a5b8")))
    save("title", 1600, 720, o)
if __name__ == "__main__": main(); render()
