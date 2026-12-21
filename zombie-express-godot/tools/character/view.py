"""Contact strip of an exported zombie: blender -b -P view.py -- <model folder> <out.png> [clip@fraction[@yaw[@zoom]] ...]"""
import bpy, os, sys, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; D, OUT, SHOTS = a[0].rstrip('/'), a[1], a[2:] or ["rest@0@20", "Walk@.3@35", "Run@.3@60", "Attack@.5@20", "Scream@.5@15@head"]
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
n = os.path.basename(D); bpy.ops.import_scene.fbx(filepath=f"{D}/{n}.fbx"); rig = next(o for o in bpy.data.objects if o.type == 'ARMATURE'); ob = next(o for o in bpy.data.objects if o.type == 'MESH')
print('Z', n, 'actions', sorted(x.name.split('|')[-1] for x in bpy.data.actions), 'rig scale', [round(v, 3) for v in rig.matrix_world.to_scale()], 'dims', [round(v, 2) for v in ob.dimensions], 'mats', [m.name for m in ob.data.materials])
for m in ob.data.materials:
    m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); b = nt.nodes.new("ShaderNodeBsdfPrincipled"); o = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(b.outputs[0], o.inputs[0])
    if "Sore" in m.name:
        c = (.30, .42, .06, 1) if "Green" in m.name else (.62, .20, .03, 1); b.inputs["Base Color"].default_value = c; b.inputs["Emission Color"].default_value = c; b.inputs["Emission Strength"].default_value = .5; b.inputs["Roughness"].default_value = .25; continue
    def tex(s, cs):
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(f"{D}/z_{s}.png"); t.image.colorspace_settings.name = cs; return t
    nt.links.new(tex("albedo", "sRGB").outputs[0], b.inputs[0]); k = tex("mask", "Non-Color"); k.image.alpha_mode = 'CHANNEL_PACKED'; inv = nt.nodes.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1
    sep = nt.nodes.new("ShaderNodeSeparateColor"); nt.links.new(k.outputs[0], sep.inputs[0]); nt.links.new(sep.outputs[1], b.inputs["Roughness"]); nt.links.new(sep.outputs[0], b.inputs["Metallic"]); nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(tex("normal", "Non-Color").outputs[0], nm.inputs["Color"]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 24; sc.render.resolution_x, sc.render.resolution_y = 420, 620; sc.view_settings.view_transform = 'AgX'
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.30, .34, .40, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .9
def sun(e, rot, col):
    l = bpy.data.lights.new("s", 'SUN'); l.energy = e; l.color = col; l.angle = .05; o = bpy.data.objects.new("s", l); o.rotation_euler = rot; sc.collection.objects.link(o)
sun(4.2, (.75, 0, -.7), (1, .88, .72)); sun(1.2, (1.1, 0, 2.6), (.6, .75, 1))
bpy.ops.mesh.primitive_plane_add(size=30); g = bpy.data.materials.new("g"); g.use_nodes = True; g.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (.12, .11, .09, 1); g.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1; bpy.context.object.data.materials.append(g)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.sensor_fit = 'VERTICAL'; files = []; H = ob.dimensions.z
for i, s in enumerate(SHOTS):
    p = s.split('@') + [None] * 3; act = next((x for x in bpy.data.actions if x.name.split('|')[-1] == p[0]), None)
    rig.data.pose_position = 'POSE' if act else 'REST'
    if act:
        rig.animation_data_create(); rig.animation_data.action = act; rig.animation_data.action_slot = act.slots[0]; f0, f1 = act.frame_range; sc.frame_set(int(f0 + (f1 - f0) * float(p[1])))
    bpy.context.view_layer.update(); yaw = math.radians(float(p[2] or 25)); head = p[3] == "head"
    hb = next(b for b in rig.pose.bones if b.name.endswith(":Head")); c = (rig.matrix_world @ hb.matrix).translation + Vector((0, 0, .08)) if head else Vector((0, 0, H * .5)); d = .95 if head else H * 2.55
    el = float(p[4]) if p[4] else .18; cam.location = c + Vector((math.sin(yaw) * math.cos(el), -math.cos(yaw) * math.cos(el), math.sin(el))) * d; cam.rotation_euler = (c - cam.location).to_track_quat('-Z', 'Y').to_euler(); cam.data.lens = 50
    sc.render.filepath = f"{OUT}.{i}.png"; bpy.ops.render.render(write_still=True); files.append(sc.render.filepath)
import numpy as np
A = [np.array(bpy.data.images.load(f).pixels[:]).reshape(620, 420, 4) for f in files]; A = np.concatenate(A, 1); im = bpy.data.images.new("o", A.shape[1], 620); im.pixels.foreach_set(A.astype(np.float32).ravel()); im.filepath_raw = OUT; im.file_format = 'PNG'; im.save(); [os.remove(f) for f in files]
