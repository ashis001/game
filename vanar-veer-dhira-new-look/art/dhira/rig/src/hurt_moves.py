# hurt_moves.py: Dhira is knocked down by a giant's blow and gets up again (borrowed CC0 movements, kit/borrow.py). Kept outside Dhira_game.glb: tools/make_hurt.gd stores them in game/assets/characters/Dhira_hurt.res
# Build: open Dhira_rigged.blend, give the armature 'info' (name, J from joints.json, hold 'staff', chains [], props {}), then kit/moves.py with this file for HurtDown and HurtUp, then kit/export.py
from borrow import *
def _pain(P,f):P.face(BlinkLeft=.4,BlinkRight=.4,MouthOpen=.4)
for n,s_ in(('HurtDown','Hit_Knockback'),('HurtUp','LayToIdle')):borrow(s_,n,P,clip,left='fist',after=_pain)
