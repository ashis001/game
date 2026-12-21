# Game-ready trees, bushes, carpet grass and leaf litter (~150 to 3000 triangles each).
# Trunks and limbs are tapered tubes; foliage is folded leaf-cluster cards cut from leaf_atlas (make_fx_textures.py).
# Every model is 1 m tall with its origin at the foot, like the other FOL_* plants, so the layout's scatter scales them.
# Usage: blender -b -P Tools/build_trees.py -- Assets/ZombieExpress/Resources/Models
import bpy, bmesh, sys, os, math, random, shutil
from mathutils import Vector, Matrix
DST = sys.argv[sys.argv.index("--") + 1]
TEX = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(DST))), "SourceTextures")
CELL = {"A": (0, 0.5), "B": (0.5, 0.5), "fir": (0, 0), "dry": (0.5, 0)}      # leaf_atlas quarters (u0, v0)
bpy.ops.wm.read_factory_settings(use_empty=True)


def material(name, tex, ext):
    m = bpy.data.materials.new("ZE_" + name); m.use_nodes = True; nt = m.node_tree
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(TEX, tex + "_albedo." + ext))
    nt.links.new(t.outputs[0], nt.nodes["Principled BSDF"].inputs["Base Color"]); return m
LEAVES, BARK, GRASS = material("Leaves", "leaf_atlas", "png"), material("Bark", "bark_tree", "jpg"), material("Grass", "grass_atlas", "png")
FILES = {"ZE_Leaves": ("leaf_atlas_albedo.png", "leaf_atlas_normal.png"), "ZE_Bark": ("bark_tree_albedo.jpg", "bark_tree_normal.jpg"),
         "ZE_Grass": ("grass_atlas_albedo.png", "grass_atlas_normal.png")}


class Plant:
    def __init__(s, seed):
        s.q = random.Random(seed); s.bm = bmesh.new(); s.uv = s.bm.loops.layers.uv.new("UVMap"); s.center = Vector((0, 0, 0)); s.cards = []

    def tube(s, pts, r0, r1, sides):
        rings = []; n = len(pts); L = 0
        for i, p in enumerate(pts):
            d = (pts[min(n - 1, i + 1)] - pts[max(0, i - 1)]).normalized(); ref = Vector((1, 0, 0)) if abs(d.x) < 0.8 else Vector((0, 1, 0))
            a = d.cross(ref).normalized(); b = d.cross(a); r = r0 + (r1 - r0) * i / (n - 1)
            if i: L += (p - pts[i - 1]).length
            rings.append(([s.bm.verts.new(p + (a * math.cos(k * math.tau / sides) + b * math.sin(k * math.tau / sides)) * r) for k in range(sides)], L))
        for (A, la), (B, lb) in zip(rings, rings[1:]):
            for k in range(sides):
                f = s.bm.faces.new((A[k], A[(k + 1) % sides], B[(k + 1) % sides], B[k])); f.smooth = True; f.material_index = 1
                for l, u in zip(f.loops, ((k, la), (k + 1, la), (k + 1, lb), (k, lb))): l[s.uv].uv = (u[0] / sides * max(1, round(r0 * 5)), u[1] * 0.45)

    def limb(s, start, d, length, r, segs, sides, wander=0.25, lift=0.0):
        pts = [start.copy()]; d = d.normalized()
        for i in range(segs):
            d = (d + Vector((s.q.uniform(-1, 1), s.q.uniform(-1, 1), s.q.uniform(-0.6, 1) * 0.6)) * wander + Vector((0, 0, lift))).normalized()
            pts.append(pts[-1] + d * length / segs)
        s.tube(pts, r, r * 0.35, sides); return pts

    def card(s, p, d, size, cell, droop=0.12, aspect=1.0):
        """Two-panel card, foot at p, growing along d, folded across its length so it never reads as a flat plane."""
        d = d.normalized(); side = d.cross(Vector((s.q.uniform(-1, 1), s.q.uniform(-1, 1), s.q.uniform(-1, 1)))).normalized(); up = side.cross(d)
        if up.z < 0: up = -up
        u0, v0 = CELL[cell]; w = size * aspect; rows = []
        for t, bend in ((0, 0), (0.5, 0.1), (1, -droop)):
            c = p + d * size * t + up * size * bend
            rows.append((s.bm.verts.new(c - side * w / 2), s.bm.verts.new(c + side * w / 2), t))
        for (a, b, t0), (c, e, t1) in zip(rows, rows[1:]):
            f = s.bm.faces.new((a, b, e, c)); f.material_index = 0; f.smooth = True
            for l, (u, v) in zip(f.loops, ((0.01, t0), (0.99, t0), (0.99, t1), (0.01, t1))): l[s.uv].uv = (u0 + u * 0.5, v0 + (0.01 + v * 0.98) * 0.5)

    def finish(s, name, mats, up_bias=0.35, height=None):
        me = bpy.data.meshes.new(name); s.bm.to_mesh(me); s.bm.free()
        zs = [v.co.z for v in me.vertices]; lo = min(zs); h = max(zs) - lo
        me.transform(Matrix.Scale(1 / h, 4) @ Matrix.Translation((0, 0, -lo)))
        c = s.center / h; ns = [None] * len(me.loops)
        for p in me.polygons:                                         # canopy normals: a soft sphere, so the crown shades as one volume
            for li in p.loop_indices:
                v = me.vertices[me.loops[li].vertex_index]
                ns[li] = v.normal if mats[p.material_index] is BARK else ((v.co - c).normalized() + Vector((0, 0, up_bias))).normalized()
        for m in mats: me.materials.append(m)
        me.normals_split_custom_set([tuple(n) for n in ns])
        ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
        d = os.path.join(DST, name); os.makedirs(d, exist_ok=True)
        for m in mats:
            for f in FILES[m.name]: shutil.copyfile(os.path.join(TEX, f), os.path.join(d, f))
        bpy.ops.export_scene.fbx(filepath=os.path.join(d, name + ".fbx"), use_selection=True, path_mode='STRIP', embed_textures=False,
                                 apply_scale_options='FBX_SCALE_UNITS', bake_space_transform=True, axis_forward='-Z', axis_up='Y', object_types={'MESH'}, mesh_smooth_type='FACE')
        print("TREE", name, "tris", sum(len(p.vertices) - 2 for p in me.polygons), "radius/height", round(max(v.co.xy.length for v in me.vertices), 2))
        bpy.data.objects.remove(ob)


def broadleaf(name, seed, H, spread, limbs, cells, size, density):
    t = Plant(seed); q = t.q
    trunk = t.limb(Vector((0, 0, -0.2)), Vector((q.uniform(-.12, .12), q.uniform(-.12, .12), 1)), H * 0.72, H * 0.03, 8, 9, 0.12, 0.12)
    for k in range(5):                                                # root flare
        a = k * math.tau / 5 + q.uniform(-.3, .3); t.tube([Vector((0, 0, 0.5)), Vector((math.cos(a) * 0.35, math.sin(a) * 0.35, 0.12)), Vector((math.cos(a) * 0.75, math.sin(a) * 0.75, -0.15))], H * 0.016, 0.03, 5)
    t.center = Vector((0, 0, H * 0.6)); tips = []
    for k in range(limbs):
        f = 0.35 + 0.65 * k / (limbs - 1); i = min(len(trunk) - 2, int(f * (len(trunk) - 1))); p = trunk[i].lerp(trunk[i + 1], f * (len(trunk) - 1) - i)
        a = k * 2.4 + q.uniform(-.4, .4); L = spread * (1.15 - 0.55 * f) * q.uniform(0.8, 1.15)
        main = t.limb(p, Vector((math.cos(a), math.sin(a), 0.35 + 0.8 * f)), L, H * 0.0125 * (1.3 - 0.6 * f), 5, 5, 0.22, 0.05)
        tips += [(x, (main[-1] - main[0])) for x in main[2:]]
        for _ in range(4):
            j = q.randrange(1, 5); b = a + q.uniform(-1.3, 1.3)
            sub = t.limb(main[j], Vector((math.cos(b), math.sin(b), q.uniform(0.1, 0.9))), L * q.uniform(0.35, 0.6), H * 0.005, 3, 3, 0.3)
            tips += [(x, sub[-1] - sub[0]) for x in sub[1:]]
    for p, d in tips:
        for _ in range(density):
            out = (p - t.center).normalized() * 0.8 + d.normalized() * 0.5 + Vector((q.uniform(-1, 1), q.uniform(-1, 1), q.uniform(-0.5, 0.9))) * 0.8
            t.card(p - out.normalized() * size * 0.2, out, size * q.uniform(0.75, 1.25), q.choice(cells))
    t.finish(name, [LEAVES, BARK])


def fir(name, seed, H, width, whorls):
    t = Plant(seed); q = t.q; t.center = Vector((0, 0, H * 0.35))
    trunk = t.limb(Vector((0, 0, -0.2)), Vector((0, 0, 1)), H, H * 0.017, 9, 8, 0.03, 0.2)
    for w in range(whorls):
        f = 0.12 + 0.87 * w / (whorls - 1); z = f * H; L = width * (1 - f) ** 0.85 * q.uniform(0.85, 1.12) + 0.3; n = 7 if f < 0.7 else 5
        for k in range(n):
            a = k * math.tau / n + w * 1.1 + q.uniform(-.25, .25)
            if q.random() < 0.08: continue
            t.card(Vector((0, 0, z)), Vector((math.cos(a), math.sin(a), 0.12 - 0.4 * (1 - f) + q.uniform(-.1, .1))), L, "fir", 0.16, 0.8)
            if L > 1.4: t.card(Vector((math.cos(a), math.sin(a), 0)) * L * 0.25 + Vector((0, 0, z - 0.1)), Vector((math.cos(a + .35), math.sin(a + .35), -0.5)), L * 0.62, "fir", 0.2, 0.8)
    for k in range(3): t.card(trunk[-1] - Vector((0, 0, 0.7)), Vector((q.uniform(-.15, .15), q.uniform(-.15, .15), 1)), 1.1, "fir", 0, 0.6)
    t.finish(name, [LEAVES, BARK])


broadleaf("TREE_OakA", 1, 11, 4.6, 11, "AAB", 1.5, 2)
broadleaf("TREE_OakB", 7, 9, 3.6, 10, "ABB", 1.35, 2)
broadleaf("TREE_Autumn", 12, 8, 3.2, 9, ("B", "dry", "dry"), 1.3, 2)
fir("TREE_FirA", 3, 15, 3.3, 24); fir("TREE_FirB", 9, 12, 2.5, 20)
# dead tree: bare limbs only
t = Plant(21); q = t.q; trunk = t.limb(Vector((0, 0, -0.2)), Vector((0.05, 0, 1)), 8, 0.26, 8, 8, 0.16, 0.1)
for k in range(11):
    i = q.randrange(3, 8); a = k * 2.4; m = t.limb(trunk[i], Vector((math.cos(a), math.sin(a), 0.7)), q.uniform(1.4, 2.8), 0.08, 5, 5, 0.35)
    for _ in range(4): b = a + q.uniform(-1.2, 1.2); t.limb(m[q.randrange(1, 5)], Vector((math.cos(b), math.sin(b), 0.6)), q.uniform(0.6, 1.3), 0.03, 3, 3, 0.4)
t.finish("TREE_Dead", [LEAVES, BARK])
for name, seed, cells, n in (("FOL_BushA", 31, "AAB", 46), ("FOL_BushB", 37, ("A", "B", "dry"), 38)):
    t = Plant(seed); q = t.q
    for _ in range(n):
        a = q.uniform(0, math.tau); r = 0.6 * math.sqrt(q.random())
        t.card(Vector((math.cos(a) * r, math.sin(a) * r, q.uniform(-0.1, 0.35))), Vector((math.cos(a) * q.uniform(.2, 1), math.sin(a) * q.uniform(.2, 1), q.uniform(0.5, 1.2))), q.uniform(0.6, 1.0), q.choice(cells))
    t.finish(name, [LEAVES], 0.6)
t = Plant(41); q = t.q                                                # leaf litter: clusters lying almost flat
for _ in range(7):
    a = q.uniform(0, math.tau); t.card(Vector((q.uniform(-.6, .6), q.uniform(-.6, .6), q.uniform(0.01, 0.06))), Vector((math.cos(a), math.sin(a), 0.0)), q.uniform(0.35, 0.6), "dry", 0.02)
t.center = Vector((0, 0, -50)); t.finish("FOL_LeafLitter", [LEAVES], 2.0)
# carpet grass: a wide patch of single-triangle blades that turns bare ground into a lawn
for name, seed, pal in (("FOL_CarpetA", 51, (0, 0, 0, 1)), ("FOL_CarpetB", 52, (0, 1, 1, 2))):
    t = Plant(seed); q = t.q
    for _ in range(210):
        a = q.uniform(0, math.tau); r = 2.3 * math.sqrt(q.random()); w = q.uniform(0, math.tau); h = q.uniform(0.45, 1.0) * (1 - 0.3 * r / 2.3); col = q.choice(pal)
        p = Vector((math.cos(a) * r, math.sin(a) * r, 0)); s = Vector((math.cos(w), math.sin(w), 0)) * q.uniform(0.05, 0.085); lean = Vector((q.uniform(-.45, .45), q.uniform(-.45, .45), h))
        f = t.bm.faces.new((t.bm.verts.new(p - s), t.bm.verts.new(p + s), t.bm.verts.new(p + lean)))
        for l, u in zip(f.loops, ((col / 3 + .05, 0), (col / 3 + .28, 0), (col / 3 + .16, 1))): l[t.uv].uv = u
    t.center = Vector((0, 0, -6)); t.finish(name, [GRASS], 1.0)
