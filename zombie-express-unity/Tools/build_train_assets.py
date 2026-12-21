# Procedural Blender modelling of the assets the open-source packs do not cover:
# armoured boxcar, armoured fuel tank car, workshop flatcar, turret flatcar, railway track,
# loose wheelset, spike barricade, station platform, platform canopy and ticket booth.
# Usage: blender -b -P build_train_assets.py -- <texture_dir> <dst_models_dir>
# Conventions: metres, Blender Z up, length along Y, origin at rail-top centre.
import bpy, bmesh, sys, os, math, shutil, random
from mathutils import Matrix, Vector

argv = sys.argv[sys.argv.index("--") + 1:]
TEX, DST = argv[0], argv[1]
random.seed(7)

import json
_MAT_JSON = os.path.join(os.path.dirname(os.path.abspath(DST)), "..", "Editor", "ze_materials.json")
MATS = {m["name"]: m for m in json.load(open(_MAT_JSON))["materials"]}   # shared with Unity's postprocessor
_mat_cache = {}

def material(name):
    """Principled material with the texture; scalar smoothness/metal like URP Lit."""
    if name in _mat_cache: return _mat_cache[name]
    d = MATS[name]
    rgb = tuple(d["tint"])
    m = bpy.data.materials.new("ZE_" + name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = 1.0 - d["smooth"]
    bsdf.inputs["Metallic"].default_value = d["metal"]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1)
    m.diffuse_color = (*rgb, 1)
    if d.get("emission"):
        e = d["emission"]; bsdf.inputs["Emission Color"].default_value = (e[0] / 4, e[1] / 4, e[2] / 4, 1)
        bsdf.inputs["Emission Strength"].default_value = 4.0
    if d["tex"]:
        img = bpy.data.images.load(os.path.join(TEX, f"{d['tex']}_albedo.jpg"), check_existing=True)
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = img
        # texture linked straight to Base Color so the FBX exporter (and Unity) pick it up;
        # the tint is re-applied from ze_materials.json by Unity's postprocessor and the preview.
        nt.links.new(t.outputs["Color"], bsdf.inputs["Base Color"])
        nimg = bpy.data.images.load(os.path.join(TEX, f"{d['tex']}_normal.jpg"), check_existing=True)
        nimg.colorspace_settings.name = "Non-Color"
        tn = nt.nodes.new("ShaderNodeTexImage"); tn.image = nimg
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(tn.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    _mat_cache[name] = m
    return m


class Model:
    """Collects geometry per material into bmeshes, then builds one multi-material object."""
    def __init__(self, name):
        self.name = name
        self.parts = {}      # (object name, material) -> bmesh
        self.pivots = {}     # object name -> pivot location
        self.empties = []    # (name, location, parent object name)

    def bm(self, mat, obj="Body"):
        key = (obj, mat)
        if key not in self.parts: self.parts[key] = bmesh.new()
        return self.parts[key]

    def box(self, mat, loc, size, rot=(0, 0, 0), obj="Body"):
        m = Matrix.Translation(loc) @ euler(rot) @ Matrix.Diagonal((*size, 1))
        bmesh.ops.create_cube(self.bm(mat, obj), size=1.0, matrix=m)

    def cyl(self, mat, loc, r, depth, rot=(0, 0, 0), seg=16, r2=None, obj="Body", scale=(1, 1, 1)):
        m = Matrix.Translation(loc) @ Matrix.Diagonal((*scale, 1)) @ euler(rot)
        bmesh.ops.create_cone(self.bm(mat, obj), cap_ends=True, cap_tris=False, segments=seg,
                              radius1=r, radius2=r if r2 is None else r2, depth=depth, matrix=m)

    def sphere(self, mat, loc, r, scale=(1, 1, 1), seg=12, obj="Body"):
        m = Matrix.Translation(loc) @ Matrix.Diagonal((*scale, 1))
        bmesh.ops.create_uvsphere(self.bm(mat, obj), u_segments=seg, v_segments=max(6, seg // 2), radius=r, matrix=m)

    def finish(self, out_dir):
        objs = {}
        for (oname, mat), bm in self.parts.items():
            tile = MATS[mat]["tile"]
            uv = bm.loops.layers.uv.get("UVMap") or bm.loops.layers.uv.new("UVMap")   # same name in every part, or join() drops UVs
            bm.normal_update()
            for f in bm.faces:
                n = f.normal; ax = max(range(3), key=lambda i: abs(n[i]))
                for l in f.loops:
                    c = l.vert.co
                    a, b = [(1, 2), (0, 2), (0, 1)][ax]
                    l[uv].uv = (c[a] / tile, c[b] / tile)
                f.smooth = False
            me = bpy.data.meshes.new(f"{oname}_{mat}")
            bm.to_mesh(me); bm.free()
            me.materials.append(material(mat))
            ob = bpy.data.objects.new(f"{oname}_{mat}", me)
            bpy.context.scene.collection.objects.link(ob)
            objs.setdefault(oname, []).append(ob)
        roots = {}
        for oname, lst in objs.items():
            bpy.ops.object.select_all(action='DESELECT')
            for o in lst: o.select_set(True)
            bpy.context.view_layer.objects.active = lst[0]
            if len(lst) > 1: bpy.ops.object.join()
            ob = bpy.context.view_layer.objects.active
            ob.name = oname; ob.data.name = oname
            if oname in self.pivots:   # move origin to pivot (for rotating parts)
                p = Vector(self.pivots[oname])
                ob.data.transform(Matrix.Translation(-p)); ob.location = p
            roots[oname] = ob
        body = roots.get("Body")
        for oname, ob in roots.items():
            if ob is not body and body is not None:
                ob.parent = body
        for ename, loc, parent in self.empties:
            e = bpy.data.objects.new(ename, None)
            bpy.context.scene.collection.objects.link(e)
            par = roots[parent]
            e.parent = par
            e.location = Vector(loc) - par.location
        os.makedirs(out_dir, exist_ok=True)
        bpy.ops.object.select_all(action='SELECT')
        bpy.ops.export_scene.fbx(filepath=os.path.join(out_dir, f"{self.name}.fbx"), path_mode='COPY',
                                 embed_textures=False, apply_scale_options='FBX_SCALE_UNITS',
                                 bake_space_transform=True, axis_forward='-Z', axis_up='Y',
                                 object_types={'MESH', 'EMPTY'}, mesh_smooth_type='FACE', use_tspace=True)
        fbm = os.path.join(out_dir, f"{self.name}.fbm")
        if os.path.isdir(fbm):
            for fn in os.listdir(fbm): shutil.move(os.path.join(fbm, fn), os.path.join(out_dir, fn))
            os.rmdir(fbm)
        print("BUILT", self.name, "objects:", list(roots.keys()), "empties:", [e[0] for e in self.empties])


def euler(rot):
    return (Matrix.Rotation(math.radians(rot[2]), 4, 'Z') @ Matrix.Rotation(math.radians(rot[1]), 4, 'Y')
            @ Matrix.Rotation(math.radians(rot[0]), 4, 'X'))


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mat_cache.clear()

# ---------------------------------------------------------------- shared rolling stock parts
WHEEL_R = 0.46
DECK_Z = 1.25

def wheelset(m, y, mat="RustDark"):
    for x in (-0.72, 0.72):
        m.cyl("Steel", (x, y, WHEEL_R), WHEEL_R, 0.13, rot=(0, 90, 0), seg=20)
        m.cyl(mat, (x * 1.06, y, WHEEL_R), WHEEL_R + 0.05, 0.04, rot=(0, 90, 0), seg=20)  # flange
        m.cyl(mat, (x * 1.14, y, WHEEL_R), 0.12, 0.12, rot=(0, 90, 0), seg=10)          # hub
    m.cyl("Steel", (0, y, WHEEL_R), 0.07, 1.7, rot=(0, 90, 0), seg=8)                    # axle

def bogie(m, y):
    for dy in (-0.9, 0.9): wheelset(m, y + dy)
    for x in (-0.92, 0.92):
        m.box("RustDark", (x, y, 0.62), (0.14, 2.6, 0.32))                                # side frame
        m.box("Steel", (x, y + 0.0, 0.36), (0.18, 0.5, 0.18))                             # journal box
        for dy in (-0.25, 0.0, 0.25):
            m.cyl("Steel", (x, y + dy, 0.86), 0.07, 0.25, seg=8)                         # springs
    m.box("RustDark", (0, y, 0.92), (1.9, 0.5, 0.22))                                     # bolster

def underframe(m, length, deck_mat="Wood"):
    half = length / 2
    for x in (-1.05, 1.05): m.box("RustDark", (x, 0, 1.0), (0.18, length, 0.42))          # sole bars
    m.box("RustDark", (0, 0, 0.98), (0.35, length - 0.4, 0.35))                           # centre sill
    m.box(deck_mat, (0, 0, DECK_Z - 0.04), (2.9, length, 0.12))                           # deck
    for s in (-1, 1):
        y = s * (half + 0.05)
        m.box("RustDark", (0, y, 1.02), (2.8, 0.22, 0.45))                                # headstock
        for x in (-0.85, 0.85):
            m.cyl("Steel", (x, y + s * 0.25, 1.02), 0.11, 0.45, rot=(90, 0, 0), seg=10)   # buffer shank
            m.cyl("Steel", (x, y + s * 0.5, 1.02), 0.2, 0.06, rot=(90, 0, 0), seg=14)     # buffer head
        m.box("Steel", (0, y + s * 0.35, 0.98), (0.2, 0.55, 0.14))                         # coupler
        m.box("Hazard", (0, y + s * 0.12, 1.02), (2.6, 0.02, 0.12))                       # warning stripe
    bogie(m, -half + 2.0); bogie(m, half - 2.0)
    for x in (-1.0, 1.0):                                                                 # air pipes/tanks
        m.cyl("Steel", (x * 0.55, 0, 0.75), 0.18, 1.6, rot=(90, 0, 0), seg=12)

def rivet_plate(m, mat, loc, size, rot=(0, 0, 0), nx=4, nz=2):
    m.box(mat, loc, size, rot)
    # rivets along the plate's outward face (plates face +-X here)
    sx = 1 if loc[0] >= 0 else -1
    for i in range(nx):
        for j in range(nz):
            y = loc[1] - size[1] / 2 + (i + 0.5) * size[1] / nx
            z = loc[2] - size[2] / 2 + (j + 0.5) * size[2] / nz
            m.cyl("Steel", (loc[0] + sx * (size[0] / 2 + 0.01), y, z), 0.025, 0.03, rot=(0, 90, 0), seg=6)

def ladder(m, x, y, z0, z1, mat="Steel", axis="x"):
    for dy in (-0.2, 0.2):
        m.box(mat, (x, y + dy, (z0 + z1) / 2), (0.04, 0.04, z1 - z0))
    z = z0 + 0.15
    while z < z1:
        m.cyl(mat, (x, y, z), 0.018, 0.4, rot=(90, 0, 0), seg=6); z += 0.32

# ---------------------------------------------------------------- rolling stock
def build_boxcar():
    reset(); m = Model("Boxcar"); L = 11.0
    underframe(m, L)
    z0, H = DECK_Z, 2.9
    m.box("Planks", (0, 0, z0 + H / 2), (2.9, L - 0.2, H))                                # body: weathered planks
    # roof: flattened half cylinder
    m.cyl("Rust", (0, 0, z0 + H), 1.5, L, rot=(90, 0, 0), seg=24, scale=(1, 1, 0.26))
    m.box("Wood", (0, 0, z0 + H + 0.4), (0.6, L - 0.6, 0.06))                             # roof walkway
    for side in (-1, 1):
        x = side * 1.47
        for i in range(12):                                                               # ribs
            y = -L / 2 + 0.5 + i * (L - 1.0) / 11
            m.box("RustDark", (x, y, z0 + H / 2), (0.08, 0.1, H))
        m.box("Planks", (x * 1.01, 0, z0 + 1.45), (0.06, 2.6, 2.5))                       # sliding door
        for zz in (0.5, 1.45, 2.4): m.box("RustDark", (x * 1.025, 0, z0 + zz), (0.05, 2.7, 0.12))  # door straps
        m.box("Steel", (x * 1.03, 0, z0 + 2.78), (0.08, 5.4, 0.1))                        # door rail
        for d in (-1, 1):
            m.box("RustDark", (x * 1.035, d * 0.6, z0 + 1.45), (0.05, 0.12, 2.9), rot=(d * 40, 0, 0))
        m.box("Steel", (x * 1.04, 1.1, z0 + 1.4), (0.05, 0.12, 0.25))                     # padlock hasp
        for j in range(5):                                                                # chain
            m.cyl("Steel", (x * 1.045, 0.55 + j * 0.13, z0 + 1.7 - j * 0.07), 0.04, 0.02, rot=(0, 90, 0), seg=8)
        rivet_plate(m, "Olive", (x * 1.02, -3.6, z0 + 0.8), (0.05, 2.2, 1.0))            # armour patches
        rivet_plate(m, "RustDark", (x * 1.02, 3.7, z0 + 2.1), (0.05, 1.8, 0.9))
        m.box("RustDark", (x * 1.03, -2.0, z0 + 1.9), (0.06, 0.5, 0.18))                  # vent slit
        ladder(m, x * 1.04, side * (L / 2 - 0.5), z0, z0 + H + 0.3)
    m.finish(os.path.join(DST, "Boxcar"))


def build_tankcar():
    reset(); m = Model("TankCar"); L = 11.0
    underframe(m, L, deck_mat="RustDark")
    cz, R, TL = DECK_Z + 1.45, 1.3, 8.6
    m.cyl("Rust", (0, 0, cz), R, TL, rot=(90, 0, 0), seg=28)
    for s in (-1, 1): m.sphere("Rust", (0, s * TL / 2, cz), R, scale=(1, 0.35, 1), seg=24)
    for i in range(6):                                                                    # bands
        y = -TL / 2 + 0.6 + i * (TL - 1.2) / 5
        m.cyl("RustDark", (0, y, cz), R + 0.04, 0.12, rot=(90, 0, 0), seg=28)
    for a in range(0, 360, 30):                                                           # armour cage bars
        ang = math.radians(a)
        if 200 < a < 340: continue
        m.box("Steel", (math.cos(ang) * (R + 0.14), 0, cz + math.sin(ang) * (R + 0.14)), (0.05, TL, 0.05))
    for i in range(7):
        y = -TL / 2 + 0.3 + i * (TL - 0.6) / 6
        m.cyl("Steel", (0, y, cz), R + 0.16, 0.05, rot=(90, 0, 0), seg=24)
    m.cyl("RustDark", (0, -0.6, cz + R + 0.15), 0.45, 0.45, seg=18)                       # dome
    m.cyl("Steel", (0, -0.6, cz + R + 0.4), 0.38, 0.08, seg=18)
    m.cyl("Steel", (0.5, 1.4, cz + R), 0.08, 0.5, seg=8)                                  # valve
    m.cyl("Red", (0.5, 1.4, cz + R + 0.27), 0.16, 0.04, seg=10)
    for side in (-1, 1):
        m.box("Wood", (side * 1.28, 0, DECK_Z + 0.06), (0.4, L - 0.6, 0.05))               # walkway
        m.box("Hazard", (side * (R + 0.02), 2.6, cz - 0.1), (0.04, 0.55, 0.55), rot=(45, 0, 0))  # placard
        m.box("Black", (side * (R + 0.04), 2.6, cz - 0.1), (0.02, 0.18, 0.18), rot=(45, 0, 0))
        ladder(m, side * (R + 0.25), -0.6, DECK_Z, cz + R + 0.1)
        for y in (-3.2, 0.0, 3.2):                                                        # saddles
            m.box("RustDark", (side * 0.7, y, DECK_Z + 0.25), (0.25, 0.4, 0.5))
    m.finish(os.path.join(DST, "TankCar"))


def flatcar_base(m, L, wall_h, wall_mat="Rust"):
    underframe(m, L)
    for side in (-1, 1):
        m.box(wall_mat, (side * 1.4, 0, DECK_Z + wall_h / 2), (0.08, L, wall_h))
        for i in range(7):                                                                # stakes
            y = -L / 2 + 0.4 + i * (L - 0.8) / 6
            m.box("RustDark", (side * 1.46, y, DECK_Z + wall_h / 2 + 0.05), (0.1, 0.12, wall_h + 0.1))
    for s in (-1, 1):
        m.box(wall_mat, (0, s * (L / 2 - 0.04), DECK_Z + wall_h / 2), (2.8, 0.08, wall_h))


def build_workshop():
    reset(); m = Model("WorkshopCar"); L = 11.0
    flatcar_base(m, L, 0.7)
    z = DECK_Z
    # crane
    m.cyl("Yellow", (0.3, -3.0, z + 0.3), 0.6, 0.6, seg=18)
    m.box("Yellow", (0.3, -3.0, z + 1.6), (0.35, 0.35, 2.4))
    m.box("Yellow", (0.3, -1.6, z + 3.1), (0.25, 3.4, 0.25), rot=(-18, 0, 0))
    m.box("RustDark", (0.3, -3.25, z + 2.6), (0.3, 0.6, 0.15), rot=(30, 0, 0))
    m.cyl("Steel", (0.3, 0.0, z + 2.6), 0.015, 1.6, seg=6)                                # cable
    m.box("Steel", (0.3, 0.0, z + 1.75), (0.12, 0.08, 0.18))                              # hook block
    m.box("Black", (0.3, -3.4, z + 0.75), (0.5, 0.4, 0.4))                                # winch
    # generator
    m.box("Yellow", (-0.7, -0.5, z + 0.45), (1.1, 1.5, 0.9))
    m.box("Black", (-0.7, -0.5, z + 0.95), (1.0, 1.2, 0.1))
    m.cyl("Steel", (-0.3, -1.0, z + 1.2), 0.06, 0.6, seg=8)
    m.box("Black", (-1.26, -0.5, z + 0.5), (0.02, 0.6, 0.4))
    # workbench + tools
    m.box("Wood", (-0.8, 2.3, z + 0.9), (1.0, 2.6, 0.08))
    for dx in (-0.4, 0.4):
        for dy in (-1.2, 1.2): m.box("Steel", (-0.8 + dx, 2.3 + dy, z + 0.45), (0.06, 0.06, 0.9))
    m.box("Red", (-0.8, 1.6, z + 1.08), (0.45, 0.25, 0.28))                               # tool box
    m.box("Steel", (-0.8, 3.1, z + 1.05), (0.15, 0.25, 0.2))                              # vice
    m.box("Steel", (-1.3, 2.3, z + 1.5), (0.04, 2.2, 0.9))                                # tool rack
    for i in range(6):
        m.box("Black", (-1.26, 1.4 + i * 0.35, z + 1.5), (0.03, 0.05, 0.45), rot=(random.uniform(-15, 15), 0, 0))
    # drums and gas bottles
    for (x, y) in ((0.9, 3.8), (0.4, 4.3), (0.95, 4.4)):
        m.cyl("RustDark", (x, y, z + 0.45), 0.3, 0.9, seg=16)
    for i in range(3):
        m.cyl("Olive", (0.95, 1.0 + i * 0.35, z + 0.6), 0.13, 1.2, seg=12)
    m.finish(os.path.join(DST, "WorkshopCar"))


def build_turret_car():
    reset(); m = Model("TurretCar"); L = 11.0
    flatcar_base(m, L, 1.1, wall_mat="RustDark")
    z = DECK_Z
    for side in (-1, 1):
        rivet_plate(m, "Olive", (side * 1.46, -2.5, z + 0.6), (0.06, 3.5, 0.9), nx=6)
        rivet_plate(m, "Olive", (side * 1.46, 2.5, z + 0.6), (0.06, 3.5, 0.9), nx=6)
    # sandbag ring
    for i in range(22):
        a = i / 22 * math.tau
        for layer in range(2):
            r = 1.05
            m.sphere("Sandbag", (math.cos(a + layer * 0.14) * r, math.sin(a + layer * 0.14) * r * 1.2 + 0.5,
                                 z + 0.15 + layer * 0.24), 0.25, scale=(1.3, 0.8, 0.55), seg=10)
    for (x, y) in ((0.7, -3.6), (-0.7, -3.6), (0.7, 3.9), (-0.6, 4.0)):
        m.box("Olive", (x, y, z + 0.3), (0.9, 0.55, 0.55))                               # ammo crates
        m.box("Black", (x, y, z + 0.58), (0.92, 0.1, 0.02))
    m.cyl("Steel", (0, 0.5, z + 0.5), 0.35, 1.0, seg=16)                                  # pedestal
    # rotating head
    hz = z + 1.15
    m.pivots["TurretHead"] = (0, 0.5, hz)
    m.cyl("Olive", (0, 0.5, hz), 0.5, 0.35, seg=18, obj="TurretHead")
    m.box("Olive", (0, 0.65, hz + 0.45), (1.2, 0.08, 0.7), rot=(-10, 0, 0), obj="TurretHead")  # shield
    m.box("Steel", (0, 0.45, hz + 0.35), (0.45, 0.7, 0.35), obj="TurretHead")                 # receiver
    m.box("Black", (0.28, 0.25, hz + 0.35), (0.12, 0.35, 0.3), obj="TurretHead")              # ammo box
    for dx in (-0.12, 0.12):
        m.cyl("Steel", (dx, 1.45, hz + 0.38), 0.05, 1.6, rot=(90, 0, 0), seg=10, obj="TurretHead")
        m.cyl("Black", (dx, 2.2, hz + 0.38), 0.07, 0.18, rot=(90, 0, 0), seg=10, obj="TurretHead")
    m.box("Steel", (0, -0.15, hz + 0.25), (0.6, 0.06, 0.06), obj="TurretHead")                # handles
    m.empties.append(("Muzzle", (0, 2.32, hz + 0.38), "TurretHead"))
    m.finish(os.path.join(DST, "TurretCar"))


def build_track():
    reset(); m = Model("Track"); L = 8.0
    # ballast bed with sloped sides (top at -0.18, bottom at -0.42 relative to rail top)
    bm = m.bm("Gravel")
    top, bot, hw_t, hw_b = -0.2, -0.45, 1.6, 2.2
    vs = [bm.verts.new(v) for v in [(-hw_b, -L/2, bot), (hw_b, -L/2, bot), (hw_t, -L/2, top), (-hw_t, -L/2, top),
                                    (-hw_b, L/2, bot), (hw_b, L/2, bot), (hw_t, L/2, top), (-hw_t, L/2, top)]]
    for f in [(0, 1, 2, 3), (7, 6, 5, 4), (3, 2, 6, 7), (0, 3, 7, 4), (1, 5, 6, 2)]:
        bm.faces.new([vs[i] for i in f])
    for i in range(13):                                                                   # sleepers
        y = -L / 2 + 0.31 + i * (L - 0.62) / 12
        m.box("WoodDark", (random.uniform(-0.04, 0.04), y, -0.24), (2.6, 0.24, 0.14), rot=(0, 0, random.uniform(-3, 3)))
        for x in (-0.7175, 0.7175):
            m.box("RustDark", (x, y, -0.16), (0.34, 0.2, 0.025))                          # tie plates
            for dx in (-0.12, 0.12): m.cyl("Steel", (x + dx, y, -0.14), 0.025, 0.04, seg=6)
    for x in (-0.7175, 0.7175):                                                           # rails
        m.box("RustAccent", (x, 0, -0.14), (0.14, L, 0.02))                               # foot
        m.box("RustAccent", (x, 0, -0.08), (0.025, L, 0.11))                              # web
        m.box("RailHead", (x, 0, -0.02), (0.07, L, 0.045))                                # head
    m.finish(os.path.join(DST, "Track"))


def build_wheelset_prop():
    reset(); m = Model("WheelsetProp")
    wheelset(m, 0.0, mat="Rust")
    m.finish(os.path.join(DST, "WheelsetProp"))


def build_barricade():
    reset(); m = Model("SpikeBarricade"); L = 3.2
    m.cyl("WoodDark", (0, 0, 0.55), 0.09, L, rot=(90, 0, 0), seg=10)                      # spine log
    for i in range(5):
        y = -L / 2 + 0.3 + i * (L - 0.6) / 4
        for a in (40, -40):
            m.cyl("Wood", (0, y, 0.55), 0.06, 1.6, rot=(a, 0, 90), seg=8)
            ang = math.radians(a)
            tip = (math.cos(ang) * 0.8, y, 0.55 + math.sin(ang) * 0.8)
            m.cyl("Wood", (tip[0] + math.cos(ang) * 0.12, y, tip[2] + math.sin(ang) * 0.12), 0.06, 0.25,
                  rot=(0, 90 - a, 0), r2=0.0, seg=8)                                      # sharpened tip
            tip2 = (-tip[0], y, 0.55 - math.sin(ang) * 0.8)
        m.cyl("Steel", (0, y, 0.55), 0.1, 0.06, rot=(90, 0, 0), seg=8)                    # wire binding
    m.finish(os.path.join(DST, "SpikeBarricade"))


def build_platform():
    reset(); m = Model("Platform"); L, W, H = 12.0, 5.0, 0.9
    m.box("Concrete", (0, 0, H / 2), (W, L, H))
    m.box("Concrete", (W / 2 - 0.3, 0, H + 0.02), (0.6, L, 0.05))                         # edge slabs
    m.box("Hazard", (W / 2 - 0.65, 0, H + 0.05), (0.12, L, 0.012))                        # safety line
    for i in range(int(L / 1.5)):                                                         # slab joints
        m.box("Black", (0, -L / 2 + i * 1.5, H + 0.003), (W - 0.7, 0.03, 0.01))
    for (x, y, s) in ((-1.0, -3.0, 0.8), (0.6, 2.7, 1.0), (-1.5, 4.5, 0.6)):             # broken chunks
        m.box("Concrete", (x, y, H + 0.08), (s, s * 0.7, 0.16), rot=(random.uniform(-8, 8), random.uniform(-8, 8), random.uniform(0, 90)))
    m.finish(os.path.join(DST, "Platform"))


def build_canopy():
    reset(); m = Model("Canopy"); L, H = 12.0, 3.6
    for y in (-L / 2 + 0.6, 0, L / 2 - 0.6):
        m.box("RustDark", (0, y, H / 2), (0.18, 0.18, H))                                 # posts
        m.box("RustDark", (0, y, H), (4.4, 0.16, 0.2))                                    # cross beam
        for s in (-1, 1): m.box("RustDark", (s * 0.7, y, H - 0.45), (1.3, 0.1, 0.1), rot=(0, s * 35, 0))
    for s in (-1, 1): m.box("RustDark", (s * 2.1, 0, H + 0.05), (0.12, L, 0.16))         # purlins
    i = 0; y = -L / 2
    while y < L / 2:                                                                       # roof sheets, some missing
        w = 1.1
        if i not in (3, 7):
            tilt = random.uniform(-4, 4) if i in (2, 8) else 0
            m.box("Corrugated", (0, y + w / 2, H + 0.18 + (0.08 if i % 2 else 0)), (4.6, w, 0.04), rot=(tilt, 4, 0))
        y += w; i += 1
    m.box("Black", (0, 0, H - 0.4), (0.05, 1.4, 0.35))                                    # hanging sign
    m.box("Hazard", (0.03, 0, H - 0.4), (0.01, 1.3, 0.28))
    m.finish(os.path.join(DST, "Canopy"))


def build_booth():
    reset(); m = Model("TicketBooth")
    m.box("Concrete", (0, 0, 0.1), (2.0, 2.0, 0.2))
    for x in (-0.85, 0.85):
        for y in (-0.85, 0.85): m.box("RustDark", (x, y, 1.3), (0.12, 0.12, 2.4))
    m.box("BlueGrey", (0, 0, 0.6), (1.7, 1.7, 0.9))                                       # lower panels
    m.box("Glass", (0, 0, 1.6), (1.62, 1.62, 1.1))                                        # windows
    m.box("BlueGrey", (0, 0, 2.55), (2.0, 2.0, 0.2))                                      # roof
    m.box("RustDark", (0, 0, 2.75), (1.8, 1.8, 0.2))
    m.box("Black", (0, -0.95, 2.95), (1.4, 0.06, 0.32))                                   # sign board
    # "TICKET" letters as extruded text
    cu = bpy.data.curves.new("ticket", 'FONT'); cu.body = "TICKET"; cu.size = 0.26; cu.extrude = 0.01
    cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
    t = bpy.data.objects.new("ticket", cu); bpy.context.scene.collection.objects.link(t)
    t.rotation_euler = (math.radians(90), 0, 0); t.location = (0, -0.99, 2.95)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(t.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bm = m.bm("Hazard")
    tmp = bmesh.new(); tmp.from_mesh(me); tmp.transform(t.matrix_world)
    tm = bpy.data.meshes.new("tmp"); tmp.to_mesh(tm); tmp.free(); bm.from_mesh(tm)
    bpy.data.objects.remove(t)
    m.box("Wood", (0, -0.9, 1.05), (1.0, 0.25, 0.05))                                     # counter
    m.finish(os.path.join(DST, "TicketBooth"))



# ---------------------------------------------------------------- station environment pieces
def _text(m, mat, body, size, loc, rot, extrude=0.02):
    cu = bpy.data.curves.new("txt", 'FONT'); cu.body = body; cu.size = size; cu.extrude = extrude
    cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
    t = bpy.data.objects.new("txt", cu); bpy.context.scene.collection.objects.link(t)
    t.rotation_euler = tuple(math.radians(r) for r in rot); t.location = loc
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(t.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    tmp = bmesh.new(); tmp.from_mesh(me); tmp.transform(t.matrix_world)
    tm = bpy.data.meshes.new("tmp"); tmp.to_mesh(tm); tmp.free(); m.bm(mat).from_mesh(tm)
    bpy.data.objects.remove(t)


def _arched_window(m, x, y, z, w, h, state, face=1):
    """Window on a wall facing +X (face=1). state: 'dark', 'glass', 'boarded'. z = sill height."""
    fx = x + face * 0.02
    r = w / 2
    m.box("Plaster", (fx, y, z - 0.08), (0.14, w + 0.35, 0.16))                            # sill
    m.box("Plaster", (fx - face * 0.005, y, z + (h - r) / 2), (0.06, w + 0.22, h - r))     # frame
    m.cyl("Plaster", (fx - face * 0.005, y, z + h - r), r + 0.13, 0.06, rot=(0, 90, 0), seg=18)
    pane = "Glass" if state == "glass" else "WindowDark"
    m.box(pane, (fx + face * 0.025, y, z + (h - r) / 2), (0.04, w, h - r))
    m.cyl(pane, (fx + face * 0.025, y, z + h - r), r, 0.04, rot=(0, 90, 0), seg=18)
    m.box("RustDark", (fx + face * 0.05, y, z + (h - r) / 2), (0.03, 0.05, h - r))         # mullion
    m.box("RustDark", (fx + face * 0.05, y, z + (h - r) * 0.55), (0.03, w, 0.05))          # transom
    if state == "boarded":
        for k in range(4):
            m.box("Wood", (fx + face * 0.08, y, z + 0.3 + k * (h - 0.5) / 3), (0.04, w + 0.25, 0.22),
                  rot=(random.uniform(-14, 14), 0, 0))


def build_station():
    """Derelict two-storey brick station hall (facade faces +X, length along Y)."""
    reset(); m = Model("StationBuilding")
    L, D, H1, H2 = 30.0, 9.0, 4.4, 3.8
    H = H1 + H2
    fx = D / 2
    m.box("Plaster", (0, 0, 0.35), (D + 0.3, L + 0.3, 0.7))                                # plinth
    m.box("Brick", (0, 0, H / 2), (D, L, H))                                               # walls
    m.box("Plaster", (0, 0, H1), (D + 0.28, L + 0.28, 0.3))                                # string course
    m.box("Plaster", (0, 0, H + 0.12), (D + 0.4, L + 0.4, 0.3))                            # cornice
    for y in (-L / 2 + 0.3, L / 2 - 0.3):                                                  # corner pilasters
        for x in (-fx, fx): m.box("Plaster", (x, y, H / 2), (0.5, 0.6, H))
    # ground floor: arcade of tall arched openings with a big central entrance
    states = ["dark", "boarded", "dark", "glass", "dark", "boarded", "dark", "dark"]
    for i, y in enumerate([-12.0, -8.6, -5.2, 5.2, 8.6, 12.0]):
        _arched_window(m, fx, y, 0.9, 1.7, 3.0, states[i])
    m.box("WindowDark", (fx + 0.02, 0, 1.75), (0.05, 3.2, 3.5))                            # entrance void
    m.cyl("WindowDark", (fx + 0.02, 0, 3.5), 1.6, 0.05, rot=(0, 90, 0), seg=22)
    m.cyl("Plaster", (fx + 0.005, 0, 3.5), 1.85, 0.06, rot=(0, 90, 0), seg=22)
    for y in (-1.75, 1.75): m.box("Plaster", (fx + 0.01, y, 1.75), (0.08, 0.35, 3.5))
    m.box("Planks", (fx + 0.06, -0.8, 1.3), (0.05, 1.4, 2.6), rot=(0, 0, 0))              # half-open door
    m.box("Black", (fx + 0.12, 0, 5.5 - 0.95), (0.06, 6.2, 0.7))                           # station sign
    _text(m, "Plaster", "KESTREL STATION", 0.5, (fx + 0.16, 0, 5.5 - 0.95), (90, 0, 90))
    # upper floor windows
    for i, y in enumerate([-12.5, -9.5, -6.5, -3.2, 0.0, 3.2, 6.5, 9.5, 12.5]):
        st = ("boarded" if i in (1, 6) else "glass" if i in (3, 8) else "dark")
        _arched_window(m, fx, y, H1 + 0.7, 1.1, 2.1, st)
    # pitched roof with missing sheets and exposed rafters
    pitch = math.radians(28)
    half_w = D / 2 + 0.5
    slope = half_w / math.cos(pitch)
    for side in (-1, 1):
        cx = side * half_w / 2
        cz = H + 0.3 + math.tan(pitch) * half_w / 2
        y = -L / 2 - 0.4; k = 0
        while y < L / 2 + 0.4:
            w = 1.6
            if not (side == 1 and k in (5, 6, 12)):
                m.box("Corrugated", (cx, y + w / 2, cz + (0.02 if k % 2 else 0)), (slope, w + 0.05, 0.05),
                      rot=(0, side * 28 + random.uniform(-1.5, 1.5), 0))
            else:
                for rr in range(3):                                                        # exposed rafters
                    m.box("WoodDark", (cx, y + 0.2 + rr * 0.6, cz - 0.1), (slope, 0.12, 0.16), rot=(0, side * 28, 0))
            y += w; k += 1
    m.box("RustDark", (0, 0, H + 0.3 + math.tan(pitch) * half_w + 0.05), (0.35, L + 0.8, 0.2))  # ridge cap
    for y in (-9.0, 4.0, 11.0):                                                            # chimneys
        m.box("Brick", (-1.2, y, H + 3.0), (0.9, 1.2, 2.6))
        m.box("Plaster", (-1.2, y, H + 4.35), (1.05, 1.35, 0.15))
    for y in (-L / 2 + 0.9, L / 2 - 0.9, -6.9, 6.9):                                        # drainpipes
        m.cyl("Steel", (fx + 0.15, y, H / 2), 0.07, H, seg=8)
    for y in (-2.3, 2.3):                                                                  # wall lamps
        m.box("Black", (fx + 0.15, y, 3.6), (0.2, 0.2, 0.35))
        m.sphere("Lamp", (fx + 0.3, y, 3.5), 0.13, seg=10)
    # creeping ivy: overlapping leaf plates climbing the facade, denser near the ground
    for y in (-13.9, -10.4, -4.0, 3.9, 10.3, 13.6):
        top = random.uniform(3.0, 7.2)
        for _ in range(170):
            z = top * random.random() ** 1.5 + 0.1
            w = 1.25 * (1 - 0.65 * z / top)
            sz = random.uniform(0.14, 0.3)
            m.box(random.choice(("Ivy", "Ivy", "IvyLt")), (fx + random.uniform(0.06, 0.28), y + random.gauss(0, w * 0.5), z), (0.015, sz, sz),
                  rot=(random.uniform(0, 90), random.uniform(-35, 35), random.uniform(-35, 35)))
    m.finish(os.path.join(DST, "StationBuilding"))


def build_pole():
    """Weathered wooden telegraph pole, two cross-arms with glass insulators (origin at the foot)."""
    reset(); m = Model("TelegraphPole")
    m.cyl("WoodDark", (0, 0, 4.0), 0.13, 8.0, seg=10, r2=0.1)
    for z, w in ((7.4, 2.2), (6.7, 1.6)):
        m.box("Wood", (0, 0, z), (w, 0.12, 0.12))
        for x in (-w / 2 + 0.15, -0.3, 0.3, w / 2 - 0.15):
            if w < 2 and abs(x) > 0.5: continue
            m.cyl("Steel", (x, 0, z + 0.12), 0.015, 0.12, seg=6)
            m.cyl("Glass", (x, 0, z + 0.2), 0.05, 0.1, seg=8)
        for s in (-1, 1): m.box("Steel", (s * 0.35, 0, z - 0.25), (0.03, 0.03, 0.6), rot=(0, s * 40, 0))
    m.box("Steel", (0, 0.14, 2.5), (0.18, 0.05, 0.3))                                       # number plate
    m.finish(os.path.join(DST, "TelegraphPole"))


def _slab(m, mat, cx, cy, r, thick, z=0.0, tilt=(0, 0)):
    bm = m.bm(mat)
    n = random.randint(6, 9)
    pts = []
    for k in range(n):
        a = k / n * math.tau + random.uniform(-0.25, 0.25)
        rr = r * random.uniform(0.65, 1.1)
        pts.append((math.cos(a) * rr, math.sin(a) * rr * random.uniform(0.7, 1.0)))
    rot = euler((tilt[0], tilt[1], random.uniform(0, 360)))
    bot = [bm.verts.new(rot @ Vector((x, y, 0)) + Vector((cx, cy, z))) for x, y in pts]
    top = [bm.verts.new(rot @ Vector((x * 0.97, y * 0.97, thick)) + Vector((cx, cy, z))) for x, y in pts]
    bm.faces.new(top); bm.faces.new(list(reversed(bot)))
    for k in range(n):
        bm.faces.new([bot[k], bot[(k + 1) % n], top[(k + 1) % n], top[k]])


def build_slabs():
    """Broken concrete slab debris (as on the asset sheet) and a brick/concrete rubble pile."""
    random.seed(11)
    reset(); m = Model("ConcreteSlab")
    _slab(m, "ConcreteLt", 0, 0, 1.1, 0.22)
    _slab(m, "ConcreteLt", 1.2, 0.5, 0.55, 0.18, tilt=(12, -6))
    _slab(m, "Concrete", -0.9, 0.9, 0.35, 0.14, tilt=(-15, 8))
    for k in range(6):
        _slab(m, "Concrete", random.uniform(-1.5, 1.5), random.uniform(-1.3, 1.3), random.uniform(0.08, 0.18), 0.08)
    m.cyl("RustDark", (0.3, -0.2, 0.25), 0.012, 0.6, rot=(70, 10, 0), seg=5)               # rebar
    m.cyl("RustDark", (-0.2, 0.1, 0.25), 0.012, 0.5, rot=(60, -30, 0), seg=5)
    m.finish(os.path.join(DST, "ConcreteSlab"))
    reset(); m = Model("Rubble")
    for k in range(34):
        mat = random.choice(("Brick", "Brick", "Concrete", "ConcreteLt"))
        x, y = random.gauss(0, 0.7), random.gauss(0, 0.7)
        h = max(0.0, 0.5 - (x * x + y * y) * 0.25)
        m.box(mat, (x, y, h + 0.08), (random.uniform(0.15, 0.4), random.uniform(0.1, 0.25), random.uniform(0.08, 0.16)),
              rot=(random.uniform(-30, 30), random.uniform(-30, 30), random.uniform(0, 180)))
    m.box("Wood", (0.2, -0.3, 0.35), (1.6, 0.12, 0.08), rot=(10, 15, 30))
    m.finish(os.path.join(DST, "Rubble"))


def build_yard():
    """Near-side set dressing: platform kerb with worn yellow line, tripod searchlight, litter."""
    random.seed(23)
    reset(); m = Model("Kerb"); L = 6.0
    y = -L / 2
    while y < L / 2 - 0.05:                                                                # individual worn kerb stones
        w = min(random.uniform(0.8, 1.2), L / 2 - y)
        m.box("Concrete", (random.uniform(-0.03, 0.03), y + w / 2, 0.1), (0.5, w - 0.04, 0.24 + random.uniform(-0.03, 0.02)),
              rot=(random.uniform(-1.5, 1.5), random.uniform(-2, 2), 0))
        y += w
    y = -L / 2
    while y < L / 2:                                                                       # flaking paint line
        w = random.uniform(0.25, 0.9)
        if random.random() < 0.78: m.box("Yellow", (0.75, min(y + w / 2, L / 2), 0.035), (random.uniform(0.09, 0.14), w * 0.9, 0.012))
        y += w
    m.finish(os.path.join(DST, "Kerb"))

    reset(); m = Model("Searchlight")
    for k in range(3):                                                                     # tripod
        a = math.radians(k * 120 + 30)
        m.cyl("Steel", (math.cos(a) * 0.3, math.sin(a) * 0.3, 0.55), 0.025, 1.22, rot=(0, 27, math.degrees(a) + 180), seg=8)
    m.cyl("Steel", (0, 0, 1.12), 0.05, 0.25, seg=10)
    for x in (-0.31, 0.31): m.box("Steel", (x, 0, 1.4), (0.03, 0.08, 0.42))                # yoke
    m.box("Steel", (0, 0, 1.2), (0.64, 0.08, 0.03))
    m.cyl("Iron", (0, 0, 1.5), 0.27, 0.42, rot=(80, 0, 0), seg=24)                         # drum head
    m.cyl("Steel", (0, -0.22, 1.54), 0.3, 0.05, rot=(80, 0, 0), seg=24)
    m.cyl("Lamp", (0, -0.25, 1.545), 0.25, 0.02, rot=(80, 0, 0), seg=24)
    for k in range(4): m.cyl("Steel", (0, 0.06 + k * 0.05, 1.49 - k * 0.009), 0.285, 0.015, rot=(80, 0, 0), seg=24)
    m.finish(os.path.join(DST, "Searchlight"))

    for n in range(3):
        reset(); m = Model("Litter%d" % n)
        for _ in range(9):
            x, y, a = random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(0, 180)
            k = random.random()
            if k < 0.3: m.box("Paper", (x, y, 0.02), (0.21, 0.29, 0.006), rot=(random.uniform(-8, 8), random.uniform(-8, 8), a))
            elif k < 0.55: m.box("Wood", (x, y, 0.04), (0.1, random.uniform(0.4, 1.1), 0.03), rot=(0, 0, a))
            elif k < 0.8: m.box("Brick", (x, y, 0.05), (0.22, 0.11, 0.08), rot=(random.uniform(-15, 15), 0, a))
            else: m.box("Corrugated", (x, y, 0.05), (0.5, 0.35, 0.02), rot=(6, 4, a))
        for _ in range(16):
            m.box(random.choice(("Concrete", "Brick")), (random.uniform(-1.2, 1.2), random.uniform(-1.2, 1.2), 0.02),
                  (random.uniform(0.04, 0.12),) * 3, rot=(random.uniform(0, 90), random.uniform(0, 90), 0))
        m.finish(os.path.join(DST, "Litter%d" % n))


ALL = (   # the locomotive has its own pipeline: Tools/loco/make.sh
       build_boxcar, build_tankcar, build_workshop, build_turret_car, build_track, build_wheelset_prop,
       build_barricade, build_platform, build_canopy, build_booth, build_station, build_pole, build_slabs, build_yard)
pick = argv[2:]
for fn in ALL:
    if not pick or fn.__name__.replace("build_", "") in pick: fn()
