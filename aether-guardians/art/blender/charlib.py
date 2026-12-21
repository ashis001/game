"""Character construction kit for Aether Guardians.

Builds smooth, high-poly characters from bevelled + subdivided primitives, merges them into ONE
skinned mesh (rigid per-bone weights, like real armour plates), rigs them, keys animations and
exports a .glb with every animation as its own clip.

Run inside Blender:  blender -b -P build.py -- <character> [--render]
"""
import bpy, bmesh, math
from mathutils import Vector, Matrix, Euler, Quaternion

D2R = math.pi / 180.0

# ---------------------------------------------------------------- scene

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.fps = 30
    return sc

_MATS = {}

def material(kind):
    """kind: 'metal' | 'suit' | 'glow' — albedo comes from the vertex colours."""
    if kind in _MATS:
        return _MATS[kind]
    m = bpy.data.materials.new(kind)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    ca = nt.nodes.new("ShaderNodeVertexColor")
    ca.layer_name = "Col"
    nt.links.new(ca.outputs["Color"], bsdf.inputs["Base Color"])
    if kind == "metal":
        bsdf.inputs["Metallic"].default_value = 0.75
        bsdf.inputs["Roughness"].default_value = 0.32
    elif kind == "suit":
        bsdf.inputs["Metallic"].default_value = 0.05
        bsdf.inputs["Roughness"].default_value = 0.62
    else:
        nt.links.new(ca.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = 1.6
    _MATS[kind] = m
    return m

# ---------------------------------------------------------------- primitives (bmesh)

def _bm_box(sx, sy, sz):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
    return bm

def _bm_cyl(r1, r2, h, seg=24, cap=True):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=cap, cap_tris=False, segments=seg, radius1=r1, radius2=r2, depth=h)
    return bm

def _bm_sphere(r, seg=24, rings=16):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=r)
    return bm

def _bm_torus(R, r, seg=32, sseg=12):
    bm = bmesh.new()
    rings = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        ring = []
        for j in range(sseg):
            b = 2 * math.pi * j / sseg
            p = Vector(((R + r * math.cos(b)) * math.cos(a), (R + r * math.cos(b)) * math.sin(a), r * math.sin(b)))
            ring.append(bm.verts.new(p))
        rings.append(ring)
    for i in range(seg):
        for j in range(sseg):
            a = rings[i][j]; b = rings[(i + 1) % seg][j]
            c = rings[(i + 1) % seg][(j + 1) % sseg]; d = rings[i][(j + 1) % sseg]
            bm.faces.new((a, b, c, d))
    return bm

def _taper(bm, top_x=1.0, top_y=1.0, bot_x=1.0, bot_y=1.0, shear_y=0.0):
    zs = [v.co.z for v in bm.verts]
    lo, hi = min(zs), max(zs)
    for v in bm.verts:
        t = 0.5 if hi == lo else (v.co.z - lo) / (hi - lo)
        v.co.x *= bot_x + (top_x - bot_x) * t
        v.co.y *= bot_y + (top_y - bot_y) * t
        v.co.y += shear_y * t
    return bm

# ---------------------------------------------------------------- builder

class Char:
    def __init__(self, name):
        self.name = name
        self.parts = []
        self.bones = []      # (name, head, tail, parent)
        self.anims = {}
        self.tri_count = 0
        self.target_tris = 30000

    # ---- rig
    def bone(self, name, head, tail, parent=None):
        self.bones.append((name, Vector(head), Vector(tail), parent))

    def humanoid_rig(self, h=1.0, wide=1.0, legs=True):
        """Standard hero rig. h scales height (1.0 = 1.8 m)."""
        s = h
        w = wide
        self.bone("hips", (0, 0, 0.98 * s), (0, 0, 1.12 * s))
        self.bone("spine", (0, 0, 1.12 * s), (0, 0, 1.30 * s), "hips")
        self.bone("chest", (0, 0, 1.30 * s), (0, 0, 1.52 * s), "spine")
        self.bone("neck", (0, 0, 1.52 * s), (0, 0, 1.60 * s), "chest")
        self.bone("head", (0, 0, 1.60 * s), (0, 0, 1.85 * s), "neck")
        for sd, x in (("L", 1), ("R", -1)):
            self.bone("shoulder." + sd, (0.07 * x * w, 0, 1.47 * s), (0.20 * x * w, 0, 1.47 * s), "chest")
            self.bone("upperarm." + sd, (0.21 * x * w, 0, 1.46 * s), (0.25 * x * w, 0, 1.17 * s), "shoulder." + sd)
            self.bone("forearm." + sd, (0.25 * x * w, 0, 1.17 * s), (0.27 * x * w, -0.02, 0.92 * s), "upperarm." + sd)
            self.bone("hand." + sd, (0.27 * x * w, -0.02, 0.92 * s), (0.28 * x * w, -0.03, 0.80 * s), "forearm." + sd)
            if legs:
                self.bone("thigh." + sd, (0.10 * x * w, 0, 0.96 * s), (0.11 * x * w, 0, 0.52 * s), "hips")
                self.bone("shin." + sd, (0.11 * x * w, 0, 0.52 * s), (0.11 * x * w, 0.02, 0.10 * s), "thigh." + sd)
                self.bone("foot." + sd, (0.11 * x * w, 0.02, 0.10 * s), (0.11 * x * w, -0.14, 0.03 * s), "shin." + sd)

    def bone_head(self, name):
        for b in self.bones:
            if b[0] == name:
                return b[1]
        raise KeyError(name)

    # ---- parts
    def _add(self, bm, bone, color, mat, loc, rot, scale, bevel, subd, smooth):
        me = bpy.data.meshes.new("p")
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new("p", me)
        bpy.context.scene.collection.objects.link(ob)
        if bevel > 0:
            m = ob.modifiers.new("b", "BEVEL")
            m.width = bevel
            m.segments = 2
            m.limit_method = "ANGLE"
        if subd > 0:
            m = ob.modifiers.new("s", "SUBSURF")
            m.levels = subd
            m.render_levels = subd
        if ob.modifiers:
            dg = bpy.context.evaluated_depsgraph_get()
            nm = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
            ob.modifiers.clear()
            ob.data = nm
        me = ob.data
        mtx = Matrix.Translation(Vector(loc)) @ Euler([a * D2R for a in rot], "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal(Vector(scale)).to_4x4()
        me.transform(mtx)
        if smooth:
            me.shade_smooth()
        else:
            me.shade_flat()
        ca = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        c = (color[0], color[1], color[2], 1.0)
        for d in ca.data:
            d.color = c
        me.materials.append(material(mat))
        vg = ob.vertex_groups.new(name=bone)
        vg.add(list(range(len(me.vertices))), 1.0, "REPLACE")
        self.tri_count += sum(len(p.vertices) - 2 for p in me.polygons)
        self.parts.append(ob)
        return ob

    def box(self, bone, size, loc, rot=(0, 0, 0), color=(0.5, 0.5, 0.5), mat="metal", bevel=0.02, subd=2, taper=None, smooth=True):
        bm = _bm_box(*size)
        if taper:
            _taper(bm, *taper)
        return self._add(bm, bone, color, mat, loc, rot, (1, 1, 1), bevel, subd, smooth)

    def cyl(self, bone, r1, r2, h, loc, rot=(0, 0, 0), color=(0.5, 0.5, 0.5), mat="metal", seg=24, bevel=0.0, subd=1, smooth=True, scale=(1, 1, 1)):
        return self._add(_bm_cyl(r1, r2, h, seg), bone, color, mat, loc, rot, scale, bevel, subd, smooth)

    def ball(self, bone, r, loc, scale=(1, 1, 1), rot=(0, 0, 0), color=(0.5, 0.5, 0.5), mat="metal", seg=24, rings=14, subd=1, smooth=True):
        return self._add(_bm_sphere(r, seg, rings), bone, color, mat, loc, rot, scale, 0.0, subd, smooth)

    def ring(self, bone, R, r, loc, rot=(0, 0, 0), color=(0.5, 0.5, 0.5), mat="metal", seg=40, sseg=10, scale=(1, 1, 1)):
        return self._add(_bm_torus(R, r, seg, sseg), bone, color, mat, loc, rot, scale, 0.0, 0, True)

    def gem(self, bone, r, h, loc, rot=(0, 0, 0), color=(0.3, 0.9, 1.0), mat="glow", seg=6, scale=(1, 1, 1)):
        """Faceted crystal: double cone, flat shaded."""
        bm = bmesh.new()
        ring = [bm.verts.new((r * math.cos(2 * math.pi * i / seg), r * math.sin(2 * math.pi * i / seg), 0)) for i in range(seg)]
        top = bm.verts.new((0, 0, h * 0.65)); bot = bm.verts.new((0, 0, -h * 0.35))
        for i in range(seg):
            a, b = ring[i], ring[(i + 1) % seg]
            bm.faces.new((a, b, top)); bm.faces.new((b, a, bot))
        return self._add(bm, bone, color, mat, loc, rot, scale, 0.0, 0, False)

    def limb(self, bone, a, b, r1, r2, color, mat="suit", seg=20, subd=1):
        """Tapered capsule-ish segment from point a to point b."""
        a = Vector(a); b = Vector(b)
        d = b - a
        L = d.length
        bm = _bm_cyl(r1, r2, L, seg)
        # round the ends a little
        for v in bm.verts:
            if abs(v.co.z) > L * 0.49:
                v.co.x *= 0.82; v.co.y *= 0.82
        q = Vector((0, 0, 1)).rotation_difference(d.normalized())
        ob = self._add(bm, bone, color, mat, (0, 0, 0), (0, 0, 0), (1, 1, 1), 0.0, subd, True)
        mtx = Matrix.Translation((a + b) * 0.5) @ q.to_matrix().to_4x4()
        ob.data.transform(mtx)
        return ob

    def mirror(self, fn, *args, **kw):
        """Call a part function for both sides. Any 'bone' ending in .L gets .R, loc/rot x mirrored."""
        fn(*args, **kw)
        args = list(args)
        args[0] = args[0].replace(".L", ".R")
        def mx(v):
            return (-v[0], v[1], v[2])
        if "loc" in kw:
            kw["loc"] = mx(kw["loc"])
        if "rot" in kw:
            r = kw["rot"]; kw["rot"] = (r[0], -r[1], -r[2])
        if "a" in kw:
            kw["a"] = mx(kw["a"]); kw["b"] = mx(kw["b"])
        fn(*args, **kw)

    # ---- animation
    def anim(self, name, keys, loop=False):
        """keys: list of (frame, {bone: (rx, ry, rz) [, ...]}, {bone: (x,y,z) loc offsets}) — rotations in degrees about
        armature axes (X = right, Y = back, Z = up). Bones missing from a key are at rest."""
        self.anims[name] = (keys, loop)

    # ---- assemble
    def build(self, out_path):
        sc = bpy.context.scene
        arm_d = bpy.data.armatures.new(self.name + "_rig")
        arm = bpy.data.objects.new("Armature", arm_d)
        sc.collection.objects.link(arm)
        bpy.context.view_layer.objects.active = arm
        arm.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        for n, h, t, p in self.bones:
            eb = arm_d.edit_bones.new(n)
            eb.head = h; eb.tail = t; eb.roll = 0.0
            if p:
                eb.parent = arm_d.edit_bones[p]
                eb.use_connect = False
        bpy.ops.object.mode_set(mode="OBJECT")

        # merge parts into one mesh
        bpy.ops.object.select_all(action="DESELECT")
        for p in self.parts:
            p.select_set(True)
        body = self.parts[0]
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.join()
        body.name = self.name
        body.data.name = self.name
        if self.tri_count > self.target_tris:
            dm = body.modifiers.new("dec", "DECIMATE")
            dm.ratio = self.target_tris / self.tri_count
            dm.use_collapse_triangulate = True
            dg = bpy.context.evaluated_depsgraph_get()
            nm = bpy.data.meshes.new_from_object(body.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
            body.modifiers.clear()
            body.data = nm
        self.final_tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
        # weld coincident verts only inside the same bone group would be ideal; skip — rigid parts
        mod = body.modifiers.new("Armature", "ARMATURE")
        mod.object = arm
        body.parent = arm

        # animations
        arm.animation_data_create()
        rest = {b.name: b.matrix_local.to_3x3() for b in arm_d.bones}
        for name, (keys, loop) in self.anims.items():
            act = bpy.data.actions.new(name)
            act.use_fake_user = True
            arm.animation_data.action = act
            for pb in arm.pose.bones:
                pb.rotation_mode = "QUATERNION"
            for frame, rots, *rest_args in keys:
                locs = rest_args[0] if rest_args else {}
                for pb in arm.pose.bones:
                    r = rots.get(pb.name, (0, 0, 0))
                    M = rest[pb.name]
                    R = Euler((r[0] * D2R, r[1] * D2R, r[2] * D2R), "XYZ").to_matrix()
                    q = (M.inverted() @ R @ M).to_quaternion()
                    pb.rotation_quaternion = q
                    pb.keyframe_insert("rotation_quaternion", frame=frame)
                    lw = Vector(locs.get(pb.name, (0, 0, 0)))
                    pb.location = M.inverted() @ lw
                    pb.keyframe_insert("location", frame=frame)
            arm.animation_data.action = None
        idle = bpy.data.actions.get("idle")
        if idle:
            arm.animation_data.action = idle
        print("TRIS", self.name, self.tri_count, "->", self.final_tris, "bones", len(self.bones), "anims", list(self.anims.keys()))
        bpy.ops.object.select_all(action="SELECT")
        bpy.ops.export_scene.gltf(filepath=out_path, export_format="GLB", export_animations=True,
                                  export_animation_mode="ACTIONS", export_skins=True, export_yup=True,
                                  export_apply=False, export_vertex_color="ACTIVE", export_all_vertex_colors=False,
                                  export_force_sampling=True, export_frame_step=1)
        return arm, body

    def build_static(self, out_path):
        """No rig: every distinct 'bone' name becomes its own mesh object (e.g. rotating rings)."""
        groups = {}
        for p in self.parts:
            groups.setdefault(p.vertex_groups[0].name, []).append(p)
        for gname, obs in groups.items():
            bpy.ops.object.select_all(action="DESELECT")
            for o in obs:
                o.vertex_groups.clear()
                o.select_set(True)
            bpy.context.view_layer.objects.active = obs[0]
            if len(obs) > 1:
                bpy.ops.object.join()
            o = bpy.context.view_layer.objects.active
            o.name = gname
            o.data.name = gname
            n = sum(len(p.vertices) - 2 for p in o.data.polygons)
            if n > self.target_tris and gname not in ("core",):
                dm = o.modifiers.new("dec", "DECIMATE"); dm.ratio = self.target_tris / n
                dg = bpy.context.evaluated_depsgraph_get()
                nm = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
                o.modifiers.clear(); o.data = nm
        print("STATIC", self.name, self.tri_count, list(groups.keys()))
        bpy.ops.object.select_all(action="SELECT")
        bpy.ops.export_scene.gltf(filepath=out_path, export_format="GLB", export_animations=False, export_yup=True,
                                  export_vertex_color="ACTIVE", export_all_vertex_colors=False)

# ---------------------------------------------------------------- preview render

def render_sheet(arm, body, path, frame_action="idle", frame=1):
    sc = bpy.context.scene
    if frame_action and bpy.data.actions.get(frame_action):
        arm.animation_data.action = bpy.data.actions[frame_action]
    sc.frame_set(frame)
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 640
    sc.render.resolution_y = 760
    sc.render.film_transparent = False
    if sc.camera:
        cam = sc.camera
        return _shoot(sc, cam, path)
    w = bpy.data.worlds.new("w"); sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.06, 0.07, 0.1, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    for n, rot, e in (("key", (50, 0, 35), 4.0), ("fill", (60, 0, -120), 1.2), ("rim", (20, 0, 180), 3.0)):
        ld = bpy.data.lights.new(n, "SUN"); ld.energy = e
        lo = bpy.data.objects.new(n, ld); sc.collection.objects.link(lo)
        lo.rotation_euler = Euler([a * D2R for a in rot])
    cd = bpy.data.cameras.new("cam"); cd.lens = 60
    cam = bpy.data.objects.new("cam", cd); sc.collection.objects.link(cam); sc.camera = cam
    return _shoot(sc, cam, path)

def _shoot(sc, cam, path):
    shots = []
    for i, ang in enumerate((0, 35, 90, 180)):
        a = ang * D2R
        dist = 4.2
        cam.location = Vector((math.sin(a) * -dist * -1, -math.cos(a) * dist, 1.15))
        cam.rotation_euler = Euler((88 * D2R, 0, a))
        p = path.replace(".png", "_%d.png" % i)
        sc.render.filepath = p
        bpy.ops.render.render(write_still=True)
        shots.append(p)
    return shots

def render_portrait(arm, body, path, h=1.55, size=256, act="idle"):
    sc = bpy.context.scene
    if bpy.data.actions.get(act):
        arm.animation_data.action = bpy.data.actions[act]
    sc.frame_set(1)
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = size; sc.render.resolution_y = size
    sc.render.film_transparent = True
    w = bpy.data.worlds.new("w"); sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.3, 0.4, 0.55, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
    for n, rot, e, col in (("key", (55, 0, 40), 4.5, (1, 0.95, 0.9)), ("rim", (15, 0, 200), 6.0, (0.5, 0.8, 1.0)), ("fill", (70, 0, -60), 1.0, (1, 1, 1))):
        ld = bpy.data.lights.new(n, "SUN"); ld.energy = e; ld.color = col
        lo = bpy.data.objects.new(n, ld); sc.collection.objects.link(lo)
        lo.rotation_euler = Euler([a * D2R for a in rot])
    cd = bpy.data.cameras.new("pc"); cd.lens = 85
    cam = bpy.data.objects.new("pc", cd); sc.collection.objects.link(cam); sc.camera = cam
    a = -18 * D2R
    dist = 2.6 if h > 1.8 else 2.2
    cam.location = Vector((math.sin(a) * dist, -math.cos(a) * dist, 1.72))
    cam.rotation_euler = Euler((86 * D2R, 0, a))
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
