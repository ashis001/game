# moves.py: the shared movements. Blender -b <work>/3_rigged.blend -P moves.py -- <work folder> <clip> [extra moves file]
# All numbers are in Dhira's size; pose.py fits them to the body. A character's own movements go in its src/moves_extra.py, which can use everything here.
import bpy,sys,os,math,json,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pose import *
A=sys.argv[sys.argv.index('--')+1:];W=A[0];ONLY=A[1] if len(A)>1 else None
P=Pose();arm=P.arm;face=P.facemesh;INFO=P.info;HOLD=INFO.get('hold','none');FPS=30;scene=bpy.context.scene;scene.render.fps=FPS;sin,cos,pi=math.sin,math.cos,math.pi;SLOW=INFO.get('tempo',max(.7,P.kl)**.5) # bigger bodies move slower
def ease(t):t=max(0,min(1,t));return t*t*(3-2*t)
def cyc(keys,t):
    """smooth looped curve through (phase, values)"""
    n=len(keys);k=[(a,np.array(b,float)) for a,b in keys];t%=1;i=max([j for j in range(n) if k[j][0]<=t],default=n-1);g=lambda j:(k[j%n][0]+j//n,k[j%n][1]);T=t if k[i][0]<=t else t+1
    (t0,a),(t1,b),(t2,c),(t3,d)=g(i-1),g(i),g(i+1),g(i+2);h=t2-t1;u=(T-t1)/h;m1=(c-a)/(t2-t0)*h;m2=(d-b)/(t3-t1)*h;return (2*u**3-3*u*u+1)*b+(u**3-2*u*u+u)*m1+(-2*u**3+3*u*u)*c+(u**3-u*u)*m2
def keyed(keys,f):
    """one-off curve through (frame, dict); values keep going smoothly, flat at the ends"""
    out={}
    for n in keys[0][1]:
        ks=[k for k in keys if n in k[1]];F=[k[0] for k in ks];v=[np.array(k[1][n],float) for k in ks]
        if len(F)==1:out[n]=v[0];continue
        i=max([j for j in range(len(F)) if F[j]<=f],default=0);i=min(i,len(F)-2);u=max(0,min(1,(f-F[i])/(F[i+1]-F[i])));h=F[i+1]-F[i];b,c=v[i],v[i+1]
        def slope(j):
            if j in(0,len(F)-1):return 0*b
            l,r=(v[j]-v[j-1])/(F[j]-F[j-1]),(v[j+1]-v[j])/(F[j+1]-F[j]);return np.where(l*r>0,2*l*r/(l+r+1e-12*np.sign(l+r+1e-30)),0)
        m1,m2=slope(i)*h,slope(i+1)*h;out[n]=(2*u**3-3*u*u+1)*b+(u**3-2*u*u+u)*m1+(-2*u**3+3*u*u)*c+(u**3-u*u)*m2
    return out
def full(keys):
    """a key holds whatever it leaves out; a key marked free=1 leaves those values to flow past it"""
    r=[];last={}
    for f,d in keys:
        if d.get('free'):r.append((f,{k:v for k,v in d.items() if k!='free'}));last.update(r[-1][1]);continue
        last={**last,**d};r.append((f,dict(last)))
    return r
# ---------------------------------------------------------------- cloth, tail and hair that follow with weight
class Chain:
    def __init__(s,c):s.n=c['n'];s.k=c['k'];s.g=c['g'];s.drag=c['d'];s.wind=c['w'];s.rad=c['r'];s.box=c['box'];s.p=None
    def target(s):
        q=[P.carry(s.n[0]).to_translation()]
        for n in s.n:m=P.mat(n);q.append(m@Vector((0,P.len[n],0)))
        return q
    def step(s,dt,wind,solids):
        T=s.target()
        if s.p is None:s.p=[v.copy() for v in T];s.v=[Vector() for _ in T];s.T=[v.copy() for v in T]
        h=dt/4
        for q in range(4):
            R=[a.lerp(b,(q+1)/4) for a,b in zip(s.T,T)];s.p[0]=R[0].copy()
            for i in range(1,len(s.p)):
                a=Vector((0,0,-s.g))+(wind*s.wind-s.v[i])*s.drag+(R[i]-s.p[i])*s.k;s.v[i]+=a*h;old=s.p[i].copy();x=old+s.v[i]*h;d=x-s.p[i-1];x=s.p[i-1]+d*(P.len[s.n[i-1]]/max(d.length,1e-6))
                if s.rad:
                    for a0,b0,r in solids:
                        ab=b0-a0;t=max(0,min(1,(x-a0).dot(ab)/ab.dot(ab)));c=a0+ab*t;e=x-c
                        if e.length<r+s.rad:x=c+e.normalized()*(r+s.rad)
                if s.box:
                    m=P.mat(s.box['bone'])@P.rest[s.box['bone']].inverted();r=m.inverted()@x;k=i/(len(s.p)-1)
                    for j,ax in enumerate('xyz'):
                        l=s.box.get(ax)
                        if l:
                            if l[0] is not None:r[j]=max(r[j],l[0]+l[1]*k)
                            if l[2] is not None:r[j]=min(r[j],l[2]+l[3]*k)
                    x=m@r
                s.p[i]=x;s.v[i]=(x-old)/h*.995
        s.T=T
    def apply(s):
        for i,n in enumerate(s.n):m=P.carry(n).to_3x3();y=(m@Vector((0,1,0))).normalized();d=(s.p[i+1]-P.carry(n).to_translation()).normalized();P.fixed[n]=y.rotation_difference(d).to_matrix()@m;P.M={}
SOL=INFO.get('solids') or {k:v*P.kl for k,v in dict(LeftUpperLeg=.074,RightUpperLeg=.074,LeftLowerLeg=.055,RightLowerLeg=.055,Chest=.085,Spine=.088,Hips=.09).items()}
def solids():
    s=[]
    for n,r in SOL.items():m=P.mat(n);s.append((m.to_translation(),m@Vector((0,P.len[n],0)),r))
    return s
CLIPS={};LOOPS=set();PRE={}
def clip(name,frames,loop,speed=0,scale=True):
    """speed: how fast the ground moves under it, for the wind. frames are stretched for bigger bodies unless scale=False"""
    def deco(fn):N=max(2,int(round(frames*(SLOW if scale else 1))));CLIPS[name]=(N,loop,speed*P.kl/(SLOW if scale else 1),fn,frames);return fn
    return deco
def curves(a):return [f for l in a.layers for s in l.strips for b in s.channelbags for f in b.fcurves] if hasattr(a,'layers') else list(a.fcurves)
def make(name):
    N,loop,speed,fn,F0=CLIPS[name];act=bpy.data.actions.new(name);act.use_fake_user=True;arm.animation_data_create();arm.animation_data.action=act;todo=[(arm,act)]
    if face and face.data.shape_keys:sk=face.data.shape_keys;kact=bpy.data.actions.new(name+'_face');kact.use_fake_user=True;sk.animation_data_create();sk.animation_data.action=kact;todo.append((sk,kact))
    ch=[Chain(c) for c in INFO['chains']];P.last={};wind=Vector((0,speed,0));pre=N*3 if loop else 25
    for g in range(-pre,N+1):
        f=g%N if loop else max(0,g);P.reset();fn(f/N if loop else f*F0/N,f*F0/N);S=solids() # movements are written in their own frame count
        for c in ch:c.step(1/FPS,wind+Vector((.12*sin(g*.21),.10*sin(g*.13+1),0)),S)
        for c in ch:c.apply()
        if g>=0:P.write(g)
    for o,a in todo:
        if loop: # the last frame is exactly the first one
            for fc in curves(a):fc.keyframe_points[-1].co.y=fc.keyframe_points[0].co.y;fc.update()
        t=o.animation_data.nla_tracks.new();t.name=name;st=t.strips.new(name,0,a);st.name=name;t.mute=True;o.animation_data.action=None
    print('A',name,'frames',N,'loop' if loop else 'once',flush=True)
def blink(f,at):
    k=0
    for a in at:
        d=f-a
        if 0<=d<=7:k=max(k,[.55,1,1,.8,.5,.25,.08,0][int(d)])
    return dict(BlinkLeft=k,BlinkRight=k)
# ---------------------------------------------------------------- arms: what each hand does, by what it holds
X=lambda side:1 if side=='Left' else -1
def hang(side,sw=0,br=0,curl=.28):x=X(side);P.hand(side,((.262+.004*sw)*x,-.035-.006*br,.545),(.10*x,-.22,-1),(-.85*x,.45,0),(.5*x,.9,0));P.fist(side,curl+.04*br,3,curl*.7)
def swing(side,s):x=X(side);P.hand(side,((.245-.02*s)*x,-.03+.135*s,.555+.03*abs(s)),(-.05*x,-.35+.5*s,-1),(-x,.1,0),(.35*x,1,.1));P.fist(side,.45,2,.35)
def pump(side,s):x=X(side);P.hand(side,((.225-.055*(1-s)*.5)*x,-.115+.215*s,.655+.14*s*s-.10*s),(-.25*(1-s)*x,-1+.75*(s+1)*.5,.75-1.1*(s+1)*.5),(-x,.1,0),(.55*x,1,-.15));P.fist(side,1.05)
def carry_staff(c,axis,palm=(1,0,0),elbow=(-.5,.8,-.2)):P.grip('Right',c,axis,palm,elbow)
def hold_right(how,s=0,br=0):
    """right hand with what it carries. how: stand, walk, run. s: swing -1..1"""
    if HOLD in('staff','spear','cane'):
        if how=='stand':carry_staff((-.275,-.165,.775),(-.06,-.10,1),(.55,-.8,0),(-.7,.6,-.6))
        elif how=='walk' and HOLD=='cane':carry_staff((-.275,-.20+.05*s,.775),(-.05,-.10-.10*s,1),(.55,-.8,0),(-.7,.6,-.6))
        elif how=='walk':carry_staff((-.262,-.06-.07*s,.555),(-.04,-1,.16),(1,0,.12),(-.3,1,.1))
        else:carry_staff((-.285,.03-.10*s,.63+.02*abs(s)),(-.10,-1,.30),(1,-.05,.3),(-.45,1,.25))
    elif HOLD in('onehand','shield'): # club, mace, sword: carried low and forward
        if how=='stand':carry_staff((-.285,-.12,.60),(-.10,-.93,.36),(1,-.05,.1),(-.45,1,-.1))
        elif how=='walk':carry_staff((-.285,-.10-.06*s,.61),(-.10,-.85,.52),(1,-.05,.1),(-.45,1,-.1))
        else:carry_staff((-.27,-.10-.12*s,.72+.03*abs(s)),(-.15,-.45,.89),(1,-.1,.1),(-.5,1,-.1))
    elif how=='stand':hang('Right',s,br)
    elif how=='walk':swing('Right',-s)
    else:pump('Right',-s)
def hold_left(how,s=0,br=0):
    if HOLD=='bow':
        if how=='stand':P.grip('Left',(.265,-.13,.60),(.02,-.16,1),(-1,0,0),(.4,1,-.1))
        else:P.grip('Left',(.265,-.09+.05*s,.60),(.02,-.55,.83),(-1,0,0),(.4,1,-.1))
    elif HOLD=='shield':P.grip('Left',(.215,-.265+.015*s,.80 if how!='run' else .84),(-.55,-.25,.80),(-.35,.90,.15),(.8,.35,-.5))
    elif how=='stand':hang('Left',s,br)
    elif how=='walk':swing('Left',s)
    else:pump('Left',s)
# ---------------------------------------------------------------- standing and going
@clip('Idle',120,True)
def idle(t,f):
    a=2*pi*t;br=sin(a*2);sw=sin(a);lk=sin(a-.7);P.hips(.012+.007*sw,.006,-.016-.003*br);P.turn('Hips',0,-6,1.5*sw);P.turn('Spine',2+.6*br,4,-1.2*sw);P.turn('Chest',-1-1.6*br,5,-.6*sw);P.turn('UpperChest',-1.2*br)
    P.turn('Neck',2,6*lk,0);P.turn('Head',-2+1.2*sin(a*2-.8),11*lk,2.5*sin(a-.3));P.turn('LeftEye',0,6*sin(a-.4));P.turn('RightEye',0,6*sin(a-.4));P.foot('Left',(.135,-.05,.095),yaw=16);P.foot('Right',(-.115,.045,.095),yaw=-20)
    P.turn('LeftShoulder',0,0,-2*br);P.turn('RightShoulder',0,0,2*br);hold_right('stand',sw,br);hold_left('stand',sw,br);P.tail(4+5*sin(a),8*sin(a),5,a*2);P.face(**blink(f,(34,96)),Smile=INFO.get('smile',.12)+.08*sin(a)*(INFO.get('smile',.12)>0),Angry=INFO.get('angry',0))
ANK={s:P.rest[s+'Foot'].to_translation() for s in('Left','Right')};BALL={s:P.rest[s+'Toes'].to_translation()-ANK[s] for s in ANK};HEEL={s:Vector((0,max(P.sole[s][0][:,1]),min(P.sole[s][0][:,2]))) for s in ANK} if P.sole else {};PATH={}
def gait(t,G,side,x,yaw):
    """While the foot is down it rolls heel, flat, ball and travels back at one steady speed, so it cannot slide."""
    t%=1;T,V,y0,roll,air=G;V=V*P.kl;x=P.ff(side,(x,0,0)).x;Y0=P.ff(side,(0,y0,0)).y;an=P.J['AN'][2]
    def down(q):p=float(np.interp(q,[r[0] for r in roll],[r[1] for r in roll]));v=(HEEL if p<0 else BALL)[side];r=R3('X',p)@v;return Y0+V*q+v.y-r.y,an,p,max(p,0)
    def foot0(q):y,z,p,k=down(q);P.foot(side,(x,y,z),pitch=p,yaw=yaw,toes=k,plant=True,raw=True);return(y,P.head(side+'Foot').z,p,k)
    if t<=T:foot0(t);return
    if (side,V) not in PATH:PATH[side,V]=[(q,foot0(q)) for q in(0,T*.5,T*.9,T)]+[(q,(P.ff(side,(0,y,0)).y,an+(z-.095)*P.kl,p,k)) for q,(y,z,p,k) in air]
    y,z,p,k=cyc(PATH[side,V],t);P.foot(side,(x,y,z),pitch=p,yaw=yaw,toes=k,raw=True)
WALK=(.60,.80,-.205,[(0,-17),(.08,0),(.36,0),(.48,18),(.60,46)],[(.72,(.135,.205,42,12)),(.86,(-.10,.155,6,0)),(.95,(-.205,.125,-14,0))])
def walk_(t,f,stiff=1.,lift=0.):
    a=2*pi*t;P.hips(.017*cos(a-.9),0,-.030+.014*cos(2*a-2.2));P.turn('Hips',3,-8*cos(a)*stiff,-3.5*cos(a-.9)*stiff);P.turn('Spine',2,5*cos(a)*stiff,2*cos(a-.9)*stiff);P.turn('Chest',2,8*cos(a)*stiff,1.5*cos(a-.9)*stiff);P.turn('Neck',-2,-2*cos(a)*stiff,0);P.turn('Head',-4+1.5*cos(2*a),-3*cos(a)*stiff,0)
    gait(t,WALK,'Left',.072,5);gait(t+.5,WALK,'Right',-.072,-5);s=cos(a+.12);hold_left('walk',s);hold_right('walk',s);P.tail(6,10*sin(a),6,a);P.face(**blink(f,(20,)),Smile=INFO.get('smile',.15),Angry=INFO.get('angry',0))
@clip('Walk',30,True,1.1)
def walk(t,f):walk_(t,f)
RUN=(.20,2.4,-.215,[(0,-7),(.035,0),(.09,0),(.20,40)],[(.29,(.345,.235,64,10)),(.43,(.335,.40,86,0)),(.60,(.09,.42,62,0)),(.77,(-.21,.325,20,0)),(.91,(-.325,.180,-9,0))])
@clip('Run',20,True,3.4)
def run(t,f):
    a=2*pi*t;P.hips(.010*cos(a-.7),-.02,-.028-.030*cos(2*a-1.35));P.turn('Hips',10,-13*cos(a),-3*cos(a-.7));P.turn('Spine',7,8*cos(a),2*cos(a-.7));P.turn('Chest',6,13*cos(a),2*cos(a-.7));P.turn('Neck',-7,-4*cos(a),0);P.turn('Head',-13+2*cos(2*a),-4*cos(a),0)
    gait(t,RUN,'Left',.055,2);gait(t+.5,RUN,'Right',-.055,-2);s=cos(a+.1);hold_left('run',s);hold_right('run',s);P.tail(-6+4*sin(2*a),7*sin(a),9,a);P.face(Angry=max(.22,INFO.get('angry',0)))
def lift_feet(K,f,feet=(('Left','lf','lp','ly'),('Right','rf','rp','ry'))):
    """feet from keys; a foot that travels is lifted, never dragged"""
    k,a,b=keyed(K,f),keyed(K,f-.5),keyed(K,f+.5)
    for s,n,q,w in feet:d=np.hypot(*(b[n]-a[n])[:2]);P.foot(s,Vector(k[n])+Vector((0,0,min(.05,max(0,d-.002)*1.6))),pitch=float(k.get(q,0)),yaw=float(k.get(w,0)),toes=max(0,float(k.get(q,0))))
    return k
def stage(K,f):
    """the usual start of a keyed movement: body first, then feet (legs are solved from where the hips are)"""
    torso(keyed(K,f));return lift_feet(K,f)
def torso(k):
    """h: hips place, hy: hips turn, sp, ch, hd: spine, chest, head as (pitch, yaw, roll)"""
    P.hips(*k['h']);P.turn('Hips',0,float(k.get('hy',0)));P.turn('Spine',*k['sp']);P.turn('Chest',*k['ch']);P.turn('Neck',*(k['hd']*.4));P.turn('Head',*(k['hd']*.6))
STAND=dict(h=(0,0,-.02),hy=0,sp=(2,0,0),ch=(0,0,0),hd=(-2,0,0),lf=(.125,-.04,.095),rf=(-.12,.04,.095),ly=12,ry=-14,lp=0,rp=0)
# ---------------------------------------------------------------- gestures
@clip('Talk',120,True)
def talk(t,f):
    a=2*pi*t;br=sin(a*2);P.hips(.008*sin(a),.004,-.016);P.turn('Hips',0,-3,1.2*sin(a));P.turn('Spine',2+1.5*sin(a*2+.4),3*sin(a),0);P.turn('Chest',-1.2*br,4*sin(a+.3),0);P.turn('Neck',2,3*sin(a+.6),0);P.turn('Head',-1+3.5*sin(a*3+.5),6*sin(a+.8),2.5*sin(a*2));P.foot('Left',(.13,-.045,.095),yaw=14);P.foot('Right',(-.12,.04,.095),yaw=-16)
    g=.5+.5*sin(a*2-.6);l=.5+.5*sin(a*2+1.4)
    for side,k in(('Left',l),('Right',g)):
        x=X(side)
        if side=='Right' and HOLD!='none' and HOLD!='bow':hold_right('stand',0,br);continue
        if side=='Left' and HOLD in('bow','shield'):hold_left('stand',0,br);continue
        P.hand(side,((.225+.05*k)*x,-.215-.05*k,.765+.075*k),((-.35+.5*k)*x,-1,.35+.25*k),(-.35*x,.25,.95),(.7*x,.7,-.7));P.fist(side,.22-.14*k,3+4*k,.15)
    m=max(0,.32*sin(a*7)+.25*sin(a*11+1))*(.6+.4*sin(a*2));P.tail(4,8*sin(a),5,a*2);P.face(**blink(f,(28,83)),MouthOpen=m,MouthO=.22*max(0,sin(a*5+2)),Smile=INFO.get('smile',.15),BrowUp=.25+.2*sin(a*2),Angry=INFO.get('angry',0))
@clip('Namaste',90,False)
def namaste(t,f):
    """palms together at the chest, a slow bow of the head, and back"""
    K=full([(0,dict(STAND,u=0,ey=0)),(24,dict(u=1,hd=(2,0,0),ey=0)),(42,dict(sp=(9,0,0),ch=(7,0,0),hd=(22,0,0),h=(0,.02,-.025),ey=1)),(56,dict(ey=1)),(70,dict(sp=(2,0,0),ch=(0,0,0),hd=(-2,0,0),h=(0,0,-.02),u=1,ey=0)),(90,dict(u=0))]);k=stage(K,f);u=ease(float(k['u']));M=P.mat('Chest')@P.rest['Chest'].inverted();R=M.to_3x3();J=P.J;S=Vector(J['SH']);h=P.ka
    for side in('Left','Right'):
        x=X(side);n=side+'Hand';pn=(P.rest[side+'HandProp'].to_translation()-P.rest[n].to_translation()).dot(P.rest[n].to_3x3()@Vector((0,0,1)));w1=M@Vector((x*max(pn*.55,.012*h),S.y-.235*h-J.get('chest_out',0),S.z-.135*h));w0=P.fh(side,(.262*x,-.035,.545));w=w0.lerp(w1,u)+Vector((.10*x,-.06,0))*h*sin(pi*u)
        P.hand(side,w,Vector((.10*x,-.22,-1)).lerp(R@Vector((0,-.42,1)),u),Vector((-.85*x,.45,0)).lerp(R@Vector((-x,0,0)),u),Vector((.5*x,.9,0)).lerp(R@Vector((1*x,.15,-.55)),u),raw=True);P.fist(side,.28*(1-u),3*(1-u),.2*(1-u))
    P.tail(4,3*sin(f*.07),4,f*.1);P.face(BlinkLeft=float(k['ey']),BlinkRight=float(k['ey']),Smile=.18)
@clip('Bless',120,True)
def bless(t,f):
    """right palm raised in blessing, almost still"""
    a=2*pi*t;br=sin(a*2);P.hips(.004*sin(a),.004,-.012-.002*br);P.turn('Spine',1.5,0,0);P.turn('Chest',-1-1.2*br,0,0);P.turn('Neck',2);P.turn('Head',1+1*sin(a),3*sin(a),1.2*sin(a));P.foot('Left',(.11,-.03,.095),yaw=10);P.foot('Right',(-.105,.025,.095),yaw=-12)
    P.hand('Right',(-.215,-.225,.93-.004*br),(-.05,-.16,1),(.12,-1,-.10),(-.7,.35,-1));P.fist('Right',.03,1.2,.05);hold_left('stand',0,br);P.tail(4,6*sin(a),4,a);P.face(**blink(f,(50,)),Smile=.22+.04*sin(a))
@clip('Cheer',40,True)
def cheer(t,f):
    a=2*pi*t;b=abs(sin(a));P.hips(0,0,-.05+.05*b);P.turn('Spine',-4+2*b);P.turn('Chest',-6+3*b,0,4*sin(a));P.turn('Head',-10+3*b,0,-3*sin(a));P.foot('Left',(.14,-.03,.095),yaw=14);P.foot('Right',(-.14,.03,.095),yaw=-14);z=1.34+.09*b
    if HOLD in('staff','spear','cane','onehand','shield'):P.grip('Right',(-.24,-.07,z),(-.12,-.15,1),(.9,-.4,0),(-1,.1,-.2))
    else:P.hand('Right',(-.24,-.07,z),(-.1,-.1,1),(.9,-.4,0),(-1,.1,-.2));P.fist('Right',1.2)
    if HOLD in('bow','shield'):hold_left('stand')
    else:P.hand('Left',(.24,-.07,1.34+.09*abs(cos(a))),(.1,-.1,1),(-.9,-.4,0),(1,.1,-.2));P.fist('Left',1.2)
    P.tail(-8,14*sin(a),8,a);P.face(MouthOpen=.55+.35*b,Smile=.7,BrowUp=.5)
# ---------------------------------------------------------------- fighting, for soldiers and minor enemies only
GS=dict(h=(0,0,-.07),hy=-16,sp=(8,-4,0),ch=(5,-6,0),hd=(-10,24,0),lf=(.12,-.16,.095),rf=(-.13,.13,.095),ly=6,ry=-34,lp=0,rp=0)
def guard_arms(br=0,s=0):
    if HOLD in('staff','spear','cane'):P.grip('Right',(-.16,-.16,.80+.004*br),(.25,-.75,.62),(.9,.35,.1),(-.9,.5,-.4));c=P.mat('RightHandProp').to_translation();slide_grip(c,Vector((.25,-.75,.62)).normalized(),-.27,(-.9,-.35,-.1),(.8,.2,-.6));return
    if HOLD in('onehand','shield'):P.grip('Right',(-.25,-.10,.93+.004*br),(-.30,-.25,.92),(.85,-.5,0),(-.75,.6,-.5))
    else:P.hand('Right',(-.17,-.25,.93+.004*br),(.1,-.5,.9),(1,.1,0),(-.6,.5,-1));P.fist('Right',1.2)
    if HOLD=='shield':P.grip('Left',(.13,-.33,.88+.004*br),(-.35,-.12,.93),(-.15,.98,.1),(.8,.2,-.6))
    elif HOLD=='bow':hold_left('stand',0,br)
    else:P.hand('Left',(.17,-.30,.90-.004*br),(-.1,-.6,.8),(-1,.1,0),(.6,.4,-1));P.fist('Left',1.1)
@clip('Guard',60,True)
def guard(t,f):
    a=2*pi*t;br=sin(a*2);k={n:np.array(v,float) for n,v in GS.items()};k['h']=np.array((.012*sin(a),0,-.075-.010*br));torso(k);P.foot('Left',GS['lf'],yaw=6);P.foot('Right',GS['rf'],yaw=-34);guard_arms(br);P.tail(-4,9*sin(a),6,a*2);P.face(Angry=max(.4,INFO.get('angry',0)),**blink(f,(40,)))
@clip('Strike',42,False)
def strike(t,f):
    """one heavy downward blow with the right hand; it lands at frame 17"""
    K=full([(0,dict(GS,c=(-.25,-.10,.93),x=(-.30,-.25,.92),p=(.85,-.5,0),e=(-.75,.6,-.5),l=(.17,-.30,.90),m=0)),(10,dict(h=(-.02,.05,-.05),hy=-36,sp=(-6,-14,0),ch=(-8,-18,-4),hd=(2,60,0),c=(-.25,.05,1.30),x=(-.10,.75,.62),p=(.75,-.55,.3),e=(-1,.2,.1),l=(.20,-.34,.98),m=.3)),
     (14,dict(free=1,c=(-.17,-.33,1.24),x=(-.02,-.35,.94))),(17,dict(h=(.01,-.10,-.14),hy=12,sp=(14,10,0),ch=(10,14,0),hd=(-16,-20,0),lf=(.12,-.30,.095),rf=(-.13,.14,.115),rp=22,c=(-.04,-.50,.80),x=(.05,-.95,-.10),p=(.95,.05,.1),e=(-.8,.4,-.5),l=(.24,-.05,.74),m=1)),(23,dict(c=(.02,-.46,.70),x=(.18,-.90,-.35),m=.5)),
     (42,dict(GS,c=(-.25,-.10,.93),x=(-.30,-.25,.92),p=(.85,-.5,0),e=(-.75,.6,-.5),l=(.17,-.30,.90),m=0))]);k=stage(K,f)
    if HOLD=='none' or HOLD=='bow':P.hand('Right',k['c'],k['x'],k['p'],k['e']);P.fist('Right',1.25)
    else:P.grip('Right',k['c'],k['x'],k['p'],k['e'])
    if HOLD=='shield':P.grip('Left',Vector(k['l'])+Vector((-.03,-.02,0)),(-.35,-.12,.93),(-.15,.98,.1),(.8,.2,-.6))
    elif HOLD=='bow':hold_left('stand')
    else:P.hand('Left',k['l'],(-.1,-.6,.8),(-1,.1,0),(.6,.4,-1));P.fist('Left',1.1)
    P.tail(-4+6*sin(f*.2),8*sin(f*.15),5,f*.25);P.face(Angry=.6+.4*float(k['m']),MouthOpen=.6*float(k['m']))
@clip('Hit',20,False)
def hit(t,f):
    """a knock: shoulder thrown back, a step, recovers"""
    K=full([(0,dict(GS,b=0)),(4,dict(h=(-.01,.09,-.09),hy=-30,sp=(-10,-10,4),ch=(-14,-14,6),hd=(14,34,-6),b=1)),(9,dict(h=(-.01,.10,-.11),rf=(-.14,.24,.095),b=.7)),(20,dict(GS,b=0))]);k=stage(K,f);guard_arms();b=float(k['b']);P.tail(-10*b,10*b,5,f*.3);P.face(BlinkLeft=.8*b,BlinkRight=.8*b,Angry=.5,MouthOpen=.5*b)
@clip('Yield',75,False)
def yield_(t,f):
    """beaten: the weapon hand opens (the game drops the weapon at frame 12), both palms come up, a step back, one knee bends, head lowers. Holds the last frame"""
    K=full([(0,dict(GS,u=0,o=0)),(10,dict(h=(0,.08,-.09),hy=-8,sp=(-6,0,0),ch=(-8,0,0),hd=(4,8,0),u=.3,o=1)),(26,dict(h=(0,.13,-.06),hy=0,rf=(-.13,.30,.095),lf=(.12,.02,.095),sp=(-4,0,0),ch=(-4,0,0),hd=(-4,0,0),u=1)),(48,dict(h=(0,.12,-.17),sp=(12,0,0),ch=(9,0,0),hd=(14,0,0),u=.8)),(75,dict(h=(0,.12,-.19),sp=(15,0,0),ch=(10,0,0),hd=(24,0,0),u=.62))]);k=stage(K,f);u=float(k['u'])
    for side in('Left','Right'):x=X(side);P.hand(side,Vector((.24*x,-.10,.66)).lerp(Vector((.27*x,-.28,1.06)),ease(u)),(.15*x,-.35,.5+.5*u),(-.15*x,-1,.25),(.8*x,.5,-.8));P.fist(side,1-.92*ease(float(k['o'])),6*u,.6*(1-u))
    P.tail(14*u,3,3,f*.1);P.face(Sad=.8*u,EyesWide=.4*(1-ease((f-26)/20))*u,BrowUp=.3*u)
def slide_grip(c,x,o,palm,elbow,near=-.10):
    """The left hand holds the staff at distance o from the right one; when the arm is too short it slides along until it reaches."""
    o,near=o*P.ka,near*P.ka
    def miss(q):w=c+x*q;P.grip('Left',w,x,palm,elbow,raw=True);return (P.mat('LeftHandProp').to_translation()-w).length
    if miss(o)<.0015 or miss(near)>.0015:miss(o);return
    a,b=o,near
    for _ in range(12):
        m=(a+b)/2
        if miss(m)<.0015:b=m
        else:a=m
    miss(b)
for x in A[2:]:
    if os.path.exists(x):exec(compile(open(x).read(),x,'exec'))
if __name__=='__main__' and ONLY:
    make(ONLY);INFO.setdefault('clips',{})[ONLY]=dict(frames=CLIPS[ONLY][0],loop=CLIPS[ONLY][1]);arm['info']=json.dumps(INFO);P.reset();P.write();bpy.ops.wm.save_as_mainfile(filepath=W+'/4_moves_%s.blend'%ONLY);print('A saved',flush=True)
