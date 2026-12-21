# Procedural grass tufts tuned for the top-down camera: dense, readable clumps of bent blades.
# The Poly Haven grass is photoreal but too sparse to read from 30 m; these are the "lush overgrowth" layer.
# Each tuft is one mesh (blades of 2 segments = 4 triangles), 1 m tall, origin at the foot, UV.x picks a colour
# column in grass_atlas.png (green / olive / straw), UV.y runs base -> tip. Material ZE_Grass (render both faces).
# Usage: blender -b -P Tools/build_foliage.py -- <dst_models_dir>
import bpy, bmesh, sys, os, math, random
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:]
DST = argv[0]
TEX = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(DST))), "SourceTextures")   # atlas source; copied next to each FBX
random.seed(11)

# ---------------------------------------------------------------------------------------- atlas
def make_atlas(path):
    w, h = 96, 256
    cols = [  # (base, mid, tip) in sRGB 0..1
        ((0.10, 0.14, 0.05), (0.28, 0.36, 0.13), (0.48, 0.54, 0.24)),   # fresh green
        ((0.12, 0.13, 0.06), (0.32, 0.33, 0.15), (0.55, 0.52, 0.28)),   # olive
        ((0.16, 0.14, 0.08), (0.45, 0.40, 0.24), (0.70, 0.62, 0.40)),   # dry straw
    ]
    img = np.zeros((h, w, 4), dtype=np.float32)
    for k, (b, m, t) in enumerate(cols):
        for y in range(h):
            v = y / (h - 1)                         # 0 = base (image bottom after flip), 1 = tip
            c = [b[i] + (m[i] - b[i]) * min(1, v * 2) if v < 0.5 else m[i] + (t[i] - m[i]) * (v - 0.5) * 2 for i in range(3)]
            for x in range(k * 32, (k + 1) * 32):
                n = 0.92 + 0.16 * ((x * 7919 + k * 31) % 13) / 12.0   # streaks so blades differ
                img[h - 1 - y, x, :3] = [min(1, ci * n) for ci in c]
                img[h - 1 - y, x, 3] = 1
    im = bpy.data.images.new("grass_atlas", w, h, alpha=False)
    im.pixels = img[::-1].flatten()
    im.filepath_raw = path; im.file_format = 'PNG'; im.save()
    # flat normal map so the material contract (albedo + normal) holds everywhere
    nm = bpy.data.images.new("grass_atlas_normal", 4, 4, alpha=False)
    nm.pixels = [0.5, 0.5, 1.0, 1.0] * 16
    nm.filepath_raw = path.replace("_albedo.png", "_normal.png"); nm.file_format = 'PNG'; nm.save()
    return im


# ---------------------------------------------------------------------------------------- tuft
def blade(bm, uv, root, height, width, lean_dir, lean, col):
    """Two-segment tapered blade, bent away from the centre."""
    ax, ay = math.cos(lean_dir), math.sin(lean_dir)
    px, py = -ay, ax                                       # blade width direction
    pts = []
    for s, (hf, wf) in enumerate(((0.0, 1.0), (0.55, 0.7), (1.0, 0.0))):
        bend = lean * hf * hf
        cx, cy, cz = root[0] + ax * bend * height, root[1] + ay * bend * height, height * hf * (1 - 0.35 * lean * hf)
        hw = width * wf * 0.5
        pts.append(((cx - px * hw, cy - py * hw, cz), (cx + px * hw, cy + py * hw, cz)))
    u0, u1 = col * (1 / 3) + 0.04, col * (1 / 3) + 0.29
    vs = [[bm.verts.new(p) for p in row] for row in pts]
    vv = (0.0, 0.55, 1.0)
    for s in range(2):
        if s == 1:
            f = bm.faces.new((vs[1][0], vs[1][1], vs[2][0]))
            for l, uvv in zip(f.loops, ((u0, vv[1]), (u1, vv[1]), ((u0 + u1) / 2, 1.0))): l[uv].uv = uvv
            f.smooth = True
        else:
            f = bm.faces.new((vs[0][0], vs[0][1], vs[1][1], vs[1][0]))
            for l, uvv in zip(f.loops, ((u0, 0), (u1, 0), (u1, vv[1]), (u0, vv[1]))): l[uv].uv = uvv
            f.smooth = True


def tuft(name, blades, radius, h_range, w_range, lean_range, palette, mat):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); uv = bm.loops.layers.uv.new()
    for i in range(blades):
        a = random.uniform(0, math.tau); r = radius * math.sqrt(random.random())
        root = (math.cos(a) * r, math.sin(a) * r, 0)
        lean_dir = a + random.uniform(-0.6, 0.6)
        h = random.uniform(*h_range) * (1 - 0.35 * r / max(radius, 1e-3))   # taller in the middle
        blade(bm, uv, root, h, random.uniform(*w_range), lean_dir, random.uniform(*lean_range), random.choice(palette))
    bm.normal_update()
    # normals pointing mostly up read as soft grass under top light (no black backsides)
    bm.to_mesh(me); bm.free()
    if hasattr(me, "use_auto_smooth"): me.use_auto_smooth = False
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    me.materials.append(mat)
    # bend normals up: custom split normals = mix(face normal, up)
    me.calc_normals_split() if hasattr(me, "calc_normals_split") else None
    ns = []
    for l in me.loops:
        n = me.vertices[l.vertex_index].normal
        v = (n.x * 0.35, n.y * 0.35, 0.94)
        m = math.sqrt(sum(c * c for c in v)); ns.append(tuple(c / m for c in v))
    me.normals_split_custom_set(ns)
    return ob


def export(ob, name):
    for o in bpy.context.scene.objects: o.select_set(False)
    ob.select_set(True); bpy.context.view_layer.objects.active = ob
    d = os.path.join(DST, name); os.makedirs(d, exist_ok=True)
    for f in ("grass_atlas_albedo.png", "grass_atlas_normal.png"):
        src = os.path.join(TEX, f)
        if os.path.exists(src):
            import shutil; shutil.copyfile(src, os.path.join(d, f))
    bpy.ops.export_scene.fbx(filepath=os.path.join(d, name + ".fbx"), use_selection=True, path_mode='STRIP',
                             embed_textures=False, apply_scale_options='FBX_SCALE_UNITS', bake_space_transform=True,
                             axis_forward='-Z', axis_up='Y', object_types={'MESH'}, mesh_smooth_type='FACE')
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    print("FOLIAGE", name, "tris", tris)


bpy.ops.wm.read_factory_settings(use_empty=True)
atlas = make_atlas(os.path.join(TEX, "grass_atlas_albedo.png"))
mat = bpy.data.materials.new("ZE_Grass"); mat.use_nodes = True
b = mat.node_tree.nodes["Principled BSDF"]; t = mat.node_tree.nodes.new("ShaderNodeTexImage")
t.image = bpy.data.images.load(os.path.join(TEX, "grass_atlas_albedo.png"))
mat.node_tree.links.new(t.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = 0.85
mat.use_backface_culling = False

SPECS = {
    # name: blades, radius, height range, width range, lean range, palette columns
    "FOL_Tuft": (34, 0.28, (0.55, 1.0), (0.035, 0.06), (0.15, 0.6), (0, 0, 1)),
    "FOL_TuftDry": (30, 0.3, (0.5, 1.0), (0.03, 0.05), (0.2, 0.7), (2, 2, 1)),
    "FOL_TuftWide": (44, 0.5, (0.45, 1.0), (0.04, 0.07), (0.3, 0.8), (0, 1, 1, 2)),
    "FOL_TallWeed": (20, 0.16, (0.75, 1.0), (0.025, 0.045), (0.05, 0.3), (1, 2)),
}
for name, (n, r, hr, wr, lr, pal) in SPECS.items():
    ob = tuft(name, n, r, hr, wr, lr, pal, mat)
    export(ob, name)
    bpy.data.objects.remove(ob)
