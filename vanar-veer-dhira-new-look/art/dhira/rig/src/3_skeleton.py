# Step 3: skeleton, skin weights and face shapes. Blender -b <work>/2_textured.blend -P 3_skeleton.py -- <work folder>
import bpy,bmesh,json,sys,os,numpy as np
from mathutils import Vector,Matrix
from mathutils.kdtree import KDTree
W=sys.argv[sys.argv.index('--')+1];HERE=os.path.dirname(os.path.abspath(__file__));J=json.load(open(HERE+'/joints.json'))
C=bpy.context;D=bpy.data;HZ=J['HZ'];MW=J['MW'];E=np.array(J['EYE']);ER=J['ER']
def log(*a):print('R',*a,flush=True)
def sel(os,active=None):
    for x in C.selected_objects:x.select_set(False)
    for o in os:o.hide_set(False);o.select_set(True)
    C.view_layer.objects.active=active or os[0]
def ss(a,b,x):t=np.clip((np.asarray(x,float)-a)/(b-a),0,1);return t*t*(3-2*t)
V=lambda *a:Vector(a)
# ================= BONES =================
# name: (parent, start, end, side the bone bends towards)
B={};L_=lambda p:tuple(p)
FWD=(0,-1,0);BACK=(0,1,0)
def bone(n,par,a,b,z=FWD,deform=True):B[n]=(par,Vector(a),Vector(b),Vector(z),deform)
bone('Root',None,(0,0,0),(0,-.15,0),(0,0,1),False)
bone('Hips','Root',(0,.012,.70),(0,.01,.755));bone('Spine','Hips',(0,.01,.755),(0,.008,.85));bone('Chest','Spine',(0,.008,.85),(0,.01,.94));bone('UpperChest','Chest',(0,.01,.94),(0,.016,1.03));bone('Neck','UpperChest',(0,.016,1.03),(0,.026,1.115));bone('Head','Neck',(0,.026,1.115),(0,.026,1.36));bone('HairTop','Head',(0,-.01,1.345),(0,.03,1.46),BACK)
FN=['Index','Middle','Ring','Little']
for side,s in(('Left',1),('Right',-1)):
    m=lambda p:(p[0]*s,p[1],p[2]);aF,aS,pN=(np.array(J[k]) for k in('aF','aS','pN'));WR=np.array(J['WR'])
    bone(side+'Eye','Head',m(E),m(E+[0,-.05,0]),(0,0,1));ec=np.array(J['earC']);bone(side+'Ear','Head',m((.122,.018,ec[2])),m((.205,.035,ec[2]+.012)),FWD)
    bone(side+'Shoulder','UpperChest',m((.028,.012,1.012)),m(J['SH']));bone(side+'UpperArm',side+'Shoulder',m(J['SH']),m(J['EL']));bone(side+'LowerArm',side+'UpperArm',m(J['EL']),m(J['WR']));bone(side+'Hand',side+'LowerArm',m(WR),m(WR+aF*.05),m(pN))
    for f,q in zip(FN,J['fingers']):
        q=[m(p) for p in q];bone(side+f+'Metacarpal',side+'Hand',q[0],q[1],m(pN));par=side+f+'Metacarpal'
        for k,(a,b) in enumerate(zip(q[1:-1],q[2:])):n=side+f+['Proximal','Intermediate','Distal'][k];bone(n,par,a,b,m(pN));par=n
    T=[m(p) for p in J['thumb']];tz=np.array(m(pN))*.45+np.array(m(-aS))*.9;par=side+'Hand'
    for k,n in enumerate(('ThumbMetacarpal','ThumbProximal','ThumbDistal')):bone(side+n,par,T[k],T[k+1],tz);par=side+n
    pc=WR+aF*.066+pN*.024;bone(side+'HandProp',side+'Hand',m(pc),m(pc+aS*.08),m(pN),False)
    bone(side+'UpperLeg','Hips',m(J['HP']),m(J['KN']),BACK);bone(side+'LowerLeg',side+'UpperLeg',m(J['KN']),m(J['AN']),BACK);bone(side+'Foot',side+'LowerLeg',m(J['AN']),m(J['ball']),(0,0,1));bone(side+'Toes',side+'Foot',m(J['ball']),m(J['toeEnd']),(0,0,1))
par='Hips';tl=J['tail']
for i in range(10):bone('Tail%d'%(i+1),par,tl[i],tl[i+1],(0,0,1) if i<5 else (0,-1,0));par='Tail%d'%(i+1)
CH={}
def chain(n,par,pts,z):
    CH[n]=[Vector(p) for p in pts]
    for i in range(len(pts)-1):bone(n+str(i+1),par,pts[i],pts[i+1],z);par=n+str(i+1)
for n,k,ln,dx in(('ScarfA',0,.5,.09),('ScarfB',1,.38,.2)):chain(n,'UpperChest',[(.05+.01*k,.118,1.075),(.06+dx*.35,.165,1.03),(.055+dx*.8,.205,.93-.02*k),(.05+dx*1.1,.19+.03*k,1.075-ln*.68),(.045+dx*1.35,.235+.03*k,1.075-ln)],BACK)
q0=(.088,-.07,.742)
for n,dx,l in(('SashA',.03,.17),('SashB',.062,.13)):chain(n,'Hips',[(q0[0],q0[1]-.02,q0[2]),(q0[0]+dx*.75,q0[1]-.045,q0[2]-l*.52),(q0[0]+dx*1.15,q0[1]-.05,q0[2]-l)],FWD)
chain('FrontCloth','Hips',[(0,-.105,.70),(0,-.121,.58),(0,-.117,.47),(0,-.106,.362)],FWD);chain('BackCloth','Hips',[(0,.115,.715),(0,.13,.62),(0,.125,.528)],BACK);chain('Conch','UpperChest',[(0,-.105,.955),(0,-.117,.85)],FWD)
ar=D.armatures.new('DhiraSkeleton');arm=D.objects.new('Dhira',ar);C.scene.collection.objects.link(arm);sel([arm]);bpy.ops.object.mode_set(mode='EDIT')
for n,(p,a,b,z,d) in B.items():
    e=ar.edit_bones.new(n);e.head=a;e.tail=b;e.align_roll(z);e.use_deform=d
    if p:e.parent=ar.edit_bones[p];e.use_connect=(e.parent.tail-e.head).length<1e-5 and n not in('Hips',)
bpy.ops.object.mode_set(mode='OBJECT');ar.display_type='STICK';log('bones',len(ar.bones),'moving the skin',sum(b.use_deform for b in ar.bones))
# ================= SKIN WEIGHTS =================
ob=lambda n:D.objects['L_'+n]
def co(o):a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',a);return a.reshape(-1,3)
def setw(o,w): # w: {bone: array per vertex}; keep the 4 strongest, sum to 1
    n=list(w);M=np.stack([np.broadcast_to(np.asarray(w[k],float),(len(o.data.vertices),)) for k in n],1);M=np.clip(M,0,None)
    if M.shape[1]>4:cut=np.sort(M,1)[:,-4][:,None];M=np.where(M>=cut,M,0)
    M[M<.004]=0;M/=M.sum(1)[:,None];o.vertex_groups.clear()
    for j,k in enumerate(n):
        i=np.nonzero(M[:,j])[0]
        if len(i):
            g=o.vertex_groups.new(name=k)
            for q in i:g.add([int(q)],float(M[q,j]),'REPLACE')
def getw(o):
    n=[g.name for g in o.vertex_groups];M=np.zeros((len(o.data.vertices),len(n)))
    for v in o.data.vertices:
        for g in v.groups:M[v.index,g.group]=g.weight
    return n,M
def heat(o,bones): # Blender's heat weights, with only the named bones allowed
    for b in ar.bones:b.use_deform=b.name in bones
    o.vertex_groups.clear();sel([o,arm],arm);bpy.ops.object.parent_set(type='ARMATURE_AUTO');n,M=getw(o);miss=int((M.sum(1)<.01).sum())
    for m in list(o.modifiers):o.modifiers.remove(m)
    o.parent=None;log('heat',o.name,'points without weight',miss);return n,M
def seg(p,a,b):a=np.array(a);b=np.array(b);d=b-a;t=np.clip((p-a)@d/(d@d),0,1);return np.linalg.norm(p-a-t[:,None]*d,axis=1),t
def along(p,pts,names,soft=.22): # smooth weights down a chain of bones
    pts=[np.array(q) for q in pts];best=np.full(len(p),9.);u=np.zeros(len(p))
    for i in range(len(pts)-1):
        d,t=seg(p,pts[i],pts[i+1]);k=d<best;best=np.where(k,d,best);u=np.where(k,i+t,u)
    w=[]
    for i in range(len(names)):
        lo=ss(i-soft,i+soft,u) if i else np.ones(len(p));hi=1-ss(i+1-soft,i+1+soft,u) if i<len(names)-1 else np.ones(len(p));w.append(lo*hi)
    return dict(zip(names,w)),u
# knees and fur stay 6 mm inside the trousers
from mathutils.bvhtree import BVHTree
dh=ob('Dhoti').data;tr=BVHTree.FromPolygons([v.co.copy() for v in dh.vertices],[tuple(q.vertices) for q in dh.polygons]);nin=0
for n in('Body','Tufts'):
    o=ob(n);p=co(o)
    for i in np.nonzero((p[:,2]>.338)&(p[:,2]<.50)&(p[:,1]<.09)&(np.abs(p[:,0])<.2))[0]:
        s=1 if p[i,0]>0 else -1;a,c=(J['KN'],J['HP']) if p[i,2]>J['KN'][2] else(J['AN'],J['KN']);t=(p[i,2]-a[2])/(c[2]-a[2]);ax=np.array([(a[0]+(c[0]-a[0])*t)*s,a[1]+(c[1]-a[1])*t,p[i,2]]);r=p[i]-ax;l=np.linalg.norm(r)
        h=tr.ray_cast(Vector(ax),Vector(r/max(l,1e-6)))
        if h[0] and l>h[3]-.006:p[i]=ax+r/l*max(h[3]-.006,.01);nin+=1
    o.data.vertices.foreach_set('co',p.ravel());o.data.update()
log('points tucked into the trousers',nin)
S2=('Left','Right');core=['Hips','Spine','Chest','UpperChest','Neck']+[s+k for s in S2 for k in('Shoulder','UpperArm','LowerArm','UpperLeg','LowerLeg')]
def legs(p,cloth=1,a=.455,b=.335):
    side=ss(-.028,.028,p[:,0]);leg=ss(.735,.585,p[:,2]);low=cloth*ss(a,b,p[:,2]);return {'Hips':1-leg,'LeftUpperLeg':leg*side*(1-low),'RightUpperLeg':leg*(1-side)*(1-low),'LeftLowerLeg':leg*side*low,'RightLowerLeg':leg*(1-side)*low}
o=ob('Body');p=co(o);n,M=heat(o,core);w={k:M[:,i] for i,k in enumerate(n)}
tb=['Tail%d'%(i+1) for i in range(10)];tw,u=along(p,tl,tb,.35);dT=np.min([seg(p,tl[i],tl[i+1])[0] for i in range(10)],0);k=ss(.085,.13,p[:,1])*(dT<.06) # the tail belongs to the tail bones only
w={a:b*(1-k) for a,b in w.items()}
for a,b in tw.items():w[a]=b*k
lg=(p[:,2]<.50)*(p[:,1]<.09)*(np.abs(p[:,0])<.2) # shins and knees use the same rule as the trousers, so they never part
for a,b in legs(p,1,.425,.335).items():w[a]=np.where(lg>0,b,w.get(a,np.zeros(len(p))))
for a in list(w):
    if a not in('Hips','LeftUpperLeg','RightUpperLeg','LeftLowerLeg','RightLowerLeg'):w[a]=np.where(lg>0,0,w[a])
bad=np.sum(list(w.values()),0)<.02;w['Hips']=np.where(bad,1,w['Hips'])
# a band down the middle belongs to the spine, whatever the heat says
setw(o,w);bn,BM=getw(o);kd=KDTree(len(p));[kd.insert(q,i) for i,q in enumerate(p)];kd.balance()
def near(p,bones=None,k=6): # borrow the body's weights
    W_=np.zeros((len(p),len(bn)))
    for i,q in enumerate(p):
        for c,j,d in kd.find_n(q,k):W_[i]+=BM[j]/(d+.004)
    if bones:W_*=np.array([b in bones for b in bn])[None]
    W_/=W_.sum(1)[:,None]+1e-9;return {b:W_[:,j] for j,b in enumerate(bn)}
o=ob('Hands');p=co(o);W2={}
for s,sg in(('Left',1),('Right',-1)):
    hb=[s+'LowerArm',s+'Hand']+[s+f+k for f in FN for k in('Metacarpal','Proximal','Intermediate','Distal')]+[s+'Thumb'+k for k in('Metacarpal','Proximal','Distal')]
    n,M=heat(o,hb);on=p[:,0]*sg>0
    for i,k in enumerate(n):W2[k]=np.where(on,M[:,i],0)
setw(o,W2)
o=ob('Feet');p=co(o);w={}
for s,sg in(('Left',1),('Right',-1)):
    on=p[:,0]*sg>0;f=(p-np.array(J['AN'])*[sg,1,1])@(np.array(J['Fd'])*[sg,1,1]);toe=ss(.078,.108,f);up=ss(.075,.125,p[:,2]);w[s+'Toes']=on*toe;w[s+'Foot']=on*(1-toe)*(1-up);w[s+'LowerLeg']=on*(1-toe)*up
setw(o,w)
o=ob('Dhoti');setw(o,legs(co(o)))
def strips(o,parts,base):
    # each loose piece goes to the chain it lies closest to, or to the base rule
    bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();lab=[-1]*len(bm.verts);k=0
    for v in bm.verts:
        if lab[v.index]>=0:continue
        st=[v];lab[v.index]=k
        while st:
            for e in st.pop().link_edges:
                for q in e.verts:
                    if lab[q.index]<0:lab[q.index]=k;st.append(q)
        k+=1
    bm.free();lab=np.array(lab);p=co(o);w={a:b.copy() for a,b in base(p).items()}
    for i in range(k):
        on=lab==i;q=p[on];ext=q.max(0)-q.min(0);best=None
        for name,(z0,z1) in parts.items():
            pts=[np.array(a) for a in CH[name]];d=np.min([seg(q,pts[j],pts[j+1])[0] for j in range(len(pts)-1)],0).mean();best=min(best or(9,''),(d,name))
        if best[0]<.045 and ext[2]>.1:
            name=best[1];nb=[name+str(j+1) for j in range(len(CH[name])-1)];cw,u=along(q,CH[name],nb,.35);root=ss(0,.35,u);z0,z1=parts[name]
            for a in w:w[a][on]*=(1-root)
            for a,b in cw.items():w.setdefault(a,np.zeros(len(p)));w[a][on]=b*root
            log(o.name,'piece',i,'->',name,round(best[0],3))
    setw(o,w)
strips(ob('Scarf'),{'ScarfA':(0,0),'ScarfB':(0,0)},lambda p:{'UpperChest':1-ss(1.03,1.12,p[:,2])*.75,'Neck':ss(1.03,1.12,p[:,2])*.75})
strips(ob('Sash'),{'SashA':(0,0),'SashB':(0,0)},lambda p:{'Hips':np.full(len(p),.7),'Spine':np.full(len(p),.3)})
strips(ob('Pleats'),{'FrontCloth':(0,0),'BackCloth':(0,0)},lambda p:{'Hips':np.ones(len(p))})
o=ob('Conch');setw(o,{'Conch1':np.ones(len(o.data.vertices))})
o=ob('Cord');p=co(o);k=ss(.985,.925,p[:,2]);w=near(p,['UpperChest','Chest','Neck']);w={a:b*(1-k) for a,b in w.items()};w['Conch1']=k;setw(o,w)
o=ob('Leather');p=co(o);w={}
for s,sg in(('Left',1),('Right',-1)):
    on=p[:,0]*sg>0;f=(p-np.array(J['WR'])*[sg,1,1])@(np.array(J['aF'])*[sg,1,1]);h=.35*ss(-.03,.015,f);w[s+'LowerArm']=on*(1-h);w[s+'Hand']=on*h
setw(o,w)
o=ob('Wraps');p=co(o);w={}
for s,sg in(('Left',1),('Right',-1)):on=p[:,0]*sg>0;h=.3*ss(.115,.09,p[:,2]);w[s+'LowerLeg']=on*(1-h);w[s+'Foot']=on*h
setw(o,w)
for n in('Scalp','Face','Mouth'):o=ob(n);p=co(o);k=ss(1.075,1.15,p[:,2]) if n=='Scalp' else np.ones(len(p));setw(o,{'Head':k,'Neck':1-k})
o=ob('Ears');p=co(o);k=ss(.128,.150,np.abs(p[:,0]));setw(o,{'LeftEar':k*(p[:,0]>0),'RightEar':k*(p[:,0]<0),'Head':1-k})
o=ob('Eyes');p=co(o);setw(o,{'LeftEye':p[:,0]>0,'RightEye':p[:,0]<0})
LK=json.load(open(W+'/locks.json'))
def lockw(o,kind,rule):
    p=co(o);roots=np.array([p[a:a+3].mean(0) for a,r,t in kind]);w=rule(p,roots,kind);setw(o,w)
def hairw(p,roots,kind):
    w={k:np.zeros(len(p)) for k in('Head','LeftEar','RightEar','HairTop')}
    for (a,r,t),q in zip(kind,roots):
        i=slice(a,a+r*3+1)
        if t=='ear':w['LeftEar' if q[0]>0 else 'RightEar'][i]=1
        elif t=='crown':
            g=np.r_[np.repeat(np.arange(r)/r,3),1.]*.8*float(ss(1.30,1.36,q[2]));w['HairTop'][i]=g;w['Head'][i]=1-g
        elif t=='ruff' and np.linalg.norm(q*[np.sign(q[0]),1,1]-np.array(J['earC']))<.045:w['LeftEar' if q[0]>0 else 'RightEar'][i]=1
        else:w['Head'][i]=1
    return w
def tuftw(p,roots,kind):
    r=near(roots);w={k:np.zeros(len(p)) for k in r}
    for j,(a,n,t) in enumerate(kind):
        for k in r:w[k][a:a+n*3+1]=r[k][j]
    return w
lockw(ob('Hair'),LK['Hair']['kind'],hairw);lockw(ob('Tufts'),LK['Tufts']['kind'],tuftw)
for b in ar.bones:b.use_deform=B[b.name][4]
# ================= FACE SHAPES =================
mz=lambda x:HZ-.0835+7.2*np.clip(np.abs(x),0,.054)**2-420*np.clip(np.abs(x),0,.054)**4
gs=lambda d,r:np.exp(-(d/r)**2)
RIM={}
def rims(): # the true edge of each open eye, read from the face itself
    m=ob('Face').data;bm=bmesh.new();bm.from_mesh(m)
    for s in(1,-1):
        c=E*[s,1,1];q=np.array([list(v.co) for v in bm.verts if v.is_boundary and np.hypot(v.co.x-c[0],v.co.z-c[2])<.040]);u=(q[:,0]-c[0])*s;v=q[:,2]-c[2]-.16*u
        a,b=u.argmin(),u.argmax();mid=v[a]+(v[b]-v[a])*(u-u[a])/(u[b]-u[a]);e=np.arange(len(u));U=(v>mid+1e-6)|(e==a)|(e==b);L=(v<=mid+1e-6)|(e==a)|(e==b)
        RIM[s]=[(u[k][np.argsort(u[k])],v[k][np.argsort(u[k])]) for k in(U,L)];log('eye rim',s,'points',len(u),'wide %.1f mm'%((u.max()-u.min())*1000))
    bm.free()
def rimv(u,s):return np.interp(u,*RIM[s][0]),np.interp(u,*RIM[s][1])
def closed(u,s): # where the two lids meet: one smooth curve from corner to corner
    (a,v),_=RIM[s];ua,ub,va,vb=a[0],a[-1],v[0],v[-1];m=np.array([(ua+ub)/2]);up,lo=rimv(m,s);D_=lo[0]+.24*(up[0]-lo[0])-(va+vb)/2;x=np.clip((u-ua)/(ub-ua),0,1);return va+(vb-va)*x+D_*(1-np.abs(2*x-1)**2.4)
def jaww(p,low): # how much each point follows the jaw; low: 1 lower lip, -1 upper lip, 0 by position
    x=np.abs(p[:,0]);d=mz(x)-p[:,2];c=1-ss(.45,1.0,x/MW);w=ss(0,1,c*1.0+np.maximum(d,0)/.045);w=np.where((low==1)|((low==0)&(d>0)),w,0);return w*(1-ss(.055,.112,x))*ss(.02,-.05,p[:,1])
def shape(name,p,low):
    q=p.copy();x=p[:,0];ax=np.abs(x);sg=np.where(x>=0,1,-1);y=p[:,1];zl=p[:,2]-HZ
    def jaw(deg,k=1):
        w=jaww(p,low)*k;a=np.radians(deg)*w;py,pz=.005,HZ-.045;dy,dz=q[:,1]-py,q[:,2]-pz;q[:,1]=py+dy*np.cos(a)-dz*np.sin(a)*1.0;q[:,2]=pz+dz*np.cos(a)+dy*np.sin(a)
    corner=gs(np.hypot(ax-MW,p[:,2]-mz(MW)),.024)*(y<-.03);lips=gs(np.hypot(np.maximum(ax-MW*.5,0),p[:,2]-mz(x)),.016)*(y<-.06)
    brow=ss(.024,.042,zl-(E[2]-HZ)-(ax-E[0])*.1)*gs(np.maximum(np.abs(zl-.056)-.006,0),.022)*(1-ss(.095,.125,ax))*(y<-.02)
    inner=1-ss(.02,.062,ax)
    if name=='MouthOpen':jaw(15);q[:,2]+=.0014*lips*(low!=1)*(p[:,2]>=mz(x)-1e-4)
    elif name=='MouthO':jaw(9);k=gs(np.hypot(x*.8,p[:,2]-mz(0)+.004),.045)*(y<-.05);q[:,0]-=x*.42*k;q[:,1]-=.007*k
    elif name=='Smile':q[:,0]+=sg*.0062*corner;q[:,1]+=.005*corner;q[:,2]+=.0085*corner;ch=gs(np.hypot(ax-.068,zl+.040),.026)*(y<-.03);q[:,2]+=.0055*ch;q[:,1]-=.002*ch
    elif name=='Sad':q[:,2]-=.0085*corner;q[:,0]-=sg*.002*corner;q[:,2]+=brow*(.011*inner-.004*(1-inner))
    elif name=='BrowUp':q[:,2]+=.0105*brow
    elif name=='Angry':q[:,2]+=brow*(-.0095*inner+.004*(1-inner));q[:,0]-=sg*.0035*brow*inner;q[:,1]-=.002*brow*inner
    elif name in('BlinkLeft','BlinkRight','EyesWide'):
        for s in((1,) if name=='BlinkLeft' else (-1,) if name=='BlinkRight' else (1,-1)):
            c=E*[s,1,1];u=(p[:,0]-c[0])*s;v=p[:,2]-c[2]-.16*u;up,lo=rimv(u,s);r=np.linalg.norm(p-c,axis=1);on=(np.abs(u)<.045)&(y<E[1]+.012)&(np.abs(v)<.06)&(r<.075);hi=v>=(up+lo)/2;meet=closed(u,s)
            if name=='EyesWide':k=np.where(hi,1-ss(0,.024,v-up),0)*on;q[:,2]+=.0052*k*np.clip(1-(u/.035)**2,0,1);continue
            k=np.where(hi,1-ss(.001,.026,v-up),1-ss(.001,.016,lo-v))*on;dv=np.where(hi,meet-.0011-up,meet+.0003-lo)*k;nv=v+dv
            inside=r<ER+.0030;keep=np.where(inside,ER+.0024,np.maximum(r,ER+np.where(hi,.0062,.0050)));rr=r*(1-k)+keep*k;dz=nv+.16*u;dy=np.sqrt(np.maximum(rr**2-u**2-dz**2,1e-6));mv=(k>1e-3);q[mv,2]=c[2]+dz[mv];q[mv,1]=c[1]-dy[mv]
    return q
rims()
KEYS=['BlinkLeft','BlinkRight','EyesWide','MouthOpen','MouthO','Smile','Sad','BrowUp','Angry']
def addkeys(o,low,groups=None):
    p=co(o);o.shape_key_add(name='Basis')
    for k in KEYS:
        if groups is None:q=shape(k,p,low)
        else: # a fur lock moves in one piece, with its root
            q=p.copy();roots=np.array([p[a:a+3].mean(0) for a,b in groups]);mv=shape(k,roots,np.zeros(len(roots)))-roots
            for (a,b),d in zip(groups,mv):q[a:b]+=d
        assert np.isfinite(q).all(),(o.name,k)
        sk=o.shape_key_add(name=k,from_mix=False);sk.data.foreach_set('co',q.ravel());sk.slider_min=0;sk.slider_max=1
# split the hair: brows and cheek fur move with the face, the rest is fixed to the head
hair=ob('Hair');fk=[(a,r,t) for a,r,t in LK['Hair']['kind']];face=[(a,a+r*3+1) for a,r,t in fk if t in('brow','ruff')]
bm=bmesh.new();bm.from_mesh(hair.data);h2=hair.copy();h2.data=hair.data.copy();h2.name='L_FaceFur';D.collections['Low'].objects.link(h2)
isf=np.zeros(len(hair.data.vertices),bool)
for a,b in face:isf[a:b]=True
bm.free()
for o,keepf in((hair,False),(h2,True)):
    b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();bmesh.ops.delete(b,geom=[v for v in b.verts if isf[v.index]!=keepf],context='VERTS');b.to_mesh(o.data);b.free()
g=[];k=0
for a,b in face:g.append((k,k+b-a));k+=b-a
o=ob('Face');lp=np.empty(len(o.data.vertices),int);o.data.attributes['lip'].data.foreach_get('value',lp);addkeys(o,np.where(lp==2,1,np.where(lp==1,-1,0)))
o=ob('Mouth');vs=np.zeros(len(o.data.vertices),int)
for pl in o.data.polygons:
    for i in pl.vertices:vs[i]=o.data.attributes['swatch'].data[pl.index].value
addkeys(o,np.where((vs==2)|(vs==4),1,-1));addkeys(ob('Scalp'),np.zeros(len(ob('Scalp').data.vertices)));addkeys(h2,None,g);addkeys(ob('Eyes'),np.full(len(ob('Eyes').data.vertices),-1))
for k in KEYS: # the eyeballs never change shape
    a=ob('Eyes').data.shape_keys.key_blocks;a[k].data.foreach_set('co',co(ob('Eyes')).ravel())
# ================= PUT TOGETHER =================
def merge(names,new):
    os_=[ob(n) for n in names];sel(os_);bpy.ops.object.join();o=C.view_layer.objects.active;o.name=o.data.name=new
    for a in list(o.data.attributes):
        if a.name in('swatch','lip','mouth'):o.data.attributes.remove(a)
    o.parent=arm;m=o.modifiers.new('Skeleton','ARMATURE');m.object=arm;return o
f=merge(['Face','Scalp','Mouth','Eyes','FaceFur'],'Dhira_Face');b=merge(['Body','Hands','Feet','Dhoti','Scarf','Sash','Pleats','Cord','Conch','Leather','Wraps','Ears','Hair','Tufts'],'Dhira_Body')
st=ob('Staff');st.name=st.data.name='Dhira_Staff';p=co(st);p-=[.60,-.05,.775];st.data.vertices.foreach_set('co',p.ravel());st.data.update() # middle of the red grip sits at the staff's own zero point
st.parent=arm;st.parent_type='BONE';st.parent_bone='RightHandProp'
pb=ar.bones['RightHandProp'];rest=pb.matrix_local.copy();tip=Matrix.Translation((0,pb.length,0));R=Matrix.Rotation(-np.pi/2,4,'X') # staff's long side lies along the grip line
st.matrix_parent_inverse=(tip).inverted();st.matrix_basis=R
for o in(f,b,st):log(o.name,'tris',sum(len(q.vertices)-2 for q in o.data.polygons),'points',len(o.data.vertices),'shapes',len(o.data.shape_keys.key_blocks)-1 if o.data.shape_keys else 0)
for o in(f,b):
    g={q.name for q in o.vertex_groups};n=np.zeros(len(o.data.vertices));c=np.zeros(len(n),int)
    for v in o.data.vertices:n[v.index]=sum(x.weight for x in v.groups);c[v.index]=len(v.groups)
    log(o.name,'unweighted',int((n<.99).sum()),'most bones on one point',c.max(),'groups without a bone',[x for x in g if x not in ar.bones])
for o in(f,b,st):n=(len(o.data.polygons),len(o.data.vertices));bad=o.data.validate(verbose=False);o.data.update();log(o.name,'repaired' if bad else 'mesh is sound','faces',n[0],'->',len(o.data.polygons),'points',n[1],'->',len(o.data.vertices))
C.view_layer.update();bpy.ops.wm.save_as_mainfile(filepath=W+'/3_rigged.blend');log('saved')
