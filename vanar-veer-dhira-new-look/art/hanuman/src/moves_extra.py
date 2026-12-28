# moves_extra.py: how Hanuman ji carries the gada, and his bow. Runs inside kit/moves.py and may use everything there.
GN='RightHandProp';_K=P.ka
_tail=P.tail
def calm(bend=0,sway=0,wave=0,ph=0,lift=0):_tail(bend*.25-.8,sway*.30-1.2,wave*.45,ph,lift) # the raised tail stays high and moves slowly
P.tail=calm
def shoulder():
    """where the gada rests: top of his right shoulder, in the world"""
    C=P.mat('RightShoulder')@P.rest['RightShoulder'].inverted();S=P.J['SH'];return C@Vector((-S[0]+.035*_K,S[1]+.030*_K,S[2]+.118*_K))
def carry(sway=0):
    """gada on the right shoulder, held low on the shaft, elbow relaxed"""
    a=shoulder();c=a+Vector((-.030*_K,(-.300+.012*sway)*_K,-.215*_K));P.grip('Right',c,(a-c).normalized(),(.75,.35,.35),(-.75,.45,-.75),raw=True)
def hold_right(how,s=0,br=0):carry(s if how!='stand' else .25*br)
def frame_at(c,up,front):y=Vector(up).normalized();x=Vector(front);x=(x-y*x.dot(y)).normalized();return Matrix((x,y,x.cross(y))).transposed(),Vector(c)
def crook():
    """standing with joined palms: the gada leans in the bend of his right arm, head beside the shoulder"""
    C=P.mat('UpperChest')@P.rest['UpperChest'].inverted();S=Vector(P.J['SH']);R=C.to_3x3();return frame_at(C@Vector((-S.x-.030*_K,S.y-.150*_K,S.z-.36*_K)),R@Vector((-.16,.10,1)),R@Vector((1,-.2,0)))
def place(w,goal):
    """blend the gada from the hand (0) to another resting place (1)"""
    M=P.carry(GN);R,c=goal;q=M.to_3x3().to_quaternion().slerp(R.to_quaternion(),w).to_matrix();p=M.to_translation().lerp(c,w)+Vector((-.07,-.06,0))*_K*sin(pi*w);P.loc[GN]=p-M.to_translation();P.fixed[GN]=q;P.M={}
up_=lambda f,a,b:ease((f-a)/(b-a))
def palms(u,low=0):
    """palms joined before the chest, u 0..1 from hanging arms (left) and the carried gada (right)"""
    M=P.mat('Chest')@P.rest['Chest'].inverted();R=M.to_3x3();S=Vector(P.J['SH']);h=P.ka;out={}
    for side in('Left','Right'):
        x=X(side);n=side+'Hand';pn=(P.rest[side+'HandProp'].to_translation()-P.rest[n].to_translation()).dot(P.rest[n].to_3x3()@Vector((0,0,1)));w1=M@Vector((x*max(pn*.55,.012*h),S.y-.250*h-P.J.get('chest_out',0),S.z-(.150+low)*h))
        if side=='Left':w0=P.fh(side,(.262*x,-.035,.545));f0,p0,e0=Vector((.10*x,-.22,-1)),Vector((-.85*x,.45,0)),Vector((.5*x,.9,0))
        else:carry(0);m=P.mat(n);w0=m.to_translation();f0,p0,e0=m.to_3x3()@Vector((0,1,0)),m.to_3x3()@Vector((0,0,1)),Vector((-.75,.45,-.75))
        P.hand(side,w0.lerp(w1,u)+Vector((.08*x,-.07,0))*h*sin(pi*u),f0.lerp(R@Vector((0,-.38,1)),u),p0.lerp(R@Vector((-x,0,0)),u),e0.lerp(R@Vector((1*x,.12,-.55)),u),raw=True)
        P.fist(side,(.28 if side=='Left' else 1.0)*(1-u),3*(1-u),.2*(1-u))
@clip('Namaste',100,False)
def namaste_g(t,f):
    """palms joined, a slow bow of the head to those he greets, and back"""
    K=full([(0,dict(STAND,u=0,ey=0)),(28,dict(u=1,hd=(2,0,0),ey=0)),(48,dict(sp=(8,0,0),ch=(7,0,0),hd=(20,0,0),h=(0,.02,-.025),ey=1)),(64,dict(ey=1)),(80,dict(sp=(2,0,0),ch=(0,0,0),hd=(-2,0,0),h=(0,0,-.02),u=1,ey=0)),(100,dict(u=0))]);k=stage(K,f);palms(ease(float(k['u'])))
    place(up_(f,2,20)*(1-up_(f,82,98)),crook());P.tail(4,3*sin(f*.07),4,f*.1);P.face(BlinkLeft=float(k['ey']),BlinkRight=float(k['ey']),Smile=.06)
@clip('Kneel',110,False)
def kneel(t,f):
    """down on the left knee, the gada set upright beside him, palms joined, head bowed. Holds the last frame"""
    low=-(P.J['KN'][2]-.062*_K)/P.kl # the thigh stands on the knee
    K=full([(0,dict(STAND,u=0,ey=0)),(16,dict(h=(0,0,-.03),rf=(-.115,-.20,.095),rp=0)),(44,dict(h=(-.005,-.055,low),rf=(-.125,-.335,.095),lf=(.105,.315,.115),lp=62,ly=4,ry=-8,sp=(6,0,0),ch=(3,0,0),hd=(4,0,0))),(52,dict(u=0)),(78,dict(u=1,hd=(6,0,0),ey=0)),(100,dict(sp=(11,0,0),ch=(9,0,0),hd=(24,0,0),ey=1)),(110,dict(ey=1))]);k=stage(K,f)
    palms(ease(float(k['u'])),.01);S=shoulder();foot=Vector((S.x-.115*_K,S.y-.10*_K,0));top=S+Vector((-.105*_K,-.035*_K,-.06*_K));ax=(top-Vector((foot.x,foot.y,0))).normalized();place(up_(f,34,56),frame_at(foot.xy.to_3d()+ax*.407,ax,(1,-.2,0)))
    P.tail(6,4*sin(f*.05)*(1-up_(f,90,110)),4,f*.05*(1-0));P.face(BlinkLeft=float(k['ey']),BlinkRight=float(k['ey']),Smile=.04)
