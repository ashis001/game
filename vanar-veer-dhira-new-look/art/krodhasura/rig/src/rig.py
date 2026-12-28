# Stage 3: skeleton built on the sculpted pose, skin weights, copies for the other side, face shapes, weapons.
# Left = the burning arm. Right = the raised arm with the mace. Third = the lower right arm with the sword.
import sys,os,json;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from skeleton import *;import face
W=sys.argv[sys.argv.index('--')+1];J=face.J;A=J['arms'];ar=np.array;nz=lambda v:ar(v,float)/np.linalg.norm(v)
Vz=lambda R_,v:R_@Vector(v)
# ---------------------------------------------------------------- legs: the sculpt's own map from a straight leg to each leg
def leg(L,p):
    p=np.atleast_2d(ar(p,float));x,y,z=p[:,0],p[:,1]*1.17,p[:,2];X=x*1.2*L['s'];t=np.clip((z-.25)/.81,0,1.15);a=L['yw']*(1-.35*t);c,n=np.cos(a),np.sin(a);return np.c_[X*c-y*n+L['a'][0]+(L['k'][0]-L['a'][0])*t,X*n+y*c+L['a'][1]+(L['k'][1]-L['a'][1])*t,z]
def unleg(L,p):z=p[:,2];t=np.clip((z-.25)/.81,0,1.15);a=L['yw']*(1-.35*t);c,n=np.cos(a),np.sin(a);u=p[:,0]-L['a'][0]-(L['k'][0]-L['a'][0])*t;v=p[:,1]-L['a'][1]-(L['k'][1]-L['a'][1])*t;return np.c_[(u*c+v*n)/1.2/L['s'],(-u*n+v*c)/1.17,z]
LG=J['LEG'];lp=dict(KN=(0,0,1.08),AN=(0,.035,.19),ball=(0,-.225,.05),toe=(.012,-.44,.045));LJ={s:{k:leg(L,v)[0] for k,v in lp.items()} for s,L in zip(('Left','Right'),LG)}
G=(.86*.86,.2,.14) # how the sculpt lifted the right shoulder guard: size, turn, tilt
def guardR(p):g=.9;PC=ar(J['PC']);q=(p-PC)*g;k,s_,c,n=np.cos(.2),np.sin(.2),np.cos(.14),np.sin(.14);X=q[:,0]*k-q[:,1]*s_;Y=q[:,0]*s_+q[:,1]*k;return np.c_[-(PC[0]-.13+X*c-q[:,2]*n),PC[1]+.02+Y,PC[2]+.03+X*n+q[:,2]*c]
# ---------------------------------------------------------------- joints and bones
l=A['Left'];JJ=dict(spine=[(0,.04,1.98),(0,.04,2.20),(0,.045,2.52),(0,.06,2.86),(0,.085,3.24),(0,.04,3.56),(0,0,4.20)],CL=(.13,.07,3.24),SH=l['SH'],EL=l['EL'],WR=l['WR'],aF=l['aF'],aS=l['aS'],pN=l['pN'],fingers=l['fingers'],thumb=l['thumb'],
    HP=(.27,.03,1.92),KN=tuple(LJ['Left']['KN']),AN=tuple(LJ['Left']['AN']),ball=tuple(LJ['Left']['ball']),toeEnd=tuple(LJ['Left']['toe']),EYE=J['EYE'],ER=face.ER,ear=((.205,-.055,3.77),(.33,.005,3.95)))
SOL=dict(LeftUpperLeg=.205,RightUpperLeg=.205,LeftLowerLeg=.17,RightLowerLeg=.17,Chest=.27,Spine=.27,Hips=.30)
r=Rig('Krodhasura',JJ,hold='boss',solids=SOL,angry=.25,smile=0,stance=.84,tempo=1.45,arm_out=0,sizes={k:a['size'] for k,a in A.items()},yaw={'Left':LG[0]['yw'],'Right':LG[1]['yw']},arms={k:{q:a[q] for q in('SH','EL','WR','aF','aS','pN','angles')} for k,a in A.items()})
def turned(z,a,b,z0): # carry the bend side of a finger from one bone to the next
    q=Vector(nz(a)).rotation_difference(Vector(nz(b)));return q@Vector(z)
for side in('Left','Right','Third'):
    a=A[side];SH,EL,WR=(ar(a[k],float) for k in('SH','EL','WR'));aF,aS,pN=(ar(a[k],float) for k in('aF','aS','pN'));sz=a['size'];d1,d2=nz(EL-SH),nz(WR-EL);x=nz(np.cross(d1,d2));cl={'Left':(.13,.07,3.24),'Right':(-.13,.07,3.24),'Third':(-.10,.09,3.02)}[side]
    r.bone(side+'Shoulder','UpperChest',cl,SH);r.bone(side+'UpperArm',side+'Shoulder',SH,EL,np.cross(x,d1));r.bone(side+'LowerArm',side+'UpperArm',EL,WR,np.cross(x,d2));r.bone(side+'Hand',side+'LowerArm',WR,WR+aF*sz*.95,pN)
    for f,q in zip(FN,a['fingers']):
        q=[ar(p) for p in q];par=side+f+'Metacarpal';r.bone(par,side+'Hand',q[0],q[1],pN);z=Vector(pN);prev=q[1]-q[0]
        for k,(p0,p1) in enumerate(zip(q[1:-1],q[2:])):n=side+f+['Proximal','Intermediate','Distal'][k];z=turned(z,prev,p1-p0,None);r.bone(n,par,p0,p1,z);prev=p1-p0;par=n
    T=[ar(p) for p in a['thumb']];z=Vector(nz(pN*.45-aS*.9));par=side+'Hand'
    for k,n in enumerate(('ThumbMetacarpal','ThumbProximal','ThumbDistal')):
        if k:z=turned(z,T[k]-T[k-1],T[k+1]-T[k],None)
        r.bone(side+n,par,T[k],T[k+1],z);par=side+n
    c,al={'Right':(J['mace']['centre'],J['mace']['along']),'Third':(J['sword']['centre'],J['sword']['along'])}.get(side,(WR+aF*sz*1.35+pN*sz*.8,aS));al=ar(al,float);r.bone(side+'HandProp',side+'Hand',c,ar(c)+al*.25,pN-al*(pN@al),False)
for side,L in zip(('Left','Right'),LG):
    s=L['s'];q=LJ[side];hp=(.27*s,.03,1.92);zb=(-np.sin(L['yw']*.72),np.cos(L['yw']*.72),0)
    r.bone(side+'UpperLeg','Hips',hp,q['KN'],zb);r.bone(side+'LowerLeg',side+'UpperLeg',q['KN'],q['AN'],zb);r.bone(side+'Foot',side+'LowerLeg',q['AN'],q['ball'],UP);r.bone(side+'Toes',side+'Foot',q['ball'],q['toe'],UP);r.bone(side+'Knee',side+'UpperLeg',q['KN'],q['KN']+ar([-zb[0],-zb[1],0])*.2,UP)
    g=ar([J['PC']]);g=g if s>0 else guardR(g);e=g+ar([[.22*s,-.2,.1]]);r.bone(side+'Guard',side+'Shoulder',g[0],e[0],UP)
hA=lambda z,o:np.interp((2.14-z)/.75,[-.1,1.3],[.4845,.7015])+o;hB=lambda z,o:np.interp((2.14-z)/.75,[-.1,1.3],[.3985,.4895])+o;hip=lambda th,z,o=.05:(hA(z,o)*np.sin(th),.025-hB(z,o)*np.cos(th),z)
CL_=dict(wind=.5,rad=.035)
r.chain('SkirtF','Hips',[(0,-.47,2.03),(0,-.505,1.84),(0,-.50,1.64),(0,-.48,1.29)],FWD,stiff=70,grav=9,drag=5,box=dict(bone='Hips',x=[-.02,-.06,.02,.06],y=[None,0,-.44,-.02]),**CL_)
r.chain('SkirtB','Hips',[(0,.47,2.08),(0,.555,1.64)],BACK,stiff=70,grav=9,drag=5,box=dict(bone='Hips',x=[-.02,-.05,.02,.05],y=[.44,.03,None,0]),**CL_)
for s,n in((1,'L'),(-1,'R')):
    r.chain('SkirtA'+n,'Hips',[hip(.6*s,z,.09) for z in(2.08,1.73,1.35)],FWD,stiff=70,grav=9,drag=5,**CL_)
    r.chain('SkirtS'+n,'Hips',[hip(1.58*s,z,.08) for z in(2.12,1.90,1.71,1.43)],(s,0,0),stiff=75,grav=9,drag=5,**CL_)
    r.chain('SkirtC'+n,'Hips',[hip(2.45*s,z,.04) for z in(2.10,1.70,1.28)],BACK,stiff=55,grav=9,drag=4.5,**CL_)
    r.chain('BackCloth'+n,'Hips',[(.19*s,.455,2.05),(.21*s,.485,1.66),(.225*s,.505,1.27),(.23*s,.53,.93)],BACK,stiff=42,grav=9,drag=4,wind=.7,rad=.03,box=dict(bone='Hips',x=[.19*s-.03,-.1,.19*s+.03,.1],y=[.42,.02,None,0]))
    r.chain('HairF'+n,'Head',[(.222*s,-.10,3.72),(.238*s,-.265,3.42),(.222*s,-.37,3.20),(.215*s,-.395,3.00)],FWD,stiff=60,grav=9,drag=4,wind=.6,rad=.02,box=dict(bone='UpperChest',x=[.222*s-.05,-.06,.222*s+.05,.06],y=[None,0,-.09,-.24]))
r.chain('FrontCloth','Hips',[(0,-.41,2.03),(0,-.425,1.73),(0,-.44,1.43),(0,-.45,1.13),(0,-.455,.82)],FWD,stiff=42,grav=9,drag=4,wind=.6,rad=.03,box=dict(bone='Hips',x=[-.02,-.13,.02,.13],y=[None,0,-.38,.0]))
r.chain('GreyCloth','Hips',[(.12,.30,1.95),(.12,.30,1.50),(.12,.30,1.06),(.12,.30,.62)],BACK,stiff=38,grav=9,drag=4,wind=.7,rad=.03,box=dict(bone='Hips',x=[.09,-.1,.15,.1],y=[.26,.0,.34,.25]))
COL=[]
for i,a in enumerate((-1.35,-.7,0,.7,1.35)):
    n='HairB%d'%(i+1);d=lambda q,k0=.03:(np.sin(a)*q,-.03+np.cos(a)*q*1.12+k0*0,);p=lambda rr,z:(np.sin(a)*rr,-.02+np.cos(a)*rr*1.12,z);r.chain(n,'Head',[p(.235,3.80),p(.285,3.50),p(.33,3.27),p(.355,3.04)],(np.sin(a),np.cos(a),0),stiff=60,grav=9,drag=4,wind=.7,rad=.02,box=dict(bone='UpperChest',y=[(-.03+np.cos(a)*.24),np.cos(a)*.14+.03,None,0],x=[np.sin(a)*.235-.09,-.05,np.sin(a)*.235+.09,.05]));COL.append(n)
COL+=['HairFL','HairFR'];r.chain('Necklace','UpperChest',[(0,-.30,3.22),(0,-.40,3.05),(0,-.445,2.81)],FWD,stiff=110,grav=9,drag=6,wind=.2,rad=0,box=dict(bone='UpperChest',x=[-.02,-.03,.02,.03],y=[None,0,-.28,-.15]))
r.create();O=lambda n:D.objects['L_'+n];one=lambda o:np.ones(len(o.data.vertices))
# ---------------------------------------------------------------- copies for the other side (they share their place on the sheet)
def twin(n,fn,new,swap=True):
    o=O(n);q=o.copy();q.data=o.data.copy();link(q);q.name=q.data.name='L_'+new;put(q,fn(co(o)));q.data.flip_normals()
    if swap:
        for g in q.vertex_groups:
            if g.name.startswith('Left'):g.name='Right'+g.name[4:]
            elif g.name.startswith('Skirt') and 'L' in g.name:g.name=g.name.replace('L','R')
    return q
toR=lambda p:leg(LG[1],unleg(LG[0],p));mir=lambda p:p*ar([-1,1,1.])
# ---------------------------------------------------------------- weights
def groups(o): # loose pieces of a part, as (first, last+1)
    f=list(o['first'])+[len(o.data.vertices)];return list(zip(f[:-1],f[1:]))
def rigidby(o,fn):
    """each loose piece follows one bone: fn(middle of the piece) -> bone"""
    lab,cnt=pieces(o);p=co(o);w={}
    for i in range(len(cnt)):on=lab==i;b=fn(p[on].mean(0));w.setdefault(b,np.zeros(len(p)))[on]=1
    setw(o,w)
def piecenear(o,body,**k):
    """each loose piece keeps its form: weights of the skin under its middle"""
    lab,cnt=pieces(o);p=co(o);m=ar([p[lab==i].mean(0) for i in range(len(cnt))]);w=r.near(o,body,apply=False,pts=m,**k);setw(o,{b:v[lab] for b,v in w.items()})
body=O('Body');CORE3=[b for b in r.CORE if 'Leg' not in b]+['ThirdShoulder','ThirdUpperArm','ThirdLowerArm'];w=r.heat(body,CORE3);p=co(body)
arm_near=lambda n:np.minimum(seg(p,A[n]['SH'],A[n]['EL'])[0],seg(p,A[n]['EL'],A[n]['WR'])[0])
dR,dT,dL=arm_near('Right'),arm_near('Third'),arm_near('Left') # the two right arms start close together: each keeps to its own skin
for n,me,ot in(('Right',dR,dT),('Third',dT,dR)):
    tr=seg(p,A[n]['SH'],A[n]['EL'])[1];on=ss(-.05,.05,ot-me)
    for b in(n+'UpperArm',n+'LowerArm'):
        if b in w:w[b]=w[b]*on
lowz=ss(2.62,2.35,p[:,2])*(np.abs(p[:,0])<.56);w['Hips']=np.maximum(w.get('Hips',0*lowz),0)
t=np.sum(list(w.values()),0);w['UpperChest']=w['UpperChest']+(t<.02);setw(body,w)
def limbw(o,side,ax=None):
    q=co(o);E_,W_=ar(A[side]['EL']),ar(A[side]['WR']);return (q-W_)@nz(W_-E_)
def openhand(side):
    """weights are found with the fingers open, then the hand closes into the sculpted grip"""
    o=O('Hand'+side);a=A[side];q=a['open'];WR=ar(a['WR']);d=nz(WR-ar(a['EL']));B={'LowerArm':(None,WR-d*.32,WR),'Hand':('LowerArm',WR,WR+ar(a['aF'])*a['size']*.95)};pN=ar(a['pN'])
    C2={}
    for f,oq,gq in zip(FN,q['fingers'],a['fingers']):
        par='Hand'
        for k,n in enumerate(('Metacarpal','Proximal','Intermediate','Distal')):B[f+n]=(par,ar(oq[k]),ar(oq[k+1]));C2[f+n]=(par,ar(gq[k]),ar(gq[k+1]));par=f+n
    par='Hand'
    for k,n in enumerate(('ThumbMetacarpal','ThumbProximal','ThumbDistal')):B[n]=(par,ar(q['thumb'][k]),ar(q['thumb'][k+1]));C2[n]=(par,ar(a['thumb'][k]),ar(a['thumb'][k+1]));par=n
    at=D.armatures.new('tmp');tm=link(D.objects.new('tmp',at));act(tm);bpy.ops.object.mode_set(mode='EDIT')
    for n,(pr,h,t_) in B.items():
        e=at.edit_bones.new(n);e.head=h;e.tail=t_
        if pr:e.parent=at.edit_bones[pr]
    bpy.ops.object.mode_set(mode='OBJECT');o.vertex_groups.clear();act(o,[tm]);C.view_layer.objects.active=tm;bpy.ops.object.parent_set(type='ARMATURE_AUTO');n_,M=getw(o)
    for m in list(o.modifiers):o.modifiers.remove(m)
    o.parent=None;p=co(o);t_=M.sum(1);miss=t_<.02;M[miss]=0
    if miss.any():M[miss,n_.index('Hand')]=1
    M/=M.sum(1)[:,None];R_={'LowerArm':(Matrix.Identity(3),None),'Hand':(Matrix.Identity(3),None)};q2=np.zeros_like(p)
    for n in n_:
        if n in C2:
            par,h1,t1=C2[n];_,h0,t0=B[n];Rp=R_[par][0] if par in R_ else Matrix.Identity(3);dd=(Rp@Vector(nz(t0-h0))).rotation_difference(Vector(nz(t1-h1))).to_matrix();Rn=dd@Rp;R_[n]=(Rn,h1)
    for j,n in enumerate(n_):
        if n in C2:Rn,h1=R_[n];h0=B[n][1];x=(p-h0)@ar(Rn).T+h1
        else:x=p
        q2+=M[:,j:j+1]*x
    H=tree(D.objects['H_x']) if 'H_x' in D.objects else None
    put(o,q2);setw(o,{side+n:M[:,j] for j,n in enumerate(n_)});D.objects.remove(tm);log('hand',side,'points without weight',int(miss.sum()))
for s_ in('Left','Right','Third'):openhand(s_)
hw={s_:O('Hand'+s_) for s_ in('Left','Right','Third')}
# claws: one per finger, on the last bone
tips=[(n,f) for n in('Right','Third','Left') for f in FN+['Thumb']];lab,cnt=pieces(O('Claws'));w={}
for i,(s_,f) in enumerate(tips):w[s_+f+'Distal']=(lab==i)*1.
setw(O('Claws'),w)
def side3(m): # which arm a thing belongs to
    return min(('Left','Right','Third'),key=lambda n:min(seg(m[None],A[n]['SH'],A[n]['EL'])[0][0],seg(m[None],A[n]['EL'],A[n]['WR'])[0][0]))
rigidby(O('Wraps'),lambda m:side3(m)+'LowerArm');rigidby(O('Bracers'),lambda m:'LeftHand' if m[0]>0 and m[2]<2.06 else side3(m)+'LowerArm');rigidby(O('Arm_spikes'),lambda m:side3(m)+'LowerArm');rigidby(O('Lames'),lambda m:side3(m)+'UpperArm');rigidby(O('Armbands'),lambda m:side3(m)+'UpperArm')
rigidby(O('Discs'),lambda m:'UpperChest');piecenear(O('Spine'),body,bones=['Spine','Chest','UpperChest','Neck']);r.near(O('Straps'),body,bones=['Hips','Spine','Chest','UpperChest','Neck','LeftShoulder','RightShoulder'])
for n in('Guard','Mane','Fangs'):r.rigid(O(n),'LeftGuard');twin(n,guardR,n+'R')
for n in('Belt','Belt_studs','Buckle','Buckle_horns'):r.rigid(O(n),'Hips')
o=O('Belt_fur');p=co(o);k=ss(2.30,2.50,p[:,2])*.5;setw(o,{'Hips':1-k,'Spine':k})
for i,b in enumerate(('SkirtF1','SkirtF2','SkirtF3','SkirtB1')):r.rigid(O('Tasset%d'%i),b)
for i in range(3):r.rigid(O('Plate%d'%i),'SkirtSL%d'%(i+1));twin('Plate%d'%i,mir,'Plate%dR'%i)
o=O('Plate3');p=co(o);k=ss(1.85,1.60,p[:,2]);setw(o,{'SkirtAL1':1-k,'SkirtAL2':k});twin('Plate3',mir,'Plate3R')
o=O('Cloth');p=co(o);sh=json.loads(o['sheets']);ends=[a for a,_,_ in sh]+[len(p)];w={}
def capeon(sel,cols,soft=.35):
    q=p[sel];Wc={};Dd=[]
    for n in cols:pts=r.CH[n];d=np.min([seg(q,pts[j],pts[j+1])[0] for j in range(len(pts)-1)],0);Dd.append(1/(d+.02)**3);cw,u=along(q,pts,[n+str(j+1) for j in range(len(pts)-1)],soft);Wc[n]=(cw,ss(0,.35,u))
    Dd=ar(Dd);Dd/=Dd.sum(0);w.setdefault('Hips',np.zeros(len(p)));w['Hips'][sel]+=1-sum(Dd[i]*Wc[n][1] for i,n in enumerate(cols))
    for i,n in enumerate(cols):
        for a,v in Wc[n][0].items():w.setdefault(a,np.zeros(len(p)))[sel]+=v*Dd[i]*Wc[n][1]
for i,cols in enumerate((['FrontCloth'],['BackClothL','BackClothR'],['SkirtAL','SkirtSL','SkirtCL'],['SkirtAR','SkirtSR','SkirtCR'],['GreyCloth'])):capeon(slice(ends[i],ends[i+1]),cols)
setw(o,w);o=O('Chains');lab,cnt=pieces(o);p=co(o);m=ar([p[lab==i].mean(0) for i in range(len(cnt))]);pp=p;p=m;w={}
for s,n in((1,'L'),(-1,'R')):capeon(np.nonzero(m[:,0]*s>0)[0],['SkirtA'+n,'SkirtS'+n,'SkirtC'+n])
setw(o,{b:v[lab] for b,v in w.items()})
# legs
o=O('Trousers');r.legs(o,knee=(1.30,.98),top=(2.16,1.72),mid=.10)
o=O('Boot');r.rigid(o,'LeftLowerLeg');o=O('Leg_spikes');rigidby(o,lambda m:'LeftKnee' if m[2]>1.02 else 'LeftLowerLeg');o=O('Greaves');rigidby(o,lambda m:'LeftKnee' if m[2]>.95 else 'LeftFoot' if m[2]<.26 else 'LeftLowerLeg')
o=O('Foot');p=unleg(LG[0],co(o));toe=ss(-.175,-.245,p[:,1])*(p[:,2]<.2);up=ss(.14,.27,p[:,2]);setw(o,{'LeftToes':toe,'LeftFoot':(1-toe)*(1-up),'LeftLowerLeg':(1-toe)*up});r.rigid(O('Toe_claw'),'LeftToes')
for n in('Boot','Leg_spikes','Greaves','Foot','Toe_claw'):twin(n,toR,n+'R')
# head
def headw(o):
    p=co(o);k=np.maximum(ss(3.44,3.62,p[:,2]),ss(-.17,-.25,p[:,1])*(p[:,2]>3.45));nb=r.near(o,body,apply=False);w={b:v*(1-k)*ss(3.60,3.45,p[:,2]) for b,v in nb.items()};w['Head']=w.get('Head',0)+k;w['Neck']=w.get('Neck',0)+(1-k)*(1-ss(3.60,3.45,p[:,2]));setw(o,w)
headw(O('Face'));headw(O('Scalp'))
for n in('Mouth','Teeth','Crown','Horn','TopHair','Beard'):r.rigid(O(n),'Head')
twin('Horn',mir,'HornR');o=O('Ear');p=co(o);k=ss(.0,.09,(p-ar([.205,-.055,3.77]))@nz([.6,.25,.75]));setw(o,{'LeftEar':k,'Head':1-k});twin('Ear',mir,'EarR')
o=O('Eyes');p=co(o);setw(o,{'LeftEye':(p[:,0]>0)*1.,'RightEye':(p[:,0]<=0)*1.})
o=O('Dreads');p=co(o);w={}
def hairw(o,sel_groups=None):
    """a lock follows the two strands of bones nearest to it over its whole length, so it does not tear"""
    p=co(o);w={'Head':np.zeros(len(p))}
    for a,b in groups(o):
        q=p[a:b];top=q[:4].mean(0);cost=[np.min([seg(q,r.CH[n][j],r.CH[n][j+1])[0] for j in range(3)],0).mean() for n in COL];ix=np.argsort(cost)[:2];g=1/(ar(cost)[ix]+.01)**3;g/=g.sum()
        if o is O('Rings'):g=ar([1.,0])
        for i,gg in zip(ix,g):
            n=COL[i];q_=q if o is not O('Rings') else np.repeat(q.mean(0)[None],len(q),0);cw,u=along(q_,r.CH[n],[n+str(j+1) for j in range(3)],.3);k=ss(.0,.45,u);w['Head'][a:b]+=gg*(1-k)
            for bn,v in cw.items():w.setdefault(bn,np.zeros(len(p)))[a:b]+=gg*v*k
    return w
setw(o,hairw(o));o=O('Rings');w=hairw(o);g=groups(o)
for i,b in((0,'RightEar'),(1,'LeftEar')):
    for v in w.values():v[g[i][0]:g[i][1]]=0
    w.setdefault(b,np.zeros(len(o.data.vertices)))[g[i][0]:g[i][1]]=1
setw(o,w)
def neckl(o,bypiece):
    lab,cnt=pieces(o);p=co(o);m=ar([p[lab==i].mean(0) for i in range(len(cnt))])[lab] if bypiece else p
    if bypiece:top=ar([p[lab==i][p[lab==i][:,2].argmax()] for i in range(len(cnt))])[lab];m=top
    w=r.near(o,body,bones=['Chest','UpperChest','Neck'],apply=False,pts=m);k=.85*ss(.30,.02,np.abs(m[:,0]))*ss(3.34,3.10,m[:,2])*(m[:,1]<-.1);w={b:v*(1-k) for b,v in w.items()};j=ss(3.12,3.0,m[:,2]);w['Necklace1']=k*(1-j);w['Necklace2']=k*j;setw(o,w)
neckl(O('Cords'),False);neckl(O('Necklace'),True);neckl(O('Caps'),True)
# ---------------------------------------------------------------- face shapes
o=O('Face');lp_=np.zeros(len(o.data.vertices),int);o.data.attributes['lip'].data.foreach_get('value',lp_);face.addkeys(o,np.where(lp_==2,1,np.where(lp_==1,-1,0)))
o=O('Mouth');vs=np.zeros(len(o.data.vertices),int)
for pl in o.data.polygons:
    for i in pl.vertices:vs[i]=o.data.attributes['swatch'].data[pl.index].value
face.addkeys(o,np.where(vs==1,-1,1));face.addkeys(O('Scalp'),0);face.addkeys(O('Eyes'),still=True);o=O('Teeth');face.addteeth(o,ar(list(o['lower'])));o=O('Beard');face.addkeys(o,groups=[(a,a+n*3+1) for a,n,t in json.loads(o['locks'])['kind']])
# ---------------------------------------------------------------- weapons, joining
def weapon(names,part,bone,middle):
    o=join([O(n) for n in names],'L_w'+part);world=co(o).copy();r.prop(o,part,bone,middle,(0,0,1));Bm=r.ar.bones[bone].matrix_local.to_3x3()@Matrix.Rotation(-np.pi/2,3,'X');put(o,(world-ar(middle))@ar(Bm))
weapon(['Mace','Mace_rings'],'Mace','RightHandProp',J['mace']['centre']);weapon(['Sword','Sword_rings'],'Sword','ThirdHandProp',J['sword']['centre'])
fp=[O(n) for n in('Face','Scalp','Mouth','Teeth','Eyes','Beard')];rest=[o for o in D.objects if o.name.startswith('L_') and o not in fp]
for o in D.objects:
    if o.name.startswith('L_'):
        for k in('lower','first','sheets','keep_uv'):
            if k in o:del o[k]
r.merge(fp,'Face');r.merge([O('Body')]+[o for o in rest if o.name!='L_Body'],'Body');r.finish(W+'/3_rigged.blend')
