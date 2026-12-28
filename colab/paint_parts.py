"""Paint the rigged adventurer part by part with solid colours.
    blender -b --python paint_parts.py -- rigged.glb sheet_views_folder out.glb atlas.png preview_prefix
The skeleton weights say which body part a triangle belongs to. Each part allows only its
own materials; the sheet view facing the triangle picks among those, then neighbours vote.
The face (eyes, brows, lips) is hand painted: run draw_face.py first.
"""
import bpy, sys, math
import numpy as np
SRC, PIC, DST, ATLAS, PREV = sys.argv[sys.argv.index("--") + 1:]
import os
FACE_PNG = os.path.abspath(os.environ.get("FACE_PNG", "outputs/adventurer_face.png"))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
body = max((o for o in bpy.context.scene.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
rig = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
rig.data.pose_position = "REST"
me = body.data

import bmesh
z = [v.co @ body.matrix_world.to_3x3().transposed() + body.matrix_world.translation for v in me.vertices]
zlo, zhi = min(p.z for p in z), max(p.z for p in z)
bm = bmesh.new(); bm.from_mesh(me)
inv = body.matrix_world.inverted()
from mathutils import Vector
for h in (0.200, 0.213, 0.215, 0.47, 0.514, 0.517, 0.525, 0.589, 0.597, 0.600, 0.604, 0.632, 0.635, 0.652):
    co = inv @ Vector((0, 0, zlo + h * (zhi - zlo)))
    no = (body.matrix_world.to_3x3().transposed() @ Vector((0, 0, 1))).normalized()
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no)
bmesh.ops.triangulate(bm, faces=bm.faces[:])
bm.to_mesh(me); bm.free()

PAL = {"hair": "2b1d1c", "skin": "dd9e78", "red": "8a2524", "shirt": "e6d2b6", "vest": "3b2b28",
       "leather": "6a3a24", "gold": "c0903d", "pants": "2d272a", "boot": "5f3120", "glove": "2b2124"}
NAMES = list(PAL)
RGB = np.array([[int(PAL[n][i:i + 2], 16) for i in (0, 2, 4)] for n in NAMES], np.float32) / 255

# ---- the sheet ----
pics, boxes = [], []
for name in ("front", "back", "right", "left"):
    img = bpy.data.images.load(PIC + "/" + name + "_rgba.png")
    W, H = img.size
    a = np.array(img.pixels[:], dtype=np.float32).reshape(H, W, 4)[::-1].copy()
    solid = a[..., 3] > 0.9
    core = solid.copy()
    for _ in range(4):
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            core &= np.roll(core, s, ax)
    rgb, mask = a[..., :3].copy(), core.copy()
    for _ in range(90):
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            new = ~mask & np.roll(mask, s, ax)
            rgb[new] = np.roll(rgb, s, ax)[new]
            mask |= new
    pics.append(rgb)
    ys, xs = np.where(solid)
    boxes.append((xs.min(), xs.max(), ys.min(), ys.max()))

# ---- geometry, one row per triangle ----
P = np.array([(body.matrix_world @ v.co)[:] for v in me.vertices], np.float32)
nf = len(me.polygons)
F = np.array([p.vertices[:3] for p in me.polygons])
C = P[F].mean(1)
N = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
_, weld = np.unique(np.round(P, 5), axis=0, return_inverse=True)
weld = weld.ravel()
for _ in range(4):
    vn = np.zeros((weld.max() + 1, 3), np.float32)
    for k in range(3):
        np.add.at(vn, weld[F[:, k]], N)
    N = vn[weld[F]].sum(1)
    N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
lo, hi = P.min(0), P.max(0)
Ht = hi[2] - lo[2]
f = (C[:, 2] - lo[2]) / Ht                   # height, 0 = sole, 1 = top of hair
top = P[P[:, 2] > lo[2] + 0.9 * Ht]
cx = (top[:, 0].min() + top[:, 0].max()) / 2
x = (C[:, 0] - cx) / Ht                      # negative = character's right (armoured) side

# ---- which limb ----
gname = {g.index: g.name for g in body.vertex_groups}
kinds = ["torso", "head", "uarm", "larm", "hand", "leg"]
def kind(n):
    for key, k in (("Head", 1), ("UpperArm", 2), ("LowerArm", 3), ("Hand", 4), ("Leg", 5), ("Foot", 5)):
        if key in n:
            return k
    return 0
VW = np.zeros((len(P), len(kinds)), np.float32)
for v in me.vertices:
    for g in v.groups:
        VW[v.index, kind(gname[g.group])] += g.weight
part = VW[F].sum(1).argmax(1)
part[(part == 0) & (f > 0.866)] = 1
part[(part == 0) & (f > 0.842) & (np.abs(x) < 0.033) & (C[:, 1] < np.median(P[:, 1]) - 0.02)] = 1  # chin

# coat tails hanging beside the hands are not arm: nothing below the fingertips is
part[np.isin(part, (2, 3, 4)) & (f < 0.443)] = 0

near = np.full(nf, 1e9)                      # distance from the arm bones, in limb radii
for bn in rig.data.bones:
    if any(k in bn.name for k in ("Arm", "Hand")):
        a = np.array((rig.matrix_world @ bn.head_local)[:]); b = np.array((rig.matrix_world @ bn.tail_local)[:])
        r = 0.045 if "Upper" in bn.name else 0.038
        if "Hand" in bn.name:
            b, r = a + (b - a) * 1.8, 0.048
        t = np.clip((C - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
        near = np.minimum(near, np.linalg.norm(C - a - t[:, None] * (b - a), axis=1) / (r * Ht))
far = np.isin(part, (2, 3, 4)) & (f < 0.66) & (near > 1)
part[far] = 0
print("not arm after all:", int(far.sum()))

# what is not arm must not swing with the arm either
arm_v = np.zeros(len(P), bool)
arm_v[F[np.isin(part, (2, 3, 4)) | (near <= 1)].ravel()] = True
loose = np.zeros(len(P), bool)
loose[F[(f < 0.66) & (near > 1)].ravel()] = True
loose &= ~arm_v
hips = body.vertex_groups["Hips"]
moved = 0
for i in np.where(loose)[0]:
    gs = [(gname[g.group], g.group, g.weight) for g in me.vertices[int(i)].groups]
    bad = [(gi, w) for n, gi, w in gs if "Arm" in n or "Hand" in n or "Shoulder" in n]
    if bad:
        for gi, _ in bad:
            body.vertex_groups[gi].remove([int(i)])
        hips.add([int(i)], sum(w for _, w in bad), "ADD")
        moved += 1
print("freed from the arms:", moved)

# ---- which colours each triangle may take ----
allowed = np.zeros((nf, len(NAMES)), bool)
def allow(mask, *names):
    allowed[mask] = False
    for n in names:
        allowed[mask, NAMES.index(n)] = True

back = N[:, 1] > 0.25
cy = np.median(P[:, 1])
torso, head, uarm, larm, hand, leg = (part == i for i in range(6))
arm = uarm | larm | hand
allow(torso, "shirt", "vest", "leather", "red")
allow(torso & (f <= 0.60), "pants", "red", "leather")
allow(torso & (f > 0.60) & (f <= 0.632), "leather")                              # belt
allow(torso & ~back & (f > 0.597) & (f <= 0.635) & (np.abs(x) < 0.023), "gold")  # buckle
allow(torso & (f > 0.765), "red", "shirt", "leather", "vest")
allow(torso & (f > 0.80), "red")                                                 # scarf
allow(torso & back & (f > 0.66) & (np.abs(x) < 0.10), "red", "gold")             # cape and emblem
allow(torso & back & (f > 0.28) & (f <= 0.60) & (np.abs(x) < 0.075), "red")
allow(leg, "pants", "red")
allow(leg & (f > 0.56), "pants", "leather", "red")
allow(leg & (f < 0.215), "boot")
allow(leg & (f > 0.200) & (f < 0.213), "gold")                                   # boot cuff
allow(arm & (f >= 0.652), "shirt")                                               # sleeve
allow(arm & (f < 0.652), "skin")                                                 # forearm
allow(arm & (f < 0.604), "leather")                                              # wrist guard
allow(arm & (((f > 0.589) & (f < 0.597)) | ((f > 0.517) & (f < 0.525))), "gold")
allow(arm & (f < 0.514), "glove")
allow(arm & (f < 0.47), "skin")                                                  # fingers
armour = (x < -0.075) & (f > 0.735) & (f < 0.84) & (torso | uarm)
allow(armour, "gold", "leather")

# head: hair everywhere except the face, traced on the bare model
P1000 = lambda px, py: ((px - 500) * 0.00012, 0.90 - (py - 500) * 0.00012)
FACE = [P1000(*q) for q in ((225, 490), (290, 462), (420, 468), (455, 512), (505, 552), (560, 580), (600, 568), (588, 498), (625, 466), (695, 485), (742, 482), (778, 545), (805, 640), (798, 668), (755, 728), (688, 842), (600, 920), (515, 978), (432, 922), (342, 822), (272, 722), (236, 662), (224, 560))]
in_face = np.zeros(nf, bool)
for i in range(len(FACE)):
    (ax, ay), (bx, by) = FACE[i], FACE[i - 1]
    cross = (ay > f) != (by > f)
    in_face ^= cross & (x < (bx - ax) * (f - ay) / (by - ay + 1e-12) + ax)
allow(head, "hair")
face = head & in_face & (N[:, 1] < -0.15) & (C[:, 1] < cy)
cheek = head & (f < 0.888) & (f >= 0.843) & (C[:, 1] < cy - 0.012) & (N[:, 1] < 0.1)
allow(face | cheek, "skin")
allow(head & (f < 0.843), "red")                                                 # scarf under the chin
allow(head & (f < 0.843) & (f > 0.822) & (np.abs(x) < 0.022) & ~back, "skin")    # neck

# coat tails hang clear of the legs: all red
legd = np.full(nf, 1e9)
for bn in rig.data.bones:
    if "Leg" in bn.name:
        a = np.array((rig.matrix_world @ bn.head_local)[:]); b = np.array((rig.matrix_world @ bn.tail_local)[:])
        t = np.clip((C - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
        legd = np.minimum(legd, np.linalg.norm(C - a - t[:, None] * (b - a), axis=1))
tails = (torso | leg) & (f > 0.25) & (f < 0.50) & (np.abs(x) > 0.095) & (legd > 0.05 * Ht)
allow(tails, "red")
print("coat tails:", int(tails.sum()))

# ---- the sheet view that faces the triangle chooses among the allowed colours ----
score = np.stack([-N[:, 1] * 1.8, N[:, 1] * 1.8, -N[:, 0], N[:, 0]], 1)
view = score.argmax(1)
sample = np.zeros((nf, 3), np.float32)
AXES = ((0, 1), (0, -1), (1, -1), (1, 1))
cy = np.median(P[:, 1])
for i, ((axis, sign), rgb, (x0, x1, y0, y1)) in enumerate(zip(AXES, pics, boxes)):
    m = view == i
    scale = (y1 - y0) / Ht
    if axis == 0:
        t = (C[m, 0] - lo[0]) / (hi[0] - lo[0])
        u = x0 + (t if sign > 0 else 1 - t) * (x1 - x0)
    else:
        head_y = (top[:, 1].min() + top[:, 1].max()) / 2
        band = rgb.shape[0]
        hx = (x0 + x1) / 2
        u = hx + sign * (C[m, 1] - head_y) * scale
    v = y0 + (hi[2] - C[m, 2]) * scale
    sample[m] = rgb[np.clip(v, 0, rgb.shape[0] - 1).astype(int), np.clip(u, 0, rgb.shape[1] - 1).astype(int)]
dist = ((sample[:, None, :] - RGB[None]) ** 2).sum(2)
dist[~allowed] = 1e9
label = dist.argmin(1)

# ---- neighbours vote, so there are no specks ----
corner = weld[F]
for it in range(3):
    votes = np.zeros((weld.max() + 1, len(NAMES)), np.float32)
    for k in range(3):
        np.add.at(votes, (corner[:, k], label), 1)
    s = votes[corner].sum(1)
    s[np.arange(nf), label] += 1.5
    s[~allowed] = -1
    label = s.argmax(1)

# ---- texture: the front drawing (face only) + one swatch per material ----
H, W = 1000, 1000
sw = 64
strip = np.zeros((H, sw * len(NAMES), 3), np.float32)
for i in range(len(NAMES)):
    strip[:, i * sw:(i + 1) * sw] = RGB[i]
fimg = bpy.data.images.load(FACE_PNG)
front = np.array(fimg.pixels[:], dtype=np.float32).reshape(H, W, 4)[::-1, :, :3]
atlas = np.concatenate([front, strip], 1)
AW = atlas.shape[1]
out = bpy.data.images.new("paint", AW, H, alpha=True)
out.pixels = np.dstack([atlas, np.ones(atlas.shape[:2])])[::-1].astype(np.float32).ravel()
out.filepath_raw = ATLAS; out.file_format = "PNG"; out.save()

for l in list(me.uv_layers):
    me.uv_layers.remove(l)
uv = me.uv_layers.new(name="UVMap")
for poly in me.polygons:
    i = poly.index
    for li in poly.loop_indices:
        p = P[me.loops[li].vertex_index]
        if face[i]:
            u = min(max(500 + (p[0] - cx) / Ht / 0.00012, 0), 999)
            v = min(max(500 - ((p[2] - lo[2]) / Ht - 0.90) / 0.00012, 0), 999)
            uv.data[li].uv = (u / AW, 1 - v / H)
        else:
            uv.data[li].uv = ((W + (label[i] + 0.5) * sw) / AW, 0.5)

mat = bpy.data.materials.new("paint"); mat.use_nodes = True
bsdf = mat.node_tree.nodes["Principled BSDF"]
tex = mat.node_tree.nodes.new("ShaderNodeTexImage"); tex.image = out
mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
bsdf.inputs["Roughness"].default_value = 0.8
me.materials.clear(); me.materials.append(mat)
out.pack()
rig.data.pose_position = "POSE"
bpy.ops.export_scene.gltf(filepath=DST, export_format="GLB", export_animation_mode="NLA_TRACKS")
print("PAINTED", DST, {n: int((label == i).sum()) for i, n in enumerate(NAMES)})

rig.data.pose_position = "REST"
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 600, 900
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 0.6
sc.render.film_transparent = True
l = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); l.data.energy = 2.2
l.rotation_euler = (math.radians(50), 0, math.radians(30)); sc.collection.objects.link(l)
cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = Ht * 1.12
c = (lo + hi) / 2
def shot(n, deg, z=None, scale=None):
    t = math.radians(deg)
    cam.data.ortho_scale = scale or Ht * 1.12
    cam.location = (c[0] + 3 * math.sin(t), c[1] - 3 * math.cos(t), c[2] if z is None else z)
    cam.rotation_euler = (math.radians(90), 0, t)
    sc.render.filepath = f"{PREV}_{n}.png"; bpy.ops.render.render(write_still=True)
for n, deg in (("front", 0), ("quarter", 40), ("side", 90), ("back", 180)):
    shot(n, deg)
for n, deg in (("face", 0), ("face40", 40), ("face90", 90)):
    shot(n, deg, lo[2] + 0.9 * Ht, 0.27 * Ht)
