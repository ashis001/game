# Converts downloaded Poly Haven glTF models (CC0) into mobile-ready FBX for Unity.
#   props    -> Resources/Models/PH2_<Name>/PH2_<Name>.fbx   (decimated to a triangle budget)
#   foliage  -> Resources/Models/FOL_<Name>/FOL_<Name>.fbx   (one plant, 1 m tall, origin at its foot)
#   trees    -> Resources/Textures/Impostors/<name>.png      (side render on transparent film, for camera-facing cards)
# Usage: blender -b -P Tools/convert_polyhaven.py -- <ph_models_dir> <Assets/ZombieExpress/Resources> [only names...]
import bpy, sys, os, math, shutil
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, RES = argv[0], argv[1]
ONLY = set(argv[2:])

# name: (source asset, object-name filter (substring, None = all meshes), triangle budget)
PROPS = {
    "PH2_AmmoBox":      ("ammo_box", None, 1200),
    "PH2_Crate":        ("wooden_crate_02", None, 1200),
    "PH2_MilCrate":     ("wooden_military_crate", None, 2000),
    "PH2_Tyre":         ("old_tyre", None, 1000),
    "PH2_TrashBag":     ("trashbag", None, 900),
    "PH2_TrashCan":     ("metal_trash_can", "metal_trash_can_rust", 1400),
    "PH2_CoveredCar":   ("covered_car", None, 5000),
    "PH2_Bench":        ("painted_wooden_bench", None, 700),
    "PH2_Generator":    ("portable_generator", None, 2500),
    "PH2_PowerBox":     ("power_box_01", None, 1200),
    "PH2_WheelRim":     ("rusted_wheel_rim_01", None, 1000),
    "PH2_SecurityLight":("security_light", None, 1200),
    "PH2_Stump":        ("tree_stump_01", None, 1500),
    "PH2_JerrycanGreen":("metal_jerrycan_green", None, 1500),
    "PH2_HandTruck":    ("hand_truck", None, 1800),
    "PH2_Cart":         ("industrial_storage_cart", None, 2200),
    "PH2_Branches":     ("dry_branches_medium_01", "dry_branches_medium_01_a", 800),
    "PH2_Propane":      ("propane_tank", None, 1400),
}
FOLIAGE = {
    "FOL_GrassA":  ("grass_medium_02", "grass_medium_02_d", 700),
    "FOL_GrassB":  ("grass_medium_02", "grass_medium_02_e", 700),
    "FOL_GrassC":  ("grass_medium_02", "grass_medium_02_b", 600),
    "FOL_Nettle":  ("nettle_plant", "nettle_plant_tall_b", 1200),
    "FOL_NettleM": ("nettle_plant", "nettle_plant_medium_a", 900),
    "FOL_Weed":    ("weed_plant_02", "weed_plant_02_a", 800),
    "FOL_WeedB":   ("weed_plant_02", "weed_plant_02_b", 800),
    "FOL_Shrub":   ("shrub_02", "shrub_02_a", 2400),
    "FOL_ShrubB":  ("shrub_02", "shrub_02_c", 2400),
    "FOL_Fern":    ("fern_02", "fern_02_b", 1000),
}
TREES = {   # impostor name: (source asset, object filter)
    "tree_island_a": ("island_tree_01", None),
    "tree_island_b": ("island_tree_02", None),
    "tree_small":    ("tree_small_02", None),
    "tree_fir_b":    ("fir_tree_01", "fir_tree_01_b"),
    "tree_fir_c":    ("fir_tree_01", "fir_tree_01_c"),
}


def load(asset, filt):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(SRC, asset, asset + ".gltf"))
    keep = [o for o in bpy.data.objects if o.type == 'MESH' and (filt is None or o.name.startswith(filt))]
    for o in list(bpy.data.objects):
        if o not in keep:
            bpy.data.objects.remove(o, do_unlink=True)
    bpy.ops.object.select_all(action='DESELECT')
    for o in keep:
        o.select_set(True)
        mw = o.matrix_world.copy(); o.parent = None; o.matrix_world = mw
    bpy.context.view_layer.objects.active = keep[0]
    bpy.ops.object.make_single_user(object=True, obdata=True)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if len(keep) > 1: bpy.ops.object.join()
    return bpy.context.view_layer.objects.active


def tris(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)


def decimate(o, budget):
    t = tris(o)
    if o.data.shape_keys:
        bpy.context.view_layer.objects.active = o; o.shape_key_clear()
    for _ in range(4):                       # collapse can stall on scanned meshes: repeat until on budget
        cur = tris(o)
        if cur <= budget * 1.15: break
        mod = o.modifiers.new("dec", 'DECIMATE'); mod.ratio = budget / cur; mod.use_collapse_triangulate = True
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return t, tris(o)


def ground_origin(o, height=None):
    """Origin at bottom-centre; optionally scale to a fixed height."""
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    mn = Vector((min(v.x for v in bb), min(v.y for v in bb), min(v.z for v in bb)))
    mx = Vector((max(v.x for v in bb), max(v.y for v in bb), max(v.z for v in bb)))
    s = (height / max(1e-4, mx.z - mn.z)) if height else 1.0
    c = Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, mn.z))
    o.data.transform(Matrix.Diagonal((s, s, s, 1)) @ Matrix.Translation(-(c - o.location)))
    o.location = (0, 0, 0)


def export(o, name):
    out = os.path.join(RES, "Models", name)
    os.makedirs(out, exist_ok=True)
    for mat in o.data.materials:   # foliage: make sure the alpha-tested texture is what Unity sees
        if mat: mat.name = name + "_" + mat.name
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(out, name + ".fbx"), use_selection=True, path_mode='COPY',
                             embed_textures=False, apply_scale_options='FBX_SCALE_UNITS', bake_space_transform=True,
                             axis_forward='-Z', axis_up='Y', object_types={'MESH'}, mesh_smooth_type='FACE')
    fbm = os.path.join(out, name + ".fbm")
    if os.path.isdir(fbm):
        for fn in os.listdir(fbm):
            # keep only colour / normal maps: Unity's Lit uses scalar smoothness, so skip rough/arm/displacement
            if any(k in fn.lower() for k in ("_rough", "_arm", "_disp", "_ao", "_metal", "_spec")): continue
            shutil.move(os.path.join(fbm, fn), os.path.join(out, fn))
        shutil.rmtree(fbm)


def impostor(name, asset, filt):
    o = load(asset, filt)
    ground_origin(o)
    dims = o.dimensions
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE_NEXT'
    sc.render.film_transparent = True
    w = max(dims.x, dims.y); h = dims.z
    sc.render.resolution_x = 512; sc.render.resolution_y = int(512 * min(2.0, max(1.0, h / w)))
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam)
    cam.data.type = 'ORTHO'
    rx, ry = sc.render.resolution_x, sc.render.resolution_y
    # Blender's ortho scale spans the larger render dimension
    cam.data.ortho_scale = 1.04 * (max(h, w * ry / rx) if ry >= rx else max(w, h * rx / ry))
    cam.location = (0, -60, h / 2); cam.rotation_euler = (math.radians(90), 0, 0); sc.camera = cam
    cam.data.clip_end = 200
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); sc.collection.objects.link(sun)
    sun.data.energy = 3.2; sun.rotation_euler = (math.radians(50), 0, math.radians(-35))
    sun.data.color = (1.0, 0.97, 0.92)
    world = bpy.data.worlds.new("w"); sc.world = world; world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.45, 0.5, 0.55, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
    sc.view_settings.view_transform = 'Standard'
    out = os.path.join(RES, "Textures", "Impostors"); os.makedirs(out, exist_ok=True)
    sc.render.filepath = os.path.join(out, name + ".png")
    sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'
    bpy.ops.render.render(write_still=True)
    print("IMPOSTOR", name, "w=%.1f h=%.1f" % (w, h), sc.render.resolution_x, sc.render.resolution_y)


for name, (asset, filt, budget) in PROPS.items():
    if ONLY and name not in ONLY: continue
    o = load(asset, filt); a, b = decimate(o, budget); ground_origin(o); export(o, name)
    print("PROP", name, a, "->", b, "dims", tuple(round(v, 2) for v in o.dimensions))
for name, (asset, filt, budget) in FOLIAGE.items():
    if ONLY and name not in ONLY: continue
    o = load(asset, filt); a, b = decimate(o, budget); ground_origin(o, height=1.0); export(o, name)
    print("FOLIAGE", name, a, "->", b, "dims", tuple(round(v, 2) for v in o.dimensions))
for name, (asset, filt) in TREES.items():
    if ONLY and name not in ONLY: continue
    impostor(name, asset, filt)
