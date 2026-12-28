# rig.py <in.glb> <out.glb> [test]: gives Toby a skeleton (Unity/Godot humanoid names), skin weights and movements. glTF space: Y up, front +Z, his left +X. numpy only.
import json,struct,sys,numpy as np
SRC,OUT=sys.argv[1:3];TEST='test' in sys.argv
A=np.array;nrm=lambda v:A(v,float)/np.linalg.norm(v)
def ss(a,b,x):
    t=np.clip((np.asarray(x,float)-a)/(b-a),0,1);return t*t*(3-2*t)
d=open(SRC,'rb').read();n=struct.unpack('<I',d[12:16])[0];J=json.loads(d[20:20+n]);BIN=bytearray(d[28+n:])
def acc(i):
    a=J['accessors'][i];b=J['bufferViews'][a['bufferView']];c={'SCALAR':1,'VEC3':3,'VEC4':4}[a['type']]
    return np.frombuffer(bytes(BIN),{5126:'<f4',5125:'<u4',5121:'u1',5123:'<u2'}[a['componentType']],a['count']*c,b.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
# ---------- joints
AS=A([.122,1.058,-.022]);AD=nrm([.72,-.69,0]);PN=A([AD[1],-AD[0],0]);TH=A([0,0,1.]);SC=.0385;HO=AS+AD*.381
on=lambda t:AS+AD*t
hp=lambda h:HO+SC*(h[0]*AD+h[1]*TH+h[2]*PN)
B={}  # name:(parent,head,tail)
def bone(n,p,h,t):B[n]=(p,A(h,float),A(t,float))
bone('Root',None,[0,0,0],[0,.2,0]);bone('Hips','Root',[0,.615,-.004],[0,.71,-.006])
for n,p,y,y2,z,z2 in[('Spine','Hips',.71,.81,-.006,-.012),('Chest','Spine',.81,.93,-.012,-.018),('UpperChest','Chest',.93,1.095,-.018,-.008),('Neck','UpperChest',1.095,1.245,-.008,-.004),('Head','Neck',1.245,1.66,-.004,-.004)]:bone(n,p,[0,y,z],[0,y2,z2])
CURL=[.05,.09,.07];SP=.27;LEN=.76
def side(s,S):
    m=lambda v:A([s*v[0],v[1],v[2]]);b=lambda n,p,h,t:bone(S+n,p,m(h),m(t))
    b('Eye','Head',[.053,1.405,.108],[.053,1.405,.158])
    b('Shoulder','UpperChest',[.035,1.045,-.018],on(.012));b('UpperArm',S+'Shoulder',on(.012),on(.190));b('LowerArm',S+'UpperArm',on(.190),on(.362));b('Hand',S+'LowerArm',on(.362),hp([1.75,0,0]))
    for i,(nm,(a,y,l)) in enumerate(zip(['Index','Middle','Ring','Little'],[(1.75,.74,1.),(1.86,.25,1.1),(1.78,-.25,1.02),(1.58,-.72,.83)])):
        p=A([a,y,0.]);an=0;sp=SP*(1.5-i);par=S+'Hand'
        for j,(k,q) in enumerate(zip([1.02,.74,.56],['Proximal','Intermediate','Distal'])):
            an+=CURL[j];e=p+nrm([np.cos(an),sp*(.6 if j else 1),np.sin(an)])*k*l*LEN;b(nm+q,par,hp(p),hp(e));par=S+nm+q;p=e
    T=[[.3,.72,.28],[.92,1.28,.46],[1.44,1.68,.58],[1.84,1.98,.62]];par=S+'Hand'
    for j,q in enumerate(['Metacarpal','Proximal','Distal']):b('Thumb'+q,par,hp(T[j]),hp(T[j+1]));par=S+'Thumb'+q
    b('UpperLeg','Hips',[.088,.600,-.004],[.103,.365,-.012]);b('LowerLeg',S+'UpperLeg',[.103,.365,-.012],[.100,.135,-.040]);b('Foot',S+'LowerLeg',[.100,.135,-.040],[.112,.035,.085]);b('Toes',S+'Foot',[.112,.035,.085],[.118,.030,.180])
side(1,'Left');side(-1,'Right')
N=list(B);IX={k:i for i,k in enumerate(N)};H=A([B[k][1] for k in N])
def frame(k): # Y along the bone, X = the bending axis where there is one
    p,h,t=B[k];y=nrm(t-h);s=-1 if k.startswith('Right') else 1
    if k=='Root':return np.eye(3)
    m=lambda v:A([s*v[0],v[1],v[2]])
    if any(w in k for w in('Index','Middle','Ring','Little')) or k.endswith('Hand'):f=m(PN)
    elif 'Thumb' in k:f=m(nrm(PN*.6-TH*.8))
    elif 'Arm' in k or 'Shoulder' in k:f=A([0,0,1.])
    elif 'Eye' in k:f=A([0,1.,0])
    elif 'Foot' in k or 'Toes' in k:f=A([0,1.,0])
    else:f=A([0,0,1.])
    x=nrm(np.cross(y,f));return np.stack([x,y,np.cross(x,y)],1)
RB={k:frame(k) for k in N}
# ---------- weights
def adj_smooth(p,idx,W,it,fix=None):
    _,inv=np.unique(np.round(p,5),axis=0,return_inverse=True);inv=inv.ravel();n=inv.max()+1;w=np.zeros((n,W.shape[1]));c=np.zeros(n);np.add.at(w,inv,W);np.add.at(c,inv,1);w/=c[:,None]
    f=inv[idx.reshape(-1,3)];e=np.vstack([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]);e=np.unique(np.sort(e,1),axis=0);e=e[e[:,0]!=e[:,1]];dg=np.zeros(n);np.add.at(dg,e[:,0],1);np.add.at(dg,e[:,1],1);dg=np.maximum(dg,1)
    for _ in range(it):
        s=np.zeros_like(w);np.add.at(s,e[:,0],w[e[:,1]]);np.add.at(s,e[:,1],w[e[:,0]]);w=.5*w+.5*s/dg[:,None]
    return w[inv]
def chainw(W,x,mask,names,joints,wid):
    r=mask.copy()
    for i,nm in enumerate(names):
        up=ss(joints[i]-wid[i],joints[i]+wid[i],x) if i<len(joints) else 0*r
        W[:,IX[nm]]+=r*(1-up);r=r*up
def torso(W,p,m):chainw(W,p[:,1],m,['Hips','Spine','Chest','UpperChest'],[.71,.81,.93],[.05,.05,.06])
def one(p,k):
    W=np.zeros((len(p),len(N)));W[:,IX[k]]=1;return W
def weights(name,p,idx):
    W=np.zeros((len(p),len(N)));x,y,z=p.T;one_=np.ones(len(p));ax=abs(x);q=np.stack([ax,y,z],1);t=(q-AS)@AD
    if name=='Head':
        r=np.hypot(x,z+.004);k=ss(.085,.055,r)*ss(1.275,1.245,y);b=k*ss(1.265,1.17,y);c=b*ss(1.125,1.075,y);W[:,IX['Neck']]=b-c;W[:,IX['UpperChest']]=c;W[:,IX['Head']]=1-b;return W
    if name=='Eyes':
        W[x>0,IX['LeftEye']]=1;W[x<=0,IX['RightEye']]=1;return W
    if name in('Catchlights','Teeth','Tongue','Eyebrows','HairCap','Hair'):return one(p,'Head')
    if name=='InnerTee':
        b=ss(1.10,1.18,y)*.75;W[:,IX['Neck']]=b;W[:,IX['UpperChest']]=1-b;return W
    if name in('Hoodie','WristCuffs','Drawstrings'):
        edge=np.where(y<.93,.151+(.93-y)*.53,.148);arm=ss(-.022,.026,ax-edge)*(name=='Hoodie')*(y<1.13)+(name=='WristCuffs')*1.
        if name=='Drawstrings':arm=0*x
        torso(W,p,1-arm)
        if name=='Drawstrings':return W
        for s,S in((1,'Left'),(-1,'Right')):
            m=arm*(x*s>0);chainw(W,t,m,[S+'UpperArm',S+'LowerArm'],[.190],[.052])
            c=(1-arm)*(x*s>0)*ss(.03,.13,ax)*ss(.93,1.06,y)*ss(1.16,1.10,y)*.6 # the shoulder bone carries the cloth beside the sleeve
            W*=(1-c)[:,None];W[:,IX[S+'Shoulder']]+=c
        return adj_smooth(p,idx,W,9) if name=='Hoodie' else W
    if name=='HoodieHem':
        W[:,IX['Hips']]=1
        for s,S in((1,'Left'),(-1,'Right')):
            c=ss(.02,.09,x*s)*ss(.665,.60,y)*.30;W[:,IX[S+'UpperLeg']]+=c;W[:,IX['Hips']]-=c
        return W
    if name in('Joggers','AnkleCuffs','Ankles','ShoeLeft','ShoeRight'):
        for s,S in((1,'Left'),(-1,'Right')):
            m=ss(-.010,.010,x*s) if name=='Joggers' else (x*s>0)*1.
            if name.startswith('Shoe'):
                b=ss(.055,.115,z);W[:,IX[S+'Toes']]=m*b;W[:,IX[S+'Foot']]=m*(1-b);continue
            if name=='AnkleCuffs':W[:,IX[S+'LowerLeg']]=m;continue
            up=m*ss(.545,.625,y) if name=='Joggers' else 0*m;W[:,IX['Hips']]+=up;m=m-up
            chainw(W,-y,m,[S+'UpperLeg',S+'LowerLeg',S+'Foot'],[-.365,-.15],[.055,.045])
        if name=='Joggers':W[:,IX['LeftFoot']]=W[:,IX['RightFoot']]=0;W/=W.sum(1,keepdims=True);W=adj_smooth(p,idx,W,9)
        return W
    if name=='Hands':
        h=np.stack([(q-HO)@AD,(q-HO)@TH,(q-HO)@PN],1)/SC
        for s,S in((1,'Left'),(-1,'Right')):
            m=(x*s>0)*1.;w=ss(-1.05,.05,h[:,0]);W[:,IX[S+'LowerArm']]=m*(1-w)
            D=[];CH=[]
            for f in('Index','Middle','Ring','Little','Thumb'):
                bs=[S+f+k for k in(('Metacarpal','Proximal','Distal') if f=='Thumb' else('Proximal','Intermediate','Distal'))]
                P=[A([s*B[b][1][0],*B[b][1][1:]]) for b in bs];e=B[bs[-1]][2];P.append(A([s*e[0],*e[1:]]));best=np.full(len(p),9e9);u=np.zeros(len(p));L=0;Js=[]
                for i in range(3):
                    v=P[i+1]-P[i];l=np.linalg.norm(v);raw=(q-P[i])@v/l;c=np.clip(raw,0,l);dd=np.linalg.norm(q-P[i]-c[:,None]*v/l,axis=1);k=dd<best;best=np.where(k,dd,best);u=np.where(k,L+(raw if i==0 else c),u);Js.append(L);L+=l
                D.append(best/SC);CH.append((bs,u/SC,[j/SC for j in Js]))
            D=A(D);g=np.exp(-((D-D.min(0))/.10)**2);g/=g.sum(0);left=0
            for i,(bs,u,Js) in enumerate(CH):
                on_=ss(-.20,.42,u) if i<4 else ss(-.05,.55,u)*ss(.95,.62,D[4])
                mm=m*w*g[i]*on_;left=left+mm;chainw(W,u,mm,bs,Js[1:],[.17,.15] if i<4 else [.25,.2])
            W[:,IX[S+'Hand']]+=m*w-left
        return adj_smooth(p,idx,W,2)
    raise SystemExit('no rule for '+name)
# ---------- movements: every bone turn is given in rest-pose world axes, relative to its parent
def R(ax,a):
    x,y,z=nrm(ax);c,s=np.cos(a),np.sin(a);K=A([[0,-z,y],[z,0,-x],[-y,x,0]]);return np.eye(3)+s*K+(1-c)*K@K
X,Y,Z=np.eye(3);D2=np.pi/180;rx=lambda a:R(X,a*D2);ry=lambda a:R(Y,a*D2);rz=lambda a:R(Z,a*D2)
def basis(d,h):
    d=nrm(d);h=A(h,float)-d*np.dot(d,h);h=nrm(h);return np.stack([d,h,np.cross(d,h)],1)
class Pose:
    def __init__(s):s.D={k:np.eye(3) for k in N};s.hip=np.zeros(3);s.legs={}
    def world(s,k):
        w=np.eye(3)
        while k:w=s.D[k]@w;k=B[k][0]
        return w
    def pos(s,k):
        if k is None:return np.zeros(3)
        p=B[k][0]
        if p is None:return H[IX[k]]
        return s.pos(p)+s.world(p)@(H[IX[k]]-H[IX[p]])+(s.hip if k=='Hips' else 0)
    def limb(s,a,b,u,l,hint0,flex): # upper a, lower b: world directions, no twist
        ra,rb=nrm(B[a][2]-B[a][1]),nrm(B[b][2]-B[b][1]);u,l=nrm(u),nrm(l);f=l-u*np.dot(u,l);f=nrm(f) if np.linalg.norm(f)>.02 else A(flex,float)
        Wa=basis(u,f)@basis(ra,hint0).T;s.D[a]=s.world(B[a][0]).T@Wa;h2=np.cross(np.cross(u,f),l);h0=np.cross(np.cross(ra,hint0),rb);Wb=basis(l,h2)@basis(rb,h0).T;s.D[b]=Wa.T@Wb
    def arm(s,S,u,l,wrist=None,shrug=0):
        k=1 if S=='Left' else -1;s.D[S+'Shoulder']=R(Z,k*shrug*D2);s.limb(S+'UpperArm',S+'LowerArm',[k*u[0],*u[1:]],[k*l[0],*l[1:]],Z,Z)
        if wrist is not None:s.D[S+'Hand']=wrist
    def leg(s,S,ank,pitch=0,yaw=0,toe=0,pole=(0,0,1)):
        k=1 if S=='Left' else -1;a=s.pos(S+'UpperLeg');v=A(ank,float)-a;l1=np.linalg.norm(H[IX[S+'LowerLeg']]-H[IX[S+'UpperLeg']]);l2=np.linalg.norm(H[IX[S+'Foot']]-H[IX[S+'LowerLeg']])
        r=min(np.linalg.norm(v),(l1+l2)*.9992);e=nrm(v);c=(l1*l1+r*r-l2*l2)/(2*l1*r);h=A(pole,float);h=nrm(h-e*np.dot(e,h));knee=e*c*l1+h*np.sqrt(max(0,1-c*c))*l1;u=knee;l=e*r-knee
        s.limb(S+'UpperLeg',S+'LowerLeg',u,l,-Z,-h);s.D[S+'Foot']=s.world(S+'LowerLeg').T@(ry(k*yaw)@rx(pitch));s.D[S+'Toes']=rx(-toe);s.legs[S]=np.linalg.norm(v)/(l1+l2)
    def fingers(s,S,c,spread=0,thumb=0): # c: degrees at each joint, one number or one for each finger
        for i,f in enumerate(['Index','Middle','Ring','Little']):
            a=c[i] if hasattr(c,'__len__') else c
            for j,(q,g) in enumerate(zip(['Proximal','Intermediate','Distal'],[1,1.1,.75])):
                b=S+f+q;s.D[b]=R(RB[b][:,0],a*g*D2)
        for q,g in(('Metacarpal',.5),('Proximal',.8),('Distal',1)):b=S+'Thumb'+q;s.D[b]=R(RB[b][:,0],thumb*g*D2)
ANK={S:H[IX[S+'Foot']].copy() for S in('Left','Right')}
sn=lambda t,p=0:np.sin(2*np.pi*(t+p))
def down(out,fwd,flex,k=0): # hanging arm: out and forward in degrees, elbow bend
    u=rx(-fwd)@rz(out)@A([0,-1.,0]);l=rx(-fwd-flex)@rz(out*.75)@A([0,-1.,0]);return u,l
def idle(t):
    P=Pose();b=sn(t*2);w=sn(t);P.hip=A([.007*w,-.008+.0018*b,0]);P.D['Hips']=rz(-.9*w);P.D['Spine']=rz(.7*w)@rx(.5*b);P.D['Chest']=rx(-1.1*b)@rz(.5*w);P.D['Neck']=rx(.5*b);P.D['Head']=ry(5*sn(t,.1))@rz(1.6*sn(t,.2))@rx(1+.8*b)
    for S,f in(('Left',0),('Right',.12)):P.leg(S,ANK[S]);P.arm(S,*down(22+.9*b,3+1.2*sn(t,f),13+1.5*sn(t,f)),shrug=.8*b);P.fingers(S,[9,12,14,16],thumb=8+1.5*b)
    return P
def wave(t): # starts and ends like Idle: up, three waves, down
    P=idle(0);k=float(ss(0,.2,t)*ss(1,.8,t));mid=float(ss(.17,.27,t)*ss(.83,.73,t));w=np.sin(2*np.pi*3*(t-.2)/.6)*mid
    P.D['Chest']=P.D['Chest']@rz(2.5*k);P.D['Head']=P.D['Head']@rz(4.5*k+1.2*w)@ry(-7*k);P.D['Neck']=rz(1.5*k);P.arm('Left',*down(22,3,13));P.leg('Left',ANK['Left']);P.leg('Right',ANK['Right'])
    # one path for the elbow and one for the forearm: out to the side and up
    ou=22+36*k;fw=3+20*k;u=rx(-fw)@rz(ou)@A([0,-1.,0]);l0=down(22,3,13)[1];l1=rz(16+16*w)@A([0,1.,.10]);l1[0]=-l1[0];mv=nrm([.62,.05,.78])
    l=nrm((1-k)**2*l0+2*k*(1-k)*mv*1.2+k*k*nrm(l1));l[0]=l[0]
    P.arm('Right',u,l,wrist=R(Z,-9*D2*w)@rx(0),shrug=5*k);P.fingers('Right',[(1-k)*a-3*k for a in(9,12,14,16)],thumb=8*(1-k)-6*k);return P
STR=.112;ST=.56
def walk(t):
    P=Pose();P.hip=A([.011*sn(t,.0),-.0085+.0075*np.cos(4*np.pi*(t-.28)),.004]);yaw=7*np.cos(2*np.pi*t);P.D['Hips']=ry(-yaw)@rx(2)@rz(-2*sn(t));P.D['Spine']=ry(yaw*.6)@rz(1.2*sn(t));P.D['Chest']=ry(yaw*.9)@rx(1);P.D['UpperChest']=ry(yaw*.4);P.D['Neck']=ry(-yaw*.5)@rx(-1.5);P.D['Head']=ry(-yaw*.4)@rx(-1.5+1.2*np.cos(4*np.pi*t))@rz(1.0*sn(t))
    for S,o in(('Left',0.),('Right',.5)): # u=0: the heel lands
        k=1 if S=='Left' else -1;u=(t+o)%1
        if u<ST:z=STR*(1-2*u/ST);lift=0;pit=-16*float(ss(.12,0,u))+30*float(ss(.36,ST,u));
        else:
            v=(u-ST)/(1-ST);z=-STR+2*STR*float(v+(1/(ST/(1-ST)*1.)-0)*0);m=-2*STR/ST*(1-ST);z=(2*v**3-3*v**2+1)*(-STR)+(v**3-2*v**2+v)*m+(-2*v**3+3*v**2)*STR+(v**3-v**2)*m;lift=.034*np.sin(np.pi*v)**1.3;pit=30*float(ss(.45,0,v))-16*float(ss(.45,1,v))
        piv=H[IX[S+'Toes']]*[1,1,1] if pit>0 else A([ANK[S][0],0,-.120]);base=A([ANK[S][0]-.016*k,ANK[S][1],ANK[S][2]]);a=piv+rx(pit)@(base-piv);P.leg(S,a+A([0,lift,z]),pitch=pit,toe=max(0,pit)*float(1 if u<ST else ss(.35,0,(u-ST)/(1-ST))))
        sw=np.cos(2*np.pi*(t+o));P.arm(S,*down(21,-24*sw+2,24-13*sw),shrug=0);P.fingers(S,[18,22,25,28],thumb=14)
    return P
CL={'Idle':(4.,idle),'Walk':(.96,walk),'Wave':(3.,wave)}
if TEST:
    def st(f):
        def g(t):
            P=Pose();[P.leg(S,ANK[S]) for S in ANK];f(P);return P
        return g
    def rest(P):pass
    def up(P):[P.arm(S,[.35,1,.05],[.12,1,.1],shrug=22) for S in ANK]
    def tee(P):[P.arm(S,[1,0,0],[1,0,.02],shrug=4) for S in ANK]
    def elb(P):[P.arm(S,[.45,-.9,.15],[-.25,.55,.85]) for S in ANK];[P.fingers(S,72,thumb=38) for S in ANK]
    def fwd(P):[P.arm(S,[.18,-.05,1],[.1,0,1]) for S in ANK];P.D['LeftHand']=rx(0)@R(cross(AD,PN),50*D2);P.D['RightHand']=R(cross(AD*[-1,1,1],PN*[-1,1,1]),-50*D2);P.fingers('Left',[0,72,72,72],thumb=35);P.fingers('Right',[0,0,72,72],thumb=35)
    cross=np.cross
    def knee(P):P.leg('Left',[.10,.36,.17],pitch=5);[P.arm(S,*down(24,0,15)) for S in ANK]
    def sit(P):P.hip=A([0,-.20,0]);P.D['Hips']=rx(0);[P.leg(S,ANK[S]+A([.0,0,.22])) for S in ANK];[P.arm(S,*down(24,30,50)) for S in ANK]
    def split(P):P.hip=A([0,-.06,0]);[P.leg(S,ANK[S]+A([(1 if S=='Left' else -1)*.13,0,0])) for S in ANK];P.D['Head']=ry(55);P.D['Neck']=ry(15);P.D['Spine']=ry(15);P.D['Chest']=ry(15)
    def nod(P):P.D['Head']=rx(18);P.D['Neck']=rx(10);P.D['Spine']=rx(14);P.D['Chest']=rx(14);[P.arm(S,*down(24,10,15)) for S in ANK];P.D['LeftEye']=P.D['RightEye']=ry(12)
    def back(P):P.D['Head']=rx(-18);P.D['Neck']=rx(-6);P.D['Spine']=rz(12);P.D['Chest']=rz(10);[P.arm(S,*down(24,0,15)) for S in ANK]
    for nm,f in dict(rest=rest,up=up,tee=tee,elbow=elb,forward=fwd,knee=knee,sit=sit,split=split,nod=nod,back=back).items():CL['T_'+nm]=(.1,st(f))
# ---------- write
def add(arr,typ,tgt=None,mm=False):
    global BIN
    while len(BIN)%4:BIN+=b'\0'
    arr=np.ascontiguousarray(arr);v={'buffer':0,'byteOffset':len(BIN),'byteLength':arr.nbytes}
    if tgt:v['target']=tgt
    J['bufferViews'].append(v);BIN+=arr.tobytes();a={'bufferView':len(J['bufferViews'])-1,'componentType':{'f':5126,'u':5121}[arr.dtype.kind],'count':len(arr),'type':typ}
    if mm:a['min']=arr.reshape(len(arr),-1).min(0).tolist();a['max']=arr.reshape(len(arr),-1).max(0).tolist()
    J['accessors'].append(a);return len(J['accessors'])-1
def quat(M):
    K=A([[M[0,0]-M[1,1]-M[2,2],0,0,0],[M[0,1]+M[1,0],M[1,1]-M[0,0]-M[2,2],0,0],[M[0,2]+M[2,0],M[1,2]+M[2,1],M[2,2]-M[0,0]-M[1,1],0],[M[2,1]-M[1,2],M[0,2]-M[2,0],M[1,0]-M[0,1],M[0,0]+M[1,1]+M[2,2]]])/3
    w,v=np.linalg.eigh(K,UPLO='L');q=v[:,-1];return q if q[3]>=0 else -q
nm0=len(J['nodes']);J['asset']['generator']='web.mjs + rig.py'
for o in J['nodes']:
    for pr in J['meshes'][o['mesh']]['primitives']:
        p=acc(pr['attributes']['POSITION']).astype(float);W=weights(o['name'],p,acc(pr['indices']).ravel().astype(int));W=np.maximum(W,0);W/=W.sum(1,keepdims=True);j=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,j,1);lost=1-w.sum(1).min();w[w<.004]=0;w/=w.sum(1,keepdims=True);j[w==0]=0
        if lost>.08:print('note: a fifth bone was cut off in',o['name'],round(lost,3))
        assert np.isfinite(w).all();pr['attributes']['JOINTS_0']=add(j.astype('u1'),'VEC4',34962);pr['attributes']['WEIGHTS_0']=add(w.astype('<f4'),'VEC4',34962)
    o['skin']=0
inv=[]
for k in N:
    p=B[k][0];Rp=RB[p] if p else np.eye(3);o={'name':k,'translation':(Rp.T@(H[IX[k]]-(H[IX[p]] if p else 0))).tolist(),'rotation':quat(Rp.T@RB[k]).tolist()};c=[nm0+IX[c] for c in N if B[c][0]==k]
    if c:o['children']=c
    J['nodes'].append(o);M=np.eye(4);M[:3,:3]=RB[k].T;M[:3,3]=-RB[k].T@H[IX[k]];inv.append(M.T)
J['skins']=[{'name':'TobySkeleton','joints':[nm0+i for i in range(len(N))],'skeleton':nm0,'inverseBindMatrices':add(A(inv).astype('<f4').reshape(-1,16),'MAT4')}]
J['scenes'][0]['nodes'].append(nm0);J['animations']=[]
for nm,(T,f) in CL.items():
    n=max(2,round(T*30)+1);ts=np.linspace(0,1,n);PS=[f(t if nm=='Wave' or nm[0]=='T' else t) for t in ts];ti=add((ts*T).astype('<f4').reshape(-1,1),'SCALAR',mm=True);an={'name':nm,'samplers':[],'channels':[]}
    def ch(b,path,v,ty):an['samplers'].append({'input':ti,'output':add(v.astype('<f4'),ty),'interpolation':'LINEAR'});an['channels'].append({'sampler':len(an['samplers'])-1,'target':{'node':nm0+IX[b],'path':path}})
    for k in N[1:]:
        p=B[k][0];q=A([quat(RB[p].T@P.D[k]@RB[k]) for P in PS])
        for i in range(1,n):
            if q[i]@q[i-1]<0:q[i]*=-1
        ch(k,'rotation',q,'VEC4')
    ch('Hips','translation',A([H[IX['Hips']]+P.hip for P in PS]),'VEC3');J['animations'].append(an)
    if nm[0]!='T':
        loop=max(np.abs(PS[0].D[k]-PS[-1].D[k]).max() for k in N);step=max(np.degrees(np.arccos(np.clip((np.trace(a.D[k].T@b.D[k])-1)/2,-1,1))) for a,b in zip(PS,PS[1:]) for k in N);print(f'{nm}: {T} s, loop error {loop:.1e}, biggest turn between frames {step:.1f} deg, longest leg reach {max(max(P.legs.values()) for P in PS):.3f}')
print('walking speed to use in a game: %.3f m/s'%(2*STR/ST/.96));print(len(N),'bones')
J['buffers'][0]['byteLength']=len(BIN)
while len(BIN)%4:BIN+=b'\0'
J['buffers'][0]['byteLength']=len(BIN);js=json.dumps(J,separators=(',',':')).encode();js+=b' '*(-len(js)%4)
open(OUT,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(BIN))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(BIN),0x4E4942)+BIN)
