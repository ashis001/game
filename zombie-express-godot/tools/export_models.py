# Converts the station's models (FBX, Unity project) to GLB for Godot.
# Statics are joined into one mesh, set bottom-centre on the origin; foliage is scaled to 1 m tall.
# ZE_* materials keep only their name: scripts/mats.gd builds them from data/materials.json.
# Usage: blender -b -P tools/export_models.py -- <unity Resources/Models> <out dir> name...
import bpy, sys, os, re
from mathutils import Vector, Matrix
a = sys.argv[sys.argv.index("--") + 1:]; SRC, OUT, NAMES = a[0], a[1], a[2:]
KEEP = {"TurretCar"}      # needs its named moving parts
for name in NAMES:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=f"{SRC}/{name}/{name}.fbx", use_anim=False)
    bpy.context.view_layer.update()
    for m in bpy.data.materials:
        base = re.sub(r"\.\d+$", "", m.name)
        b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None) if m.node_tree else None
        if b is None: continue
        if base.startswith("ZE_"):
            m.node_tree.nodes.clear(); b = m.node_tree.nodes.new("ShaderNodeBsdfPrincipled"); o = m.node_tree.nodes.new("ShaderNodeOutputMaterial"); m.node_tree.links.new(b.outputs[0], o.inputs[0]); continue
        clip = "wire" in base and bool(b.inputs["Alpha"].links)
        for k in ("Roughness", "Metallic", "Specular IOR Level", "Emission Color") + (() if clip else ("Alpha",)):
            for l in list(b.inputs[k].links): m.node_tree.links.remove(l)
        if not clip: b.inputs["Alpha"].default_value = 1
        print("MAT", base, "clip", clip); b.inputs["Roughness"].default_value = 0.78; b.inputs["Metallic"].default_value = 0; b.inputs["Emission Strength"].default_value = 0
        if re.search(r"_c\d+_\d+_\d+", base) and not b.inputs["Base Color"].links:
            c = b.inputs["Base Color"].default_value; g = 0.2126*c[0] + 0.7152*c[1] + 0.0722*c[2]
            b.inputs["Base Color"].default_value = (*[(c[i]*0.55 + [g, g*0.97, g*0.92][i]*0.45)*0.82 for i in range(3)], 1)
        if name.startswith("FOL_"): m.name = "FOLIMG_" + base
        m.use_backface_culling = not name.startswith("FOL_")
    ms = [o for o in bpy.data.objects if o.type == 'MESH']
    if name not in KEEP:
        for o in ms:
            o.data = o.data.copy(); mw = o.matrix_world.copy(); o.parent = None; o.data.transform(mw); o.matrix_world = Matrix()
            if mw.determinant() < 0: o.data.flip_normals()
        for o in [o for o in bpy.data.objects if o.type != 'MESH']: bpy.data.objects.remove(o)
        bpy.ops.object.select_all(action='DESELECT')
        for o in ms: o.select_set(True)
        bpy.context.view_layer.objects.active = ms[0]
        if len(ms) > 1: bpy.ops.object.join()
        o = bpy.context.view_layer.objects.active; o.name = o.data.name = name
        # merge slots that share a material name
        first = {}
        for i, s in enumerate(o.material_slots):
            if s.material:
                b_ = re.sub(r"\.\d+$", "", s.material.name)
                if b_ in first: s.material = first[b_]
                else: first[b_] = s.material
        for b_, m in first.items(): m.name = b_
        n = len(o.data.polygons)      # dense scans: the camera is 20 m away
        if n > 9000 and not name.startswith("FOL_") and name != "StationBuilding":
            d = o.modifiers.new("d", 'DECIMATE'); d.ratio = 7000 / n
            bpy.ops.object.modifier_apply(modifier="d")
        co = [v.co for v in o.data.vertices]
        mn = Vector([min(c[i] for c in co) for i in range(3)]); mx = Vector([max(c[i] for c in co) for i in range(3)])
        T = Matrix.Translation(-Vector(((mn.x+mx.x)/2, (mn.y+mx.y)/2, mn.z)))
        if name.startswith(("FOL_", "TREE_")): T = Matrix.Scale(1/(mx.z-mn.z), 4) @ T
        o.data.transform(T)
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/{name}.glb", export_format='GLB', export_animations=False, export_yup=True, export_tangents=True, export_image_format='AUTO')
    print("GLB", name, sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH'), [m.name for m in bpy.data.materials if m.users][:8])
