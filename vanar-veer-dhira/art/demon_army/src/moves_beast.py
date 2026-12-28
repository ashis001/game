# moves_beast.py: movements of the four-legged ones, run at the end of moves_army.py (which gives skin, part, low, keys). Front legs use the arm bones: UpperArm, LowerArm, Hand, Fingers.
LEG={}
for s in('Left','Right'):
    for q,(u,l,f,t_) in dict(H=('UpperLeg','LowerLeg','Foot','Toes'),F=('UpperArm','LowerArm','Hand','Fingers')).items():
        A0,B0=T0(s+f),T0(s+t_);LEG[q+s[0]]=dict(u=s+u,l=s+l,f=s+f,t=s+t_,ank=A0,ball=B0,arm=B0-A0,pole=bendway(s,u,l,f),skin=part(s+t_,s+f,share=.6),side=s,front=q=='F')
def paw(n,off=(0,0,0),lift=0,toe=None,world=True):
    """one leg. off: the ball of the paw away from its place (metres); lift: degrees the heel comes up over it; toe: angle of the paw itself, 0 = flat on the ground"""
    g=LEG[n];F=R3('X',lift);T_=R3('X',toe or 0);b=g['ball']+Vector(off);k=chest('UpperChest' if g['front'] else 'Hips').to_3x3()
    for _ in range(3):
        a=b-F@g['arm'];pole=(k@g['pole']).lerp(g['pole'],.5);P.limb(g['u'],g['l'],a,pole);P.fixed[g['f']]=F@R0[g['f']].to_3x3();P.fixed[g['t']]=T_@R0[g['t']].to_3x3();P.M={};z=low(g['skin'])
        if z>=-1e-4 and not(toe in(None,0) and off[2]<1e-6 and z>1e-4):break
        b=b-Vector((0,0,z))
def back(pitch=0,yaw=0,roll=0,bow=0,side=0,head=(0,0,0),neck=(0,0,0)):
    """trunk: pitch + front down; bow + bends the back up in the middle; side bends it like a snake"""
    P.turn('Hips',pitch-bow*.5,yaw,roll);P.turn('Spine',bow*.35,side*.35);P.turn('Chest',bow*.35,side*.35);P.turn('UpperChest',bow*.3,side*.3);P.turn('Neck',*neck);P.turn('Head',*head)
def jaw(o):P.turn('Jaw',o)
def wings(up=0,out=0,fold=0,sweep=0):
    if 'LeftWing1' not in R0:return
    for s in('Left','Right'):x=X(s);P.turn(s+'Wing1',sweep,0,-x*out);P.turn(s+'Wing2',0,x*fold*.4,-x*fold);P.turn(s+'Wing3',0,0,-x*fold*.6-x*up)
LF_=INFO['kind']=='hound';SC=H0 # step lengths are shares of the height
TOE=1. if LF_ else .42 # long paws hang down less while they swing
def going(t,st,T,V,ph,lift,push,rise=1.):
    """four legs. T: share of the time on the ground, V: way per round (metres); in the air the paw swings forward in an arc"""
    for n,p in ph.items():
        q=(t+p)%1;g=LEG[n];D=V*T
        if q<=T:y=-D/2+V*q;e=ss_(q/T,.62,1);paw(n,(0,y,0),push*e,0)
        else:
            u=(q-T)/(1-T);w=ease(u);h=sin(pi*min(1,u*1.06)**.8);y=D/2-D*w+(.10*D*sin(pi*u) if u<.5 else 0);paw(n,(0,y,lift*max(0,h)*(1. if g['front'] else rise)),push*(1-w)*1.1,TOE*(60*sin(pi*u)**.8*(1-u) if not g['front'] else 70*sin(pi*u)**.8*(1-u*.8)))
def ss_(x,a,b):x=max(0,min(1,(x-a)/(b-a)));return x*x*(3-2*x)
PHW=dict(HL=0,FL=.75,HR=.5,FR=.25)
@clip('Idle',120,True)
def idle(t,f):
    a=2*pi*t;br=sin(a*2);sw=sin(a);P.hips(.010*sw*SC/KL,0,(-.010-.006*br)*SC/KL);back(-.8*br,0,.6*sw,1.2*br,1.5*sin(a-.5),(1.5*br+2*sin(a-1),7*sin(a-.8),2*sin(a-.4)),(-1.5*br,6*sin(a-.5),0));jaw(-4+3*br);wings(2*br,2*br+1.5,1.5*br)
    for n in LEG:paw(n)
    P.tail(3+3*sin(a),10*sin(a),6,a*2)
WV,RV=(.62*SC,1.75*SC) if LF_ else (.42*SC,1.05*SC)
@clip('Walk',34 if LF_ else 36,True,1.)
def walk(t,f):
    a=2*pi*t;P.hips(.012*SC/KL*sin(a+.4),0,(-.028+.008*cos(2*a))*SC/KL);back(1.2*cos(2*a+.6),3.5*sin(a+.3),2.0*sin(a+.4),0,-7*sin(a+.3),(2*cos(2*a+1),2*sin(a),0),(3+2.5*cos(2*a+.3),2.5*sin(a+.3),0));jaw(-3)
    for s,p in(('Left',.75),('Right',.25)):P.turn(s+'Shoulder',9*cos(2*pi*(t+p)-.35*pi))
    going(t,0,.64,WV,PHW,.085*SC if LF_ else .115*SC,34 if LF_ else 24);wings(2*cos(2*a),3+2*cos(2*a),1);P.tail(4,12*sin(a),8,a)
PHR=dict(HL=0,HR=.90,FL=.52,FR=.42) if LF_ else dict(HL=0,HR=.94,FL=.50,FR=.44)
@clip('Run',17 if LF_ else 22,True,4.2 if LF_ else 2.4)
def run(t,f):
    """a gallop: the back closes and opens, hind legs reach under the body"""
    a=2*pi*t;c=cos(a+.35);P.hips(0,0,(-.035+.045*cos(a*1-1.9))*SC/KL);back((5 if LF_ else 4)*sin(a+.2),0,1.5*sin(a),(13 if LF_ else 8)*c,0,(-3+4*sin(a+.4),0,0),(-3-6*sin(a+.1),0,0));jaw(4+3*sin(a))
    for s,p in(('Left',.52),('Right',.42)):P.turn(s+'Shoulder',15*cos(2*pi*(t+p)-.2*pi))
    going(t,0,.28 if LF_ else .34,RV,PHR,.17*SC if LF_ else .16*SC,46 if LF_ else 30,.9);wings(4*sin(a),8+6*sin(a),4*sin(a));P.tail(-14 if LF_ else -4,5*sin(a),12,a)
B0_=dict(b=(0,0,-.012),pi=0,ya=0,ro=0,bo=0,si=0,hd=N3,nk=N3,j=0,w=0,HL=N3,HR=N3,FL=N3,FR=N3,hl=0,fl=0,ht=0,ft=0,tb=4)
HEADS=part('Head','Neck','Jaw',share=.8);BELLY=part('Hips','Spine','Chest','UpperChest',share=.9)
def chin_up(k):
    """belly and chin rest on the ground, never in it"""
    d=low(BELLY)
    if d<.004:P.hips(*(np.array(k['b'],float)*SC/KL+[0,0,(.004-d)/KL]))
    n=np.array(k['nk'],float)
    for _ in range(6):
        d=low(HEADS)
        if d>=.008:break
        n[0]-=math.degrees((.012-d)/(.45*SC));P.turn('Neck',*n)
def beast(K,f):
    k=K(f);P.hips(*(np.array(k['b'],float)*SC/KL));back(float(k['pi']),float(k['ya']),float(k['ro']),float(k['bo']),float(k['si']),k['hd'],k['nk']);jaw(float(k['j']));chin_up(k);w=float(k['w']);wings(.25*w,w,.45*w)
    a,b=K(f-.5),K(f+.5)
    for n in LEG:o=np.array(k[n],float);d=float(np.hypot(*(np.array(b[n])-a[n])[:2]));z=min(.06,max(0,d-.002)*1.6) if o[2]<.005 else 0;q=n[0].lower();paw(n,Vector((o+[0,0,z])*SC),float(k[q+'l']),float(k[q+'t']))
    P.tail(float(k['tb']),8*sin(f*.15),6,f*.25);return k
@clip('Pounce',44,False)
def pounce(t,f):
    """crouch, leap with the front claws out, land. The body stays over its place: the game carries it forward from frame 11 to 25"""
    beast(lambda f:keys(f,(0,B0_),(9,dict(b=(0,.10,-.17),pi=5,bo=6,hd=(-8,0,0),nk=(4,0,0),j=-4,w=6,hl=14,tb=-6)),(14,dict(free=1,b=(0,-.02,.10),pi=-15)),(18,dict(b=(0,-.06,.34),pi=-10,bo=-10,hd=(-4,0,0),nk=(-6,0,0),j=14,w=34,FL=(.0,-.26,.52),FR=(0,-.22,.46),HL=(0,.20,.16),HR=(0,.24,.14),hl=40,ht=50,fl=-10,ft=-16,tb=10)),(25,dict(b=(0,-.05,.05),pi=11,bo=6,hd=(-10,0,0),nk=(-4,0,0),j=16,w=20,FL=(0,-.12,0),FR=(0,-.08,0),HL=(0,-.04,.20),HR=(0,.0,.18),fl=0,ft=0,hl=20,ht=30)),(30,dict(b=(0,-.06,-.13),pi=5,bo=8,hd=(4,0,0),nk=(6,0,0),j=-6,w=8,HL=(0,-.02,0),HR=(0,.0,0),hl=0,ht=0)),(44,B0_)),f)
@clip('Bite',34,False)
def bite(t,f):
    """coils back on its hind legs, shoots the neck forward, tears once to the side"""
    beast(lambda f:keys(f,(0,B0_),(10,dict(b=(0,.16,-.10),pi=-5,bo=8,hd=(10,0,0),nk=(-16,0,0),j=2,w=14,FL=(0,.02,0),HL=(0,.04,0),tb=-8)),(13,dict(j=22)),(16,dict(b=(0,-.20,-.05),pi=7,bo=-8,hd=(-12,0,0),nk=(12,0,0),j=26,w=26,FL=(0,-.26,0),FR=(0,-.10,0),HL=(0,.0,0),hl=16,tb=10)),(18,dict(j=-8,hd=(4,0,0))),(21,dict(ya=8,ro=9,si=14,hd=(6,22,16),nk=(8,16,0))),(24,dict(ya=-7,ro=-8,si=-14,hd=(6,-22,-16),nk=(6,-16,0))),(34,B0_)),f)
@clip('Claw',46,False)
def claw(t,f):
    """rears up and rakes with one front paw, then with the other"""
    beast(lambda f:keys(f,(0,B0_),(6,dict(b=(0,.06,-.10),pi=5,bo=6,nk=(6,0,0),w=8)),(13,dict(b=(0,.06,.06),pi=-30,ya=-10,bo=-4,hd=(12,0,0),nk=(16,0,0),j=16,w=34,FR=(-.16,-.10,.62),FL=(.04,-.16,.34),fr=0,fl=-20,ft=-24,HL=(0,.02,0),tb=-10)),(18,dict(b=(.02,-.12,.03),pi=-20,ya=14,ro=-8,si=8,hd=(4,-10,0),FR=(.14,-.42,.24),FL=(.12,-.06,.44))),(21,dict(FR=(.16,-.24,.06),FL=(.18,-.08,.60))),(26,dict(b=(-.02,-.16,-.02),pi=-8,ya=-14,ro=8,si=-8,hd=(4,12,0),FL=(-.12,-.44,.16),FR=(.02,-.20,0),j=20)),(31,dict(b=(0,-.14,-.10),pi=6,ya=-6,FL=(-.02,-.20,0),FR=(0,-.14,0),fl=0,ft=0,w=8,j=0)),(46,B0_)),f)
@clip('Hit',20,False)
def hit(t,f):beast(lambda f:keys(f,(0,B0_),(4,dict(b=(.02,.07,-.045),pi=-4,ya=-7,ro=6,bo=9,si=16,hd=(10,18,10),nk=(-10,14,0),j=14,w=18,tb=-10)),(9,dict(b=(.02,.08,-.07),HR=(0,.09,0),hd=(4,8,4),w=8)),(20,B0_)),f)
@clip('Yield',75,False)
def yield_(t,f):
    """beaten: backs off, goes down on its belly, chin near the ground. Holds the last frame"""
    dn=-.40 if LF_ else -.27;beast(lambda f:keys(f,(0,B0_),(12,dict(b=(0,.08,-.06),pi=2,bo=5,hd=(6,0,0),nk=(4,0,0),j=-6,HL=(0,.06,0),FR=(0,.08,0),tb=-8)),(34,dict(b=(0,.08,dn*.45),pi=11,bo=2,hd=(-4,0,0),nk=(8,0,0),FL=(0,-.10,0),FR=(0,-.10,0),HL=(.03,.0,0),HR=(-.03,.0,0),tb=-14)),(58,dict(b=(0,.06,dn*.96),pi=3,bo=0,FL=(.02,-.20,0),FR=(-.02,-.16,0),hd=(-8,6,0),nk=(16,4,0),w=4 if LF_ else 30)),(75,dict(b=(0,.06,dn),hd=(-6,8,3),nk=(19,5,0)))),f)
if 'LeftWing1' in R0:
    @clip('Fly',36,True,1.5)
    def fly(t,f):
        """hangs in the air on beating wings, feet about 0.6 m over the ground"""
        a=2*pi*t;b=sin(a);P.hips(0,0,(.40-.045*sin(a-.9))*SC/KL);back(-9+2*sin(a-.8),0,0,-4+2*b,0,(3-2*b,0,0),(4-2*b,0,0));jaw(3)
        for n,(y,z,q) in dict(HL=(.12,.30,0),HR=(.16,.27,.5),FL=(-.02,.36,.2),FR=(.05,.40,.7)).items():w=sin(a+q);paw(n,Vector((0,y,z+.035*w-.045*sin(a-.9)))*SC,34 if n[0]=='H' else 20,44 if n[0]=='H' else 52)
        for s in('Left','Right'):x=X(s);P.turn(s+'Wing1',-6+4*cos(a),0,-x*(38+34*b));P.turn(s+'Wing2',0,x*8,-x*(26+20*sin(a-.8)));P.turn(s+'Wing3',0,0,-x*(18+16*sin(a-1.4)))
        P.tail(8,8*b,8,a)
