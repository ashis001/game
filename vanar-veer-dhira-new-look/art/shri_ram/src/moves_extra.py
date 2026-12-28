# moves_extra.py: how Shri Ram carries the bow. Runs inside kit/moves.py and may use everything there.
def hold_left(how,s=0,br=0):
    """bow in the left hand: upright beside him when he stands, leaning forward and outward when he walks, so it never crosses his shoulder"""
    if how=='stand':P.grip('Left',(.258,-.115,.565),(.10,-.16,1),(-1,0,0),(.4,1,-.1))
    else:P.grip('Left',(.292,-.115+.045*s,.605),(.20,-.50,.90),(-1,0,0),(.4,1,-.1))
_joined=CLIPS['Namaste'][3]
@clip('Namaste',CLIPS['Namaste'][4],False)
def namaste_bow(t,f):
    """the kit's Namaste; meanwhile the bow leans in the crook of his left arm, against the shoulder"""
    _joined(t,f);noble();up=lambda a,b:ease((f-a)/(b-a));w=up(1,15)*(1-up(76,90));P.fist('Left',1.0*(1-up(0,8)*(1-up(84,90))),2,0) if f<8 or f>84 else None
    n='LeftHandProp';M=P.carry(n);C=P.mat('UpperChest')@P.rest['UpperChest'].inverted();S=Vector(P.J['SH']);h=P.ka;c=C@Vector((S.x+.045*h,S.y-.105*h,S.z-.36*h));z=Vector((-.10,.07,1)).normalized();x=Vector((-1,-.25,0));y=C.to_3x3()@z;xx=C.to_3x3()@(x-z*x.dot(z)).normalized();R=Matrix((xx,y,xx.cross(y))).transposed()
    p=M.to_translation().lerp(c,w)+Vector((.05,-.05,0))*h*sin(pi*w);q=M.to_3x3().to_quaternion().slerp(R.to_quaternion(),w).to_matrix();P.loc[n]=p-M.to_translation();P.fixed[n]=q;P.M={}

# ---- his bearing: open chest, long neck, shoulders low and back, arms close, weight on the left leg
def noble(br=0,sw=0):
    P.turn('LeftShoulder',0,SHY,-SHR-1.0*br);P.turn('RightShoulder',0,-SHY,SHR+1.0*br)
SHY,SHR=7,-6 # back, down
def easy(side,k=1.):
    """a relaxed hand: the fingers bend a little more towards the little one"""
    P.fist(side,.10*k,.8,.12);[(P.curl(side+n+'Proximal',a*k,s if side=='Left' else -s),P.curl(side+n+'Intermediate',b*k)) for n,a,b,s in(('Index',3,8,1.5),('Middle',8,12,0),('Ring',13,16,-1),('Little',17,18,-2.5))]
def ram_right(sw=0,br=0):P.hand('Right',(-.188-.003*sw,-.030-.005*br,.503),(.02,-.20,-1),(.92,.25,0),(-.08,1,0));P.fist('Right',.24+.03*br,2,.16)
@clip('Idle',120,True)
def ram_idle(t,f):
    a=2*pi*t;br=sin(a*2);sw=sin(a);P.hips(.034+.004*sw,.004,-.012-.002*br);P.turn('Hips',0,-3,-3.2+.8*sw);P.turn('Spine',-1+.5*br,2,2.6-.6*sw);P.turn('Chest',-2.5-1.3*br,2,1.8-.3*sw);P.turn('UpperChest',-2.5-1.*br,0,0);noble(br)
    P.turn('Neck',1.5,3*sin(a-.7),-.6);P.turn('Head',1.5+.8*sin(a*2-.8),5*sin(a-.7),-1.6+1.*sin(a-.3));P.foot('Left',(.085,.010,.095),yaw=9);P.foot('Right',(-.135,-.085,.095),yaw=-20)
    ram_right(sw,br);hold_left('stand',sw,br);P.face(**blink(f,(34,96)),Smile=.20+.05*sw)
_walk=CLIPS['Walk'][3]
@clip('Walk',CLIPS['Walk'][4],True,1.1)
def ram_walk(t,f):
    _walk(t,f);a=2*pi*t;s=cos(a+.12);P.turn('UpperChest',-3);P.turn('Neck',0,-2*cos(a),0);noble();hold_left('walk',s);P.hand('Right',(-.222+.012*s,-.03-.115*s,.550+.02*abs(s)),(.03,-.35-.42*s,-1),(1,.1,0),(-.25,1,.1));P.fist('Right',.30,2,.22)
@clip('Bless',120,True)
def ram_bless(t,f):
    """right palm raised in blessing, almost still; he looks at the viewer"""
    a=2*pi*t;br=sin(a*2);sw=sin(a);P.hips(.030+.003*sw,.004,-.012-.002*br);P.turn('Hips',0,-2,-3+.4*sw);P.turn('Spine',-1,1,2.4);P.turn('Chest',-2.5-1.2*br,1,1.6);P.turn('UpperChest',-2.5);noble(br)
    P.turn('Neck',1.5,0,-.4);P.turn('Head',2.+.7*sw,1.5*sw,-1.5+.8*sw);P.foot('Left',(.085,.010,.095),yaw=9);P.foot('Right',(-.130,-.075,.095),yaw=-18)
    P.hand('Right',(-.190,-.250,.985-.004*br),(-.04,-.10,1),(.10,-1,-.06),(-.45,.45,-1));easy('Right');hold_left('stand',0,br);P.face(**blink(f,(50,)),Smile=.42+.05*sw)
