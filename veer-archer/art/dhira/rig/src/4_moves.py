# Step 4: first movements. Blender -b <work>/3_rigged.blend -P 4_moves.py -- <work folder> [clip,clip]
import bpy,sys,os,math,json,numpy as np
from mathutils import Vector,Matrix,Quaternion
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pose import *
A=sys.argv[sys.argv.index('--')+1:];W=A[0];ONLY=A[1].split(',') if len(A)>1 else None
arm=bpy.data.objects['Dhira'];face=bpy.data.objects['Dhira_Face'];staff=bpy.data.objects['Dhira_Staff'];P=Pose(arm);FPS=30;scene=bpy.context.scene;scene.render.fps=FPS
sin,cos,pi=math.sin,math.cos,math.pi
def ease(t):t=max(0,min(1,t));return t*t*(3-2*t)
def cyc(keys,t): # smooth looped curve through (phase, values)
    n=len(keys);k=[(a,np.array(b,float)) for a,b in keys];t%=1
    i=max([j for j in range(n) if k[j][0]<=t],default=n-1);g=lambda j:(k[j%n][0]+j//n,k[j%n][1]);T=t if k[i][0]<=t else t+1
    (t0,a),(t1,b),(t2,c),(t3,d)=g(i-1),g(i),g(i+1),g(i+2);h=t2-t1;u=(T-t1)/h;m1=(c-a)/(t2-t0)*h;m2=(d-b)/(t3-t1)*h
    return (2*u**3-3*u*u+1)*b+(u**3-2*u*u+u)*m1+(-2*u**3+3*u*u)*c+(u**3-u*u)*m2
def keyed(keys,f): # one-off curve through (frame, dict); values keep going smoothly, flat at the ends
    out={}
    for n in keys[0][1]:
        ks=[k for k in keys if n in k[1]];F=[k[0] for k in ks];i=max([j for j in range(len(F)) if F[j]<=f],default=0);i=min(i,len(F)-2);u=(f-F[i])/(F[i+1]-F[i]);u=max(0,min(1,u))
        v=[np.array(k[1][n],float) for k in ks];h=F[i+1]-F[i];b,c=v[i],v[i+1]
        def slope(j):
            if j in(0,len(F)-1):return 0*b
            l,r=(v[j]-v[j-1])/(F[j]-F[j-1]),(v[j+1]-v[j])/(F[j+1]-F[j]);return np.where(l*r>0,2*l*r/(l+r+1e-12*np.sign(l+r+1e-30)),0)
        m1,m2=slope(i)*h,slope(i+1)*h;out[n]=(2*u**3-3*u*u+1)*b+(u**3-2*u*u+u)*m1+(-2*u**3+3*u*u)*c+(u**3-u*u)*m2
    return out
def full(keys): # a key holds whatever it leaves out; a key marked free=1 leaves those values to flow past it
    r=[];last={}
    for f,d in keys:
        if d.get('free'):r.append((f,{k:v for k,v in d.items() if k!='free'}));last.update(r[-1][1]);continue
        last={**last,**d};r.append((f,dict(last)))
    return r
# ---------- cloth, tail and hair that follow with weight
class Chain:
    def __init__(s,names,stiff,grav,drag,wind=1,rad=0,box=None):s.box=box;s.n=names;s.k=stiff;s.g=grav;s.drag=drag;s.wind=wind;s.rad=rad;s.p=None
    def target(s): # where the chain would be if it were rigid
        q=[P.carry(s.n[0]).to_translation()];out=[]
        for n in s.n:m=P.mat(n);out.append(m.to_translation());last=m@Vector((0,P.len[n],0))
        return out+[last]
    def step(s,dt,wind,solids):
        T=s.target()
        if s.p is None:s.p=[v.copy() for v in T];s.v=[Vector() for _ in T];s.T=[v.copy() for v in T]
        sub=4;h=dt/sub
        for q in range(sub):
            R=[a.lerp(b,(q+1)/sub) for a,b in zip(s.T,T)];s.p[0]=R[0].copy()
            for i in range(1,len(s.p)):
                a=Vector((0,0,-s.g))+(wind*s.wind-s.v[i])*s.drag+(R[i]-s.p[i])*s.k;s.v[i]+=a*h;old=s.p[i].copy();x=old+s.v[i]*h
                d=x-s.p[i-1];x=s.p[i-1]+d*(P.len[s.n[i-1]]/max(d.length,1e-6))
                for a0,b0,r in solids:
                    if not s.rad:break
                    ab=b0-a0;t=max(0,min(1,(x-a0).dot(ab)/ab.dot(ab)));c=a0+ab*t;e=x-c
                    if e.length<r+s.rad:x=c+e.normalized()*(r+s.rad)
                if s.box: # keep the cloth on its own side of the body: (bone, limits as a function of rest-space place and how far down the chain)
                    b,lim=s.box;m=P.mat(b)@P.rest[b].inverted();r=m.inverted()@x;x=m@Vector(lim(r,i/(len(s.p)-1)))
                s.p[i]=x;s.v[i]=(x-old)/h*.995
        s.T=T
    def apply(s):
        for i,n in enumerate(s.n):
            m=P.carry(n).to_3x3();y=(m@Vector((0,1,0))).normalized();d=(s.p[i+1]-P.carry(n).to_translation()).normalized();P.fixed[n]=y.rotation_difference(d).to_matrix()@m;P.M={}
names=lambda n,k:[n+str(i+1) for i in range(k)]
cl=lambda v,a,b:max(a,min(b,v))
behind=('UpperChest',lambda r,k:(cl(r.x,-.10,.30),max(r.y,.115+.03*k),r.z)) # scarf tails stay behind the back
front=('Hips',lambda r,k:(cl(r.x,-.05*k,.05*k),min(r.y,-.105-.012*k),r.z));back=('Hips',lambda r,k:(cl(r.x,-.05*k,.05*k),max(r.y,.115+.01*k),r.z));sash=('Hips',lambda r,k:(cl(r.x,.07,.20),min(r.y,-.085-.03*k),r.z))
def chains():return [Chain(names('ScarfA',4),16,6,2.6,1,.012,behind),Chain(names('ScarfB',4),16,6,2.6,1,.012,behind),Chain(names('SashA',2),40,8,3,.6,.008,sash),Chain(names('SashB',2),40,8,3,.6,.008,sash),Chain(names('FrontCloth',3),55,9,4.5,.5,.016,front),Chain(names('BackCloth',2),45,9,4,.5,.012,back),Chain(names('Tail',10),150,2,5,.35),Chain(['HairTop'],420,0,9,.5),Chain(['LeftEar'],900,0,12,.3),Chain(['RightEar'],900,0,12,.3)]
def solids():
    s=[]
    for n,r in(('LeftUpperLeg',.074),('RightUpperLeg',.074),('LeftLowerLeg',.055),('RightLowerLeg',.055),('Chest',.085),('Spine',.088),('Hips',.09)):m=P.mat(n);a=m.to_translation();s.append((a,m@Vector((0,P.len[n],0)),r))
    return s
CLIPS={}
def clip(name,frames,loop,speed=0,shake=False):
    def deco(fn):CLIPS[name]=(frames,loop,speed,fn);return fn
    return deco
def make(name):
    N,loop,speed,fn=CLIPS[name];act=bpy.data.actions.new(name);kact=bpy.data.actions.new(name+'_face');act.use_fake_user=kact.use_fake_user=True
    arm.animation_data_create();arm.animation_data.action=act;sk=face.data.shape_keys;sk.animation_data_create();sk.animation_data.action=kact
    ch=chains();P.last={};wind=Vector((0,speed,0));pre=N*3 if loop else 25
    for g in range(-pre,N+1):
        f=g%N if loop else max(0,g);P.reset();P.curl_={};fn(f/N if loop else f,f)
        S=solids()
        for c in ch:c.step(1/FPS,wind+Vector((.12*sin(g*.21),.10*sin(g*.13+1),0)),S if c.rad else [])
        for c in ch:c.apply()
        if g>=0:P.write(g)
    if loop: # last frame is exactly the first one
        for a in(act,kact):
            for fc in curves(a):
                fc.keyframe_points[-1].co.y=fc.keyframe_points[0].co.y;fc.update()
        # spread what little is left between start and end over the loop
    for o,a in((arm,act),(sk,kact)):
        t=o.animation_data.nla_tracks.new();t.name=name;st=t.strips.new(name,0,a);st.name=name;t.mute=True;o.animation_data.action=None
    print('A',name,'frames',N,flush=True)
def curves(a):
    if hasattr(a,'fcurves') and len(getattr(a,'fcurves')):return list(a.fcurves)
    return [f for l in a.layers for s in l.strips for b in s.channelbags for f in b.fcurves]
ANK=Vector((0,0,0))
def blink(f,at): # quick close, slower open
    k=0
    for a in at:
        d=f-a
        if 0<=d<=7:k=max(k,[.55,1,1,.8,.5,.25,.08,0][int(d)])
    return dict(BlinkLeft=k,BlinkRight=k)
def carry_staff(c,axis,palm=(1,0,0),elbow=(-.5,.8,-.2)):P.grip('Right',c,axis,palm,elbow)
# ---------- standing
@clip('Idle',120,True)
def idle(t,f):
    a=2*pi*t;br=sin(a*2);sw=sin(a)
    P.loc['Hips']=(.012+.007*sw,.006,-.016-.003*br);P.turn('Hips',0,-6,1.5*sw);P.turn('Spine',2+.6*br,4,-1.2*sw);P.turn('Chest',-1-1.6*br,5,-.6*sw);P.turn('UpperChest',-1.2*br,0,0)
    lk=sin(a-.7);P.turn('Neck',2,6*lk,0);P.turn('Head',-2+1.2*sin(a*2-.8),11*lk,2.5*sin(a-.3))
    P.turn('LeftEye',0,6*sin(a-.4));P.turn('RightEye',0,6*sin(a-.4))
    P.foot('Left',(.135,-.05,.095),yaw=16);P.foot('Right',(-.115,.045,.095),yaw=-20)
    P.turn('LeftShoulder',0,0,-2*br);P.turn('RightShoulder',0,0,2*br)
    carry_staff((-.275,-.165,.775),(-.06,-.10,1),(.55,-.8,0),(-.7,.6,-.6))
    P.hand('Left',(.262+.004*sw,-.035-.006*br,.545),(.10,-.22,-1),(-.85,.45,0),(.5,.9,0));P.fist('Left',.28+.04*br,3,.2)
    P.tail(4+5*sin(a),8*sin(a),5,a*2);P.face(**blink(f,(34,96)),Smile=.12+.08*sin(a))
AN={s:P.rest[s+'Foot'].to_translation() for s in('Left','Right')};BALL={s:P.rest[s+'Toes'].to_translation()-AN[s] for s in AN};HEEL={s:Vector((0,max(P.sole[s][0][:,1]),min(P.sole[s][0][:,2]))) for s in AN}
def gait(t,G,side,x,yaw):
    """While the foot is down it rolls heel, flat, ball and travels back at one steady speed, so it cannot slide."""
    t%=1;T,V,y0,roll,air=G
    def down(q):
        p=float(np.interp(q,[r[0] for r in roll],[r[1] for r in roll]));v=(HEEL if p<0 else BALL)[side];r=R3('X',p)@v;return y0+V*q+v.y-r.y,.095,p,max(p,0)
    if t<=T:y,z,p,k=down(t);P.foot(side,(x,y,z),pitch=p,yaw=yaw,toes=k,plant=True);return
    def foot0(q):y,z,p,k=down(q);P.foot(side,(x,y,z),pitch=p,yaw=yaw,toes=k,plant=True);return(y,P.head(side+'Foot').z,p,k)
    if (side,V) not in PATH:PATH[side,V]=[(q,foot0(q)) for q in(0,T*.5,T*.9,T)]+air
    y,z,p,k=cyc(PATH[side,V],t);P.foot(side,(x,y,z),pitch=p,yaw=yaw,toes=k)
PATH={}
WALK=(.60,.80,-.205,[(0,-17),(.08,0),(.36,0),(.48,18),(.60,46)],[(.72,(.135,.205,42,12)),(.86,(-.10,.155,6,0)),(.95,(-.205,.125,-14,0))])
@clip('Walk',30,True,1.1)
def walk(t,f):
    a=2*pi*t;P.loc['Hips']=(.017*cos(a-.9),.0,-.030+.014*cos(2*a-2.2));P.turn('Hips',3,-8*cos(a),-3.5*cos(a-.9)) # left foot lands at t=0
    P.turn('Spine',2,5*cos(a),2*cos(a-.9));P.turn('Chest',2,8*cos(a),1.5*cos(a-.9));P.turn('Neck',-2,-2*cos(a),0);P.turn('Head',-4+1.5*cos(2*a),-3*cos(a),0)
    gait(t,WALK,'Left',.072,5);gait(t+.5,WALK,'Right',-.072,-5)
    s=cos(a+.12) # arms swing against the legs
    P.hand('Left',(.245-.02*s,-.03+.135*s,.555+.03*abs(s)),(-.05,-.35+.5*s,-1),(-1,.1,0),(.35,1,.1));P.fist('Left',.45,2,.35)
    carry_staff((-.262,-.06-.07*s,.555),(-.04,-1,.16),(1,0,.12),(-.3,1,.1))
    P.tail(6,10*sin(a),6,a);P.face(**blink(f,(20,)),Smile=.15)
RUN=(.20,2.4,-.215,[(0,-7),(.035,0),(.09,0),(.20,40)],[(.29,(.345,.235,64,10)),(.43,(.335,.40,86,0)),(.60,(.09,.42,62,0)),(.77,(-.21,.325,20,0)),(.91,(-.325,.180,-9,0))])
@clip('Run',20,True,3.4)
def run(t,f):
    a=2*pi*t;P.loc['Hips']=(.010*cos(a-.7),-.02,-.028-.030*cos(2*a-1.35));P.turn('Hips',10,-13*cos(a),-3*cos(a-.7))
    P.turn('Spine',7,8*cos(a),2*cos(a-.7));P.turn('Chest',6,13*cos(a),2*cos(a-.7));P.turn('Neck',-7,-4*cos(a),0);P.turn('Head',-13+2*cos(2*a),-4*cos(a),0)
    gait(t,RUN,'Left',.055,2);gait(t+.5,RUN,'Right',-.055,-2)
    s=cos(a+.1);P.hand('Left',(.225-.055*(1-s)*.5,-.115+.215*s,.655+.14*s*s-.10*s),(-.25*(1-s),-1+.75*(s+1)*.5,.75-1.1*(s+1)*.5),(-1,.1,0),(.55,1,-.15));P.fist('Left',1.05)
    carry_staff((-.285,.03-.10*s,.63+.02*abs(s)),(-.10,-1,.30),(1,-.05,.3),(-.45,1,.25))
    P.tail(-6+4*sin(2*a),7*sin(a),9,a);P.face(Angry=.22,**blink(f,()))
@clip('Jump',44,False)
def jump(t,f):
    st=(-.24,-.10,.66);K=full([
     (0,dict(h=(0,0,-.03),b=6,hd=-4,lf=(.10,-.05,.095),rf=(-.10,.04,.095),lp=0,rp=0,lt=0,rt=0,lh=(.27,-.02,.58),sc=st,sa=(-.05,-1,.35),arm=0,tl=0)),
     (9,dict(h=(0,.03,-.20),b=34,hd=-22,lh=(.27,.24,.60),sc=(-.27,.10,.58),sa=(-.05,-1,-.05),tl=-10)),
     (12,dict(lh=(.28,-.03,.50),sc=(-.31,-.10,.80),sa=(-.08,-.95,.30),h=(0,.0,-.10),b=20,hd=-16,lp=14,rp=14,lt=14,rt=14,lf=(.10,-.045,.108),rf=(-.10,.045,.108))),
     (15,dict(h=(0,-.02,.10),b=2,hd=-12,lf=(.09,.05,.235),rf=(-.09,.11,.225),lp=62,rp=62,lt=0,rt=0,lh=(.27,-.40,1.02),sc=(-.27,-.24,1.08),sa=(-.1,-.75,.65),tl=16)),
     (23,dict(h=(0,-.02,.52),b=18,hd=-6,lf=(.10,-.17,.80),rf=(-.095,.10,.72),lp=18,rp=52,lh=(.40,-.12,1.45),sc=(-.34,-.20,1.40),sa=(-.15,-.95,.25),tl=22)),
     (30,dict(h=(0,-.01,.18),b=8,hd=8,lf=(.10,-.12,.32),rf=(-.10,.02,.285),lp=8,rp=18,lh=(.42,-.06,1.28),sc=(-.36,-.12,1.12),tl=10)),
     (33,dict(h=(0,0,-.06),b=16,hd=0,lf=(.105,-.08,.095),rf=(-.105,.04,.095),lp=0,rp=0,lh=(.38,-.10,.92),sc=(-.33,-.14,.82),sa=(-.1,-1,.1))),
     (37,dict(h=(0,.03,-.22),b=36,hd=-20,lh=(.33,-.12,.52),sc=(-.30,-.10,.52),tl=-6)),
     (44,dict(h=(0,0,-.03),b=6,hd=-4,lf=(.10,-.05,.095),rf=(-.10,.04,.095),lh=(.27,-.02,.58),sc=st,sa=(-.05,-1,.35),tl=0))])
    k=keyed(K,f);P.loc['Hips']=tuple(k['h']);b=float(k['b']);P.turn('Hips',b*.4);P.turn('Spine',b*.35);P.turn('Chest',b*.25);P.turn('Neck',float(k['hd'])*.4);P.turn('Head',float(k['hd'])*.6)
    P.foot('Left',k['lf'],pitch=float(k['lp']),yaw=6,toes=float(k['lt']));P.foot('Right',k['rf'],pitch=float(k['rp']),yaw=-6,toes=float(k['rt']))
    up=max(0,min(1,(k['lh'][2]-.6)/.6));P.hand('Left',k['lh'],(.25,-.3-.5*up,-1+1.7*up),(-.6,.0,-.6),(.7,.7,-.2));P.fist('Left',.5-.4*up,6);carry_staff(k['sc'],k['sa'],(1,0,.2),(-.6,.8,-.1))
    P.tail(float(k['tl']),0,3,f*.3);air=1 if 13<f<33 else 0;P.face(EyesWide=.35*ease((f-11)/5)*(1-ease((f-30)/6)),MouthOpen=.35*ease((f-12)/4)*(1-ease((f-31)/5)),Smile=.4*ease((f-12)/6),BrowUp=.5*ease((f-12)/5)*(1-ease((f-31)/5)))
def slide_grip(c,x,o,palm,elbow,near=-.10):
    """The left hand holds the staff at distance o; when the arm is too short it slides along until it reaches."""
    def miss(q):
        w=c+x*q;P.grip('Left',w,x,palm,elbow);return (P.mat('LeftHandProp').to_translation()-w).length
    if miss(o)<.0015:return
    a,b=o,near
    if miss(near)>.0015:return
    for _ in range(12):
        m=(a+b)/2
        if miss(m)<.0015:b=m
        else:a=m
    miss(b)
@clip('StaffCombo',92,False)
def combo(t,f):
    # c: right hand, x: staff direction (tip end), p: way the right palm faces, o: left hand along the staff
    K=full([
     (0,dict(h=(0,.0,-.05),hy=-18,sp=(4,-6,0),ch=(4,-8,0),hd=(-4,30,0),lf=(.12,-.16,.095),rf=(-.13,.14,.095),ly=6,ry=-34,lp=0,rp=0,c=(-.16,-.16,.80),x=(.25,-.75,.62),p=(.9,.35,.1),o=-.27,er=(-.9,.5,-.4),el=(.8,.2,-.6),gr=0)),
     (9,dict(h=(-.03,.03,-.08),hy=-42,sp=(4,-20,0),ch=(2,-24,-4),hd=(-4,74,0),c=(-.33,-.13,.97),x=(-.72,.50,.48),p=(-.2,-.75,.7),er=(-.8,.6,.3),el=(.5,-.3,-.8),gr=.3)),
     (11.5,dict(free=1,c=(-.27,-.38,.90),x=(-.85,-.30,.30))),
     (14,dict(h=(.0,-.05,-.10),hy=0,sp=(8,2,0),ch=(6,6,0),hd=(-6,-4,0),c=(-.14,-.47,.88),x=(-.42,-.90,.02),p=(.75,-.35,.5),gr=1)),
     (18,dict(h=(.03,-.05,-.10),hy=26,sp=(8,18,0),ch=(6,22,4),hd=(-6,-50,0),c=(.13,-.33,.90),x=(.93,-.36,-.06),p=(.3,.9,.3),er=(-.9,-.2,-.5),el=(.8,.4,-.5))),
     (24,dict(h=(.03,-.05,-.08),hy=22,sp=(6,14,0),ch=(4,17,4),hd=(-4,-56,0),c=(.14,-.29,.93),x=(.80,.55,.05),gr=.5)),
     (33,dict(h=(0,.02,.0),hy=0,sp=(-6,0,0),ch=(-12,0,0),hd=(2,0,0),lf=(.10,-.20,.16),lp=10,c=(-.05,-.16,1.40),x=(-.05,.70,.70),p=(.5,-.6,.6),er=(-1,-.1,.2),el=(1,-.1,-.1),gr=.4)),
     (36,dict(free=1,c=(-.05,-.33,1.24),x=(-.05,.08,1),p=(.75,-.5,.1),el=(1,.1,-.3))),(38,dict(free=1,c=(-.04,-.48,.98),x=(-.03,-.75,.66),p=(.9,-.3,.1),el=(.95,.3,-.3))),
     (40,dict(h=(0,-.10,-.20),hy=0,sp=(12,0,0),ch=(9,0,0),hd=(-15,0,0),lf=(.12,-.33,.095),lp=0,rf=(-.12,.16,.115),rp=22,c=(-.03,-.53,.68),x=(-.02,-.97,-.22),p=(.95,-.02,.1),er=(-.9,.4,-.3),el=(.9,.5,-.5),gr=1)),
     (47,dict(h=(0,-.10,-.21),sp=(13,0,0),ch=(9,0,0),gr=.7)),
     (57,dict(h=(-.02,.07,-.12),hy=-38,sp=(4,-14,0),ch=(0,-16,0),hd=(-4,62,0),lf=(.12,-.24,.095),rf=(-.13,.20,.095),rp=0,c=(-.17,-.20,.85),x=(.06,-.99,.08),p=(.96,.05,.2),er=(-.6,.7,-.7),el=(.8,-.2,-.7),gr=.3)),
     (63,dict(h=(0,-.17,-.16),hy=4,sp=(12,8,0),ch=(8,12,0),hd=(-14,-16,0),lf=(.10,-.42,.095),rf=(-.13,.22,.13),rp=32,c=(-.05,-.54,.90),x=(.02,-1,.03),er=(-.6,.3,-.9),gr=1)),
     (71,dict(h=(0,-.165,-.155),gr=.8)),
     (92,dict(h=(0,.0,-.05),hy=-18,sp=(4,-6,0),ch=(4,-8,0),hd=(-4,30,0),lf=(.12,-.16,.095),rf=(-.13,.14,.095),rp=0,c=(-.16,-.16,.80),x=(.25,-.75,.62),p=(.9,.35,.1),o=-.27,er=(-.9,.5,-.4),el=(.8,.2,-.6),gr=0))])
    k=keyed(K,f);P.loc['Hips']=tuple(k['h']);P.turn('Hips',0,float(k['hy']));P.turn('Spine',*k['sp']);P.turn('Chest',*k['ch']);P.turn('Neck',k['hd'][0]*.4,k['hd'][1]*.4);P.turn('Head',k['hd'][0]*.6,k['hd'][1]*.6)
    a,b=keyed(K,f-.5),keyed(K,f+.5) # a foot that travels is lifted, never dragged
    for s,n,q,w in(('Left','lf','lp','ly'),('Right','rf','rp','ry')):
        d=np.hypot(*(b[n]-a[n])[:2]);P.foot(s,Vector(k[n])+Vector((0,0,min(.05,max(0,d-.002)*1.6))),pitch=float(k[q]),yaw=float(k[w]),toes=max(0,float(k[q])))
    x=Vector(k['x']).normalized();P.grip('Right',k['c'],x,k['p'],k['er']);c=P.mat('RightHandProp').to_translation();slide_grip(c,x,float(k['o']),-Vector(k['p']),k['el'])
    g=float(k['gr']);P.tail(-4+8*sin(f*.12),10*sin(f*.1),5,f*.25);P.face(Angry=.45+.4*g,MouthOpen=.45*max(0,g-.5)*2)
CO=Vector((0,-.117,.85));cA=Vector((.9,-.05,-.42)).normalized();APEX=CO-cA*.45*.13
@clip('BlowConch',142,False)
def conch(t,f):
    K=full([(0,dict(u=0,b=(2,0,0),hd=(-2,0,0),h=(0,0,-.016),rw=0,br=0,bl=0,ey=0)),(16,dict(u=0,b=(5,0,0),hd=(14,0,0),h=(0,0,-.022),rw=1,ey=.25)),(26,dict(u=.05,hd=(13,0,0),br=0)),
     (46,dict(u=1,b=(-9,0,0),hd=(-5,0,0),h=(0,.012,-.010),br=1,ey=.55)),(54,dict(u=1,b=(-12,0,0),hd=(-8,0,0),br=1.1,bl=0)),(60,dict(b=(3,0,0),hd=(-15,0,0),h=(0,-.012,-.022),bl=1,ey=1)),(96,dict(b=(9,0,0),hd=(-13,0,0),h=(0,-.018,-.03),br=0,bl=.9)),(103,dict(bl=0,ey=.6)),
     (120,dict(u=.05,b=(3,0,0),hd=(6,0,0),h=(0,0,-.02),rw=1,ey=0)),(142,dict(u=0,b=(2,0,0),hd=(-2,0,0),h=(0,0,-.016),rw=0))])
    k=keyed(K,f);u=float(k['u']);rw=float(k['rw']);bl=float(k['bl']);trem=bl*.0012*sin(f*2.4)
    P.loc['Hips']=tuple(k['h']);b=k['b'];P.turn('Hips',b[0]*.2);P.turn('Spine',b[0]*.35);P.turn('Chest',b[0]*.45-3*float(k['br']));P.turn('UpperChest',-2*float(k['br']));P.turn('Neck',k['hd'][0]*.35);P.turn('Head',k['hd'][0]*.65)
    P.foot('Left',(.125,-.045,.095),yaw=14);P.foot('Right',(-.12,.035,.095),yaw=-16)
    hm=P.mat('Head')@P.rest['Head'].inverted();up=P.carry('Conch1')@P.rest['Conch1'].inverted()
    lips=hm@Vector((0,-.166,1.1655));fwd=(hm.to_3x3()@Vector((.0,-.97,.16))).normalized();a0=up@APEX;d0=(up.to_3x3()@cA).normalized();e=ease(u)
    mid=Vector((0,-.075,0))*sin(pi*e);ap=a0.lerp(lips,e)+mid+Vector((0,trem,trem));q=Quaternion().slerp(d0.rotation_difference(fwd),e).to_matrix();rest=P.carry('Conch1');P.fixed['Conch1']=q@rest.to_3x3();off=q@(rest.to_translation()-a0);P.loc['Conch1']=tuple(ap+off-rest.to_translation());P.M={}
    ax=(q@d0).normalized();ctr=ap+ax*.058 # hands hold the shell from both sides
    for s,x in(('Left',1),('Right',-1)):
        side=Vector((x,0,0));side=(side-ax*side.dot(ax)*.75*e).normalized()
        relax=(Vector((.255*x,-.03,.55)),Vector((.08*x,-.2,-1)),Vector((-x*.85,.45,0)));fd=(ax*(.55*e)+Vector((-.30*x,-.45,.75))).normalized() if x>0 else (ax*(.35*e)+Vector((-.25*x,-.35,.85))).normalized()
        hold=ctr+side*.036-fd*.072+Vector((0,0,-.012 if x>0 else .0));w=ease(rw);pos=relax[0].lerp(hold,w)+Vector((.05*x,-.09,0))*sin(pi*w);P.hand(s,pos,relax[1].lerp(fd,w),relax[2].lerp(-side,w),Vector((.75*x,.6-.5*w,-.8)));P.fist(s,.28+.30*w,2,.2+.25*w)
        P.turn(s+'Shoulder',0,0,-x*(7*w*e+2*float(k['br'])))
    P.tail(3+8*bl,5*sin(f*.07),4+5*bl,f*.12);ey=float(k['ey']);bk=blink(f,(8,))['BlinkLeft'];P.face(BlinkLeft=max(bk,.95*max(0,ey-.45)/.55),BlinkRight=max(bk,.95*max(0,ey-.45)/.55),MouthO=.35*ease(u*1.5-.4)*(1 if f<104 else 1-ease((f-100)/10)),BrowUp=.3*bl+.35*float(k['br']))
for n in(ONLY or CLIPS):make(n)
json.dump({n:dict(frames=v[0],loop=v[1]) for n,v in CLIPS.items()},open(W+'/clips.json','w'))
P.reset();P.curl_={};P.write()
bpy.ops.wm.save_as_mainfile(filepath=W+'/4_moves%s.blend'%('_'+ONLY[0] if ONLY else ''));print('A saved',flush=True)
