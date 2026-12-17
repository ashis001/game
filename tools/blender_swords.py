"""Titan Blade designs for Realm of Shadows, modelled procedurally in Blender (premium pass).

Run:  Blender -b -P tools/blender_swords.py -- <glb_out_dir> <render_dir>
Each sword is built hilt-at-origin, blade along +Z (glTF +Y), about 8 units long, exported as
titan_<id>.glb, and given its own Cycles studio hero render (<render_dir>/sword_<id>.png).
"""
import bpy, bmesh, math, random, sys
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT_DIR = argv[0] if argv else "/tmp"
RENDER_DIR = argv[1] if len(argv) > 1 else "/tmp"

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

# ------------------------------------------------------------------ materials
def mat(name, base, metal=0.0, rough=0.4, emit=None, strength=0.0, coat=0.0, trans=0.0, ior=1.45):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*base, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    b.inputs["IOR"].default_value = ior
    if coat:
        b.inputs["Coat Weight"].default_value = coat
    if trans:
        b.inputs["Transmission Weight"].default_value = trans
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = strength
    return m

# ------------------------------------------------------------------ helpers
def link(obj):
    scene.collection.objects.link(obj)
    return obj

def mesh_obj(name, bm, mats):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    return link(bpy.data.objects.new(name, me))

def smoothstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)

A_SAMPLES = [0.0, 0.04, 0.08, 0.12, 0.17, 0.23, 0.3, 0.38, 0.47, 0.56, 0.65, 0.73, 0.8, 0.86, 0.91, 0.95, 0.98, 1.0]

def blade(name, length, half_w, thick, mats, curve=lambda t: 0.0, rows=90, start=0.0,
          fuller=(0.06, 0.7), fuller_w=0.24, fuller_depth=0.5, edge_from=0.9, flat=False):
    """Blade along +Z from z=start. Rounded spine thinning to a razor edge, a smooth
    fuller groove whose depth eases in and out along the length. mats: [body, edge, fuller]."""
    bm = bmesh.new()
    xs = [-a for a in reversed(A_SAMPLES[1:])] + A_SAMPLES
    def zsec(a, t):
        z = thick * (1.0 - abs(a) ** 1.7)
        ft = smoothstep(fuller[0], fuller[0] + 0.05, t) * (1.0 - smoothstep(fuller[1] - 0.08, fuller[1], t))
        if ft > 0:
            z -= thick * fuller_depth * ft * math.exp(-((a / fuller_w) ** 2) * 2.2)
        return max(z, thick * 0.04 * (1.0 - abs(a)))
    grid = []
    for i in range(rows + 1):
        t = i / rows
        w = max(half_w(t), 0.002)
        z = start + t * length
        xo = curve(t)
        grid.append([[bm.verts.new((xo + x * w, side * zsec(x, t), z)) for x in xs] for side in (1, -1)])
    for i in range(rows):
        t = (i + 0.5) / rows
        in_f = fuller[0] + 0.03 < t < fuller[1] - 0.03
        for s in range(2):
            for j in range(len(xs) - 1):
                v = [grid[i][s][j], grid[i][s][j + 1], grid[i + 1][s][j + 1], grid[i + 1][s][j]]
                if s == 1:
                    v.reverse()
                f = bm.faces.new(v)
                a = max(abs(xs[j]), abs(xs[j + 1]))
                f.material_index = 1 if a > edge_from else (2 if (in_f and a <= fuller_w * 1.25 and len(mats) > 2) else 0)
                f.smooth = not flat
    base = grid[0][0] + list(reversed(grid[0][1]))
    bm.faces.new(list(reversed(base)))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = mesh_obj(name, bm, mats)
    return o, zsec

def runes(prefix, zsec, curve, half_w, length, start, fuller, m, seed=1, step=0.42, size=0.17):
    """Engraved glowing glyphs set into the fuller on both faces."""
    rnd = random.Random(seed)
    objs = []
    z = start + length * (fuller[0] + 0.07)
    end = start + length * (fuller[1] - 0.1)
    bm = bmesh.new()
    while z < end:
        t = (z - start) / length
        x0 = curve(t)
        for side in (1, -1):
            y = side * (zsec(0.0, t) + 0.006)
            strokes = rnd.choice([[(0, -1, 0, 1), (-0.6, 0.2, 0.6, 0.6)], [(0, -1, 0, 1), (0, 0.2, 0.6, 0.9), (0, -0.3, -0.6, -0.8)],
                                  [(-0.5, -1, 0.5, 1), (0.5, -1, -0.5, 1)], [(0, -1, 0, 1), (-0.5, 0.0, 0.5, 0.0)], [(-0.4, -1, 0.4, -0.2), (0.4, -0.2, -0.4, 0.6), (-0.4, 0.6, 0.4, 1)]])
            for (ax, az, bx, bz) in strokes:
                p0 = Vector((x0 + ax * size * 0.45, y, z + az * size * 0.5))
                p1 = Vector((x0 + bx * size * 0.45, y, z + bz * size * 0.5))
                d = (p1 - p0)
                n = Vector((-d.z, 0, d.x)).normalized() * 0.018
                vs = [bm.verts.new(p0 - n), bm.verts.new(p0 + n), bm.verts.new(p1 + n), bm.verts.new(p1 - n)]
                f = bm.faces.new(vs if side > 0 else list(reversed(vs)))
        z += step
    objs.append(mesh_obj(prefix + "_runes", bm, [m]))
    return objs

def tube(name, pts, radius, m, res=14):
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = radius
    cu.bevel_resolution = 5
    cu.resolution_u = res
    cu.use_fill_caps = True
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(pts) - 1)
    for bp, p in zip(sp.bezier_points, pts):
        bp.co = Vector(p[:3])
        bp.handle_left_type = bp.handle_right_type = "AUTO"
        bp.radius = p[3] if len(p) > 3 else 1.0
    o = link(bpy.data.objects.new(name, cu))
    o.data.materials.append(m)
    return o

def star_gem(name, r, inner, depth, m, pos, rot=(math.pi / 2, 0, 0), points=5, flat=True):
    bm = bmesh.new()
    top = bm.verts.new((0, 0, depth))
    bot = bm.verts.new((0, 0, -depth))
    ring = []
    for i in range(points * 2):
        a = math.pi / 2 + i * math.pi / points
        rr = r if i % 2 == 0 else inner
        ring.append(bm.verts.new((math.cos(a) * rr, math.sin(a) * rr, 0)))
    n = len(ring)
    for i in range(n):
        bm.faces.new((ring[i], ring[(i + 1) % n], top))
        bm.faces.new((ring[(i + 1) % n], ring[i], bot))
    o = mesh_obj(name, bm, [m])
    o.location = pos
    o.rotation_euler = rot
    return o

def cut_gem(name, r, m, pos, rot=(math.pi / 2, 0, 0), sides=8, crown=0.35, pavilion=0.7):
    """Brilliant-style cut: table, crown facets, girdle, pointed pavilion."""
    bm = bmesh.new()
    girdle = [bm.verts.new((math.cos(i * 2 * math.pi / sides) * r, math.sin(i * 2 * math.pi / sides) * r, 0)) for i in range(sides)]
    table = [bm.verts.new((math.cos((i + 0.5) * 2 * math.pi / sides) * r * 0.55, math.sin((i + 0.5) * 2 * math.pi / sides) * r * 0.55, r * crown)) for i in range(sides)]
    culet = bm.verts.new((0, 0, -r * pavilion))
    bm.faces.new(table)
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((girdle[i], girdle[j], table[i]))
        bm.faces.new((table[i], girdle[j], table[j]))
        bm.faces.new((girdle[j], girdle[i], culet))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = mesh_obj(name, bm, [m])
    o.location = pos
    o.rotation_euler = rot
    return o

def setting(prefix, r, pos, m, rot=(math.pi / 2, 0, 0), prongs=6):
    """Gold bezel ring with prongs around a gem."""
    out = [prim("torus", prefix + "_bezel", m, pos, rot=rot, major_radius=r * 1.08, minor_radius=r * 0.13)]
    return out

def prim(kind, name, m, loc, scale=(1, 1, 1), rot=(0, 0, 0), bevel=0.0, **kw):
    getattr(bpy.ops.mesh, "primitive_%s_add" % kind)(location=loc, rotation=rot, **kw)
    o = bpy.context.active_object
    o.name = name
    o.scale = scale
    o.data.materials.append(m)
    if bevel:
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        b = o.modifiers.new("bevel", "BEVEL")
        b.width = bevel
        b.segments = 3
        b.limit_method = "ANGLE"
    return o

def grip(prefix, length, r, leather, wrap_m, ferrule_m, z0=-1.1, turns=8):
    g = prim("cylinder", prefix + "_grip", leather, (0, 0, z0 + length / 2), vertices=24, radius=r, depth=length)
    for side in (1, -1):
        pts = []
        for i in range(turns * 6 + 1):
            a = side * i * math.pi / 3
            pts.append((math.cos(a) * r * 1.02, math.sin(a) * r * 1.02, z0 + 0.06 + i / (turns * 6) * (length - 0.12)))
        w = tube(prefix + "_wrap%d" % side, pts, r * 0.16, wrap_m, res=4)
    objs = [g, w, bpy.data.objects[prefix + "_wrap1"]]
    for z in (z0, z0 + length):
        objs.append(prim("torus", prefix + "_ferrule%.1f" % z, ferrule_m, (0, 0, z), major_radius=r * 1.12, minor_radius=r * 0.28))
    return objs

def finish(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.join()
    o = bpy.context.active_object
    o.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.shade_auto_smooth(angle=math.radians(32))
    return o

# ------------------------------------------------------------------ palette
steel = mat("steel", (0.88, 0.9, 0.94), 1.0, 0.13, coat=0.4)
gold = mat("gold", (1.0, 0.74, 0.32), 1.0, 0.2)
dark_gold = mat("dark_gold", (0.75, 0.48, 0.18), 1.0, 0.3)
leather = mat("leather", (0.2, 0.09, 0.05), 0.0, 0.65)
wrapc = mat("wrap", (0.45, 0.24, 0.1), 0.0, 0.55, coat=0.3)

swords = []

# ============================================ A: DAWNBREAKER
edgeA = mat("dawn_edge", (1.0, 0.88, 0.6), 1.0, 0.08, emit=(1.0, 0.75, 0.35), strength=3.0)
fullA = mat("dawn_fuller", (0.95, 0.66, 0.24), 1.0, 0.18)
runeA = mat("dawn_rune", (1, 0.8, 0.4), 0.0, 0.3, emit=(1.0, 0.72, 0.3), strength=12.0)
ruby = mat("ruby", (0.8, 0.02, 0.06), 0.0, 0.02, emit=(1.0, 0.08, 0.15), strength=1.2, coat=1.0, trans=0.6, ior=1.77)
def wA(t):
    w = 0.54 * (1.0 - 0.18 * t) + 0.06 * math.exp(-t * 25)
    return w * math.sqrt(max(0.0, (1.0 - t) / 0.13)) if t > 0.87 else w
fA = (0.04, 0.72)
bladeA, zA = blade("A_blade", 7.0, wA, 0.17, [steel, edgeA, fullA], start=0.62, fuller=fA, fuller_w=0.22)
objs = [bladeA] + runes("A", zA, lambda t: 0.0, wA, 7.0, 0.62, fA, runeA, seed=3)
objs.append(prim("cube", "A_block", gold, (0, 0, 0.5), scale=(0.66, 0.26, 0.16), bevel=0.05))
objs.append(prim("cylinder", "A_sun", dark_gold, (0, 0, 0.52), rot=(math.pi / 2, 0, 0), vertices=24, radius=0.42, depth=0.42, bevel=0.03))
for k in range(12):
    a = k * math.pi / 6
    objs.append(prim("cone", "A_ray%d" % k, gold, (math.cos(a) * 0.5, 0, 0.52 + math.sin(a) * 0.5), scale=(0.08, 0.12, 0.16),
                     rot=(0, math.pi / 2 - a, 0), vertices=4))
for side in (1, -1):
    for i, (ln, up, rad) in enumerate([(1.75, 0.55, 0.15), (1.45, 0.3, 0.12), (1.15, 0.08, 0.09)]):
        objs.append(tube("A_feather%d%d" % (side, i), [(side * 0.35, 0, 0.5 - i * 0.1, 1.5), (side * ln * 0.55, 0, 0.45 - i * 0.12, 1.2),
                                                         (side * ln * 0.85, 0, 0.55 + up * 0.5 - i * 0.08, 0.8), (side * ln, 0, 0.6 + up, 0.2)],
                         rad, gold if i == 0 else dark_gold))
for s in (1, -1):
    objs.append(cut_gem("A_ruby%d" % s, 0.24, ruby, (0, s * 0.22, 0.52), rot=(s * math.pi / 2 * -1, 0, 0)))
    objs.append(prim("torus", "A_bezel%d" % s, gold, (0, s * 0.215, 0.52), rot=(math.pi / 2, 0, 0), major_radius=0.27, minor_radius=0.035))
objs += grip("A", 1.25, 0.11, leather, wrapc, gold, z0=-0.95)
objs.append(prim("uv_sphere", "A_pommel", gold, (0, 0, -1.12), scale=(0.25, 0.25, 0.22), segments=24, ring_count=12))
for s in (1, -1):
    objs.append(cut_gem("A_pgem%d" % s, 0.12, ruby, (0, s * 0.2, -1.12), rot=(s * -math.pi / 2, 0, 0)))
objs.append(prim("cone", "A_spike", gold, (0, 0, -1.47), scale=(0.1, 0.1, 0.18), rot=(math.pi, 0, 0), vertices=8))
swords.append(("dawnbreaker", "DAWNBREAKER", "Paladin greatsword of the morning sun", finish(objs, "titan_dawnbreaker")))

# ============================================ B: STARFORGED
edgeB = mat("star_edge", (0.8, 0.96, 1.0), 1.0, 0.06, emit=(0.35, 0.85, 1.0), strength=4.0)
fullB = mat("star_fuller", (0.06, 0.16, 0.55), 0.5, 0.12, coat=1.0)
runeB = mat("star_rune", (0.5, 0.9, 1), 0.0, 0.3, emit=(0.35, 0.85, 1.0), strength=14.0)
violet = mat("violet", (0.3, 0.16, 0.75), 0.6, 0.22, coat=0.8)
starm = mat("star_gold", (1.0, 0.8, 0.3), 1.0, 0.12, emit=(1.0, 0.7, 0.2), strength=1.5)
def wB(t):
    w = 0.5 + 0.3 * math.sin(min(t / 0.86, 1.0) * math.pi * 0.92)
    return w * math.sqrt(max(0.0, (1.0 - t) / 0.15)) if t > 0.85 else w
cB = lambda t: 0.5 * t * t
fB = (0.06, 0.74)
bladeB, zB = blade("B_blade", 7.0, wB, 0.18, [steel, edgeB, fullB], curve=cB, start=0.66, fuller=fB, fuller_w=0.3)
objs = [bladeB] + runes("B", zB, cB, wB, 7.0, 0.66, fB, runeB, seed=8)
for s in (1, -1):
    objs.append(tube("B_horn%d" % s, [(0, 0, 0.58, 1.8), (s * 0.75, 0, 0.5, 1.45), (s * 1.2, 0, 0.85, 0.95), (s * 1.1, 0, 1.5, 0.2)], 0.15, violet))
    objs.append(tube("B_trim%d" % s, [(s * 0.2, 0, 0.42, 1.0), (s * 0.78, 0, 0.36, 0.9), (s * 1.32, 0, 0.75, 0.6), (s * 1.28, 0, 1.35, 0.15)], 0.045, gold))
objs.append(prim("torus", "B_ring", gold, (0, 0, 0.58), rot=(math.pi / 2, 0, 0), major_radius=0.5, minor_radius=0.09))
objs.append(prim("cylinder", "B_disc", violet, (0, 0, 0.58), rot=(math.pi / 2, 0, 0), vertices=32, radius=0.44, depth=0.2, bevel=0.04))
for s in (1, -1):
    objs.append(star_gem("B_star%d" % s, 0.36, 0.16, 0.12, starm, (0, s * 0.11, 0.58)))
objs += grip("B", 1.2, 0.11, mat("navy", (0.06, 0.06, 0.22), 0.0, 0.6), mat("navy_wrap", (0.22, 0.24, 0.6), 0.3, 0.45), gold, z0=-0.85)
objs.append(prim("torus", "B_pring", gold, (0, 0, -1.1), rot=(math.pi / 2, 0, 0), major_radius=0.22, minor_radius=0.06))
for s in (1, -1):
    objs.append(star_gem("B_pstar%d" % s, 0.17, 0.08, 0.06, starm, (0, s * 0.03, -1.1)))
swords.append(("starforged", "STARFORGED", "Cleaver of a fallen star", finish(objs, "titan_starforged")))

# ============================================ C: FROSTFANG
ice = mat("ice", (0.62, 0.9, 1.0), 0.0, 0.03, emit=(0.25, 0.6, 1.0), strength=0.6, coat=1.0, trans=0.75, ior=1.31)
ice_edge = mat("ice_edge", (0.85, 0.97, 1.0), 0.0, 0.02, emit=(0.55, 0.88, 1.0), strength=3.0)
ice_core = mat("ice_core", (0.3, 0.7, 1.0), 0.0, 0.05, emit=(0.3, 0.7, 1.0), strength=4.0)
silver = mat("silver", (0.92, 0.94, 0.98), 1.0, 0.1)
def wC(t):
    w = 0.42 + 0.14 * math.sin(t * math.pi)
    return w * max(0.0, (1.0 - t) / 0.32) if t > 0.68 else w
bladeC, zC = blade("C_blade", 7.4, wC, 0.24, [ice, ice_edge, ice_core], start=0.62, rows=14, fuller=(0.05, 0.6), fuller_w=0.16,
                   fuller_depth=0.25, edge_from=0.8, flat=True)
objs = [bladeC]
def shard(name, length, r, m, pos, rot, sides=6):
    bm = bmesh.new()
    rnd = random.Random(len(name))
    ring = [bm.verts.new((math.cos(i * 2 * math.pi / sides) * r * rnd.uniform(0.75, 1.1), math.sin(i * 2 * math.pi / sides) * r * 0.5, 0)) for i in range(sides)]
    tip = bm.verts.new((0, 0, length))
    bot = bm.verts.new((0, 0, -r))
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((ring[i], ring[j], tip))
        bm.faces.new((ring[j], ring[i], bot))
    o = mesh_obj(name, bm, [m])
    o.location = pos
    o.rotation_euler = rot
    return o
for i, (z, s, ln) in enumerate([(1.5, -1, 1.0), (2.3, 1, 1.5), (3.4, -1, 1.35), (4.5, 1, 1.15), (5.4, -1, 0.85)]):
    objs.append(shard("C_shard%d" % i, ln, 0.2, ice, (s * 0.42, 0, z), (0, s * math.radians(34), 0)))
for s in (1, -1):
    objs.append(tube("C_guard%d" % s, [(0, 0, 0.52, 1.7), (s * 0.6, 0, 0.46, 1.3), (s * 1.15, 0, 0.3, 1.0), (s * 1.45, 0, 0.55, 0.7), (s * 1.3, 0, 0.82, 0.45), (s * 1.08, 0, 0.7, 0.3)], 0.1, silver))
    objs.append(shard("C_drop%d" % s, 0.55, 0.13, ice_edge, (s * 1.1, 0, 0.12), (0, math.pi + s * 0.3, 0)))
objs.append(cut_gem("C_core", 0.3, ice_core, (0, 0, 0.52), rot=(math.pi / 2, 0, 0), sides=10))
objs.append(prim("torus", "C_bezel", silver, (0, 0, 0.52), rot=(math.pi / 2, 0, 0), major_radius=0.34, minor_radius=0.05))
objs += grip("C", 1.25, 0.1, mat("slate", (0.14, 0.17, 0.26), 0.3, 0.45), silver, silver, z0=-0.95)
objs.append(shard("C_pommel", 0.45, 0.16, ice, (0, 0, -1.0), (math.pi, 0, 0)))
swords.append(("frostfang", "FROSTFANG", "Blade grown from living ice", finish(objs, "titan_frostfang")))

# ============================================ D: EMBERHEART
obs = mat("obsidian", (0.025, 0.02, 0.025), 0.3, 0.12, coat=1.0)
lava = mat("lava", (1.0, 0.32, 0.04), 0.0, 0.5, emit=(1.0, 0.36, 0.05), strength=9.0)
runeD = mat("ember_rune", (1, 0.5, 0.1), 0.0, 0.4, emit=(1.0, 0.45, 0.08), strength=14.0)
iron = mat("iron", (0.2, 0.15, 0.13), 1.0, 0.38)
def wD(t):
    w = 0.6 + 0.1 * t - 0.25 * smoothstep(0.55, 0.62, t) * (1 - smoothstep(0.62, 0.7, t))
    return w * max(0.0, (1.0 - t) / 0.18) ** 0.8 if t > 0.82 else w
cD = lambda t: -0.15 * smoothstep(0.7, 1.0, t)
fD = (0.08, 0.5)
bladeD, zDs = blade("D_blade", 6.9, wD, 0.2, [obs, lava, obs], curve=cD, start=0.66, fuller=fD, fuller_w=0.12, edge_from=0.87)
objs = [bladeD] + runes("D", zDs, cD, wD, 6.9, 0.66, fD, runeD, seed=12, step=0.38)
rnd = random.Random(5)
for i in range(7):
    z = 0.66 + 6.9 * rnd.uniform(0.52, 0.8)
    x = rnd.uniform(-0.35, 0.35)
    for side in (1, -1):
        t = (z - 0.66) / 6.9
        pts = [(x, side * zDs(x / max(wD(t), 0.1), t), z)]
        for k in range(3):
            x += rnd.uniform(-0.15, 0.15)
            z += rnd.uniform(0.15, 0.3)
            t = (z - 0.66) / 6.9
            pts.append((x, side * (zDs(max(-0.95, min(0.95, x / max(wD(t), 0.1))), min(t, 0.99))), z))
        objs.append(tube("D_crack%d%d" % (i, side), [(*p, 1.0 - k * 0.25) for k, p in enumerate(pts)], 0.028, lava, res=6))
for s in (1, -1):
    objs.append(tube("D_horn%d" % s, [(0, 0, 0.52, 1.9), (s * 0.7, 0, 0.42, 1.5), (s * 1.25, 0, 0.78, 0.95), (s * 1.5, 0, 1.6, 0.15)], 0.16, iron))
    objs.append(tube("D_spur%d" % s, [(s * 0.55, 0, 0.36, 1.0), (s * 0.85, 0, 0.1, 0.6), (s * 0.95, 0, -0.18, 0.1)], 0.07, iron))
objs.append(prim("cube", "D_block", iron, (0, 0, 0.5), scale=(0.72, 0.28, 0.2), bevel=0.05))
for s in (1, -1):
    objs.append(cut_gem("D_core%d" % s, 0.24, lava, (0, s * 0.27, 0.5), rot=(s * -math.pi / 2, 0, 0), sides=6))
    objs.append(prim("torus", "D_bezel%d" % s, dark_gold, (0, s * 0.27, 0.5), rot=(math.pi / 2, 0, 0), major_radius=0.27, minor_radius=0.04))
objs += grip("D", 1.2, 0.12, mat("ash", (0.07, 0.05, 0.04), 0.0, 0.8), iron, dark_gold, z0=-0.9)
objs.append(prim("cone", "D_pommel", iron, (0, 0, -1.1), scale=(0.26, 0.26, 0.32), rot=(math.pi, 0, 0), vertices=6, bevel=0.02))
objs.append(cut_gem("D_pgem", 0.12, lava, (0, -0.16, -1.02), sides=6))
swords.append(("emberheart", "EMBERHEART", "Forged in a dying volcano", finish(objs, "titan_emberheart")))

# ------------------------------------------------------------------ export each
for sid, _, _, o in swords:
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.ops.export_scene.gltf(filepath="%s/titan_%s.glb" % (OUT_DIR, sid), use_selection=True, export_apply=True, export_yup=True)

# ------------------------------------------------------------------ studio
w = bpy.data.worlds.new("w")
scene.world = w
w.use_nodes = True
nt = w.node_tree
bg = nt.nodes["Background"]
bg.inputs["Color"].default_value = (0.3, 0.27, 0.38, 1)
bg.inputs["Strength"].default_value = 0.5
dark = nt.nodes.new("ShaderNodeBackground")
dark.inputs["Color"].default_value = (0.012, 0.008, 0.025, 1)
lp = nt.nodes.new("ShaderNodeLightPath")
mix = nt.nodes.new("ShaderNodeMixShader")
nt.links.new(lp.outputs["Is Camera Ray"], mix.inputs[0])
nt.links.new(bg.outputs[0], mix.inputs[1])
nt.links.new(dark.outputs[0], mix.inputs[2])
nt.links.new(mix.outputs[0], nt.nodes["World Output"].inputs[0])

def light(kind, loc, energy, color, size=4.0, rot=(0, 0, 0)):
    d = bpy.data.lights.new("l", kind)
    d.energy = energy
    d.color = color
    if kind == "AREA":
        d.size = size
    o = link(bpy.data.objects.new("l", d))
    o.location = loc
    o.rotation_euler = rot
    return o

def softbox(loc, rot, size, strength, color):
    bpy.ops.mesh.primitive_plane_add(size=size, location=loc, rotation=rot)
    p = bpy.context.active_object
    m = mat("softbox", (0, 0, 0), emit=color, strength=strength)
    p.data.materials.append(m)
    p.visible_camera = False
    return p

light("AREA", (2, -10, 6), 1800, (1, 0.96, 0.9), 6, (math.radians(55), 0, math.radians(10)))
light("AREA", (-8, 4, 5), 1400, (0.45, 0.55, 1.0), 3, (math.radians(70), 0, math.radians(-115)))
light("AREA", (8, 4, 7), 1400, (1.0, 0.55, 0.3), 3, (math.radians(65), 0, math.radians(115)))
softbox((0, -6, 9), (math.radians(35), 0, 0), 10, 3.0, (1, 1, 1))
softbox((-7, -3, 1), (0, math.radians(-70), 0), 8, 1.5, (0.6, 0.7, 1.0))

cam_d = bpy.data.cameras.new("cam")
cam_d.lens = 70
cam_d.dof.use_dof = True
cam_d.dof.aperture_fstop = 4.0
cam = link(bpy.data.objects.new("cam", cam_d))
scene.camera = cam

scene.render.engine = "CYCLES"
scene.cycles.samples = 96
scene.cycles.use_denoising = True
try:
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "METAL"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = True
    scene.cycles.device = "GPU"
except Exception as e:
    print("gpu off:", e)
scene.render.resolution_x = 900
scene.render.resolution_y = 1100
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Punchy"
tree = bpy.data.node_groups.new("comp", "CompositorNodeTree")
scene.compositing_node_group = tree
rl = tree.nodes.new("CompositorNodeRLayers")
gl = tree.nodes.new("CompositorNodeGlare")
out = tree.nodes.new("NodeGroupOutput")
tree.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
try:
    gl.inputs["Type"].default_value = "Bloom"
    gl.inputs["Threshold"].default_value = 1.0
    gl.inputs["Strength"].default_value = 0.55
    gl.inputs["Size"].default_value = 0.6
except Exception as e:
    print("glare:", e)
tree.links.new(rl.outputs["Image"], gl.inputs["Image"])
tree.links.new(gl.outputs["Image"], out.inputs[0])

labels = []
for sid, title, sub, o in swords:
    o.hide_render = True
for idx, (sid, title, sub, o) in enumerate(swords):
    for _, _, _, other in swords:
        other.hide_render = other is not o
    o.location = (0, 0, -3.2)
    o.rotation_euler = (math.radians(4), math.radians(-12), math.radians(-32))
    for l in labels:
        bpy.data.objects.remove(l)
    labels = []
    for text, size, z, strength in ((title, 0.62, -5.15, 2.2), (sub, 0.3, -5.75, 0.9)):
        bpy.ops.object.text_add(location=(0, -1.5, z), rotation=(math.pi / 2, 0, 0))
        t = bpy.context.active_object
        t.data.body = text
        t.data.align_x = "CENTER"
        t.data.size = size
        t.data.extrude = 0.01
        t.data.materials.append(mat("label", (1, 0.9, 0.65), 0, 0.5, emit=(1, 0.86, 0.6), strength=strength))
        labels.append(t)
    cam.location = (0, -23, 0.0)
    cam.rotation_euler = (math.radians(90), 0, 0)
    cam_d.dof.focus_distance = 23
    scene.render.filepath = "%s/sword_%s.png" % (RENDER_DIR, sid)
    bpy.ops.render.render(write_still=True)
    print("RENDERED", sid)
print("DONE")
