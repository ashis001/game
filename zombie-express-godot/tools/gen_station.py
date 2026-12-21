"""
Kestrel Station layout generator: the single source of truth for the level.

Writes
  Assets/ZombieExpress/Resources/Data/station_layout.json   every placement (props, foliage, trees, lights, wires, gameplay spots, lighting)
  Assets/ZombieExpress/Resources/Data/station_splat.png     terrain weights: R grass, G dirt, B gravel, (1-R-G-B) cracked concrete

Both Unity (StationBuilder) and the Blender preview (Tools/preview_station.py) build the level from these files,
so what the preview shows is what the game places.

World (Unity coordinates, metres, Y up). The camera looks toward -X across the tracks, like the reference image:
  far  side  (-X): tree line, station hall, forecourt, station platform + canopies
  middle         : main line (the train, x=-2.6), two more tracks (x=+2.4, +7.4)
  near side  (+X): cracked, overgrown concrete apron with fences, barrels, crates, searchlight, ticket booth
  the train runs toward -Z (screen lower-left), like the locomotive in the reference.
Usage: python3 Tools/gen_station.py
"""
import json, math, os, random
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data")      # this copy supplies helpers to gen_levels.py; main() here is not used by the game
rnd = random.Random(1977)

MAIN_X, T2_X, T3_X, SIDING_X = -2.6, 2.4, 7.4, -13.6
PLAT_X0, PLAT_X1 = -11.0, -5.5          # station platform (height 0.9)
APRON_X0, APRON_X1 = 10.2, 24.0         # near concrete apron
BUILD_X = -21.0                          # station hall centre (depth 9, length 30)
BOUNDS = (-27.0, -50.0, 54.0, 100.0)    # play area x, z, w, d
TERR = (-90.0, -150.0, 180.0, 300.0)    # terrain rect x, z, w, d
SPLAT = 512

L = {"props": [], "scatter": [], "cards": [], "fires": [], "lights": [], "wires": [], "walls": [], "ramps": [], "mist": [], "shafts": []}


def r(a, b): return rnd.uniform(a, b)


def prop(m, x, z, yaw=0.0, s=1.0, fit="L", y=0.0, col=True, tint=None, static=True):
    if tint is None and m == "PH_Barrel_01": tint = rnd.choice(([0.16, 0.8, 0.7], [0.24, 0.7, 0.5], [0.1, 0.9, 0.9]))
    if tint is None and m == "PH_old_military_crate": tint = [0.42, 0.5, 0.42]
    if tint is None and m == "PH_wooden_crate_01": tint = [0.36, 0.5, 0.5]
    if tint is None and m == "PH2_Bench": tint = [0.3, 0.7, 0.6]
    if tint is None and m == "PH_metal_tool_chest": tint = [0.3, 0.45, 0.42]
    L["props"].append({"m": m, "p": [round(x, 3), round(y, 3), round(z, 3)], "yaw": round(yaw, 1), "s": round(s, 3),
                       "fit": fit, "col": col, "tint": tint or [], "st": static})


# ------------------------------------------------------------------------------------------------ noise
def value_noise(shape, cell, seed):
    g = np.random.default_rng(seed)
    h, w = shape
    gh, gw = int(h / cell) + 3, int(w / cell) + 3
    grid = g.random((gh, gw))
    ys, xs = np.mgrid[0:h, 0:w] / cell
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = ys - y0, xs - x0
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a, b = grid[y0, x0], grid[y0, x0 + 1]
    c, d = grid[y0 + 1, x0], grid[y0 + 1, x0 + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def fbm(shape, cell, seed, octaves=4):
    out, amp, tot = np.zeros(shape), 1.0, 0.0
    for o in range(octaves):
        out += value_noise(shape, cell / (2 ** o), seed + o * 17) * amp
        tot += amp; amp *= 0.5
    return out / tot


def smooth(e0, e1, x): t = np.clip((x - e0) / (e1 - e0), 0, 1); return t * t * (3 - 2 * t)


# ------------------------------------------------------------------------------------------------ terrain splat
def build_splat():
    n = SPLAT
    tx, tz, tw, td = TERR
    # pixel (row i, col j) -> world x = tx + (j+.5)/n*tw, z = tz + (i+.5)/n*td   (row 0 = z min)
    j, i = np.meshgrid(np.arange(n), np.arange(n))
    X = tx + (j + 0.5) / n * tw
    Z = tz + (i + 0.5) / n * td
    big = fbm((n, n), 64, 3)
    mid = fbm((n, n), 18, 9)
    fine = fbm((n, n), 5, 21)

    grass = np.ones((n, n))
    dirt = smooth(0.52, 0.7, big * 0.7 + mid * 0.3) * 0.85
    gravel = np.zeros((n, n))
    conc = np.zeros((n, n))

    # rail yard: gravel between and around the tracks, ragged grassy edges
    yard = smooth(1.0, -0.6, np.abs(X - 2.0) - 9.2 + (mid - 0.5) * 3.5)
    in_z = smooth(0, 1, (75 - np.abs(Z)) / 20)
    gravel = np.maximum(gravel, yard * in_z)
    for tx_ in (MAIN_X, T2_X, T3_X):
        bed = smooth(2.9, 1.9, np.abs(X - tx_))
        gravel = np.maximum(gravel, bed * smooth(0, 1, (140 - np.abs(Z)) / 10))
    sid = smooth(2.8, 1.8, np.abs(X - SIDING_X)) * smooth(0, 1, (-16 - Z) / 3) * smooth(0, 1, (Z + 60) / 4)
    gravel = np.maximum(gravel, sid)
    # weeds pushing through the ballast
    gravel *= 1 - smooth(0.62, 0.8, fine * 0.5 + mid * 0.5) * 0.55

    # near apron: cracked concrete, broken up by dirt and grass in the cracks
    apron = smooth(0.0, 1.0, (X - APRON_X0) / 1.2) * smooth(0.0, 1.0, (APRON_X1 - X) / 2.5) * smooth(0, 1, (44 - np.abs(Z)) / 4)
    apron *= 1 - smooth(0.6, 0.78, fine * 0.6 + mid * 0.4) * 0.9
    conc = np.maximum(conc, apron)
    # forecourt in front of the hall and its yard
    fore = smooth(0, 1, (X + 17.0) / 1.0) * smooth(0, 1, (PLAT_X0 + 0.3 - X) / 0.8) * smooth(0, 1, (26 - np.abs(Z)) / 4)
    fore *= 1 - smooth(0.58, 0.75, fine * 0.5 + big * 0.5) * 0.8
    conc = np.maximum(conc, fore)
    # dirt paths to the fence gaps and trampled ground near the hall
    for (x0, z0, x1, z1) in ((APRON_X1, -6, 40, -14), (APRON_X1, 22, 40, 30), (-17, -24, -40, -34), (-17, 24, -40, 36)):
        px, pz = X - x0, Z - z0
        dx, dz = x1 - x0, z1 - z0
        t = np.clip((px * dx + pz * dz) / (dx * dx + dz * dz), 0, 1)
        d = np.hypot(px - t * dx, pz - t * dz)
        dirt = np.maximum(dirt, smooth(2.6, 1.0, d + (mid - 0.5) * 2))
    hall = smooth(3.0, 0.0, np.maximum(np.abs(X - BUILD_X) - 4.5, np.abs(Z) - 15))
    dirt = np.maximum(dirt, hall * 0.9)

    # normalise: concrete and gravel win where present, grass/dirt share the rest
    conc = np.clip(conc, 0, 1)
    gravel = np.clip(gravel, 0, 1) * (1 - conc)
    rest = 1 - conc - gravel
    dirt = np.clip(dirt, 0, 1) * rest
    grass = rest - dirt
    img = np.stack([grass, dirt, gravel], -1)
    Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8), "RGB").save(os.path.join(ROOT, "station_splat.png"))
    return grass, dirt, gravel, conc


def splat_at(maps, x, z):
    tx, tz, tw, td = TERR
    j = int(np.clip((x - tx) / tw * SPLAT, 0, SPLAT - 1)); i = int(np.clip((z - tz) / td * SPLAT, 0, SPLAT - 1))
    return [m[i, j] for m in maps]


# ------------------------------------------------------------------------------------------------ occupancy (keep foliage off solid things)
BLOCKS = []


def block(x0, z0, x1, z1): BLOCKS.append((min(x0, x1), min(z0, z1), max(x0, x1), max(z0, z1)))


def blocked(x, z, pad=0.0):
    return any(a - pad <= x <= c + pad and b - pad <= z <= d + pad for a, b, c, d in BLOCKS)


# ------------------------------------------------------------------------------------------------ level
def tracks():
    # main line: arrives from +Z (upper right), stops beside the platform, departs to -Z then curves away
    ctrl = [(MAIN_X, 0, 260), (MAIN_X, 0, 60), (MAIN_X, 0, -70), (-5.5, 0, -140), (-18, 0, -205), (-42, 0, -280)]
    L["track"] = {"ctrl": [c for p in ctrl for c in p], "stop": 277.0, "pieces": []}
    # straight pieces for the two outer tracks and the siding (main line pieces follow the path in code)
    for x, z0, z1 in ((T2_X, -96, 96), (T3_X, -96, 96), (SIDING_X, -58, -18)):
        z = z0
        while z < z1:
            prop("Track", x, z + 4, 0, 8.0, col=False); z += 8
    for x in (MAIN_X, T2_X, T3_X):
        block(x - 1.7, -150, x + 1.7, 150)
    # buffer stop closing the siding
    prop("Sandbags", SIDING_X, -17.2, 0, 3.4)
    # derelict rolling stock (rust-brown weathered wood), like the boxcars in the background of the reference
    for (x, z, yaw, tint) in ((SIDING_X, -32, 0, [0.82, 0.5, 0.36]), (T3_X, 40, 180, [0.78, 0.47, 0.33]),
                              (T3_X, 53, 0, [0.6, 0.42, 0.32]), (T2_X, -62, 180, [0.7, 0.46, 0.34])):
        prop("Boxcar", x, z, yaw, 12.1, y=0.45, tint=tint)
        block(x - 1.6, z - 6, x + 1.6, z + 6)
    prop("TankCar", T3_X, -46, 0, 12.1, y=0.45, tint=[0.55, 0.55, 0.55])
    block(T3_X - 1.6, -52, T3_X + 1.6, -40)
    prop("WheelsetProp", T3_X + 2.6, -30, 75, 2.0)
    prop("WheelsetProp", T3_X + 3.1, -32.3, 95, 2.0)
    # walkable ballast colliders (render-less)
    for x, z0, z1 in ((MAIN_X, -150, 150), (T2_X, -96, 96), (T3_X, -96, 96), (SIDING_X, -58, -18)):
        L["walls"].append({"p": [x, 0.12, (z0 + z1) / 2], "s": [4.2, 0.24, z1 - z0], "walk": True})


def station():
    # hall: facade faces +X (model facade is Blender +X -> Unity -X, hence yaw 180)
    prop("StationBuilding", BUILD_X, 0, 180, 30.4)
    block(BUILD_X - 5, -15.5, BUILD_X + 5, 15.5)
    prop("Rubble", BUILD_X + 5.6, -11.8, 30, 2.4)
    prop("Rubble", BUILD_X + 5.2, 9.5, 200, 2.0)
    prop("ConcreteSlab", BUILD_X + 6.2, 6.0, 40, 2.6)
    # platform with yellow edge on the track side
    for k in range(7):
        z = -36 + k * 12
        prop("Platform", (PLAT_X0 + PLAT_X1) / 2 + 0.0, z, 180, 12.0)
    block(PLAT_X0, -42, PLAT_X1, 42)
    L["ramps"] += [{"p": [(PLAT_X0 + PLAT_X1) / 2, 0, 43.6], "yaw": 180}, {"p": [(PLAT_X0 + PLAT_X1) / 2, 0, -43.6], "yaw": 0},
                   {"p": [PLAT_X0 - 1.9, 0, -18], "yaw": 90}, {"p": [PLAT_X0 - 1.9, 0, 18], "yaw": 90}]
    for k in range(4):
        prop("Canopy", (PLAT_X0 + PLAT_X1) / 2, -18.3 + k * 12.2, 0, 12.2, y=0.9)
    py = 0.9
    pc = (PLAT_X0 + PLAT_X1) / 2
    for z in (-30, -8, 14, 33):
        prop("PH2_Bench", pc - 1.4, z, 90, 1.6, y=py)
    for z in (-39.0, -13.0, 26.0):
        prop("PH_street_lamp_01", pc - 1.8, z, 90, 4.6, "H", y=py)
        L["lights"].append({"p": [pc - 1.3, py + 4.4, z], "range": 11, "i": [0.5, 3.4], "c": [1.0, 0.78, 0.5]})
    # platform clutter: crate stacks, barrels, luggage, trash (left of the locomotive in the reference)
    for (x, z, m, s, yaw) in ((pc + 0.8, -34.5, "PH_wooden_crate_01", 1.0, 10), (pc + 0.2, -35.4, "PH_wooden_crate_01", 1.0, 40),
                              (pc + 0.6, -35.0, "PH_wooden_crate_01", 0.9, 5), (pc - 1.2, -22, "PH_Barrel_01", 1.05, 0),
                              (pc - 1.6, -21.2, "PH_Barrel_01", 1.0, 0), (pc + 1.0, -2.5, "PH2_Crate", 1.2, 80),
                              (pc - 1.5, 6, "PH2_TrashBag", 0.6, 20), (pc - 1.0, 6.6, "PH2_TrashBag", 0.55, 80),
                              (pc + 0.9, 20, "PH2_MilCrate", 1.25, 92), (pc + 0.9, 21.5, "PH2_AmmoBox", 0.3, 10),
                              (pc - 1.4, 30, "BaggageCart", 3.0, 10), (pc + 1.0, 38, "PH2_HandTruck", 1.4, 40, ),
                              (pc - 0.5, -10, "PH2_Cart", 1.6, 85)):
        fit = "H" if m in ("PH_Barrel_01", "PH2_HandTruck") else "L"
        prop(m, x, z, yaw, s, fit, y=py)
    # forecourt between hall and platform
    for (x, z, m, s, yaw, fit) in ((-14.6, -20, "PH2_CoveredCar", 4.4, 12, "L"), (-12.4, 9, "PH2_Generator", 0.9, 90, "L"),
                                   (-15.5, 21, "PH_old_military_crate", 1.6, 80, "L"), (-14.2, 22.4, "PH_old_military_crate", 1.6, 95, "L"),
                                   (-12.3, -6, "PH2_TrashCan", 0.9, 0, "H"), (-15.8, -13, "PH2_Tyre", 0.62, 40, "L"),
                                   (-15.2, -12.4, "PH2_Tyre", 0.62, 70, "L"), (-12.8, 27, "PH2_Propane", 0.6, 0, "H"),
                                   (-16.0, 30, "PH2_PowerBox", 0.5, 90, "H")):
        prop(m, x, z, yaw, s, fit)
    block(-17, -23, -12, -17)
    # telegraph line along the forecourt, wires slung pole to pole
    poles = []
    for z in range(-72, 80, 18):
        x = -14.8 + r(-0.3, 0.3)
        prop("TelegraphPole", x, z, r(-4, 4), 8.0, "H", col=True)
        poles.append((x, z))
    for off in (-1.0, -0.3, 0.3, 1.0):          # one wire per insulator, spread along the cross-arm (world X)
        pts = []
        for (x, z) in poles: pts += [round(x + off, 2), 7.6, z]
        L["wires"].append({"pts": pts, "sag": 0.9})


def apron():
    # ticket booth beside the near tracks (right of centre in the reference)
    prop("TicketBooth", APRON_X0 + 1.2, 12, 90, 3.0, "H")
    # searchlight, generator, ammo cases, crates in the foreground
    for (x, z, m, s, yaw, fit) in ((13.0, -14, "Searchlight", 1.9, 300, "H"), (14.5, -11.5, "PH_metal_tool_chest", 0.9, 80, "H"),
                                   (12.8, -9.4, "PH2_AmmoBox", 0.3, 30, "L"), (13.3, -9.0, "PH2_AmmoBox", 0.3, 65, "L"),
                                   (16.6, -18.5, "PH_wooden_crate_01", 1.0, 10, "L"), (17.5, -18.8, "PH_wooden_crate_01", 1.0, 35, "L"),
                                   (17.0, -18.6, "PH_wooden_crate_01", 0.95, 20, "L"), (11.4, -30, "PH_wooden_crate_01", 1.0, 15, "L"),
                                   (12.4, -30.6, "PH_wooden_crate_01", 1.0, 40, "L"), (11.9, -30.2, "PH_wooden_crate_01", 0.9, 75, "L"),
                                   (20.5, 6, "PH_Barrel_01", 1.05, 0, "H"), (21.3, 6.8, "PH_Barrel_01", 1.05, 0, "H"),
                                   (21.0, 5.2, "PH_Barrel_01", 1.0, 0, "H"), (19.0, 24, "PH2_JerrycanGreen", 0.5, 30, "H"),
                                   (22.6, -2, "PH2_Tyre", 0.62, 15, "L"), (22.9, -1.3, "PH2_WheelRim", 0.42, 60, "L"),
                                   (18.8, 31, "PH2_TrashCan", 0.9, 0, "H"), (12.0, 33, "PH2_TrashBag", 0.6, 50, "L"),
                                   (15.0, 2, "ConcreteSlab", 2.4, 25, "L"), (18.5, -27, "ConcreteSlab", 2.0, 140, "L"),
                                   (11.6, 23, "PH2_Branches", 1.3, 20, "L"), (22.0, 15, "PH2_Stump", 1.4, 0, "L"),
                                   (16.5, 38, "PH2_Cart", 1.6, 100, "L")):
        prop(m, x, z, yaw, s, fit)
    # kerb stones and worn yellow line along the track edge of the apron
    for k in range(15): prop("Kerb", APRON_X0 - 0.1, -42 + k * 6, 180, 6.0)
    # searchlight pool, crate stacks, drums and litter around the defence position
    L["lights"].append({"p": [12.4, 2.2, -11.5], "range": 10, "i": [6.0, 7.0], "c": [1.0, 0.84, 0.6]})
    for (x, z, m, s, yaw, fit) in ((14.4, -16.4, "PH_old_military_crate", 1.6, 12, "L"), (12.0, -16.8, "PH_wooden_crate_01", 1.1, 8, "L"),
                                   (11.9, -18.2, "PH_wooden_crate_01", 1.1, 31, "L"), (18.4, 2.6, "PH2_MilCrate", 1.3, 70, "L"),
                                   (18.0, 9.4, "PH_Barrel_01", 1.05, 0, "H"), (18.9, 10.0, "PH_Barrel_01", 1.05, 0, "H"),
                                   (17.2, 11.2, "PH_wooden_crate_01", 1.0, 20, "L"), (18.4, 12.0, "PH_wooden_crate_01", 1.0, 55, "L"),
                                   (9.0, -22.0, "PH2_Tyre", 0.65, 0, "L"), (13.2, 4.5, "Rubble", 1.8, 60, "L")):
        prop(m, x, z, yaw, s, fit)
    for _ in range(46):
        x, z = (r(APRON_X0 + 0.8, APRON_X1 - 1), r(-40, 40)) if rnd.random() < 0.7 else (r(-16.5, PLAT_X0 - 0.5), r(-25, 25))
        prop("Litter%d" % rnd.randrange(3), x, z, r(0, 360), r(1.8, 2.8), col=False)
    for _ in range(14): prop("Litter%d" % rnd.randrange(3), r(PLAT_X0 + 0.9, PLAT_X1 - 0.9), r(-40, 40), r(0, 360), 1.6, y=0.9, col=False)
    # burning barrels: the warm accents of the reference
    for (x, z) in ((15.8, -4.5), (-12.6, -30.5), (14.0, 27.0), (4.9, 46.0)):
        prop("PH_Barrel_01", x, z, r(0, 360), 1.05, "H")
        L["fires"].append({"p": [x, 1.05, z], "s": 0.85})
    # fallen barrel and debris near the fence
    prop("PH_Barrel_01", 21.6, 20.5, 90, 0.7, "L", y=0.0)
    # chain-link fence along the near edge with gaps where the infected break through
    z = -50.0
    while z < 50:
        if not (-14 < z < -6 or 22 < z < 30):
            prop("PH_modular_chainlink_fence", APRON_X1 + 0.4, z + 4.05, 90 + r(-2, 2), 8.1)
        z += 8.1
    # diagonal fence runs cutting into the apron (foreground of the reference)
    for (x, z, yaw) in ((19.0, -39.0, 62), (15.4, -44.5, 58), (20.5, 41.0, 118)):
        prop("PH_modular_chainlink_fence", x, z, yaw, 8.1)
    prop("SpikeBarricade", APRON_X1 - 1.2, -10, 90, 3.2)
    prop("SpikeBarricade", APRON_X1 - 1.2, 26, 90, 3.2)
    prop("Sandbags", APRON_X1 - 2.6, -12.5, 85, 3.6)
    prop("Sandbags", 3.0, -50.5, 0, 4.0)
    prop("SpikeBarricade", -2, -52, 0, 3.2)
    prop("SpikeBarricade", 9.5, 51, 0, 3.2)
    block(APRON_X1, -50, APRON_X1 + 1, 50)
    # poles along the near fence (no wires here: the camera sits above this line and they would cut the view)
    for z in range(-81, 82, 18):
        prop("TelegraphPole", APRON_X1 + 22, z, 0, 8.0, "H")   # beyond the camera, or it stands in front of the lens


def vegetation(maps):
    grass, dirt, gravel, conc = maps
    sc = {}

    def add(m, x, z, h, yaw=None, y=0.0):
        sc.setdefault(m, []).extend([round(x, 2), y, round(z, 2), round(yaw if yaw is not None else r(0, 360), 1), round(h, 2)])

    # dense tufts across the play area, following the splat (grass grows where grass is, cracks get weeds)
    x0, z0, w, d = -36, -66, 76, 132
    for _ in range(30000):
        x, z = r(x0, x0 + w), r(z0, z0 + d)
        if blocked(x, z, 0.3) or (PLAT_X0 - 0.2 < x < PLAT_X1 + 0.2 and abs(z) < 44): continue
        g, dt, gv, c = splat_at(maps, x, z)
        on_bed = min(abs(x - t) for t in (MAIN_X, T2_X, T3_X)) < 1.7
        p = g * 0.85 + dt * 0.25 + (0.18 if c > 0.2 and c < 0.75 else 0) + (0.12 if gv > 0.5 and not on_bed else 0)
        if on_bed: p = 0.06 if abs(z) < 100 else 0
        if rnd.random() > p * 0.6: continue
        kind = rnd.random()
        if kind < 0.38: add("FOL_Tuft", x, z, r(0.4, 0.75))
        elif kind < 0.62: add("FOL_TuftWide", x, z, r(0.4, 0.7))
        elif kind < 0.78: add("FOL_TuftDry", x, z, r(0.4, 0.7))
        elif kind < 0.86: add("FOL_TallWeed", x, z, r(0.7, 1.2))
        elif kind < 0.93: add("FOL_Nettle", x, z, r(0.5, 0.95))
        elif kind < 0.97: add("FOL_GrassA", x, z, r(0.5, 0.9))
        else: add("FOL_Weed", x, z, r(0.18, 0.3))
    # weeds along the ballast shoulders and between the sleepers (rails stay readable)
    for tx_ in (MAIN_X, T2_X, T3_X, SIDING_X):
        z0, z1 = (-56, -20) if tx_ == SIDING_X else (-80, 80)
        for _ in range(int((z1 - z0) * 5)):
            z = r(z0, z1)
            side = rnd.choice((-1, 1))
            if rnd.random() < 0.7:
                x = tx_ + side * r(1.75, 2.7)
                if blocked(x, z, 0.1) and abs(x - tx_) < 1.7: continue
                add(rnd.choice(("FOL_Tuft", "FOL_TuftWide", "FOL_TuftDry", "FOL_TallWeed", "FOL_Nettle")), x, z, r(0.4, 0.8))
            elif tx_ != MAIN_X or rnd.random() < 0.4:
                x = tx_ + rnd.choice((r(-1.25, -0.85), r(-0.55, 0.55), r(0.85, 1.25)))
                add(rnd.choice(("FOL_Tuft", "FOL_TuftDry")), x, z, r(0.25, 0.45), y=0.24)
    # tufts in the cracks of the concrete apron and forecourt
    for _ in range(4200):
        x, z = r(APRON_X0, APRON_X1), r(-46, 46)
        if rnd.random() < 0.3: x, z = r(-17, PLAT_X0), r(-26, 26)
        if blocked(x, z, 0.2): continue
        g, dt, gv, c = splat_at(maps, x, z)
        if c > 0.92 and rnd.random() < 0.8: continue
        add(rnd.choice(("FOL_Tuft", "FOL_TuftDry", "FOL_TuftWide", "FOL_NettleM")), x, z, r(0.3, 0.6))
    # weeds hugging the platform edges
    for _ in range(260):
        z = r(-42, 42); x = rnd.choice((PLAT_X0 - r(0.1, 0.8), PLAT_X1 + r(0.1, 0.5)))
        add(rnd.choice(("FOL_TuftWide", "FOL_Nettle", "FOL_TallWeed")), x, z, r(0.5, 1.0))
    # shrubs and ferns hugging fences, buildings and the field edges
    for _ in range(420):
        x, z = r(-40, 42), r(-70, 70)
        near_edge = x > APRON_X1 - 0.5 or x < -25 or abs(z) > 46 or (BUILD_X - 6 < x < BUILD_X + 6 and abs(z) < 17)
        if not near_edge or blocked(x, z, 0.2): continue
        k = rnd.random()
        if k < 0.4: add("FOL_Shrub", x, z, r(0.8, 1.6))
        elif k < 0.7: add("FOL_ShrubB", x, z, r(0.9, 1.8))
        elif k < 0.85: add("FOL_Fern", x, z, r(0.5, 0.9))
        else: add("FOL_Nettle", x, z, r(0.8, 1.3))
    for m, data in sc.items():
        L["scatter"].append({"m": m, "shadow": m.startswith("FOL_Shrub"), "d": data})

    # ---- trees: real geometry with shadows and wind (Tools/build_trees.py)
    trees, spots = {}, []
    keep = [(-14.2, -26.5), (20.2, 33.5), (5.0, -41.0), (-16.4, 27.0), (18.4, -33.0)]

    def tree(x, z, kind=None, h=None, gap=3.2):
        if blocked(x, z, 1.2) or any((x - a) ** 2 + (z - c) ** 2 < gap * gap for a, c in spots): return
        if any((x - a) ** 2 + (z - c) ** 2 < 9 for a, c in keep) or (SIDING_X - 4 < x < SIDING_X + 3 and -62 < z < -17): return
        if -13 < x < APRON_X1 + 1 and abs(z) < 47: return
        k = kind or rnd.choices(("TREE_OakA", "TREE_OakB", "TREE_FirA", "TREE_FirB", "TREE_Autumn", "TREE_Dead"), (30, 26, 18, 12, 9, 5))[0]
        hh = h or {"TREE_OakA": r(10, 14), "TREE_OakB": r(8, 11), "TREE_FirA": r(13, 18), "TREE_FirB": r(10, 14), "TREE_Autumn": r(7, 9.5), "TREE_Dead": r(7, 10)}[k]
        spots.append((x, z)); trees.setdefault(k, []).extend([round(x, 2), 0.0, round(z, 2), round(r(0, 360), 1), round(hh, 2)])
        if BOUNDS[0] < x < BOUNDS[0] + BOUNDS[2] and abs(z) < 50: L["walls"].append({"p": [round(x, 2), 1.5, round(z, 2)], "s": [0.7, 3, 0.7], "walk": False})
        for _ in range(2):                                                          # understorey around each trunk
            bx, bz = x + r(-2.6, 2.6), z + r(-2.6, 2.6)
            if not blocked(bx, bz, 0.4): add(rnd.choice(("FOL_BushA", "FOL_BushB")), bx, bz, r(0.8, 1.7))
    # framing trees beside the hall and beyond the platform ends, then the wood behind, the line ends and the near side
    for (x, z, k, h) in ((-12.4, 18.0, "TREE_OakB", 9.5), (-12.5, 31.5, "TREE_OakA", 11), (-12.3, -15.6, "TREE_OakA", 11), (-14.6, -8.6, "TREE_OakB", 8.6), (-14.4, 9.8, "TREE_Autumn", 8.2), (-15.3, -15.0, "TREE_OakA", 10.5), (-14.7, 25.0, "TREE_OakB", 9), (-12.6, 47.5, "TREE_OakA", 11), (-8.5, 50.5, "TREE_FirA", 14), (-18.5, -21.5, "TREE_OakA", 11.5), (-20.0, -29.5, "TREE_OakB", 10), (-19.5, -38.0, "TREE_Autumn", 9), (-24.5, -25.0, "TREE_FirA", 16),
                         (-25.0, -34.0, "TREE_OakA", 13), (-18.8, 21.5, "TREE_OakB", 10), (-19.0, 31.0, "TREE_OakA", 12.5), (-24.0, 25.0, "TREE_FirA", 15),
                         (-23.5, 37.0, "TREE_Autumn", 9), (-15.5, 40.0, "TREE_Dead", 9), (-17.5, -46.0, "TREE_OakA", 12)): tree(x, z, k, h, 2)
    for _ in range(520): tree(r(-62, -27.5), r(-105, 105))
    for _ in range(90): tree(r(-30, -11), (r(48, 100)) * rnd.choice((-1, 1)))
    for _ in range(70): tree(r(12, 42), r(50, 100) * rnd.choice((-1, 1)))
    for m, data in trees.items(): L["scatter"].append({"m": m, "shadow": True, "d": data})
    # shadow-only trees on the near side: never drawn (they would hide the view), but the low sun throws their shade over the yard
    trees, n_walls = {}, len(L["walls"])
    for (x, z) in ((27, -19), (31, -27), (28.5, -36), (33, -8), (28, 3), (32, 13), (27.5, 22), (33, 31), (29, -50), (30, 42), (37, -18), (38, 4), (37, -42)):
        tree(x, z, rnd.choice(("TREE_OakA", "TREE_OakB", "TREE_Dead", "TREE_FirA")), r(9, 14), 2)
    del L["walls"][n_walls:]
    for m, data in trees.items(): L["scatter"].append({"m": m, "shadow": True, "only": True, "d": data})
    L["cards"] = []

    # ---- carpet grass wherever the splat says grass, thinning into dirt; bushes on the edges; litter under the trees
    for gx in np.arange(-46, 42, 0.85):
        for gz in np.arange(-62, 62, 0.85):
            x, z = gx + r(-.4, .4), gz + r(-.4, .4)
            if blocked(x, z, 0.5) or (PLAT_X0 - 0.4 < x < PLAT_X1 + 0.4 and abs(z) < 44) or min(abs(x - t) for t in (MAIN_X, T2_X, T3_X)) < 1.75: continue
            g, dt, gv, c = splat_at(maps, x, z)
            p_ = g * 1.15 + dt * 0.18 + (0.3 if gv > 0.4 and abs(x) < 11 else 0) - c * 0.4
            if c > 0.2: p_ = max(p_, 0.1 + g)
            if x < -30 or x > 30 or abs(z) > 52: p_ *= 0.4
            if rnd.random() < p_: add(rnd.choice(("FOL_CarpetA", "FOL_CarpetA", "FOL_CarpetB")), x, z, r(0.24, 0.42))
    for _ in range(330):
        x, z = r(-28, 27), r(-52, 52)
        edge = x > APRON_X1 - 1.5 or -19 < x < -11.6 or abs(z) > 45
        if edge and not blocked(x, z, 0.5) and splat_at(maps, x, z)[3] < 0.6 and abs(x - SIDING_X) > 2: add(rnd.choice(("FOL_BushA", "FOL_BushA", "FOL_BushB")), x, z, r(0.6, 1.4))
    for _ in range(420):
        x, z = r(-27, 23), r(-45, 45)
        on_plat = PLAT_X0 + 0.5 < x < PLAT_X1 - 0.5 and abs(z) < 41
        if on_plat or not blocked(x, z, 0.2): add("FOL_LeafLitter", x, z, r(0.10, 0.17), y=0.9 if on_plat else 0.02)
    for m, data in sc.items():
        old = next((q for q in L["scatter"] if q["m"] == m and not q.get("only")), None)
        if old: old["d"] = data
        else: L["scatter"].append({"m": m, "shadow": m.startswith("FOL_Bush"), "d": data})

    for q in L["scatter"]:                                                        # random order: Unity's density setting drops the tail evenly
        rows = [q["d"][i:i + 5] for i in range(0, len(q["d"]), 5)]; rnd.shuffle(rows); q["d"] = [v for w in rows for v in w]

    # ---- air: drifting ground mist between the depth layers, light shafts through the trees and broken canopies
    for _ in range(46): L["mist"].append({"p": [round(r(-34, -11), 1), round(r(0.8, 2.6), 1), round(r(-60, 60), 1)], "s": round(r(9, 17), 1), "a": round(r(0.16, 0.34), 2)})
    for _ in range(22): L["mist"].append({"p": [round(r(-8, 10), 1), round(r(0.4, 1.0), 1), round(r(-60, 60), 1)], "s": round(r(6, 11), 1), "a": round(r(0.07, 0.15), 2)})
    for z in range(-54, 56, 6): L["shafts"].append({"p": [round(r(-12, -4), 1), round(r(8, 12), 1), round(z + r(-2, 2), 1)], "len": round(r(15, 24), 1), "w": round(r(1.6, 4.5), 1), "a": round(r(0.14, 0.3), 3)})
    # rocks and stumps in the grass
    for _ in range(14):
        x, z = r(-34, 40), r(-62, 62)
        if blocked(x, z, 1) or (APRON_X0 - 1 < x < APRON_X1) or abs(x) < 12: continue
        prop(rnd.choice(("PH_rock_moss_set_01", "PH2_Stump", "PH_dead_tree_trunk")), x, z, r(0, 360), r(1.2, 2.6))
    prop("WaterTower", -31, 44, 20, 13, "H", tint=[0.7, 0.68, 0.66])


def gameplay():
    sx, sz, sw, sd = BOUNDS
    spawns = []
    for z in range(-46, 47, 8):
        spawns += [-26.0, 0, float(z), 26.0, 0, float(z)]
    for x in range(-22, 23, 8):
        spawns += [float(x), 0, -49.0, float(x), 0, 49.0]
    L["game"] = {
        "player": [11.0, 0.2, -5.0],
        "fuel": [-14.2, 0, -26.5, 20.2, 0, 33.5, 5.0, 0, -41.0],
        "crates": [13.6, 0, -16.5, 21.5, 0, 12.5, -12.4, 0, -10.5, -8.6, 0.9, 25.0, -16.4, 0, 27.0, 18.4, 0, -33.0, 2.4, 0, 44.0, -9.2, 0.9, -28.0],
        "mechanic": [-15.6, 0, 0.0],
        "spawns": spawns,
        "bounds": list(BOUNDS),
        "cam": {"pitch": 28.0, "yaw": -62.0, "dist": 27.5, "fov": 38.0, "bias": [-7.0, 0, -1.0]},
    }
    x0, z0, w, d = BOUNDS
    for c, s in (((x0 - 0.5, 2, 0), (1, 4, d + 10)), ((x0 + w + 0.5, 2, 0), (1, 4, d + 10)),
                 ((x0 + w / 2, 2, z0 - 0.5), (w + 2, 4, 1)), ((x0 + w / 2, 2, z0 + d + 0.5), (w + 2, 4, 1))):
        L["walls"].append({"p": list(c), "s": list(s), "walk": False})


def lighting():
    # Low golden sun from the front-left of the train: it rakes across the yard, lights the locomotive's face and the car
    # sides, and throws long tree shadows. Cool sky fill keeps the shadows teal; warm practicals sit on top.
    L["env"] = {
        "day": {"sun": [24, -52], "sunColor": [1.0, 0.84, 0.63], "sunI": 2.9, "shadow": 0.92,
                "sky": [0.40, 0.48, 0.53], "equator": [0.33, 0.38, 0.39], "ground": [0.16, 0.16, 0.13],
                "fog": [0.40, 0.43, 0.40], "fogStart": 28, "fogEnd": 125,
                "exposure": -0.12, "contrast": 20, "saturation": 6, "filter": [1.0, 0.99, 0.96],
                "shadowsTone": [0.95, 1.0, 1.02], "highlightsTone": [1.06, 1.0, 0.91], "bloom": 0.7, "vignette": 0.34},
        "night": {"sun": [38, -58], "sunColor": [0.55, 0.72, 1.0], "sunI": 0.75, "shadow": 0.85,
                  "sky": [0.16, 0.20, 0.25], "equator": [0.11, 0.135, 0.16], "ground": [0.05, 0.05, 0.055],
                  "fog": [0.06, 0.085, 0.115], "fogStart": 26, "fogEnd": 95,
                  "exposure": 0.8, "contrast": 8, "saturation": -22, "filter": [0.96, 0.99, 1.0],
                  "shadowsTone": [0.97, 1.0, 1.03], "highlightsTone": [1.1, 1.0, 0.86], "bloom": 1.0, "vignette": 0.36},
    }
    L["wind"] = {"dir": [-0.55, 0.83], "strength": 1.0, "gust": 0.45}
    L["terrain"] = {"rect": list(TERR), "splat": "Data/station_splat",
                    "layers": [{"tex": "grass_ground", "tile": 5.0, "tint": [0.36, 0.5, 0.27]},
                               {"tex": "forest_ground_04", "tile": 4.0, "tint": [0.78, 0.74, 0.68]},
                               {"tex": "ballast", "tile": 2.2, "tint": [0.8, 0.77, 0.72]},
                               {"tex": "concrete_grey", "tile": 4.0, "tint": [0.74, 0.74, 0.72]}]}


def main():
    os.makedirs(ROOT, exist_ok=True)
    maps = build_splat()
    tracks(); station(); apron(); gameplay(); lighting()
    vegetation(maps)
    L["props"] = [p for p in L["props"] if p]
    # no trunk on a spawn point or objective (drop the tree and its collider)
    g = L["game"]; pts = [(g[k][i], g[k][i + 2]) for k in ("player", "fuel", "crates", "mechanic", "spawns") for i in range(0, len(g[k]), 3)]
    for q in L["scatter"]:
        if not q["m"].startswith("TREE") or q.get("only"): continue
        rows = [q["d"][i:i + 5] for i in range(0, len(q["d"]), 5)]
        gone = [w for w in rows if any((w[0] - a) ** 2 + (w[2] - b) ** 2 < 3.2 for a, b in pts)]
        q["d"] = [v for w in rows if w not in gone for v in w]
        L["walls"] = [w for w in L["walls"] if not any(w["p"][0] == t[0] and w["p"][2] == t[2] for t in gone)]
    with open(os.path.join(ROOT, "station_layout.json"), "w") as f:
        json.dump(L, f, separators=(",", ":"))
    n_sc = sum(len(s["d"]) // 5 for s in L["scatter"])
    print(f"props {len(L['props'])}  foliage {n_sc}  trees {sum(len(q['d']) // 5 for q in L['scatter'] if q['m'].startswith('TREE'))}  fires {len(L['fires'])}  wires {len(L['wires'])}")


if __name__ == "__main__":
    main()
