# Blender batch converter: glTF/GLB/FBX source assets -> Unity-ready FBX + PNG textures.
# Usage: blender -b -P convert_to_fbx.py -- <src_root> <dst_root>
import bpy, sys, os, re
argv = sys.argv[sys.argv.index("--") + 1:]
SRC, DST = argv[0], argv[1]

JOBS = {  # output name : source path relative to SRC
    "Survivor": "characters/survivor.glb",
    "ZombieRealistic": "zombies/zombie_realistic.glb",
    "ZombieWalker": "zombies/zombie_walker.glb",
    "ZombieRunner": "zombies/zombie_runner.glb",
    "ZombieHorde": "zombies/zombie_horde.glb",
    "Locomotive": "polyfork/tender-steam-locomotive-8e2a82.glb",
    "LocomotiveOld": "train/locomotive.glb",
    "CoalTender": "polyfork/coal-tender-0e3647.glb",
    "Warehouse": "polyfork/brick-depot-warehouse-3dd642.glb",
    "WaterTower": "polyfork/water-tower-7eb7ec.glb",
    "FuelTank": "polyfork/depot-fuel-tank-55a00e.glb",
    "Sandbags": "polyfork/sandbag-wall-section-7075ee.glb",
    "PoliceCar": "polyfork/police-patrol-car-1ad7b3.glb",
    "BaggageCart": "polyfork/baggage-cart-b1bb82.glb",
    "Trolley": "polyfork/track-maintenance-trolley-50cb76.glb",
    "ShippingContainer": "props/shipping_container.glb",
    "SupplyBox": "props/supply_box.glb",
    "BarrelLarge": "props/barrel_large.glb",
    "AssaultRifle": "weapons/assault_rifle.glb",
    "Pistol": "weapons/pistol.glb",
    "Shotgun": "weapons/shotgun.glb",
    "DeadOak": "environments/dead_oak.glb",
    "PineTree1": "environments/PineTree_1.fbx",
    "PineTree2": "environments/PineTree_2.fbx",
    "DeadTree": "environments/DeadTree_1.fbx",
    "Rock": "environments/Rock_1.fbx",
    "Bush": "environments/Bush.fbx",
}
for d in ["wooden_crate_01","metal_jerrycan","concrete_road_barrier_02","metal_tool_chest","portable_searchlight",
          "old_military_crate","modular_chainlink_fence","street_lamp_01","grass_medium_01","rock_moss_set_01",
          "Barrel_01","utility_box_01","dead_tree_trunk"]:
    JOBS["PH_" + d] = f"polyhaven/{d}/{d}_1k.gltf"


def vcolor_to_materials(name):
    """Unity's URP Lit ignores vertex colours: turn flat per-face colours into real materials."""
    has_tex = any(n.type == 'TEX_IMAGE' and n.image for m in bpy.data.materials if m.use_nodes and m.node_tree for n in m.node_tree.nodes)
    if has_tex: return 0
    made = {}
    for o in [o for o in bpy.data.objects if o.type == 'MESH']:
        me = o.data
        ca = me.color_attributes.active_color if me.color_attributes else None
        if ca is None: continue
        q = 12.0
        cols = {}
        for poly in me.polygons:
            acc = [0.0, 0.0, 0.0]
            if ca.domain == 'CORNER':
                for li in poly.loop_indices:
                    c = ca.data[li].color
                    acc = [acc[i] + c[i] for i in range(3)]
                n = len(poly.loop_indices)
            else:
                for vi in poly.vertices:
                    c = ca.data[vi].color
                    acc = [acc[i] + c[i] for i in range(3)]
                n = len(poly.vertices)
            key = tuple(round(acc[i] / n * q) / q for i in range(3))
            cols.setdefault(key, []).append(poly.index)
        me.materials.clear()
        for idx, (key, polys) in enumerate(cols.items()):
            mname = f"{name}_c{int(key[0]*q)}_{int(key[1]*q)}_{int(key[2]*q)}"
            mat = made.get(mname)
            if mat is None:
                mat = bpy.data.materials.new(mname); mat.use_nodes = True
                bsdf = mat.node_tree.nodes.get("Principled BSDF")
                bsdf.inputs["Base Color"].default_value = (key[0], key[1], key[2], 1.0)
                bsdf.inputs["Roughness"].default_value = 0.8
                mat.diffuse_color = (key[0], key[1], key[2], 1.0)
                made[mname] = mat
            me.materials.append(mat)
            for pi in polys: me.polygons[pi].material_index = idx
    return len(made)

only = argv[2:]  # optional subset
for name, rel in JOBS.items():
    if only and name not in only: continue
    src = os.path.join(SRC, rel)
    out_dir = os.path.join(DST, name)
    os.makedirs(out_dir, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if src.endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=src)
    else:
        bpy.ops.import_scene.gltf(filepath=src)
    # Write every image as a PNG beside the FBX so Unity's material search finds it.
    for img in bpy.data.images:
        if img.type != 'IMAGE' or (not img.packed_file and not img.filepath): continue
        safe = re.sub(r'[^A-Za-z0-9_\-]', '_', os.path.splitext(img.name)[0])
        path = os.path.join(out_dir, f"{name}_{safe}.png")
        try:
            img.filepath_raw = path; img.file_format = 'PNG'; img.save()
            if img.packed_file: img.unpack(method='REMOVE')
            img.filepath = path
        except Exception as e:
            print("IMG FAIL", name, img.name, e)
    for o in list(bpy.data.objects):   # stray helper meshes (bone shapes) carry no material
        if o.type == 'MESH' and len(o.data.materials) == 0 and any(x.type == 'ARMATURE' for x in bpy.data.objects):
            bpy.data.objects.remove(o)
    if not any(o.type == 'ARMATURE' for o in bpy.data.objects):
        # Static model: bake every transform into the meshes so nothing drifts on export.
        for o in list(bpy.data.objects):
            if o.type != 'MESH':
                continue
            mw = o.matrix_world.copy()
            o.parent = None
            o.matrix_world = mw
        for o in list(bpy.data.objects):
            if o.type != 'MESH': bpy.data.objects.remove(o)
        bpy.ops.object.select_all(action='SELECT')
        if bpy.data.objects:
            bpy.context.view_layer.objects.active = bpy.data.objects[0]
            for o in bpy.data.objects:
                if o.data.users > 1: o.data = o.data.copy()
            bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    nmat = vcolor_to_materials(name)
    if nmat: print(f'VC {name}: {nmat} colour materials')
    nact = len(bpy.data.actions)
    bpy.ops.export_scene.fbx(
        filepath=os.path.join(out_dir, f"{name}.fbx"),
        path_mode='RELATIVE', embed_textures=False,
        apply_scale_options='FBX_SCALE_UNITS', bake_space_transform=True,
        axis_forward='-Z', axis_up='Y', add_leaf_bones=False,
        bake_anim=nact > 0, bake_anim_use_all_actions=True, bake_anim_use_nla_strips=False,
        bake_anim_force_startend_keying=True, bake_anim_simplify_factor=0.5,
        mesh_smooth_type='FACE', use_tspace=True)
    dims = [o.dimensions[:] for o in bpy.data.objects if o.type == 'MESH']
    print(f"OK {name}: objects={len(bpy.data.objects)} actions={nact} images={len(bpy.data.images)}")
