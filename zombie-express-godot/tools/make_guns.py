# Models the armoury (SMG, light machine gun, marksman rifle, revolver) and the pipe bomb, and renders their icons.
# blender -b --factory-startup -P tools/make_guns.py -- <project dir>
import bpy, bmesh, sys, math
from mathutils import Vector
OUT = sys.argv[sys.argv.index('--') + 1]
def mat(n, c, rough, metal):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal; return m
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); global M
    M = {'steel': mat('GunSteel', (.055, .058, .065), .38, .85), 'dark': mat('GunDark', (.018, .019, .021), .55, .3), 'worn': mat('GunWorn', (.17, .17, .18), .33, .95),
         'wood': mat('GunWood', (.15, .065, .028), .5, 0), 'tan': mat('GunTan', (.16, .125, .075), .7, 0), 'brass': mat('GunBrass', (.55, .33, .09), .3, 1), 'glass': mat('GunGlass', (.03, .09, .13), .06, .5),
         'red': mat('BombRed', (.55, .03, .02), .45, 0), 'tape': mat('BombTape', (.04, .04, .045), .8, 0)}
def fin(o, m, bev):
    o.data.materials.append(M[m])
    if bev: b = o.modifiers.new('b', 'BEVEL'); b.width = bev; b.segments = 2; b.limit_method = 'ANGLE'; b.angle_limit = .7
    return o
def box(m, x, z, w, h, d, rot=0, bev=.004, y=0, taper=None):
    """centre x,z; w along the barrel, h up, d across; rot in degrees; taper scales the far (-x) end's height"""
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z)); o = bpy.context.object; o.scale = (w, d, h); bpy.ops.object.transform_apply(location=False, rotation=False)
    if taper:
        for v in o.data.vertices:
            if v.co.x < 0: v.co.z = v.co.z * taper[0] + taper[1]
    o.rotation_euler.y = math.radians(rot); return fin(o, m, bev)
def cyl(m, x, z, r, l, axis='x', n=20, bev=.0015, y=0, r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r if r2 is None else r2, depth=l, location=(x, y, z)); o = bpy.context.object
    if axis == 'x': o.rotation_euler.y = math.pi / 2
    if axis == 'y': o.rotation_euler.x = math.pi / 2
    return fin(o, m, bev)
def poly(m, pts, d, bev=.004, y=0):
    """side profile (x,z points) given a thickness"""
    me = bpy.data.meshes.new('p'); o = bpy.data.objects.new('p', me); bpy.context.collection.objects.link(o); bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((p[0], y - d / 2, p[1])) for p in pts]); r = bmesh.ops.extrude_face_region(bm, geom=[f]); bmesh.ops.translate(bm, vec=(0, d, 0), verts=[v for v in r['geom'] if isinstance(v, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); return fin(o, m, bev)
def rail(m, x0, x1, z, w=.022):
    n = int((x1 - x0) / .016)
    for i in range(n): box(m, x0 + (i + .5) * (x1 - x0) / n, z, .009, .007, w, bev=0)
    box(m, (x0 + x1) / 2, z - .005, x1 - x0, .006, w * .8, bev=0)
def guard(m, x, z, w=.075, h=.045):
    pts = [(x - w / 2, z), (x - w / 2 + .01, z - h), (x + w / 2 - .008, z - h), (x + w / 2, z)]
    for a, b in zip(pts, pts[1:]):
        c = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); l = math.dist(a, b); box(m, c[0], c[1], l + .005, .005, .013, rot=-math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])), bev=.001)
    box('worn', x + .004, z - .018, .006, .026, .007, rot=12, bev=.001)

def smg():
    box('steel', .02, .1, .34, .058, .046); box('dark', .05, .064, .26, .028, .04); rail('dark', -.12, .17, .134)
    cyl('steel', .275, .103, .019, .17); [cyl('dark', .215 + i * .024, .103, .0215, .008) for i in range(6)]; cyl('worn', .375, .103, .010, .05); cyl('dark', .405, .103, .014, .03)
    poly('dark', [(-.075, .055), (-.03, .055), (-.045, -.045), (-.092, -.04)], .032, .007); guard('dark', .0, .052)
    poly('dark', [(.055, .055), (.1, .055), (.108, -.04), (.122, -.13), (.078, -.137), (.064, -.04)], .025); [box('steel', .09 + i * .004, -.02 - i * .025, .036, .004, .0265, rot=6, bev=0) for i in range(4)]
    box('dark', .185, .045, .03, .075, .028, rot=8, bev=.008)                                                       # fore grip
    for y in (-.017, .017): box('worn', -.235, .112, .2, .009, .006, y=y, bev=.001)
    poly('dark', [(-.345, .128), (-.325, .128), (-.325, .02), (-.35, .01)], .04, .006)
    box('dark', .02, .155, .062, .03, .034); cyl('glass', .053, .157, .0115, .004); box('worn', .03, .11, .05, .012, .048, bev=.001)
def lmg():
    box('steel', -.02, .1, .4, .075, .056); box('dark', -.02, .148, .34, .024, .05, bev=.006); rail('dark', -.17, .1, .168)
    cyl('steel', .42, .108, .0135, .5); cyl('dark', .69, .108, .021, .075); [cyl('worn', .665 + i * .018, .108, .0225, .005) for i in range(4)]
    box('dark', .275, .098, .22, .056, .05, bev=.01); [box('steel', .195 + i * .034, .112, .018, .014, .052, bev=.001) for i in range(6)]
    cyl('worn', .4, .073, .008, .28); box('dark', .53, .13, .012, .055, .01); poly('worn', [(.05, .17), (.06, .205), (.2, .205), (.21, .17), (.195, .17), (.185, .19), (.075, .19), (.065, .17)], .014, .003)
    for y in (-.03, .03): o = box('worn', .5, .0, .012, .19, .010, rot=-18, y=y * 1.5, bev=.001); o.rotation_euler.x = math.radians(16 if y > 0 else -16)
    box('tan', .03, -.005, .13, .13, .1, bev=.012); box('dark', .03, .062, .1, .012, .07)
    for i in range(7): cyl('brass', -.005 + i * .0, .1 - i * .004, .0055, .05, 'x', 10, 0, y=-.034 - i * .0085)
    poly('dark', [(-.13, .06), (-.085, .06), (-.1, -.045), (-.148, -.04)], .034, .008); guard('dark', -.055, .06)
    poly('dark', [(-.22, .132), (-.22, .068), (-.3, .055), (-.43, -.005), (-.45, .0), (-.45, .132)], .042, .009); box('steel', -.455, .066, .012, .13, .045)
def rifle():
    box('steel', -.03, .1, .26, .046, .04); cyl('steel', .36, .106, .0125, .56); cyl('dark', .675, .106, .0195, .1); [cyl('worn', .65 + i * .022, .106, .0205, .004) for i in range(3)]
    poly('wood', [(.4, .098), (.4, .07), (.16, .048), (-.12, .05), (-.15, .062), (-.15, .088), (.16, .092)], .045, .01)
    poly('wood', [(-.13, .095), (-.12, .05), (-.155, -.035), (-.2, -.035), (-.205, .02), (-.27, .015), (-.5, -.05), (-.515, .088), (-.3, .108), (-.2, .085)], .042, .011); box('dark', -.518, .02, .015, .138, .043)
    box('wood', -.36, .112, .14, .02, .036, bev=.008); poly('dark', [(-.005, .055), (.06, .055), (.055, -.03), (.0, -.025)], .026); guard('dark', -.08, .052)
    cyl('dark', .02, .182, .017, .25); cyl('dark', .165, .182, .026, .08, r2=.026); cyl('dark', .118, .182, .017, .03, r2=.026); cyl('dark', -.125, .182, .0225, .06); cyl('glass', .206, .182, .0225, .003); cyl('glass', -.156, .182, .0185, .003); cyl('worn', .02, .206, .012, .026, 'z'); cyl('worn', .02, .182, .010, .05, 'y')
    for x in (-.06, .09): box('steel', x, .142, .022, .05, .026)
    cyl('worn', -.1, .1, .0055, .06, 'y', y=-.04); bpy.ops.mesh.primitive_uv_sphere_add(radius=.012, location=(-.1, -.072, .1), segments=14, ring_count=8); fin(bpy.context.object, 'dark', 0)
    for y in (-.02, .02): box('worn', .3, .06, .19, .009, .009, y=y, rot=4, bev=.001)
def revolver():
    poly('worn', [(-.075, .1), (-.062, .128), (.07, .128), (.075, .06), (.0, .048), (-.06, .055)], .026, .004); cyl('steel', .015, .092, .0265, .068, n=24)
    for i in range(6): a = i * math.pi / 3; cyl('dark', .015, .092 + .0268 * math.sin(a), .0055, .05, 'x', 8, 0, y=.0268 * math.cos(a))
    cyl('worn', .165, .11, .0125, .2); box('worn', .165, .088, .19, .018, .018); box('worn', .16, .126, .2, .01, .011); box('dark', .25, .137, .018, .013, .005, bev=.001); cyl('dark', .266, .11, .0078, .002)
    poly('wood', [(-.075, .095), (-.045, .058), (-.075, -.02), (-.085, -.045), (-.14, -.035), (-.118, .03), (-.1, .08)], .033, .009); poly('steel', [(-.088, .098), (-.055, .118), (-.07, .15), (-.102, .154), (-.084, .13)], .01, .002); guard('worn', -.012, .052, .07, .04)
def bomb():
    cyl('steel', 0, .16, .042, .26, 'z', 24); [cyl('worn', 0, z, .049, .035, 'z', 6) for z in (.035, .285)]; cyl('tape', 0, .16, .0445, .07, 'z', 24)
    box('dark', .052, .165, .03, .1, .06); box('red', .069, .19, .006, .026, .038, bev=.001)
    for y, c in ((-.018, 'red'), (.0, 'brass'), (.018, 'red')): cyl(c, .05, .245, .0045, .09, 'z', 8, 0, y=y)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.013, location=(.07, 0, .135), segments=12, ring_count=8); fin(bpy.context.object, 'red', 0)

def finish(name, icon):
    for o in bpy.data.objects: o.select_set(True)
    bpy.context.view_layer.objects.active = bpy.data.objects[0]; bpy.ops.object.convert(target='MESH'); bpy.ops.object.transform_apply(); bpy.ops.object.join(); o = bpy.context.object; o.name = name; o.data.name = name
    bpy.ops.object.shade_auto_smooth(angle=.6)
    for md in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=md.name)
    bpy.ops.export_scene.gltf(filepath=f'{OUT}/models/{name}.glb', export_format='GLB', use_selection=True, export_yup=True, export_animations=False)
    xs = [v.co for v in o.data.vertices]; lo = Vector([min(v[i] for v in xs) for i in range(3)]); hi = Vector([max(v[i] for v in xs) for i in range(3)]); print('GUN', name, [round(a, 3) for a in hi - lo], 'min', [round(a, 3) for a in lo], 'tris', sum(len(p.vertices) - 2 for p in o.data.polygons))
    s = bpy.context.scene; c = (lo + hi) / 2; cd = bpy.data.cameras.new('c'); cd.type = 'ORTHO'; w, h = hi.x - lo.x, hi.z - lo.z
    def shot(path, rx, ry, scale, flat=True):
        cam = bpy.data.objects.new('c', cd); s.collection.objects.link(cam); cd.ortho_scale = scale; s.camera = cam; s.render.resolution_x, s.render.resolution_y = rx, ry
        cam.location = c + (Vector((0, -3, 0)) if flat else Vector((1.6, -2.4, 1.0))); cam.rotation_euler = (c - cam.location).to_track_quat('-Z', 'Y').to_euler(); s.render.film_transparent = flat; s.render.filepath = path; bpy.ops.render.render(write_still=True)
    s.render.engine = 'BLENDER_WORKBENCH'; sh = s.display.shading; sh.light = 'STUDIO'; sh.color_type = 'SINGLE'; sh.single_color = (.93, .93, .9); sh.show_cavity = True; sh.cavity_type = 'BOTH'; s.view_settings.view_transform = 'Standard'
    shot(f'{OUT}/ui/icons/{icon}.png', 384, 192, max(w * 1.03, h * 2.06), True)
for f, n in ((smg, 'SMG'), (lmg, 'LMG'), (rifle, 'MarksmanRifle'), (revolver, 'Revolver'), (bomb, 'PipeBomb')): reset(); f(); finish(n, 'w_' + n)
