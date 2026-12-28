# build.py: demon foot soldier, stage 1. Waist, hips, loincloth and thighs: the CC0 orc through kit/adopt.py; face, arms, hands, feet: kit/human.py; armour, belt, horns, club: gear.py
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from donor import *;from own import own;import gear
from gear import Torso
W=sys.argv[sys.argv.index('--')+1];clean()
def hide(p):
    ax=np.abs(p[:,0]);z=p[:,2];return ((z<1.175)&(z>.52)&(ax<.215))|((z<=.52)&(z>.455))&False|((z>.165)&(z<.53)&(ax<.3))
h=donor(hide);slit_eyes(h);h.L['Mouth']['gain']=1.9;J=h.J;m=own(J)
hz,kz=J['HP'],J['KN']
def tuck(p,q,n): # trouser legs grow narrow at the knee and disappear under the wraps
    leg=(np.abs(q[:,0])>.10)&(q[:,2]<.72)&~(((q[:,1]<-.12)|(q[:,1]>.17))&(np.abs(q[:,0])<.14));s=np.sign(q[:,0]);t=(p[:,2]-kz[2])/(hz[2]-kz[2]);c=np.c_[s*(kz[0]+(hz[0]-kz[0])*t),kz[1]+(hz[1]-kz[1])*t];k=1-.42*ss(.74,.52,q[:,2])*leg;p=p.copy();p[:,:2]=c+(p[:,:2]-c)*k[:,None];p[:,2]-=.045*ss(.66,.51,q[:,2])*leg
    cloth=((q[:,1]<-.12)|(q[:,1]>.17))&(np.abs(q[:,0])<.14)&(q[:,2]<.95);p[:,0]*=1+.38*ss(.95,.80,q[:,2])*cloth;return p
m.move(tuck);H,L=m.parts('Own',2300,ray=(.008,.022),uv=1.05,drop_=lambda p:(p[:,2]<.492)&(np.abs(p[:,0])>.112)&(p[:,1]>-.10)&(p[:,1]<.10))
T=Torso(h);gear.cuirass(T);gear.strap(T,h);gear.braces(T,h);S,Ls=gear.shoulder(h);gear.belt(tree(H),h)
gear.wind('ShinWraps',h,[(J['KN'],J['AN'],-.05,.86,(.013,.006))],('#6a5642','#51402f','#1d1510'),9,12,8)
gear.wind('ArmWraps',h,[(J['EL'],J['WR'],.30,.97,(.006,.006))],('#4b3222','#35231a','#120b08'),6,10,5,kind='Leather')
gear.horns(h);gear.tusks(h);gear.crest(h);gear.club()
for n in('H_ClubWood','H_ClubMetal'):D.objects[n]['no_shadow']=1
h.L['Body']['J']=json.dumps(J)
save(W+'/1_parts.blend')
