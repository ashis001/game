# join_parts.py: makes one surface out of parts that were only pushed into each other (arm + chest, fingers + palm, nose + head, spout + pot, branch + trunk).
# Blender -b -P join_parts.py -- in.glb out.glb jobs.json [turn]     turn: 'up' when the model lies on its back
# jobs: [{"box":[[x0,y0,z0],[x1,y1,z1]], "materials":["Cloth"], "grid":0.006, "soft":6, "seam":0.03, "triangles":900, "fill":0, "not":[]}]   Blender axes, metres
#   box: pieces lying completely inside it are joined   grid: about a third of the thinnest part   soft: smoothing rounds near a seam   seam: how far from a seam it reaches   not: list of boxes whose pieces stay out, such as lips   fill: fills the notch at a seam, metres; 0 for fingers, or they grow together
import bpy,bmesh,sys,json,math,numpy as np
from mathutils import Matrix,Vector
from mathutils.bvhtree import BVHTree
a=sys.argv[sys.argv.index('--')+1:];jobs=json.load(open(a[2]));bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=a[0])
ms=[o for o in bpy.data.objects if o.type=='MESH']
bpy.context.view_layer.update()
def sel(l):
    bpy.ops.object.select_all(action='DESELECT')
    for o in l:o.select_set(True)
    bpy.context.view_layer.objects.active=l[0]
sel(ms)
if len(ms)>1:bpy.ops.object.join()
ob=bpy.context.view_layer.objects.active;m=ob.matrix_world.copy();ob.parent=None;ob.matrix_world=Matrix();ob.data.transform((Matrix.Rotation(-math.pi/2,4,'X') if 'up' in a[3:] else Matrix())@m)
def tris(o):o.data.calc_loop_triangles();return len(o.data.loop_triangles)
bm=bmesh.new();bm.from_mesh(ob.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=1e-6);bm.to_mesh(ob.data);bm.free();ob.data.update()
def pieces(bm):
    seen=set()
    for v in bm.verts:
        if v in seen:continue
        st=[v];seen.add(v);c=[]
        while st:
            x=st.pop();c.append(x)
            for e in x.link_edges:
                y=e.other_vert(x)
                if y not in seen:seen.add(y);st.append(y)
        yield c
for J in jobs:
    lo,hi=J['box'];want=set(J.get('materials',[]));names=[m.name for m in ob.data.materials]
    bm=bmesh.new();bm.from_mesh(ob.data);take=[]
    inside=lambda c,b:all(b[0][k]-1e-6<=v.co[k]<=b[1][k]+1e-6 for v in c for k in range(3))
    for c in pieces(bm):
        if not any(inside(c,b) for b in J.get('not',[])) and all(lo[k]-1e-6<=v.co[k]<=hi[k]+1e-6 for v in c for k in range(3)):
            fs={f for v in c for f in v.link_faces}
            if not want or all(names[f.material_index] in want for f in fs):take.append((c,fs))
    print('JOB',J['box'],len(take),'pieces')
    assert len(take)>1,'nothing to join: check the box and the materials'
    ca=ob.data.color_attributes[0] if ob.data.color_attributes else None;cn,ct,cd=(ca.name,ca.data_type,ca.domain) if ca else ('','','');ca=bool(ca);trees=[];src=[]
    lay=(bm.loops.layers.float_color or bm.loops.layers.color) if ca and cd=='CORNER' else (bm.verts.layers.float_color or bm.verts.layers.color) if ca else None
    L=lay.get(cn) if lay else None;keep=bmesh.new();idx=0
    for c,fs in take:
        vs=[v.co.copy() for v in c];ix={v:i for i,v in enumerate(c)};fl=[[ix[v] for v in f.verts] for f in fs];col=[]
        for f in fs:col.append((f.material_index,[Vector((l[L] if cd=='CORNER' else l.vert[L])) for l in f.loops] if L else None))
        trees.append(BVHTree.FromPolygons(vs,fl));src.append((vs,fl,col));nv=[keep.verts.new(v) for v in vs]
        for f in fl:
            try:keep.faces.new([nv[i] for i in f])
            except ValueError:pass
    bmesh.ops.delete(bm,geom=[v for c,_ in take for v in c],context='VERTS');bm.to_mesh(ob.data);bm.free()
    me=bpy.data.meshes.new('join');bmesh.ops.recalc_face_normals(keep,faces=keep.faces);keep.to_mesh(me);keep.free();o=bpy.data.objects.new('join',me);bpy.context.scene.collection.objects.link(o);sel([o])
    def vox():r=o.modifiers.new('r','REMESH');r.mode='VOXEL';r.voxel_size=J['grid'];bpy.ops.object.modifier_apply(modifier='r')
    def grow(x):r=o.modifiers.new('g','DISPLACE');r.mid_level=0;r.strength=x;bpy.ops.object.modifier_apply(modifier='g')
    vox()
    if J.get('fill'):
        for x in(J['fill'],-J['fill']):grow(x);vox() # swell and shrink: the notch at the seam stays filled
    # a seam is where two old pieces are both near: smooth only there, so that the rest keeps its shape
    g=o.vertex_groups.new(name='seam');s=J.get('seam',.03);w0=[]
    for v in o.data.vertices:
        d=sorted((t.find_nearest(v.co)[3] or 0) for t in trees);w=max(0,1-d[1]/s);w0.append(w);g.add([v.index],w,'REPLACE')
    b=o.modifiers.new('s','SMOOTH');b.factor=.5;b.iterations=J.get('soft',6);b.vertex_group='seam';bpy.ops.object.modifier_apply(modifier='s')
    n=tris(o);d=o.modifiers.new('d','DECIMATE');d.ratio=min(1,J['triangles']/n);d.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
    for mt in ob.data.materials:o.data.materials.append(mt)
    def near(p):
        b=min(((t.find_nearest(p),i) for i,t in enumerate(trees)),key=lambda q:q[0][3]);(q,_,f,_),i=b;vs,fl,col=src[i];mi,cl=col[f]
        if cl is None:return mi,None
        w=[1/max((vs[k]-q).length,1e-5)**2 for k in fl[f]];return mi,sum((c*x for c,x in zip(cl,w)),Vector((0,0,0,0)))/sum(w)
    for f in o.data.polygons:f.material_index=near(f.center)[0];f.use_smooth=True
    if ca:
        vc=[near(v.co)[1] for v in o.data.vertices];cc=o.data.color_attributes.new(cn,ct,cd);at='color_srgb' if ct=='BYTE_COLOR' else 'color'
        if cd=='CORNER':
            for l in o.data.loops:setattr(cc.data[l.index],at,vc[l.vertex_index])
        else:
            for i,c in enumerate(vc):setattr(cc.data[i],at,c)
    print('  joined',n,'->',tris(o),'triangles');sel([ob,o]);bpy.context.view_layer.objects.active=ob;bpy.ops.object.join()
print('TOTAL',tris(ob));sel([ob])
bpy.ops.export_scene.gltf(filepath=a[1],export_yup=True,export_animations=False,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
