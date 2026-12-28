# pose.py: posing any character with numbers. All places are written in Dhira's size and are fitted to the body at hand.
# Angles in degrees. Pitch + leans forward (legs: + swings back), yaw + turns to its left, roll + leans to its left.
import bpy,math,json,numpy as np
from mathutils import Vector,Matrix,Quaternion
R3=lambda ax,d:Matrix.Rotation(math.radians(d),3,ax)
DH=dict(SH=(.142,.008,.985),EL=(.292,.026,.79),WR=(.424,-.012,.602),HP=(.066,.004,.655),KN=(.092,-.02,.375),AN=(.106,.022,.095),head=1.115,top=1.46) # Dhira, the ruler for every movement
def find():
    """the character in this file: armature object, stored facts, meshes"""
    a=next(o for o in bpy.data.objects if o.type=='ARMATURE' and 'info' in o);return a,json.loads(a['info'])
class Pose:
    def __init__(s,arm=None):
        s.arm,s.info=find() if arm is None else (arm,json.loads(arm['info']));N=s.arm.name;s.b=s.arm.data.bones;s.rest={b.name:b.matrix_local.copy() for b in s.b};s.par={b.name:b.parent.name if b.parent else None for b in s.b}
        s.order=[b.name for b in s.b];s.len={b.name:b.length for b in s.b};s.sole={};s.last={};s.curl_={};s.reset();D=bpy.data.objects;s.body=D.get(N+'_Body');s.facemesh=D.get(N+'_Face')
        J=s.info['J'];d=lambda a,b,q:math.dist(q[a],q[b]);s.kl=(d('HP','KN',J)+d('KN','AN',J))/(d('HP','KN',DH)+d('KN','AN',DH));s.ka=(d('SH','EL',J)+d('EL','WR',J))/(d('SH','EL',DH)+d('EL','WR',DH))
        s.J=J;s.out=s.info.get('arm_out',0.);s.wide=s.info.get('stance',1.);s.ktorso=(J['SH'][2]-J['HP'][2])/(DH['SH'][2]-DH['HP'][2])
        for d in(('Left','Right') if s.body else ()): # the skin under each foot, to keep it exactly on the floor
            g={x.index:x.name for x in s.body.vertex_groups};lim=J['AN'][2]*1.05;q=[(v.co,max(v.groups,key=lambda k:k.weight)) for v in s.body.data.vertices if v.groups and v.co.z<lim]
            s.sole[d]=[np.array([list(c-s.rest[d+n].to_translation()) for c,w in q if g[w.group]==d+n and w.weight>.5]) for n in('Foot','Toes')]
            assert all(len(x) for x in s.sole[d]),d+' foot has no skin on its Foot or Toes bone'
    # ---- Dhira's places -> this body
    def fh(s,side,p):
        """hand place: same direction and stretch from the shoulder as Dhira's"""
        x=1 if side=='Left' else -1;S=Vector((s.J['SH'][0]*x,*s.J['SH'][1:]));d=(Vector(p)-Vector((DH['SH'][0]*x,*DH['SH'][1:])))*s.ka;q=S+d;low=max(0,min(1,(S.z-q.z)/(.35*s.ka)));q.x+=x*s.out*low;return q
    def ff(s,side,p):
        """ankle place"""
        x=1 if side=='Left' else -1;return Vector((x*s.J['AN'][0]*s.wide+(p[0]-x*DH['AN'][0])*s.kl,s.J['AN'][1]+(p[1]-DH['AN'][1])*s.kl,s.J['AN'][2]+(p[2]-DH['AN'][2])*s.kl))
    def hips(s,x,y,z):s.loc['Hips']=(x*s.kl,y*s.kl,z*s.kl);s.M={}
    def reset(s):s.rot={};s.loc={};s.fixed={};s.M={};s.keys={};s.curl_={}
    def has(s,n):return n in s.rest
    # rot[bone]=(pitch,yaw,roll) in body axes, carried by the parent
    def turn(s,n,pitch=0,yaw=0,roll=0):
        if n in s.rest:s.rot[n]=(pitch,yaw,roll);s.M={}
    def carry(s,n):p=s.par[n];return s.mat(p)@s.rest[p].inverted()@s.rest[n] if p else s.rest[n].copy()
    def mat(s,n):
        if n in s.M:return s.M[n]
        m=s.carry(n);pos=m.to_translation()+Vector(s.loc.get(n,(0,0,0)))
        if n in s.fixed:q=s.fixed[n]
        else:
            q=m.to_3x3()
            if n in s.rot:p,y,r=s.rot[n];par=s.par[n];F=(s.mat(par).to_3x3()@s.rest[par].to_3x3().inverted()) if par else Matrix.Identity(3);q=F@R3('Z',y)@R3('Y',r)@R3('X',p)@F.inverted()@q
            if n in s.curl_:q=q@R3('Y',s.curl_[n][2])@R3('Z',s.curl_[n][1])@R3('X',s.curl_[n][0])
        s.M[n]=Matrix.Translation(pos)@q.to_4x4();return s.M[n]
    def curl(s,n,x,z=0,y=0): # in the bone's own axes: x bends the joint
        if n in s.rest:s.curl_[n]=(x,z,y);s.M={}
    def head(s,n):return s.mat(n).to_translation()
    def frame(s,y,z):y=Vector(y).normalized();z=Vector(z);z=(z-y*z.dot(y)).normalized();x=y.cross(z);return Matrix((x,y,z)).transposed()
    def limb(s,up,lo,target,pole):
        """two-bone reach: the end of `lo` goes to target, the joint points towards pole"""
        S=s.carry(up).to_translation();T=Vector(target);a,b=s.len[up],s.len[lo];d=T-S;L=min(max(d.length,abs(a-b)+1e-4),(a+b)*.9995);d.normalize();c=(a*a+L*L-b*b)/(2*a*L);h=math.sqrt(max(0,1-c*c));p=Vector(pole);p=(p-d*p.dot(d)).normalized();yu=d*c+p*h;K=S+yu*a;yl=(S+d*L-K).normalized();x=yu.cross(yl)
        if x.length<1e-4:x=p.cross(d)
        x.normalize();s.fixed[up]=Matrix((x,yu,x.cross(yu))).transposed();s.fixed[lo]=Matrix((x,yl,x.cross(yl))).transposed();s.M={}
    def aim(s,n,y,z):s.fixed[n]=s.frame(y,z);s.M={}
    def foot(s,side,ankle,pitch=0,yaw=0,roll=0,toes=0,knee=None,plant=False,raw=False):
        """ankle place in Dhira's size (raw=True: real metres); pitch + points the toes down"""
        F=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch);T=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch-toes);ankle=Vector(ankle) if raw else s.ff(side,ankle)
        if s.sole:
            A,b=s.sole[side];low=min((A@np.array(F).T)[:,2].min(),(F@(s.rest[side+'Toes'].to_translation()-s.rest[side+'Foot'].to_translation())).z+(b@np.array(T).T)[:,2].min())+ankle.z
            if low<0 or plant:ankle.z-=low
        k=Vector(knee) if knee else R3('Z',yaw)@Vector((.12 if side=='Left' else -.12,-1,0));s.limb(side+'UpperLeg',side+'LowerLeg',ankle,k);s.fixed[side+'Foot']=F@s.rest[side+'Foot'].to_3x3();s.fixed[side+'Toes']=T@s.rest[side+'Toes'].to_3x3();s.M={}
    def hand(s,side,wrist,fingers,palm,elbow,raw=False):s.limb(side+'UpperArm',side+'LowerArm',Vector(wrist) if raw else s.fh(side,wrist),elbow);s.aim(side+'Hand',fingers,palm)
    def grip(s,side,centre,axis,palm,elbow,raw=False):
        """close the hand round a bar: centre of the grip, bar direction (towards the thumb side), way the palm faces"""
        a=Vector(axis).normalized();P=Vector(palm);P=(P-a*P.dot(a)).normalized();h=side+'Hand';r=s.rest[h].inverted()@s.rest[side+'HandProp'];off=r.to_translation();ax=(r.to_3x3()@Vector((0,1,0)));sx=1 if ax.x>0 else -1;x=a*sx;y=P.cross(x);q=Matrix((x,y,P)).transposed();s.fixed[h]=q
        c=Vector(centre) if raw else s.fh(side,Vector(centre));s.limb(side+'UpperArm',side+'LowerArm',c-q@off,elbow);s.M={};s.fist(side,1)
    FN=('Index','Middle','Ring','Little')
    def fist(s,side,k=1,spread=0,thumb=None):
        """0 open flat, 1 closed round a bar, 1.25 tight fist"""
        t=k if thumb is None else thumb
        for i,f in enumerate(s.FN):e=i*4*k;s.curl(side+f+'Metacarpal',(0,1,6,10)[i]*k);sp=(1.5-i)*spread*(1 if side=='Left' else -1);s.curl(side+f+'Proximal',62*k+e*.6-6*(1-k),sp);s.curl(side+f+'Intermediate',82*k-8*(1-k));s.curl(side+f+'Distal',52*k-10*(1-k))
        s.curl(side+'ThumbMetacarpal',22*t,0,0);s.curl(side+'ThumbProximal',34*t);s.curl(side+'ThumbDistal',44*t)
    def face(s,**k):s.keys.update(k)
    def tail(s,bend=0,sway=0,wave=0,ph=0,lift=0):
        n=sum(b.startswith('Tail') for b in s.rest)
        for i in range(n):f=(i+1)/n;j=i*10/n;s.curl('Tail%d'%(i+1),(bend*(.4+.6*f)+(lift if i<2 else 0)+wave*.6*math.sin(ph-j*.65))*10/n,(sway*(.4+.6*f)+wave*math.cos(ph-j*.6)*(.4+.8*f))*10/n)
    def write(s,frame=None):
        """send the pose to Blender (and key it)"""
        for n in s.order:
            m=s.mat(n);bm=s.carry(n).inverted()@m;pb=s.arm.pose.bones[n];l,q,_=bm.decompose();pb.rotation_mode='QUATERNION';q=q if frame is None or q.dot(s.last.get(n,q))>=0 else -q;s.last[n]=q.copy();pb.rotation_quaternion=q;mv=n in('Root','Hips') or n in s.loc
            if mv:pb.location=l
            if frame is not None:
                pb.keyframe_insert('rotation_quaternion',frame=frame)
                if mv:pb.keyframe_insert('location',frame=frame)
        if s.facemesh and s.facemesh.data.shape_keys:
            for k in s.facemesh.data.shape_keys.key_blocks[1:]:
                k.value=s.keys.get(k.name,0)
                if frame is not None:k.keyframe_insert('value',frame=frame)
