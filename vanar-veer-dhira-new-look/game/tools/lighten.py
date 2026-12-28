# lighten.py: phone-light copies of the CC0 nature models. Blender -b --factory-startup -P lighten.py -- <cc0_nature folder> <out folder> [name ...]
import bpy,sys,os,random,math
import numpy as np
a=sys.argv[sys.argv.index('--')+1:];D,O=a[:2];only=a[2:]
# name: (triangles per part, parts to keep or None)
R={'pachira_aquatica_01':(3500,None),'fern_02':(900,None),'shrub_02':(1500,None),'shrub_04':(1500,None),'anthurium_botany_01':(900,None),'calathea_orbifolia_01':(900,None),'periwinkle_plant':(900,None),
'rock_moss_set_01':(900,None),'rock_moss_set_02':(900,None),'boulder_01':(1500,None),'rock_face_01':(3500,None),'rock_face_02':(3500,None),'mountainside':(7000,None),'tree_stump_01':(1500,None),'grass_bermuda_01':(400,None),'weed_plant_02':(500,None),'shrub_03':(1200,None)}
def tris(o):return sum(len(p.vertices)-2 for p in o.data.polygons)
def load(n):
    for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
    bpy.ops.import_scene.gltf(filepath=f'{D}/{n}/{n}.gltf');L=[o for o in bpy.data.objects if o.type=='MESH']
    for o in L:
        w=o.matrix_world.copy();o.parent=None;o.data=o.data.copy();o.data.transform(w);o.matrix_world.identity()
    return L
def cut(o,n):
    t=tris(o)
    if t>n:
        bpy.context.view_layer.objects.active=o;m=o.modifiers.new('d','DECIMATE');m.ratio=n/t;bpy.ops.object.modifier_apply(modifier='d')
def leaves(o,keep,grow):
    """thin a leafy mesh: keep a share of the loose leaves and enlarge each round its own middle"""
    me=o.data;nv=len(me.vertices);co=np.zeros(nv*3);me.vertices.foreach_get('co',co);co=co.reshape(-1,3);e=np.zeros(len(me.edges)*2,int);me.edges.foreach_get('vertices',e);e=e.reshape(-1,2);l=np.arange(nv)
    while True:
        q=l.copy();np.minimum.at(q,e[:,0],l[e[:,1]]);np.minimum.at(q,e[:,1],l[e[:,0]]);q=q[q]
        if (q==l).all():break
        l=q
    u,inv,c=np.unique(l,return_inverse=True,return_counts=True);k=np.random.default_rng(4).random(len(u))<keep
    m=np.stack([np.bincount(inv,co[:,i])/c for i in range(3)],1);co=m[inv]+(co-m[inv])*grow;me.vertices.foreach_set('co',co.ravel())
    import bmesh;b=bmesh.new();b.from_mesh(me);b.verts.ensure_lookup_table();bmesh.ops.delete(b,geom=[v for v in b.verts if not k[inv[v.index]]],context='VERTS');b.to_mesh(me);b.free();print('LEAVES',len(u),'kept',int(k.sum()))
def out(n):
    for o in bpy.data.objects:o.select_set(o.type=='MESH')
    bpy.ops.export_scene.gltf(filepath=f'{O}/{n}.glb',export_format='GLB',use_selection=True,export_image_format='AUTO',export_apply=True)
    L=[o for o in bpy.data.objects if o.type=='MESH'];print('LIGHT',n,len(L),'parts',sum(map(tris,L)),'tris',round(os.path.getsize(f'{O}/{n}.glb')/1e6,2),'MB')
for n,(t,_) in R.items():
    if only and n not in only:continue
    for o in load(n):
        cut(o,t);b=[v.co for v in o.data.vertices];c=[(min(v[i] for v in b)+max(v[i] for v in b))/2 for i in range(3)];z=min(v[2] for v in b)
        for v in o.data.vertices:v.co.x-=c[0];v.co.y-=c[1];v.co.z-=z
    out(n)
if not only or 'island_tree_02' in only:
    o=load('island_tree_02')[0];bpy.context.view_layer.objects.active=o;o.select_set(True);print('MATS',[m.name for m in o.data.materials]);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.separate(type='MATERIAL');bpy.ops.object.mode_set(mode='OBJECT')
    for p in [x for x in bpy.data.objects if x.type=='MESH']:
        m=p.data.materials[0].name.lower();print('PART',m,tris(p))
        if 'lea' in m or 'twig' in m:leaves(p,.05,3.2);cut(p,9000)
        else:cut(p,4500)
    out('island_tree_02')
