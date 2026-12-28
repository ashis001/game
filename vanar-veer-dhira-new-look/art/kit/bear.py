# bear.py: the shared upright bear body. One sculpt (bear.mjs) and one light version, for Jambavan and for the soldiers of his army.
#
# In src/build.py (stage 1):
#   import bear; from parts import *
#   B=bear.bear(W, height=1.95, detail='soldier', shag=1.0,
#       fur=dict(base='#2e1e15', dark='#150d08', tip='#6a4a30', muzzle='#b59a72', chest='#3d2a1c', crescent='#ecdcb6', brow='#4a3222', beard='#8a6f50', limb='#1c120b'),
#       face=dict(age=0, iris='#b06a1e', brow=.03, beard=.05, beardN=40, grizzle=0), skip=lambda p: ...)
#   ... your own clothes ...; save(W+'/1_parts.blend')
# In src/rig.py (stage 3):
#   import bear; from skeleton import *
#   J=bear.joints(W); r=Rig('BearSoldier',J,hold='onehand',**bear.INFO(W)); r.chain(..) for your cloth; r.create()
#   bear.weights(r,W)                       weights on every bear part and the 9 face shapes
#   r.merge(bear.face_parts(),'Face'); r.merge(bear.body_parts()+['L_MyBelt',..],'Body'); r.prop(..); r.finish(W+'/3_rigged.blend')
#
# height: metres to the top of the skull (ears end 2 cm above it). detail: 'hero' (about 34,000 triangles, 29,000 when clothes hide some fur) or 'soldier' (about 9,000).
# shag: length of the long fur. seed: another arrangement of the fur. fur, face: see DEFAULTS in bear.mjs; face: age 0..1 (wrinkles), grizzle 0..1 (share of grey-tipped locks),
#   open (eye opening), brow and beard (length in metres at 2 m height), browN, beardN (number of locks). A beard longer than 0.15 hangs on its own bones Beard1..3.
# skip(p): True for places hidden under clothes; skin and fur there are left out. ALL places here are in the bear's own size: 2.00 m tall, before scaling (B.k is the scale).
# Clothes in the same size: import {bear} from kit/bear.mjs in your model.mjs with the same options (B.opts is the file) and use its clay body(x,y,z), head(x,y,z), J.
#   Load them with load_sculpt, make the light parts, then B.scale([parts]) brings them to the real height. B.body is the light skin, for hug().
# Weights for tight things: r.near(o, D.objects['L_Body']). Leave L_Body until merge: it is what near() reads.
import bpy,bmesh,json,os,subprocess,hashlib,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
from mathutils.geometry import delaunay_2d_cdt
import parts;from parts import *
KIT=os.path.dirname(os.path.abspath(__file__));pi=np.pi;lerp=lambda a,b,t:a+(b-a)*t
NODE=next((p for p in('/opt/homebrew/bin/node','/usr/local/bin/node') if os.path.exists(p)),'node')
DETAIL=dict(
 hero=dict(body=2350,hands=1350,feet=560,scalp=640,ear=300,claw=26,sp=.0118,eyeN=24,rims=(.0011,.0034,.0070,.0115,.0170),mouthN=27,lipR=(.0036,.0078,.0135),mouth=(14,5),eye=(18,8),strip=dict(Shag=(1,1.15,3),Mane=(1,1.15,3),Ruff=(1,1.15,3),Brows=(1,1.05,3),Beard=(1,1.25,4))),
 soldier=dict(body=820,hands=520,feet=190,scalp=200,ear=120,claw=12,sp=.0245,eyeN=14,rims=(.0012,.0060,.0145),mouthN=15,lipR=(.0050,.0130),mouth=(8,3),eye=(12,5),strip=dict(Shag=(.36,2.4,2),Mane=(.50,2.4,2),Ruff=(.50,2.0,2),Brows=(.55,1.7,2),Beard=(.40,2.2,2))))
KEYS=['BlinkLeft','BlinkRight','EyesWide','MouthOpen','MouthO','Smile','Sad','BrowUp','Angry']
FACE=['Face','Scalp','Mouth','Eyes','FaceFur'];BODY=['Body','Hands','Feet','Claws','Ears','Shag','Mane']
SW=[[.035,.010,.010,.55],[.62,.55,.42,.35],[.30,.085,.075,.45],[.030,.018,.016,.45]] # mouth, teeth, tongue, inside of the lips
gs=lambda d,r:np.exp(-(d/r)**2)
# ---------------------------------------------------------------- sculpt
def sculpt(work,opts):
    out=work+'/bear';os.makedirs(out,exist_ok=True);opts=dict(opts);js=json.dumps(opts,sort_keys=True);key=hashlib.md5((js+open(KIT+'/bear.mjs').read()+open(KIT+'/sculpt.mjs').read()).encode()).hexdigest();stamp=out+'/stamp.txt'
    open(out+'/opts.json','w').write(js)
    if os.path.exists(stamp) and open(stamp).read()==key:log('bear sculpt is up to date');return out
    n=5;ps=[subprocess.Popen([NODE,KIT+'/bear.mjs',out,out+'/opts.json'],env={**os.environ,'SHARD':'%d/%d'%(i,n)},stdout=subprocess.PIPE,stderr=subprocess.STDOUT) for i in range(n)]
    for p in ps:
        t=p.communicate()[0].decode();assert p.returncode==0,t[-1500:]
    t=subprocess.run([NODE,KIT+'/bear.mjs',out,out+'/opts.json'],env={**os.environ,'MERGE':'1'},capture_output=True,text=True);assert t.returncode==0,t.stderr[-1500:]
    open(stamp,'w').write(key);log('bear sculpted');return out
class Info:
    """numbers of the face, shared with bear.mjs"""
    def __init__(s,work):
        s.d=d=json.load(open(work+'/bear/bear.json'));s.J=d['J'];s.HY,s.HZ=d['HY'],d['HZ'];s.E=np.array(d['E']);s.ER=d['ER'];s.eU=np.array(d['eU']);s.eN=np.array(d['eN']);s.tilt=d['tilt'];s.yF,s.yC=d['yF'],d['yC'];s.mt=np.array(d['mz']);s.rim=np.array(d['rim']);s.k=d.get('k',1.);s.beard=d['beard']
        s.ear=[np.array(d[a]) for a in('earC','earS','earU','earN')]
    def mz(s,y):return np.interp(y,s.mt[:,0],s.mt[:,1])
    def mask(s,p):
        """below 0 in the short-haired face, as in bear.mjs"""
        p=np.asarray(p,float);x=np.abs(p[...,0]);y=p[...,1]-s.HY;z=p[...,2]-s.HZ;a=np.where(z>0,(np.hypot(x/.148,z/.116)-1)*.12,(x/.148-1)*.12);b=(y+.072)*.8;h=np.maximum(.03-np.abs(a-b),0)/.03;return np.maximum(a,b)+h*h*.03*.25
    def isear(s,p):
        q=np.asarray(p,float)*1.;q[:,0]=np.abs(q[:,0]);q=q-s.ear[0];return np.sqrt(((q@s.ear[1])/.060)**2+((q@s.ear[2])/.062)**2+((q@s.ear[3])/.021)**2)<1.22
    def eye(s,p,sg):
        """place seen from the eye: across (outwards), up, out of the head"""
        q=(np.asarray(p,float)-s.E*[sg,1,1])*[sg,1,1];return q@s.eU,q[...,2],q@s.eN
    def eyeback(s,u,z,w,sg):q=u[:,None]*s.eU+w[:,None]*s.eN;q[:,2]+=z;return (q+s.E)*[sg,1,1]
# ---------------------------------------------------------------- a flat map of the face: angles stay true, so rings and triangles drawn on it stay well shaped on the long muzzle
class FaceMap:
    def __init__(s,I,guide):
        o=dup(guide,'tmpmap');m=I.mask(co(o));cut(o,m>.024);lab,cnt=pieces(o);cut(o,lab!=cnt.argmax());mod(o,'TRIANGULATE');act(o);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.unwrap(method='CONFORMAL',margin=0);bpy.ops.object.mode_set(mode='OBJECT')
        s.P=co(o);s.T=np.array([p.vertices[:] for p in o.data.polygons]);l=o.data.uv_layers.active.data;a=np.empty(len(l)*2);l.foreach_get('uv',a);a=a.reshape(-1,2);lv=np.array([q.vertex_index for q in o.data.loops]);U=np.zeros((len(s.P),2));U[lv]=a;s.U=U;s.t3=BVHTree.FromPolygons([Vector(p) for p in s.P],s.T.tolist())
        nose=np.array([0,I.HY-.31,I.HZ-.01]);top=np.array([0,I.HY-.10,I.HZ+.10]);n,t,l=[s.uv(np.array([q]))[0] for q in(nose,top,np.array([.09,I.HY-.12,I.HZ-.03]))];d=(t-n)/np.linalg.norm(t-n);R=np.array([[d[1],-d[0]],[d[0],d[1]]]);U=(U-n)@R.T;l=R@(l-n)
        if l[0]<0:U[:,0]*=-1
        s.U=U;ar=lambda A:np.linalg.norm(np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]),axis=1)/2;c=np.sqrt(ar(s.P[s.T]).sum()/ar(np.c_[U,0*U[:,0]][s.T]).sum());s.U=U*c;m=s.uv(s.P*[-1,1,1])*[-1,1];s.U=(s.U+m)/2
        U3=np.c_[s.U,0*s.U[:,0]];s.sc=np.sqrt(ar(s.P[s.T])/np.maximum(ar(U3[s.T]),1e-12));s.t2=BVHTree.FromPolygons([Vector(p) for p in U3],s.T.tolist());f=(np.cross(U3[s.T][:,1]-U3[s.T][:,0],U3[s.T][:,2]-U3[s.T][:,0])[:,2]);log('face map: turned over',int((np.sign(f)!=np.sign(np.median(f))).sum()),'of',len(s.T),'scale %.2f to %.2f'%tuple(np.percentile(s.sc,(1,99))));s.area=ar(s.P[s.T]);D.objects.remove(o)
    def bary(s,p,A):
        a,b,c=A;v0,v1,v2=b-a,c-a,p-a;d00,d01,d11,d20,d21=v0@v0,v0@v1,v1@v1,v2@v0,v2@v1;n=d00*d11-d01*d01;n=n if abs(n)>1e-20 else 1e-20;v=(d11*d20-d01*d21)/n;w=(d00*d21-d01*d20)/n;return np.array([1-v-w,v,w])
    def uv(s,P):
        r=[]
        for p in P:h=s.t3.find_nearest(Vector(p));t=s.T[h[2]];r.append(s.bary(np.array(h[0]),s.P[t])@s.U[t])
        return np.array(r)
    def at(s,U):
        """places in space, and metres per map unit"""
        r=[];k=[]
        for u in U:h=s.t2.find_nearest(Vector((u[0],u[1],0)));t=s.T[h[2]];r.append(s.bary(np.array(h[0]),np.c_[s.U,0*s.U[:,0]][t] if False else np.c_[s.U[t],np.zeros(3)])@s.P[t]);k.append(s.sc[h[2]])
        return np.array(r),np.array(k)
def make_face(I,guide,head,S):
    M=FaceMap(I,guide);tg=tree(guide);th=tree(head);n=S['eyeN'];sp0=S['sp'];P2=[];edges=[]
    def ring(pts,close):
        b=len(P2);P2.extend([tuple(q) for q in pts]);k=len(pts);edges.extend([(b+i,b+(i+1)%k) for i in range(k if close else k-1)]);return b
    sym=lambda q:np.array(q)*[-1,1]
    # eye rings, laid out on the plane of the eye, then carried to the map
    rm=I.rim;seg_=np.r_[0,np.cumsum(np.linalg.norm(np.diff(np.r_[rm,rm[:1]],axis=0),axis=1))];st=np.arange(n)/n*seg_[-1];r0=np.c_[np.interp(st,seg_,np.r_[rm[:,0],rm[0,0]]),np.interp(st,seg_,np.r_[rm[:,1],rm[0,1]])];eyeuv=[];E3=[]
    for off in S['rims']:
        t=np.roll(r0,-1,0)-np.roll(r0,1,0);nr=np.c_[t[:,1],-t[:,0]];nr/=np.linalg.norm(nr,axis=1)[:,None]+1e-9;r=r0+nr*off
        for _ in range(int(off*420)):r=(r*2+np.roll(r,1,0)+np.roll(r,-1,0))/4
        q=I.eyeback(r[:,0],r[:,1],np.full(n,.12),1);hit=[]
        for p in q:h=th.ray_cast(Vector(p),Vector(-I.eN));hit.append(np.array(h[0]))
        eyeuv.append(M.uv(np.array(hit)));E3.append(np.array(hit))
    hole=eyeuv[0]
    for u in eyeuv:ring(u,True);ring(sym(u),True)
    # the line of the mouth: shoot outwards from inside the muzzle
    mc=[];yo=I.yC
    for a in np.linspace(0,pi,S['mouthN']):
        d=np.array([np.cos(a),-np.sin(a)*1.0,0]);z=I.mz(yo)
        for _ in range(8):h=tg.ray_cast(Vector((0,I.HY+yo,I.HZ+z)),Vector(d))[0];z=.5*z+.5*I.mz(h.y-I.HY)
        mc.append(np.array(h))
    mc=np.array(mc);mc=(mc+mc[::-1]*[-1,1,1])/2;L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(mc,axis=0),axis=1))];st=np.linspace(0,L[-1],S['mouthN']);mc=np.stack([np.interp(st,L,mc[:,i]) for i in range(3)],1);mu=M.uv(mc);mu=(mu+sym(mu[::-1]))/2;mb=ring(mu,False);nm=len(mu);_,mk=M.at(mu)
    t=np.gradient(mu,axis=0);t/=np.linalg.norm(t,axis=1)[:,None];nr=np.c_[-t[:,1],t[:,0]];nr*=np.sign(nr[nm//2,1]) # upwards
    for off in S['lipR']:
        o_=(off/mk)[:,None];cap=lambda i,s_:[mu[i]+(s_*t[i]*np.cos(b)+nr[i]*np.sin(b))*off/mk[i] for b in((.9,0,-.9) if nm>20 else (0,))];up=mu+nr*o_;dn=mu-nr*o_;r=list(up)+cap(nm-1,1)+list(dn[::-1])+[q for q in cap(0,-1)[::-1]];ring(r,True)
    have=np.array(P2);rn=np.random.default_rng(3);N=60000;ti=rn.choice(len(M.T),N,p=M.area/M.area.sum());b=rn.dirichlet((1,1,1),N);P=np.einsum('ij,ijk->ik',b,M.P[M.T[ti]]);U=np.einsum('ij,ijk->ik',b,M.U[M.T[ti]]);sc=M.sc[ti];ok=(I.mask(P)<.0068)&(U[:,0]>=0);P,U,sc=P[ok],U[ok],sc[ok]
    dm=np.min(np.linalg.norm(P[:,None]-mc[None],axis=2),1);de=np.min(np.linalg.norm(P[:,None]-E3[-1][None],axis=2),1);ue,ve,we=I.eye(P,1);eye_in=(np.hypot(ue,ve)<np.linalg.norm(E3[-1]-E3[-1].mean(0),axis=1).max()*1.02)&(we>0)
    sp=sp0*np.clip(.70+.30*np.minimum(dm,de)/.05,.7,1.25);ok=~eye_in&(dm>S['lipR'][-1]+sp0*.42)&(de>sp0*.45);P,U,sc,sp=P[ok],U[ok],sc[ok],sp[ok];allp=np.zeros((9000,2));k=len(have);allp[:k]=have
    for q,s,w in zip(U,sp,sc):
        s=s/w
        if q[0]<s*.5:q=np.array([0.,q[1]])
        if ((allp[:k]-q)**2).sum(1).min()>(s*.86)**2:
            allp[k]=q;k+=1
            if q[0]>0:allp[k]=(-q[0],q[1]);k+=1
    v2,_,f2,*_=delaunay_2d_cdt([Vector(q) for q in allp[:k]],edges,[],0,1e-7);v2=np.array([tuple(q) for q in v2])
    def inside(q,Q):
        c=False;j=len(Q)-1
        for i in range(len(Q)):
            if(Q[i][1]>q[1])!=(Q[j][1]>q[1]) and q[0]<(Q[j][0]-Q[i][0])*(q[1]-Q[i][1])/(Q[j][1]-Q[i][1])+Q[i][0]:c=not c
            j=i
        return c
    left=v2*[1,1];left[:,0]=np.abs(left[:,0]);V3,_=M.at(left);V=[];mcd=np.array([mc[int(i)]*(1-i%1)+mc[min(int(i)+1,len(mc)-1)]*(i%1) for i in np.linspace(0,len(mc)-1,200)])
    ek={tuple(np.round(q,6)):p for u,e in zip(eyeuv,E3) for q,p in zip(u,e)};mk_={tuple(np.round([abs(q[0]),q[1]],6)):i for i,q in enumerate(mu)};isM=np.zeros(len(v2),bool)
    for i,(p,u) in enumerate(zip(V3,left)):
        key=tuple(np.round(u,6))
        if key in ek:q=ek[key]
        else:
            h=tg.find_nearest(Vector(p));nn=np.array(h[1]);c=np.array(h[0]);dl=np.linalg.norm(mcd-c,axis=1).min();a=None if dl<.024 else th.ray_cast(Vector(c+nn*.012),Vector(-nn),.03)[0]
            q=np.array(a) if a and np.linalg.norm(np.array(a)-c)<.0065 else c+nn*.0030*gs(dl-.0095,.0055)*(dl<.024)
            if key in mk_:q=c-nn*.0028;isM[i]=True
        q=q*1.
        if u[0]<1e-6:q[0]=0
        V.append(q*[1 if v2[i][0]>=0 else -1,1,1])
    V=np.array(V);F=[];side=[];big=sp0*3.2;mm=I.mask(V)
    for f in f2:
        f=list(f);c=v2[f].mean(0);a=np.array([abs(c[0]),c[1]])
        if inside(a,hole):continue
        if max(np.linalg.norm(V[f[i]]-V[f[i-1]]) for i in range(3))>big or (mm[f]>.0068).any():continue
        F.append(tuple(f));i=((mu-c)**2).sum(1).argmin();side.append(2 if (c-mu[i])@nr[i]>0 else 1)
    o=mesh('L_Face',V,F);m=o.data;m.attributes.new('up','INT','FACE').data.foreach_set('value',side);bm=bmesh.new();bm.from_mesh(m);bm.verts.ensure_lookup_table();lay=bm.verts.layers.int.new('mouth')
    for i,v in enumerate(bm.verts):v[lay]=int(isM[i])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    if sum(f.normal.y*f.calc_area() for f in bm.faces)>0:bmesh.ops.reverse_faces(bm,faces=bm.faces)
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    c=lambda v:I.E*[1 if v.co.x>0 else -1,1,1];rr0=S['rims'][0]+.001;ez=max(np.linalg.norm(E3[0]-I.E,axis=1))*1.06
    rimE=[e for e in bm.edges if e.is_boundary and all(np.linalg.norm(np.array(v.co)-c(v))<ez for v in e.verts)]
    for v in[g for g in bmesh.ops.extrude_edge_only(bm,edges=rimE)['geom'] if isinstance(g,bmesh.types.BMVert)]:
        k=c(v);d=np.array(v.co)-k;d=d/np.linalg.norm(d)*(I.ER+.0012);v.co=k+d*[1-.012,1,1-.03]
    # cut the lips apart and turn both edges into the mouth
    cut_=[e for e in bm.edges if e.verts[0][lay] and e.verts[1][lay] and not e.is_boundary];lip=bm.verts.layers.int.new('lip');sw=bm.faces.layers.int.new('swatch');bmesh.ops.split_edges(bm,edges=cut_);rim=[e for e in bm.edges if e.is_boundary and e.verts[0][lay] and e.verts[1][lay]]
    ul=bm.faces.layers.int['up']
    def above(e):return e.link_faces[0][ul]==2
    up=[e for e in rim if above(e)];dn=[e for e in rim if e not in up];ends={i for i in(0,)};xe=mc[0][0]*.985
    for es,dz in((up,.0045),(dn,-.0045)):
        for v in{v for e in es for v in e.verts}:v[lip]=1 if dz>0 else 2
        for g in bmesh.ops.extrude_edge_only(bm,edges=es)['geom']:
            if isinstance(g,bmesh.types.BMVert):
                g[lip]=1 if dz>0 else 2;q=np.array(g.co);to=np.array([0,I.HY+I.yC+.01,q[2]])-q;to/=np.linalg.norm(to);e_=1-min(1,abs(q[0])/xe)**6 if q[1]>I.HY+I.yC-.02 else 1;g.co=q+to*.013+np.array([0,0,dz*e_])
            if isinstance(g,bmesh.types.BMFace):g[sw]=4
    bm.faces.layers.int.remove(ul);bm.normal_update();bm.to_mesh(m);bm.free();smooth(o);o['swatches']=json.dumps(SW);log('Face',tris(o),'lid edges',len(rimE),'lip edges',len(up),len(dn));return o,mc
def make_mouth(I,mc,S):
    nu,nv=S['mouth'];L=np.linspace(0,1,len(mc));C_=lambda u:np.array([np.interp(u,L,mc[:,i]) for i in range(3)]);O=np.array([0,I.HY+I.yC+.060,0]);out=[]
    def inn(u,d):
        q=C_(u);to=O-q;to[2]=0;l=np.linalg.norm(to);return q+to/l*d
    def sheet(sg):
        def fn(u,v):q=inn(u,.009);b=np.array([q[0]*.35,O[1]+.012,q[2]-.004*sg]);p=q+(b-q)*v;s_=np.sin(u*pi)**.5;p[2]+=sg*(.0025+(.020 if sg>0 else .024)*np.sin(min(1,v*1.25)*pi)**.7)*s_;return p
        return fn
    roof=grid('roof',nu,nv,sheet(1));floor=grid('floor',nu,nv,sheet(-1))
    def teeth(sg,d,h):return grid('teeth',nu+4,1,lambda u,v:inn(.16+.68*u,d+.002*v)+np.array([0,0,sg*(.0065-h*v*(1+.25*np.cos(u*pi*(nu+4))))]))
    up=teeth(1,.0140,.0130);low=teeth(-1,.0165,.0120);fangs=[]
    for sg,d,us,ln in((1,.0135,(.35,.65),.021),(-1,.0175,(.385,.615),.018)):
        for u in us:q=inn(u,d);k=len(fangs);n=5 if nu>10 else 4;fangs.append((lathe('f',[(q+[0,0,sg*.007],.0058),(q+[0,0,sg*(.007-ln*.5)],.0048),(q+[0,.0015,sg*(.007-ln)],.0010)],n,False),sg))
    yf=I.HY+I.yF;tongue=grid('tongue',max(4,nu//2),max(3,nv),lambda u,v:np.array([(-.036*np.cos(u*pi))*(1-.25*(1-v)**2)*(1 if v<1 else .9),yf+.034+.135*v+.016*np.cos(u*pi)**2*(1-v),I.HZ+I.mz(I.yF+.034+.135*v)-.0135+.0075*np.sin(u*pi)*np.sin(min(1,v*1.3+.2)*pi/2)-.003*np.exp(-((u-.5)/.08)**2)]))
    ps=[(roof,1,-1),(floor,1,1),(up,2,-1),(low,2,1),(tongue,3,1)]+[(f,2,-sg) for f,sg in fangs]
    for q,c,l in ps:
        a=q.data.attributes.new('swatch','INT','FACE');a.data.foreach_set('value',[c]*len(q.data.polygons));a=q.data.attributes.new('lip','INT','POINT');a.data.foreach_set('value',[1 if l<0 else 2]*len(q.data.vertices));smooth(q)
    o=join([q for q,_,_ in ps],'L_Mouth');o['swatches']=json.dumps(SW);return o
def make_eyes(I,S):
    n,m=S['eye'];T=np.r_[0,np.linspace(.16,1.0,m-3),1.35,1.8];v=[];f=[];uv=[]
    for s in(1,-1):
        b=len(v)
        for k,t in enumerate(T):
            r=I.ER+.0014*np.exp(-((t/.55)**4))
            for i in range(n if k else 1):a=2*pi*i/n;v.append((I.E[0]*s+np.sin(t)*np.cos(a)*r,I.E[1]-np.cos(t)*r,I.E[2]+np.sin(t)*np.sin(a)*r));q=t/1.8*.5;uv.append((.5+q*np.cos(a)*s,.5+q*np.sin(a)))
        for i in range(n):f.append((b,b+1+i,b+1+(i+1)%n))
        for k in range(len(T)-2):
            for i in range(n):p=b+1+k*n;f.append((p+i,p+n+i,p+n+(i+1)%n,p+(i+1)%n))
    o=mesh('L_Eyes',v,f);l=o.data.uv_layers.new(name='UVMap')
    for q in o.data.loops:l.data[q.index].uv=uv[q.vertex_index]
    o['keep_uv']=1;return o
def make_scalp(I,guide,S):
    o=dup(guide,'L_Scalp');voxel(o,.0075,8,.6);inflate(o,lambda p:.0085*ss(-.004,.012,I.mask(p)));quad(o,S['scalp']);t=tree(guide);b=bmesh.new();b.from_mesh(o.data);b.faces.ensure_lookup_table();m=I.mask(np.array([f.calc_center_median() for f in b.faces]));bmesh.ops.delete(b,geom=[f for f in b.faces if m[f.index]<-.0005],context='FACES')
    for _ in range(3):bmesh.ops.delete(b,geom=[f for f in b.faces if sum(e.is_boundary for e in f.edges)>=len(f.edges)-1],context='FACES')
    bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS');B=[v for v in b.verts if v.is_boundary and v.co.z>1.58]
    for v in B: # lay the edge on the line where the face begins
        q=np.array(v.co)
        for _ in range(16):
            e=1e-3;d=I.mask(q);g=np.array([I.mask(q+np.eye(3)[i]*e)-d for i in range(3)])/e;nn=np.array(t.find_nearest(Vector(q))[1]);g=g-nn*(g@nn);w=g@g
            if w<1e-6:break
            st=g*(d-.0012)/w;st*=min(1,.006/(np.linalg.norm(st)+1e-9));q=np.array(t.find_nearest(Vector(q-st))[0])
        h=t.find_nearest(Vector(q));v.co=h[0]-h[1]*.0010
    r1={e.other_vert(v) for v in B for e in v.link_edges}-set(B)
    for _ in range(2):
        for v in r1:v.co=v.co*.6+sum((e.other_vert(v).co for e in v.link_edges),Vector())/len(v.link_edges)*.4
    b.to_mesh(o.data);b.free();return o
def seat(o,skins):
    """pushes every claw back until its root sits inside the light finger or toe, which is a little shorter than the sculpted one"""
    ts=[tree(s) for s in skins];p=co(o)
    for ids in islands(o):
        q=p[ids];c=q.mean(0);ax=np.linalg.svd(q-c)[2][0];far=q[(q@ax).argmin()],q[(q@ax).argmax()]
        near_=[min(t.find_nearest(Vector(v))[3] for t in ts) for v in far];root,tip=(far if near_[0]<near_[1] else far[::-1]);b=q[np.linalg.norm(q-root,axis=1)<np.linalg.norm(tip-root)*.3].mean(0);w=(root-tip)/np.linalg.norm(root-tip)
        for k in range(24):
            h=min((t.find_nearest(Vector(b+w*k*.0015)) for t in ts),key=lambda h:h[3])
            if (b+w*k*.0015-np.array(h[0]))@np.array(h[1])<-.002:break
        else:k=0 if near_[0]+near_[1]<.004 else 23
        p[ids]+=w*k*.0015
        if k==23: # beside the finger: go straight to the nearest skin
            c=p[ids]-w*k*.0015+0;h=min((t.find_nearest(Vector(b)) for t in ts),key=lambda h:h[3]);p[ids]=c+np.array(h[0])-np.array(h[1])*.003-b
    put(o,p)
def islands(o):
    n=len(o.data.vertices);a=list(range(n))
    def f(i):
        while a[i]!=i:a[i]=a[a[i]];i=a[i]
        return i
    for e in o.data.edges:a[f(e.vertices[0])]=f(e.vertices[1])
    g={}
    for i in range(n):g.setdefault(f(i),[]).append(i)
    return [np.array(v) for v in g.values()]
class Bear:pass
def bear(work,height=2.0,fur=None,face=None,shag=1.0,detail='hero',claw=None,pad=None,skip=None,seed=77,**over):
    """makes the H_ and L_ parts of the bear in this file, at the real height. Returns .k (scale), .J (joints in metres), .L and .H (parts by name), .opts (options file for your own model.mjs), .scale(objects)"""
    S={**DETAIL[detail],**over};opts=dict(fur=fur or{},face=face or{},shag=shag,seed=seed)
    if claw:opts['claw']=claw
    if pad:opts['pad']=pad
    out=sculpt(work,opts);H=load_sculpt(out);I=Info(work);guide,head=H.pop('Guide'),H['Head'];R=Bear();R.H=H;R.k=height/2.0;R.opts=out+'/opts.json';R.I=I;L={}
    for n in('Shag','Mane','Ruff','Brows','Beard'):H[n]['no_shadow']=0
    L['Face'],mc=make_face(I,guide,head,S);L['Mouth']=make_mouth(I,mc,S);L['Eyes']=make_eyes(I,S);L['Scalp']=make_scalp(I,guide,S)
    q=dup(head,'L_Ears');cut(q,~I.isear(co(q))|(co(q)[:,0]<0));heal(q);mod(q,'REMESH',mode='VOXEL',voxel_size=.0050);mod(q,'SMOOTH',factor=.4,iterations=2);fewer(q,S['ear']);L['Ears']=mirror(q)
    for t in(1,1.08,.92,1.16,.85): # the quad tool refuses some meshes; another grid size helps
        o=dup(H['Body'],'L_Body',500);voxel(o,.0125*t,10,.6);inflate(o,.0085);heal(o);act(o);m=len(o.data.polygons);bpy.ops.object.quadriflow_remesh(mode='FACES',target_faces=S['body'],seed=1)
        if len(o.data.polygons)<m*.5 or t==.85:break
        D.objects.remove(o)
    if len(o.data.polygons)>S['body']*1.6:fewer(o,S['body']*2)
    L['Body']=o;log('Body','grid',t,'triangles',tris(o))
    for n,vs in(('Hands',.0042),('Feet',.0060)): # the left one, then its mirror image
        for t in(1,1.12,.9,1.25,.8): # the quad tool refuses some meshes; another grid size helps
            q=dup(H[n],'L_'+n,500);cut(q,co(q)[:,0]<0);voxel(q,vs*t,2);inflate(q,.0010);heal(q);act(q)
            if n=='Hands' and S[n.lower()]<900:fewer(q,S[n.lower()]);break # few faces: the quad tool would swallow the finger tips
            m=len(q.data.polygons);bpy.ops.object.quadriflow_remesh(mode='FACES',target_faces=S[n.lower()]//2,seed=1)
            if len(q.data.polygons)<m*.8 or t==.8:break
            D.objects.remove(q)
        if len(q.data.polygons)>S[n.lower()]*1.3:fewer(q,S[n.lower()])
        L[n]=mirror(q);log(n,'grid',t,'triangles',tris(L[n]))
    o=dup(H['Claws'],'L_Claws');fewer(o,S['claw']*20);L['Claws']=o;seat(o,[L['Hands'],L['Feet']])
    hid=(lambda p:np.asarray(skip(np.asarray(p,float)))) if skip else None
    if hid:drop(L['Body'],hid)
    rows={2:(0,.45),3:(0,.35,.70),4:(0,.28,.55,.80)};fz=[]
    for n,(share,wide,rw) in S['strip'].items():
        def rule(k,root,u,n=n,share=share,wide=wide,rw=rw):
            if u>share or(hid and n in('Shag','Mane') and hid(root[None])[0]):return None
            return wide,rows[rw],n.lower()
        o=locks(H[n],'L_'+n,rule,sizes={102:(10,9)});(fz.append(o) if n in('Ruff','Brows','Beard') else L.__setitem__(n,o))
    L['FaceFur']=joinlocks(fz,'L_FaceFur');D.objects.remove(guide);R.L=L
    low=detail=='soldier';HB=['H_Body','H_Coat'];tag(L['Body'],HB,(.036,.080) if low else(.026,.060),.80);tag(L['Hands'],['H_Hands','H_PawCoat'],(.014,.032) if low else(.008,.022),1.15);tag(L['Feet'],['H_Feet','H_PawCoat'],(.010,.026),.95);tag(L['Claws'],['H_Claws'],(.003,.008),.8);tag(L['Ears'],['H_Head','H_HeadCoat'],(.008,.022),1.1);tag(L['Scalp'],['H_Head','H_HeadCoat'],(.030,.070) if low else(.018,.045),.95);tag(L['Face'],['H_Head','H_Nose','H_FaceCoat'],(.0110,.0260),1.5 if low else 2.2);tag(L['Eyes'],['H_Eyes'],(.003,.008),1.3)
    faceuv(L['Face']);I.d['k']=R.k;I.d['detail']=detail;json.dump(I.d,open(out+'/bear.json','w'));R.J=joints(work);R.scale=lambda os_:[scale(o,R.k) for o in os_];R.scale(list(H.values())+list(L.values()));R.body=L['Body'];log('bear',detail,'triangles',sum(tris(o) for o in L.values()),{n:tris(o) for n,o in L.items()});return R
def faceuv(o):
    """one piece for the whole face, opened under the chin where the fur hides the cut"""
    act(o);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.unwrap(method='ANGLE_BASED',margin=0.001);bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.minimize_stretch(fill_holes=True,blend=0,iterations=300);bpy.ops.object.mode_set(mode='OBJECT');o['keep_uv']=1
def joinlocks(os_,name):
    data=[json.loads(o['locks']) for o in os_];n=np.cumsum([0]+[len(o.data.vertices) for o in os_]);o=join(os_,name);o['locks']=json.dumps(dict(col=sum((d['col'] for d in data),[]),kind=[(a+int(b),r,t) for d,b in zip(data,n) for a,r,t in d['kind']]));return o
def scale(o,k):put(o,co(o)*k);[o.__setitem__('ray',[float(v)*k for v in o['ray']]) for _ in(0,) if 'ray' in o];return o
# ---------------------------------------------------------------- stage 3
def joints(work):
    I=Info(work);k=I.k;f=lambda v:(np.asarray(v,float)*k).tolist();return {n:(v if n in('aF','aS','pN') else v*k if n=='ER' else [f(p) for p in v] if isinstance(v[0],list) and isinstance(v[0][0],list) else f(v)) for n,v in I.J.items()}
def INFO(work):
    """what the movements should know about this heavy body: Rig(name, J, hold=.., **bear.INFO(W))"""
    k=Info(work).k;return dict(arm_out=.075*k,stance=1.06,solids={n:r*k for n,r in dict(LeftUpperLeg=.150,RightUpperLeg=.150,LeftLowerLeg=.105,RightLowerLeg=.105,Chest=.235,Spine=.265,Hips=.235).items()})
def chain_beard(r,work,**kw):
    """bones for a long beard, call before create(). Returns the name, or None when the beard is short"""
    I=Info(work);k=I.k
    if I.beard<.15:return None
    h=lambda y,z:(0,(I.HY+y)*k,(I.HZ+z)*k);L=I.beard;r.chain('Beard','Head',[h(-.185,-.165),h(-.200,-.165-L*.36),h(-.198,-.165-L*.70),h(-.190,-.165-L*1.02)],FWD_,**{**dict(stiff=90,grav=7,drag=5,wind=.5,rad=0),**kw});return 'Beard'
FWD_=(0,-1,0)
def face_parts():return ['L_'+n for n in FACE]
def body_parts():return ['L_'+n for n in BODY if 'L_'+n in D.objects]
def weights(r,work):
    from skeleton import setw,getw,SIDES
    I=Info(work);k=I.k;ob=lambda n:D.objects['L_'+n];nd=np.array([0,-.28,.96]);j0=np.array(I.J['spine'][5])
    headk=lambda p:ss(-.075,.045,(p/k-j0)@nd)
    body=ob('Body');r.skin(body);n,W=getw(body);p=co(body);h=headk(p)*(np.abs(p[:,0])<.30*k);w={a:W[:,i]*(1-h) for i,a in enumerate(n)};w['Head']=h;setw(body,w)
    def upper(o,pts,spread=None): # head and neck: turning is shared out the same way in skin, scalp and mane
        near=r.near(o,body,apply=False,pts=pts);t=headk(pts);bones=set(near)|{'Head'};return {b:near.get(b,0*t)*(1-t)+(t if b=='Head' else 0) for b in bones}
    setw(ob('Scalp'),upper(ob('Scalp'),co(ob('Scalp'))));r.hands(ob('Hands'));r.feet(ob('Feet'))
    for q in('Face','Mouth'):r.rigid(ob(q),'Head')
    o=ob('Ears');q=co(o)/k;q[:,0]=np.abs(q[:,0]);e=ss(-.045,-.010,(q-I.ear[0])@I.ear[2])
    if 'LeftEar' in r.B:x=co(o)[:,0];setw(o,{'LeftEar':e*(x>0),'RightEar':e*(x<=0),'Head':1-e})
    else:r.rigid(o,'Head')
    r.rigid(ob('Eyes'),'*Eye')
    # claws: each on the last bone of its finger, or on the toes
    o=ob('Claws');p=co(o);lab,cnt=pieces(o);w={}
    for i in range(len(cnt)):
        on=lab==i;c=p[on].mean(0);s='Left' if c[0]>0 else 'Right'
        if c[2]<.25*k:b=s+'Toes'
        else:b=min([x for x in r.B if x.startswith(s) and x.endswith('Distal')],key=lambda x:(r.B[x][2]-Vector(c)).length)
        w.setdefault(b,np.zeros(len(p)))[on]=1
    setw(o,w)
    if 'L_Shag' in D.objects:r.locks(ob('Shag'),body)
    def strands(o,fn):
        kd=json.loads(o['locks'])['kind'];p=co(o);roots=np.array([p[a:a+3].mean(0) for a,_,_ in kd]);base=fn(roots);w={b:np.zeros(len(p)) for b in base}
        for j,(a,m,t) in enumerate(kd):
            for b in base:w[b][a:a+m*3+1]=base[b][j]
        return w,kd,p
    if 'L_Mane' in D.objects:w,_,_=strands(ob('Mane'),lambda q:upper(ob('Mane'),q));setw(ob('Mane'),w)
    o=ob('FaceFur');w,kd,p=strands(o,lambda q:{'Head':np.ones(len(q))})
    if 'Beard' in r.CH:
        from skeleton import along
        ch=['Beard1','Beard2','Beard3'];cw,u=along(p,r.CH['Beard'],ch,.35);g=np.zeros(len(p))
        for a,m,t in kd:
            if t=='beard' and np.ptp(p[a:a+m*3+1,2])>.10*k and p[a:a+3,1].mean()<(I.HY-.06)*k and abs(p[a:a+3,0].mean())<.085*k:g[a:a+m*3+1]=1
        g=g*ss(0,.45,u);w['Head']=1-g
        for b in ch:w[b]=cw[b]*g
    setw(o,w);shapes(I)
def shapes(I):
    """the 9 face shapes on every part of the face"""
    k=I.k;HY,HZ,E,ER=I.HY,I.HZ,I.E,I.ER;ob=lambda n:D.objects['L_'+n];RIM={};b=bmesh.new();b.from_mesh(ob('Face').data);lay=b.verts.layers.int.get('mouth')
    for s in(1,-1):
        q=np.array([list(v.co) for v in b.verts if v.is_boundary and v.co.x*s>0 and not(lay and v[lay])])/k;u,z,w=I.eye(q,s);on=(np.hypot(u,z)<.040)&(w>0);u,v=u[on],z[on]-I.tilt*u[on];a,c=u.argmin(),u.argmax();mid=v[a]+(v[c]-v[a])*(u-u[a])/(u[c]-u[a]);i=np.arange(len(u));U=(v>mid+1e-6)|(i==a)|(i==c);L=(v<=mid+1e-6)|(i==a)|(i==c);RIM[s]=[(u[j][np.argsort(u[j])],v[j][np.argsort(u[j])]) for j in(U,L)];log('eye rim',s,'points',len(u),'wide %.1f mm'%((u.max()-u.min())*1000))
    b.free();rimv=lambda u,s:(np.interp(u,*RIM[s][0]),np.interp(u,*RIM[s][1]));yF,yC=I.yF,I.yC;W=.090;ez=E[2]-HZ;bz=.084
    def closed(u,s):
        (a,v),_=RIM[s];ua,ub,va,vb=a[0],a[-1],v[0],v[-1];up,lo=rimv(np.array([(ua+ub)/2]),s);d=lo[0]+.24*(up[0]-lo[0])-(va+vb)/2;x=np.clip((u-ua)/(ub-ua),0,1);return va+(vb-va)*x+d*(1-np.abs(2*x-1)**2.4)
    def shape(name,p,low):
        q=p.copy();x=p[:,0];ax=np.abs(x);sg=np.where(x>=0,1,-1);y=p[:,1]-HY;z=p[:,2]-HZ;m=I.mz(y);d=m-z;f=(yC-y)/(yC-yF);fc=np.clip(f,0,1);below=(low==1)|((low==0)&(d>0))
        def jaw(deg):
            fade=ss(.035,-.095,y)*(1-ss(.10,.17,d));lo=lerp(.30,1,np.maximum(ss(0,.40,f),ss(0,.05,d)));hi=.30*gs(fc*(yC-yF),.022)*gs(np.minimum(d,0),.026);a=np.radians(deg)*np.where(below,lo,hi)*fade;yp,zp=.0,-.075;dy,dz=q[:,1]-HY-yp,q[:,2]-HZ-zp;q[:,1]=HY+yp+dy*np.cos(a)-dz*np.sin(a);q[:,2]=HZ+zp+dz*np.cos(a)+dy*np.sin(a)
        front=ss(-.02,-.08,y);line=gs(np.maximum(np.abs(d)-.006,0),.026)*front;side=ss(1.0,.25,f)*ss(-.35,.0,f) # along the lips, growing towards the corners
        brow=ss(.024,.046,z-ez-(ax-E[0])*.08)*gs(np.maximum(np.abs(z-bz)-.010,0),.028)*(1-ss(.130,.170,ax))*ss(-.02,-.06,y);inner=1-ss(.030,.090,ax);cheek=gs(np.sqrt((ax-.092)**2+(z+.018)**2+(y+.115)**2),.040)
        def lids(s_,k_lo): # lower lids pushed up a little by the cheeks
            for s in s_:
                u,zz,w=I.eye(p,s);v=zz-I.tilt*u;up,lo=rimv(u,s);on=(np.abs(u)<.036)&(w>-.01)&(np.abs(v)<.05);h=np.where((v<(up+lo)/2)&on,1-ss(.001,.020,lo-v),0)*np.clip(1-(u/.036)**2,0,1);r=np.linalg.norm(p-E*[s,1,1],axis=1);q[:,2]+=k_lo*h;q[:,1]-=.2*k_lo*h
        if name=='MouthOpen':jaw(21);q[:,2]+=.004*line*(~below)*ss(.2,.9,f)
        elif name=='MouthO':jaw(12);g=line*ss(.0,.6,f);q[:,0]-=x*.30*g;q[:,1]-=.012*g
        elif name=='Smile':q[:,2]+=.0230*line*side+.0095*cheek;q[:,1]+=.0080*line*side;q[:,0]+=sg*(.0085*line*side+.004*cheek);q[:,2]-=.0040*line*ss(.75,1,f);lids((1,-1),.0042);q[:,2]+=.004*brow*(1-inner)
        elif name=='Sad':q[:,2]-=.0190*line*side;q[:,0]-=sg*.004*line*side;q[:,2]+=.004*line*ss(.7,1,f);q[:,2]+=brow*(.0210*inner-.0110*(1-inner));q[:,0]-=sg*.004*brow*inner
        elif name=='BrowUp':q[:,2]+=.0180*brow
        elif name=='Angry':q[:,2]+=brow*(-.0185*inner+.0080*(1-inner));q[:,0]-=sg*.0080*brow*inner;q[:,1]-=.0050*brow*inner;q[:,2]+=.0055*line*(~below)*gs(f-.55,.35);q[:,2]+=.0030*gs(np.hypot(ax-.045,z-.012),.03)*front;lids((1,-1),.0025)
        elif name in('BlinkLeft','BlinkRight','EyesWide'):
            for s in((1,) if name=='BlinkLeft' else (-1,) if name=='BlinkRight' else (1,-1)):
                u,zz,w=I.eye(p,s);v=zz-I.tilt*u;up,lo=rimv(u,s);r=np.sqrt(u*u+zz*zz+w*w);on=(np.abs(u)<.040)&(w>-.012)&(np.abs(v)<.060)&(r<.072);hi=v>=(up+lo)/2;meet=closed(u,s)
                if name=='EyesWide':g=np.where(hi,1-ss(0,.024,v-up),0)*on;q[:,2]+=.0050*g*np.clip(1-(u/.032)**2,0,1);continue
                g=np.where(hi,1-ss(.001,.028,v-up),1-ss(.001,.017,lo-v))*on;g=g*(1-ss(.030,.040,np.abs(u)));nv=v+np.where(hi,meet-.0011-up,meet+.0004-lo)*g;ins=r<ER+.0028;keep=np.where(ins,ER+.0024,np.maximum(r,ER+np.where(hi,.0060,.0048)));rr=r*(1-g)+keep*g;nz=nv+I.tilt*u;nw=np.sqrt(np.maximum(rr**2-u**2-nz**2,1e-6));mv=g>1e-3;q[mv]=I.eyeback(u,nz,nw,s)[mv]
        return q
    def add(o,low,groups=None):
        p=co(o)/k;o.shape_key_add(name='Basis')
        for n in KEYS:
            if groups is None:q=shape(n,p,low)
            else: # a lock moves in one piece, with its root
                q=p.copy();roots=np.array([p[a:a+3].mean(0) for a,_ in groups]);mv=shape(n,roots,np.zeros(len(roots)))-roots
                for (a,c),d in zip(groups,mv):q[a:c]+=d
            assert np.isfinite(q).all(),(o.name,n);sk=o.shape_key_add(name=n,from_mix=False);sk.data.foreach_set('co',(q*k).ravel());sk.slider_min=0;sk.slider_max=1
    def lipof(o):a=np.empty(len(o.data.vertices),int);o.data.attributes['lip'].data.foreach_get('value',a);return np.where(a==2,1,np.where(a==1,-1,0))
    add(ob('Face'),lipof(ob('Face')));add(ob('Mouth'),lipof(ob('Mouth')));add(ob('Scalp'),np.zeros(len(ob('Scalp').data.vertices)));o=ob('FaceFur');add(o,None,[(a,a+m*3+1) for a,m,_ in json.loads(o['locks'])['kind']]);o=ob('Eyes');o.shape_key_add(name='Basis')
    for n in KEYS:o.shape_key_add(name=n,from_mix=False)
