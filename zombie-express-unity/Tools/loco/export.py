# Exports the engine from the .blend Baku saved, with the same FBX settings as every other model in the
# game (Unity axes baked in, children at zero rotation, which the running gear relies on).
# Usage: blender -b <loco.blend> -P export.py -- <model folder>
import bpy, os, sys
out = sys.argv[sys.argv.index("--") + 1]
for o in list(bpy.data.objects):
    if o.type == 'LIGHT': bpy.data.objects.remove(o)
for m in bpy.data.materials:                      # names only: Unity and the preview attach the baked maps
    if m.name.startswith("ZE_"): m.node_tree.nodes.clear(); m.node_tree.nodes.new("ShaderNodeBsdfPrincipled")
for me in bpy.data.meshes:
    while me.color_attributes: me.color_attributes.remove(me.color_attributes[0])
for me in bpy.data.meshes:                        # no empty sub-meshes: drop the lamp slot where nothing uses it
    if len(me.materials) > 1 and not any(p.material_index for p in me.polygons): me.materials.pop(index=1)
os.makedirs(out, exist_ok=True)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.fbx(filepath=os.path.join(out, "ArmoredLocomotive.fbx"), path_mode='STRIP', apply_scale_options='FBX_SCALE_UNITS',
                         bake_space_transform=True, axis_forward='-Z', axis_up='Y', object_types={'MESH', 'EMPTY'}, mesh_smooth_type='FACE', use_tspace=False)
print("EXPORTED", out)
