"""Colour a model by projecting the character sheet views onto it (runs locally, no AI).
    blender -b --python paint_from_picture.py -- model.glb sheet_views_folder out.glb atlas.png preview_prefix
The model must face -Y in Blender (rig_humanoid.py output does). Each surface takes its colour from the view it faces.
"""
import bpy, sys, math
import numpy as np
from mathutils import Vector
SRC, PIC, DST, ATLAS, PREV = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
body = max((o for o in bpy.context.scene.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
rig = next((o for o in bpy.context.scene.objects if o.type == "ARMATURE"), None)
if rig:
    rig.data.pose_position = "REST"
else:  # a raw TRELLIS download faces +Y: turn it to face -Y
    from mathutils import Matrix
    body.data.transform(Matrix.Rotation(math.pi, 4, "Z")); body.data.update()

def bleed(rgb, mask, n=90):
    rgb, mask = rgb.copy(), mask.copy()
    for _ in range(n):
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            new = ~mask & np.roll(mask, s, ax)
            rgb[new] = np.roll(rgb, s, ax)[new]
            mask |= new
    return rgb


# the character sheet: PIC is the folder holding front/back/right/left _rgba.png
VIEWS = ("front", "back", "right", "left")
pics = []
for name in VIEWS:
    img = bpy.data.images.load(PIC + "/" + name + "_rgba.png")
    W, H = img.size
    a = np.array(img.pixels[:], dtype=np.float32).reshape(H, W, 4)[::-1].copy()  # top row first
    solid = a[..., 3] > 0.9
    core = solid.copy()  # trim the drawing's dark outline before spreading colours outwards
    for _ in range(4):
        for ax, st in ((0, 1), (0, -1), (1, 1), (1, -1)):
            core &= np.roll(core, st, ax)
    pics.append((bleed(a[..., :3], core), solid))
atlas = np.concatenate([p[0] for p in pics], axis=1)
out = bpy.data.images.new("paint", len(VIEWS) * W, H, alpha=True)
out.pixels = np.dstack([atlas, np.ones(atlas.shape[:2])])[::-1].astype(np.float32).ravel()
out.filepath_raw = ATLAS; out.file_format = "PNG"; out.save()

me = body.data
M = body.matrix_world
P = np.array([(M @ v.co)[:] for v in me.vertices])
lo, hi = P.min(0), P.max(0)
Htot = hi[2] - lo[2]


def centre(a_, b_, lo_f, hi_f, rows):
    """middle of head and feet, so the cape or arms do not shift the alignment"""
    mids_m, mids_i = [], []
    for f0, f1 in ((0.90, 0.99), (0.0, 0.05)):
        m = (P[:, 2] >= lo[2] + f0 * Htot) & (P[:, 2] <= lo[2] + f1 * Htot)
        mids_m.append((P[m, a_].min() + P[m, a_].max()) / 2)
        y0, y1 = rows
        r0, r1 = int(y1 - f1 * (y1 - y0)), int(y1 - f0 * (y1 - y0))
        xs = np.where(b_[r0:r1 + 1].any(0))[0]
        mids_i.append((xs.min() + xs.max()) / 2)
    return np.mean(mids_m), np.mean(mids_i)


# (horizontal model axis, direction of image-right along it)
AXES = ((0, 1), (0, -1), (1, -1), (1, 1))
coords = []
for (axis, sign), (rgb, solid) in zip(AXES, pics):
    ys, xs = np.where(solid)
    y0, y1 = ys.min(), ys.max()
    scale = (y1 - y0) / Htot
    cm, ci = centre(axis, solid, 0, 1, (y0, y1))
    u = (ci + sign * (P[:, axis] - cm) * scale) / W
    if axis == 0:  # front and back silhouettes match the model: fit width to width
        t = (P[:, 0] - lo[0]) / (hi[0] - lo[0])
        u = (xs.min() + (t if sign > 0 else 1 - t) * (xs.max() - xs.min())) / W
    v = (y0 + (hi[2] - P[:, 2]) * scale) / H
    coords.append((np.clip(u, 0, 0.999), np.clip(v, 0, 0.999)))

for l in list(me.uv_layers):
    me.uv_layers.remove(l)
uv = me.uv_layers.new(name="UVMap")
nl = len(me.loops)
vi = np.empty(nl, np.int32); me.loops.foreach_get("vertex_index", vi)
sizes = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get("loop_total", sizes)
fn = np.empty(len(me.polygons) * 3, np.float32); me.polygons.foreach_get("normal", fn)
fn = fn.reshape(-1, 3)
face_of_loop = np.repeat(np.arange(len(sizes)), sizes)
# smooth the normals so neighbouring triangles pick the same view (no speckles)
for _ in range(6):
    vn = np.zeros((len(P), 3), np.float32)
    np.add.at(vn, vi, fn[face_of_loop])
    fn = np.zeros((len(sizes), 3), np.float32)
    np.add.at(fn, face_of_loop, vn[vi])
    fn /= np.linalg.norm(fn, axis=1, keepdims=True) + 1e-9
n = fn @ np.array(M.to_3x3(), np.float32).T
score = np.stack([-n[:, 1] * 2.0, n[:, 1] * 1.8, -n[:, 0], n[:, 0]], 1)
pick = np.repeat(score.argmax(1), sizes)
U = np.stack([c[0] for c in coords]); V_ = np.stack([c[1] for c in coords])
uvs = np.stack([(U[pick, vi] + pick) / len(VIEWS), 1 - V_[pick, vi]], 1).astype(np.float32)
uv.data.foreach_set("uv", uvs.ravel())

mat = bpy.data.materials.new("paint"); mat.use_nodes = True
bsdf = mat.node_tree.nodes["Principled BSDF"]
tex = mat.node_tree.nodes.new("ShaderNodeTexImage"); tex.image = out
mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
bsdf.inputs["Roughness"].default_value = 0.85
me.materials.clear(); me.materials.append(mat)
out.pack()
if rig:
    rig.data.pose_position = "POSE"
bpy.ops.export_scene.gltf(filepath=DST, export_format="GLB", export_animation_mode="NLA_TRACKS")
print("PAINTED", DST)

if rig:
    rig.data.pose_position = "REST"
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 600, 900
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 0.75
sc.render.film_transparent = True
l = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); l.data.energy = 1.2
l.rotation_euler = (math.radians(50), 0, math.radians(25)); sc.collection.objects.link(l)
cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = (hi[2] - lo[2]) * 1.12
c = (lo + hi) / 2
for n, deg in (("front", 0), ("quarter", 40), ("side", 90), ("back", 180)):
    t = math.radians(deg)
    cam.location = (c[0] + 3 * math.sin(t), c[1] - 3 * math.cos(t), c[2])
    cam.rotation_euler = (math.radians(90), 0, t)
    sc.render.filepath = f"{PREV}_{n}.png"; bpy.ops.render.render(write_still=True)
