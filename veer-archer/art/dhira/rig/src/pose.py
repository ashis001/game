# Posing Dhira with numbers. Angles in degrees. Pitch + leans forward (legs: + swings back), yaw + turns to his left, roll + leans to his left.
import bpy,math,numpy as np
from mathutils import Vector,Matrix,Quaternion
R3=lambda ax,d:Matrix.Rotation(math.radians(d),3,ax)
class Pose:
    def __init__(s,arm):
        s.arm=arm;s.b=arm.data.bones;s.rest={b.name:b.matrix_local.copy() for b in s.b};s.par={b.name:b.parent.name if b.parent else None for b in s.b}
        s.order=[b.name for b in s.b];s.len={b.name:b.length for b in s.b};s.sole={};s.reset()
        o=bpy.data.objects.get('Dhira_Body')
        for d in(('Left','Right') if o else ()): # the skin under each foot, to keep it exactly on the floor
            g={x.index:x.name for x in o.vertex_groups};q=[(v.co,max(v.groups,key=lambda k:k.weight)) for v in o.data.vertices if v.groups and v.co.z<.09];s.sole[d]=[np.array([list(c-s.rest[d+n].to_translation()) for c,w in q if g[w.group]==d+n and w.weight>.5]) for n in('Foot','Toes')]
    def reset(s):s.rot={};s.loc={};s.fixed={};s.M={};s.keys={}
    # rot[bone]=(pitch,yaw,roll) in body axes, carried by the parent
    def turn(s,n,pitch=0,yaw=0,roll=0):s.rot[n]=(pitch,yaw,roll);s.M={}
    def carry(s,n):
        p=s.par[n]
        return s.mat(p)@s.rest[p].inverted()@s.rest[n] if p else s.rest[n].copy()
    def mat(s,n):
        if n in s.M:return s.M[n]
        m=s.carry(n);pos=m.to_translation()+Vector(s.loc.get(n,(0,0,0)))
        if n in s.fixed:q=s.fixed[n]
        else:
            q=m.to_3x3()
            if n in s.rot:
                p,y,r=s.rot[n];par=s.par[n];F=(s.mat(par).to_3x3()@s.rest[par].to_3x3().inverted()) if par else Matrix.Identity(3);q=F@R3('Z',y)@R3('Y',r)@R3('X',p)@F.inverted()@q
            if n in s.curl_:q=q@R3('Y',s.curl_[n][2])@R3('Z',s.curl_[n][1])@R3('X',s.curl_[n][0])
        s.M[n]=Matrix.Translation(pos)@q.to_4x4();return s.M[n]
    curl_={}
    def curl(s,n,x,z=0,y=0):s.curl_=dict(s.curl_);s.curl_[n]=(x,z,y);s.M={} # in the bone's own axes: x bends the joint
    def head(s,n):return s.mat(n).to_translation()
    def frame(s,y,z): # a bone pointing along y, bending towards z
        y=Vector(y).normalized();z=Vector(z);z=(z-y*z.dot(y)).normalized();x=y.cross(z);return Matrix((x,y,z)).transposed()
    def limb(s,up,lo,target,pole):
        """two-bone reach: the end of `lo` goes to target, the joint points towards pole"""
        S=s.carry(up).to_translation();T=Vector(target);a,b=s.len[up],s.len[lo];d=T-S;L=min(max(d.length,abs(a-b)+1e-4),(a+b)*.9995);d.normalize()
        c=(a*a+L*L-b*b)/(2*a*L);h=math.sqrt(max(0,1-c*c));p=Vector(pole);p=(p-d*p.dot(d)).normalized();yu=d*c+p*h;K=S+yu*a;yl=(S+d*L-K).normalized();x=yu.cross(yl)
        if x.length<1e-4:x=p.cross(d)
        x.normalize();s.fixed[up]=Matrix((x,yu,x.cross(yu))).transposed();s.fixed[lo]=Matrix((x,yl,x.cross(yl))).transposed();s.M={}
    def aim(s,n,y,z):s.fixed[n]=s.frame(y,z);s.M={}
    def foot(s,side,ankle,pitch=0,yaw=0,roll=0,toes=0,knee=None,plant=False):
        """ankle place in body space; pitch + points the toes down"""
        F=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch);T=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch-toes);ankle=Vector(ankle)
        if s.sole:
            A,b=s.sole[side];low=min((A@np.array(F).T)[:,2].min(),(F@(s.rest[side+'Toes'].to_translation()-s.rest[side+'Foot'].to_translation())).z+(b@np.array(T).T)[:,2].min())+ankle.z
            if low<0 or plant:ankle.z-=low
        k=Vector(knee) if knee else R3('Z',yaw)@Vector((.12 if side=='Left' else -.12,-1,0));s.limb(side+'UpperLeg',side+'LowerLeg',ankle,k)
        s.fixed[side+'Foot']=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch)@s.rest[side+'Foot'].to_3x3();s.fixed[side+'Toes']=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch-toes)@s.rest[side+'Toes'].to_3x3();s.M={}
    def hand(s,side,wrist,fingers,palm,elbow):s.limb(side+'UpperArm',side+'LowerArm',wrist,elbow);s.aim(side+'Hand',fingers,palm)
    def grip(s,side,centre,axis,palm,elbow,thumb_up=True):
        """close the hand round a bar: centre of the grip, bar direction (towards the thumb side), way the palm faces"""
        a=Vector(axis).normalized();P=Vector(palm);P=(P-a*P.dot(a)).normalized();h=side+'Hand';r=s.rest[h].inverted()@s.rest[side+'HandProp'];off=r.to_translation();ax=(r.to_3x3()@Vector((0,1,0)))
        # hand frame: y fingers, z palm, x across; the bar runs along +-x
        sx=1 if ax.x>0 else -1;x=a*sx;z=P;y=z.cross(x);q=Matrix((x,y,z)).transposed();s.fixed[h]=q;s.limb(side+'UpperArm',side+'LowerArm',Vector(centre)-q@off,elbow);s.M={};s.fist(side,1)
    FN=('Index','Middle','Ring','Little')
    def fist(s,side,k=1,spread=0,thumb=None):
        """0 open flat, 1 closed round a bar, 1.25 tight fist"""
        t=k if thumb is None else thumb
        for i,f in enumerate(s.FN):
            e=i*4*k;s.curl(side+f+'Metacarpal',(0,1,6,10)[i]*k);sp=(1.5-i)*spread*(1 if side=='Left' else -1);s.curl(side+f+'Proximal',62*k+e*.6-6*(1-k),sp);s.curl(side+f+'Intermediate',82*k-8*(1-k));s.curl(side+f+'Distal',52*k-10*(1-k))
        s.curl(side+'ThumbMetacarpal',22*t,0,0);s.curl(side+'ThumbProximal',34*t);s.curl(side+'ThumbDistal',44*t)
    def face(s,**k):s.keys.update(k)
    def tail(s,bend=0,sway=0,wave=0,ph=0,lift=0):
        for i in range(10):
            f=(i+1)/10;s.curl('Tail%d'%(i+1),bend*(.4+.6*f)+(lift if i<2 else 0)+wave*.6*math.sin(ph-i*.65),sway*(.4+.6*f)+wave*math.cos(ph-i*.6)*(.4+.8*f))
    def write(s,frame=None):
        """send the pose to Blender (and key it)"""
        for n in s.order:
            m=s.mat(n);c=s.carry(n);bm=c.inverted()@m;pb=s.arm.pose.bones[n];l,q,_=bm.decompose();pb.rotation_mode='QUATERNION'
            old=pb.rotation_quaternion.copy();q=q if frame is None or q.dot(s.last.get(n,q))>=0 else -q;s.last[n]=q.copy();pb.rotation_quaternion=q
            mv=n in('Root','Hips') or n in s.loc
            if mv:pb.location=l
            if frame is not None:
                pb.keyframe_insert('rotation_quaternion',frame=frame)
                if mv:pb.keyframe_insert('location',frame=frame)
        kb=bpy.data.objects['Dhira_Face'].data.shape_keys.key_blocks
        for k in kb[1:]:
            k.value=s.keys.get(k.name,0)
            if frame is not None:k.keyframe_insert('value',frame=frame)
    last={}
