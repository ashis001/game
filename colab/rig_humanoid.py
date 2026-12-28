"""Auto-rig an AI-made humanoid GLB in Blender and add Idle + Walk animations.

    blender -b --python rig_humanoid.py -- in.glb out_rigged.glb [preview_prefix]

How it works:
  1. Measures the mesh: crotch (where the legs join), neck (narrowest slice in
     the upper body), hands (widest points at arm height), knees/ankles from
     leg slices. Works for A-pose or arms-down characters standing upright.
  2. Builds a 17-bone humanoid skeleton (Unity-style names).
  3. Weights: AI meshes are messy (holes, loose bits), so Blender's automatic
     weights run on a clean voxel copy and are then copied to the real mesh.
  4. Adds two looping actions, Idle and Walk, and exports a GLB.
"""
import bpy, bmesh, sys, math
import numpy as np
from mathutils import Vector, Quaternion, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, DST = argv[0], argv[1]
PREVIEW = argv[2] if len(argv) > 2 else None

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
bpy.ops.object.select_all(action="DESELECT")
for o in meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
body = bpy.context.view_layer.objects.active
bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(bpy.context.scene.objects):
    if o != body:
        bpy.data.objects.remove(o, do_unlink=True)
body.name = "Body"

V = np.array([v.co[:] for v in body.data.vertices])
_h = V[:, 2].max() - V[:, 2].min()
_f = lambda a, b: V[(V[:, 2] >= V[:, 2].min() + a * _h) & (V[:, 2] < V[:, 2].min() + b * _h), 1].mean()
if _f(0.0, 0.035) - _f(0.09, 0.14) > 0:  # toes point to +Y: turn around
    body.data.transform(Matrix.Rotation(math.pi, 4, "Z")); body.data.update()
    V = np.array([v.co[:] for v in body.data.vertices])
    print("RIG_TURNED model to face -Y")
zmin, zmax = V[:, 2].min(), V[:, 2].max()
H = zmax - zmin
cx = (V[:, 0].min() + V[:, 0].max()) / 2
cy = np.median(V[:, 1])
Z = lambda f: zmin + f * H


def slab(f0, f1):
    m = (V[:, 2] >= Z(f0)) & (V[:, 2] < Z(f1))
    return V[m]


# crotch: lowest height where the middle column (|x-cx| small) is filled
crotch_f = 0.45
for f in np.arange(0.25, 0.65, 0.005):
    s = slab(f, f + 0.01)
    if len(s) and (np.abs(s[:, 0] - cx) < 0.012 * H).sum() > 3:
        crotch_f = f
        break

# neck: narrowest torso slice between 0.62H and 0.92H (measured near the centre only)
best, neck_f = 1e9, 0.82
for f in np.arange(0.62, 0.93, 0.005):
    s = slab(f, f + 0.01)
    s = s[np.abs(s[:, 0] - cx) < 0.12 * H]
    if len(s) < 5:
        continue
    w = np.percentile(s[:, 0], 95) - np.percentile(s[:, 0], 5)
    if w < best:
        best, neck_f = w, f
neck_z = Z(neck_f)
hip_z = Z(crotch_f) + 0.04 * H
shoulder_z = neck_z - 0.045 * H

# shoulder half-width: width of torso just below the shoulders
t = slab(neck_f - 0.10, neck_f - 0.07)
t = t[np.abs(t[:, 0] - cx) < 0.15 * H]
sh_half = max((np.percentile(t[:, 0], 97) - np.percentile(t[:, 0], 3)) / 2 * 0.8, 0.06 * H)


def leg_point(f, side):
    s = slab(f - 0.01, f + 0.01)
    s = s[(s[:, 0] - cx) * side > 0.005 * H]
    if len(s) < 3:
        return Vector((cx + side * 0.06 * H, cy, Z(f)))
    return Vector((np.median(s[:, 0]), np.median(s[:, 1]), Z(f)))


def hand_point(side):
    s = V[(V[:, 2] > Z(crotch_f - 0.15)) & (V[:, 2] < shoulder_z - 0.05 * H) & ((V[:, 0] - cx) * side > 0)]
    i = np.argmax((s[:, 0] - cx) * side)
    tip = s[i]
    near = s[np.linalg.norm(s - tip, axis=1) < 0.06 * H]
    c = near.mean(0)
    return Vector(c)


arm = bpy.data.armatures.new("Rig")
rig = bpy.data.objects.new("Armature", arm)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="EDIT")
eb = arm.edit_bones


def bone(name, head, tail, parent=None, connect=False):
    b = eb.new(name)
    b.head, b.tail = Vector(head), Vector(tail)
    if parent:
        b.parent = eb[parent]
        b.use_connect = connect
    return b


C = lambda z: Vector((cx, cy, z))
bone("Hips", C(hip_z), C(hip_z + 0.08 * H))
bone("Spine", C(hip_z + 0.08 * H), C(hip_z + 0.18 * H), "Hips", True)
bone("Chest", C(hip_z + 0.18 * H), C(neck_z - 0.01 * H), "Spine", True)
bone("Neck", C(neck_z - 0.01 * H), C(neck_z + 0.04 * H), "Chest", True)
bone("Head", C(neck_z + 0.04 * H), C(zmax), "Neck", True)
for side, sfx in ((1, "L"), (-1, "R")):
    # facing -Y, the character's left is +X
    sh = Vector((cx + side * sh_half, cy, shoulder_z))
    hand = hand_point(side)
    wrist = sh + (hand - sh) * 0.88
    elbow = sh + (wrist - sh) * 0.5 + Vector((0, 0.01 * H, 0))
    bone(f"Shoulder.{sfx}", C(neck_z - 0.03 * H), sh, "Chest")
    bone(f"UpperArm.{sfx}", sh, elbow, f"Shoulder.{sfx}", True)
    bone(f"LowerArm.{sfx}", elbow, wrist, f"UpperArm.{sfx}", True)
    bone(f"Hand.{sfx}", wrist, wrist + (wrist - elbow).normalized() * 0.06 * H, f"LowerArm.{sfx}", True)
    hipj = leg_point(crotch_f - 0.02, side); hipj.z = hip_z
    knee = leg_point(crotch_f * 0.52, side)
    ankle = leg_point(0.06, side)
    toe = Vector((ankle.x, ankle.y - 0.07 * H, Z(0.015)))
    bone(f"UpperLeg.{sfx}", hipj, knee, "Hips")
    bone(f"LowerLeg.{sfx}", knee, ankle, f"UpperLeg.{sfx}", True)
    bone(f"Foot.{sfx}", ankle, toe, f"LowerLeg.{sfx}", True)
bpy.ops.object.mode_set(mode="OBJECT")
print("RIG_MEASURE crotch=%.3f neck=%.3f shoulder_half=%.3f H=%.3f" % (crotch_f, neck_f, sh_half / H, H))

# --- weights via a clean voxel proxy ---
proxy = body.copy(); proxy.data = body.data.copy(); proxy.name = "Proxy"
bpy.context.collection.objects.link(proxy)
for m in list(proxy.modifiers):
    proxy.modifiers.remove(m)
rm = proxy.modifiers.new("vox", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = H / 140
bpy.ops.object.select_all(action="DESELECT")
proxy.select_set(True); bpy.context.view_layer.objects.active = proxy
bpy.ops.object.modifier_apply(modifier="vox")
bpy.ops.object.select_all(action="DESELECT")
# AI meshes leave inner shells and loose bits: keep only the biggest piece
bm = bmesh.new(); bm.from_mesh(proxy.data)
seen, islands = set(), []
for v0 in bm.verts:
    if v0.index in seen:
        continue
    stack, isl = [v0], []
    seen.add(v0.index)
    while stack:
        v = stack.pop(); isl.append(v)
        for e in v.link_edges:
            o = e.other_vert(v)
            if o.index not in seen:
                seen.add(o.index); stack.append(o)
    islands.append(isl)
islands.sort(key=len, reverse=True)
print("PROXY_ISLANDS", len(islands), [len(i) for i in islands[:4]])
bmesh.ops.delete(bm, geom=[v for i in islands[1:] if len(i) < 300 for v in i], context="VERTS")
bm.to_mesh(proxy.data); bm.free()
# heat weighting is far more reliable on a bigger model
S10 = Matrix.Scale(10, 4)
proxy.data.transform(S10); rig.data.transform(S10)
bpy.ops.object.select_all(action="DESELECT")
proxy.select_set(True); rig.select_set(True); bpy.context.view_layer.objects.active = rig
bpy.ops.object.parent_set(type="ARMATURE_AUTO")
proxy.data.transform(S10.inverted()); rig.data.transform(S10.inverted())
ok = sum(1 for v in proxy.data.vertices if len(v.groups)) / max(1, len(proxy.data.vertices))
print("PROXY_WEIGHTED_FRACTION %.3f" % ok)

for vg in proxy.vertex_groups:
    body.vertex_groups.new(name=vg.name)
dt = body.modifiers.new("dt", "DATA_TRANSFER")
dt.object = proxy; dt.use_vert_data = True
dt.data_types_verts = {"VGROUP_WEIGHTS"}
dt.vert_mapping = "POLYINTERP_NEAREST"
dt.layers_vgroup_select_src = "ALL"; dt.layers_vgroup_select_dst = "NAME"
bpy.ops.object.select_all(action="DESELECT")
body.select_set(True); bpy.context.view_layer.objects.active = body
bpy.ops.object.modifier_apply(modifier="dt")
bpy.data.objects.remove(proxy, do_unlink=True)

# clean-up: arms may only pull what is close to them, legs only their own side
P = np.array([v.co[:] for v in body.data.vertices])


def seg_dist(name):
    b = rig.data.bones[name]; a0 = np.array(b.head_local); ab = np.array(b.tail_local) - a0
    t = np.clip((P - a0) @ ab / (ab @ ab), 0, 1)
    return np.linalg.norm(P - (a0 + t[:, None] * ab), axis=1)


groups = {g.index: g for g in body.vertex_groups}
allow = {}
for sfx, side in (("L", 1), ("R", -1)):
    for n, r in (("UpperArm", 0.085), ("LowerArm", 0.065), ("Hand", 0.06)):
        allow[n + "." + sfx] = seg_dist(n + "." + sfx) < r * H
    for n in ("UpperLeg", "LowerLeg", "Foot"):
        allow[n + "." + sfx] = (P[:, 0] - cx) * side > -0.004 * H
hips = body.vertex_groups["Hips"]
for v in body.data.vertices:
    for g in list(v.groups):
        n = groups[g.group].name
        if n in allow and not allow[n][v.index]:
            groups[g.group].remove([v.index])
    if sum(g.weight for g in v.groups) < 0.05:
        # nothing left: give it to the nearest leg bone below the hips, else the hips
        if v.co.z < hip_z - 0.08 * H:
            sfx = "L" if v.co.x > cx else "R"
            n = "LowerLeg" if v.co.z < rig.data.bones["LowerLeg." + sfx].head_local.z else "UpperLeg"
            body.vertex_groups[n + "." + sfx].add([v.index], 1.0, "REPLACE")
        else:
            hips.add([v.index], 1.0, "REPLACE")
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
body.parent = rig
am = body.modifiers.new("Armature", "ARMATURE"); am.object = rig

# --- animations ---
pb = rig.pose.bones
for p in pb:
    p.rotation_mode = "QUATERNION"


def rot(name, world_axis, deg):
    b = rig.data.bones[name]
    ax = (b.matrix_local.to_3x3().inverted() @ Vector(world_axis)).normalized()
    pb[name].rotation_quaternion = Quaternion(ax, math.radians(deg))


def key_all(frame):
    for p in pb:
        p.keyframe_insert("rotation_quaternion", frame=frame)
        p.keyframe_insert("location", frame=frame)


def reset():
    for p in pb:
        p.rotation_quaternion = (1, 0, 0, 0); p.location = (0, 0, 0)


rig.animation_data_create()
X = (1, 0, 0); Y = (0, 1, 0); Zax = (0, 0, 1)

# arms hang a bit lower than an A-pose in both actions
def arm_drop(sfx):
    b = rig.data.bones["UpperArm." + sfx]; d = rig.data.bones["Hand." + sfx].head_local - b.head_local
    return max(0.0, math.degrees(math.atan2(abs(d.x), -d.z)) - 16)


DROP_L, DROP_R = arm_drop("L"), arm_drop("R")


def arms_down(extra=0.0):
    rot("UpperArm.L", Y, DROP_L + extra); rot("UpperArm.R", Y, -DROP_R - extra)

idle = bpy.data.actions.new("Idle"); rig.animation_data.action = idle
for f, s in ((1, 0), (25, 1), (49, 0)):
    reset(); arms_down(3 * s)
    rot("Chest", X, -2 * s); rot("Head", X, 2 * s)
    rot("LowerArm.L", X, -6 - 3 * s); rot("LowerArm.R", X, -6 - 3 * s)
    pb["Hips"].location = (0, 0, 0)
    key_all(f)

walk = bpy.data.actions.new("Walk"); rig.animation_data.action = walk
N = 32
for i in range(0, N + 1, 2):
    ph = 2 * math.pi * i / N
    sw = math.sin(ph)
    reset(); arms_down()
    # left leg goes forward when sw > 0; the knee bends while that leg swings forward
    rot("UpperLeg.L", X, -26 * sw); rot("UpperLeg.R", X, 26 * sw)
    rot("LowerLeg.L", X, 38 * max(0, math.cos(ph)) + 4)
    rot("LowerLeg.R", X, 38 * max(0, -math.cos(ph)) + 4)
    rot("Foot.L", X, -8 * sw); rot("Foot.R", X, 8 * sw)
    # arms swing opposite to the legs, on top of the lowered pose
    for sfx, sgn, drop in (("L", 1, DROP_L), ("R", -1, DROP_R)):
        b = rig.data.bones["UpperArm." + sfx]; inv = b.matrix_local.to_3x3().inverted()
        q_down = Quaternion((inv @ Vector(Y)).normalized(), math.radians(sgn * drop))
        q_swing = Quaternion((inv @ Vector(X)).normalized(), math.radians(sgn * 22 * sw))
        pb["UpperArm." + sfx].rotation_quaternion = q_swing @ q_down
    rot("LowerArm.L", X, -15); rot("LowerArm.R", X, -15)
    rot("Spine", Zax, 5 * sw); rot("Chest", Zax, -8 * sw)
    pb["Hips"].location = (0, 0.012 * H * abs(math.cos(ph)), 0)  # bob (bone-local Y = up)
    key_all(i + 1)

for a in (idle, walk):
    a.use_fake_user = True
    tr = rig.animation_data.nla_tracks.new(); tr.name = a.name
    tr.strips.new(a.name, 1, a)
rig.animation_data.action = None

bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True); body.select_set(True)
bpy.ops.export_scene.gltf(filepath=DST, export_format="GLB", use_selection=True,
                          export_animations=True, export_animation_mode="NLA_TRACKS")
print("EXPORTED", DST)

if PREVIEW:
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = 420, 600
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.52, 0.56, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 1.2
    for r, e in (((50, 0, 30), 3), ((60, 0, -120), 1.5)):
        l = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); l.data.energy = e
        l.rotation_euler = [math.radians(a) for a in r]; sc.collection.objects.link(l)
    cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.type = "ORTHO"; cam.data.ortho_scale = H * 1.15
    shots = [("idle", idle, 1, 25), ("walk", walk, 1, 9, 17, 25)]
    for name, act, *frames in shots:
        rig.animation_data.action = act
        for ang in (25, 90):
            a = math.radians(ang)
            cam.location = (cx + 3 * math.sin(a), cy - 3 * math.cos(a), zmin + H / 2)
            cam.rotation_euler = (math.radians(90), 0, a)
            for fr in frames:
                sc.frame_set(fr)
                sc.render.filepath = f"{PREVIEW}_{name}_{ang}_{fr:02d}.png"
                bpy.ops.render.render(write_still=True)
