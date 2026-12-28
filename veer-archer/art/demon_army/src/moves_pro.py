# moves_pro.py: movements made by a professional animator (kit/borrowed, CC0, Quaternius) on the army's own bodies. Run at the end of moves_army.py for those who walk on two legs.
# What is taken over is how far every joint moves away from an ordinary person standing still; the army's own sculpted pose is that "standing still". So hunch, wide feet and the way a weapon is held stay.
import borrow as BO
from mathutils import Quaternion
def pro(src,name,a=0,b=None,loop=None,rate=1.,arms=1.,low_=0.,lean=0.,deep=1.,left=1.,feet_=1.,over=None,extra=None,ref='Idle_Loop',back_=0.,in_=0.,torso=1.,head=.45,roll_=0.):
    """a, b: frames to use; rate: faster; arms: how much of the arm movement; deep: how much of the body's up and down; low_: stands deeper, in leg lengths; lean: degrees forward; torso, head: how much of the turning of body and head (a hunched body bows less); roll_: start a loop at this share of it; back_: seconds to melt back to the first pose at the end; in_: seconds to melt in from it. src 'A+B': one after the other"""
    src=src.split('+');z,k=BO.library()[src[0]];zr,kr=BO.library()[ref];nm=[BO.plain(str(n)) for n in z['names']];I={n:i for i,n in enumerate(nm)};nr=[BO.plain(str(n)) for n in zr['names']];Ir={n:i for i,n in enumerate(nr)};M=np.concatenate([z['m_'+q] for q in src])[a:b];src=src[0];M=np.concatenate([M[int(roll_*len(M)):],M[:int(roll_*len(M))]]) if roll_ else M;n=len(M);loop=src.endswith('_Loop') if loop is None else loop;R=zr[kr][0]
    pos=lambda r,x,J=I:Vector(map(float,r[J[x]][:3]));rot=lambda r,x,J=I:Quaternion(tuple(map(float,r[J[x]][3:]))).to_matrix();rest=z['rest'];rr=zr['rest']
    def world(r,rs,J):
        Fm=rot(rs,'root',J)@rot(r,'root',J).transposed();o0,o1=pos(rs,'root',J),pos(r,'root',J);o1.z=o0.z
        return (lambda x:Fm@(pos(r,x,J)-o1)+o0),(lambda x:Fm@rot(r,x,J)@rot(rs,x,J).transposed())
    atR,DR=world(R,rr,Ir);leg=(atR('thigh_l')-atR('calf_l')).length+(atR('calf_l')-atR('foot_l')).length;kl_=((T0('LeftUpperLeg')-T0('LeftLowerLeg')).length+(T0('LeftLowerLeg')-T0('LeftFoot')).length)/leg
    B=dict(Hips='pelvis',Spine='spine_01',Chest='spine_02',UpperChest='spine_03',Neck='neck_01',Head='Head');AR={}
    for S_,s in(('Left','_l'),('Right','_r')):B[S_+'Shoulder']='clavicle'+s;AR.update({S_+'UpperArm':'upperarm'+s,S_+'LowerArm':'lowerarm'+s,S_+'Hand':'hand'+s})
    INV={x:DR(x).transposed() for x in [*B.values(),*AR.values(),'foot_l','foot_r','ball_l','ball_r']};N=max(2,round((n-1)/rate));part_=lambda m,w:Quaternion().slerp(m.to_quaternion(),w).to_matrix()
    def pose(t,f):
        u=(t if loop else min(1,f/N))*(n-1);i=min(int(u),n-2);w=u-i;m=M[i].copy();o=M[i+1];sg=np.where((m[:,3:]*o[:,3:]).sum(1)<0,-1,1)[:,None];q=(1-w)*m[:,3:]+w*sg*o[:,3:];m[:,:3]=(1-w)*m[:,:3]+w*o[:,:3];m[:,3:]=q/np.linalg.norm(q,axis=1,keepdims=True)
        fade=(1. if not back_ else 1-ease(max(0,(f-(N-back_*30))/(back_*30))))*(1. if not in_ else ease(f/(in_*30)));at,D=world(m,rest,I);dl=lambda x:D(x)@INV[x]
        for t_,x in B.items():P.fixed[t_]=(R3('X',lean*fade*(.3 if t_=='Hips' else 1. if t_ in('Chest','UpperChest','LeftShoulder','RightShoulder') else .6 if t_=='Spine' else .5)))@part_(dl(x),fade*(1. if t_=='Hips' else head if t_ in('Neck','Head') else torso))@R0[t_].to_3x3()
        h=(at('pelvis')-atR('pelvis'))*kl_*fade;P.loc['Hips']=Vector((h.x,h.y,h.z*deep-low_*KL*fade));P.M={}
        for t_,x in AR.items():
            g=(left if t_.startswith('Left') else 1.)*arms*fade;P.fixed[t_]=(R3('X',lean*fade)@part_(dl(x),1.) if g>=.999 else part_(chest().to_3x3(),1).lerp(R3('X',lean*fade)@dl(x),g).to_quaternion().to_matrix())@R0[t_].to_3x3()
        P.M={}
        for S_,s in(('Left','_l'),('Right','_r')):
            d=(at('foot'+s)-atR('foot'+s))*kl_*feet_*fade;ft=part_(dl('foot'+s),fade);an=ANK0[S_]+d;so=P.sole;kn=R3('Z',0)@KNEE[S_]
            for _ in range(3):
                P.sole={};P.limb(S_+'UpperLeg',S_+'LowerLeg',an,ft@KNEE[S_]);P.fixed[S_+'Foot']=ft@R0[S_+'Foot'].to_3x3();P.fixed[S_+'Toes']=part_(dl('ball'+s),fade)@R0[S_+'Toes'].to_3x3();P.M={};z_=low(SOLE[S_])
                if z_>=-1e-4:break
                an=an-Vector((0,0,z_))
            P.sole=so
        if over:over(t,f,fade)
        else:
            if KIND=='club':clear('Right')
        if KIND=='staff':clear('Left')
        P.M={};tail(4,8*sin(6.283*t) if loop else 6*sin(f*.15),5,f*.2)
        if extra:extra(t,f,fade)
    clip(name,N,loop,0,scale=False)(pose)
def hold(sp=None,**k):
    """what the hands hold while the body moves: the shaman's staff, the lizard's spear"""
    def f(t,fr,fade):
        if KIND=='staff':
            v=sp(t,fr) if sp else {};place('Right',v.get('o',(0,0,0)),R3('X',v.get('p',0)),v.get('free',1.))
        if KIND=='spear':
            v=sp(t,fr) if sp else {};spear(v.get('o',(0,0,0)),v.get('w',0),v.get('p',0))
    return f
def ks(*K):return lambda t,f:{a:(b if np.ndim(b) else float(b)) for a,b in keys(f,*K).items()}
BIG_=INFO['name'] in('CaveTroll','Minotaur')
if KIND=='club':
    pro('Sword_Idle','Guard',loop=True,rate=.75,low_=.03,lean=-3,torso=.5,head=.1)
    pro('Idle_Loop','Idle',rate=.8,lean=1,low_=.02)
    if INFO['name']=='CaveTroll':pro('Zombie_Walk_Fwd_Loop','Walk',rate=.72,lean=-6,arms=.35,left=1.,torso=.45,head=.1)
    else:pro('Walk_Loop','Walk',rate=.9,lean=0,low_=.02,head=.2)
    pro('Jog_Fwd_Loop','Run',rate=.85,lean=-2,low_=.03,arms=.8,torso=.7,head=.0)
    pro('Sword_Attack','Slash1',rate=1.0,lean=0,back_=.35,torso=.8,head=.5);pro('TreeChopping_Loop','Slash2',loop=False,rate=.85,lean=0,back_=.35,roll_=.45,head=.4,low_=.05);pro('Melee_Hook','Slash3',rate=.55,lean=0,back_=.3,head=.3,torso=.75)
    pro('Hit_Chest','Hit',rate=.62,back_=.25);pro('Hit_Head','Hit2',rate=.62,back_=.25);pro('Idle_Rail_Call','Taunt',ref='Idle_Rail_Call',rate=1.1,lean=-9,back_=.35,torso=1.,head=.8)
if KIND=='staff':
    st=lambda t,f:dict(o=(0,.02*sin(6.283*t),.012*sin(12.57*t)),p=2*sin(6.283*t))
    pro('Idle_Loop','Idle',lean=2,over=hold(st),low_=.02);pro('Spell_Simple_Idle_Loop','Guard',lean=3,over=hold(st),low_=.02)
    q_=.55
    def carry(t,f):
        qq=(t+.25)%1;V=.95*KL*q_;y=V*(.5-qq/q_) if qq<q_ else V*(-.5+ease((qq-q_)/(1-q_)));return dict(o=(0,-.0+y*.3/KA,.10*max(0,sin(pi*(qq-q_)/(1-q_))) if qq>q_ else 0),p=-math.degrees(math.atan2(-y*.65,.8*T0('RightHand').z)))
    pro('Walk_Loop','Walk',rate=1.1,lean=5,over=hold(carry));pro('Jog_Fwd_Loop','Run',rate=1.05,lean=4,torso=.6,head=0,over=hold(lambda t,f:dict(o=(-.02,-.05,.22+.04*sin(12.57*t)),p=24+6*sin(6.283*t),free=.3)))
    pro('Spell_Simple_Shoot','Slash1',rate=.42,lean=4,back_=.3,over=hold(ks((0,dict(o=N3,p=0.)),(9,dict(o=(-.03,.05,.40),p=-14.)),(16,dict(o=(.05,-.22,.25),p=34.)),(24,dict(p=30.)),(36,dict(o=N3,p=0.)))))
    pro('OverhandThrow','Slash2',rate=1.05,lean=3,back_=.3,over=hold(ks((0,dict(o=N3,p=0.)),(14,dict(o=(0,.04,.12),p=-6.)),(22,dict(o=(0,-.05,.05),p=8.)),(37,dict(o=N3,p=0.)))))
    pro('Hit_Chest','Hit',rate=.62,back_=.25,over=hold());pro('Hit_Head','Hit2',rate=.62,back_=.25,over=hold());pro('Idle_Rail_Call','Taunt',ref='Idle_Rail_Call',rate=1.2,back_=.35,lean=-7,torso=1.,head=.8,over=hold(ks((0,dict(o=N3,p=0.)),(18,dict(o=(0,0,.45),p=-8.)),(26,dict(o=(0,0,.40),p=6.)),(34,dict(o=(0,0,.46),p=-6.)),(42,dict(o=(0,0,.40),p=6.)),(62,dict(o=N3,p=0.)))))
if KIND=='spear':
    st=lambda t,f:dict(o=(0,0,.012*sin(12.57*t)),w=1.5*sin(6.283*t),p=1.*sin(12.57*t))
    pro('Idle_Loop','Idle',lean=1,over=hold(st),low_=.03);pro('Sword_Idle','Guard',loop=True,rate=.9,lean=3,torso=.45,head=.1,over=hold(lambda t,f:dict(o=(0,-.03,.05),w=-12+2*sin(6.283*t),p=1.5*sin(12.57*t))),low_=.08)
    pro('Walk_Loop','Walk',rate=1.15,lean=5,over=hold(lambda t,f:dict(o=(0,0,.015*sin(12.57*t)),w=4*sin(6.283*t),p=2*sin(12.57*t))),low_=.03);pro('Jog_Fwd_Loop','Run',rate=1.1,lean=5,torso=.6,head=0,over=hold(lambda t,f:dict(o=(-.03,-.02,.05+.02*sin(12.57*t)),w=5*sin(6.283*t),p=-4+3*sin(12.57*t))),low_=.05)
    pro('Sword_Attack','Slash1',rate=1.15,lean=3,back_=.35,torso=.28,head=.0,over=hold(ks((0,dict(o=N3,w=0.,p=0.)),(12,dict(o=(-.05,.12,.06),w=-14.,p=-2.)),(17,dict(o=(.0,-.26,.06),w=-30.,p=0.)),(24,dict(o=(.0,-.22,.05),w=-28.)),(39,dict(o=N3,w=0.,p=0.)))))
    pro('TreeChopping_Loop','Slash2',loop=False,rate=.85,lean=2,back_=.35,roll_=.45,torso=.4,head=.1,over=hold(ks((0,dict(o=N3,w=0.,p=0.)),(17,dict(o=(-.02,.05,.36),w=-20.,p=-24.)),(24,dict(o=(.02,-.22,-.04),w=-34.,p=26.)),(28,dict(p=22.)),(40,dict(o=N3,w=0.,p=0.)))))
    pro('Hit_Chest','Hit',rate=.62,back_=.25,over=hold());pro('Hit_Head','Hit2',rate=.62,back_=.25,over=hold());pro('Idle_Rail_Call','Taunt',ref='Idle_Rail_Call',rate=1.2,back_=.35,lean=-7,torso=1.,head=.8,over=hold(ks((0,dict(o=N3,w=0.,p=0.)),(18,dict(o=(0,0,.42),w=0.,p=0.)),(28,dict(o=(0,-.05,.34))),(36,dict(o=(0,0,.44))),(62,dict(o=N3)))))
# ---- the fighting school: one swordsman's cuts for every weapon (the whole body turns, deep steps). The game sets their timing (foe.gd BLOWS), so they stay as they were recorded
def school(over=None,**k):
    for n,s_,kw in(('Cut1','Sword_Regular_A+Sword_Regular_A_Rec',{}),('Cut2','Sword_Regular_B+Sword_Regular_B_Rec',dict(in_=.2)),('Smash','Sword_Regular_C',dict(in_=.2)),('Dash','Sword_Dash_RM',dict(in_=.1)),('Combo','Sword_Regular_Combo',{})):pro(s_,n,loop=False,back_=.3,over=over,**{'head':.4,**k,**kw})
if KIND=='club':school()
if KIND=='spear':school(hold(lambda t,f:dict(o=(0,-.05*min(1,f/5),.06*min(1,f/5)),w=-35.*min(1,f/5))))
if KIND=='staff':school();pro('Sword_Attack','Cast',loop=False,back_=.3,head=.4)
@clip('Gore',40,False)
def gore(t,f):
    """head down between the shoulders, then the horns come up from below"""
    K=lambda f:keys(f,(0,dict(REST,la=0,ra=0,lo=0)),(13,dict(b=(0,.16,-.24),l=30,hp=10,hd=(20,0,0),R=(0,.22,0),la=-34,ra=-22,lo=16)),(16,dict(b=(0,.02,-.26),l=34)),(20,dict(b=(0,-.30,.02),l=-16,hp=-8,hd=(-26,0,0),L=(0,-.42,0),R=(0,.10,0),rp=30,la=-60,ra=-40,lo=30)),(25,dict(b=(0,-.28,-.03),l=-12,hd=(-18,8,0))),(40,dict(REST,la=0,ra=0,lo=0)))
    k=act_(K,f);limb_('Left',float(k['la']),float(k['lo']),0,18);limb_('Right',float(k['ra']),float(k['lo']),0,14);clear('Right');tail(6,8*sin(f*.2),6,f*.25)
@clip('Slam',48,False)
def slam(t,f):
    """rises to full height with both fists over the head, drops with the whole body"""
    K=lambda f:keys(f,(0,dict(REST,la=0,ra=0,lo=0,lb=5,rb=0)),(8,dict(b=(0,.02,-.14),l=12,la=-20,ra=-14)),(18,dict(b=(0,.05,.05),l=-20,hp=-6,hd=(-10,0,0),la=150,ra=146,lo=12,lb=34,rb=30,R=(0,.10,0))),(22,dict(b=(0,.02,.07),l=-24,la=158,ra=152)),(26,dict(b=(0,-.20,-.34),l=40,hp=14,hd=(-22,0,0),la=52,ra=48,lo=6,lb=4,rb=2,L=(.05,-.30,0),R=(-.04,.06,0))),(32,dict(b=(0,-.19,-.36),l=42)),(48,dict(REST,la=0,ra=0,lo=0,lb=5,rb=0)))
    k=act_(K,f);limb_('Left',float(k['la']),float(k['lo']),0,float(k['lb']));limb_('Right',float(k['ra']),float(k['lo']),0,float(k['rb']));clear('Left');clear('Right');tail(4,6,4,f*.2)
