"""Premium treasure for Realm of Shadows, modelled procedurally in Blender.

Run:  Blender -b -P tools/blender_treasure.py -- <glb_out_dir> <render_png>
Exports (sizes match the KayKit pieces they replace, so the game code needs no rescaling):
  coin_premium.glb          flat gold coin, 0.36 across: raised rim, reeded edge, embossed star
  gem_premium.glb           brilliant-cut jewel, ~0.32 across (tinted per pickup in game)
  chest_premium.glb         oak chest, gold bands, corner caps, rivets, lock with a ruby
  chest_premium_gold.glb    royal chest: deep violet, all-gold fittings, studded with jewels
Each chest has a separate lid node (name contains "lid") with its origin on the back hinge,
so the game opens it by rotating about X, as with the KayKit chests.
"""
import bpy, bmesh, math, sys
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = argv[0] if argv else "/tmp"
RENDER = argv[1] if len(argv) > 1 else "/tmp/treasure.png"

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

def mat(name, base, metal=0.0, rough=0.4, emit=None, strength=0.0, coat=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*base, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if coat:
        b.inputs["Coat Weight"].default_value = coat
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = strength
    return m

GOLD = mat("Gold", (1.0, 0.72, 0.26), 1.0, 0.25, emit=(1.0, 0.68, 0.22), strength=0.22)
GOLD_DARK = mat("GoldDeep", (0.85, 0.52, 0.16), 1.0, 0.35, emit=(0.9, 0.5, 0.12), strength=0.15)
OAK = mat("Oak", (0.42, 0.22, 0.09), 0.0, 0.65)
OAK_DARK = mat("OakDark", (0.22, 0.11, 0.05), 0.0, 0.8)
ROYAL = mat("Royal", (0.2, 0.09, 0.42), 0.0, 0.45, coat=0.4)
IRON = mat("Keyhole", (0.03, 0.02, 0.02), 0.2, 0.6)
RUBY = mat("Ruby", (0.85, 0.03, 0.12), 0.2, 0.05, emit=(0.9, 0.05, 0.15), strength=0.6, coat=1.0)
SAPPHIRE = mat("Sapphire", (0.05, 0.25, 0.95), 0.2, 0.05, emit=(0.1, 0.3, 1.0), strength=0.6, coat=1.0)
EMERALD = mat("Emerald", (0.03, 0.75, 0.3), 0.2, 0.05, emit=(0.05, 0.8, 0.3), strength=0.6, coat=1.0)
GEM_WHITE = mat("GemBase", (0.95, 0.95, 1.0), 0.1, 0.04, emit=(0.6, 0.6, 0.7), strength=0.3, coat=1.0)

def active(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    return o

def setmat(o, m):
    o.data.materials.clear()
    o.data.materials.append(m)
    return o

def bevel(o, w, seg=3):
    md = o.modifiers.new("bev", "BEVEL")
    md.width = w
    md.segments = seg
    md.limit_method = "ANGLE"
    return o

def box(size, loc, m, bev=0.0, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.object
    o.scale = size
    bpy.ops.object.transform_apply(scale=True)
    if bev:
        bevel(o, bev)
    return setmat(o, m)

def sphere(r, loc, m, seg=16):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=loc, segments=seg, ring_count=seg // 2)
    o = bpy.context.object
    bpy.ops.object.shade_smooth()
    return setmat(o, m)

def join(objs, name):
    for o in objs:
        active(o)
        for md in list(o.modifiers):
            bpy.ops.object.modifier_apply(modifier=md.name)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.object
    o.name = name
    o.data.name = name
    return o

def star_prism(r_out, r_in, h, z, m, points=5):
    bm = bmesh.new()
    top, bot = [], []
    for i in range(points * 2):
        a = math.pi / 2 + i * math.pi / points
        r = r_out if i % 2 == 0 else r_in
        top.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, z + h)))
        bot.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)))
    # a slight dome: the centre stands proud of the points
    c = bm.verts.new((0, 0, z + h * 1.9))
    n = len(top)
    for i in range(n):
        bm.faces.new((top[i], top[(i + 1) % n], c))
        bm.faces.new((bot[i], bot[(i + 1) % n], top[(i + 1) % n], top[i]))
    bm.faces.new(list(reversed(bot)))
    me = bpy.data.meshes.new("star")
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("star", me)
    scene.collection.objects.link(o)
    return setmat(o, m)

def export(objs, path):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True)

# ------------------------------------------------------------------ coin
def build_coin(at):
    parts = []
    bpy.ops.mesh.primitive_cylinder_add(vertices=72, radius=0.18, depth=0.1, location=(0, 0, 0))
    disc = setmat(bpy.context.object, GOLD)
    bevel(disc, 0.012, 3)
    parts.append(disc)
    for s in (1, -1):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.162, minor_radius=0.016, major_segments=72, minor_segments=10,
                                         location=(0, 0, s * 0.05))
        t = setmat(bpy.context.object, GOLD)
        bpy.ops.object.shade_smooth()
        parts.append(t)
        st = star_prism(0.095, 0.042, 0.012, s * 0.05 if s > 0 else -0.05, GOLD, 5)
        if s < 0:
            st.rotation_euler = (math.pi, 0, 0)
        parts.append(st)
        for k in range(16):
            a = k * math.tau / 16
            parts.append(sphere(0.0085, (math.cos(a) * 0.128, math.sin(a) * 0.128, s * 0.052), GOLD_DARK, 8))
    # reeded edge
    for k in range(90):
        a = k * math.tau / 90
        parts.append(box((0.006, 0.012, 0.07), (math.cos(a) * 0.181, math.sin(a) * 0.181, 0), GOLD_DARK, rot=(0, 0, a)))
    coin = join(parts, "coin_premium")
    coin.location = at
    return coin

# ------------------------------------------------------------------ gem
def build_gem(at, m):
    bm = bmesh.new()
    n = 16
    table = [bm.verts.new((math.cos(i * math.tau / 8 + math.pi / 8) * 0.085, math.sin(i * math.tau / 8 + math.pi / 8) * 0.085, 0.075)) for i in range(8)]
    crown = [bm.verts.new((math.cos(i * math.tau / n) * 0.135, math.sin(i * math.tau / n) * 0.135, 0.035)) for i in range(n)]
    girdle_t = [bm.verts.new((math.cos(i * math.tau / n) * 0.16, math.sin(i * math.tau / n) * 0.16, 0.0)) for i in range(n)]
    girdle_b = [bm.verts.new((math.cos(i * math.tau / n) * 0.16, math.sin(i * math.tau / n) * 0.16, -0.012)) for i in range(n)]
    culet = bm.verts.new((0, 0, -0.2))
    bm.faces.new(table)
    for i in range(n):
        tv = table[(i // 2) % 8]
        tn = table[((i + 1) // 2) % 8]
        if tv == tn:
            bm.faces.new((crown[i], crown[(i + 1) % n], tv))
        else:
            bm.faces.new((crown[i], crown[(i + 1) % n], tn, tv))
        bm.faces.new((girdle_t[i], girdle_t[(i + 1) % n], crown[(i + 1) % n], crown[i]))
        bm.faces.new((girdle_b[i], girdle_b[(i + 1) % n], girdle_t[(i + 1) % n], girdle_t[i]))
        bm.faces.new((girdle_b[(i + 1) % n], girdle_b[i], culet))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("gem_premium")
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("gem_premium", me)
    scene.collection.objects.link(o)
    setmat(o, m)
    o.location = at
    return o

# ------------------------------------------------------------------ chest
def half_cyl(radius, length, center, m, seg=40, scale_z=1.0):
    """Upper half of a cylinder lying along X, centred at `center`."""
    bm = bmesh.new()
    rings = []
    for x in (-length / 2, length / 2):
        ring = []
        for i in range(seg + 1):
            a = math.pi * i / seg
            ring.append(bm.verts.new((x, math.cos(a) * radius, math.sin(a) * radius * scale_z)))
        rings.append(ring)
    for i in range(seg):
        bm.faces.new((rings[0][i], rings[0][i + 1], rings[1][i + 1], rings[1][i]))
    bm.faces.new(rings[0])
    bm.faces.new(list(reversed(rings[1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("hc")
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("hc", me)
    scene.collection.objects.link(o)
    o.location = center
    for p in o.data.polygons:
        p.use_smooth = True
    return setmat(o, m)

def build_chest(name, at, royal=False):
    W, D, H = 1.6, 1.2, 0.6         # width (X), depth (Y), body height (Z)
    body_m = ROYAL if royal else OAK
    band_m = GOLD
    jewel = [RUBY, SAPPHIRE, EMERALD]
    body = []
    body.append(box((W - 0.04, D - 0.04, H), (0, 0, H / 2), body_m, 0.025))
    if not royal:
        # planks on the front and back, with dark gaps between
        for side in (-1, 1):
            for k in range(4):
                z = 0.08 + k * 0.145
                body.append(box((W - 0.12, 0.02, 0.12), (0, side * (D / 2 - 0.01), z), OAK, 0.008))
            for k in range(3):
                body.append(box((W - 0.14, 0.015, 0.02), (0, side * (D / 2 - 0.02), 0.08 + k * 0.145 + 0.0725), OAK_DARK))
    # base trim and top rim, gold all round
    for z, hgt in ((0.035, 0.07), (H - 0.025, 0.05)):
        body.append(box((W + 0.02, D + 0.02, hgt), (0, 0, z), band_m, 0.01))
    # two vertical bands over front, back and sides
    for x in (-W * 0.3, W * 0.3):
        for side in (-1, 1):
            body.append(box((0.13, 0.03, H), (x, side * (D / 2 + 0.005), H / 2), band_m, 0.008))
            for k in range(3):
                body.append(sphere(0.018, (x, side * (D / 2 + 0.025), 0.12 + k * 0.17), GOLD_DARK, 10))
    # corner caps
    for sx in (-1, 1):
        for sy in (-1, 1):
            body.append(box((0.12, 0.12, H + 0.01), (sx * (W / 2 - 0.04), sy * (D / 2 - 0.04), H / 2), band_m, 0.015))
    # lock plate on the front with a keyhole and a ruby
    body.append(box((0.26, 0.04, 0.3), (0, -D / 2 - 0.02, H - 0.13), band_m, 0.02))
    body.append(box((0.03, 0.02, 0.07), (0, -D / 2 - 0.045, H - 0.18), IRON))
    body.append(sphere(0.026, (0, -D / 2 - 0.05, H - 0.1), RUBY, 16))
    if royal:
        for x in (-W * 0.3, W * 0.3):
            body.append(sphere(0.032, (x, -D / 2 - 0.035, H * 0.5), jewel[1 if x < 0 else 2], 16))
    chest = join(body, name)

    # lid: curved top, hinge on the back top edge
    lid = []
    lid.append(half_cyl(D / 2 - 0.02, W - 0.04, (0, 0, H), body_m, 40, 0.6))
    for x in (-W * 0.3, W * 0.3, -W / 2 + 0.05, W / 2 - 0.05):
        lid.append(half_cyl(D / 2 + 0.005, 0.13 if abs(x) < W * 0.4 else 0.1, (x, 0, H - 0.005), band_m, 40, 0.62))
    lid.append(box((W + 0.02, D + 0.02, 0.05), (0, 0, H + 0.02), band_m, 0.01))
    # rivets along the lid bands
    for x in (-W * 0.3, W * 0.3):
        for i in range(1, 6):
            a = math.pi * i / 6
            lid.append(sphere(0.018, (x, math.cos(a) * (D / 2 + 0.02), H + math.sin(a) * (D / 2 + 0.02) * 0.62), GOLD_DARK, 10))
    # lock tab hanging from the lid front
    lid.append(box((0.16, 0.035, 0.12), (0, -D / 2 - 0.02, H + 0.04), band_m, 0.015))
    if royal:
        for i, x in enumerate((-W * 0.3, 0.0, W * 0.3)):
            lid.append(sphere(0.04, (x, 0, H + (D / 2) * 0.62 + 0.03), jewel[i], 16))
    lid_o = join(lid, name + "_lid")
    # origin on the hinge: back top edge (Blender +Y = game back)
    hinge = Vector((0, D / 2, H))
    bpy.context.scene.cursor.location = hinge
    active(lid_o)
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    bpy.context.scene.cursor.location = (0, 0, 0)
    for o in (chest, lid_o):
        o.location += Vector(at)
    return chest, lid_o

coin = build_coin((0, 0, 0))
export([coin], OUT + "/coin_premium.glb")
gem = build_gem((0, 0, 0), GEM_WHITE)
export([gem], OUT + "/gem_premium.glb")
c1 = build_chest("chest_premium", (0, 0, 0))
export(list(c1), OUT + "/chest_premium.glb")
c2 = build_chest("chest_premium_gold", (0, 0, 0), True)
export(list(c2), OUT + "/chest_premium_gold.glb")

# ------------------------------------------------------------------ showcase render
c1[0].location = (-1.0, 0, 0); c1[1].location += Vector((-1.0, 0, 0))
c2[0].location = (1.0, 0.25, 0); c2[1].location += Vector((1.0, 0.25, 0))
c2[1].rotation_euler = (math.radians(-35), 0, 0)
for o in c1 + c2:
    o.rotation_euler.z += 0.0
coin.location = (-0.15, -1.0, 0.18); coin.rotation_euler = (math.radians(70), 0, math.radians(20))
for i, (m, p) in enumerate(((RUBY, (0.25, -1.05, 0.16)), (SAPPHIRE, (0.55, -0.95, 0.16)), (EMERALD, (0.85, -1.1, 0.16)))):
    g = gem.copy(); g.data = gem.data.copy(); scene.collection.objects.link(g)
    g.data.materials.clear(); g.data.materials.append(m)
    g.location = p
    g.rotation_euler = (math.radians(25), 0, i)
gem.location = (100, 0, 0)
for k in range(6):
    cc = coin.copy(); scene.collection.objects.link(cc)
    cc.location = (-0.55 + k * 0.08, -0.75 - (k % 2) * 0.1, 0.05 + 0.1 * k)
    cc.rotation_euler = (0, 0, k)
bpy.ops.mesh.primitive_plane_add(size=20, location=(0, 0, 0))
setmat(bpy.context.object, mat("Floor", (0.16, 0.12, 0.1), 0.0, 0.6))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
scene.collection.objects.link(cam)
cam.location = (0.1, -5.6, 2.5)
cam.data.lens = 40
look = Vector((0.0, -0.1, 0.45))
cam.rotation_euler = (look - cam.location).to_track_quat("-Z", "Y").to_euler()
scene.camera = cam
for loc, en, col in (((-3, -3, 4), 260, (1.0, 0.9, 0.75)), ((3, -2, 2.5), 110, (0.7, 0.8, 1.0)), ((0, 3, 3), 200, (1.0, 0.8, 0.6))):
    L = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA"))
    L.data.energy = en; L.data.size = 2.5; L.data.color = col
    L.location = loc
    L.rotation_euler = (Vector((0, 0, 0.4)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(L)
world = bpy.data.worlds.new("w"); scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.05, 0.045, 0.06, 1)
scene.render.engine = "CYCLES"
try:
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "METAL"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = True
    scene.cycles.device = "GPU"
except Exception:
    pass
scene.cycles.samples = 96
scene.render.resolution_x = 1600
scene.render.resolution_y = 900
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Punchy"
scene.render.filepath = RENDER
bpy.ops.render.render(write_still=True)
print("DONE")
