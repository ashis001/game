# Gilu, stage 4: his movements. Blender -b <work>/3_rigged.blend -P moves.py -- <work folder> <clip>  -> <work>/4_moves_<clip>.blend
# Places in sculpt size, floor at 0, facing -Y. 30 frames a second. A squirrel is quick: a move takes 3 to 5 frames, then he holds still.
import bpy,sys,os,math,json,numpy as np
from squirrel import *
A=sys.argv[sys.argv.index('--')+1:];W,ONLY=A[:2];G=Gilu();P=G.P;arm=P.arm;face=P.facemesh;INFO=P.info;FPS=30;S=G.S;bpy.context.scene.render.fps=FPS;sin,cos,pi=math.sin,math.cos,math.pi
def ease(t):t=max(0,min(1,t));return t*t*(3-2*t)
def cyc(keys,t):
    """smooth looped curve through (phase, values)"""
    n=len(keys);k=[(a,np.array(b,float)) for a,b in keys];t%=1;i=max([j for j in range(n) if k[j][0]<=t],default=n-1);g=lambda j:(k[j%n][0]+j//n,k[j%n][1]);T=t if k[i][0]<=t else t+1
    (t0,a),(t1,b),(t2,c),(t3,d)=g(i-1),g(i),g(i+1),g(i+2);h=t2-t1;u=(T-t1)/h;m1=(c-a)/(t2-t0)*h;m2=(d-b)/(t3-t1)*h;return (2*u**3-3*u*u+1)*b+(u**3-2*u*u+u)*m1+(-2*u**3+3*u*u)*c+(u**3-u*u)*m2
def holds(keys,f,quick=5,over=.06):
    """(frame, value): goes to each value in `quick` frames, a touch too far, settles, and stays"""
    v=np.array(keys[0][1],float)
    for a,b in keys[1:]:
        b=np.array(b,float);u=(f-a)/quick
        if u<=0:break
        e=ease(u);v=v+(b-v)*(e+over*sin(pi*min(1,max(0,(u-.75)/1.5)))*(u<2.25))
    return v
def bump(f,at,n):return sin(pi*(f-at)/n)**2 if at<f<at+n else 0. # one soft push
def blink(f,at):
    k=0
    for a in at:
        d=f-a
        if 0<=d<=5:k=max(k,[.7,1,1,.65,.25,0][int(d)]*1.)
    return dict(BlinkLeft=k,BlinkRight=k)
def sniff(f,spans,size=1.):
    """the nose works quickly while he smells the air, whiskers with it"""
    for a,b in spans:
        if a<=f<=b:e=ease((f-a)/4)*ease((b-f)/4)*size;P.turn('Nose',-7*e*sin((f-a)*2*pi/5),0,0);P.loc['Nose']=G.v(0,-.002*e,.0055*e*(.5-.5*cos((f-a)*2*pi/5)));P.M={};return
    P.loc['Nose']=Vector((0,0,0))
# ---------------------------------------------------------------- tail, ears and seed follow with weight
class Chain:
    def __init__(s,names,stiff,drag,grav=0.,wind=0.,box=None,low=None):s.n=names;s.k=np.linspace(stiff[0],stiff[1],len(names));s.drag=drag;s.g=grav;s.wind=wind;s.box=box;s.p=None;s.low=low
    def step(s,dt,wind):
        T=[P.head(s.n[0])]+[P.mat(n)@Vector((0,P.len[n],0)) for n in s.n];h=dt/6
        if s.p is None:s.p=[v.copy() for v in T];s.v=[Vector() for _ in T];s.T=[v.copy() for v in T]
        for q in range(6):
            R_=[a.lerp(b,(q+1)/6) for a,b in zip(s.T,T)];s.p[0]=R_[0].copy()
            for i in range(1,len(s.p)):
                # springs pull towards the pose; the speed of the pose itself is shared, so he does not leave his tail behind
                tv=(T[i]-s.T[i])/dt;a=Vector((0,0,-s.g))+(tv+wind*s.wind-s.v[i])*s.drag+(R_[i]-s.p[i])*float(s.k[i-1]);s.v[i]+=a*h;old=s.p[i].copy();x=old+s.v[i]*h;d=x-s.p[i-1];x=s.p[i-1]+d*(P.len[s.n[i-1]]/max(d.length,1e-7))
                if s.box:
                    m=P.mat(s.box[0])@P.rest[s.box[0]].inverted();r=m.inverted()@x;r.y=min(r.y,s.box[1]);x=m@r # the seed stays in front of the chest
                if s.low is not None:x.z=max(x.z,s.low[i-1])
                s.v[i]=(x-old)/h*.998;s.p[i]=x
        s.T=T
    def apply(s):
        for i,n in enumerate(s.n):m=P.mat(n).to_3x3();y=(m@Vector((0,1,0))).normalized();d=(s.p[i+1]-P.carry(n).to_translation()).normalized();P.fixed[n]=y.rotation_difference(d).to_matrix()@m;P.M={}
CLIPS={}
def clip(name,frames,loop,speed=0):
    def deco(fn):CLIPS[name]=(frames,loop,speed,fn);return fn
    return deco
def curves(a):return [f for l in a.layers for s in l.strips for b in s.channelbags for f in b.fcurves]
def make(name):
    N,loop,speed,fn=CLIPS[name];act=bpy.data.actions.new(name);act.use_fake_user=True;arm.animation_data_create();arm.animation_data.action=act;todo=[(arm,act)];sk=face.data.shape_keys;ka=bpy.data.actions.new(name+'_face');ka.use_fake_user=True;sk.animation_data_create();sk.animation_data.action=ka;todo.append((sk,ka))
    sy=float(P.rest['Seed1'].to_translation().y);ch=[Chain(G.tail,(1500,330),9,.6,.10,low=np.array([.115,.150,.150,.128,.130,.130,.130,.120,.085])*S),Chain(['LeftEar'],(2600,2600),14),Chain(['RightEar'],(2600,2600),14),Chain(['Seed1'],(160,160),6,7.,.1,box=('UpperChest',sy+.006*S),low=np.array([.055])*S)];P.last={}
    for g in range(-(N*3 if loop else 30),N+1):
        f=g%N if loop else max(0,g);P.reset();P.loc['Nose']=Vector((0,0,0));fn(f/N,f)
        for c in ch:c.step(1/FPS,Vector((0,speed*S,0)))
        for c in ch:c.apply()
        if g>=0:P.write(g)
    for o,a in todo:
        if loop: # the last frame is exactly the first one
            for fc in curves(a):fc.keyframe_points[-1].co.y=fc.keyframe_points[0].co.y;fc.update()
        t=o.animation_data.nla_tracks.new();t.name=name;st=t.strips.new(name,0,a);st.name=name;t.mute=True;o.animation_data.action=None
    print('A',name,'frames',N,'loop' if loop else 'once',flush=True)
def flick(f,at,k=1.):
    """a snap of the tail: over to one side and back, travelling to the tip"""
    r=np.zeros(9)
    for a,d in at:
        for i in range(9):r[i]+=d*k*bump(f,a+i*.7,9)*(.3+.7*i/8)
    return r
def tailpose(f,sway,curl,lift=0,at=(),wave=0,ph=0,yaw=0):G.tails(sway,curl,lift,wave,ph,yaw);r=flick(f,at);[P.fixed.__setitem__(n,R3('Y',r[i])@P.fixed[n]) for i,n in enumerate(G.tail)];P.M={}
def eyes(yaw=0,pitch=0):
    for a,_ in SD:P.turn(a+'Eye',pitch,yaw)
def ears(l=0,r=0,back=0):P.turn('LeftEar',-back,l,l*.4);P.turn('RightEar',-back,-r,-r*.4)
# ---------------------------------------------------------------- IDLE: upright, alert, breathing fast, sharp looks with holds
@clip('Idle',150,True)
def idle(t,f):
    a=2*pi*t;br=sin(a*6);hd=holds([(0,(3,0,0)),(20,(-3,42,-7)),(50,(-7,-34,9)),(63,(1,-40,2)),(88,(9,8,13)),(122,(3,0,0))],f,4);lead=holds([(0,(0,0)),(18,(0,14)),(24,(0,2)),(48,(0,-14)),(54,(0,-2)),(86,(6,6)),(94,(2,0)),(120,(0,-4)),(126,(0,0))],f,3)
    up=holds([(0,0),(20,1),(88,0)],f,6)
    G.hip(.006*sin(a),.035,.272+.012*float(up)+.0015*br,-7,float(hd[1])*.10);P.turn('Spine',7-.6*br-3*float(up),float(hd[1])*.08);P.turn('Chest',9+1.3*br-4*float(up),float(hd[1])*.10);P.turn('UpperChest',5,float(hd[1])*.08)
    for s,x in SD:G.plantfoot(s,.168*x,.075,yaw=7*x)
    G.headto(*hd);eyes(float(lead[1]),float(lead[0]));rub=ease((f-96)/5)*ease((119-f)/5);q=sin((f-96)*2*pi/6)*rub # he rubs his hands
    G.paws(0,(-.012*rub,-.006*rub+.010*q,.012*rub+.014*q+.004*br),(.012*rub,-.006*rub-.010*q,.012*rub-.014*q+.004*br),curl=.45-.2*rub);sniff(f,((26,46),(66,84),(126,148)))
    ears(12*bump(f,30,6)-6*bump(f,90,20),14*bump(f,70,6)+10*bump(f,76,5));tailpose(f,11+3*sin(a),8+5*sin(a+1),0,((22,13),(52,-15),(60,11),(104,12),(112,-9)),2.5,a*2)
    P.face(**blink(f,(20,51,88,95,136)),Smile=.16+.22*ease((f-90)/6)*ease((124-f)/8),BrowUp=.35*float(up))
# ---------------------------------------------------------------- RUN: a bounding gait. Hind feet push together, long flight, hands catch one after the other, back rounds, hind feet swing past the hands
N_RUN=12;STRIDE=1.92 # sculpt lengths covered in one bound
HS_,FS_=.256,.205 # share of the bound that a hind foot and a hand stay down
def footbound(t,s,x,late):
    a=1 if s=='Left' else -1;t=(t-late)%1;y0,L=-.115,HS_*STRIDE;ball=P.rest[s+'Toes'].to_translation()-P.rest[s+'Foot'].to_translation();rest=np.array(ball)/S
    def down(q):
        k=q/HS_;pit=float(np.interp(k,(0,.25,.55,1),(16,6,24,66)));b=R3('X',pit)@Vector(rest);yb=y0+L*k;return np.array([yb-b.y,.030-b.z,pit,max(pit-2,0)]) # the ball of the foot travels, the heel turns round it
    if t<=HS_:y,z,p,k=down(t);P.foot(s,G.v(x*a,y,z),pitch=p,yaw=5*a,toes=p,knee=(.55*a,-1,.25),plant=True,raw=True);return
    e=down(HS_);st=down(0);y,z,p,k=cyc([(0,(*st[:3],st[2])),(HS_*.5,(*down(HS_*.5)[:3],down(HS_*.5)[2])),(HS_,(*e[:3],e[2])),(HS_+.055,(e[0]+.065,e[1]+.125,98,34)),(.43,(.440,.262,150,0)),(.55,(.330,.292,140,-8)),(.67,(.120,.300,72,14)),(.79,(-.060,.222,22,16)),(.90,(-.150,.175,2,12)),(.96,(-.152,.118,4,10))],t)
    P.foot(s,G.v(x*a*(1+.22*bump(t,.55,.45)),y,z),pitch=p,yaw=5*a,toes=k,knee=(.55*a,-1,.25),raw=True)
def handbound(t,s,x,late):
    a=1 if s=='Left' else -1;t=(t-.412-late)%1;y0,L=-.435,FS_*STRIDE;el=(.35*a,1,.35)
    if t<=FS_:k=t/FS_;G.paw(s,x*a,y0+L*k,pitch=float(np.interp(k,(0,.25,.6,1),(6,3,22,58))),elbow=el,curl=.04);return
    y,z,p,c=cyc([(0,(y0,.022,6,.04)),(FS_,(y0+L,.026,58,.02)),(FS_+.08,(y0+L+.035,.150,100,.45)),(.46,(-.100,.165,112,.6)),(.66,(-.240,.200,60,.45)),(.84,(-.440,.165,2,.10)),(.94,(-.482,.100,-14,0))],t);G.paw(s,x*a,y,pitch=p,z=z,elbow=el,curl=max(0,c))
@clip('Run',N_RUN,True,STRIDE/(N_RUN/30))
def run(t,f):
    #            t     y     z    slope arch
    y,z,sl,ar=cyc([(0,(.045,.262,82,27)),(.10,(.075,.245,76,17)),(.20,(.105,.282,73,3)),(.31,(.125,.330,79,-8)),(.42,(.120,.318,94,-5)),(.53,(.108,.335,104,7)),(.66,(.088,.352,106,20)),(.82,(.055,.322,92,31))],t)
    a=2*pi*t;G.torso(y,z,sl,ar,roll=1.5*sin(a));G.headto(5+4*sin(a-.6),0,0,.45);footbound(t,'Left',.150,0);footbound(t,'Right',.150,.022);handbound(t,'Left',.078,0);handbound(t,'Right',.078,.075)
    k=np.arange(9)/8;G.tailset([30-4*k[i]+(9+11*k[i])*sin(a-1.0-k[i]*3.0) for i in range(9)],[0]*9,[5*sin(a-k[i]*2)*k[i] for i in range(9)]);ears(0,0,34+6*sin(a));P.face(EyesWide=.25,Smile=.22,MouthOpen=.06)
# ---------------------------------------------------------------- TALK: eager little speaker, hands with every phrase
TK=[(0,dict(l=(0,0,0),r=(0,0,0),o=(0,0))),(8,dict(l=(.085,-.02,.075),r=(-.085,-.02,.075),o=(1,1))),(26,dict(l=(.03,-.03,.13),r=(-.015,0,.0),o=(.8,0))),(33,dict(l=(.04,-.05,.09),r=(-.015,0,.0),o=(1,0))),(50,dict(l=(.0,.0,.015),r=(-.10,-.05,.15),o=(0,1))),(66,dict(l=(-.01,-.01,.10),r=(.01,-.01,.10),o=(.35,.35))),(82,dict(l=(.115,-.01,.055),r=(-.115,-.01,.055),o=(1,1))),(104,dict(l=(0,0,0),r=(0,0,0),o=(0,0)))]
@clip('Talk',120,True)
def talk(t,f):
    a=2*pi*t;K={k:holds([(q,v[k]) for q,v in TK],f,6,.08) for k in('l','r','o')};hd=holds([(0,(2,0,0)),(8,(-3,6,5)),(26,(4,12,-9)),(50,(-2,-13,8)),(66,(8,0,-4)),(82,(-5,3,7)),(104,(2,0,0))],f,5);beat=sin(a*8);b=.5+.5*sin(a*8-.8)
    G.hip(.012*sin(a),.028,.278+.005*b,-6,3*sin(a),1.5*sin(a));P.turn('Spine',6+1.2*beat,float(hd[1])*.10);P.turn('Chest',9-2*b,float(hd[1])*.12);P.turn('UpperChest',4)
    for s,x in SD:G.plantfoot(s,.168*x,.075,yaw=7*x)
    G.headto(float(hd[0])+2.5*beat,float(hd[1]),float(hd[2])+1.2*sin(a*4))
    for (s,x),d,o in zip(SD,(K['l'],K['r']),K['o']):
        o=float(o);p=G.v(.082*x+d[0],-.272+d[1],.500+d[2]+.010*beat*o);fi=Vector((-.45*x,-.62,-.62)).lerp(Vector((.40*x,-.80,.42)),o);pa=Vector((-.42*x,.62,-.55)).lerp(Vector((-.55*x,.10,.85)),o);P.hand(s,p,fi,pa,(.9*x,.35,-.7),raw=True);G.fingers(s,.45-.37*o,.30-.25*o,spread=6*o)
    syl=(.5+.5*sin(f*2*pi/7.5))*(.55+.45*sin(f*2*pi/24+.6));quiet=1-.92*(ease((f-20)/2)*ease((26-f)/2)+ease((f-60)/2)*ease((66-f)/2)+ease((f-98)/3)*ease((108-f)/3));m=max(0,syl*quiet)
    sniff(f,((99,108),),.8);ears(8*bump(f,26,10),8*bump(f,50,10));tailpose(f,11+5*sin(a),10+6*sin(a*2),0,((9,12),(51,-13),(83,12)),3,a*2)
    P.face(**blink(f,(7,49,65,103)),MouthOpen=min(1,.92*m),MouthO=.45*max(0,sin(f*2*pi/19+1))*quiet,Smile=.30-.1*m,BrowUp=.15+.55*float(max(K['o']))*(.6+.4*b))
# ---------------------------------------------------------------- POINT: "you! ... look, over there!"
@clip('Point',96,False)
def point(t,f):
    look=holds([(0,(0,0,0)),(3,(-2,0,0)),(8,(1,0,11)),(25,(0,66,-4)),(62,(1,4,9)),(82,(0,0,0))],f,5,.05);up=float(holds([(0,0),(3,1),(20,-.6),(26,.8),(84,0)],f,5));arm_=ease((f-22)/6)*ease((86-f)/8);wind=bump(f,15,10);jab=.03*bump(f,38,8)+.03*bump(f,47,8);out=float(holds([(0,0),(25,1),(82,0)],f,6))
    G.hip(.028*out,.035-.006*up,.272+.016*up,-7,14*out,4*out);P.turn('Spine',7-3*up,8*out,3*out);P.turn('Chest',9-5*up,10*out,4*out);P.turn('UpperChest',5,6*out)
    for s,x in SD:G.plantfoot(s,.168*x,.075,yaw=7*x)
    G.headto(float(look[0])-3*bump(f,10,7)+5*bump(f,68,7),float(look[1]),float(look[2]));eyes(10*bump(f,22,8)-8*bump(f,59,8));G.paws(0,(0,0,0),(-.012*out,.0,.02*up+.03*out))
    c=G.v(.082,-.272,.500);side=G.v(.455+jab,-.150-.01*jab,.735);mid=G.v(.20,-.330,.62);k=arm_;p=c.lerp(mid,min(1,2*k)).lerp(mid.lerp(side,max(0,2*k-1)),k) if k<1 else side
    if wind:p+=G.v(-.02,.02,-.03)*wind
    fi=Vector((-.45,-.62,-.62)).lerp(Vector((1,-.20,.16)),k);pa=Vector((-.42,.62,-.55)).lerp(Vector((-.10,-.35,-.93)),k);P.hand('Left',p,fi,pa,(.5,.5,-.75),raw=True);P.turn('LeftShoulder',0,0,-9*k)
    P.M={};P.hand('Left',p,fi,pa,(.5,.5,-.75),raw=True);G.fingers('Left',.45+.50*k,.35+.45*k,index=.45*(1-k))
    ears(0,0,-6*up);sniff(f,((9,19),(74,90)),.8);tailpose(f,11-16*out,8+10*up,4*up,((4,13),(27,-14),(48,-10),(63,12)),2,f*.12)
    P.face(**blink(f,(4,24,61,83)),Smile=.16+.45*ease((f-60)/6)*ease((90-f)/8)+.15*bump(f,6,14),BrowUp=.75*ease((f-4)/4)*ease((88-f)/8),EyesWide=.45*ease((f-26)/4)*ease((60-f)/6),MouthOpen=.38*bump(f,26,12)+.30*bump(f,38,9)+.30*bump(f,47,9)+.35*bump(f,64,10))
# ---------------------------------------------------------------- CHEER: two leaps of joy, arms thrown up, the second one a star
@clip('Cheer',48,True)
def cheer(t,f):
    n=0 if f<24 else 1;q=f%24;TO,LA=8,18;air=TO<q<LA;h=0.
    if air:u=(q-TO)/(LA-TO);h=4*u*(1-u)*(.30 if n==0 else .37)
    cr=float(np.interp(q,(0,2,4,5,6,7,TO,LA,LA+1,20,21,24),(.062,.090,.104,.100,.072,.022,-.050,-.030,.030,.068,.080,.062)));up=float(np.interp(q,(0,2,5,TO,LA-1,20,24),(.55,.18,.10,1,1,.62,.55)));star=ease((q-TO)/3)*ease((LA-q)/3)*n;tw=(9 if n==0 else -9)*ease(q/6)*ease((24-q)/4)
    G.hip(0,.035,.272-cr+h,-7-6*up+cr*160,tw,tw*.4);P.turn('Spine',7-9*up+cr*110);P.turn('Chest',9-13*up+cr*60);P.turn('UpperChest',5-6*up);G.headto(-11*up+cr*120,tw*.5,(7 if n==0 else -7)*up,.3)
    for s,x in SD:
        if air:
            v=sin(pi*(q-TO)/(LA-TO));w=.168*x+.115*x*star;P.foot(s,G.v(w,.055+.075*v*(1-n),.155-.030*(q-TO)/(LA-TO)+h*.98-.030*v+.085*v*(1-n)),pitch=46*(1-(q-TO)/(LA-TO))+24*(q-TO)/(LA-TO)+22*v*(1-star),yaw=(7+14*star)*x,toes=22*(1-v),knee=(.6*x,-1,.1),raw=True)
        else:G.tiptoe(s,.168*x,.075,yaw=7*x,pitch=float(np.interp(q,(5,6,7,TO,LA,LA+1,LA+2),(0,8,24,46,24,8,0))))
        sh=.030*sin(f*2*pi/6+(0 if x>0 else pi));lo=G.v(.150*x,-.250,.560-cr);hi=G.v((.215+.10*star)*x,-.085,.945-cr+sh);p=lo.lerp(hi,up)+G.v(.045*x*sin(pi*min(1,max(0,up))),-.05*sin(pi*min(1,max(0,up))),h);P.turn(s+'Shoulder',0,0,-16*x*up)
        P.hand(s,p,Vector((-.1*x,-.55,.75)).lerp(Vector((.22*x,-.10,1)),up),Vector((-.8*x,.5,.2)).lerp(Vector((-.15*x,-1,.05)),up),(1*x,.45,-.5),raw=True);G.fingers(s,.75-.68*up,.6-.55*up,spread=9*up)
    k=np.arange(9)/8;v=(cos(pi*(q-TO)/(LA-TO)) if air else (-.8 if q>=LA else .35))
    tailpose(f,(13 if n==0 else -9)*ease(q/5)+(-9 if n==0 else 13)*(1-ease(q/5)),6-16*v,-9*v+130*max(0,cr),(),5,f*2*pi/12);ears(0,0,14*v)
    P.face(MouthOpen=.35+.55*up,Smile=.8,BrowUp=.4+.5*up,**({k_:.92*ease((q-10)/2)*ease((17-q)/2) for k_ in('BlinkLeft','BlinkRight')} if n else {}))
make(ONLY);INFO.setdefault('clips',{})[ONLY]=dict(frames=CLIPS[ONLY][0],loop=CLIPS[ONLY][1]);INFO['speed']=dict(Run=round(STRIDE*S/(N_RUN/30),3));arm['info']=json.dumps(INFO);P.reset();P.write();bpy.context.preferences.filepaths.save_version=0;bpy.ops.wm.save_as_mainfile(filepath=W+'/4_moves_%s.blend'%ONLY);print('A saved',flush=True)
