# borrow.py: plays the CC0 movements in kit/borrowed/ (made by Quaternius for an ordinary human) on any of our bodies.
# In a character's src/moves_extra.py:   from borrow import *;   borrow('Sword_Regular_Combo','SwordCombo',P,clip)   list: python3 borrow.py
# Joint directions are taken over, lengths are ours; feet are placed on the floor again. right='fist' keeps the right hand closed round its weapon, 'own' takes the borrowed fingers.
import os,sys,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__));LIB={}
def plain(n):
    """the first pack's bone names in the second pack's words"""
    if not n.startswith('DEF-'):return n
    n=n[4:].replace('.L','_l').replace('.R','_r').replace('f_','').replace('.0','_0')
    for a,b in(('hips','pelvis'),('spine_00','spine_0'),('neck','neck_01'),('head','Head'),('shoulder','clavicle'),('upper_arm','upperarm'),('forearm','lowerarm'),('shin','calf'),('toe','ball')):n=n.replace(a,b)
    return n
def library():
    if not LIB:
        for f in sorted(os.listdir(HERE+'/borrowed')):
            if f.endswith('.npz'):
                z=np.load(HERE+'/borrowed/'+f)
                for k in z.files:
                    if k.startswith('m_'):LIB[k[2:]]=(z,k)
    return LIB
def borrow(src,name,P,clip,loop=None,right='fist',left='own',a=0,b=None,speed=0,rate=1.,after=None):
    """a, b: first and last frame to use; rate 1.2 = faster; after(P,f) adds face, tail or changes on top"""
    # src 'A+B': one movement after the other
    from mathutils import Vector,Matrix,Quaternion
    src=src.split('+');z,k=library()[src[0]];names=[plain(str(n)) for n in z['names']];I={n:i for i,n in enumerate(names)};rest=z['rest'];M=np.concatenate([z['m_'+q] for q in src])[a:b];src=src[0];n=len(M);loop=src.endswith('_Loop') if loop is None else loop
    pos=lambda r,x:Vector(map(float,r[I[x]][:3]));rot=lambda r,x:Quaternion(tuple(map(float,r[I[x]][3:]))).to_matrix();T=lambda x:P.rest[x].to_translation();TR=lambda x:P.rest[x].to_3x3()
    def frame(d,s):d=d.normalized();w=s.cross(d).normalized();return Matrix((d,w,d.cross(w))).transposed()
    leg=lambda f,h,q,c:(f(h)-f(q)).length+(f(q)-f(c)).length;R=lambda x:pos(rest,x);kleg=leg(T,'LeftUpperLeg','LeftLowerLeg','LeftFoot')/leg(R,'thigh_l','calf_l','foot_l')
    body=dict(Hips='pelvis',Spine='spine_01',Chest='spine_02',UpperChest='spine_03',Neck='neck_01',Head='Head');lim=[];A={}
    for S,s in(('Left','_l'),('Right','_r')):
        body[S+'Shoulder']='clavicle'+s
        for t,c,x,y in((S+'UpperArm',S+'LowerArm','upperarm'+s,'lowerarm'+s),(S+'LowerArm',S+'Hand','lowerarm'+s,'hand'+s)):A[t]=(T(c)-T(t)).rotation_difference(R(y)-R(x)).to_matrix();lim.append((t,x))
        H=frame(R('middle_01'+s)-R('hand'+s),R('index_01'+s)-R('pinky_01'+s))@frame(T(S+'MiddleProximal')-T(S+'Hand'),T(S+'IndexProximal')-T(S+'LittleProximal')).transposed();A[S+'Hand']=H;lim.append((S+'Hand','hand'+s))
        if (right if S=='Right' else left)=='own':
            for f,g in(('Index','index'),('Middle','middle'),('Ring','ring'),('Little','pinky'),('Thumb','thumb')):
                for i,j in enumerate(('Metacarpal','Proximal','Distal') if f=='Thumb' else('Proximal','Intermediate','Distal')):
                    t=S+f+j;e='%s_%02d'%(g,i+2)+('_leaf' if i==2 else '')+s;x='%s_%02d%s'%(g,i+1,s);dv=R(e)-R(x) if e in I else R(x)-R('%s_%02d%s'%(g,i,s))
                    if t in P.rest:A[t]=(H@(TR(t)@Vector((0,1,0)))).rotation_difference(dv).to_matrix()@H;lim.append((t,x))
    N=max(2,round((n-1)/rate))
    def pose(t,f):
        u=(t if loop else min(1,f/N))*(n-1);i=min(int(u),n-2);w=u-i;m=M[i].copy();o=M[i+1];sg=np.where((m[:,3:]*o[:,3:]).sum(1)<0,-1,1)[:,None];q=(1-w)*m[:,3:]+w*sg*o[:,3:];m[:,:3]=(1-w)*m[:,:3]+w*o[:,:3];m[:,3:]=q/np.linalg.norm(q,axis=1,keepdims=True)
        F=rot(rest,'root')@rot(m,'root').transposed();o0,o1=pos(rest,'root'),pos(m,'root');o1.z=o0.z;at=lambda x:F@(pos(m,x)-o1)+o0;D=lambda x:F@rot(m,x)@rot(rest,x).transposed()
        for t_,x in body.items():
            if t_ in P.rest:P.fixed[t_]=D(x)@TR(t_)
        P.loc['Hips']=(at('pelvis')-R('pelvis'))*kleg
        for t_,x in lim:P.fixed[t_]=D(x)@A[t_]@TR(t_)
        P.M={}
        for S,s in(('Left','_l'),('Right','_r')):
            if (right if S=='Right' else left)=='fist':P.fist(S,1)
            an=T(S+'Foot')+(at('foot'+s)-R('foot'+s))*kleg;ft,to=D('foot'+s),D('ball'+s)
            if P.sole:
                p,q=P.sole[S];low=min((p@np.array(ft).T)[:,2].min(),(ft@(T(S+'Toes')-T(S+'Foot'))).z+(q@np.array(to).T)[:,2].min())+an.z;an.z-=min(low,0)
            hp=at('thigh'+s);kn=at('calf'+s);ak=at('foot'+s);l=(ak-hp).normalized();pole=(kn-hp)-l*(kn-hp).dot(l);pole=pole if pole.length>.012 else ft@Vector((0,-1,0));P.limb(S+'UpperLeg',S+'LowerLeg',an,pole);P.fixed[S+'Foot']=ft@TR(S+'Foot');P.fixed[S+'Toes']=to@TR(S+'Toes');P.M={}
        P.tail(5,8*np.sin(6.283*t) if loop else 6*np.sin(f*.15),4,f*.2)
        if after:after(P,f)
    clip(name,N,loop,speed,scale=False)(pose)
if __name__=='__main__':
    for k,(z,q) in sorted(library().items()):print('%-32s %.1f s'%(k,(len(z[q])-1)/30))
