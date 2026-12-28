# Gilu, stage 3: brought to life size, then skeleton, weights and the 9 face shapes.
import sys,os,json;from skeleton import *
W=sys.argv[sys.argv.index('--')+1];J5=json.load(open(W+'/joints.json'));F0=J5['floor'];ob=lambda n:D.objects['L_'+n]
S=.30/(co(ob('Ears'))[:,2].max()-F0);FL_=np.array([0,0,F0]);big=lambda p:np.asarray(p,float)/S+FL_;T=lambda p:((np.asarray(p,float)-FL_)*S).tolist() # sculpt size <-> life size
for o in [o for o in D.objects if o.name.startswith('L_')]:put(o,(co(o)-FL_)*S)
A3=lambda k:np.array(J5[k],float);E,ER,eN,eU,eW,MW=A3('EYE'),J5['ER'],A3('eN'),A3('eU'),A3('eW'),J5['MW'];L0,FU,FL,TI=J5['L0'],J5['FU'],J5['FL'],J5['TILT'];m0,m1,m2,m3=J5['mouth'];log('scale',round(S,4))
# ================= BONES =================
J={k:([T(p) for p in J5[k]] if k=='spine' else T(J5[k])) for k in('spine','CL','SH','EL','WR','HP','KN','AN','ball','toeEnd','EYE')};J.update(ER=ER*S,aF=J5['aF'],aS=J5['aS'],pN=J5['pN'],scale=S)
r=Rig('Gilu',J);aF,aS,pN=A3('aF'),A3('aS'),A3('pN');WR=np.array(J['WR'])
r.B['Root']=(None,Vector((0,0,0)),Vector((0,-.05,0)),Vector(UP),False)
for a,x in SIDES:
    m=lambda p:tuple(np.asarray(p,float)*[x,1,1]);e=np.array(J['EYE'])
    r.bone(a+'Eye','Head',m(e),m(e+eN*ER*S*1.2),UP);ea=[T(p) for p in J5['ear']];r.bone(a+'Ear','Head',m(ea[0]),m(ea[1]),FWD)
    r.bone(a+'Hand',a+'LowerArm',m(WR),m(WR+aF*.055*S),m(pN));pc=WR+aF*.058*S+pN*.016*S;r.bone(a+'HandProp',a+'Hand',m(pc),m(pc+aS*.05*S),m(pN),False)
    for f,q in zip(FN,J5['fingers']):q=[m(T(p)) for p in q];r.bone(a+f+'Proximal',a+'Hand',q[1],q[2],m(pN));r.bone(a+f+'Distal',a+f+'Proximal',q[2],q[4],m(pN))
    q=[m(T(p)) for p in J5['thumb']];tz=np.array(m(pN))*.45+np.array(m(-aS))*.9;r.bone(a+'ThumbProximal',a+'Hand',q[0],q[1],tz);r.bone(a+'ThumbDistal',a+'ThumbProximal',q[1],q[3],tz)
no=np.array(J5['nose']);r.bone('Nose','Head',T(no+[0,.075,-.006]),T(no+[0,-.018,0]),UP)
tp=[T(p) for p in J5['tail']];tb=['Tail%d'%(i+1) for i in range(len(tp)-1)]
for i,n in enumerate(tb):r.bone(n,tb[i-1] if i else 'Hips',tp[i],tp[i+1],UP if i<3 else FWD)
kn,sd=np.array(J5['knot']),np.array(J5['seed']);r.chain('Seed','UpperChest',[T(kn),T(sd+[0,0,-.034])],FWD)
r.create()
# ================= WEIGHTS =================
def heat(o,bones): # Blender measures heat badly on something this small, so it is done at five times the size
    for q in(o,r.arm):q.scale=(5,5,5)
    C.view_layer.update();w=r.heat(o,bones)
    for q in(o,r.arm):q.scale=(1,1,1)
    C.view_layer.update();return w
def smoothw(o,w,times): # neighbours share weights, for soft fat thighs and shoulders
    e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);n=np.bincount(e.ravel(),minlength=len(o.data.vertices))[:,None];K=list(w);M=np.stack([w[k] for k in K],1)
    for _ in range(times):
        Q=np.zeros_like(M);np.add.at(Q,e[:,0],M[e[:,1]]);np.add.at(Q,e[:,1],M[e[:,0]]);M=M*.5+Q/np.maximum(n,1)*.5
    return {k:M[:,i] for i,k in enumerate(K)}
o=ob('Body');w=heat(o,r.CORE);t=np.sum(list(w.values()),0);w['Hips']=np.where(t<.02,1,w['Hips']);q=big(co(o))
top=ss(1.00,1.06,q[:,2]);w={k:v*(1-top) for k,v in w.items()};w['Neck']=w['Neck']+top;w=smoothw(o,w,5);setw(o,w);body=o
o=ob('Hands');q=co(o);W2={}
for a,x in SIDES:
    hb=[b for b in r.B if b.startswith(a) and ('Proximal' in b or 'Distal' in b)]+[a+'LowerArm',a+'Hand'];w=heat(o,hb)
    f=(q*[x,1,1]-WR)@aF/S;cuff=ss(.012,-.018,f)
    for k,v in w.items():W2[k]=np.where(q[:,0]*x>0,v*(1-cuff)+(cuff if k==a+'LowerArm' else 0),0)
t=np.sum(list(W2.values()),0);log('hand points without weight',int((t<.01).sum()))
arm=next(o_ for o_ in bpy.data.objects if o_.type=='ARMATURE') # points the heat does not reach (a claw or two) go with the nearest finger bone, not with the palm
for i in np.nonzero(t<.01)[0]:
    a='Left' if q[i,0]>0 else 'Right';best=None
    for b in arm.data.bones:
        if b.name.startswith(a) and ('Proximal' in b.name or 'Distal' in b.name):
            A_,B_=np.array(b.head_local),np.array(b.tail_local);k=np.clip((q[i]-A_)@(B_-A_)/((B_-A_)@(B_-A_)),0,1);d=np.linalg.norm(q[i]-A_-k*(B_-A_))
            if best is None or d<best[0]:best=(d,b.name)
    W2[best[1]][i]=1;t[i]=1
setw(o,W2);r.feet(ob('Feet'))
o=ob('Tail');w,u=along(co(o),tp,tb,.45);k=ss(-.15,.35,u);w={a:b*k for a,b in w.items()};w['Hips']=1-k;setw(o,w)
r.locks(ob('TailFur'),ob('Tail'));r.locks(ob('BodyFur'),body);r.near(ob('Thread'),body,['UpperChest','Chest','Neck','LeftShoulder','RightShoulder'],k=10);r.rigid(ob('Seed'),'Seed1')
gs=lambda d,r_:np.exp(-(np.asarray(d)/r_)**2);ndist=lambda p:np.sqrt((p[:,0]*.9)**2+(p[:,1]+.221)**2+((p[:,2]-1.09)*1.15)**2)
o=ob('Head');q=big(co(o));nw=.92*(1-ss(.012,.085,ndist(q)));nk=ss(1.0,.93,q[:,2]);setw(o,{'Nose':nw,'Neck':nk*(1-nw),'Head':(1-nk)*(1-nw)})
o=ob('Mouth');q=big(co(o));nw=.92*(1-ss(.012,.085,ndist(q)));setw(o,{'Nose':nw,'Head':1-nw});r.rigid(ob('Eyes'),'*Eye')
o=ob('Ears');q=big(co(o))*[1,1,1];h=((np.abs(q)*[1,0,0]+q*[0,1,1])-A3('earC'))@A3('earU');k=ss(-.062,-.005,h);setw(o,{'LeftEar':k*(q[:,0]>0),'RightEar':k*(q[:,0]<=0),'Head':1-k})
side=lambda p:'Left' if p[0]>0 else 'Right'
r.locks(ob('HeadFur'),ob('Head'),lambda p,t:side(p)+'Ear' if t in('tuft','ear') else 'Head');r.locks(ob('Whiskers'),ob('Head'),lambda p,t:'Nose')
# ================= FACE SHAPES (in sculpt size) =================
mz=lambda x:m0+m1*np.minimum(np.abs(x),MW)**2+m2*np.exp(-(np.asarray(x)/m3)**2)
def jaww(p,low): # how much a point follows the jaw. low: 1 upper lip, 2 lower lip, 0 by place
    ax=np.abs(p[:,0]);d=mz(p[:,0])-p[:,2];c=1-ss(.42,1.0,ax/MW);w=ss(0,1,c+np.maximum(d,0)/.040);w=np.where((low==2)|((low==0)&(d>0)),w,0);return w*(1-ss(.050,.125,ax))*ss(.03,-.09,p[:,1])*ss(.93,.99,p[:,2])
def lids(q,p,s,up,lo): # move the lids of one eye over the ball. up, lo: how far shut (1) or open (below 0), number or function of the place across the eye (-1 nose side, 1 ear side)
    d=(p-E*[s,1,1])*[s,1,1];a,u,w=d@eN,d@eU,d@eW;R_=np.linalg.norm(d,axis=1);l=np.arctan2(u,a);f=np.arctan2(w,np.hypot(a,u));on=(p[:,0]*s>0)&(a>-.02)&(R_<.17)&(R_>ER-.002)
    sq=np.sqrt(np.clip(1-(l/L0)**2,0,1));u_=FU*sq+TI*l;l_=-FL*sq+TI*l;m=TI*l-.40*FL*sq;U=f>=(u_+l_)/2;x=np.clip(l/L0,-1,1);fu,fl=(g(x) if callable(g) else np.full(len(p),float(g)) for g in(up,lo))
    kU,kL=1-ss(0,.80,f-u_),1-ss(0,.55,l_-f);side_=1-ss(.88,1.20,np.abs(l)/L0);k=np.where(U,kU*fu,kL*fl)*on*side_;nf=f+np.where(U,(m-u_)-.008,(m-l_)+.004)*k;kk=np.clip(np.where(U,(1-ss(0,.36,f-u_))*np.maximum(fu,0),(1-ss(0,.40,l_-f))*np.maximum(fl,0)),0,1)*on*side_
    rr=np.where(R_<ER+.0022,R_+.0012*kk,R_*(1-kk)+np.where(U,ER+.0066,ER+.0050)*kk);mv=np.abs(k)>1e-4;n=np.outer(np.cos(nf)*np.cos(l),eN)+np.outer(np.cos(nf)*np.sin(l),eU)+np.outer(np.sin(nf),eW);new=E+n*rr[:,None];q[mv]+=((new*[s,1,1])-p)[mv]
def shape(name,p,low):
    q=p.copy();x,y,z=p.T;ax=np.abs(x);sg=np.where(x>=0,1,-1);front=ss(.02,-.07,y)
    def jaw(deg):
        a=np.radians(deg)*jaww(p,low);py,pz=-.015,1.075;dy,dz=q[:,1]-py,q[:,2]-pz;q[:,1]=py+dy*np.cos(a)-dz*np.sin(a);q[:,2]=pz+dz*np.cos(a)+dy*np.sin(a)
    corner=gs(np.hypot(ax-MW,z-mz(MW)),.026)*front;lips=gs(np.hypot(np.maximum(ax-MW*.5,0),z-mz(x)),.018)*front;cheek=gs(np.hypot(ax-.098,z-1.062),.034)*front
    brow=gs(np.hypot((ax-.088)*.75,z-1.222),.036)*front;inner=1-ss(.045,.125,ax);both=lambda u,l:[lids(q,p,s,u,l) for s in(1,-1)]
    if name=='BlinkLeft':lids(q,p,1,1,1)
    elif name=='BlinkRight':lids(q,p,-1,1,1)
    elif name=='EyesWide':both(-.13,-.12);q[:,2]+=.006*brow
    elif name=='MouthOpen':jaw(17);q[:,2]+=.0030*lips*(low!=2)*(z>=mz(x)-1e-4);q[:,0]-=sg*.004*corner
    elif name=='MouthO':jaw(10);k=gs(np.hypot(x*.75,z-mz(0)+.006),.046)*front;q[:,0]-=x*.44*k;q[:,1]-=.010*k
    elif name=='Smile':both(.05,.34);q[:,0]+=sg*.0105*corner;q[:,1]+=.007*corner;q[:,2]+=.0135*corner;q[:,2]+=.0105*cheek;q[:,1]-=.006*cheek;q[:,0]+=sg*.003*cheek
    elif name=='Sad':both(lambda t:.10+.24*ss(-.5,.9,t),0);q[:,2]-=.0125*corner;q[:,0]-=sg*.004*corner;q[:,2]+=brow*(.017*inner-.008*(1-inner))
    elif name=='BrowUp':both(-.09,0);q[:,2]+=.0155*brow
    elif name=='Angry':both(lambda t:.10+.36*ss(.5,-.8,t),.12);q[:,2]+=brow*(-.016*inner+.006*(1-inner));q[:,1]-=.006*brow*inner;q[:,0]-=sg*.005*brow*inner;q[:,2]-=.004*corner
    return q
KEYS=['BlinkLeft','BlinkRight','EyesWide','MouthOpen','MouthO','Smile','Sad','BrowUp','Angry']
def lipmark(o):
    a=o.data.attributes.get('lip');v=np.zeros(len(o.data.vertices),int)
    if a:a.data.foreach_get('value',v)
    return v
def addkeys(o,groups=None,still=False):
    p=big(co(o));low=lipmark(o);o.shape_key_add(name='Basis')
    if groups is not None:roots=np.array([p[a:a+3].mean(0) for a,n,t in groups])
    for k in KEYS:
        if still:q=p
        elif groups is None:q=shape(k,p,low)
        else: # a fur lock moves in one piece, with its root
            q=p.copy()
            for (a,n,t),d in zip(groups,shape(k,roots,np.zeros(len(roots)))-roots):q[a:a+n*3+1]+=d
        assert np.isfinite(q).all(),(o.name,k);b=o.shape_key_add(name=k,from_mix=False);b.data.foreach_set('co',((q-FL_)*S).ravel());b.slider_min=0;b.slider_max=1
for n in('Head','Mouth'):addkeys(ob(n))
for n in('HeadFur','Whiskers'):addkeys(ob(n),json.loads(ob(n)['locks'])['kind'])
for n in('Eyes','Ears'):addkeys(ob(n),still=True)
r.merge(['L_'+n for n in('Head','Mouth','Eyes','Ears','HeadFur','Whiskers')],'Face');r.merge(['L_'+n for n in('Body','Hands','Feet','Tail','BodyFur','TailFur','Thread','Seed')],'Body');r.finish(W+'/3_rigged.blend')
