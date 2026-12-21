# Models of the places beyond the station: sawmill, Harrow Bridge, ironworks, the coast.
# Usage: blender -b --python-exit-code 1 -P tools/build_places.py -- <project dir> [name...]
# Metres, Blender Z up, length along Y, ground at z=0, origin where the level places it. Materials keep only their ZE_* name.
import bpy, bmesh, sys, os, math, random, json
from mathutils import Matrix, Vector
a = sys.argv[sys.argv.index("--") + 1:]; ROOT = a[0]; PICK = a[1:]; OUT = os.path.join(ROOT, "models")
TILE = {m["name"]: m["tile"] for m in json.load(open(os.path.join(ROOT, "data/materials.json")))["materials"]}
R = random.Random(11)
def rot(r): return Matrix.Rotation(math.radians(r[2]), 4, 'Z') @ Matrix.Rotation(math.radians(r[1]), 4, 'Y') @ Matrix.Rotation(math.radians(r[0]), 4, 'X')
class M:
    def __init__(s, n): bpy.ops.wm.read_factory_settings(use_empty=True); s.n = n; s.b = {}; R.seed(n)
    def bm(s, m): return s.b.setdefault(m, bmesh.new())
    def box(s, m, p, d, r=(0, 0, 0)): bmesh.ops.create_cube(s.bm(m), size=1, matrix=Matrix.Translation(p) @ rot(r) @ Matrix.Diagonal((*d, 1)))
    def cyl(s, m, p, r, h, ro=(0, 0, 0), n=14, r2=None, cap=True): bmesh.ops.create_cone(s.bm(m), cap_ends=cap, segments=n, radius1=r, radius2=r if r2 is None else r2, depth=h, matrix=Matrix.Translation(p) @ rot(ro))
    def ball(s, m, p, r, sc=(1, 1, 1), n=12): bmesh.ops.create_uvsphere(s.bm(m), u_segments=n, v_segments=max(6, n // 2), radius=r, matrix=Matrix.Translation(p) @ Matrix.Diagonal((*sc, 1)))
    def bar(s, m, p, q, t): p, q = Vector(p), Vector(q); d = q - p; bmesh.ops.create_cube(s.bm(m), size=1, matrix=Matrix.Translation((p + q) / 2) @ d.to_track_quat('Y', 'Z').to_matrix().to_4x4() @ Matrix.Diagonal((t, d.length, t, 1)))
    def face(s, m, vs): b = s.bm(m); b.faces.new([b.verts.new(v) for v in vs])
    def log(s, p, r, h, ro=(90, 0, 0), m="WoodDark"):
        s.cyl(m, p, r * R.uniform(.92, 1.05), h, ro, 11, r * R.uniform(.82, .95)); e = rot(ro) @ Vector((0, 0, h / 2 + .006))
        for k in (-1, 1): s.cyl("Planks", Vector(p) + e * k, r * .8, .012, ro, 11)
    def planks(s, m, x, y0, y1, z0, z1, t=.06, w=.28, axis='x'):
        y = y0
        while y < y1 - .05:
            h = z1 + R.uniform(-.05, .03); c = (y + min(w, y1 - y) / 2); d = min(w, y1 - y) - .018; o = R.uniform(-.015, .015)
            s.box(m, (x + o, c, (z0 + h) / 2) if axis == 'x' else (c, x + o, (z0 + h) / 2), (t, d, h - z0) if axis == 'x' else (d, t, h - z0)); y += w
    def done(s):
        obs = []
        for m, bm in s.b.items():
            uv = bm.loops.layers.uv.new("UVMap"); bm.normal_update(); t = TILE[m]
            for f in bm.faces:
                k = max(range(3), key=lambda i: abs(f.normal[i])); i, j = [(1, 2), (0, 2), (0, 1)][k]
                for l in f.loops: l[uv].uv = (l.vert.co[i] / t, l.vert.co[j] / t)
                f.smooth = False
            me = bpy.data.meshes.new(m); bm.to_mesh(me); bm.free(); mt = bpy.data.materials.new("ZE_" + m); mt.use_nodes = True; me.materials.append(mt); o = bpy.data.objects.new(m, me); bpy.context.scene.collection.objects.link(o); obs.append(o)
        for o in obs: o.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; o.name = o.data.name = s.n
        bpy.ops.export_scene.gltf(filepath=f"{OUT}/{s.n}.glb", export_format='GLB', export_animations=False, export_yup=True, export_tangents=True); print("MODEL", s.n, len(o.data.polygons), [round(v, 1) for v in o.dimensions])
def window(m, x, y, z, w, h, lit, s=1):     # on a wall facing +-X
    m.box("WindowLit" if lit else "WindowDark", (x, y, z), (.06, w, h)); m.box("ConcreteLt", (x + .06 * s, y, z - h / 2 - .08), (.22, w + .3, .14)); m.box("ConcreteLt", (x + .04 * s, y, z + h / 2 + .1), (.14, w + .3, .2))
    for k in range(1, 3): m.box("RustDark", (x + .04 * s, y - w / 2 + w * k / 3, z), (.06, .05, h))
    for k in range(1, 3): m.box("RustDark", (x + .04 * s, y, z - h / 2 + h * k / 3), (.06, w, .05))
def gable(m, w, l, z, rise, mat, over=.5, t=.1):   # ridge along Y
    sl = math.hypot(w / 2 + over, rise * (w / 2 + over) / (w / 2)); ang = math.degrees(math.atan2(rise, w / 2))
    for s in (-1, 1):
        n = int((l + 2 * over) / 1.1); 
        for k in range(n):
            if R.random() < .05: continue
            m.box(mat, (s * (w / 4 + over / 2), -l / 2 - over + .55 + k * (l + 2 * over) / n, z + rise / 2 - over * rise / w + .06 * (k % 2)), (sl, (l + 2 * over) / n + .03, t * .5), (0, s * ang + R.uniform(-.7, .7), 0))
    m.box("RustDark", (0, 0, z + rise + .05), (.35, l + 2 * over, .1))

def LogPile():
    m = M("LogPile"); r = .36
    for row, n in enumerate((6, 5, 4, 2)):
        for k in range(n): m.log(((k - (n - 1) / 2) * r * 2.02, R.uniform(-.25, .25), r + row * r * 1.74), r, 7 + R.uniform(-.4, .4))
    for y in (-2.4, 2.4):
        for s in (-1, 1): m.box("Steel", (s * 2.45, y, .9), (.1, .1, 1.8), (0, s * 8, 0))
    m.done()
def LogJam():
    m = M("LogJam")
    for (x, y, z, r, l, ax) in ((0, 0, .42, .42, 5.6, (4, 90, 8)), (.3, .9, .38, .36, 5.0, (0, 90, -14)), (-.4, -.8, .36, .34, 5.2, (0, 90, 18)), (.1, .2, 1.02, .34, 4.6, (0, 86, -6)), (-.5, .1, .9, .2, 3.4, (0, 70, 40))): m.log((x, y, z), r, l, ax)
    for k in range(9): a_ = R.uniform(0, 6.28); m.cyl("WoodDark", (math.cos(a_) * 1.6, math.sin(a_), .9), .05, 1.5, (R.uniform(20, 80), 0, math.degrees(a_)), 6, .015)
    m.done()
def LumberStack():
    m = M("LumberStack")
    for lay in range(7):
        z = .12 + lay * .17
        for k in range(6):
            if lay == 6 and R.random() < .5: continue
            m.box("Planks", ((k - 2.5) * .3, R.uniform(-.12, .12), z + .06), (.27, 3.9 + R.uniform(-.2, .1), .1), (0, 0, R.uniform(-.8, .8)))
        for y in (-1.4, 0, 1.4): m.box("WoodDark", (0, y, z - .02), (1.8, .08, .05))
    m.done()
def SawShed():
    m = M("SawShed"); W, L, H = 8.5, 18, 4.6
    for y in range(5):
        Y = -L / 2 + .4 + y * (L - .8) / 4
        for x in (-W / 2 + .2, W / 2 - .2): m.box("WoodDark", (x, Y, H / 2), (.3, .3, H)); m.box("WoodDark", (x * .86, Y, H - .6), (.14, .14, 1.6), (0, 45 if x < 0 else -45, 0))
        m.box("WoodDark", (0, Y, H), (W, .26, .3)); m.bar("WoodDark", (-W / 2, Y, H), (0, Y, H + 2.2), .2); m.bar("WoodDark", (W / 2, Y, H), (0, Y, H + 2.2), .2); m.box("WoodDark", (0, Y, H + 1.1), (.2, .2, 2.2))
    gable(m, W, L, H + .15, 2.2, "Corrugated", .7)
    m.planks("Wood", -W / 2 + .05, -L / 2, L / 2, .05, 3.5)                         # back wall
    m.box("Wood", (0, 0, .06), (W, L, .12))
    # saw bench, blade, rollers, belt to the sawdust heap
    m.box("RustDark", (.6, 0, .75), (1.5, 11, .16)); 
    for k in range(12): m.cyl("Steel", (.6, -5.2 + k * .95, .9), .09, 1.4, (0, 90, 0), 8); m.box("RustDark", (.6, -5.2 + k * .95, .4), (1.2, .1, .7))
    m.cyl("Steel", (.6, .4, 1.3), .85, .03, (0, 90, 0), 28); m.box("Yellow", (1.5, .4, .9), (.7, 1.3, 1.0)); m.box("Hazard", (1.5, .4, 1.43), (.74, 1.34, .08)); m.log((.35, -3.6, 1.22), .32, 4.4)
    m.box("Planks", (.8, 4, 1.02), (.5, 3.4, .12)); m.box("Planks", (.4, 4.2, 1.02), (.25, 3.2, .1))
    for (x, y) in ((-2.6, -6.5), (-2.6, 6)): 
        for k in range(5): m.box("Planks", (x, y, .2 + k * .16), (1.5, 3.2, .12), (0, 0, R.uniform(-2, 2)))
    m.ball("Sandbag", (2.6, 7, .1), 1.5, (1, 1.2, .55)); m.done()
def Cabin():
    m = M("Cabin"); W, L, H = 6, 8, 2.9
    for k in range(10):                                                               # log walls
        z = .18 + k * .29
        for x in (-W / 2, W / 2): m.cyl("WoodDark", (x, 0, z), .155, L + .5, (90, 0, 0), 8)
        for y in (-L / 2, L / 2): m.cyl("WoodDark", (0, y, z + .14), .155, W + .5, (0, 90, 0), 8)
    for s in (-1, 1): m.face("Wood", [(-W / 2, s * L / 2, H), (W / 2, s * L / 2, H), (0, s * L / 2, H + 2.1)][::s])
    gable(m, W, L, H, 2.1, "Planks", .8, .16); m.box("Wood", (W / 2 + .1, -.8, 1.1), (.16, 1.1, 2.1)); m.box("RustDark", (W / 2 + .2, -.45, 1.1), (.06, .06, .2))
    for y in (1.6, -2.9): m.box("WindowLit" if y > 0 else "WindowDark", (W / 2 + .14, y, 1.6), (.06, 1, .9)); m.box("Wood", (W / 2 + .18, y, 1.6), (.06, .06, .95)); m.box("Wood", (W / 2 + .18, y, 1.1), (.14, 1.2, .1))
    m.box("Brick", (-1.4, 2.2, 3.4), (.9, .9, 5)); m.box("Wood", (W / 2 + 1, -.8, .12), (1.8, 3.2, .18)); m.done()
def RailBridge():
    m = M("RailBridge"); L = 18
    for s in (-1, 1):
        x = s * 2.25; m.box("Rust", (x, 0, -.5), (.35, L, .95)); m.box("RustAccent", (x, 0, 2.5), (.3, L - 3.6, .3)); m.box("RustAccent", (x, 0, -.02), (.5, L, .08))
        n = 7; step = (L - .6) / n
        for k in range(n + 1):
            y = -L / 2 + .3 + k * step; top = 2.5 if 0 < k < n else 0
            if top: m.box("Rust", (x, y, 1.2), (.22, .26, 2.6))
            if k < n:
                y2 = y + step; a_, b_ = ((x, y, 0), (x, y2, 2.4)) if k < n / 2 else ((x, y, 2.4), (x, y2, 0)); m.bar("Rust", a_, b_, .2)
        for k in range(28): m.box("Steel", (x + s * .2, -L / 2 + .3 + k * .64, -.15), (.05, .1, .1))
    for k in range(13): m.box("RustDark", (0, -L / 2 + .5 + k * 1.4, -.55), (4.4, .3, .5))
    m.box("WoodDark", (0, 0, -.22), (4.2, L, .1))
    for y in (-L / 2 + .4, L / 2 - .4): m.box("Brick", (0, y, -3.4), (6.4, 1.8, 5.6)); m.box("ConcreteLt", (0, y, -.75), (6.8, 2.1, .4))
    m.box("Brick", (0, 0, -3.8), (5.4, 1.7, 5.4)); m.box("ConcreteLt", (0, 0, -1.2), (5.8, 2, .4)); m.done()
def RoadBridge():
    m = M("RoadBridge"); L, W = 18, 6
    m.box("ConcreteLt", (0, 0, -.2), (W, L, .44)); m.box("Concrete", (0, 0, -.65), (W - 1.6, L, .6))
    for s in (-1, 1):
        m.box("Concrete", (s * (W / 2 - .2), 0, .12), (.5, L, .3))
        for k in range(10):
            if (s, k) in ((1, 4), (1, 5), (-1, 7)): continue
            y = -L / 2 + .6 + k * 1.86; m.box("Concrete", (s * (W / 2 - .15), y, .65), (.22, .3, .9)); 
            if k < 9 and (s, k + 1) not in ((1, 4), (1, 5), (-1, 7)): m.box("Concrete", (s * (W / 2 - .15), y + .93, 1.05), (.18, 1.9, .16)); m.box("Steel", (s * (W / 2 - .15), y + .93, .7), (.06, 1.9, .06))
    for y in (-4.5, 4.5): m.box("Concrete", (0, y, -3.4), (W - 1.5, 1.2, 5.2)); m.box("ConcreteLt", (0, y, -1.0), (W - .6, 1.5, .4))
    m.box("Black", (.6, 2.2, .025), (1.4, 1.1, .012), (0, 0, 24)); m.box("Black", (-1.1, -4.8, .025), (1.0, 1.6, .012), (0, 0, -15)); m.done()
def Container():
    m = M("Container"); L, W, H = 6.06, 2.44, 2.6
    m.box("Corrugated", (0, 0, H / 2 + .06), (W - .1, L - .1, H - .14))
    for s in (-1, 1):
        for k in range(27): m.box("Corrugated", (s * (W / 2 - .04), -L / 2 + .32 + k * .208, H / 2 + .05), (.07, .1, H - .3))
        for t in (-1, 1): m.box("RustDark", (s * (W / 2 - .08), t * (L / 2 - .08), H / 2), (.18, .18, H))
        for z in (.09, H - .09): m.box("RustDark", (s * (W / 2 - .06), 0, z), (.12, L, .16)); m.box("RustDark", (0, s * (L / 2 - .06), z), (W, .12, .16))
        m.cyl("Steel", (s * .3, L / 2 + .02, H / 2), .03, H - .4, (0, 0, 0), 6); m.cyl("Steel", (s * .8, L / 2 + .02, H / 2), .03, H - .4, (0, 0, 0), 6)
    m.box("Black", (0, L / 2 - .02, H / 2), (.03, .06, H - .3)); m.done()
def Factory():
    m = M("Factory"); W, L, H = 14, 42, 9
    m.box("Brick", (0, 0, H / 2), (W, L, H)); m.box("ConcreteLt", (0, 0, .5), (W + .3, L + .3, 1)); m.box("ConcreteLt", (0, 0, H - .2), (W + .35, L + .35, .4))
    for k in range(8):
        y = -L / 2 + 2.6 + k * (L - 5.2) / 7; m.box("Brick", (W / 2 + .12, y, H / 2), (.5, .8, H))
        if k < 7:
            Y = y + (L - 5.2) / 14
            if k in (1, 5): m.box("RustDark", (W / 2 + .1, Y, 2.5), (.2, 4, 5)); m.box("Ember" if k == 1 else "Black", (W / 2 + .16, Y, 2.2), (.16, 2.2, 4.2)); m.box("Hazard", (W / 2 + .2, Y, 5.1), (.2, 4.2, .25))
            else: window(m, W / 2 + .03, Y, 3.0, 3.2, 2.6, R.random() < .35)
            window(m, W / 2 + .03, Y, 6.9, 3.2, 2.2, R.random() < .4)
    for k in range(6):                                                                # saw-tooth roof with lit glazing
        y = -L / 2 + k * 7; m.face("Corrugated", [(-W / 2, y, H + 3.2), (W / 2, y, H + 3.2), (W / 2, y + 7, H), (-W / 2, y + 7, H)]); m.face("WindowLit" if k in (1, 3, 4) else "WindowDark", [(W / 2, y, H), (W / 2, y, H + 3.2), (-W / 2, y, H + 3.2), (-W / 2, y, H)])
        for s in (-1, 1): m.face("Brick", [(s * W / 2, y, H), (s * W / 2, y + 7, H), (s * W / 2, y, H + 3.2)][::s])
        for j in range(8): m.box("RustDark", (-W / 2 + j * 2, y - .04, H + 1.6), (.12, .1, 3.2))
    for y in (-12, 4): m.cyl("Rust", (W / 2 + 1.6, y, 5), .5, 10, (0, 0, 0), 14); m.cyl("Rust", (W / 2 + .8, y, 9.6), .5, 2, (0, 90, 0), 14); m.box("RustDark", (W / 2 + 1.6, y, .3), (1.5, 1.5, .6))
    m.done()
def Chimney():
    m = M("Chimney"); m.box("Brick", (0, 0, 1.2), (4.4, 4.4, 2.4)); m.cyl("Brick", (0, 0, 14), 1.75, 24, (0, 0, 0), 20, 1.15); m.cyl("ConcreteLt", (0, 0, 26), 1.35, .6, (0, 0, 0), 20)
    for z in (8, 13, 18, 23): m.cyl("RustDark", (0, 0, z), 1.72 - (z - 2) * .025, .16, (0, 0, 0), 20)
    m.cyl("Black", (0, 0, 26.32), 1, .04); m.done()
def Tank():
    m = M("Tank"); r = 4.2; m.cyl("Rust", (0, 0, 3.4), r, 6.6, (0, 0, 0), 32); m.cyl("RustAccent", (0, 0, 7.15), r + .05, .9, (0, 0, 0), 32, .3)
    for z in (.2, 2.4, 4.6, 6.7): m.cyl("RustDark", (0, 0, z), r + .07, .16, (0, 0, 0), 32)
    for k in range(30): a_ = k / 30 * math.pi * 1.1 - 1.2; m.box("Steel", (math.cos(a_) * (r + .45), math.sin(a_) * (r + .45), .3 + k * .22), (.8, .35, .05), (0, 0, math.degrees(a_)))
    m.cyl("RustDark", (r + .6, 1.2, .8), .28, 2.2, (0, 90, 0), 12); m.cyl("Red", (r + 1.1, 1.2, 1.3), .32, .08, (0, 0, 0), 14); m.done()
def Crane():
    m = M("Crane"); H, S, D = 9.5, 13, 6
    for x in (-S / 2, S / 2):
        for y in (-D / 2, D / 2): m.bar("Yellow", (x, y, .5), (x * .97, y * .55, H), .42); m.box("RustDark", (x, y, .3), (.7, 1.1, .6))
        m.box("Yellow", (x, 0, 2.6), (.3, D * .86, .3)); m.bar("Yellow", (x, -D / 2, .8), (x, D * .4, 4.6), .16); m.bar("Yellow", (x, D / 2, .8), (x, -D * .4, 4.6), .16)
    for y in (-1.5, 1.5): m.box("Yellow", (0, y, H), (S + 5, .5, .9)); m.box("Hazard", (0, y, H + .5), (S + 5, .3, .06))
    m.box("RustDark", (1.5, 0, H + .75), (2.4, 3, .9)); m.box("Yellow", (S / 2 - 1.5, 2.6, H - 1.1), (2, 1.6, 2)); m.box("WindowLit", (S / 2 - 2.52, 2.6, H - .9), (.05, 1.3, 1))
    for x in (1.1, 1.9): m.cyl("Steel", (x, 0, H - 2.1), .03, 4, (0, 0, 0), 6)
    m.box("Red", (1.5, 0, H - 4.2), (1, .5, .6)); m.cyl("Steel", (1.5, 0, H - 4.8), .1, .7); m.done()
def Crucible():
    m = M("Crucible"); m.cyl("RustDark", (0, 0, 1.3), 1.1, 1.9, (0, 0, 0), 20, 1.4); m.cyl("Ember", (0, 0, 2.27), 1.26, .05, (0, 0, 0), 20); m.cyl("Rust", (0, 0, 1.6), 1.36, .2, (0, 0, 0), 20)
    for s in (-1, 1): m.box("Steel", (s * 1.7, 0, 1), (.35, .6, 2)); m.cyl("Steel", (s * 1.45, 0, 1.6), .2, .6, (0, 90, 0), 10)
    m.box("RustDark", (0, 0, .15), (4, 1.8, .3)); m.done()
def GatePost():
    m = M("GatePost"); m.box("ConcreteLt", (0, 0, .3), (1.1, 1.1, .6)); m.box("Yellow", (0, 0, 1.2), (.6, .6, 1.5)); m.box("Lamp", (0, 0, 2.1), (.25, .25, .25)); m.done()
def GateBoom():
    m = M("GateBoom")
    for k in range(8): m.box("Red" if k % 2 else "White", (.4 + k * .8, 0, 0), (.8, .22, .34))
    for k in range(9): m.cyl("Steel", (.4 + k * .7, 0, -.6), .025, 1.1, (0, 0, 0), 6)
    m.box("Steel", (3.2, 0, -1.15), (6, .06, .06)); m.box("RustDark", (-.5, 0, 0), (1, .5, .6)); m.done()
def Tent():
    m = M("Tent"); W, L, H = 3, 4, 2.1
    for s in (-1, 1): m.face("Canvas", [(s * W / 2, -L / 2, .02), (s * W / 2, L / 2, .02), (s * .2, L / 2 + .1, H * .85), (s * .2, -L / 2 - .1, H * .85)]); m.face("Canvas", [(s * .2, -L / 2 - .1, H * .85), (s * .2, L / 2 + .1, H * .85), (0, L / 2 + .1, H), (0, -L / 2 - .1, H)])
    m.face("Canvas", [(-W / 2, -L / 2, 0), (W / 2, -L / 2, 0), (0, -L / 2, H)]); m.face("Canvas", [(W / 2, L / 2, 0), (.5, L / 2 + .3, 0), (0, L / 2, H)]); m.face("Canvas", [(-W / 2, L / 2, 0), (-.5, L / 2 + .3, 0), (0, L / 2, H)])
    for y in (-L / 2, L / 2): m.cyl("Wood", (0, y, H / 2), .04, H + .2, (0, 0, 0), 6)
    for s in (-1, 1):
        for y in (-L / 2, 0, L / 2): m.bar("Sandbag", (s * W / 2, y, .05), (s * (W / 2 + .7), y, 0), .03)
    m.done()
def Beacon():
    m = M("Beacon")
    for k in range(6): a_ = k * 60; c, s = math.cos(math.radians(a_)), math.sin(math.radians(a_)); m.bar("WoodDark", (c * 1.15, s * 1.15, 0), (c * -.1, s * -.1, 2.3), .2)
    for z in (.5, 1.0): 
        for k in range(6): a_ = k * 60 + 30; m.cyl("Wood", (math.cos(math.radians(a_)) * (.8 - z * .3), math.sin(math.radians(a_)) * (.8 - z * .3), z), .08, 1.0, (90, 0, a_), 7)
    m.box("Planks", (0, 0, .2), (.9, .9, .35), (0, 0, 20)); 
    for k in range(7): a_ = k / 7 * 6.28; m.ball("Concrete", (math.cos(a_) * 1.5, math.sin(a_) * 1.5, .1), .26, (1, 1.2, .7), 7)
    m.done()
def Lighthouse():
    m = M("Lighthouse"); r0, r1, H = 2.6, 1.7, 17; rr = lambda z: r0 + (r1 - r0) * z / H
    for k in range(6): z = H * (k + .5) / 6; m.cyl("RedWorn" if k % 2 else "White", (0, 0, z), rr(z - H / 12), H / 6, (0, 0, 0), 28, rr(z + H / 12))
    m.cyl("ConcreteLt", (0, 0, .4), 3.3, .8, (0, 0, 0), 28); m.cyl("Steel", (0, 0, H + .12), 2.5, .24, (0, 0, 0), 28)
    for k in range(20): a_ = k / 20 * 6.283; m.cyl("Steel", (math.cos(a_) * 2.35, math.sin(a_) * 2.35, H + .75), .03, 1.1, (0, 0, 0), 5)
    for z in (H + .8, H + 1.25): bmesh.ops.create_circle(m.bm("Steel"), segments=3, radius=.01, matrix=Matrix.Translation((0, 0, z))); [m.bar("Steel", (math.cos(k / 20 * 6.283) * 2.35, math.sin(k / 20 * 6.283) * 2.35, z), (math.cos((k + 1) / 20 * 6.283) * 2.35, math.sin((k + 1) / 20 * 6.283) * 2.35, z), .04) for k in range(20)]
    m.cyl("Lamp", (0, 0, H + 1.5), .75, 1.6, (0, 0, 0), 16)
    for k in range(8): a_ = k / 8 * 6.283; m.cyl("Black", (math.cos(a_) * 1.35, math.sin(a_) * 1.35, H + 1.5), .06, 2.5, (0, 0, 0), 6)
    m.cyl("RedWorn", (0, 0, H + 3.3), 1.7, 1.2, (0, 0, 0), 20, .12); m.ball("Steel", (0, 0, H + 4), .2); m.box("WoodDark", (2.55, 0, 1.9), (.2, 1.1, 2.2))
    for (z, a_) in ((5, 20), (9, -25), (13, 10)): c, s = math.cos(math.radians(a_)), math.sin(math.radians(a_)); m.box("WindowLit", (c * rr(z), s * rr(z), z), (.2, .6, 1), (0, 0, a_))
    m.done()
def Ship():
    m = M("Ship"); L = 44      # bow toward +Y, waterline at z=0
    st = [(-22, 3.8, 4.4), (-20, 4.6, 4.2), (-10, 5.2, 3.9), (4, 5.2, 3.9), (12, 4.3, 4.5), (18, 2.2, 5.5), (22.5, .12, 6.4)]
    for (y0, w0, h0), (y1, w1, h1) in zip(st, st[1:]):
        for s in (-1, 1):
            for lo, hi, mat, k0, k1 in ((-1.5, .6, "RedWorn", .72, .88), (.6, None, "Navy", .88, 1)):
                a0, a1, b0, b1 = (lo, lo, hi or h0, hi or h1); q = [(s * w0 * k0, y0, a0), (s * w1 * k0, y1 - (1.5 if y1 > 20 and lo < 0 else 0), a1), (s * w1 * k1, y1, b1), (s * w0 * k1, y0, b0)]; m.face(mat, q if s > 0 else q[::-1])
            m.bar("White", (s * w0, y0, h0 + .06), (s * w1, y1, h1 + .06), .22); m.bar("Steel", (s * w0 * .97, y0, h0 + 1.0), (s * w1 * .97, y1, h1 + 1.0), .05)
            for k in range(5): t = k / 5; m.cyl("Steel", (s * (w0 + (w1 - w0) * t) * .97, y0 + (y1 - y0) * t, h0 + (h1 - h0) * t + .5), .03, 1.0, (0, 0, 0), 5)
        m.face("Wood", [(-w0, y0, h0), (w0, y0, h0), (w1, y1, h1), (-w1, y1, h1)])
    m.face("Navy", [(3.8, -22, 4.4), (-3.8, -22, 4.4), (-3.3, -22, -1.5), (3.3, -22, -1.5)])
    m.box("White", (0, -8, 5.6), (7.6, 17, 3.4)); m.box("White", (0, -5.5, 8.6), (6.2, 10, 2.7)); m.box("White", (0, -2.5, 11), (6.8, 4, 2.3)); m.box("RedWorn", (0, -2.5, 12.25), (7.2, 4.5, .25)); m.box("WindowLit", (0, -.45, 11.2), (6.2, .08, .9))
    for s in (-1, 1):
        for k in range(9): m.box("WindowLit" if k % 3 else "WindowDark", (s * 3.82, -15 + k * 1.75, 5.8), (.06, .8, .8))
        for k in range(5): m.box("WindowLit" if k % 4 else "WindowDark", (s * 3.12, -9 + k * 1.75, 8.8), (.06, .9, .8))
        m.ball("Yellow", (s * 4.3, -12, 8.1), .7, (1, 3, .8)); m.ball("Yellow", (s * 4.3, -7, 8.1), .7, (1, 3, .8))
    m.cyl("RedWorn", (0, -9.5, 11.6), 1.2, 4.2, (-6, 0, 0), 18); m.cyl("Black", (0, -9.75, 13.5), 1.24, .8, (-6, 0, 0), 18)
    m.cyl("Yellow", (0, 8, 8.5), .2, 10, (0, 0, 0), 8); m.bar("Yellow", (0, 8, 6), (0, 15, 12), .16); m.bar("Steel", (0, 8, 13.4), (0, 15, 12), .04); m.bar("Steel", (0, 8, 13.4), (0, 22, 6.6), .04); m.ball("Lamp", (0, 8, 13.7), .22)
    m.box("RustDark", (0, 6, 4.3), (4, 5, .8)); m.box("RustDark", (0, 12.5, 4.9), (3, 4, .7)); m.done()
def Pier():
    m = M("Pier"); L, W = 34, 5.5       # runs along X, landward end at +X
    for k in range(int(L / .34)): 
        if k in (31, 58, 59): continue
        m.box("Planks", (-k * .34 - .17, R.uniform(-.06, .06), .0), (.31, W, .1), (0, 0, R.uniform(-.7, .7)))
    for s in (-1, 1): m.box("WoodDark", (-L / 2, s * 2.2, -.2), (L, .25, .3))
    for k in range(10):
        x = -.6 - k * 3.65
        for s in (-1, 1): m.cyl("WoodDark", (x, s * 2.6, -1.6), .2, 5.2, (0, 0, 0), 9); m.cyl("Steel", (x, s * 2.6, 1.0), .21, .1, (0, 0, 0), 9)
        m.bar("WoodDark", (x, -2.6, -2.6), (x, 2.6, -.4), .14)
        if k < 9: [m.bar("Sandbag", (x, s * 2.6, .85), (x - 1.8, s * 2.6, .6), .06) or m.bar("Sandbag", (x - 1.8, s * 2.6, .6), (x - 3.65, s * 2.6, .85), .06) for s in (-1, 1)]
    m.done()
def Boat():
    m = M("Boat"); st = [(-1.9, .55, .65), (-1, .75, .6), (.5, .75, .6), (1.5, .45, .72), (2.1, .04, .9)]
    for (y0, w0, h0), (y1, w1, h1) in zip(st, st[1:]):
        for s in (-1, 1): q = [(s * w0 * .5, y0, .05), (s * w1 * .5, y1, .05), (s * w1, y1, h1), (s * w0, y0, h0)]; m.face("RedWorn", q if s > 0 else q[::-1]); m.face("Wood", q[::-1] if s > 0 else q); m.bar("White", (s * w0, y0, h0), (s * w1, y1, h1), .07)
        m.face("Wood", [(-w0 * .5, y0, .08), (w0 * .5, y0, .08), (w1 * .5, y1, .08), (-w1 * .5, y1, .08)])
    for y in (-1, .2): m.box("Planks", (0, y, .42), (1.4, .28, .05))
    m.box("Wood", (0, -1.9, .36), (1.0, .06, .6)); m.done()
def Cottage():
    m = M("Cottage"); W, L, H = 6.5, 11, 3.2; m.box("White", (0, 0, H / 2), (W, L, H)); m.box("ConcreteLt", (0, 0, .2), (W + .15, L + .15, .4))
    for s in (-1, 1): m.face("White", [(-W / 2, s * L / 2, H), (W / 2, s * L / 2, H), (0, s * L / 2, H + 2.6)][::s]); m.box("Brick", (0, s * (L / 2 - .6), H + 2.6), (1, .9, 2.2))
    gable(m, W, L, H, 2.6, "RustDark", .35, .16); m.box("RedWorn", (W / 2 + .03, 0, 1.15), (.1, 1.1, 2.2))
    for y in (-3.7, -1.8, 1.8, 3.7): window(m, W / 2 + .02, y, 1.7, 1.1, 1.2, y in (-1.8, 3.7))
    m.done()
ALL = [LogPile, LogJam, LumberStack, SawShed, Cabin, RailBridge, RoadBridge, Container, Factory, Chimney, Tank, Crane, Crucible, GatePost, GateBoom, Tent, Beacon, Lighthouse, Ship, Pier, Boat, Cottage]
for f in ALL:
    if not PICK or f.__name__ in PICK: f()
