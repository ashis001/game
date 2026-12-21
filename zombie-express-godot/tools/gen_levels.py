"""Places beyond Kestrel Station. Each writes data/<id>_layout.json, <id>_splat.bin (PNG) and, where the land is not flat, <id>_height.bin (float32, 1 m grid).
Same conventions as gen_station.py: the far side of the line is -X, the train runs toward -Z and stops with its engine at z = -10.
Usage: python3 tools/gen_levels.py [sawmill harrow iron coast]"""
import json, math, os, random, sys, io
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_station as gs
from gen_station import fbm, smooth, MAIN_X, TERR, SPLAT
DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data")
X0, X1 = -27.0, 27.0

class Level:
    def __init__(s, name, seed):
        s.name = name; s.rnd = gs.rnd = random.Random(seed); s.r = gs.r; gs.BLOCKS.clear(); s.H = None
        gs.L.clear(); gs.L.update({k: [] for k in ("props", "scatter", "cards", "fires", "lights", "wires", "walls", "ramps", "mist", "shafts")}); s.L = gs.L
        n = SPLAT; tx, tz, tw, td = TERR; j, i = np.meshgrid(np.arange(n), np.arange(n)); s.X = tx + (j + .5) / n * tw; s.Z = tz + (i + .5) / n * td
        s.wide, s.mid, s.fine = fbm((n, n), 64, seed), fbm((n, n), 18, seed + 5), fbm((n, n), 5, seed + 9)
        s.dirt = smooth(.52, .7, s.wide * .7 + s.mid * .3) * .85; s.gravel = np.zeros((n, n)); s.conc = np.zeros((n, n)); s.tracks = []; s.notree = []; s.bare = []
    # ---- painting
    def rect(s, x0, z0, x1, z1, soft=1.5, rag=0.0): d = np.maximum(np.maximum(x0 - s.X, s.X - x1), np.maximum(z0 - s.Z, s.Z - z1)) + (s.mid - .5) * rag; return smooth(soft, 0, d)
    def path(s, pts, w=2.6, to="dirt", k=1.0):
        for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
            dx, dz = x1 - x0, z1 - z0; t = np.clip(((s.X - x0) * dx + (s.Z - z0) * dz) / (dx * dx + dz * dz), 0, 1); d = np.hypot(s.X - x0 - t * dx, s.Z - z0 - t * dz); setattr(s, to, np.maximum(getattr(s, to), k * smooth(w, w * .45, d + (s.mid - .5) * 2)))
    def track(s, x, z0=-96, z1=96, main=False):
        s.tracks.append((x, z0, z1)); s.gravel = np.maximum(s.gravel, smooth(3.0, 1.9, np.abs(s.X - x) + (s.mid - .5)) * smooth(0, 1, (s.Z - z0) / 4) * smooth(0, 1, (z1 - s.Z) / 4)); gs.block(x - 1.7, z0, x + 1.7, z1)
        if not main:
            z = z0
            while z < z1: s.prop("Track", x, z + 4, 0, 8.0, col=False); z += 8
        s.L["walls"].append({"p": [x, .12, (z0 + z1) / 2], "s": [4.2, .24, z1 - z0], "walk": True})
    def finish_splat(s):
        conc = np.clip(s.conc, 0, 1); grav = np.clip(s.gravel * (1 - smooth(.62, .8, s.fine * .5 + s.mid * .5) * .5), 0, 1) * (1 - conc); rest = 1 - conc - grav; dirt = np.clip(s.dirt, 0, 1) * rest; s.maps = (rest - dirt, dirt, grav, conc)
        b = io.BytesIO(); Image.fromarray((np.clip(np.stack(s.maps[:3], -1), 0, 1) * 255).astype(np.uint8), "RGB").save(b, "PNG"); open(os.path.join(DATA, s.name + "_splat.bin"), "wb").write(b.getvalue())
    def height(s, f):
        """f(x, z) on arrays -> metres; kept exactly 0 wherever people walk by the caller."""
        s.H = f; gx = np.arange(181) + TERR[0]; gz = np.arange(301) + TERR[1]; X, Z = np.meshgrid(gx, gz); h = f(X, Z).astype("<f4"); open(os.path.join(DATA, s.name + "_height.bin"), "wb").write(h.tobytes()); s.L["height"] = [181, 301]
    def h(s, x, z): return float(s.H(np.array([[x]], float), np.array([[z]], float))[0, 0]) if s.H else 0.0
    # ---- things
    def prop(s, m, x, z, yaw=0.0, size=1.0, fit="L", y=0.0, col=True, tint=None, pad=None):
        if m == "Sandbags": tint = [.5, .46, .38]
        if m == "Crane": tint = [.42, .4, .34]
        if m == "Tent": tint = [.62 * v for v in (tint or [1, 1, 1])]
        gs.prop(m, x, z, yaw, size, fit, y, col, tint)
        if pad is not None: s.block(x, z, *pad)
    def big(s, m, x, z, yaw=0.0, y=0.0, col=True, tint=None, pad=None, size=1.0): s.prop(m, x, z, yaw, size, "1", y, col, tint, pad)
    def block(s, x, z, w, d): gs.block(x - w / 2, z - d / 2, x + w / 2, z + d / 2)
    def wall(s, x, z, w, d, h=3.0, walk=False, y=0.0): s.L["walls"].append({"p": [x, y + h / 2, z], "s": [w, h, d], "walk": walk})
    def lamp(s, x, y, z, rng=10, day=2.0, night=3.4, c=(1.0, .78, .5)): s.L["lights"].append({"p": [x, y, z], "range": rng, "i": [day, night], "c": list(c)})
    def street(s, x, z, yaw=90, y=0.0, day=.6, night=3.6, c=(1.0, .78, .5)): s.prop("PH_street_lamp_01", x, z, yaw, 4.6, "H", y=y); s.lamp(x + .5, y + 4.4, z, 11, day, night, c)
    def fire(s, x, z, sz=.85, barrel=True, y=0.0):
        if barrel: s.prop("PH_Barrel_01", x, z, s.r(0, 360), 1.05, "H", y=y)
        s.L["fires"].append({"p": [x, y + (1.05 if barrel else .2), z], "s": sz})
    def many(s, rows):
        for row in rows: m, x, z, size, yaw = row[:5]; s.prop(m, x, z, yaw, size, row[5] if len(row) > 5 else "L", y=row[6] if len(row) > 6 else 0.0)
    def litter(s, n, x0, z0, x1, z1):
        for _ in range(n): s.prop("Litter%d" % s.rnd.randrange(3), s.r(x0, x1), s.r(z0, z1), s.r(0, 360), s.r(1.8, 2.8), col=False)
    def fence(s, x, z0, z1, gaps=()):
        z = z0
        while z < z1:
            if not any(a < z + 4 < b for a, b in gaps): s.prop("PH_modular_chainlink_fence", x, z + 4.05, 90 + s.r(-2, 2), 8.1)
            z += 8.1
    def poles(s, x, z0=-72, z1=80, step=18, wires=True):
        p = [(x + s.r(-.3, .3), z) for z in range(z0, z1, step)]
        for a, b in p: s.prop("TelegraphPole", a, b, s.r(-4, 4), 8.0, "H", y=s.h(a, b))
        if wires:
            for off in (-1, -.3, .3, 1): s.L["wires"].append({"pts": [v for a, b in p for v in (round(a + off, 2), 7.6 + s.h(a, b), b)], "sag": .9})
    def piece(s, x, z, pad=0.0): return gs.blocked(x, z, pad)
    # ---- planting
    def grow(s, grass=1.0, trees=((-62, -28, -105, 105, 420),), mix=(30, 26, 18, 12, 9, 5), tree_h=1.0, frame=(), shade=True, near=True, dry=.2, reeds=None, floor=0.0):
        sc, r, rnd = {}, s.r, s.rnd; on = lambda x, z, d: any(abs(x - t) < d and a < z < b for t, a, b in s.tracks)
        def add(m, x, z, h, y=None): sc.setdefault(m, []).extend([round(x, 2), round((s.h(x, z) if s.H and (abs(x) > 26 or s.H_play) else 0.0) if y is None else y, 2), round(z, 2), round(r(0, 360), 1), round(h, 2)])
        for _ in range(int(26000 * grass)):
            x, z = r(-40, 40), r(-66, 66)
            if s.piece(x, z, .3) or s.h(x, z) < -.4: continue
            g, d, v, c = gs.splat_at(s.maps, x, z); p = g * .85 + d * .25 + (.16 if .2 < c < .75 else 0) + (.12 if v > .5 else 0)
            if rnd.random() > p * .6: continue
            k = rnd.random()
            if k < dry: add("FOL_TuftDry", x, z, r(.4, .75))
            elif k < .5: add("FOL_Tuft", x, z, r(.4, .75))
            elif k < .76: add("FOL_TuftWide", x, z, r(.4, .7))
            elif k < .86: add("FOL_TallWeed", x, z, r(.7, 1.2))
            elif k < .93: add("FOL_Nettle", x, z, r(.5, .95))
            else: add("FOL_GrassA", x, z, r(.5, .9))
        for (t, a, b) in s.tracks:
            for _ in range(int((min(b, 80) - max(a, -80)) * 4)):
                z = r(max(a, -80), min(b, 80)); x = t + rnd.choice((-1, 1)) * r(1.75, 2.7)
                if s.h(x, z) < -.3: continue
                if rnd.random() < .75: add(rnd.choice(("FOL_Tuft", "FOL_TuftWide", "FOL_TuftDry", "FOL_TallWeed", "FOL_Nettle")), x, z, r(.4, .8))
                elif t != MAIN_X: add("FOL_TuftDry", t + r(-.55, .55), z, r(.25, .45), .24)
        step = .85 / max(.6, math.sqrt(grass))
        for gx in np.arange(-46, 42, step):
            for gz in np.arange(-62, 62, step):
                x, z = gx + r(-.4, .4), gz + r(-.4, .4)
                if s.piece(x, z, .5) or on(x, z, 1.75) or s.h(x, z) < -.4: continue
                g, d, v, c = gs.splat_at(s.maps, x, z); p = g * 1.15 + d * .18 + (.2 if v > .4 else 0) - c * .4
                if c > .2: p = max(p, .1 + g)
                if abs(x) > 30 or abs(z) > 52: p *= .45
                if rnd.random() < p: add(rnd.choice(("FOL_CarpetA", "FOL_CarpetA", "FOL_CarpetB")), x, z, r(.24, .42))
        for _ in range(520):
            x, z = r(-42, 42), r(-70, 70); edge = abs(x) > 23 or abs(z) > 46
            if edge and not s.piece(x, z, .5) and s.h(x, z) > -.3 and gs.splat_at(s.maps, x, z)[3] < .6: add(rnd.choice(("FOL_BushA", "FOL_BushB", "FOL_Shrub", "FOL_ShrubB", "FOL_Fern")), x, z, r(.6, 1.5))
        for _ in range(500):
            x, z = r(-27, 25), r(-46, 46)
            if not s.piece(x, z, .2) and s.h(x, z) > -.2: add("FOL_LeafLitter", x, z, r(.10, .17), .02)
        if reeds:
            for (x0, z0, x1, z1, n) in reeds:
                for _ in range(n):
                    x, z = r(x0, x1), r(z0, z1); y = s.h(x, z)
                    if -1.3 < y < -.25 and not on(x, z, 3): add(rnd.choice(("FOL_TallWeed", "FOL_TuftWide", "FOL_TallWeed")), x, z, r(.9, 1.6))
        T, spots, g = {}, [], s.L["game"]; keep = [(g[k][i], g[k][i + 2]) for k in ("player", "fuel", "crates", "mechanic", "spawns", "spots") for i in range(0, len(g.get(k, [])), 3)]
        def tree(x, z, k=None, h=None, gap=3.2, only=False, under=True):
            if s.piece(x, z, 1.2) or any((x - a) ** 2 + (z - b) ** 2 < gap * gap for a, b in spots) or any((x - a) ** 2 + (z - b) ** 2 < 5 for a, b in keep) or s.h(x, z) < -.25: return
            if any(a < x < c and b < z < d for a, b, c, d in s.notree) and not only: return
            k = k or rnd.choices(("TREE_OakA", "TREE_OakB", "TREE_FirA", "TREE_FirB", "TREE_Autumn", "TREE_Dead"), mix)[0]
            h = h or tree_h * {"TREE_OakA": r(10, 14), "TREE_OakB": r(8, 11), "TREE_FirA": r(13, 18), "TREE_FirB": r(10, 14), "TREE_Autumn": r(7, 9.5), "TREE_Dead": r(7, 10)}[k]
            spots.append((x, z)); T.setdefault((k, only), []).extend([round(x, 2), round(s.h(x, z) - .05, 2), round(z, 2), round(r(0, 360), 1), round(h, 2)])
            if only: return
            if abs(x) < 27 and abs(z) < 50: s.L["walls"].append({"p": [round(x, 2), 1.5, round(z, 2)], "s": [.7, 3, .7], "walk": False})
            for _ in range(2 if under else 0):
                bx, bz = x + r(-2.6, 2.6), z + r(-2.6, 2.6)
                if not s.piece(bx, bz, .4): add(rnd.choice(("FOL_BushA", "FOL_BushB", "FOL_Fern")), bx, bz, r(.7, 1.6))
        for t in frame: tree(*t, gap=2)
        for (x0, x1, z0, z1, n) in trees:
            for _ in range(n): tree(r(x0, x1), r(z0, z1))
        if near:
            for _ in range(60): tree(r(12, 42), r(52, 100) * rnd.choice((-1, 1)))
        if shade:
            for (x, z) in ((27, -19), (31, -27), (28.5, -36), (33, -8), (28, 5), (32, 14), (27.5, 24), (33, 33), (29, -50), (30, 44)): tree(x, z, rnd.choice(("TREE_OakA", "TREE_FirA", "TREE_Dead", "TREE_OakB")), r(9, 13), 2, True)
        for m, d in sc.items():
            rows = [d[i:i + 5] for i in range(0, len(d), 5)]; rnd.shuffle(rows); s.L["scatter"].append({"m": m, "shadow": m.startswith(("FOL_Bush", "FOL_Shrub")), "d": [v for w in rows for v in w]})
        for (m, only), d in T.items(): s.L["scatter"].append({"m": m, "shadow": True, "d": d, **({"only": True} if only else {})})
    def air(s, far=46, near=22, a=1.0, shafts=18):
        r = s.r
        for _ in range(far): s.L["mist"].append({"p": [round(r(-40, -11), 1), round(r(.8, 2.6), 1), round(r(-60, 60), 1)], "s": round(r(9, 17), 1), "a": round(r(.16, .34) * a, 2)})
        for _ in range(near): s.L["mist"].append({"p": [round(r(-8, 14), 1), round(r(.4, 1.0), 1), round(r(-60, 60), 1)], "s": round(r(6, 11), 1), "a": round(r(.07, .15) * a, 2)})
        for k in range(shafts): s.L["shafts"].append({"p": [round(r(-12, -4), 1), round(r(8, 12), 1), round(-54 + k * 6 + r(-2, 2), 1)], "len": round(r(15, 24), 1), "w": round(r(1.6, 4.5), 1), "a": round(r(.14, .3), 3)})
    def game(s, title, player, crates, spots, groups, mechanic=(-15, 0, 0), yard=(8, 0, 0), spawns=None, **more):
        fl = lambda a: [float(v) for p in a for v in (p if len(p) == 3 else (p[0], 0, p[1]))]
        if spawns is None: spawns = [(x, z) for z in range(-46, 47, 8) for x in (-26, 26)] + [(x, z) for x in range(-22, 23, 8) for z in (-49, 49)]
        s.L["game"] = {"title": title, "player": list(player), "fuel": [], "spots": fl(spots), "crates": fl(crates), "mechanic": list(mechanic), "yard": list(yard), "spawns": fl(spawns), "groups": groups, "bounds": [-27, -50, 54, 100], **more}
        for c, d in (((X0 - .5, 2, 0), (1, 4, 110)), ((X1 + .5, 2, 0), (1, 4, 110)), ((0, 2, -50.5), (56, 4, 1)), ((0, 2, 50.5), (56, 4, 1))): s.L["walls"].append({"p": list(c), "s": list(d), "walk": False})
    def save(s, env, wind=(-.55, .83), layers=None, curve=True):
        ctrl = [(MAIN_X, 0, 260), (MAIN_X, 0, 60), (MAIN_X, 0, -70)] + ([(-5.5, 0, -140), (-18, 0, -205), (-42, 0, -280)] if curve else [(MAIN_X, 0, -140), (MAIN_X, 0, -205), (MAIN_X, 0, -280)])
        s.L["track"] = {"ctrl": [c for p in ctrl for c in p], "stop": 277.0, "end": s.end if hasattr(s, "end") else -400}
        s.L["env"] = env; s.L["wind"] = {"dir": list(wind), "strength": 1.0, "gust": .45}
        L4 = [{"tex": "grass_ground", "tile": 5.0, "tint": [.36, .5, .27]}, {"tex": "forest_ground_04", "tile": 4.0, "tint": [.78, .74, .68]}, {"tex": "ballast", "tile": 2.2, "tint": [.8, .77, .72]}, {"tex": "concrete_grey", "tile": 4.0, "tint": [.74, .74, .72]}]
        for i, t in (layers or {}).items(): L4[i].update(t)
        s.L["terrain"] = {"rect": list(TERR), "layers": L4}; json.dump(s.L, open(os.path.join(DATA, s.name + "_layout.json"), "w"), separators=(",", ":"))
        print(f"{s.name}: props {len(s.L['props'])}  plants {sum(len(q['d']) // 5 for q in s.L['scatter'])}  trees {sum(len(q['d']) // 5 for q in s.L['scatter'] if q['m'].startswith('TREE'))}  walls {len(s.L['walls'])}")

def ENV(**k):
    e = {"sun": [24, -52], "sunColor": [1, .84, .63], "sunI": 2.9, "shadow": .92, "sky": [.40, .48, .53], "equator": [.33, .38, .39], "ground": [.16, .16, .13], "fog": [.40, .43, .40], "fogStart": 28, "fogEnd": 125, "exposure": -.12, "contrast": 20, "saturation": 6, "filter": [1, .99, .96], "shadowsTone": [.95, 1, 1.02], "highlightsTone": [1.06, 1, .91], "bloom": .7, "vignette": .34}
    e.update(k); return {"day": e, "night": e}

def sawmill():
    s = Level("sawmill", 311); s.H_play = False
    def H(x, z): far = smooth(-28, -78, x) * 19 * (.75 + .35 * np.sin(z * .045 + 1.3) + .12 * np.sin(z * .13)); nr = smooth(30, 80, x) * 12 * (.8 + .3 * np.sin(z * .05)); ends = smooth(62, 130, np.abs(z)) * 8 * smooth(5, 22, np.abs(x + 2.6)); return far + nr + ends
    s.height(H); s.track(MAIN_X, -150, 150, True); s.track(3.2, -60, 96)
    s.dirt = np.maximum(s.dirt, s.rect(-24, -38, -6.5, 36, 3, 6) * .95); s.dirt = np.maximum(s.dirt, s.rect(6, -30, 20, 28, 3, 7) * .8); s.path([(-16, -30), (-30, -44), (-50, -60)]); s.path([(-16, 30), (-32, 44), (-60, 52)]); s.path([(14, 20), (30, 30), (50, 34)]); s.conc = np.maximum(s.conc, s.rect(-20.5, -8, -11, 12, .8, 2) * .75)
    # the saw shed, the office, yards full of logs and boards
    s.big("SawShed", -16, 2, 0, col=False); s.block(-16, 2, 10, 20)
    for k in range(5): z = 2 - 8.6 + k * 4.3; s.wall(-20.05, z, .4, .4, 4.5); s.wall(-11.95, z, .4, .4, 4.5)
    s.wall(-20.2, 2, .3, 18, 3.5); s.wall(-14.9, 1.9, 2.6, 11, 1.4); s.wall(-18.6, -4.5, 1.6, 3.4, 1.1); s.wall(-18.6, 8, 1.6, 3.4, 1.1)
    s.big("Cabin", -21.5, 27, 180, pad=(8, 10)); s.big("Cabin", -22, -27, 160, pad=(9, 11), tint=[.8, .74, .7])
    for (x, z, yaw) in ((-14.5, -19, 90), (-13.5, -28, 84), (-10.5, 20, 4), (16.5, -10, 88), (17.5, 6, 92), (12.6, 22, 6), (-12, 41, 90)): s.big("LogPile", x, z, yaw); (s.block(x, z, 8, 5.6) if 45 < yaw < 135 else s.block(x, z, 5.6, 8))
    for (x, z, yaw) in ((-9.0, -8, 4), (-9.2, -2.5, -3), (-9.2, 10, 2), (10, -20, 88), (10.4, -23, 92), (21.5, 14, 4), (19, 15, -2), (9, 33, 80), (-19, 16.5, 88), (-9.5, -38, 10)): s.big("LumberStack", x, z, yaw, pad=(4, 4))
    for (x, z, yaw, t) in ((3.2, -34, 0, [.6, .42, .32]), (3.2, 34, 180, [.78, .47, .33])): s.prop("Boxcar", x, z, yaw, 12.1, y=.45, tint=t); s.block(x, z, 3.2, 12)
    s.big("Crane", 13.5, -37, 90, col=False, pad=(9, 16)); [s.wall(13.5 + a, -37 + b, .8, 1.0, 4) for a in (-3, 3) for b in (-6.5, 6.5)]
    s.many([("PH2_Generator", -10.6, 14.5, .9, 90), ("PH_metal_tool_chest", -18.8, -9.6, .9, 170, "H"), ("PH2_HandTruck", -11, -11.6, 1.4, 40, "H"), ("PH2_Cart", -22, 14, 1.6, 85), ("PH_Barrel_01", -10.2, 16, 1.05, 0, "H"), ("PH_Barrel_01", -10.9, 16.8, 1.05, 0, "H"), ("PH_Barrel_01", 21, -22, 1.05, 0, "H"), ("PH_Barrel_01", 21.9, -21.4, 1.05, 0, "H"), ("PH2_Stump", 8.5, -4, 1.3, 0), ("PH2_Stump", 22, 25, 1.5, 30), ("PH2_Stump", -23.5, -12, 1.4, 70), ("PH2_Stump", 11, 12, 1.2, 70), ("PH_dead_tree_trunk", 20, 34, 3.2, 40), ("PH_dead_tree_trunk", -22, 42, 3.4, 120), ("PH2_Branches", 9, 16, 1.4, 20), ("PH2_Branches", -8.5, 29, 1.4, 80), ("PH2_CoveredCar", 20.5, -32, 4.4, 70), ("PH2_Tyre", 18, -27, .62, 0), ("PH2_Tyre", 18.5, -28, .62, 40), ("PH_wooden_crate_01", 9, 4, 1.0, 12), ("PH_wooden_crate_01", 9.6, 5.1, 1.0, 40), ("Sandbags", 7, -14, 3.6, 92), ("SpikeBarricade", 22, -3, 3.2, 90), ("PH_rock_moss_set_01", 23, -42, 3, 0), ("PH_rock_moss_set_01", -25, 12, 3, 60)])
    s.litter(34, -23, -36, 22, 36); s.fire(-9, 25); s.fire(8.2, -8.6); s.fire(19.5, 22.5)
    for z in (-14, 13): s.street(-8.2, z, 270)
    s.lamp(-16, 4.4, 2, 12, 2.6, 4, (1, .74, .42)); s.lamp(-17.6, 2, 27, 7, 1.6, 2.4); s.poles(-24.8)
    s.prop("WaterTower", -33, -16, 20, 13, "H", y=s.h(-33, -16) - .3, tint=[.6, .55, .5])
    s.game("Blackwater Sawmill", (9, .2, -5), ((-18.8, -13), (-21, 20), (21, 3), (8.8, 27), (-8.8, -15), (19.4, -15), (-17.5, 36), (10, -44)), ((MAIN_X, -22.6), (MAIN_X, -29.5), (MAIN_X, -36.5)), [[16, 14, 3, ""], [-20, -20, 3, "spitter"], [-8, -34, 3, "runner"], [-18, 33, 3, "exploder"], [8, -34, 2, "screamer"]])
    s.finish_splat(); s.notree += [(-13, -47, 24, 47), (-25, -32, -10, 34)]
    s.grow(1.0, ((-72, -27, -110, 110, 620), (27, 46, -100, -52, 30), (-30, -8, 48, 100, 70), (-30, -8, -100, -50, 70), (6, 40, 50, 100, 60)), (6, 8, 46, 34, 4, 5), 1.08, [(-24.6, -37, "TREE_FirA", 17), (-25.4, 5, "TREE_FirA", 18), (-24.9, 18, "TREE_FirB", 13), (-25.2, 36, "TREE_FirA", 16), (-19, -42, "TREE_FirB", 14), (-13.5, 47.5, "TREE_FirA", 15), (23.5, -47, "TREE_FirB", 12)], dry=.28)
    s.air(70, 34, 1.5, 20)
    s.save(ENV(sun=[31, -38], sunColor=[1, .9, .74], sunI=2.1, sky=[.50, .56, .58], equator=[.45, .50, .49], ground=[.15, .16, .13], fog=[.44, .49, .47], fogStart=20, fogEnd=100, exposure=-.05, contrast=20, saturation=-4, shadowsTone=[.93, 1.0, 1.01], highlightsTone=[1.04, 1.0, .93], vignette=.38))

RZ0, RZ1 = -35.5, -21.5
def harrow():
    s = Level("harrow", 522); s.H_play = True
    def bank(x, z): m = np.sin(x * .11) * .6; return np.minimum(z - (RZ0 - .6 + m * .5), (RZ1 + .6 + m * .5) - z)
    def H(x, z):
        far = smooth(-30, -80, x) * 22 * (.8 + .3 * np.sin(z * .05)); gap = smooth(34, 14, np.abs(z - (RZ0 + RZ1) / 2)); hill = (far + smooth(34, 80, x) * 14 + smooth(66, 130, np.abs(z)) * 9 * smooth(6, 22, np.abs(x + 2.6))) * (1 - gap)
        return hill - smooth(0, 3.4, bank(x, z)) * 4.2
    s.height(H); s.L["water"] = {"y": -1.35, "rect": [-90, RZ0 - 2.5, 180, RZ1 - RZ0 + 5], "deep": [.035, .075, .07], "shallow": [.11, .15, .11], "flow": [1, 0]}
    s.track(MAIN_X, -150, 150, True); s.gravel *= 1 - s.rect(-90, RZ0, 90, RZ1, 1.5); s.dirt = np.maximum(s.dirt, s.rect(-90, RZ0 - 3, 90, RZ1 + 3, 3, 3))
    zc = (RZ0 + RZ1) / 2; s.big("RailBridge", MAIN_X, zc, 0, y=.42, col=False); s.big("RoadBridge", 13, zc, 0, col=False); s.big("RoadBridge", -17.5, zc, 0, col=False)
    s.L["walls"].append({"p": [MAIN_X, .12, zc], "s": [4.2, .24, 16], "walk": True})
    # the river stops everyone; the two road bridges and the rail bridge are the only ways over
    e = [(-30, -17.5 - 2.75), (-17.5 + 2.75, MAIN_X - 2.2), (MAIN_X + 2.2, 13 - 2.75), (13 + 2.75, 30)]
    for a, b in e: s.wall((a + b) / 2, zc, b - a, RZ1 - RZ0 - .8, 1.05)
    for x in (-17.5, 13): s.path([(x, -50), (x, RZ0)], 4.2, "conc", .85); s.path([(x, RZ1), (x, 4), (x + (3 if x > 0 else -2), 50)], 4.2, "conc", .85)
    s.path([(-17.5, 4), (-6, 4)], 3); s.path([(13, 4), (6, 4)], 3)
    for x in (-17.5, 13): s.notree.append((x - 4, -60, x + 4, 60))
    # the camp of the people who waited, and what the road brought
    for (x, z, yaw) in ((-9.2, 12, 20), (-12.4, 17, -15), (-8.6, 21.5, 80), (9.0, 14, 100), (8.6, 20, 70), (18.8, 12, 20), (19.4, 25, 110)): s.big("Tent", x, z, yaw, pad=(4.4, 4.4), tint=s.rnd.choice(([1, 1, 1], [.8, 1.0, .8], [1.2, .9, .7])))
    s.big("Cottage", -24, 8, 180, pad=(8, 12)); s.big("Cottage", -24.4, -43, 176, pad=(8, 12), tint=[.85, .8, .76]); s.big("Boat", 5, -19.4, 70); s.big("Boat", -9, -38.4, 110)
    s.many([("PH2_CoveredCar", 13.9, -2, 4.4, 8), ("PH2_CoveredCar", 12.1, 24, 4.4, 172), ("PH2_CoveredCar", -16.4, 31, 4.4, 160), ("PH2_CoveredCar", -18.6, 24, 4.4, 10), ("PH2_CoveredCar", 13.6, -44, 4.4, 60), ("Sandbags", 9.6, -18.8, 3.4, 0), ("Sandbags", 16.6, -18.8, 3.4, 0), ("Sandbags", -20.8, -18.8, 3.4, 0), ("Sandbags", -13.6, -18.6, 3.4, 4), ("SpikeBarricade", 11.5, -38.4, 3.2, 0), ("SpikeBarricade", -19.4, -38.2, 3.2, 0), ("PH_wooden_crate_01", 8, 8, 1, 10), ("PH_wooden_crate_01", 8.2, 9.2, 1, 40), ("PH_wooden_crate_01", -10.4, 7, 1, 20), ("PH2_Bench", -10.6, 25, 1.6, 100), ("PH2_Bench", 9.6, 26, 1.6, 80), ("PH2_Generator", 17.2, 18, .9, 0), ("PH2_TrashBag", 17, 8, .6, 0), ("PH2_TrashBag", -13.5, 9.6, .6, 50), ("PH_Barrel_01", 18, -13, 1.05, 0, "H"), ("PH_Barrel_01", 18.8, -13.6, 1.05, 0, "H"), ("PH_Barrel_01", -22, -14, 1.05, 0, "H"), ("PH_old_military_crate", 10, -13, 1.6, 12), ("PH2_MilCrate", 10.2, -11, 1.25, 80), ("PH2_Tyre", 16.5, 30, .62, 0), ("PH_rock_moss_set_01", 22, -16, 3.2, 30), ("PH_rock_moss_set_01", -24, -18, 3.4, 80), ("PH_rock_moss_set_01", 5, -40, 2.6, 10), ("PH_dead_tree_trunk", -9, -44, 3.4, 60), ("Rubble", 17, -40, 2.2, 10), ("PH2_PowerBox", -13.8, 2.6, .5, 90, "H")])
    for (x, z) in ((-10.5, 15.2), (9.6, 17), (16.4, 22), (-15, -14)): s.fire(x, z)
    s.litter(34, -21, -16, 21, 36); s.poles(-27.5); s.fence(24.4, 2, 50, ((20, 30),))
    for (x, z, yaw) in ((9.4, -16, 270), (17.2, 3, 90), (-13.4, -16.6, 270), (-21.2, 20, 90)): s.street(x, z, yaw)
    sp = [(x, z) for z in range(-12, 47, 8) for x in (-26, 26)] + [(x, 49) for x in range(-22, 23, 8)] + [(x, -49) for x in range(-22, 23, 8)] + [(-26, -41), (26, -41)]
    s.game("Harrow Bridge", (9, .2, -5), ((20.5, 7), (-12, 28), (-21.5, 18), (21, -38.5), (-13, -42), (8.5, 32), (-22, -9), (6.5, -13)), ((-20, -42.5), (17.5, -46), (20.5, 38)), [[14, 10, 3, ""], [-14, 34, 3, "spitter"], [13, -41, 3, "runner"], [-17, -40, 3, "exploder"], [20, 30, 3, "screamer"]], spawns=sp)
    s.finish_splat(); s.notree += [(-13, -19, 25, 47), (-14, -50, 6, -36), (-40, RZ0 - 1, 60, RZ1 + 1)]
    s.grow(1.05, ((-74, -27, -110, 110, 480), (-27, -8, 48, 100, 50), (-27, -8, -100, -50, 50), (5, 42, 50, 100, 60), (5, 42, -100, -50, 50)), (34, 26, 8, 8, 18, 6), 1.0, [(-22.5, 34, "TREE_OakA", 12), (-24.6, 24, "TREE_Autumn", 9.5), (-22.6, -9, "TREE_OakB", 10), (-24.8, 43, "TREE_OakA", 13), (-10.5, 44, "TREE_OakB", 10), (-24, -34.0, "TREE_OakA", 11), (9, -47, "TREE_Autumn", 8), (22.5, 45, "TREE_OakB", 9)], reeds=((-45, RZ0 - 2, 40, RZ1 + 2, 2600),))
    s.air(40, 14, 1.0, 14)
    for _ in range(26): s.L["mist"].append({"p": [round(s.r(-50, 24), 1), round(s.r(-.6, .5), 1), round(s.r(RZ0, RZ1), 1)], "s": round(s.r(6, 12), 1), "a": round(s.r(.12, .24), 2)})
    s.save(ENV(sun=[33, -60], sunColor=[1, .88, .70], sunI=3.1, sky=[.36, .52, .66], equator=[.46, .54, .57], ground=[.17, .17, .13], fog=[.47, .55, .58], fogStart=38, fogEnd=165, exposure=-.1, contrast=20, saturation=14, highlightsTone=[1.05, 1, .93]))

def iron():
    s = Level("iron", 733); s.H_play = False
    s.track(MAIN_X, -150, 150, True); s.track(2.6, -96, 96); s.track(7.6, -96, 96)
    s.conc = np.maximum(s.conc, s.rect(-27, -60, -6.2, 60, 1, 2) * (1 - smooth(.6, .78, s.fine * .5 + s.mid * .5) * .8)); s.conc = np.maximum(s.conc, s.rect(10.5, -48, 26, 48, 1.4, 3) * (1 - smooth(.58, .76, s.fine * .6 + s.mid * .4) * .9)); s.gravel = np.maximum(s.gravel, s.rect(-5.5, -80, 10.5, 80, 2, 3) * .9); s.dirt = np.maximum(s.dirt, s.rect(-90, -150, -27, 150, 4, 6) * .7)
    s.big("Factory", -33.4, 8, 180, pad=(17, 44)); s.big("Factory", -50, -42, 180, tint=[.7, .66, .64]); s.big("Chimney", -44, 34, 0); s.big("Chimney", -47, -8, 0); s.big("Chimney", -40, -30, 0); s.big("Tank", -23.4, -26, 0, pad=(11, 11), size=.9); s.big("Tank", -35, -40, 0); s.big("Tank", -23, -43, 0, pad=(11, 11), size=.9, tint=[.8, .8, .85]); s.wall(-26.9, 8, 1.2, 44, 4)
    cols = ([.9, 1.3, 1.9], [1.9, .95, .7], [1.0, 1.6, 1.15], [2, 1.9, 1.7], [2.0, 1.5, .6])
    def con(x, z, yaw, n=1):
        for k in range(1 if x > 10 else n): s.big("Container", x + s.r(-.08, .08), z + s.r(-.1, .1), yaw + s.r(-1, 1), y=2.6 * k, tint=s.rnd.choice(cols), col=k == 0)
        s.block(x, z, *((6.4, 2.8) if 45 < yaw % 180 < 135 else (2.8, 6.4)))
    for (x, z, yaw, n) in ((-18, -8, 0, 2), (-15.2, -8.2, 0, 1), (-21, 16, 0, 2), (-18.2, 16, 0, 1), (-12, 25, 90, 1), (-15, 34, 90, 2), (-15, 37, 90, 1), (14, -20, 90, 1), (21, -18, 0, 2), (18, -18, 0, 1), (21.5, -34, 0, 1), (15, 12, 0, 1), (18, 12, 0, 1), (21.5, 28, 0, 2), (14, 33, 90, 1), (-10.4, -33, 0, 1), (-9.4, 42, 0, 1)): con(x, z, yaw, n)
    s.big("Crane", -16.5, 3.5, 0, col=False); [s.wall(-16.5 + a, 3.5 + b, .9, 1.2, 4) for a in (-6.5, 6.5) for b in (-3, 3)]; s.block(-16.5, 3.5, 2, 2)
    for (x, z) in ((-21.8, -14), (-23.6, 2.5), (-22.2, 27)): s.big("Crucible", x, z, 90, pad=(3, 4)); s.lamp(x, 3, z, 13, 5.5, 5.5, (1, .42, .12)); s.L["fires"].append({"p": [x, 2.1, z], "s": .8})
    for (x, z, yaw, t) in ((2.6, -44, 0, [.82, .5, .36]), (7.6, 30, 180, [.6, .42, .32]), (7.6, 43, 0, [.7, .46, .34]), (7.6, -26, 0, [.5, .5, .55])): s.prop("TankCar" if z == -26 else "Boxcar", x, z, yaw, 12.1, y=.45, tint=t); s.block(x, z, 3.2, 12)
    s.many([("PH2_PowerBox", -13, -20, .5, 90, "H"), ("PH_Barrel_01", -11, -18, 1.05, 0, "H"), ("PH_Barrel_01", -11.8, -17.2, 1.05, 0, "H"), ("PH_Barrel_01", -10.9, -16.6, 1.05, 0, "H"), ("PH2_Cart", -9.5, 10, 1.6, 85), ("PH2_HandTruck", -10, 4, 1.4, 40, "H"), ("PH2_Crate", -9.6, 16, 1.2, 20), ("PH2_Crate", -10.8, 16.6, 1.2, 60), ("PH_metal_tool_chest", -12.6, -3.6, .9, 90, "H"), ("ConcreteSlab", -13.4, -26, 2.4, 25), ("Rubble", -17, -34, 2.6, 10), ("Rubble", 13, 4, 2.4, 60), ("Rubble", 24, 6, 2.6, 200), ("Sandbags", 12, -6, 3.6, 85), ("SpikeBarricade", 23.5, -8, 3.2, 90), ("SpikeBarricade", 23.5, 20, 3.2, 90), ("PH2_Propane", -14, 12, .6, 0, "H"), ("PH2_Tyre", 12.6, 22, .62, 0), ("PH2_Tyre", 13, 23, .62, 40), ("PH2_TrashCan", 12.4, -28, .9, 0, "H"), ("WheelsetProp", 11.3, -14, 2, 75), ("WheelsetProp", 11.6, -12, 2, 95), ("PH_Barrel_01", 17, 3, 1.05, 0, "H"), ("PH_Barrel_01", 17.8, 3.6, 1.05, 0, "H"), ("PH_old_military_crate", 12.2, 8, 1.6, 12), ("PH2_Generator", 17, -27, .9, 20), ("PH_dead_tree_trunk", 20, 42, 3, 30), ("PH2_CoveredCar", 17, 40, 4.4, 100)])
    for (x, z) in ((-8.8, -12), (12.4, -10), (-9.4, 30), (11.6, 18), (20, 2), (-12, -42)): s.fire(x, z)
    for (x, z, yaw) in ((-7.4, -24, 270), (-7.4, 6, 270), (-7.4, 34, 270), (11, 26, 90), (11, -32, 90)): s.street(x, z, yaw, c=(1, .62, .3))
    s.fence(25.4, -50, 50, ((-12, -2), (18, 28))); s.litter(60, -24, -46, 24, 46); s.lamp(-25, 4, 14, 16, 4, 4, (1, .5, .2)); s.lamp(-25, 3.2, -2, 13, 4, 4, (1, .42, .14))
    sp = [(x, z) for z in range(-46, 47, 8) for x in (26,)] + [(-24.5, z) for z in (-35, -18, -8, 38, 46)] + [(x, z) for x in range(-18, 23, 8) for z in (-49, 49)]
    s.game("Ironworks Freight Yard", (12.5, .2, -3), ((-13.5, -13.6), (-24, 20), (-11.6, 20), (19.4, -26), (17.6, 20), (-19, -36.5), (12, 40), (23.5, -2)), ((-17.6, 10.5), (17, -38), (18.6, 36)), [[15, 8, 3, ""], [-13, -30, 3, "spitter"], [-12, 15, 3, "brute"], [18, -30, 3, "exploder"], [14, 28, 3, "screamer"]], spawns=sp, gate=[MAIN_X, -24.5], mechanic=(-12, 0, 0))
    s.finish_splat(); s.notree += [(-27, -50, 27, 50), (-64, -60, -24, 60)]
    s.grow(.55, ((-90, -62, -110, 110, 90), (-27, -8, 52, 100, 18), (-27, -8, -100, -52, 18)), (10, 14, 4, 4, 4, 64), .95, dry=.6, shade=False); s.air(46, 18, 1.2, 0)
    for _ in range(14): s.L["mist"].append({"p": [round(s.r(-52, -24), 1), round(s.r(4, 15), 1), round(s.r(-50, 50), 1)], "s": round(s.r(14, 24), 1), "a": round(s.r(.12, .24), 2)})
    s.save(ENV(sun=[34, -46], sunColor=[.62, .70, 1.0], sunI=.62, shadow=.85, sky=[.13, .11, .13], equator=[.30, .155, .085], ground=[.05, .045, .045], fog=[.135, .085, .065], fogStart=24, fogEnd=105, exposure=.85, contrast=12, saturation=2, shadowsTone=[.97, .99, 1.04], highlightsTone=[1.12, 1, .84], bloom=1.05, vignette=.4), layers={0: {"tint": [.3, .34, .2]}, 1: {"tint": [.5, .46, .42]}, 3: {"tint": [.6, .58, .57]}})

def coast():
    s = Level("coast", 944); s.H_play = False; s.end = -27.0
    shore = lambda z: -26.5 + 1.2 * np.sin(z * .09) + .8 * np.sin(z * .21 + 1)
    def H(x, z):
        d = shore(z) - x; beach = -smooth(1.2, 26, d) * 5.5; head = 11.5 * smooth(30, 12, np.hypot((x + 64) * .8, z + 60)); land = smooth(31, 80, x) * 15 * (.8 + .3 * np.sin(z * .06)) + smooth(58, 120, z) * 8 * smooth(6, 20, np.abs(x + 2.6)) * smooth(-34, -18, x) + smooth(-56, -90, z) * 9 * smooth(-30, -12, x)
        return np.maximum(beach, head * 1.3 - 4.5) + land
    s.height(H); s.L["water"] = {"y": -1.0, "rect": [-330, -330, 312, 660], "deep": [.03, .085, .10], "shallow": [.16, .27, .24], "flow": [.5, .3], "sea": True}
    s.track(MAIN_X, -34, 150, True); s.dirt = np.maximum(s.dirt * .6, smooth(-16, -21, s.X + (s.mid - .5) * 6)); s.conc = np.maximum(s.conc, s.rect(-13.5, -44, -5.6, 44, 1, 2) * .9); s.conc = np.maximum(s.conc, s.rect(-27, -15, -12, -9, .8, 1) * .9); s.path([(8, 4), (30, 8), (60, 20)], 3.4); s.path([(0, -36), (14, -40), (34, -46)], 3); s.path([(8, 4), (10, -34), (0, -38)], 2.4)
    s.big("Pier", -24.6, -12, 180, y=.04, col=False); s.L["walls"].append({"p": [-24.5, .02, -12], "s": [5, .1, 5.5], "walk": True}); s.big("Ship", -54, -6, 178, y=-1.0, col=False); s.big("Lighthouse", -64, -60, 0, y=s.h(-64, -60) - .4, col=False); s.big("Cottage", -57, -66, 160, y=s.h(-57, -66) - .5, col=False)
    s.big("Cottage", -17.6, 22, 180, pad=(8, 12)); s.big("Cottage", -17.8, 38, 184, pad=(8, 12), tint=[.75, .9, 1.0]); s.big("Cabin", -17, -33, 180, pad=(8, 10))
    for (x, z, yaw) in ((-23.6, 2, 60), (-24, 7, 100), (-22.8, -22, 40), (-23.8, 30, 80), (-21.8, 12.6, 20)): s.big("Boat", x, z, yaw)
    for (x, z, yaw) in ((9, 14, 20), (12.6, 12, 80), (10, -14, 100), (17, 22, 60), (13, 27, 10)): s.big("Tent", x, z, yaw, pad=(4.4, 4.4))
    s.many([("Sandbags", -3.4, -29.5, 4.2, 0), ("Sandbags", .8, -28.8, 3.2, 20), ("SpikeBarricade", MAIN_X, -33, 3.2, 0), ("Sandbags", -14, -16.4, 3.6, 0), ("Sandbags", -14, -7.4, 3.6, 0), ("Sandbags", 8, 1, 3.6, 90), ("PH_old_military_crate", -12, -18.4, 1.6, 10), ("PH2_MilCrate", -10.6, -19, 1.25, 80), ("PH2_AmmoBox", -11, -6, .3, 20), ("PH_wooden_crate_01", -12.8, 2, 1, 10), ("PH_wooden_crate_01", -12.6, 3.1, 1, 40), ("PH_wooden_crate_01", -21, -15.6, 1, 10), ("PH2_Crate", -21.2, -8.2, 1.2, 20), ("PH_Barrel_01", -20, -16, 1.05, 0, "H"), ("PH_Barrel_01", -13, 12, 1.05, 0, "H"), ("PH_Barrel_01", 14, -8, 1.05, 0, "H"), ("PH2_Bench", -8, 8, 1.6, 90), ("PH2_Bench", -8, 28, 1.6, 90), ("PH2_CoveredCar", 12, 33, 4.4, 80), ("PH2_CoveredCar", 20, 4, 4.4, 110), ("PH_rock_moss_set_01", -25, 18, 3.8, 30), ("PH_rock_moss_set_01", -25.4, -28, 4.2, 70), ("PH_rock_moss_set_01", -25, 44, 4, 10), ("PH_rock_moss_set_01", 22, -18, 3.6, 90), ("PH_rock_moss_set_01", 15, -44, 3, 10), ("PH_dead_tree_trunk", -22, -38, 3.4, 70), ("PH_dead_tree_trunk", -23.6, 24, 3.2, 10), ("PH2_HandTruck", -10, -2, 1.4, 40, "H"), ("PH2_Generator", -12.4, -10.4, .9, 90), ("SpikeBarricade", 21, -6, 3.2, 90), ("SpikeBarricade", 16, 40, 3.2, 40), ("Rubble", 9, 25, 2.2, 20)])
    for (x, z) in ((-9.4, -23), (-12.2, 15.6), (10.6, 8), (8.6, -20)): s.fire(x, z)
    for z in (-36, -19, -4, 14, 32): s.street(-12.9, z, 90, day=2.2)
    s.lamp(-27, 3, -12, 12, 3, 3); s.lamp(-40, 4, -12, 14, 3, 3); s.lamp(-46, 9, -6, 24, 4, 4); s.lamp(-63, 22, -60, 40, 8, 8, (1, .9, .7)); s.lamp(-14, 2, 22, 7, 2, 2); s.lamp(-13.6, 2, -33, 7, 2, 2); s.litter(26, -20, -42, 18, 42); s.poles(15.5, -72, 80, 18, False)
    sp = [(26, z) for z in range(-46, 47, 8)] + [(x, z) for x in range(-22, 23, 8) for z in (-49, 49)] + [(-24.6, -44), (-24, 44)]
    s.game("The Coast", (9, .2, -5), ((-21.4, -5.6), (-21, 16), (-11.5, 32), (21, 12), (12, -24), (16.4, -34), (-22, -40), (10.8, 40)), ((-20.6, 9), (-19.4, -23.6), (14.5, -13)), [[15, 12, 3, ""], [-18, 12, 2, "runner"], [12, -30, 3, "exploder"], [-18, -40, 3, "spitter"], [14, 30, 3, "screamer"]], spawns=sp, pier=[-24, -12], ship=[-46, -8])
    s.finish_splat(); s.notree += [(-200, -200, -14, 200), (-14, -47, 22, 47)]
    s.grow(.9, ((27, 60, -100, 100, 120), (6, 30, 50, 100, 60), (8, 40, -100, -54, 50)), (8, 22, 10, 30, 10, 20), .8, [(22.5, 35, "TREE_OakB", 8), (24.4, -27, "TREE_FirB", 10), (23.4, -44, "TREE_OakB", 8)], dry=.5, shade=False); s.air(26, 12, .7, 0)
    s.save(ENV(sun=[17, 70], sunColor=[1, .66, .36], sunI=3.6, sky=[.46, .46, .56], equator=[1.0, .60, .36], ground=[.26, .20, .16], fog=[.66, .42, .28], fogStart=50, fogEnd=330, exposure=.12, contrast=22, saturation=14, shadowsTone=[.96, .98, 1.05], highlightsTone=[1.09, 1, .86], bloom=.95, vignette=.36), wind=(.8, .5), layers={0: {"tint": [.42, .48, .25]}, 1: {"tint": [1.25, 1.05, .78], "tex": "forest_ground_04"}}, curve=False)

ALL = {"sawmill": sawmill, "harrow": harrow, "iron": iron, "coast": coast}
for n in sys.argv[1:] or ALL: ALL[n]()
