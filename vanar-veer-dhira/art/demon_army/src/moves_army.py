# moves_army.py: the army's movements, run inside kit/moves.py (same helpers, same clip names). Every pose is written as a change from the pose the model was sculpted in,
# because these bodies are hunched and hold their weapon fused to the hand. Lengths are in leg lengths (kl) or arm lengths (ka).
KIND=INFO['kind'];R0=P.rest;H0=INFO['height'];KL,KA=P.kl,P.ka;V3=lambda *a:Vector(a);T0=lambda n:R0[n].to_translation()
# ---- the skin in numbers: where the lowest point is, so that nobody sinks into the ground
_o=P.body;_V=np.array([list(v.co)+[1] for v in _o.data.vertices]);_g=[g.name for g in _o.vertex_groups];_I=np.zeros((len(_V),4),int);_W=np.zeros((len(_V),4))
for v in _o.data.vertices:
    for j,g in enumerate(v.groups):
        if j<4:_I[v.index,j]=g.group;_W[v.index,j]=g.weight
def skin(ix=slice(None)):
    B=np.stack([np.array(P.mat(n)@R0[n].inverted())[:3] for n in _g]);I=_I[ix];return np.einsum('vj,vjkl,vl->vk',_W[ix],B[I],_V[ix])
def part(*names,share=.5):k=np.isin(_I,[i for i,n in enumerate(_g) if any(n.startswith(q) for q in names)]);return np.nonzero((_W*k).sum(1)>share)[0]
TRUNK=part('Hips','Spine','Chest','UpperChest','Neck','Head','Jaw','LeftShoulder','RightShoulder');ARM={s:part(s+'UpperArm',s+'LowerArm',s+'Hand',s+'Fingers',share=.7) for s in('Left','Right')}
low=lambda ix:skin(ix)[:,2].min()
# ---- limbs, relative to the sculpted pose
def bendway(s,a,b,c):A,B,C_=T0(s+a),T0(s+b),T0(s+c);d=(C_-A).normalized();q=(B-A)-d*(B-A).dot(d);return q.normalized()
KNEE={s:bendway(s,'UpperLeg','LowerLeg','Foot') for s in('Left','Right')};ELB={s:bendway(s,'UpperArm','LowerArm','Hand') for s in('Left','Right')}
_foot=P.foot;SOLE={s:part(s+'Foot',s+'Toes',share=.5) for s in KNEE};P.sole_=P.sole
def foot(side,ankle,pitch=0,yaw=0,roll=0,toes=0,knee=None,plant=False,raw=False):
    """as in kit/pose.py, but the knee keeps the way it was sculpted and the whole skin of the foot decides where the floor is"""
    so=P.sole;P.sole={};A_=Vector(ankle) if raw else P.ff(side,ankle)
    for _ in range(3):
        _foot(side,A_,pitch,yaw,roll,toes,R3('Z',yaw)@KNEE[side],False,True);z=low(SOLE[side])
        if z>=-1e-4 and not(plant and z>1e-4):break
        A_=A_-Vector((0,0,z))
    P.sole=so
P.foot=foot;ANK0={s:T0(s+'Foot') for s in KNEE}
def feet(L=(0,0,0),R=(0,0,0),lp=0,rp=0,ly=0,ry=0):
    """feet as steps away from where the model stands, in leg lengths"""
    for s,d,p_,y in(('Left',L,lp,ly),('Right',R,rp,ry)):P.foot(s,ANK0[s]+Vector(d)*KL,pitch=p_,yaw=y,toes=max(0,p_),raw=True)
def limb_(side,fwd=0,out=0,turn=0,bend=0,hand=(0,0,0),sh=0):
    """degrees away from the sculpted arm: fwd swings it forward and up, out away from the body, turn about the upright axis, bend closes the elbow; hand (up, sideways, roll)"""
    x=X(side);P.turn(side+'Shoulder',0,0,-x*sh);P.turn(side+'UpperArm',-fwd,x*turn,-x*out);P.curl(side+'LowerArm',bend);P.turn(side+'Hand',-hand[0],x*hand[1],-x*hand[2])
def chest(n='UpperChest'):return P.mat(n)@R0[n].inverted()
def place(side,off=(0,0,0),rot=None,free=0.):
    """hand to its sculpted place + off (arm lengths), carried by the chest (free=1: by the world); rot turns it away from its sculpted direction (3x3, world)"""
    C=chest();w0=T0(side+'Hand');w=(C@w0).lerp(w0,free)+Vector(off)*KA;P.limb(side+'UpperArm',side+'LowerArm',w,C.to_3x3()@ELB[side]);P.fixed[side+'Hand']=(rot if rot is not None else C.to_3x3())@R0[side+'Hand'].to_3x3();P.M={}
def clear(side,gap=.01):
    """an arm or weapon that would go through the ground is lifted by swinging the arm forward"""
    n=side+'UpperArm';ix=ARM[side]
    if n not in P.rot or low(ix)>=gap:return
    p,y,r=P.rot[n];a,b=0,8
    while b<100:
        P.turn(n,p-b,y,r)
        if low(ix)>=gap:break
        a=b;b*=1.5
    for _ in range(9):
        m=(a+b)/2;P.turn(n,p-m,y,r);a,b=(a,m) if low(ix)>=gap else (m,b)
    P.turn(n,p-b,y,r)
_step=Chain.step
def step(s,dt,wind,solids_):
    """hanging things lie down on the ground"""
    _step(s,dt,wind,solids_)
    for i in range(1,len(s.p)):
        g=(.06 if s.n[0].startswith('Tail') else .015)*H0/1.8;L=P.len[s.n[i-1]];a,q=s.p[i-1],s.p[i];d=q-a;d=d.normalized()*L;z=max(a.z+d.z,g)
        if z>a.z+d.z:
            dz=max(-L*.999,min(L*.999,z-a.z));h=Vector((d.x,d.y,0));h=h if h.length>1e-4 else Vector((0,s.sg if hasattr(s,'sg') else 1,0));d=h.normalized()*math.sqrt(L*L-dz*dz)+Vector((0,0,dz))
        s.p[i]=a+d
Chain.step=step
GAP=[0.]
def spear(off=(0,0,0),yaw=0,pitch=0,roll=0):
    """both hands on the shaft: the spear turns about the middle between the hands, carried by the chest"""
    C=chest();c0=(T0('LeftHand')+T0('RightHand'))/2;Q=C.to_3x3()@R3('Z',yaw)@R3('X',pitch)@R3('Y',roll);c=C@c0+(C.to_3x3()@Vector(off))*KA
    for s in('Left','Right'):w=c+Q@(T0(s+'Hand')-c0);P.limb(s+'UpperArm',s+'LowerArm',w,C.to_3x3()@ELB[s]);P.fixed[s+'Hand']=Q@R0[s+'Hand'].to_3x3();P.M={};GAP[0]=max(GAP[0],(P.head(s+'Hand')-w).length)
TIP=float(_V[INFO['weapon'],2].min()) if INFO['weapon'] else 0.
def staff(sway=0,off=(0,0,0),lift=0,side=0):
    """the staff stands beside him; sway: tip goes forward (+) or back in metres while the hand follows a little"""
    w0=T0('RightHand');h=w0.z;hy=.35*sway;a=math.degrees(math.atan2(-(sway-hy),h));place('Right',V3(0,-hy,lift)/KA+Vector(off),R3('Y',side)@R3('X',-a if False else a),1.)
def trunk(lean=0,yaw=0,roll=0,head=(0,0,0),hy=0,hr=0,hp=0):
    P.turn('Hips',hp,hy,hr);P.turn('Spine',lean*.4,yaw*.35,roll*.35);P.turn('Chest',lean*.35,yaw*.35,roll*.35);P.turn('UpperChest',lean*.25,yaw*.3,roll*.3);h=np.array(head,float);P.turn('Neck',*(h*.45));P.turn('Head',*(h*.55))
def body(x=0,y=0,z=0):P.hips(x,y,z)
def weapon_rest(sw=0,br=0,bent=0):
    """the arms while nothing happens"""
    if KIND=='club':limb_('Right',2*sw+bent,1.2*br,0,2*br+bent*.5);limb_('Left',-2*sw+bent,1.5*br+2,0,3+2*br+bent*.8);clear('Right')
    if KIND=='staff':staff(0,(0,0,0));limb_('Left',3*sw+bent,2+1.5*br,0,6+3*br+bent)
    if KIND=='spear':spear((0,0,.012*br),1.5*sw,1.0*br)
tail=lambda b,s_,w,ph:P.tail(b,s_,w,ph)
@clip('Idle',120,True)
def idle(t,f):
    a=2*pi*t;br=sin(a*2);sw=sin(a);body(.010*sw,.004,-.022-.012*br);trunk(1.5+1.6*br,2.5*sin(a-.4),1.0*sw,(-1-1.2*br,9*sin(a-.8),2*sin(a)),0,.8*sw);P.turn('LeftShoulder',0,0,-1.6*br);P.turn('RightShoulder',0,0,1.6*br);feet();weapon_rest(sw,br);tail(2,9*sin(a),7,a*2)
G_=dict(club=(1.15,8,5,9),staff=(.9,6,4,6),spear=(1.0,7,5,4)).get(KIND,(1,6,4,5)) # hips sway, turn, roll, shoulders
def steps(t,G,k=1.):
    """legs from kit/moves.py, feet as wide apart as the model stands"""
    for s,ph in(('Left',0),('Right',.5)):x=X(s);gait(t+ph,G,s,x*.106-x*.012,0)
for s in ANK0: # these feet stand on paws and hooves: the point that rolls is the real back edge of the sole
    q=np.concatenate([P.sole[s][0]+np.array(T0(s+'Foot')),P.sole[s][1]+np.array(T0(s+'Toes'))]);q=q[q[:,2]<.03*H0];HEEL[s]=Vector((0,float(q[:,1].max()),float(q[:,2].min())))-ANK0[s]
SHORT=dict(GoblinShaman=.80,CaveTroll=.80,Minotaur=.85,LizardWarrior=.90).get(INFO['name'],.85) # stride
def shorter(G,k,l,h):
    """stride k, foot angles l, lift of the travelling foot h: big paws need more air than Dhira's small feet"""
    T,V,y0,roll,air=G;return(T,V*k,y0*k,[(a,b*l) for a,b in roll],[(a,(y*k,.095+(z-.095)*h,p_*l,q*l)) for a,(y,z,p_,q) in air])
PAW=INFO['paw'];WALK_=shorter(WALK,SHORT,.8 if PAW else .42,1.35 if PAW else 1.5);RUN_=shorter(RUN,SHORT*.72,.50 if PAW else .42,1.15 if PAW else 1.2)
@clip('Walk',34,True,1.0*SHORT)
def walk(t,f):
    a=2*pi*t;w,hy,hr,sh=G_;body(.026*w*cos(a-.9),0,-.052+.016*cos(2*a-2.2));trunk(3,sh*1.6*cos(a),2*w*cos(a-.9),(-2+1.2*cos(2*a),-sh*.8*cos(a),-1.5*cos(a-.9)),-hy*cos(a),-hr*.7*cos(a-.9),1);steps(t,WALK_);s=cos(a+.15)
    if KIND=='club':limb_('Left',-19*s+3,3,0,6+7*s*-1);limb_('Right',11*s+4,3,0,4+4*s,(3*sin(a),0,0));clear('Right')
    if KIND=='staff':
        q=(t+.25)%1;T_=.55;V=WALK_[1]*KL*T_;y=V*(.5-q/T_) if q<T_ else V*(-.5+ease((q-T_)/(1-T_)));staff(y,(0,0,0),.05*KL*sin(pi*(q-T_)/(1-T_)) if q>T_ else 0);limb_('Left',-20*s,3,0,8-6*s)
    if KIND=='spear':spear((0,.01*s,.015*sin(2*a)),4*s,2*sin(2*a))
    tail(3,13*sin(a),9,a)
@clip('Run',24,True,2.4*SHORT)
def run(t,f):
    a=2*pi*t;w,hy,hr,sh=G_;body(.016*w*cos(a-.7),-.02,-.060-.030*cos(2*a-1.35));trunk(9,sh*2.0*cos(a),2*w*cos(a-.7),(-9+2*cos(2*a),-sh*1.0*cos(a),0),-hy*1.4*cos(a),-hr*.7*cos(a-.7),4);steps(t,RUN_);s=cos(a+.1)
    if KIND=='club':limb_('Left',-34*s+10,6,0,24-10*s);limb_('Right',22*s+14,7,0,16+6*s,(10,0,0));clear('Right')
    if KIND=='staff':place('Right',(-.02,-.05*s,.20+.03*sin(2*a)),R3('X',24+5*s));limb_('Left',-34*s+6,6,0,26-10*s)
    if KIND=='spear':spear((-.03,-.02,.05+.02*sin(2*a)),6*s,-4+3*sin(2*a))
    tail(3+2*sin(2*a),9*sin(a),6,a)
def keys(f,*K):return keyed(full(list(K)),f)
N3=(0,0,0);REST=dict(b=(0,0,-.03),l=2,y=0,r=0,hd=N3,hy=0,hp=0,L=N3,R=N3,lp=0,rp=0)
def base(k):body(*k['b']);trunk(float(k['l']),float(k['y']),float(k['r']),k['hd'],float(k['hy']),0,float(k['hp']));step_feet(k)
def step_feet(k):
    d={}
    for s in 'LR':d[s]=np.array(k[s],float)
    feet(d['L'],d['R'],float(k['lp']),float(k['rp']))
def lifted(f,K,s):
    """height of a foot that is on its way: it is carried, never dragged"""
    a,b=K(f-.5),K(f+.5);return min(.10,max(0,float(np.hypot(*(np.array(b[s])-a[s])[:2]))-.002)*1.8)
def act_(K,f):
    k=K(f)
    for s in 'LR':k[s]=np.array(k[s],float)+[0,0,lifted(f,K,s)]
    base(k);return k
@clip('Strike',42,False)
def strike(t,f):
    """one blow with what he holds; it lands at frame 17"""
    if KIND=='club':
        K=lambda f:keys(f,(0,dict(REST,rf=0,ro=0,rb=0,rh=0,lf=0,lb=5,lo=2)),(11,dict(b=(-.02,.07,-.06),l=-9,y=-22,r=-4,hy=-12,hd=(4,24,0),rf=128,ro=16,rb=38,rh=-10,lf=28,lb=30,lo=10)),(14,dict(free=1,rf=112,rb=26)),
            (17,dict(b=(.01,-.13,-.17),l=20,y=16,r=2,hy=10,hd=(-14,-14,0),L=(0,-.26,0),rf=52,ro=4,rb=6,rh=-44,lf=-22,lb=12,lo=12)),(23,dict(b=(.01,-.13,-.18),l=22,rf=42,rh=-40)),(42,dict(REST,rf=0,ro=0,rb=0,rh=0,lf=0,lb=5,lo=2)))
        k=act_(K,f);limb_('Left',float(k['lf']),float(k['lo']),0,float(k['lb']));limb_('Right',float(k['rf']),float(k['ro']),0,float(k['rb']),(float(k['rh']),0,0));clear('Right')
    if KIND=='staff':
        K=lambda f:keys(f,(0,dict(REST,o=N3,p=0,lf=0,lb=6,lo=2)),(11,dict(b=(0,.05,0),l=-9,y=-14,hy=-6,hd=(-2,14,0),o=(-.03,.05,.42),p=-16,lf=60,lb=40,lo=16)),(14,dict(free=1,p=8)),(17,dict(b=(0,-.12,-.13),l=14,y=14,hy=8,hd=(-10,-12,0),L=(0,-.24,0),o=(.08,-.30,.20),p=48,lf=76,lb=4,lo=8)),(24,dict(p=52,lf=78)),(42,dict(REST,o=N3,p=0,lf=0,lb=6,lo=2)))
        k=act_(K,f);place('Right',k['o'],R3('Z',0)@R3('X',float(k['p'])),1.);limb_('Left',float(k['lf']),float(k['lo']),0,float(k['lb']))
    if KIND=='spear':
        K=lambda f:keys(f,(0,dict(REST,o=N3,w=0,p=0)),(11,dict(b=(0,.09,-.07),l=-3,y=-26,hy=-22,hd=(2,46,0),o=(-.06,.10,.02),w=-26,p=0)),(17,dict(b=(0,-.18,-.16),l=9,y=-26,hy=-16,hd=(-4,40,0),L=(0,-.36,0),o=(-.02,-.20,.06),w=-34,p=0)),(23,dict(b=(0,-.17,-.16))),(42,dict(REST,o=N3,w=0,p=0)))
        k=act_(K,f);spear(k['o'],float(k['w']),float(k['p']))
    tail(-4+6*sin(f*.2),10*sin(f*.15),6,f*.25)
def arms_free(l,r,up=0.):
    """loose arms in degrees forward: left, right"""
    if KIND=='spear':spear((0,0,up),0,0)
    elif KIND=='staff':limb_('Left',l,10*abs(l)/60,0,12+abs(l)*.4)
    else:limb_('Left',l,10*abs(l)/60,0,8+abs(l)*.4);limb_('Right',r,8*abs(r)/60,0,6+abs(r)*.25);clear('Right')
@clip('Hit',20,False)
def hit(t,f):
    K=lambda f:keys(f,(0,dict(REST,q=0)),(4,dict(b=(-.01,.10,-.05),l=-13,y=-16,r=5,hy=-9,hd=(15,14,-6),q=1)),(9,dict(b=(-.01,.11,-.08),R=(0,.20,0),q=.6)),(20,dict(REST,q=0)));k=act_(K,f);q=float(k['q'])
    if KIND=='staff':staff(-.05*q,(0,.06*q,0))
    arms_free(34*q,24*q,.05*q);tail(-10*q,12*q,5,f*.3)
@clip('Yield',75,False)
def yield_(t,f):
    """beaten: a step back, the weapon sinks, he goes down low, head bowed, one hand held out open. Holds the last frame"""
    K=lambda f:keys(f,(0,dict(REST,u=0,v=0)),(12,dict(b=(0,.08,-.05),l=-6,hd=(6,8,0),u=.2,v=.7)),(28,dict(b=(0,.16,-.12),l=2,hd=(2,0,0),R=(0,.34,0),rp=10,v=1,u=.5)),(52,dict(b=(0,.10,-.30),l=16,hp=6,hd=(14,0,0),rp=38,u=1,v=.6)),(75,dict(b=(0,.10,-.33),l=20,hp=8,hd=(20,0,0),rp=42,u=1,v=.5)));k=act_(K,f);u,v=float(k['u']),float(k['v'])
    if KIND=='staff':staff(.10*KL*u,(0,0,0));limb_('Left',52*v,6,0,34*v)
    if KIND=='club':limb_('Left',46*v,8*v,0,34*v);clear('Left');limb_('Right',10*u,5*u,0,4*u,(0,0,0));clear('Right')
    if KIND=='spear':spear((0,-.04*u,-.10*u),0,10*u)
    tail(8*u,4,3,f*.1)
def laid(k,f):
    """hips turned back by hp degrees, trunk never below the ground"""
    z=T0('Hips').z;hp=float(k['hp']);b=np.array(k['b'],float);P.hips(*b);trunk(float(k['l']),float(k['y']),float(k['r']),k['hd'],0,0,hp);d=low(TRUNK);P.hips(b[0],b[1],b[2]+max(0,-d/KL+.004) if float(k['g'])<.5 else b[2]-d/KL+.004)
@clip('KnockBack',50,False)
def knock(t,f):
    """a heavy blow lifts him off his feet and throws him on his back; the last frame lies on the ground"""
    K=lambda f:keys(f,(0,dict(REST,g=0,q=0,c=0)),(4,dict(b=(0,.16,.02),l=-10,hp=-14,hd=(18,0,0),L=(0,-.10,.08),R=(0,-.02,.05),lp=-14,rp=-10,q=.7,c=.6)),(10,dict(free=1,b=(0,.62,.06),hp=-42,L=(0,.12,.34),R=(0,.22,.26),lp=-40,rp=-34)),(17,dict(b=(0,1.10,-.50),l=8,hp=-74,hd=(24,0,0),L=(0,.52,.30),R=(0,.62,.20),lp=-34,rp=-26,q=1,c=1)),(23,dict(free=1,b=(0,1.24,-.62),hp=-79,l=4,L=(0,.66,.10),R=(0,.74,.05))),(30,dict(b=(0,1.30,-.66),hp=-82,l=0,hd=(10,6,0),L=(0,.70,0),R=(0,.78,0),lp=0,rp=0,q=.6)),(50,dict(hd=(4,14,0),q=.45)));k=K(f);k['g']=0;laid(k,f);step_feet(k);q=float(k['q'])
    if KIND=='spear':spear((0,0,.10*q),0,0)
    else:
        limb_('Left',38*q,26*q,0,22*q);clear('Left')
        if KIND=='staff':limb_('Right',20*q,26*q,0,-6*q,(-30*q,0,10*q))
        else:limb_('Right',34*q,24*q,0,10*q)
        clear('Right')
    tail(4,8,3,f*.1)
if INFO['quad']:exec(compile(open(os.path.dirname(os.path.abspath(A[2]))+'/moves_beast.py').read(),'moves_beast.py','exec'))
elif INFO['kind']!='none':exec(compile(open(os.path.dirname(os.path.abspath(A[2]))+'/moves_pro.py').read(),'moves_pro.py','exec'))
