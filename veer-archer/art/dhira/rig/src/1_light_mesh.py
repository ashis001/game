# Step 1: light game meshes made from the approved sculpt. Blender -b Dhira_sculpt.blend -P 1_light_mesh.py -- <work folder>
import bpy,bmesh,json,sys,os,numpy as np
from mathutils import Vector
W=sys.argv[sys.argv.index('--')+1];HERE=os.path.dirname(os.path.abspath(__file__));J=json.load(open(HERE+'/joints.json'))
C=bpy.context;D=bpy.data
def log(*a):print('L',*a,flush=True)
def act(o):
    for x in C.selected_objects:x.select_set(False)
    o.hide_set(False);o.select_set(True);C.view_layer.objects.active=o
root=D.objects['Dhira'];root.animation_data_clear();root.rotation_euler=(0,0,0);C.view_layer.update()
low=D.collections.new('Low');C.scene.collection.children.link(low)
def co(o):
    a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',a);return a.reshape(-1,3)
def put(o,a):o.data.vertices.foreach_set('co',a.ravel());o.data.update()
def dup(name,new,keep_big=0):
    o=D.objects[name].copy();o.data=o.data.copy();o.name=new;o.data.name=new;o.parent=None;o.animation_data_clear();low.objects.link(o)
    for c in list(o.data.color_attributes):o.data.color_attributes.remove(c)
    o.data.materials.clear()
    if keep_big:
        bm=bmesh.new();bm.from_mesh(o.data);seen=set();kill=[]
        for v in bm.verts:
            if v in seen:continue
            st=[v];isl=[v];seen.add(v)
            while st:
                q=st.pop()
                for e in q.link_edges:
                    n=e.other_vert(q)
                    if n not in seen:seen.add(n);isl.append(n);st.append(n)
            if len(isl)<keep_big:kill+=isl
        bmesh.ops.delete(bm,geom=kill,context='VERTS');bm.to_mesh(o.data);bm.free()
    return o
def mod(o,kind,**k):
    act(o);m=o.modifiers.new('m',kind)
    for a,b in k.items():setattr(m,a,b)
    bpy.ops.object.modifier_apply(modifier=m.name)
def heal(o): # the quad tool needs a closed mesh: cut out bad spots and patch them
    bm=bmesh.new();bm.from_mesh(o.data)
    for _ in range(12):
        bad={f for e in bm.edges if len(e.link_faces)>2 or(len(e.link_faces)==2 and not e.is_contiguous) for f in e.link_faces}|{f for v in bm.verts if not v.is_manifold and not v.is_boundary for f in v.link_faces}
        hole=[e for e in bm.edges if e.is_boundary]
        if not bad and not hole:break
        if bad:bmesh.ops.delete(bm,geom=list(bad),context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
        bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary],sides=0);bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);log(o.name,'bad edges left',sum(not e.is_manifold for e in bm.edges));bm.to_mesh(o.data);bm.free()
def quad(o,faces):
    heal(o)
    act(o);n=len(o.data.polygons);r=bpy.ops.object.quadriflow_remesh(mode='FACES',target_faces=faces,use_mesh_symmetry=False,use_preserve_sharp=False,use_preserve_boundary=False,smooth_normals=False,seed=1)
    log(o.name,'quadriflow',r,n,'->',len(o.data.polygons))
def inflate(o,d):
    a=co(o);n=np.empty(a.size);o.data.vertices.foreach_get('normal',n);put(o,a+n.reshape(-1,3)*(d(a)[:,None] if callable(d) else d))
def split(o): # each closed piece as its own object, biggest first
    act(o);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.separate(type='LOOSE');bpy.ops.object.mode_set(mode='OBJECT')
    return sorted(C.selected_objects,key=lambda q:-len(q.data.polygons))
def join(os,name):
    act(os[0])
    for q in os[1:]:q.select_set(True)
    if len(os)>1:bpy.ops.object.join()
    os[0].name=name;return os[0]
def drop(o,test): # remove faces whose every corner passes test(points)
    a=co(o);t=test(a);bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if all(t[v.index] for v in f.verts)],context='FACES');bm.to_mesh(o.data);bm.free()
def tris(o):return sum(len(p.vertices)-2 for p in o.data.polygons)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
out=[]
# ---- body: smooth skin sitting half way up the fur
o=dup('Body','L_Body',500);heal(o);mod(o,'REMESH',mode='VOXEL',voxel_size=.0075);mod(o,'SMOOTH',factor=.6,iterations=8)
inflate(o,.0045);quad(o,3900)
drop(o,lambda p:(p[:,2]<.70)&(p[:,2]>.46)&(np.abs(p[:,0])<.19)&(p[:,1]<.085)&(p[:,1]>-.2));out.append(o)
# ---- hands and feet
for n,f in(('Hands',1700),('Feet',900)):
    o=dup(n,'L_'+n,500);heal(o);mod(o,'REMESH',mode='VOXEL',voxel_size=.0022);mod(o,'SMOOTH',factor=.5,iterations=2);two=split(o)[:2]
    for q in two:quad(q,f//2)
    out.append(join(two,'L_'+n))
# ---- head, three pieces: scalp under the fur, ears, and a face laid out in rings so it can blink and talk
from mathutils.bvhtree import BVHTree
from mathutils.geometry import delaunay_2d_cdt
E=np.array(J['EYE']);HZ=J['HZ'];MW=J['MW'];MP=np.array(J['maskPoly']);mz=lambda x:HZ-.0835+7.2*x*x-420*x**4;clampx=lambda x:max(-.054,min(.054,x))
def polyd(P): # signed distance to the bare-face outline, below 0 inside
    a=MP;b=np.roll(MP,-1,0);d=np.full(len(P),9.);s=np.ones(len(P))
    for p,q in zip(a,b):
        e=q-p;w=P-p;h=np.clip((w@e)/(e@e+1e-12),0,1);d=np.minimum(d,((w-h[:,None]*e)**2).sum(1));c1=P[:,1]>=p[1];c2=P[:,1]<q[1];c3=e[0]*w[:,1]>e[1]*w[:,0];s=np.where((c1&c2&c3)|(~c1&~c2&~c3),-s,s)
    return s*np.sqrt(d)
def mask(p):return np.where(p[:,1]>0,.05,polyd(np.c_[p[:,0],p[:,2]-HZ])+np.maximum(0,p[:,1]+.03)*.8)
hi=D.objects['Head'];dg=C.evaluated_depsgraph_get();tree=BVHTree.FromObject(hi,dg)
isear=lambda p:(np.abs(p[:,0])>.127)&(np.linalg.norm(np.c_[np.abs(p[:,0]),p[:,1:]]-np.array(J['earC']),axis=1)<.075)
o=dup('Head','L_Scalp',500);heal(o);mod(o,'REMESH',mode='VOXEL',voxel_size=.005);ears=o.copy();ears.data=o.data.copy();low.objects.link(ears)
drop(o,isear);heal(o);mod(o,'REMESH',mode='VOXEL',voxel_size=.0062);mod(o,'SMOOTH',factor=.6,iterations=14);inflate(o,.0065);quad(o,1250)
def trim(o): # cut the scalp along the fur line and tuck its edge onto the skin
    bm=bmesh.new();bm.from_mesh(o.data);old=BVHTree.FromBMesh(bm);bm.faces.ensure_lookup_table()
    m=mask(np.array([f.calc_center_median() for f in bm.faces]));bmesh.ops.delete(bm,geom=[f for f in bm.faces if m[f.index]<-.0005 and f.calc_center_median().y<-.02],context='FACES')
    # drop saw teeth: faces holding on by one side
    for _ in range(3):bmesh.ops.delete(bm,geom=[f for f in bm.faces if sum(e.is_boundary for e in f.edges)>=len(f.edges)-1 and f.calc_center_median().z>1.09],context='FACES')
    B=[v for v in bm.verts if v.is_boundary and v.co.z>1.09]
    for v in B:
        q=np.array(v.co)
        for _ in range(12):
            e=1e-3;P=np.array([q,q+[e,0,0],q+[0,0,e]]);d=mask(P);g=np.array([d[1]-d[0],d[2]-d[0]])/e;n=g@g
            if n<1e-6:break
            step=g*(d[0]-.0012)/n;step*=min(1,.006/(np.linalg.norm(step)+1e-9));q[0]-=step[0];q[2]-=step[1];h=old.find_nearest(Vector(q))[0];q[1]=h.y
        h=tree.find_nearest(Vector(q));v.co=h[0]-h[1]*.0006
    ring1={e.other_vert(v) for v in B for e in v.link_edges}-set(B)
    for _ in range(2):
        for v in ring1:v.co=v.co*.6+sum((e.other_vert(v).co for e in v.link_edges),Vector())/len(v.link_edges)*.4
    bm.to_mesh(o.data);bm.free()
trim(o);out.append(o)
drop(ears,lambda p:~isear(p));two=split(ears)[:2]
for q in two:heal(q);mod(q,'REMESH',mode='VOXEL',voxel_size=.0034);mod(q,'SMOOTH',factor=.4,iterations=2);mod(q,'DECIMATE',ratio=460/tris(q));drop(q,lambda p:np.abs(p[:,0])<.124)
out.append(join(two,'L_Ears'))
P2=[];edges=[]
def ring(pts,close):
    b=len(P2);P2.extend(pts);n=len(pts);edges.extend([(b+i,b+(i+1)%n) for i in range(n if close else n-1)]);return b
def lid(off,n=26): # outline of the eye opening, grown by off
    r=[]
    for k in range(n):
        a=2*np.pi*k/n;c=np.cos(a);w=.0352 if c>0 else .0342;u=c*w;q=max(0,1-c*c);v=(.0205*q**.6*(1+u*3.2) if np.sin(a)>=0 else -.0175*q**.8)
        r.append(np.array([u,v+u*.16]))
    r=np.array(r)
    if off:
        t=np.roll(r,-1,0)-np.roll(r,1,0);nrm=np.c_[t[:,1],-t[:,0]];nrm/=np.linalg.norm(nrm,axis=1)[:,None]+1e-9;r=r+nrm*off
        for _ in range(int(off*350)):r=(r*2+np.roll(r,1,0)+np.roll(r,-1,0))/4
    return r+np.array([E[0],E[2]-HZ])
RO=(.0011,.0036,.0075,.0125,.0185);eyeIn={}
for s in(1,-1):
    for k,off in enumerate(RO):
        r=lid(off)*np.array([s,1]);r=r[np.abs(r[:,0])>.0025] if k>=3 else r
        b=ring([tuple(q) for q in r],len(r)==26)
        if k==0:eyeIn[s]=(b,26)
xs=np.sin(np.linspace(-1,1,17)*np.pi/2)*MW*.985;mb=ring([(x,mz(x)-HZ) for x in xs],False)
for off in(.0032,.0068,.0115,.017):
    r=[]
    for k in range(30):a=2*np.pi*k/30;x=(MW+off*.8)*np.cos(a);r.append((x,mz(clampx(x))-HZ+off*np.sin(a)*(1.0 if np.sin(a)>0 else 1.15)))
    ring(r,True)
have=np.array(P2);rn=np.random.default_rng(3);cand=np.c_[rn.uniform(-.118,.118,60000),rn.uniform(-.145,.09,60000)];cand=cand[polyd(cand)<.0062]
el=lambda q:np.hypot(np.abs(q[:,0])-E[0],q[:,1]-(E[2]-HZ))
sp=np.where(np.hypot(cand[:,0],(cand[:,1]+.045)*.8)<.034,.0052,.0105);inside=(el(cand)<.034);cand=cand[~inside];sp=sp[~inside];mr=np.array([(x,mz(x)-HZ) for x in np.linspace(-MW,MW,41)]);far=np.array([np.hypot(*(mr-q).T).min() for q in cand])>.0195;cand=cand[far];sp=sp[far]
# keep free points clear of the rings, evenly spread and the same on both sides
allp=[tuple(q) for q in have]
for q,s in zip(cand,sp):
    if q[0]<0:continue
    if q[0]<s*.5:q=np.array([0.,q[1]])
    A=np.array(allp);
    if ((A-q)**2).sum(1).min()>(s*.8)**2:
        allp.append(tuple(q))
        if q[0]>0:allp.append((-q[0],q[1]))
v2,e2,f2,ov,oe,of=delaunay_2d_cdt([Vector(q) for q in allp],edges,[],0,1e-7)
v2=np.array([tuple(q) for q in v2]);hole={s:lid(RO[0])*np.array([s,1]) for s in(1,-1)}
def inpoly(q,P):
    c=False;n=len(P);j=n-1
    for i in range(n):
        if(P[i][1]>q[1])!=(P[j][1]>q[1]) and q[0]<(P[j][0]-P[i][0])*(q[1]-P[i][1])/(P[j][1]-P[i][1])+P[i][0]:c=not c
        j=i
    return c
F=[]
for f in f2:
    c=v2[list(f)].mean(0)
    if inpoly(c,hole[1]) or inpoly(c,hole[-1]):continue
    if max(np.linalg.norm(v2[f[i]]-v2[f[i-1]]) for i in range(3))>.03:continue
    F.append(tuple(f))
V=[]
for x,z in v2:
    h=tree.ray_cast(Vector((x,-1,z+HZ)),Vector((0,1,0)))[0];V.append(np.array(h) if h else np.array([x,-.05,z+HZ]))
# both eye rims get the same depth: the clean left one
kl={(round(q[0],5),round(q[1],5)):i for i,q in enumerate(v2)}
for i,(x,z) in enumerate(v2):
    if x<0 and np.hypot(-x-E[0],z-(E[2]-HZ))<.056:
        j=kl.get((round(-x,5),round(z,5)))
        if j is not None:w=float(1-ss(.046,.056,np.hypot(-x-E[0],z-(E[2]-HZ))));V[i][1]=V[i][1]*(1-w)+V[j][1]*w
m=D.meshes.new('L_Face');m.from_pydata([tuple(q) for q in V],[],F);o=D.objects.new('L_Face',m);low.objects.link(o)
bm=bmesh.new();bm.from_mesh(m);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
if sum(f.normal.y for f in bm.faces)>0:bmesh.ops.reverse_faces(bm,faces=bm.faces)
bm.verts.ensure_lookup_table();bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
# lid edge: one more ring turned in towards the eyeball
rimE=[e for e in bm.edges if e.is_boundary and all(np.hypot(abs(v.co.x)-E[0],v.co.z-E[2])<.0385 for v in e.verts)]
for v in[g for g in bmesh.ops.extrude_edge_only(bm,edges=rimE)['geom'] if isinstance(g,bmesh.types.BMVert)]:
    c=Vector((E[0]*(1 if v.co.x>0 else -1),E[1],E[2]));d=(v.co-c);u=d.normalized();v.co=c+u*(J['ER']+.0012);v.co.x+=(c.x-v.co.x)*.012;v.co.z+=(c.z-v.co.z)*.03
# cut the lips apart and turn both edges inwards
line=lambda v:abs(v.co.x)<MW*.99 and abs(v.co.z-mz(clampx(v.co.x)))<2e-4
cut=[e for e in bm.edges if line(e.verts[0]) and line(e.verts[1]) and not e.is_boundary and abs(e.verts[0].co.x-e.verts[1].co.x)>1e-5]
for v in{v for e in cut for v in e.verts}:v.co.y-=.0035*(1-(abs(v.co.x)/MW)**4) # fill the lip groove a little, so closed lips look closed
lip=bm.verts.layers.int.new('lip');bmesh.ops.split_edges(bm,edges=cut);rim=[e for e in bm.edges if e.is_boundary and line(e.verts[0]) and line(e.verts[1])]
up=[e for e in rim if e.link_faces[0].calc_center_median().z>mz(clampx(e.link_faces[0].calc_center_median().x))];dn=[e for e in rim if e not in up];log('lip edges',len(cut),len(up),len(dn),'lid edges',len(rimE))
sw=bm.faces.layers.int.new('swatch')
for es,dz in((up,.004),(dn,-.004)):
    for v in{v for e in es for v in e.verts}:v[lip]=1 if dz>0 else 2;v.co.z-=np.sign(dz)*.0005*(abs(v.co.x)<MW*.93)
    for v in bmesh.ops.extrude_edge_only(bm,edges=es)['geom']:
        if isinstance(v,bmesh.types.BMVert):v[lip]=1 if dz>0 else 2;v.co.y+=.011;v.co.z+=dz*(1-min(1,abs(v.co.x)/MW)**2)
        if isinstance(v,bmesh.types.BMFace):v[sw]=5
bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(m);bm.free();log('Face',tris(o));out.append(o)
def grid(name,nu,nv,fn):
    v=[fn(i/nu,j/nv) for j in range(nv+1) for i in range(nu+1)];w=nu+1
    m=D.meshes.new(name);m.from_pydata(v,[],[(j*w+i,j*w+i+1,j*w+w+i+1,j*w+w+i) for j in range(nv) for i in range(nu)]);q=D.objects.new(name,m);low.objects.link(q);return q
pi=np.pi;fy=-.142 # front of the mouth
# pocket: upper and lower sheets meeting at the back
def sheet(s):return lambda u,v:((MW*1.0)*-np.cos(u*pi)*(1-.3*v),fy+.010+.030*np.cos(u*pi)**2+.05*v*np.sin(u*pi)**.6,mz(MW*.9*np.cos(u*pi))+s*(.0045+.012*np.sin(v*pi)**.7)*np.sin(u*pi)**.5)
roof=grid('roof',12,5,sheet(1));floor=grid('floor',12,5,sheet(-1))
teeth=grid('teeth',14,2,lambda u,v:(-.036*np.cos(u*pi),fy+.0135+.024*np.cos(u*pi)**2+.0015*v,mz(.036*np.cos(u*pi))+.0060-.0125*v*(1-.35*np.cos(u*pi)**2)))
tongue=grid('tongue',8,6,lambda u,v:(-.022*np.cos(u*pi),fy+.020+.030*v+.006*np.cos(u*pi)**2,mz(0)-.0105+.006*np.sin(u*pi)*np.sin(min(1,v*1.3+.15)*pi/2)))
for q,c in((roof,1),(floor,2),(teeth,3),(tongue,4)):
    a=q.data.attributes.new('swatch','INT','FACE');a.data.foreach_set('value',[c]*len(q.data.polygons))
out.append(join([roof,floor,teeth,tongue],'L_Mouth'))
# ---- cloth and gear
o=dup('Dhoti','L_Dhoti',500);heal(o);mod(o,'REMESH',mode='VOXEL',voxel_size=.0045);mod(o,'SMOOTH',factor=.5,iterations=5);quad(o,1500);out.append(o)
for n,r in(('Scarf',.062),('Sash',.06),('Pleats',.07),('Cord',.16),('Conch',.075),('Leather',.11)):
    o=dup(n,'L_'+n);a=o.data;bm=bmesh.new();bm.from_mesh(a);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-6);bmesh.ops.triangulate(bm,faces=bm.faces);bm.to_mesh(a);bm.free();mod(o,'DECIMATE',ratio=r);out.append(o)
def lathe(name,rings,seg,cap=False): # rings: (centre, radius)
    v=[];f=[]
    for c,r in rings:
        for i in range(seg):
            a=2*np.pi*i/seg;v.append((c[0]+r*np.cos(a),c[1]+r*np.sin(a),c[2]))
    for k in range(len(rings)-1):
        for i in range(seg):f.append((k*seg+i,k*seg+(i+1)%seg,(k+1)*seg+(i+1)%seg,(k+1)*seg+i))
    if cap:f+= [tuple(reversed(range(seg))),tuple((len(rings)-1)*seg+i for i in range(seg))]
    m=D.meshes.new(name);m.from_pydata(v,[],f);o=D.objects.new(name,m);low.objects.link(o);return o
A=J['AN'];rs=[]
for s in(1,-1):
    w=co(D.objects['Wraps']);w=w[w[:,0]*s>0];c=lambda z:(s*(A[0]-.001*(z-.105)/.0165),A[1]-.0065*.22*(z-.105)/.0165,z)
    ring=[]
    for z in np.linspace(w[:,2].min()+.001,w[:,2].max()-.001,6):
        q=c(z);b=w[np.abs(w[:,2]-z)<.004];ring.append((q,np.percentile(np.hypot(b[:,0]-q[0],b[:,1]-q[1]),92)))
    ring=[(ring[0][0],ring[0][1]-.008)]+ring+[(ring[-1][0],ring[-1][1]-.008)];rs.append(lathe('w%d'%s,ring,16))
act(rs[0]);rs[1].select_set(True);bpy.ops.object.join();rs[0].name='L_Wraps';out.append(rs[0])
s=co(D.objects['Staff']);ring=[]
for z in[0,.004,.048,.052,.3,.55,.69,.7,.85,.855,1.1,1.35,1.568,1.572,1.614,1.619]:
    b=s[np.abs(s[:,2]-z)<.012];cc=(.60+.004*np.sin(z/1.62*5),-.05,z);r=np.percentile(np.hypot(b[:,0]-cc[0],b[:,1]-cc[1]),70);ring.append((cc,r*(.8 if z in(0,1.619) else 1)))
o=lathe('L_Staff',ring,12,True);out.append(o)
# ---- eyes: front part of each ball
E=J['EYE'];v=[];f=[];uv=[]
T=np.array([0,.16,.31,.47,.63,.85,1.15,1.5,1.9]);n=20
for s in(1,-1):
    b=len(v)
    for k,t in enumerate(T):
        r=J['ER']+.0018*np.exp(-((t/.55)**4))
        for i in range(n if k else 1):
            a=2*np.pi*i/n;v.append((E[0]*s+np.sin(t)*np.cos(a)*r,E[1]-np.cos(t)*r,E[2]+np.sin(t)*np.sin(a)*r));q=t/1.9*.5*(1.0);uv.append((.5+q*np.cos(a),.5+q*np.sin(a)))
    for i in range(n):f.append((b,b+1+i,b+1+(i+1)%n))
    for k in range(len(T)-2):
        for i in range(n):p=b+1+k*n;f.append((p+i,p+n+i,p+n+(i+1)%n,p+(i+1)%n))
m=D.meshes.new('L_Eyes');m.from_pydata(v,[],f);o=D.objects.new('L_Eyes',m);low.objects.link(o);l=m.uv_layers.new(name='UVMap')
for q in m.loops:l.data[q.index].uv=uv[q.vertex_index]
out.append(o)
# ---- fur locks: the sculpt's own locks, redrawn with 3 points across and 4 along
SIZE={44:(6,6),182:(12,14),102:(10,9),38:(6,5),58:(8,6),122:(10,11),92:(10,8)};rnd=np.random.default_rng(5)
def locks(src,rule):
    o=D.objects[src];p=co(o);c=np.empty(len(p)*4);o.data.color_attributes['Color'].data.foreach_get('color',c);c=c.reshape(-1,4)[:,:3]
    e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);lab=np.arange(len(p))
    while True:
        q=lab.copy();np.minimum.at(q,e[:,0],lab[e[:,1]]);np.minimum.at(q,e[:,1],lab[e[:,0]]);q=q[q]
        if(q==lab).all():break
        lab=q
    st,cnt=np.unique(lab,return_counts=True);V=[];F=[];col=[];kind=[];kept={}
    for a,k in zip(st,cnt):
        ns,seg=SIZE[k];root=p[a:a+ns].mean(0);r=rule(k,root,rnd.random())
        if not r:continue
        wide,rows,tag=r;g=p[a:a+ns*(seg+1)].reshape(seg+1,ns,3);cg=c[a:a+ns*(seg+1)].reshape(seg+1,ns,3);b=len(V)
        for t in rows:
            j=int(round(t*seg));w=g[j];mid=w.mean(0);R=(w[ns//4]+w[-(-ns//4)])/2;L=(w[-(ns//4)]+w[-(-(-ns//4))])/2;top=w[ns//2]
            if ns==6:R=(w[1]+w[2])/2;L=(w[4]+w[5])/2
            V+= [tuple(mid+(L-mid)*wide),tuple(mid+(top-mid)*min(wide,1.5)),tuple(mid+(R-mid)*wide)]
        V.append(tuple(g[-1].mean(0)));n=len(rows)
        for i in range(n-1):
            q=b+i*3;F+= [(q,q+1,q+4,q+3),(q+1,q+2,q+5,q+4)]
        q=b+(n-1)*3;F+= [(q,q+1,q+3),(q+1,q+2,q+3)];col.append([cg[0].mean(0),cg[-1].mean(0)]);kind.append((b,n,tag));kept[int(k)]=kept.get(int(k),0)+1
    log(src,'locks kept',kept,'tris',sum(len(f)-2 for f in F));return V,F,np.array(col),kind
def hairRule(k,r,u):
    if k==182:return(1.12,(.0,.34,.68),'crown')
    if k==58:return(1.05,(0,.35,.7),'brow')
    if k==102:return(1.6,(0,.35,.7),'ruff') if u<.62 else None
    if k==38:return(1.8,(0,.5),'ear') if u<.6 else None
    m=float(mask(r[None])[0]);edge=m<.03 and r[1]<.0 # thicker along the hairline and in front of the ears, where close-ups look
    return(1.75 if edge else 2.3,(0,.5),'coat') if u<(.62 if edge else .36 if r[1]<.02 else .27) else None
def tuftRule(k,r,u):
    if k==122:return(1.7,(0,.34,.68),'tip') if u<.5 else None
    if k==102:return(1.6,(0,.4,.72),'shoulder') if u<.6 else None
    if k==92:return(1.7,(0,.4,.72),'cuff') if u<.6 else None
    big=r[2]>.88 and r[1]<-.02 and abs(r[0])<.11
    return(2.0,(0,.5),'tuft') if u<(.62 if big else .24) else None
T_=[];data={}
for src,rule in(('Hair',hairRule),('Tufts',tuftRule)):
    V,F,col,kind=locks(src,rule);m=D.meshes.new('L_'+src);m.from_pydata(V,[],F);o=D.objects.new('L_'+src,m);low.objects.link(o)
    data[src]={'col':col.tolist(),'kind':[(int(a),int(b),t) for a,b,t in kind]};out.append(o)
json.dump(data,open(W+'/locks.json','w'))
for o in out:
    o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons));o.data.update();log('TRIS',o.name,tris(o))
log('TOTAL',sum(tris(o) for o in out))
bpy.ops.wm.save_as_mainfile(filepath=W+'/1_light.blend')
