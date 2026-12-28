# kpose.py: what pose.py needs to know about this body. He rests in his fighting pose: feet turned out, two hands closed round a handle, three arms of different length.
# Importing this file changes the Pose class; everything written for other characters (moves.py, test_poses.py) then works on him.
#   sides: 'Left' = burning arm, 'Right' = mace arm, 'Third' = sword arm
import os,json;import pose;from pose import *
_J=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'joints.json')))['arms'];FN4=('Index','Middle','Ring','Little');X_=lambda side:1 if side=='Left' else -1
def _open(P,side):
    """how each finger bone turns from the sculpted hand to the open hand, in the bone's own axes"""
    a=_J[side];o=a['open'];out={};D_=lambda p,q:(Vector(q)-Vector(p)).normalized()
    for names,rest,op in [([side+f+n for n in('Proximal','Intermediate','Distal')],r[1:],q[1:]) for f,r,q in zip(FN4,a['fingers'],o['fingers'])]+[([side+n for n in('ThumbMetacarpal','ThumbProximal','ThumbDistal')],a['thumb'],o['thumb'])]:
        Rp=Matrix.Identity(3)
        for k,n in enumerate(names):R=(Rp@D_(rest[k],rest[k+1])).rotation_difference(D_(op[k],op[k+1])).to_matrix()@Rp;B=P.rest[n].to_3x3();out[n]=(B.inverted()@Rp.inverted()@R@B).to_quaternion();Rp=R
    return out
def _data(s):
    if hasattr(s,'k_'):return s.k_
    k=s.k_={};k['yaw']={a:math.degrees(v) for a,v in s.info['yaw'].items()};k['open']={a:_open(s,a) for a in('Left','Right','Third')};k['len']={a:s.len[a+'UpperArm']+s.len[a+'LowerArm'] for a in('Left','Right','Third')}
    for a in('Left','Right'): # soles as if the feet pointed straight ahead
        R=np.array(R3('Z',-k['yaw'][a]))
        if s.sole:s.sole[a]=[q@R.T for q in s.sole[a]]
    return k
def fh(s,side,p):
    x=X_(side);k=_data(s)['len'][side]/.4797;S=s.rest[side+'UpperArm'].to_translation();return S+(Vector(p)-Vector((DH['SH'][0]*x,*DH['SH'][1:])))*k
def foot(s,side,ankle,pitch=0,yaw=0,roll=0,toes=0,knee=None,plant=False,raw=False):
    """as in pose.py, with yaw counted from straight ahead"""
    U=R3('Z',-_data(s)['yaw'][side]);F=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch);T=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch-toes);ankle=Vector(ankle) if raw else s.ff(side,ankle)
    if s.sole:
        A,b=s.sole[side];tip=U@(s.rest[side+'Toes'].to_translation()-s.rest[side+'Foot'].to_translation());low=min((A@np.array(F).T)[:,2].min(),(F@tip).z+(b@np.array(T).T)[:,2].min())+ankle.z
        if low<0 or plant:ankle.z-=low
    k=Vector(knee) if knee else R3('Z',yaw)@Vector((.10*X_(side),-1,0));s.limb(side+'UpperLeg',side+'LowerLeg',ankle,k);s.fixed[side+'Foot']=F@U@s.rest[side+'Foot'].to_3x3();s.fixed[side+'Toes']=T@U@s.rest[side+'Toes'].to_3x3();s.M={}
def fist(s,side,k=1,spread=0,thumb=None):
    """0 open, 1 closed round a handle, more = tight. The burning hand rests as a claw at .45"""
    op=_data(s)['open'][side];t=k if thumb is None else thumb;sp=1 if side=='Left' else -1;mid=.45 if side=='Left' else 1.;more=((54,50,16),(26,30,34)) if side=='Left' else ((14,12,10),(8,10,10));wide=max(1-mid,.35)
    for i,f in enumerate(FN4+('Thumb',)):
        v=t if f=='Thumb' else k
        for j,n in enumerate(('Metacarpal','Proximal','Distal') if f=='Thumb' else('Proximal','Intermediate','Distal')):
            n=side+f+n;q=Quaternion().slerp(op[n],max(0,min(1.3,1-v/mid)));e=q.to_matrix().to_euler('XZY');c=max(0,(v-mid)/wide)*more[f=='Thumb'][j];s.curl(n,math.degrees(e.x)+c,math.degrees(e.z)+((1.5-i)*spread*sp if j==0 and f!='Thumb' else 0),math.degrees(e.y))
def _roll(s,side):
    """the forearm takes half of the hand's turn, so the wrist does not wring"""
    lo,h=side+'LowerArm',side+'Hand';L=s.fixed[lo];Lh=s.mat(h).to_3x3()@(s.rest[lo].to_3x3().inverted()@s.rest[h].to_3x3()).inverted();q=(L.inverted()@Lh).to_quaternion();a=math.degrees(2*math.atan2(q.y,q.w));a=(a+180)%360-180;s.fixed[lo]=L@R3('Y',a*.5);s.M={}
def hand(s,side,wrist,fingers,palm,elbow,raw=False):s.limb(side+'UpperArm',side+'LowerArm',Vector(wrist) if raw else s.fh(side,wrist),elbow);s.aim(side+'Hand',fingers,palm);_roll(s,side)
def grip(s,side,centre,axis,palm,elbow,raw=False,tight=1):
    """hold a bar. palm=None: the hand turns by itself so that the wrist stays straight"""
    a=Vector(axis).normalized();h=side+'Hand';r=s.rest[h].inverted()@s.rest[side+'HandProp'];off=r.to_translation();lx=(r.to_3x3()@Vector((0,1,0))).normalized();lz=Vector((0,0,1));lz=(lz-lx*lz.dot(lx)).normalized();Lm=Matrix((lx,lz,lx.cross(lz))).transposed();c=Vector(centre) if raw else s.fh(side,Vector(centre));P=Vector(palm) if palm else None;w=c
    for it in range(1 if P else 5):
        if P is None:
            s.limb(side+'UpperArm',side+'LowerArm',w,elbow);f=(w-s.head(side+'LowerArm')).normalized();x=f-a*f.dot(a)
            z=(x.cross(a) if side=='Left' else a.cross(x)).normalized()
        else:z=(P-a*P.dot(a)).normalized()
        s.fixed[h]=Matrix((a,z,a.cross(z))).transposed()@Lm.inverted();w=c-s.fixed[h]@off
    s.limb(side+'UpperArm',side+'LowerArm',w,elbow);s.M={};_roll(s,side);s.fist(side,tight)
def reach(s,side,v,elbow,fingers=None,palm=None):
    """hand placed from the shoulder: v in metres. Without fingers the hand keeps its place on the forearm"""
    S=s.head(side+'UpperArm');w=S+Vector(v);s.limb(side+'UpperArm',side+'LowerArm',w,elbow);
    if fingers is not None:s.aim(side+'Hand',fingers,palm);_roll(s,side)
def wield(s,side,v,axis,elbow,palm=None,tight=1):
    """weapon grip placed from the shoulder, v in metres"""
    s.grip(side,s.head(side+'UpperArm')+Vector(v),axis,palm,elbow,raw=True,tight=tight)
def rest_arm(s,side,off=(0,0,0),turn=(0,0,0),base='UpperChest',keep=1.):
    """the sculpted arm, carried by the chest, moved by off (metres) and turned a little"""
    B=s.mat(base)@s.rest[base].inverted();Bq=Matrix.Identity(3).to_quaternion().slerp(B.to_quaternion(),keep).to_matrix();h=side+'Hand';pv=s.rest[side+'HandProp'].to_translation();T=R3('Z',turn[2])@R3('Y',turn[1])@R3('X',turn[0]);c=B@pv+Vector(off);w=c+Bq@T@(s.rest[h].to_translation()-pv);e=s.rest[side+'LowerArm'].to_translation();m=(s.rest[side+'UpperArm'].to_translation()+s.rest[h].to_translation())/2;s.limb(side+'UpperArm',side+'LowerArm',w,Bq@(e-m));s.fixed[h]=Bq@T@s.rest[h].to_3x3();s.M={};_roll(s,side)
_write=pose.Pose.write
def write(s,frame=None):
    """shoulder guards follow the arm by a third, knee plates by half"""
    def part(n,up,lo,k):
        if n in s.rest:A=s.mat(up).to_3x3()@s.rest[up].to_3x3().inverted();B=s.mat(lo).to_3x3()@s.rest[lo].to_3x3().inverted();q=Quaternion().slerp((A.inverted()@B).to_quaternion(),k);s.fixed[n]=A@q.to_matrix()@s.rest[n].to_3x3();s.M={}
    for a in('Left','Right'):part(a+'Guard',a+'Shoulder',a+'UpperArm',.30);part(a+'Knee',a+'UpperLeg',a+'LowerLeg',.5)
    _write(s,frame)
for f in(fh,foot,fist,hand,grip,reach,wield,rest_arm,write):setattr(pose.Pose,f.__name__,f)
