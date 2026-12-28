# rig_army.py: loads one model of table.py unchanged, removes a display base, scales it, gives it skeleton and weights. Blender -b --factory-startup -P rig_army.py -- <work folder> <Name>
import sys,os;H=os.path.dirname(os.path.abspath(__file__));K=os.path.normpath(H+'/../../kit');sys.path[:0]=[H,K]
from adopt import *;from skeleton import *;from table import T;from faces import F as FACE
from mathutils.bvhtree import BVHTree
W,NAME=sys.argv[sys.argv.index('--')+1:][:2];t=T[NAME];clean();m=Model(dict(model=t['model']+'.glb',height=t['read']),NAME);o=m.o;k=t['height']/t['read'];mid=np.array([*t['mid'],0.])
fc=FACE[NAME];cx=fc['cx']
def lips(co_):
    """distance above the lip line, and whether this place belongs to the mouth"""
    x,y,z=np.asarray(co_,float).T;ax=np.abs(x-cx);return z-fc['line'](ax,y),(y<fc['corner'])&(ax<fc['wide'])
if 'line' in fc: # new points exactly on the lips, so that the mouth can open later; the skin stays closed for now
    b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();P_=np.array([v.co[:] for v in b.verts]);d,on=lips(P_);d[np.abs(d)<2e-4*t['read']]=0
    for i in np.nonzero(d==0)[0]:
        if on[i]:b.verts[i].co.z=float(P_[i,2]-lips(P_[i:i+1])[0][0])
    E_=[(e,e.verts[0].index,e.verts[1].index) for e in b.edges]
    for e,i,j in E_:
        if d[i]*d[j]<0 and (on[i] or on[j]):
            u=d[i]/(d[i]-d[j]);p0,p1=P_[i],P_[j]
            for _ in range(6):q=p0+(p1-p0)*u;k_=lips(q[None])[0][0];u=np.clip(u-k_/(d[j]-d[i]),.02,.98)
            q=p0+(p1-p0)*u
            if q[1]<fc['corner'] and abs(q[0]-cx)<fc['wide']:bmesh.utils.edge_split(e,e.verts[0] if e.verts[0].index==i else e.verts[1],float(u))
    for f in list(b.faces):
        v=[v for v in f.verts if abs(lips(np.array(v.co)[None])[0][0])<1e-4*t['read'] and lips(np.array(v.co)[None])[1][0]]
        if len(v)==2 and not b.edges.get(v):bmesh.utils.face_split(f,v[0],v[1])
    bmesh.ops.triangulate(b,faces=[f for f in b.faces if len(f.verts)>3]);b.to_mesh(o.data);b.free()
_b=bmesh.new();_b.from_mesh(o.data);TREE=BVHTree.FromBMesh(_b);_b.free()
b=bmesh.new();b.from_mesh(o.data);hole=any(e.is_boundary for e in b.edges);b.free();m.close() if hole else None # the cut soles
F=lambda q:(np.asarray(q,float)-mid)*k;raw=co(o);x,y,z=raw.T;put(o,F(raw));p=co(o);S={a:{n:F(v) for n,v in t[a].items()} for a in('L','R')};sp=[F(q) for q in t['spine']];quad='fingers' in t['L']
sym=lambda n:[float(abs(S['L'][n][0])+abs(S['R'][n][0]))/2,*[float(q) for q in (S['L'][n][1:]+S['R'][n][1:])/2]]
J={n:sym(n) for n in('CL','SH','EL','WR','HP','KN','AN','ball')};J['toeEnd']=sym('toe');J['spine']=[q.tolist() for q in sp];J['EYE']=sp[6].tolist()
EYES={}
for a,x_ in SIDES: # the eye sits where the painted one is; it looks half forward, half the way the skin faces there
    ex,ey,ez,er,ew=fc['eye'];q=Vector((cx+x_*ex,ey,ez));hit,nm,_,_=TREE.find_nearest(q);d=np.array(nm)*(1-ew)+np.array((0,-1.,0))*ew;d[2]*=.35;d/=np.linalg.norm(d);EYES[a]=(np.array(hit)-d*er*fc.get('sink',.74),d);log('eye',a,np.round(hit,3),np.round(d,2))
FING={k:v for k,v in fc.get('L',{}).items()}
class Army(Rig):
    def __init__(s):
        s.name=NAME;s.J=J;s.B={};s.CH={};s.info=dict(name=NAME,J=J,hold='none',chains=[],props={},kind=t['kind'],tempo=t['tempo'],height=t['height'],quad=quad,paw='paw' in t);b=s.bone;L=t['height'];b('Root',None,(0,0,0),(0,-.1*L,0),UP,False);par='Root'
        for i,n in enumerate(('Hips','Spine','Chest','UpperChest','Neck','Head')):d=unit(sp[i+1]-sp[i]);b(n,par,sp[i],sp[i+1],UP if abs(d[1])>.6 else FWD);par=n
        if 'jaw' in t:b('Jaw','Head',*[F(q) for q in t['jaw']],UP)
        if 'pivot' in fc:b('Jaw','Head',*[F(np.add(fc[q],(cx,0,0))) for q in('pivot','chin')],UP)
        for a,x_ in SIDES:
            c,d=EYES[a];b(a+'Eye','Head',F(c),F(c+d*fc['eye'][3]*2),UP);b(a+'Lid','Head',F(c),F(c+d*fc['eye'][3]*2.2),UP)
            if 'ear' in fc:b(a+'Ear','Head',*[F((cx+x_*q[0],q[1],q[2])) for q in fc['ear']],FWD)
        for a,x_ in SIDES:
            q=S[a[0]]
            def limb(u,l,A_,B_,C_,pu):
                e=np.cross(unit(B_-A_),unit(C_-B_));log('nearly straight',a,u) if np.linalg.norm(e)<.03 else None
                e=unit(e);b(a+u,pu,A_,B_,np.cross(e,unit(B_-A_)));b(a+l,a+u,B_,C_,np.cross(e,unit(C_-B_))) # the bending plane the model was sculpted with
            b(a+'Shoulder','UpperChest',q['CL'],q['SH'],UP);limb('UpperArm','LowerArm',q['SH'],q['EL'],q['WR'],a+'Shoulder');d=unit(q['HAND']-q['WR']);b(a+'Hand',a+'LowerArm',q['WR'],q['HAND'],UP if abs(d[2])<.7 else FWD)
            if a=='Left':
                for n,c in FING.items():
                    for i in(0,1):b('Left%s%s'%(n,'AB'[i]),'LeftHand' if i==0 else 'Left%sA'%n,F(c[i]),F(c[i+1]),FWD if n!='Thumb' else BACK)
            if 'fingers' in q:b(a+'Fingers',a+'Hand',q['HAND'],q['fingers'],UP)
            limb('UpperLeg','LowerLeg',q['HP'],q['KN'],q['AN'],'Hips');b(a+'Foot',a+'LowerLeg',q['AN'],q['ball'],UP);b(a+'Toes',a+'Foot',q['ball'],q['toe'],UP)
            if 'wing' in t:
                w=[F(v) for v in t['wing'][a[0]]];pp='Chest'
                for i in range(len(w)-1):b(a+'Wing%d'%(i+1),pp,w[i],w[i+1],BACK);pp=a+'Wing%d'%(i+1)
        if 'tail' in t:
            q=[F(v) for v in t['tail']];par='Hips'
            for i in range(len(q)-1):b('Tail%d'%(i+1),par,q[i],q[i+1],UP if abs(unit(q[i+1]-q[i])[2])<.8 else FWD);par='Tail%d'%(i+1)
            s.follow(['Tail%d'%(i+1) for i in range(len(q)-1)],150,2,5,.35)
r=Army()
for n,(f,pts,d) in t.get('cloth',{}).items():
    q=[F(v) for v in pts];X=float(q[0][0]);Y=float(q[0][1]);r.chain(n,'Hips',q,FWD if d<0 else BACK,stiff=48,grav=9,drag=4,wind=.6,rad=0,box=dict(bone='Hips',x=[X,-.05*k,X,.05*k],y=[None,0,Y+.03*k,.05*k] if d<0 else [Y-.03*k,-.05*k,None,0]))
r.create()
# ---------------------------------------------------------------- weights: Blender's own on the closed skin in the pose it was sculpted in, then rules for what must stay stiff
seg_={n:(np.array(v[1]),np.array(v[2])) for n,v in r.B.items() if v[4] and not any(n.startswith(c) for c in t.get('cloth',{})) and n!='Jaw' and not n.endswith(('Eye','Lid','Ear')) and not any(n.startswith('Left'+k_) for k_ in FING)};names,M=m.heat(seg_);M=m.blur(M,.5,t.get('soft',4));w={n:M[:,i] for i,n in enumerate(names)}
def seg_near(p_,c):
    """distance to a finger and how far along it (0 knuckle, 1 middle joint, 2 tip; below 0 = still the palm)"""
    c=[np.array(v,float) for v in c];d1,_=seg(p_,c[0],c[1]);d2,_=seg(p_,c[1],c[2]);v1,v2=c[1]-c[0],c[2]-c[1];u1=(p_-c[0])@v1/(v1@v1);u2=(p_-c[1])@v2/(v2@v2);return np.minimum(d1,d2),np.where(d1<d2,np.minimum(u1,1),1+np.maximum(u2,0))
def give(test,share):
    """points passing test (0..1) take share {bone: number per point} instead"""
    q=np.broadcast_to(np.asarray(test,float),(len(p),))
    for n in w:w[n]=w[n]*(1-q)
    for n,v in share.items():w[n]=w.get(n,np.zeros(len(p)))+q*v
# loose things that were baked onto the skin behind them (a flap on a thigh, a shaft on a sleeve) are parted along the seam, nothing is removed
lowleg=sum(w[a+b] for a in('Left','Right') for b in('LowerLeg','Foot'));hands=sum(w[a+b] for a in('Left','Right') for b in('LowerArm','Hand'));lab=np.zeros(len(p),int);LB=list(t.get('cloth',{}))
for i,n in enumerate(LB):f,pts,d=t['cloth'][n];lab[np.asarray(f(x,y,z),bool)&(lowleg<.35)&(z<pts[0][2]-.035)]=i+1
wp=np.asarray(t['weapon'](x,y,z),bool) if t.get('weapon') else np.zeros(len(p),bool);lab[wp]=len(LB)+1
b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();og=b.verts.layers.int.new('og')
for v in b.verts:v[og]=v.index
fl={}
for f in b.faces:q=[int(lab[v.index]) for v in f.verts];m_=max(set(q),key=q.count);fl[f]=m_ if q.count(m_)>=len(q)/2 and (m_<=len(LB) or q.count(m_)==len(q)) else 0
ed=[e for e in b.edges if len(e.link_faces)==2 and fl[e.link_faces[0]]!=fl[e.link_faces[1]] and not (max(fl[g] for g in e.link_faces)>len(LB) and all(hands[v.index]>.45 for v in e.verts)) and not any(fl[g] and fl[g]<=len(LB) and e.verts[0].co.z>F(t['cloth'][LB[fl[g]-1]][1][0])[2]-.05*k for g in e.link_faces)]
def onlip(v):d,k_=lips((np.array(v.co)/k+mid)[None]);return abs(d[0])<2.5e-4*t['read'] and k_[0]
LIP=[] if 'line' not in fc else [e for e in b.edges if len(e.link_faces)==2 and onlip(e.verts[0]) and onlip(e.verts[1]) and np.prod([lips((np.array(f.calc_center_median())/k+mid)[None])[0][0] for f in e.link_faces])<0]
lipv={v for e in LIP for v in e.verts};LOOP=np.array([v.co[:] for v in lipv]) if LIP else None;log('lip edges',len(LIP));ed=list(set(ed)|set(LIP))
bmesh.ops.split_edges(b,edges=ed);b.verts.ensure_lookup_table();ix=np.array([v[og] for v in b.verts]);below=np.array([bool(v.link_faces) and np.mean([lips((np.array(f.calc_center_median())/k+mid)[None])[0][0] for f in v.link_faces])<0 for v in b.verts]) if LIP else None;vl=np.array([max([fl.get(g,0) for g in v.link_faces],default=0) for v in b.verts]);b.verts.layers.int.remove(og);b.to_mesh(o.data);b.free();log('parted edges',len(ed));w={n:v[ix] for n,v in w.items()};p=co(o);raw=p/k+mid;x,y,z=raw.T;hands=hands[ix];lowleg=lowleg[ix];wp=wp[ix]&((vl==len(LB)+1)|(hands>.45))
if 'robe' in t: # one long dress: hips above, below shared by both thighs so that it widens like cloth
    hi,lo=t['robe'];legs=sum(w[a+b] for a in('Left','Right') for b in('LowerLeg','Foot','Toes'));arms=sum(w[a+b] for a in('Left','Right') for b in('UpperArm','LowerArm','Hand'));dress=ss(hi+.03,hi-.05,z)*(z>lo-.02)*(1-ss(.35,.65,legs))*(arms<.3);dn=np.clip((hi-z)/(hi-lo),0,1);sd=ss(-.10,.10,x-mid[0]);give(dress,{'Hips':1-.72*dn,'LeftUpperLeg':.72*dn*sd,'RightUpperLeg':.72*dn*(1-sd)})
for i,n in enumerate(LB):
    f,pts,d=t['cloth'][n];top=np.asarray(f(x,y,z),bool)&(z>=pts[0][2]-.05)&(lowleg<.35);on=((vl==i+1)|top)*ss(.0,.10,pts[0][2]-z);a,u=along(p,r.CH[n],[n+str(j+1) for j in range(len(pts)-1)],.35);give(on,a);log(n,int((on>.5).sum()),'points')
for f,b in t.get('rigid',[]):give(m.blur(np.asarray(f(x,y,z),float),.4,1),{b:1.})
if quad:
    for a,_ in SIDES:give((w[a+'LowerArm']+w[a+'Hand']+w[a+'Fingers']>.5)*ss(t.get('paw_front',t['paw'])*1.18,t.get('paw_front',t['paw'])*.82,z),{a+'Fingers':1.})
# feet: stiff soles with one bend at the ball, or one stiff paw
for a,_ in SIDES:
    q=S[a[0]];leg=w[a+'LowerLeg']+w[a+'Foot']+w[a+'Toes']
    if 'paw' in t:give((leg>.5)*ss(t['paw']*1.18,t['paw']*.82,z),{a+'Toes':1.})
    else:d=(q['ball']-q['AN'])*[1,1,0];L=np.linalg.norm(d);h=(p-q['AN'])@d/(L*L);toe=ss(.86,1.12,h);sole=(leg>.5)*np.maximum(ss(q['AN'][2]*1.25,q['AN'][2]*.80,p[:,2]),ss(.35,.75,h)*ss(q['AN'][2]*1.9,q['AN'][2]*1.5,p[:,2]));give(sole,{a+'Toes':toe,a+'Foot':1-toe})
for f,b,s_ in t.get('stiff',[]):q=m.blur(np.asarray(f(x,y,z),float),.4,1);give(q,{b:np.full(len(p),s_),b.replace('UpperArm','Shoulder'):np.full(len(p),1-s_)})
if not quad:
    for a,_ in SIDES: # the hand is one stiff piece from the wrist on
        A_,B_=S[a[0]]['WR'],S[a[0]]['HAND'];d=B_-A_;h=(p-A_)@d/(d@d);near=np.linalg.norm(p-(A_+B_)/2,axis=1)<2.2*np.linalg.norm(d);q=ss(-.25,.35,h)*((w[a+'LowerArm']+w[a+'Hand'])>.5)*near;give(q,{a+'Hand':1.})
    give(wp&~(w['LeftHand']>.6),{'RightHand':1.})
if LIP: # everything under the lips goes with the jaw; behind the corner of the mouth the cheek stretches softly
    d,_=lips(raw);ax=np.abs(x-cx);yc,yp=fc['corner'],fc['pivot'][1];back_=1-ss(yc-.25*(yp-yc),yp,y);so=np.maximum(fc['soft']*ss(yc-.02*t['read'],yp,y),1e-6);under=np.where(y<yc,np.where(np.abs(d)<3e-4*t['read'],below,d<0),1-ss(-so,so,d));head=ss(.15,.5,w['Head']+w['Neck']*.6);neck=ss(yp+.02*t['read'],yp-.04*t['read'],y);give(under*back_*head*neck*(ax<fc['wide']*1.6)*(z>fc['chin'][2]-.12*t['read']),{'Jaw':1.})
if 'ear' in fc:
    for a,x_ in SIDES:e0,e1=[np.array((cx+x_*q[0],q[1],q[2])) for q in fc['ear']];u=(raw-e0)@(e1-e0)/((e1-e0)@(e1-e0));give(m.blur(np.asarray(fc['ear_part'](np.abs(x-cx),y,z),float)*(np.sign(x-cx)==x_),.5,2)*ss(-.05,.45,u),{a+'Ear':1.})
if FING: # each finger takes the skin nearest to it, beyond its own knuckle
    ds={n:seg_near(raw,c) for n,c in FING.items()};best=np.min([v[0] for v in ds.values()],0)
    for n,(d_,u) in ds.items():
        mine=m.blur((d_<=best+1e-9).astype(float)*(w['LeftHand']>.5),.35,1);sh=ss(-.10,.35,u);b2=ss(.80,1.20,u);give(mine*sh,{'Left%sA'%n:1-b2,'Left%sB'%n:b2})
if 'jaw' in t:give(m.blur(np.asarray(t['jaw_part'](x,y,z),float)*(w['Head']>.3),.5,2),{'Jaw':1.})
r.info['weapon']=[int(i) for i in np.nonzero(wp)[0]];setw(o,w)
# ---------------------------------------------------------------- sheet 1024, material, names
mt=m.material();mt.name='K_'+NAME
for kk,im in m.img.items():
    im.scale(1024,1024);f=W+'/%s_%s.jpg'%(NAME,kk);im.file_format='JPEG';im.filepath_raw=f;im.save();n=D.images.load(f);n.name=NAME+'_'+kk;n.colorspace_settings.name='sRGB' if kk=='color' else 'Non-Color';n.pack()
    for nd in mt.node_tree.nodes:
        if nd.bl_idname=='ShaderNodeTexImage' and nd.image==im:nd.image=n
o.data.materials.clear();o.data.materials.append(mt);o.data.polygons.foreach_set('material_index',[0]*len(o.data.polygons));o.name=o.data.name=NAME+'_Body';o.parent=r.arm;q=o.modifiers.new('Skeleton','ARMATURE');q.object=r.arm
if 'cap' in o.data.attributes:o.data.attributes.remove(o.data.attributes['cap'])
exec(open(H+'/face_mesh.py').read())
log('BOX',co(o).min(0).round(2),co(o).max(0).round(2));r.finish(W+'/3_rigged.blend')
