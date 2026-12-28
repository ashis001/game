# blender -b -P tools/light_scan.py -- <in.gltf> <out.glb> <triangles>: a light copy of a scan for the game
import bpy,sys
i,o,n=sys.argv[sys.argv.index('--')+1:];bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=i)
for b in[b for b in bpy.data.objects if b.type=='MESH']:
    t=sum(len(p.vertices)-2 for p in b.data.polygons);m=b.modifiers.new('d','DECIMATE');m.ratio=int(n)/t
bpy.ops.export_scene.gltf(filepath=o,export_apply=True,export_tangents=True)
