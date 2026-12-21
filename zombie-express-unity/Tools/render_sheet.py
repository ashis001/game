# Renders a contact sheet of models: blender -b -P render_sheet.py -- <models_dir> <out.png> name1,name2,... [cols]
import bpy, sys, os, math, mathutils
a = sys.argv[sys.argv.index("--")+1:]
root, out, names = a[0], a[1], a[2].split(",")
cols = int(a[3]) if len(a) > 3 else len(names)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
x = 0.0; row_y = 0.0; maxd = 0; i = 0
for n in names:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.join(root, n, n + ".fbx"))
    new = [o for o in bpy.data.objects if o not in before]
    bpy.context.view_layer.update()
    mn = mathutils.Vector((1e9,)*3); mx = mathutils.Vector((-1e9,)*3)
    for o in new:
        if o.type != 'MESH': continue
        for c in o.bound_box:
            w = o.matrix_world @ mathutils.Vector(c)
            mn = mathutils.Vector(map(min, mn, w)); mx = mathutils.Vector(map(max, mx, w))
    size = mx - mn
    s = 1.0
    if n.startswith(("Zombie", "Survivor")): s = 2.0 / max(size.z, 0.01) if size.z > 0 else 1
    roots = [o for o in new if o.parent is None]
    span = max(size.x, size.y) * s
    for o in roots:
        o.scale = o.scale * s
        o.location = o.location + mathutils.Vector((x - (mn.x + mx.x) / 2 * s, row_y - (mn.y + mx.y) / 2 * s, -mn.z * s))
    x += span + 1.5
    i += 1
    if i % cols == 0: row_y -= 14; x = 0
sun = bpy.data.lights.new("sun", 'SUN'); sun.energy = 4; so = bpy.data.objects.new("sun", sun)
so.rotation_euler = (math.radians(50), 0, math.radians(35)); sc.collection.objects.link(so)
bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, 0))
pm = bpy.data.materials.new("floor"); pm.use_nodes = True
pm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.08, 0.1, 0.12, 1)
bpy.context.object.data.materials.append(pm)
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.35, 0.4, 0.45, 1)
w.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.8
allm = [o for o in bpy.data.objects if o.type == 'MESH' and o.name != "Plane"]
mn = mathutils.Vector((1e9,)*3); mx = mathutils.Vector((-1e9,)*3)
for o in allm:
    for c in o.bound_box:
        wv = o.matrix_world @ mathutils.Vector(c); mn = mathutils.Vector(map(min, mn, wv)); mx = mathutils.Vector(map(max, mx, wv))
ctr = (mn + mx) / 2
cam = bpy.data.cameras.new("cam"); cam.type = 'ORTHO'; cam.ortho_scale = max(mx.x - mn.x, (mx.y - mn.y) * 1.6) * 1.1
co = bpy.data.objects.new("cam", cam); sc.collection.objects.link(co); sc.camera = co
d = mathutils.Vector((-0.55, -1, 0.9)).normalized()
co.location = ctr + d * 80
co.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE_NEXT'
sc.render.resolution_x, sc.render.resolution_y = 1800, 900
sc.view_settings.view_transform = 'AgX'
sc.render.filepath = out
bpy.ops.render.render(write_still=True)
print("RENDERED", out)
