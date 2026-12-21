# Renders Kestrel Station from the game camera, built from the same data Unity uses
# (Resources/Data/station_layout.json + station_splat.png, Editor/ze_materials.json, Resources/Models).
# Used to judge composition, detail and colour against the reference without opening Unity.
# Usage: blender -b -P Tools/preview_station.py -- <out.png> [day|night] [focusX focusZ] [--no-foliage] [--fast]
import bpy, bmesh, json, math, os, sys, re
from mathutils import Vector, Matrix, Euler

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = argv[0]
MODE = argv[1] if len(argv) > 1 and argv[1] in ("day", "night") else "day"
nums = [a for a in argv[2:] if re.match(r"^-?\d+(\.\d+)?$", a)]
FOLIAGE = "--no-foliage" not in argv
FAST = "--fast" in argv

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, "..", "Assets", "ZombieExpress", "Resources")
SRC = os.path.join(HERE, "..", "Assets", "ZombieExpress", "SourceTextures")   # full texture library (tools only)
LAYOUT = json.load(open(os.path.join(RES, "Data", "station_layout.json")))
MATS = {m["name"]: m for m in json.load(open(os.path.join(RES, "..", "Editor", "ze_materials.json")))["materials"]}
ENV = LAYOUT["env"][MODE]
GAME = LAYOUT["game"]
focus = Vector((float(nums[0]), 0.0, float(nums[1]))) if len(nums) >= 2 else Vector(GAME["player"])

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


# ---------------------------------------------------------------------------- Unity <-> Blender
def U2B(p):  # Unity (x, y, z) -> Blender (-x, -z, y)
    return Vector((-p[0], -p[2], p[1]))


def yaw_rot(yaw):  # Unity yaw about +Y -> Blender rotation about +Z
    return Euler((0, 0, math.radians(-yaw)))


def lin(c): return (c[0], c[1], c[2], 1.0)


# ---------------------------------------------------------------------------- materials
_tex_cache = {}


def image(path, noncolor=False):
    key = (path, noncolor)
    if key not in _tex_cache:
        img = bpy.data.images.load(path, check_existing=True)
        if noncolor: img.colorspace_settings.name = "Non-Color"
        _tex_cache[key] = img
    return _tex_cache[key]


def ze_material(name):
    """URP Lit equivalent: albedo = texture x tint, scalar smoothness/metallic (+ emission)."""
    d = MATS[name]
    m = bpy.data.materials.new("PV_" + name)
    m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value = 1 - d["smooth"]
    b.inputs["Metallic"].default_value = d["metal"]
    tint = d["tint"]
    if d["tex"]:
        alb = os.path.join(SRC, d["tex"] + "_albedo.jpg")
        if not os.path.exists(alb): alb = alb[:-4] + ".png"
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = image(alb)
        t.interpolation = 'Linear'
        mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
        mix.inputs[0].default_value = 1; mix.inputs[7].default_value = lin(tint)
        nt.links.new(t.outputs[0], mix.inputs[6]); nt.links.new(mix.outputs[2], b.inputs["Base Color"])
        nrm = os.path.join(SRC, d["tex"] + "_normal.jpg")
        if not os.path.exists(nrm): nrm = nrm[:-4] + ".png"
        n = nt.nodes.new("ShaderNodeTexImage"); n.image = image(nrm, True)
        nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(n.outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
        # keep the box-projected UVs the builder authored
    elif d.get("maps"):      # baked atlas (mask: R metallic, A smoothness)
        base = os.path.join(RES, "Models", d["maps"]); tx = {}
        for k in ("albedo", "normal", "mask"):
            tx[k] = nt.nodes.new("ShaderNodeTexImage"); tx[k].image = image(f"{base}_{k}.png", k != "albedo")
        mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; mx.inputs[7].default_value = lin(tint)
        nt.links.new(tx["albedo"].outputs[0], mx.inputs[6]); nt.links.new(mx.outputs[2], b.inputs["Base Color"])
        nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(tx["normal"].outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
        sp = nt.nodes.new("ShaderNodeSeparateColor"); nt.links.new(tx["mask"].outputs[0], sp.inputs[0]); nt.links.new(sp.outputs[0], b.inputs["Metallic"])
        inv = nt.nodes.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1; nt.links.new(tx["mask"].outputs[1], inv.inputs[1]); nt.links.new(inv.outputs[0], b.inputs["Roughness"])
        tx["mask"].image.alpha_mode = 'CHANNEL_PACKED'; m.use_backface_culling = not d.get("twoSided", False)     # as Unity draws it
    else:
        b.inputs["Base Color"].default_value = lin(tint)
    if name in ("Leaves", "Grass"):
        # ZE/Foliage in Unity: authored (volume) normals on both faces, light bleeding through, alpha clip
        g = nt.nodes.new("ShaderNodeNewGeometry"); k = nt.nodes.new("ShaderNodeMath"); k.operation = 'MULTIPLY_ADD'
        nt.links.new(g.outputs["Backfacing"], k.inputs[0]); k.inputs[1].default_value = -2; k.inputs[2].default_value = 1
        fl = nt.nodes.new("ShaderNodeVectorMath"); fl.operation = 'SCALE'; nt.links.new(g.outputs["Normal"], fl.inputs[0]); nt.links.new(k.outputs[0], fl.inputs["Scale"])
        if name == "Grass":      # blades take the light of the lawn they stand in: mostly up, leaning to the sun side
            up = nt.nodes.new("ShaderNodeCombineXYZ"); sv = [math.radians(v) for v in ENV["sun"]]
            up.inputs[0].default_value = math.sin(sv[1]) * 0.6; up.inputs[1].default_value = math.cos(sv[1]) * 0.6; up.inputs[2].default_value = 0.8; nt.links.new(up.outputs[0], b.inputs["Normal"])
        else: nt.links.new(fl.outputs[0], b.inputs["Normal"])
        hue = nt.nodes.new("ShaderNodeObjectInfo"); vr = nt.nodes.new("ShaderNodeHueSaturation"); rm = nt.nodes.new("ShaderNodeMapRange")
        nt.links.new(hue.outputs["Random"], rm.inputs[0]); rm.inputs[3].default_value = 0.7; rm.inputs[4].default_value = 1.2; nt.links.new(rm.outputs[0], vr.inputs["Value"])
        nt.links.new(mix.outputs[2], vr.inputs["Color"]); nt.links.new(vr.outputs[0], b.inputs["Base Color"])
        tr = nt.nodes.new("ShaderNodeBsdfTranslucent"); nt.links.new(vr.outputs[0], tr.inputs[0]); ad = nt.nodes.new("ShaderNodeMixShader"); ad.inputs[0].default_value = 0.35
        nt.links.new(b.outputs[0], ad.inputs[1]); nt.links.new(tr.outputs[0], ad.inputs[2]); last_sh = ad.outputs[0]
        if name == "Leaves":
            cl = nt.nodes.new("ShaderNodeMath"); cl.operation = 'GREATER_THAN'; cl.inputs[1].default_value = d.get("clip", 0.4); nt.links.new(t.outputs[1], cl.inputs[0])
            tp = nt.nodes.new("ShaderNodeBsdfTransparent"); ms = nt.nodes.new("ShaderNodeMixShader")
            nt.links.new(cl.outputs[0], ms.inputs[0]); nt.links.new(tp.outputs[0], ms.inputs[1]); nt.links.new(last_sh, ms.inputs[2]); last_sh = ms.outputs[0]
            m.surface_render_method = 'DITHERED'
        nt.links.new(last_sh, nt.nodes["Material Output"].inputs[0])
    if name == "__unused":   # Blender flips normals on back faces and URP does not: light blades from above like the custom normals
        up = nt.nodes.new("ShaderNodeCombineXYZ"); up.inputs[2].default_value = 1
        nt.links.new(up.outputs[0], b.inputs["Normal"])
    if d.get("emission"):
        e = d["emission"]; b.inputs["Emission Color"].default_value = lin([v / 4 for v in e]); b.inputs["Emission Strength"].default_value = 4
    return m


def multiply_material(mat, tint):
    """Copy of an imported material with its base colour multiplied (Art.Tint / postprocessor weathering)."""
    m = mat.copy(); m.name = mat.name + "_t"
    nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    sock = b.inputs["Base Color"]
    mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
    mix.inputs[0].default_value = 1; mix.inputs[7].default_value = lin(tint)
    if sock.links:
        src = sock.links[0].from_socket; nt.links.remove(sock.links[0]); nt.links.new(src, mix.inputs[6])
    else:
        mix.inputs[6].default_value = sock.default_value[:]
    nt.links.new(mix.outputs[2], sock)
    return m


def fix_material(mat):
    """Apply what Unity's ZEAssetPostprocessor does on import."""
    base = re.sub(r"\.\d+$", "", mat.name)
    if base.startswith("ZE_") and base[3:] in MATS:
        return ze_material(base[3:])
    nt = mat.node_tree
    b = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None) if nt else None
    if b is None: return mat
    # Unity Lit: no roughness maps on imported props -> default smoothness 0.22, metallic 0
    for key in ("Roughness", "Metallic"):
        s = b.inputs[key]
        for l in list(s.links): nt.links.remove(l)
    b.inputs["Roughness"].default_value = 0.78; b.inputs["Metallic"].default_value = 0.0
    if re.search(r"_c\d+_\d+_\d+", base) and not b.inputs["Base Color"].links:   # Polyfork flat colours: weathered
        c = b.inputs["Base Color"].default_value
        g = 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
        w = [(c[i] * 0.55 + [g, g * 0.97, g * 0.92][i] * 0.45) * 0.82 for i in range(3)]
        b.inputs["Base Color"].default_value = (*w, 1)
    SWAT = {"Swat": (0.3, 0.32, 0.18), "Swat_Black": (0.24, 0.15, 0.08), "Skin": (0.75, 0.52, 0.36)}   # ZEAssetPostprocessor recolour (sRGB)
    if base in SWAT: b.inputs["Base Color"].default_value = lin([c ** 2.2 for c in SWAT[base]])
    return mat


# ---------------------------------------------------------------------------- model library (collections)
LIB = bpy.data.collections.new("LIB"); scene.collection.children.link(LIB)
bpy.context.view_layer.layer_collection.children["LIB"].exclude = True   # originals stay hidden; instances render
_models = {}
_actions = {}


def model(name, tint=None):
    key = (name, tuple(tint) if tint else None)
    if key in _models: return _models[key]
    path = os.path.join(RES, "Models", name, name + ".fbx")
    if not os.path.exists(path):
        print("MISSING", name); _models[key] = None; return None
    before = set(bpy.data.objects); before_act = set(bpy.data.actions)
    bpy.ops.import_scene.fbx(filepath=path)
    _actions[name] = [a for a in bpy.data.actions if a not in before_act]
    objs = [o for o in bpy.data.objects if o not in before]
    col = bpy.data.collections.new("M_" + name + ("_t" if tint else ""))
    LIB.children.link(col)
    for o in objs:
        for c in list(o.users_collection): c.objects.unlink(o)
        col.objects.link(o)
        if o.type == 'MESH':
            for i, slot in enumerate(o.material_slots):
                if slot.material is None: continue
                m = fix_material(slot.material)
                if tint: m = multiply_material(m, tint)
                o.material_slots[i].material = m
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in objs if o.type == 'MESH' for c in o.bound_box]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    col.instance_offset = Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, mn.z))
    _models[key] = (col, mx - mn)
    return _models[key]


def spawn(name, pos, yaw, size, fit="L", tint=None):
    """Mirror of Art.Spawn: bottom-centre wrapper, uniform fit to length (max horizontal) or height."""
    mm = model(name, tint)
    if mm is None: return None
    col, dims = mm
    cur = dims.z if fit == "H" else max(dims.x, dims.y)
    s = size / cur if size > 0 and cur > 1e-4 else 1.0
    e = bpy.data.objects.new(name, None)
    e.instance_type = 'COLLECTION'; e.instance_collection = col
    e.location = U2B(pos); e.rotation_euler = yaw_rot(yaw); e.scale = (s, s, s)
    scene.collection.objects.link(e)
    return e


# ---------------------------------------------------------------------------- terrain
def terrain():
    tx, tz, tw, td = LAYOUT["terrain"]["rect"]
    me = bpy.data.meshes.new("terrain"); bm = bmesh.new()
    corners = [(tx, tz), (tx + tw, tz), (tx + tw, tz + td), (tx, tz + td)]
    vs = [bm.verts.new(U2B((x, 0, z))) for x, z in corners]
    f = bm.faces.new(vs if True else None)
    uv = bm.loops.layers.uv.new()
    for l in f.loops:
        ux, uz = -l.vert.co.x, -l.vert.co.y
        l[uv].uv = ((ux - tx) / tw, 1 - (uz - tz) / td)
    bm.normal_update()
    if f.normal.z < 0: f.normal_flip()
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new("terrain", me); scene.collection.objects.link(ob)
    m = bpy.data.materials.new("terrain"); m.use_nodes = True; nt = m.node_tree
    b = nt.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = 0.92
    uvn = nt.nodes.new("ShaderNodeUVMap")
    sp = nt.nodes.new("ShaderNodeTexImage"); sp.image = image(os.path.join(RES, "Data", "station_splat.png"), True)
    sp.interpolation = 'Linear'; nt.links.new(uvn.outputs[0], sp.inputs[0])
    sep = nt.nodes.new("ShaderNodeSeparateColor"); nt.links.new(sp.outputs[0], sep.inputs[0])
    # 4th weight = 1 - r - g - b
    add1 = nt.nodes.new("ShaderNodeMath"); add1.operation = 'ADD'; nt.links.new(sep.outputs[0], add1.inputs[0]); nt.links.new(sep.outputs[1], add1.inputs[1])
    add2 = nt.nodes.new("ShaderNodeMath"); add2.operation = 'ADD'; nt.links.new(add1.outputs[0], add2.inputs[0]); nt.links.new(sep.outputs[2], add2.inputs[1])
    w4 = nt.nodes.new("ShaderNodeMath"); w4.operation = 'SUBTRACT'; w4.inputs[0].default_value = 1; nt.links.new(add2.outputs[0], w4.inputs[1])
    weights = [sep.outputs[0], sep.outputs[1], sep.outputs[2], w4.outputs[0]]
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    acc_c = None; acc_n = None
    for k, layer in enumerate(LAYOUT["terrain"]["layers"]):
        # world-space planar UVs: Unity (x, z) / tile
        mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (1 / layer["tile"], 1 / layer["tile"], 1)
        nt.links.new(geo.outputs["Position"], mp.inputs[0])
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = image(os.path.join(SRC, layer["tex"] + "_albedo.jpg"))
        nt.links.new(mp.outputs[0], t.inputs[0])
        tm = nt.nodes.new("ShaderNodeMix"); tm.data_type = 'RGBA'; tm.blend_type = 'MULTIPLY'; tm.inputs[0].default_value = 1
        tm.inputs[7].default_value = lin(layer["tint"]); nt.links.new(t.outputs[0], tm.inputs[6])
        sc = nt.nodes.new("ShaderNodeVectorMath"); sc.operation = 'SCALE'
        nt.links.new(tm.outputs[2], sc.inputs[0]); nt.links.new(weights[k], sc.inputs["Scale"])
        if acc_c is None: acc_c = sc.outputs[0]
        else:
            a = nt.nodes.new("ShaderNodeVectorMath"); a.operation = 'ADD'
            nt.links.new(acc_c, a.inputs[0]); nt.links.new(sc.outputs[0], a.inputs[1]); acc_c = a.outputs[0]
        n = nt.nodes.new("ShaderNodeTexImage"); n.image = image(os.path.join(SRC, layer["tex"] + "_normal.jpg"), True)
        nt.links.new(mp.outputs[0], n.inputs[0])
        ns = nt.nodes.new("ShaderNodeVectorMath"); ns.operation = 'SCALE'
        nt.links.new(n.outputs[0], ns.inputs[0]); nt.links.new(weights[k], ns.inputs["Scale"])
        if acc_n is None: acc_n = ns.outputs[0]
        else:
            a = nt.nodes.new("ShaderNodeVectorMath"); a.operation = 'ADD'
            nt.links.new(acc_n, a.inputs[0]); nt.links.new(ns.outputs[0], a.inputs[1]); acc_n = a.outputs[0]
    nt.links.new(acc_c, b.inputs["Base Color"])
    nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(acc_n, nm.inputs[1]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
    me.materials.append(m)


# ---------------------------------------------------------------------------- track path (mirror of TrackPath, Catmull-Rom)
def track_path(ctrl, seg=12):
    cp = [Vector(ctrl[i:i + 3]) for i in range(0, len(ctrl), 3)]
    pts = []
    for i in range(len(cp) - 1):
        p0, p1, p2, p3 = cp[max(0, i - 1)], cp[i], cp[i + 1], cp[min(len(cp) - 1, i + 2)]
        for s in range(seg):
            t = s / seg
            pts.append(0.5 * (2 * p1 + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t * t * t))
    pts.append(cp[-1])
    lens = [0.0]
    for i in range(1, len(pts)): lens.append(lens[-1] + (pts[i] - pts[i - 1]).length)
    def ev(s):
        s = max(0, min(lens[-1], s))
        for i in range(1, len(lens)):
            if lens[i] >= s:
                k = (s - lens[i - 1]) / max(1e-6, lens[i] - lens[i - 1])
                return pts[i - 1].lerp(pts[i], k), (pts[i] - pts[i - 1]).normalized()
        return pts[-1], (pts[-1] - pts[-2]).normalized()
    return ev, lens[-1]


# ---------------------------------------------------------------------------- build the level
terrain()
for p in LAYOUT["props"]:
    spawn(p["m"], p["p"], p["yaw"], p["s"], p["fit"], p["tint"] or None)

tr = LAYOUT["track"]
ev, total = track_path(tr["ctrl"], 8)
s = 0.0
while s < total:
    pos, tan = ev(s + 4)
    if abs(pos.z) < 160:
        spawn("Track", (pos.x, 0, pos.z), math.degrees(math.atan2(tan.x, tan.z)), 8.0)
    s += 8.0
# the train parked at its stop (mirror of Train.Build / Place)
ev12, _ = track_path(tr["ctrl"], 12)
consist = [("ArmoredLocomotive", 13.6), ("TankCar", 12.1), ("Boxcar", 12.1), ("WorkshopCar", 12.1), ("TurretCar", 12.1)]
off = 0.0
for i, (mname, ln) in enumerate(consist):
    if i > 0: off += consist[i - 1][1] / 2 + ln / 2 + 0.25
    pos, tan = ev12(tr["stop"] - (consist[0][1] / 2 + off))
    car_yaw = math.degrees(math.atan2(tan.x, tan.z))
    spawn(mname, (pos.x, 0.45, pos.z), car_yaw + 180, ln)

for r in LAYOUT["ramps"]:
    me = bpy.data.meshes.new("ramp"); bm = bmesh.new(); bm.loops.layers.uv.new(); bmesh.ops.create_cube(bm, size=1.0, calc_uvs=True); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new("ramp", me); scene.collection.objects.link(ob)
    ob.scale = (3.4, 3.6, 0.3)
    ob.rotation_euler = (Euler((0, 0, math.radians(-r["yaw"]))).to_matrix() @ Euler((math.radians(14), 0, 0)).to_matrix()).to_euler()
    ob.location = U2B((r["p"][0], 0.4, r["p"][2]))
    ob.data.materials.append(ze_material("Concrete"))

# foliage: instance the 1 m tall plants at their scale
WIND = LAYOUT.get("wind", {"dir": [1, 0], "strength": 1.0, "gust": 0.4})


def scatter_nodes(src, bend, flutter):
    """Instance on points; every plant leans with a gust front travelling downwind (same function as ZEFoliage.shader)."""
    g = bpy.data.node_groups.new("scatter", "GeometryNodeTree"); N, K = g.nodes, g.links
    g.interface.new_socket("Geometry", in_out='INPUT', socket_type='NodeSocketGeometry'); g.interface.new_socket("Geometry", in_out='OUTPUT', socket_type='NodeSocketGeometry')
    i, o = N.new("NodeGroupInput"), N.new("NodeGroupOutput"); iop = N.new("GeometryNodeInstanceOnPoints"); K.new(i.outputs[0], iop.inputs["Points"])
    oi = N.new("GeometryNodeObjectInfo"); oi.inputs["Object"].default_value = src; oi.inputs["As Instance"].default_value = True
    K.new(oi.outputs["Geometry"], iop.inputs["Instance"])
    def attr(n, t):
        a = N.new("GeometryNodeInputNamedAttribute"); a.data_type = t; a.inputs["Name"].default_value = n; return a.outputs[0]
    K.new(attr("size", 'FLOAT'), iop.inputs["Scale"])
    yaw = N.new("ShaderNodeCombineXYZ"); K.new(attr("yaw", 'FLOAT'), yaw.inputs[2]); e2r = N.new("FunctionNodeEulerToRotation"); K.new(yaw.outputs[0], e2r.inputs[0])
    t = N.new("GeometryNodeInputSceneTime"); pos = N.new("GeometryNodeInputPosition"); wx, wy = -WIND["dir"][0], -WIND["dir"][1]
    mv = N.new("ShaderNodeVectorMath"); mv.operation = 'SCALE'; mv.inputs[0].default_value = (-wx * 5, -wy * 5, 0); K.new(t.outputs["Seconds"], mv.inputs["Scale"])
    ad = N.new("ShaderNodeVectorMath"); ad.operation = 'ADD'; K.new(pos.outputs[0], ad.inputs[0]); K.new(mv.outputs[0], ad.inputs[1])
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 0.16; nz.inputs["Detail"].default_value = 2; K.new(ad.outputs[0], nz.inputs["Vector"])
    an = N.new("ShaderNodeMapRange"); K.new(nz.outputs[0], an.inputs[0]); an.inputs[1].default_value = 0.3; an.inputs[2].default_value = 0.75
    an.inputs[3].default_value = math.radians(bend * 0.1); an.inputs[4].default_value = math.radians(bend) * WIND["strength"]
    aa = N.new("FunctionNodeAxisAngleToRotation"); aa.inputs["Axis"].default_value = (-wy, wx, 0); K.new(an.outputs[0], aa.inputs["Angle"])
    rr = N.new("FunctionNodeRotateRotation"); rr.rotation_space = 'GLOBAL'; K.new(e2r.outputs[0], rr.inputs[0]); K.new(aa.outputs[0], rr.inputs[1]); K.new(rr.outputs[0], iop.inputs["Rotation"])
    K.new(iop.outputs[0], o.inputs[0]); return g


def flutter_nodes(amount, mat):
    g = bpy.data.node_groups.new("flutter", "GeometryNodeTree"); N, K = g.nodes, g.links
    g.interface.new_socket("Geometry", in_out='INPUT', socket_type='NodeSocketGeometry'); g.interface.new_socket("Geometry", in_out='OUTPUT', socket_type='NodeSocketGeometry')
    i, o, sp = N.new("NodeGroupInput"), N.new("NodeGroupOutput"), N.new("GeometryNodeSetPosition"); K.new(i.outputs[0], sp.inputs[0]); K.new(sp.outputs[0], o.inputs[0])
    nz = N.new("ShaderNodeTexNoise"); nz.noise_dimensions = '4D'; nz.inputs["Scale"].default_value = 9; t = N.new("GeometryNodeInputSceneTime"); K.new(t.outputs["Seconds"], nz.inputs["W"])
    c = N.new("ShaderNodeVectorMath"); c.operation = 'SUBTRACT'; c.inputs[1].default_value = (0.5, 0.5, 0.5); K.new(nz.outputs["Color"], c.inputs[0])
    sc_ = N.new("ShaderNodeVectorMath"); sc_.operation = 'SCALE'; sc_.inputs["Scale"].default_value = amount; K.new(c.outputs[0], sc_.inputs[0]); K.new(sc_.outputs[0], sp.inputs["Offset"])
    ms = N.new("GeometryNodeMaterialSelection"); ms.inputs[0].default_value = mat; K.new(ms.outputs[0], sp.inputs["Selection"]); return g


if FOLIAGE:
    for sc in LAYOUT["scatter"]:
        mm = model(sc["m"])
        if mm is None: continue
        col, dims = mm; d = sc["d"]; n = len(d) // 5; tree_ = sc["m"].startswith("TREE")
        pm = bpy.data.meshes.new("pts"); pm.vertices.add(n)
        pm.vertices.foreach_set("co", [c for i in range(0, len(d), 5) for c in (-d[i], -d[i + 2], d[i + 1])])
        pm.attributes.new("yaw", 'FLOAT', 'POINT').data.foreach_set("value", [math.radians(-d[i]) for i in range(3, len(d), 5)])
        pm.attributes.new("size", 'FLOAT', 'POINT').data.foreach_set("value", [d[i] for i in range(4, len(d), 5)])
        for part in [o for o in col.objects if o.type == 'MESH']:
            me = part.data.copy(); me.transform(Matrix.Scale(1 / dims.z, 4) @ Matrix.Translation(-Vector(col.instance_offset)) @ part.matrix_world)
            src = bpy.data.objects.new("src_" + sc["m"], me); LIB.objects.link(src)
            for i, sl in enumerate(part.material_slots): me.materials[i] = sl.material
            leaf = next((m for m in me.materials if m and "Leaves" in m.name), None)
            if leaf: src.modifiers.new("f", 'NODES').node_group = flutter_nodes(0.012 if tree_ else 0.05, leaf)
            host = bpy.data.objects.new("scatter_" + sc["m"], pm); scene.collection.objects.link(host)
            host.modifiers.new("s", 'NODES').node_group = scatter_nodes(src, 1.6 if tree_ else 5 if "Bush" in sc["m"] or "Shrub" in sc["m"] else 0.5 if "Litter" in sc["m"] else 22, 0)
            if sc.get("only"): host.visible_camera = False
            if not sc["shadow"] and "Carpet" in sc["m"]: host.visible_shadow = False

# tree impostor cards facing the camera yaw
cam_yaw = GAME["cam"]["yaw"]
card_mats = {}
for c in LAYOUT["cards"]:
    key = (c["tex"], tuple(c["tint"]))
    path = os.path.join(RES, "Textures", "Impostors", c["tex"] + ".png")
    img = image(path)
    if key not in card_mats:
        m = bpy.data.materials.new("card"); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = img
        mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'; mix.inputs[0].default_value = 1
        mix.inputs[7].default_value = lin(c["tint"]); nt.links.new(t.outputs[0], mix.inputs[6]); nt.links.new(mix.outputs[2], b.inputs["Base Color"])
        nt.links.new(t.outputs[1], b.inputs["Alpha"]); b.inputs["Roughness"].default_value = 0.85
        m.surface_render_method = 'DITHERED' if hasattr(m, "surface_render_method") else None
        card_mats[key] = m
    w, h = img.size
    H = c["h"]; W = H * w / h
    me = bpy.data.meshes.new("card"); bm = bmesh.new()
    vs = [bm.verts.new(v) for v in ((-W / 2, 0, 0), (W / 2, 0, 0), (W / 2, 0, H), (-W / 2, 0, H))]
    f = bm.faces.new(vs); uv = bm.loops.layers.uv.new()
    for l, u in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))): l[uv].uv = u
    bm.to_mesh(me); bm.free(); me.materials.append(card_mats[key])
    ob = bpy.data.objects.new("card", me); scene.collection.objects.link(ob)
    ob.visible_shadow = False   # Unity: impostor cards do not cast shadows
    ob.location = U2B(c["p"])
    # face the camera: card normal (Blender -Y) points back along the camera's horizontal view direction
    ob.rotation_euler = yaw_rot(cam_yaw + 180)
    ob.rotation_euler.z += math.pi

# wires: sagging catenaries between consecutive points
wmat = ze_material("Black")
for wdef in LAYOUT["wires"]:
    pts = [Vector(wdef["pts"][i:i + 3]) for i in range(0, len(wdef["pts"]), 3)]
    cu = bpy.data.curves.new("wire", 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = 0.012
    for a, b in zip(pts, pts[1:]):
        sp = cu.splines.new('POLY'); sp.points.add(9)
        for k in range(10):
            t = k / 9; p = a.lerp(b, t); p.y -= wdef["sag"] * 4 * t * (1 - t)
            sp.points[k].co = (*U2B(p), 1)
    ob = bpy.data.objects.new("wire", cu); ob.data.materials.append(wmat); scene.collection.objects.link(ob)

# fires and lamps
FIRE_LIGHTS = []
for f in LAYOUT["fires"]:
    L = bpy.data.lights.new("fire", 'POINT'); L.energy = 420 if MODE == 'day' else 800; L.color = (1.0, 0.42, 0.12); L.shadow_soft_size = 0.3
    o = bpy.data.objects.new("fire", L); o.location = U2B((f["p"][0], f["p"][1] + 0.6, f["p"][2])); scene.collection.objects.link(o)
    FIRE_LIGHTS.append((L, L.energy))
li = 1 if MODE == "night" else 0
for l in LAYOUT["lights"]:
    L = bpy.data.lights.new("lamp", 'POINT'); L.energy = 70 * l["i"][li]; L.color = l["c"]
    o = bpy.data.objects.new("lamp", L); o.location = U2B(l["p"]); scene.collection.objects.link(o)

# a survivor and a few infected for scale and composition
WALKERS = []
def character(name, pos, yaw, h, action_hint, tint=None):
    e = spawn(name, pos, yaw, h, "H", tint)
    if e is None: return
    if name != "Survivor": WALKERS.append((e, e.location.copy(), yaw))
    for o in e.instance_collection.all_objects:
        if o.type == 'ARMATURE':
            acts = sorted([a for a in _actions.get(name, []) if action_hint.lower() in a.name.split('|')[-1].lower()], key=lambda a: len(a.name)); print("ACT", name, [a.name for a in acts][:4], len(_actions.get(name, [])), [tuple(a.frame_range) for a in acts][:1])
            if acts:
                act = acts[0].copy()      # keep bone poses only: object-level keys would undo the import's unit scale
                bags = [cb for l in getattr(act, "layers", []) for st in l.strips for cb in st.channelbags] if hasattr(act, "layers") and act.layers else [act]
                for bag in bags:
                    for fc in [fc for fc in bag.fcurves if fc.data_path in ("location", "rotation_quaternion", "rotation_euler", "scale")]:
                        bag.fcurves.remove(fc)
                for bag in bags:
                    shift = (sum(map(ord, name)) * 13) % 60      # different bodies, different step
                    for fc in bag.fcurves:
                        for k in fc.keyframe_points: k.co.x -= shift
                        fc.modifiers.new('CYCLES')
                o.animation_data_create(); o.animation_data.action = act
                if hasattr(o.animation_data, "action_suitable_slots") and o.animation_data.action_suitable_slots: o.animation_data.action_slot = o.animation_data.action_suitable_slots[0]
character("Survivor", GAME["player"], cam_yaw + 60, 1.8, "Idle_Gun")
for (x, z, yaw, m, h) in ((6.5, -1, -110, "ZombieWorker", 1.85), (8.0, 3.5, -100, "ZombieOld", 1.82), (5.0, 6.0, -120, "ZombieWoman", 1.75), (9.2, -6.5, -95, "ZombieBrute", 2.75),
                          (3.2, 1.5, -105, "ZombieRunner", 1.8), (11.0, 9.0, -150, "ZombieSpitter", 1.9), (2.0, 12, -120, "ZombieScreamer", 1.9), (5.5, 14.5, -130, "ZombieExploder", 1.95),
                          (9.5, 13, -140, "ZombieOld", 1.78), (0.5, 17, -120, "ZombieWorker", 1.88), (4.0, 20, -135, "ZombieWoman", 1.72), (7.5, 18, -120, "ZombieRunner", 1.8), (2.5, 25, -125, "ZombieWorker", 1.8)):
    character(m, (x, 0.25, z), yaw, h, "Run" if m == "ZombieRunner" else "Walk")

# ---------------------------------------------------------------------------- light, camera, grade
sun = bpy.data.lights.new("sun", 'SUN'); sun.energy = ENV["sunI"] * math.pi; sun.color = ENV["sunColor"]; sun.angle = math.radians(1.6)
so = bpy.data.objects.new("sun", sun); scene.collection.objects.link(so)
pitch, yaw = ENV["sun"]
fwd_u = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)), -math.sin(math.radians(pitch)),
                math.cos(math.radians(yaw)) * math.cos(math.radians(pitch))))
so.rotation_euler = U2B(fwd_u).to_track_quat('-Z', 'Y').to_euler()

world = bpy.data.worlds.new("w"); scene.world = world; world.use_nodes = True; wn = world.node_tree
bg = wn.nodes["Background"]
# trilight ambient: ground / equator / sky blended by the view direction's height
tc = wn.nodes.new("ShaderNodeTexCoord"); sep = wn.nodes.new("ShaderNodeSeparateXYZ"); wn.links.new(tc.outputs["Generated"], sep.inputs[0])
ramp = wn.nodes.new("ShaderNodeValToRGB"); wn.links.new(sep.outputs[2], ramp.inputs[0])
cr = ramp.color_ramp; cr.elements[0].position = 0.35; cr.elements[0].color = lin(ENV["ground"])
cr.elements[1].position = 0.75; cr.elements[1].color = lin(ENV["sky"])
mid = cr.elements.new(0.5); mid.color = lin(ENV["equator"])
mapn = wn.nodes.new("ShaderNodeMapRange"); wn.links.new(sep.outputs[2], mapn.inputs[0])
mapn.inputs[1].default_value = -1; mapn.inputs[2].default_value = 1; wn.links.new(mapn.outputs[0], ramp.inputs[0])
wn.links.new(ramp.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = 1.0
world.mist_settings.start = ENV["fogStart"]; world.mist_settings.depth = ENV["fogEnd"] - ENV["fogStart"]; world.mist_settings.falloff = 'LINEAR'

cam_d = bpy.data.cameras.new("cam"); cam = bpy.data.objects.new("cam", cam_d); scene.collection.objects.link(cam); scene.camera = cam
cg = dict(GAME["cam"])
if len(nums) < 2 and "bias" in cg: focus = focus + Vector(cg["bias"])
for a in argv:
    if a.startswith("--dist="): cg["dist"] = float(a[7:])
    if a.startswith("--pitch="): cg["pitch"] = float(a[8:])
    if a.startswith("--yaw="): cg["yaw"] = float(a[6:])
cam_d.sensor_fit = 'VERTICAL'; cam_d.angle_y = math.radians(cg["fov"]); cam_d.clip_start = 0.5; cam_d.clip_end = 250
p, y = math.radians(cg["pitch"]), math.radians(cg["yaw"])
f_u = Vector((math.sin(y) * math.cos(p), -math.sin(p), math.cos(y) * math.cos(p)))
cam_pos = focus - f_u * cg["dist"]
cam.location = U2B(cam_pos)
up_u = Vector((math.sin(y) * math.sin(p), math.cos(p), math.cos(y) * math.sin(p)))
cam.rotation_euler = U2B(f_u).to_track_quat('-Z', 'Y').to_euler()

scene.render.engine = 'BLENDER_EEVEE'
scene.render.resolution_x, scene.render.resolution_y = (1280, 720) if FAST else (1920, 1080)
ee = scene.eevee
for attr, val in (("taa_render_samples", 16 if FAST else 48), ("use_shadows", True), ("shadow_ray_count", 2),
                  ("use_raytracing", not FAST), ("fast_gi_method", 'GLOBAL_ILLUMINATION')):
    if hasattr(ee, attr):
        try: setattr(ee, attr, val)
        except Exception: pass
vs = scene.view_settings
views = [v.identifier for v in vs.bl_rna.properties['view_transform'].enum_items]
for want in ("ACES 2.0", "ACES 1.3", "AgX", "Filmic", "Standard"):
    if want in views: vs.view_transform = want; break
vs.exposure = ENV["exposure"]
print("VIEW", vs.view_transform, "SUNDIR", tuple(round(v,2) for v in (so.rotation_euler.to_matrix() @ Vector((0,0,-1)))), "CAM", tuple(round(v,1) for v in cam.location))

# ---------------------------------------------------------------------------- air: smoke, fire, mist, shafts, dust, leaves
# Same camera-facing cards and textures as World/Atmosphere.cs and Fx.cs (Resources/Textures/Fx).
import random as _r
rq = _r.Random(3); FXT = os.path.join(RES, "Textures", "Fx"); T_FPS = 24.0
cam_rot = cam.rotation_euler.copy(); cam_m = cam_rot.to_matrix(); view_b = cam_m @ Vector((0, 0, -1))
amb = [ENV["sky"][i] * 0.75 + ENV["sunColor"][i] * ENV["sunI"] * 0.17 for i in range(3)]


def fx_material(tex, color, strength, additive, sheet=False):
    m = bpy.data.materials.new("fx_" + tex); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); m.surface_render_method = 'BLENDED'
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = image(os.path.join(FXT, tex + ".png")); oi = nt.nodes.new("ShaderNodeObjectInfo")
    if sheet:
        uv = nt.nodes.new("ShaderNodeUVMap"); mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (0.25, 0.25, 1)
        nt.links.new(uv.outputs[0], mp.inputs[0]); nt.links.new(oi.outputs["Color"], mp.inputs["Location"]); nt.links.new(mp.outputs[0], t.inputs[0])
    mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; mx.inputs[7].default_value = lin(color); nt.links.new(t.outputs[0], mx.inputs[6])
    al = nt.nodes.new("ShaderNodeMath"); al.operation = 'MULTIPLY'; nt.links.new(t.outputs[1], al.inputs[0]); nt.links.new(oi.outputs["Alpha"], al.inputs[1])
    em = nt.nodes.new("ShaderNodeEmission"); nt.links.new(mx.outputs[2], em.inputs[0]); tp = nt.nodes.new("ShaderNodeBsdfTransparent"); out_ = nt.nodes.new("ShaderNodeOutputMaterial")
    if additive:
        st = nt.nodes.new("ShaderNodeMath"); st.operation = 'MULTIPLY'; st.inputs[1].default_value = strength; nt.links.new(al.outputs[0], st.inputs[0]); nt.links.new(st.outputs[0], em.inputs[1])
        sh = nt.nodes.new("ShaderNodeAddShader"); nt.links.new(em.outputs[0], sh.inputs[0]); nt.links.new(tp.outputs[0], sh.inputs[1])
    else:
        em.inputs[1].default_value = strength; sh = nt.nodes.new("ShaderNodeMixShader"); nt.links.new(al.outputs[0], sh.inputs[0]); nt.links.new(tp.outputs[0], sh.inputs[1]); nt.links.new(em.outputs[0], sh.inputs[2])
    nt.links.new(sh.outputs[0], out_.inputs[0]); return m


def quad(mat, pivot_bottom=False):
    me = bpy.data.meshes.new("q"); y0 = 0 if pivot_bottom else -0.5
    me.from_pydata([(-.5, y0, 0), (.5, y0, 0), (.5, y0 + 1, 0), (-.5, y0 + 1, 0)], [], [(0, 1, 2, 3)]); uv = me.uv_layers.new(name="UVMap")
    for i, u in enumerate(((0, 0), (1, 0), (1, 1), (0, 1))): uv.data[i].uv = u
    me.materials.append(mat); return me


def card(me, pos, size, alpha=1.0, rot=0.0):
    o = bpy.data.objects.new("fx", me); scene.collection.objects.link(o); o.location = pos; o.scale = (size, size, size) if not isinstance(size, tuple) else (*size, 1)
    o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (cam_m @ Matrix.Rotation(rot, 3, 'Z')).to_quaternion(); o.color = (1, 1, 1, alpha); o.visible_shadow = False; return o


def beam(me, a, b, w, alpha):
    """Quad stretched from a to b, rolled toward the camera (top of the texture at a)."""
    ax = (a - b); L_ = ax.length; y_ = ax / L_; z_ = -(view_b - y_ * view_b.dot(y_)).normalized(); x_ = y_.cross(z_)
    o = card(me, (a + b) / 2, (w, L_), alpha); o.rotation_quaternion = Matrix((x_, y_, z_)).transposed().to_quaternion(); return o


wind_b = Vector((-WIND["dir"][0], -WIND["dir"][1], 0)); ANIM = []
if "--nofx" not in argv:
    sun_dir = U2B(fwd_u); sc_col = ENV["sunColor"]
    mist_q = quad(fx_material("mist", [ENV["fog"][i] * 0.6 + amb[i] * 0.4 for i in range(3)], 1.0, False))
    for m_ in LAYOUT["mist"]:
        o = card(mist_q, U2B(m_["p"]), (m_["s"] * 1.7, m_["s"] * 0.55), m_["a"]); p0 = o.location.copy(); ph = rq.random() * 9
        ANIM.append(lambda t, o=o, p0=p0, ph=ph: setattr(o, "location", p0 + wind_b * (math.sin(t * 0.12 + ph) * 2.5)))
    shaft_q = quad(fx_material("shaft", sc_col, 1.0, True))
    for s_ in LAYOUT["shafts"]:
        top = U2B(s_["p"]); o = beam(shaft_q, top, top + sun_dir * s_["len"], s_["w"], s_["a"] * (1.0 if MODE == "day" else 0.25)); a0 = o.color[3]; ph = rq.random() * 9
        ANIM.append(lambda t, o=o, a0=a0, ph=ph: setattr(o, "color", (1, 1, 1, a0 * (0.75 + 0.25 * math.sin(t * 0.7 + ph)))))
    # locomotive: chimney smoke, steam at the cylinders, headlights with beams
    lp, lt = ev12(tr["stop"] - consist[0][1] / 2); fw = U2B((lt.x, 0, lt.z)).normalized(); loco = U2B((lp.x, 0.45, lp.z)); sideb = Vector((-fw.y, fw.x, 0))
    smoke_q = quad(fx_material("smoke_soft", [0.30 * c + 0.03 for c in amb], 1.0, False)); steam_q = quad(fx_material("smoke_soft", amb, 1.0, False)); fsmoke_q = quad(fx_material("smoke_soft", [0.14 * c for c in amb], 1.0, False))
    def plume(me, src, n, life, rise, drift, s0, s1, a0, spread=0.2):
        for k in range(n):
            o = card(me, src, s0); q_ = [rq.uniform(-1, 1) for _ in range(4)]
            def f(t, o=o, k=k, q_=q_):
                u = ((t / life) + k / n) % 1.0; o.location = src + Vector((q_[0], q_[1], q_[2])) * spread * (0.4 + 3 * u) + Vector((0, 0, rise * u * (1.25 - 0.4 * u))) + wind_b * drift * u ** 1.4
                s = s0 + (s1 - s0) * u ** 0.8; o.scale = (s, s, s); o.color = (1, 1, 1, a0 * min(1, u * 9) * (1 - u) ** 1.3)
                o.rotation_quaternion = (cam_m @ Matrix.Rotation(q_[3] * (3 + 1.2 * u), 3, 'Z')).to_quaternion()
            ANIM.append(f)
    plume(smoke_q, loco + fw * 4.1 + Vector((0, 0, 4.6)), 70, 6.0, 6.5, 8.5, 1.2, 5.2, 1.0, 0.25)
    for sgn in (-1, 1): plume(steam_q, loco + fw * 4.75 + sideb * 1.4 * sgn + Vector((0, 0, 0.75)), 9, 2.2, 0.9, 1.4, 0.35, 1.9, 0.4)
    beam_q = quad(fx_material("shaft", (1.0, 0.8, 0.5), 1.0, True))
    for (h_, w_, e_) in ((3.93, 5.5, 2600), (2.55, 3.2, 500)):
        src = loco + fw * 5.35 + Vector((0, 0, h_)); sd = bpy.data.lights.new("head", 'SPOT'); sd.energy = e_ * (1.0 if MODE == "day" else 1.5); sd.color = (1, 0.78, 0.48); sd.spot_size = math.radians(52); sd.spot_blend = 0.7
        so_ = bpy.data.objects.new("head", sd); so_.location = src; so_.rotation_euler = (fw + Vector((0, 0, -0.22))).to_track_quat('-Z', 'Y').to_euler(); scene.collection.objects.link(so_)
        beam(beam_q, src, src + (fw + Vector((0, 0, -0.2))) * 11, w_, 0.28 if MODE == "day" else 0.4)
        card(quad(fx_material("mist", (1.0, 0.75, 0.42), 1.0, True)), src - view_b * 0.4, 1.5, 0.8 if MODE == "day" else 1.2)
    # burning barrels
    flame_q = quad(fx_material("flame_sheet", (1.0, 0.72, 0.16), 2.4, False, sheet=True), True); spark_q = quad(fx_material("mist", (1.0, 0.45, 0.12), 14.0, True)); glow_q = quad(fx_material("mist", (1.0, 0.42, 0.12), 1.0, True))
    for f_ in LAYOUT["fires"]:
        fb = U2B(f_["p"])
        for k in range(5):
            o = card(flame_q, fb + Vector((rq.uniform(-.2, .2), rq.uniform(-.2, .2), -0.12)), (rq.uniform(0.75, 1.05), rq.uniform(1.0, 1.6))); ph = rq.randrange(16)
            def f(t, o=o, ph=ph): k_ = (int(t * 18) + ph) % 16; o.color = (0.25 * (k_ % 4), 0.75 - 0.25 * (k_ // 4), 0, 0.9)
            ANIM.append(f)
        card(glow_q, fb + Vector((0, 0, 0.5)), 5.0, 0.35); plume(fsmoke_q, fb + Vector((0, 0, 0.9)), 12, 4.0, 4.0, 3.5, 0.5, 2.6, 0.5)
        plume(spark_q, fb + Vector((0, 0, 0.3)), 16, 1.7, 2.8, 1.5, 0.07, 0.03, 1.0, 0.3)
    # dust motes and wind-blown leaves around the play area
    mote_q = quad(fx_material("mist", sc_col, 2.2 if MODE == "day" else 0.6, True)); leaf_q = quad(fx_material("leaf", [c * 1.1 for c in amb], 1.0, False))
    ctr = U2B((focus.x, 0, focus.z))
    def blow(me, n, smin, smax, speed, alpha, zmax, tumble):
        for k in range(n):
            o = card(me, ctr, rq.uniform(smin, smax), alpha); b0 = Vector((rq.uniform(-16, 16), rq.uniform(-16, 16), rq.uniform(0.3, zmax))); v = speed * rq.uniform(0.6, 1.3); ph = rq.random() * 20
            def f(t, o=o, b0=b0, v=v, ph=ph):
                q2 = b0 + wind_b * v * t; x = (q2.x + 16) % 32 - 16; y = (q2.y + 16) % 32 - 16
                o.location = ctr + Vector((x, y, b0.z + 0.35 * math.sin(t * 1.3 + ph)))
                if tumble: o.rotation_quaternion = Euler((t * 2.6 + ph, t * 3.4 + ph, ph)).to_quaternion()
            ANIM.append(f)
    blow(mote_q, 260, 0.03, 0.07, 0.7, 0.6, 5, False); blow(leaf_q, 46, 0.16, 0.28, 2.6, 1.0, 4, True)


def animate(t):
    for f in ANIM: f(t)
    for L_, e0 in FIRE_LIGHTS: L_.energy = e0 * (0.85 + 0.25 * math.sin(t * 13) * math.sin(t * 7.7 + 1))
    for e, p0, yw in WALKERS: e.location = p0 + U2B((math.sin(math.radians(yw)), 0, math.cos(math.radians(yw)))) * 0.55 * (t % 60 - 2)


# compositor (Blender 5 node-group API): linear fog from the mist pass, contrast, saturation, split tone, bloom
scene.view_layers[0].use_pass_mist = True
tree = bpy.data.node_groups.new("comp", "CompositorNodeTree")
scene.compositing_node_group = tree
nodes, links = tree.nodes, tree.links
rl = nodes.new("CompositorNodeRLayers")
def mixrgb(a, b_col, fac_socket=None, fac=1.0, mode='MIX'):
    m = nodes.new("ShaderNodeMix"); m.data_type = 'RGBA'; m.blend_type = mode
    if fac_socket is not None: links.new(fac_socket, m.inputs[0])
    else: m.inputs[0].default_value = fac
    links.new(a, m.inputs[6])
    if isinstance(b_col, (tuple, list)): m.inputs[7].default_value = b_col
    else: links.new(b_col, m.inputs[7])
    return m.outputs[2]
last = rl.outputs["Image"] if "--nofog" in argv else mixrgb(rl.outputs["Image"], lin(ENV["fog"]), fac_socket=rl.outputs["Mist"])
bc = nodes.new("CompositorNodeBrightContrast"); links.new(last, bc.inputs["Image"])
bc.inputs["Contrast"].default_value = ENV["contrast"] * 0.6; last = bc.outputs[0]
hs = nodes.new("CompositorNodeHueSat"); links.new(last, hs.inputs["Image"])
hs.inputs["Saturation"].default_value = 1 + ENV["saturation"] / 100; last = hs.outputs[0]
cb = nodes.new("CompositorNodeColorBalance"); links.new(last, cb.inputs["Image"])
try:
    cb.inputs["Type"].default_value = 'Lift/Gamma/Gain'
except Exception: pass
lifts = [i for i in cb.inputs if i.name == "Lift" and i.type == 'RGBA']
gains = [i for i in cb.inputs if i.name == "Gain" and i.type == 'RGBA']
if lifts: lifts[0].default_value = lin([1 + (v - 1) * 0.5 for v in ENV["shadowsTone"]])
if gains: gains[0].default_value = lin(ENV["highlightsTone"])
last = cb.outputs[0]
glare = nodes.new("CompositorNodeGlare"); links.new(last, glare.inputs["Image"])
try: glare.inputs["Type"].default_value = 'Bloom'
except Exception: pass
glare.inputs["Threshold"].default_value = 0.9; glare.inputs["Strength"].default_value = ENV["bloom"] * 0.5
last = glare.outputs["Image"]
vig = nodes.new("CompositorNodeEllipseMask"); vig.inputs["Size"].default_value = (1.25, 1.35)
blur = nodes.new("CompositorNodeBlur") if hasattr(bpy.types, "CompositorNodeBlur") else None
vmask = vig.outputs[0]
if blur is not None:
    links.new(vmask, blur.inputs[0])
    for nm in ("Size",):
        if nm in blur.inputs:
            try: blur.inputs[nm].default_value = (300, 300)
            except Exception: blur.inputs[nm].default_value = 300
    vmask = blur.outputs[0]
mr = nodes.new("ShaderNodeMapRange"); links.new(vmask, mr.inputs[0]); mr.inputs[3].default_value = 1 - ENV["vignette"]; mr.inputs[4].default_value = 1
vm = nodes.new("ShaderNodeMix"); vm.data_type = 'RGBA'; vm.blend_type = 'MIX'      # vignette: fade toward black off-centre
links.new(mr.outputs[0], vm.inputs[0]); vm.inputs[6].default_value = (0, 0, 0, 1); links.new(last, vm.inputs[7])
last = vm.outputs[2]
tree.interface.new_socket("Image", in_out='OUTPUT', socket_type='NodeSocketColor')
out = nodes.new("NodeGroupOutput"); links.new(last, out.inputs[0])

if "--debug-bounds" in argv:
    for o in scene.objects:
        if o.instance_type == 'COLLECTION' and o.instance_collection:
            d = _models.get((o.instance_collection.name[2:], None))
            col, dims = next(v for k, v in _models.items() if v and v[0] == o.instance_collection)
            ext = max(dims) * o.scale[0]
            if ext > 16: print("BIG", o.name, round(ext, 1), tuple(round(v, 1) for v in o.location), tuple(round(v, 2) for v in dims))
clip = next((a[7:] for a in argv if a.startswith("--clip=")), None)   # --clip=first:last renders OUT_####.jpg frames
scene.render.fps = 24
if clip:
    f0, f1 = map(int, clip.split(":")); scene.render.image_settings.file_format = 'JPEG'; scene.render.image_settings.quality = 93
    for fr in range(f0, f1 + 1):
        scene.frame_set(fr); animate(fr / T_FPS); scene.render.filepath = f"{OUT}_{fr:04d}.jpg"; bpy.ops.render.render(write_still=True)
else:
    scene.frame_set(57); animate(57 / T_FPS); scene.render.filepath = OUT; scene.render.image_settings.file_format = 'PNG'
    bpy.ops.render.render(write_still=True)
print("PREVIEW", OUT, "focus", tuple(focus), "objects", len(scene.objects))
