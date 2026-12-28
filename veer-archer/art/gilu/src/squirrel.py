# squirrel.py: posing Gilu. Places are in sculpt size with the floor at 0 (he is 1.19 tall there), angles in degrees, he faces -Y.
import math,json,numpy as np
from mathutils import Vector,Matrix
from pose import *
SD=(('Left',1),('Right',-1));lerp=lambda a,b,t:a+(b-a)*t
class Gilu:
    def __init__(s):
        s.P=P=Pose();s.S=s.P.J['scale'];s.v=lambda x,y,z:Vector((x,y,z))*s.S;o=P.body;g=[x.name for x in o.vertex_groups];n=len(o.data.vertices);s.g=g;s.co=np.empty(n*3);o.data.vertices.foreach_get('co',s.co);s.co=np.c_[s.co.reshape(-1,3),np.ones(n)];s.W=np.zeros((n,len(g)))
        for v in o.data.vertices:
            for q in v.groups:s.W[v.index,q.group]=q.weight
        s.part={}
        for a,_ in SD:
            for k,t in(('Hand',lambda b:b==a+'Hand' or (b.startswith(a) and ('Proximal' in b or 'Distal' in b))),('Foot',lambda b:b in(a+'Foot',a+'Toes'))):s.part[a+k]=np.nonzero(s.W[:,[i for i,b in enumerate(g) if t(b)]].sum(1)>.6)[0]
        s.hiprest=P.rest['Hips'].to_translation();s.tail=['Tail%d'%(i+1) for i in range(9)];s.te=[math.degrees(math.atan2(d.z,d.y)) for d in(P.rest[t].to_3x3()@Vector((0,1,0)) for t in s.tail)] # rest slope of each tail bone: 0 points back, 90 up
    def skin(s,part):
        """where the skin of a hand or foot is in the present pose"""
        i=s.part[part];W=s.W[i];out=np.zeros((len(i),3))
        for j in np.nonzero(W.max(0)>0)[0]:m=np.array(s.P.mat(s.g[j])@s.P.rest[s.g[j]].inverted());out+=(s.co[i]@m.T)[:,:3]*W[:,j:j+1]
        return out
    def hip(s,x,y,z,pitch=0,yaw=0,roll=0):
        """middle of the hips"""
        s.P.loc['Hips']=s.v(x,y,z)-s.hiprest;s.P.turn('Hips',pitch,yaw,roll)
    def fingers(s,side,k=.3,thumb=None,index=None,spread=0):
        """0 flat, 1 closed. index: its own bend, for pointing"""
        P=s.P;x=1 if side=='Left' else -1
        for i,f in enumerate(P.FN):q=index if i==0 and index is not None else k;P.curl(side+f+'Proximal',78*q-8*(1-q),(1.5-i)*spread*x);P.curl(side+f+'Distal',98*q-14*(1-q))
        t=k if thumb is None else thumb;P.curl(side+'ThumbProximal',30*t);P.curl(side+'ThumbDistal',48*t)
    def tailset(s,slope,yaw=None,roll=None):
        """slope of each tail bone in the world (0 straight back, 90 up), turned by yaw about the upright line and leaned by roll to his left"""
        P=s.P
        for i,n in enumerate(s.tail):P.fixed[n]=R3('Y',roll[i] if roll is not None else 0)@R3('Z',yaw[i] if yaw is not None else 0)@R3('X',slope[i]-s.te[i])@P.rest[n].to_3x3()
        P.M={}
    def tails(s,sway=0,curl=0,lift=0,wave=0,ph=0,yaw=0):
        """his upright S-shaped tail. sway leans it to his left, more towards the tip; curl rolls the tip over; wave runs along it"""
        k=np.arange(9)/8;s.tailset([s.te[i]+lift*(1-k[i])+curl*k[i]**1.5*-1+wave*math.sin(ph-k[i]*4) for i in range(9)],[yaw*(1-k[i]) for i in range(9)],[sway*(.25+.75*k[i])+wave*.8*math.cos(ph-k[i]*3.4)*k[i] for i in range(9)])
    def plantfoot(s,side,x,y,yaw=0,pitch=0,toes=0,knee=None):
        a=1 if side=='Left' else -1;s.P.foot(side,s.v(x,y,.066),pitch=pitch,yaw=yaw,toes=toes,knee=knee or (.45*a,-1,.1),plant=True,raw=True)
    def tiptoe(s,side,x,y,yaw=0,pitch=0,knee=None):
        """heel up, toes stay where they are when the foot is flat with its ankle at x, y"""
        a=1 if side=='Left' else -1;P=s.P;b=(P.rest[side+'Toes'].to_translation()-P.rest[side+'Foot'].to_translation())/s.S;Z=R3('Z',yaw);k=Z@b-Z@R3('X',pitch)@b;P.foot(side,s.v(x+k.x,y+k.y,.066+k.z),pitch=pitch,yaw=yaw,toes=pitch,knee=knee or (.45*a,-1,.1),plant=True,raw=True)
    def paws(s,k=0,l=(0,0,0),r=(0,0,0),curl=.45):
        """hands held in front of the chest, the way squirrels stand. l, r: moved by"""
        for (a,x),d in zip(SD,(l,r)):s.P.hand(a,s.v(.084*x+d[0],-.268+d[1],.478+d[2]),(-.45*x,-.62,-.62),(-.42*x,.62,-.55),(.9*x,.35,-.7),raw=True);s.fingers(a,curl,.35)
    def stand(s,crouch=0,arms=True):
        """how he stands between movements: low on his haunches, back rounded, hands at the chest"""
        P=s.P;s.hip(0,.035,.272-crouch,-7);P.turn('Spine',7);P.turn('Chest',9);P.turn('UpperChest',5);P.turn('Neck',-4);P.turn('Head',-9)
        for a,x in SD:s.plantfoot(a,.168*x,.075,yaw=7*x)
        if arms:s.paws()
        s.tails(9,8)
    def headto(s,pitch=0,yaw=0,roll=0,share=.35):
        """which way the head looks in the world, whatever the body does; the neck takes a share"""
        P=s.P;R_=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch)@P.rest['Head'].to_3x3();n=P.carry('Neck').to_3x3();t=R3('Z',yaw)@R3('X',pitch)@P.rest['Neck'].to_3x3();P.fixed['Neck']=n.to_quaternion().slerp(t.to_quaternion(),share).to_matrix();P.M={};P.fixed['Head']=R_;P.M={}
    def lowest(s,part):return float(s.skin(part)[:,2].min())
    def paw(s,side,x,y,pitch=0,yaw=0,z=None,curl=.12,elbow=None):
        """hand on the floor (z None) or in the air: place of the knuckles, fingers forward. pitch + lifts the wrist; on the floor the fingers stay flat while it does"""
        a=1 if side=='Left' else -1;P=s.P;T=lambda v:R3('Z',yaw)@R3('X',pitch)@Vector(v);d,n=T((0,-1,0)),T((0,0,-1));s.fingers(side,curl,.1);c=s.v(x,y,z if z is not None else .02);el=elbow or (.45*a,1,.15)
        if z is None:
            for f in P.FN:P.curl(side+f+'Proximal',-pitch+4);P.curl(side+f+'Distal',2)
        for _ in range(3 if z is None else 2):
            P.hand(side,c-d*.072*s.S,d,n,el,raw=True);l=s.lowest(side+'Hand')
            if z is None or l<0:c.z-=l
            if z is None:c.y+=s.v(0,y-.052,0).y-P.head(side+'MiddleDistal').y # the finger tips are what holds the floor
    def torso(s,y,z,slope,arch,x=0,yaw=0,roll=0):
        """on four legs. slope: 90 = back level, more = shoulders low. arch: + rounded, - hollow"""
        P=s.P;s.hip(x,y,z,slope-arch*1.05,yaw,roll);P.turn('Spine',arch*.55,-yaw*.5);P.turn('Chest',arch*.65,-yaw*.5);P.turn('UpperChest',arch*.45)
    def four(s,k=0):
        """standing on four legs, for test pictures: 0 still, 1 gathered, -1 stretched"""
        P=s.P;P.reset();s.torso(.14,.27+.03*abs(k),84-6*k*0,14+22*k);s.headto(4)
        for a,x in SD:s.plantfoot(a,.15*x,.10-.18*k+(.16 if k<0 else 0),yaw=6*x,pitch=0 if k>=0 else 45,toes=0 if k>=0 else 45);s.paw(a,.10*x,-.26+.10*max(k,0)+.14*min(k,0),pitch=10)
        s.tailset([30-4*i for i in range(9)])
