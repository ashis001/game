# parts.py: bring sculpted parts into Blender and make their light game versions.
# H_<name> = high detail part, only used for its looks. L_<name> = light part that goes into the game.
import bpy,bmesh,json,os,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
C=bpy.context;D=bpy.data
def log(*a):print('P',*a,flush=True)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(x,float)-a)/(b-a),0,1))
def clean():
    """an empty file"""
    for o in list(D.objects):D.objects.remove(o,do_unlink=True)
    D.orphans_purge(do_recursive=True)
def act(o,others=()):
    for x in C.selected_objects:x.select_set(False)
    for q in(o,*others):q.hide_set(False);q.select_set(True)
    C.view_layer.objects.active=o
def co(o):a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',a);return a.reshape(-1,3)
def put(o,a):o.data.vertices.foreach_set('co',np.asarray(a,float).ravel());o.data.update()
def normals(o):a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('normal',a);return a.reshape(-1,3)
def tris(o):return sum(len(p.vertices)-2 for p in o.data.polygons)
def link(o):C.scene.collection.objects.link(o);return o
def smooth(o):o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons));o.data.update()
# ---------------------------------------------------------------- materials: the same looks as the sculpting kit's load.js
MAT=dict(Hide=dict(r=.5,sss=.07,coat=.06,mix=(.42,46),bump=(.42,1.1,150),pores=1),Hair=dict(r=.42,strands=1),Skin=dict(r=.5,sss=.25,mix=(.10,60),bump=(.10,.5,420)),Fur=dict(r=.66,sss=.08,sheen=.3,strands=1),Eye=dict(r=.08,coat=1),Cloth=dict(r=.85,sheen=.18,mix=(.24,24),weave=1),Silk=dict(r=.42,sheen=.3,mix=(.14,18),weave=1),Leather=dict(r=.5,coat=.12,mix=(.6,40),bump=(.4,1.2,170)),Shell=dict(r=.3,sss=.15,coat=.35,bump=(.12,.8,60)),Wood=dict(r=.55,coat=.15,mix=(.5,36),bump=(.2,.8,120)),
 Gold=dict(r=.27,metal=1,mix=(.25,30),bump=(.10,.5,90),vary=.16),Metal=dict(r=.34,metal=1,mix=(.4,30),bump=(.16,.8,90),vary=.3),Iron=dict(r=.46,metal=.85,mix=(.6,34),bump=(.3,1.1,70),vary=.3),Stone=dict(r=.88,mix=(.5,18),bump=(.6,3,70)),Clay=dict(r=.8,mix=(.3,26),bump=(.35,1.2,150)),Leaf=dict(r=.6,sss=.2,sheen=.1,mix=(.35,40),bump=(.25,.8,130)),Gem=dict(r=.08,coat=1),Glow=dict(r=.6,glow=1.6),Paint=dict(r=.45,coat=.2,mix=(.12,20)))
def material(kind,U=1.0):
    """material that takes its colour from the 'Color' attribute. U = size of the character compared with 1.45 m"""
    name='K_'+kind
    if name in D.materials:return D.materials[name]
    v=MAT[kind];m=D.materials.new(name);m.use_nodes=True;t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');N=t.nodes.new;L=t.links.new
    a=N('ShaderNodeVertexColor');a.layer_name='Color';L(a.outputs['Color'],b.inputs['Base Color'])
    for k,x in(('Roughness',v.get('r')),('Subsurface Weight',v.get('sss',0)),('Subsurface Scale',.014*U),('Coat Weight',v.get('coat',0)),('Coat Roughness',.08),('Sheen Weight',v.get('sheen',0)),('Sheen Roughness',.4),('Metallic',v.get('metal',0))):b.inputs[k].default_value=x
    if v.get('glow'):L(a.outputs['Color'],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=v['glow']
    def mt(op,x,y=None):
        n=N('ShaderNodeMath');n.operation=op
        for i,q in enumerate((x,y)):
            if q is None:continue
            if isinstance(q,(int,float)):n.inputs[i].default_value=q
            else:L(q,n.inputs[i])
        return n.outputs[0]
    crd=N('ShaderNodeTexCoord').outputs['Object']
    def nz(s,d=3):n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=s/U;n.inputs['Detail'].default_value=d;L(crd,n.inputs['Vector']);return n.outputs[0]
    h=mul=None;st,di=.3,.7
    if v.get('strands'):ph=mt('ADD',mt('MULTIPLY',a.outputs['Alpha'],95),mt('MULTIPLY',nz(60,2),3.5));h=mt('ADD',mt('MULTIPLY',mt('SINE',ph),.6),mt('MULTIPLY',mt('SINE',mt('MULTIPLY',ph,2.37)),.4));st=.55;mul=mt('ADD',mt('MULTIPLY',h,.16),mt('ADD',mt('MULTIPLY',nz(14,2),.35),.83))
    if v.get('weave'):x=N('ShaderNodeSeparateXYZ');L(crd,x.inputs[0]);f=2100/U**.5;h=mt('ADD',mt('MULTIPLY',mt('MULTIPLY',mt('SINE',mt('MULTIPLY',mt('ADD',x.outputs[0],x.outputs[1]),f)),mt('SINE',mt('MULTIPLY',x.outputs[2],f))),.3),mt('MULTIPLY',nz(45,4),1.1));di=1.1
    if v.get('bump'):
        st,di,g=v['bump'];h=nz(g,4)
        if v.get('pores'):w=N('ShaderNodeTexVoronoi');w.inputs['Scale'].default_value=230/U;L(crd,w.inputs['Vector']);h=mt('ADD',mt('MULTIPLY',h,1.1),mt('MULTIPLY',w.outputs[0],.7))
    if h is not None:n=N('ShaderNodeBump');L(h,n.inputs['Height']);n.inputs['Strength'].default_value=st;n.inputs['Distance'].default_value=di*.001*U;L(n.outputs[0],b.inputs['Normal'])
    if v.get('mix'):mul=mt('ADD',mt('MULTIPLY',nz(v['mix'][1],4),v['mix'][0]),1-v['mix'][0]/2)
    if v.get('vary'):L(mt('ADD',mt('MULTIPLY',nz(22,4),v['vary']),v['r']-v['vary']/2),b.inputs['Roughness'])
    if mul is not None:s=N('ShaderNodeVectorMath');s.operation='SCALE';L(a.outputs['Color'],s.inputs[0]);L(mul,s.inputs['Scale']);L(s.outputs[0],b.inputs['Base Color'])
    return m
def paint(o,col,kind=None,U=1.0):
    """col: one linear rgb, or a function of (points Nx3, normals Nx3) giving Nx3 or Nx4 linear colours (4th number = strand)"""
    n=len(o.data.vertices);c=np.asarray(col(co(o),normals(o)) if callable(col) else np.broadcast_to(col,(n,len(col))),float);c=np.c_[c,np.zeros(n)] if c.shape[1]==3 else c
    old=o.data.color_attributes.get('Color')
    if old:o.data.color_attributes.remove(old)
    a=o.data.color_attributes.new('Color','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.clip(c,0,None).astype(np.float32).ravel())
    if kind:o.data.materials.clear();o.data.materials.append(material(kind,U))
    return o
hexc=lambda h:np.array([(lambda c:c/12.92 if c<=.04045 else((c+.055)/1.055)**2.4)(int(h[i:i+2],16)/255) for i in(1,3,5)])
def load_sculpt(folder,only=None):
    """parts written by a sculpt.mjs model (Model.done) -> H_<name> objects. Plain Blender, no Baku needed"""
    info=json.load(open(folder+'/parts.json'));U=max(info['hi'][2]-info['lo'][2],.3)/1.45;out={}
    for p in info['parts']:
        if only and p['name'] not in only:continue
        r=lambda k,t:np.fromfile('%s/%s.%s'%(folder,p['name'],k),t)
        P=r('p',np.float32);F=r('f',np.int32);S=r('s',np.int32);K=r('c',np.float32);m=D.meshes.new('H_'+p['name']);m.vertices.add(len(P)//3);m.vertices.foreach_set('co',P);m.loops.add(len(F));m.loops.foreach_set('vertex_index',F);m.polygons.add(len(S));m.polygons.foreach_set('loop_start',np.r_[0,np.cumsum(S)[:-1]]);m.polygons.foreach_set('loop_total',S)
        m.update(calc_edges=True);m.validate();o=link(D.objects.new('H_'+p['name'],m));smooth(o)
        if len(K)==len(m.vertices)*4:m.color_attributes.new('Color','FLOAT_COLOR','POINT').data.foreach_set('color',K)
        m.materials.append(material(p['mat'],U));out[p['name']]=o;log('sculpt part',o.name,p['mat'],len(S),'faces')
    return out
# ---------------------------------------------------------------- making things light
def dup(o,new,keep_big=0):
    """a copy without colours or materials; keep_big drops loose pieces with fewer points"""
    q=o.copy();q.data=o.data.copy();q.name=q.data.name=new;q.parent=None;q.animation_data_clear();link(q)
    for c in list(q.data.color_attributes):q.data.color_attributes.remove(c)
    q.data.materials.clear()
    if keep_big:lab,cnt=pieces(q);cut(q,cnt[lab]<keep_big)
    return q
def pieces(o):
    """number of the loose piece each point belongs to, and the size of each piece"""
    n=len(o.data.vertices);e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);l=np.arange(n)
    while True:
        q=l.copy();np.minimum.at(q,e[:,0],l[e[:,1]]);np.minimum.at(q,e[:,1],l[e[:,0]]);q=q[q]
        if(q==l).all():break
        l=q
    _,lab,cnt=np.unique(l,return_inverse=True,return_counts=True);return lab.ravel(),cnt
def cut(o,kill):
    """delete the points marked True"""
    b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();bmesh.ops.delete(b,geom=[b.verts[i] for i in np.nonzero(kill)[0]],context='VERTS');b.to_mesh(o.data);b.free();return o
def drop(o,test):
    """delete the faces whose corners all pass test(points): skin hidden under cloth, for example"""
    t=test(co(o));b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();bmesh.ops.delete(b,geom=[f for f in b.faces if all(t[v.index] for v in f.verts)],context='FACES');b.to_mesh(o.data);b.free();return o
def mod(o,kind,**k):
    act(o);m=o.modifiers.new('m',kind)
    for a,b in k.items():setattr(m,a,b)
    bpy.ops.object.modifier_apply(modifier=m.name);return o
def heal(o):
    """cut out bad spots and patch them, so the quad tool accepts the mesh"""
    b=bmesh.new();b.from_mesh(o.data)
    for _ in range(12):
        bad={f for e in b.edges if len(e.link_faces)>2 or(len(e.link_faces)==2 and not e.is_contiguous) for f in e.link_faces}|{f for v in b.verts if not v.is_manifold and not v.is_boundary for f in v.link_faces};hole=[e for e in b.edges if e.is_boundary]
        if not bad and not hole:break
        if bad:bmesh.ops.delete(b,geom=list(bad),context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS')
        bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0);bmesh.ops.triangulate(b,faces=[f for f in b.faces if len(f.verts)>4])
    bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free();return o
def voxel(o,size,soften=0,factor=.5):
    """one closed skin over everything in o"""
    heal(o);mod(o,'REMESH',mode='VOXEL',voxel_size=size)
    if soften:mod(o,'SMOOTH',factor=factor,iterations=soften)
    return o
def quad(o,faces):
    """even four-sided faces: the best start for skin and cloth that bends"""
    heal(o);act(o);n=len(o.data.polygons);r=bpy.ops.object.quadriflow_remesh(mode='FACES',target_faces=faces,use_mesh_symmetry=False,use_preserve_sharp=False,use_preserve_boundary=False,smooth_normals=False,seed=1);log(o.name,'quads',n,'->',len(o.data.polygons),r)
    if len(o.data.polygons)>faces*2.5:log(o.name,'QUAD TOOL FAILED, reduced instead');fewer(o,faces*2)
    return o
def fewer(o,count):
    """reduce to about count triangles: right for rigid things, bad for faces and joints"""
    b=bmesh.new();b.from_mesh(o.data);bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-6);bmesh.ops.triangulate(b,faces=b.faces);b.to_mesh(o.data);b.free();n=tris(o)
    if n>count:mod(o,'DECIMATE',ratio=count/n)
    return o
def inflate(o,d):a=co(o);put(o,a+normals(o)*(np.asarray(d(a))[:,None] if callable(d) else d));return o
def join(os_,name):
    act(os_[0],os_[1:])
    if len(os_)>1:bpy.ops.object.join()
    os_[0].name=os_[0].data.name=name;return os_[0]
def mirror(o):
    """add the copy on the other side of the body"""
    q=o.copy();q.data=o.data.copy();link(q);a=co(q);a[:,0]*=-1;put(q,a);q.data.flip_normals();return join([o,q],o.name)
def mesh(name,v,f):m=D.meshes.new(name);m.from_pydata([tuple(p) for p in v],[],f);o=link(D.objects.new(name,m));smooth(o);return o
def grid(name,nu,nv,fn,closed=False):
    """sheet from fn(u,v); closed joins the last column to the first (tubes)"""
    w=nu if closed else nu+1;v=[fn(i/nu,j/nv) for j in range(nv+1) for i in range(w)];return mesh(name,v,[(j*w+i,j*w+(i+1)%w,(j+1)*w+(i+1)%w,(j+1)*w+i) for j in range(nv) for i in range(nu)])
def lathe(name,rings,seg=12,cap=True):
    """rings: [(centre, radius)] from bottom to top"""
    v=[];f=[]
    for c,r in rings:
        for i in range(seg):a=2*np.pi*i/seg;v.append((c[0]+r*np.cos(a),c[1]+r*np.sin(a),c[2]))
    for k in range(len(rings)-1):
        for i in range(seg):f.append((k*seg+i,k*seg+(i+1)%seg,(k+1)*seg+(i+1)%seg,(k+1)*seg+i))
    if cap:f+=[tuple(reversed(range(seg))),tuple((len(rings)-1)*seg+i for i in range(seg))]
    return mesh(name,v,f)
def tree(o):return BVHTree.FromPolygons([v.co.copy() for v in o.data.vertices],[tuple(p.vertices) for p in o.data.polygons])
def hug(o,body,gap=.004,where=None):
    """push the points of a cloth that lie inside the body out to gap metres above its skin"""
    t=tree(body);a=co(o);n=0
    for i,p in enumerate(a):
        if where is not None and not where(p):continue
        h=t.find_nearest(Vector(p))
        if h[0] and (Vector(p)-h[0]).dot(h[1])<gap:a[i]=h[0]+h[1]*gap;n+=1
    put(o,a);log(o.name,'points lifted out of',body.name,n);return o
def tag(o,src,ray=None,uv=1.0,gain=1.0,shade=None,front=False):
    """tell bake.py where a light part takes its looks from.
    src: H_ names. ray=(how far outside to start, how far to look). uv: share of the sheet (faces 2.3, hands 1.35, hidden things less).
    gain: brighter paint, for cloth that looked softer in the sculpt. shade: H_ parts that may cast baked shadow (default all). front: unwrap as one flat piece seen from the front (faces)"""
    o['src']=json.dumps(src);o['uv']=float(uv);o['gain']=float(gain);o['front']=bool(front)
    if ray:o['ray']=list(ray)
    if shade is not None:o['shade']=json.dumps(shade)
    return o
# ---------------------------------------------------------------- fur and hair locks
def locks(src,name,rule,seed=5,data=None,sizes=None):
    """redraw the locks of a sculpted fur part (Bag.lock pieces in H_ object src) as light strips, 3 points across.
    rule(points on the lock, root xyz, chance 0..1) -> None to skip, or (width factor, rows like (0,.35,.7), tag).
    sizes: {points in a lock: (points round it, rings along it)}; worked out from the piece when left out (10 round by default)."""
    p=co(src);c=np.empty(len(p)*4);src.data.color_attributes['Color'].data.foreach_get('color',c);c=c.reshape(-1,4)[:,:3];lab,cnt=pieces(src);rnd=np.random.default_rng(seed);first=np.full(len(cnt),-1);order=np.arange(len(p))[::-1];first[lab[order]]=order
    V=[];F=[];col=[];kind=[];n0=0
    for q in np.argsort(first):
        a,k=int(first[q]),int(cnt[q]);n0+=1
        ns,seg=(sizes or{}).get(k,(None,None))
        if ns is None:
            ns=next((s for s in(10,12,8,6) if(k-2)%s==0 and (k-2)//s>=3),None)
            if ns is None:continue
            seg=(k-2)//ns-1
        root=p[a:a+ns].mean(0);r=rule(k,root,rnd.random())
        if not r:continue
        wide,rows,tg=r;g=p[a:a+ns*(seg+1)].reshape(seg+1,ns,3);cg=c[a:a+ns*(seg+1)].reshape(seg+1,ns,3);b=len(V)
        for t in rows:
            w=g[int(round(t*seg))];mid=w.mean(0)
            if ns==6:R=(w[1]+w[2])/2;L=(w[4]+w[5])/2
            else:R=(w[ns//4]+w[-(-ns//4)])/2;L=(w[-(ns//4)]+w[-(-(-ns//4))])/2
            V+=[mid+(L-mid)*wide,mid+(w[ns//2]-mid)*min(wide,1.5),mid+(R-mid)*wide]
        V.append(g[-1].mean(0));n=len(rows)
        for i in range(n-1):q0=b+i*3;F+=[(q0,q0+1,q0+4,q0+3),(q0+1,q0+2,q0+5,q0+4)]
        q0=b+(n-1)*3;F+=[(q0,q0+1,q0+3),(q0+1,q0+2,q0+3)];col.append([*cg[0].mean(0),*cg[-1].mean(0)]);kind.append((b,n,tg))
    return strips(name,V,F,col,kind,n0)
def strips(name,V,F,col,kind,n0=None):
    """an L_ part made of 3-wide strips. kind: [(first point, rows, tag)], col: [root rgb + tip rgb] per strip (linear)"""
    o=mesh(name,V,F);o['locks']=json.dumps(dict(col=np.asarray(col,float).round(5).tolist(),kind=[(int(a),int(b),t) for a,b,t in kind]));log(name,'locks',len(kind),'of',n0 or len(kind),'triangles',tris(o));return o
def save(path):
    lo=[o for o in D.objects if o.name.startswith('L_')]
    for o in lo:smooth(o);log('light',o.name,tris(o))
    log('TOTAL',sum(tris(o) for o in lo),'triangles');bpy.ops.wm.save_as_mainfile(filepath=path)
