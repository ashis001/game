# moves_extra.py: the soldier is thrown on his back by a heavy blow; the last frame lies on the ground (borrowed CC0 movement)
from borrow import *
def _pain(P,f):P.face(BlinkLeft=.5,BlinkRight=.5,MouthOpen=.6,Angry=.5)
borrow('Hit_Knockback','KnockBack',P,clip,after=_pain)
# the fighting school, the same cuts as the demon army (demon_army/src/moves_pro.py)
def _rage(P,f):P.face(MouthOpen=.35,Angry=.8)
for n,s_ in(('Cut1','Sword_Regular_A+Sword_Regular_A_Rec'),('Cut2','Sword_Regular_B+Sword_Regular_B_Rec'),('Smash','Sword_Regular_C'),('Dash','Sword_Dash_RM'),('Combo','Sword_Regular_Combo'),('Cross','Sword_Attack'),('Hit2','Hit_Head')):borrow(s_,n,P,clip,after=_rage)
