# moves_extra.py: Krodhasura's movements. Read by kit/moves.py after its own; the ones with the same name replace the shared ones.
# Torso, hips and feet are numbers in Dhira's size as everywhere; arms are written in metres from his own shoulder (P.reach, P.wield), because he has three.
sys.path.insert(0,os.path.dirname(os.path.abspath(x)));import kpose
SX=X;V=Vector;_yw=kpose._data(P)['yaw'];REST={a:P.rest[a+'Foot'].to_translation() for a in('Left','Right')}
def _U(a):return R3('Z',-_yw[a])
ANK.update({a:P.rest[a+'Foot'].to_translation() for a in ANK});BALL.update({a:_U(a)@(P.rest[a+'Toes'].to_translation()-P.rest[a+'Foot'].to_translation()) for a in BALL});HEEL.update({a:Vector((0,max(P.sole[a][0][:,1]),min(P.sole[a][0][:,2]))) for a in HEEL})
# ---------------------------------------------------------------- cloth and hair also stop at the floor
_step=Chain.step
def step(s,dt,wind,solids):
    _step(s,dt,wind,solids)
    for i in range(1,len(s.p)):
        if s.p[i].z<.035:
            d=s.p[i]-s.p[i-1];h=max(0,P.len[s.n[i-1]]**2-(s.p[i-1].z-.035)**2)**.5;f=V((d.x,d.y,0));f=f.normalized() if f.length>.02 else (V((0,-1,0)) if s.p[i].y<0 else V((0,1,0)));s.p[i]=V((s.p[i-1].x,s.p[i-1].y,.035))+f*min(h,P.len[s.n[i-1]]);s.v[i]*=.4
Chain.step=step
def shake(f,k=1.,a=2.1,b=3.3):return k*(sin(f*a)+.6*sin(f*b+1))/1.6
# ---------------------------------------------------------------- the three arms at ease and on guard
def mace_rest(br=0,s=0,**k):P.rest_arm('Right',off=(.0,-.02*s,.012*br),turn=(1.5*br,0,1.2*s),**k);P.fist('Right',1)
def sword_low(br=0,s=0):P.rest_arm('Third',off=(-.055-.05*abs(s),-.16*s,.012*br+.02*abs(s)),turn=(6*s,-2*br,4*s));P.fist('Third',1)
def claw(k=.45,sp=3,ph=0,amp=0):
    """the burning hand; amp makes the fingers work one after the other"""
    P.fist('Left',k,sp,k)
    if amp:
        for i,n in enumerate(P.FN):
            c=P.curl_.get('Left'+n+'Proximal',(0,0,0));d=amp*sin(ph-i*.8);P.curl('Left'+n+'Proximal',c[0]+d,c[1],c[2]);c=P.curl_.get('Left'+n+'Intermediate',(0,0,0));P.curl('Left'+n+'Intermediate',c[0]+d*1.2,c[1],c[2])
        c=P.curl_.get('LeftThumbProximal',(0,0,0));P.curl('LeftThumbProximal',c[0]+amp*.8*sin(ph+1),c[1],c[2])
def hold_right(how,s=0,br=0):mace_rest(br,s*.5);sword_low(br,(s if how!='stand' else 0))
def hold_left(how,s=0,br=0):
    if how=='stand':P.rest_arm('Left',off=(.02,-.02,.012*br));claw(.45)
    else:q=.42*s if how=='walk' else .6*s;P.reach('Left',(.46-.05*s,-.10+q,-1.10+.12*abs(s)),(.55,1,.1),(.05,-.35+.5*s,-1),(-.8,.55,0));claw(.42)
RG=dict(v=(-.60,-.62,.10),a=(.30,.22,.93),e=(-.9,.35,-.75));TG=dict(v=(-.42,-.86,-.30),a=(.42,-.78,.46),e=(-.75,.35,-.75));LGd=dict(v=(.42,-.86,-.14),e=(.95,.35,-.7),f=(-.10,-.55,.83),p=(-.30,-.80,-.50))
def guard_arms(br=0,s=0,left=True):
    z=V((0,0,.018*br));P.wield('Right',V(RG['v'])+z,RG['a'],RG['e']);P.wield('Third',V(TG['v'])+z,TG['a'],TG['e'])
    if left:P.reach('Left',V(LGd['v'])+z,LGd['e'],LGd['f'],LGd['p']);claw(.36,5)
GK=dict(h=(0,0,-.055),hy=-14,sp=(7,-3,0),ch=(6,-4,0),hd=(-9,20,0),lf=(.120,-.13,.095),rf=(-.125,.12,.095),ly=10,ry=-38,lp=0,rp=0)
ARM=dict(rv=RG['v'],ra=RG['a'],re=RG['e'],tv=TG['v'],ta=TG['a'],te=TG['e'],lv=LGd['v'],le=LGd['e'],lf_=LGd['f'],lp_=LGd['p'],lc=.36,sh=0,mo=0,an=.5,wd=0)
def arms(k,f=0):
    """three arms from keys: rv, ra, re = mace arm (place, shaft, elbow); tv, ta, te = sword arm; lv, le, lf_, lp_, lc = burning arm (place, elbow, fingers, palm, claw)"""
    for a,q in(('Right',k.get('rs')),('Left',k.get('ls'))): # collar bones
        if q is not None:P.turn(a+'Shoulder',*[float(u) for u in q])
    ra=np.array(k['ra'],float);g=float(k.get('gd',0))
    if g>0: # the ball of the mace on the ground: BALLD from the grip, spikes BALLR deep
        ra/=np.linalg.norm(ra);hz=P.head('RightUpperArm').z+float(k['rv'][2]);z=-min(.97,max(0,(hz-BALLR)/BALLD));q=ra.copy();q[:2]*=(1-z*z)**.5/max(1e-6,np.hypot(*ra[:2]));q[2]=z;ra=ra*(1-g)+q*g
    P.wield('Right',k['rv'],ra,k['re'],tight=float(k.get('rt',1)));P.wield('Third',k['tv'],k['ta'],k['te'],tight=float(k.get('tt',1)));P.reach('Left',k['lv'],k['le'],k['lf_'],k['lp_']);claw(float(k['lc']),5,f*.5,2*float(k.get('lw',1)))
def looks(k,f,bl=()):P.face(Angry=float(k['an']),MouthOpen=float(k['mo']),EyesWide=float(k['wd']),**blink(f,bl))
# ---------------------------------------------------------------- standing and going
@clip('Idle',150,True,scale=False)
def k_idle(t,f):
    """two heavy breaths; the burning hand cannot keep still"""
    a=2*pi*t;br=sin(2*a);bl=sin(2*a-.6);sw=sin(a);lk=sin(a-.7);P.hips(.006*sw,.002,-.010-.0045*br);P.turn('Hips',0,-1.5*sw,.8*sw);P.turn('Spine',1.5-1.6*br,0,-.6*sw);P.turn('Chest',1-2.6*br,1.5*sw,0);P.turn('UpperChest',-1.6*bl)
    P.turn('Neck',1+1.5*bl,3.5*lk,0);P.turn('Head',1+2*bl,7*lk,1.5*sin(a-.3));P.turn('LeftEye',0,5*sin(a-.4));P.turn('RightEye',0,5*sin(a-.4))
    for n in('Left','Right'):P.foot(n,REST[n],yaw=_yw[n],raw=True);P.turn(n+'Shoulder',0,0,-3.2*br*SX(n))
    P.turn('ThirdShoulder',0,0,2*bl);mace_rest(br);sword_low(br,.10*sw);tw=max(0,sin(3*a+.6))**6 # a twitch three times a loop
    P.rest_arm('Left',off=(.035*sin(a+1)+.03*tw,-.05-.05*sin(2*a+.5)-.05*tw,.03*br+.05*tw),turn=(5*sin(3*a),4*sin(2*a+1),7*sin(a)+8*tw));claw(.45+.14*sin(2*a+.4)+.28*tw,3,6*a,7)
    P.face(**blink(f,(41,112)),Angry=.25+.10*bl,MouthOpen=.05+.07*max(0,-br),BrowUp=0)
# his feet are long, so they are lifted higher and set wider than the shared walk
GW=(.62,.72,-.20,[(0,-15),(.08,0),(.38,0),(.50,16),(.62,42)],[(.73,(.150,.262,46,10)),(.85,(-.07,.215,12,0)),(.95,(-.198,.140,-12,0))])
@clip('Walk',34,True,.95)
def k_walk(t,f):
    a=2*pi*t;P.hips(.028*cos(a-.9),0,-.040+.016*cos(2*a-2.2));P.turn('Hips',4,-9*cos(a),-4*cos(a-.9));gait(t,GW,'Left',.105,9);gait(t+.5,GW,'Right',-.105,-12);P.turn('Spine',5,5*cos(a),3*cos(a-.9));P.turn('Chest',3+1.5*cos(2*a),7*cos(a),2*cos(a-.9));P.turn('Neck',-2,-3*cos(a));P.turn('Head',-6+1.5*cos(2*a-.5),-5*cos(a));s=cos(a+.12);hold_left('walk',s);hold_right('walk',s);claw(.42,3,2*a,6);P.face(Angry=.35,MouthOpen=.05,**blink(f,(20,)))
@clip('Guard',90,True,scale=False)
def k_guard(t,f):
    a=2*pi*t;br=sin(2*a);k={n:np.array(v,float) for n,v in GK.items()};k['h']=np.array((.010*sin(a),0,-.058-.008*br));k['ch']=k['ch']+[-1.5*br,1.5*sin(a),0];torso(k);P.foot('Left',GK['lf'],yaw=GK['ly']);P.foot('Right',GK['rf'],yaw=GK['ry']);guard_arms(br);claw(.36+.10*sin(2*a+1),5,4*a,6);P.face(Angry=.6,MouthOpen=.06+.04*br,**blink(f,(55,)))
# ---------------------------------------------------------------- attacks: a slow, clear wind-up, a fast blow, a slow recovery
START=dict(GK,**ARM);BALLD,BALLR=2.70,.43
@clip('MaceSmash',100,False,scale=False)
def k_smash(t,f):
    """the mace goes up behind the head, hangs there, and comes down on the ground in front. Lands at frame 44"""
    K=full([(0,dict(START,gd=0)),
     (14,dict(gd=0,h=(-.02,.03,-.075),hy=-26,sp=(3,-8,-3),ch=(2,-10,-3),hd=(-4,34,0),rv=(-.72,-.40,.42),ra=(.16,.55,.82),re=(-1,.25,-.45),tv=(-.62,-.62,-.52),ta=(-.10,-.80,.30),lv=(.50,-.88,.08),lc=.25,an=.7)),
     (28,dict(h=(-.025,.055,-.045),hy=-34,sp=(-8,-12,-4),ch=(-12,-13,-5),hd=(4,46,2),rf=(-.125,.14,.095),rv=(-.34,.02,1.00),ra=(.10,.86,.30),re=(-1,-.25,.35),rs=(0,0,22),lv=(.46,-.98,.26),mo=.25,an=.9,wd=.3)),
     (38,dict(h=(-.025,.060,-.035),hy=-36,sp=(-10,-13,-4),ch=(-14,-14,-5),hd=(4,49,2),rv=(-.32,.06,1.02),ra=(.10,.93,.12),mo=.45,an=1,wd=.4)),
     (41,dict(free=1,rv=(-.16,-.74,.80),ra=(.06,-.40,.92),gd=0)),
     (44,dict(h=(.01,-.075,-.150),hy=10,sp=(20,8,2),ch=(17,10,2),hd=(-26,-14,0),lf=(.120,-.27,.095),rf=(-.13,.15,.115),rp=20,rv=(.22,-.74,-.64),ra=(.08,-.86,-.50),re=(-1,.25,.25),gd=1,rs=(0,0,-6),tv=(-.80,-.18,-.60),ta=(-.75,-.20,-.15),te=(-.6,.9,-.3),lv=(.80,.05,-.72),le=(.4,1,.1),lf_=(.55,.10,-.75),lp_=(-.55,.2,-.5),lc=.6,mo=.95,an=1,wd=0)),
     (52,dict(h=(.01,-.070,-.158),sp=(22,8,2),ch=(18,10,2),hd=(-26,-14,0),rv=(.22,-.74,-.62),mo=.6)),
     (64,dict(h=(.008,-.055,-.135),sp=(18,5,1),ch=(14,6,1),hd=(-22,-6,0),rv=(.10,-.76,-.56),gd=1,lv=(.70,-.30,-.62),lf_=(.35,-.35,-.75),mo=.25,an=.7)),
     (82,dict(h=(0,-.02,-.085),hy=-6,sp=(10,0,0),ch=(8,0,0),hd=(-12,8,0),lf=GK['lf'],rf=GK['rf'],rp=0,gd=0,rv=(-.42,-.80,.06),ra=(.22,-.42,.88),re=RG['e'],tv=(-.80,-.20,-.80),ta=(-.40,-.88,.0),te=(-.5,.8,-.4),lv=(.50,-.74,-.30),le=LGd['e'],lf_=(.05,-.60,.45),lp_=(-.35,-.70,-.60),lc=.4,mo=.1,an=.5)),
     (100,dict(START,rs=(0,0,0)))]);k=stage(K,f)
    if 44<=f<54:P.hips(float(k['h'][0]),float(k['h'][1]),float(k['h'][2])+.006*sin((f-44)*2.2)*(1-(f-44)/10));lift_feet(K,f)
    arms(k,f);looks(k,f,(66,))
@clip('SwordSlash',80,False,scale=False)
def k_slash(t,f):
    """he winds up to his right, sword far behind, then cuts flat across at the height of a man. The blade is straight ahead at frame 35"""
    K=full([(0,START),
     (7,dict(free=1,te=(-1,-.1,-.6),tv=(-.80,-.84,-.46),ta=(-.35,-.55,.70),rv=(-.55,-.52,.48),ra=(-.08,-.22,.95))),
     (14,dict(h=(-.02,.03,-.080),hy=-34,sp=(5,-14,0),ch=(3,-16,0),hd=(-6,52,0),tv=(-1.02,-.28,-.36),ta=(-.72,.25,.35),te=(-.5,.8,-.6),rv=(-.55,-.52,.50),ra=(-.12,-.26,.94),lv=(.30,-.96,.02),lc=.3,an=.75)),
     (26,dict(h=(-.03,.04,-.090),hy=-42,sp=(6,-20,0),ch=(4,-22,0),hd=(-8,74,0),rf=(-.13,.15,.095),tv=(-.86,.66,-.34),ta=(-.55,.80,.10),te=(-.8,.2,-.7),rv=(-.54,-.52,.50),lv=(.12,-1.02,.06),mo=.2,an=.9)),
     (31,dict(tv=(-.84,.70,-.33),mo=.35,an=1,wd=.3)),
     (35,dict(free=1,h=(.0,-.06,-.11),hy=0,sp=(10,4,0),ch=(8,8,0),hd=(-14,0,0),tv=(-.24,-1.04,-.62),ta=(.0,-.93,-.36),te=(-.95,.1,-.45),lf=(.125,-.24,.095))),
     (39,dict(h=(.02,-.07,-.12),hy=26,sp=(12,20,0),ch=(9,22,0),hd=(-14,-46,0),rp=16,rf=(-.13,.15,.110),tv=(.44,-.90,-.62),ta=(.86,-.40,-.36),te=(-.7,-.4,-.7),rv=(-.66,-.46,.10),ra=(.20,.34,.90),lv=(.86,.34,-.52),le=(.4,1,-.1),lf_=(.6,.35,-.6),lp_=(-.6,.4,-.5),lc=.55,mo=.8,wd=0)),
     (46,dict(h=(.02,-.06,-.12),hy=31,sp=(12,23,0),ch=(9,25,0),hd=(-13,-54,0),tv=(.56,-.82,-.60),ta=(.96,.08,-.30),mo=.4)),
     (54,dict(tv=(.55,-.82,-.61),ta=(.95,.10,-.31),mo=.2,an=.7)),
     (68,dict(h=(0,-.02,-.08),hy=2,sp=(9,4,0),ch=(7,4,0),hd=(-11,4,0),lf=GK['lf'],rf=GK['rf'],rp=0,tv=(-.10,-.98,-.42),ta=(.66,-.70,.20),te=(-.85,.2,-.7),lv=(.55,-.60,-.34),le=LGd['e'],lf_=(.05,-.60,.40),lp_=(-.35,-.70,-.60),lc=.4,mo=.08)),
     (80,START)]);k=stage(K,f);arms(k,f);looks(k,f,(56,))
@clip('Rage',150,False,scale=False)
def k_rage(t,f):
    """the second part of the fight begins: he folds up, then his chest breaks open in a roar and the burning arm goes up. The roar runs from frame 44 to 104"""
    K=full([(0,START),
     (20,dict(h=(0,.02,-.11),hy=0,sp=(20,0,0),ch=(18,0,0),hd=(16,0,0),lf=(.135,-.04,.095),rf=(-.135,.05,.095),ly=16,ry=-30,rv=(-.55,-.78,-.16),ra=(.10,-.42,.90),re=(-1,.2,-.4),tv=(-.36,-.62,-.55),ta=(.10,-.92,.10),te=(-.9,.5,-.4),lv=(.16,-.72,-.34),le=(1,.1,-.5),lf_=(-.55,-.35,.70),lp_=(-.55,.70,.0),lc=.85,an=1,mo=0,wd=0)),
     (36,dict(h=(0,.03,-.125),sp=(24,0,0),ch=(21,0,0),hd=(20,0,0),lv=(.10,-.70,-.36),lc=1.0)),
     (46,dict(h=(0,-.055,-.030),sp=(-14,0,0),ch=(-17,0,0),hd=(-22,0,0),rv=(-.92,-.42,.42),ra=(-.16,.30,.94),re=(-.6,.4,-.85),rs=(0,0,10),tv=(-.92,.10,-.78),ta=(-.80,-.40,-.30),te=(-.35,.9,-.3),lv=(.60,-.42,1.02),le=(1,.10,.10),lf_=(.12,-.30,.95),lp_=(-.45,-.85,-.15),ls=(0,0,-20),lc=.12,mo=1,an=1,wd=.8)),
     (74,dict(h=(0,-.060,-.026),sp=(-16,0,0),ch=(-19,0,0),hd=(-25,0,0),lv=(.54,-.36,1.08),lc=.35)),
     (102,dict(h=(0,-.050,-.034),sp=(-13,0,0),ch=(-15,0,0),hd=(-20,0,0),lv=(.56,-.44,1.02),lc=.75,mo=.9,wd=.6)),
     (122,dict(h=(0,.0,-.075),sp=(10,0,0),ch=(9,0,0),hd=(-4,0,0),rv=(-.70,-.60,.16),ra=(.10,.16,.98),re=RG['e'],rs=(0,0,0),tv=(-.72,-.42,-.70),ta=(-.30,-.90,.0),te=TG['e'],lv=(.62,-.76,.10),le=LGd['e'],lf_=(.0,-.55,.80),lp_=LGd['p'],ls=(0,0,0),lc=.5,mo=.35,wd=.1)),
     (150,dict(START,an=.9,mo=.12))]);k=stage(K,f);e=ease((f-42)/6)*(1-ease((f-100)/12))
    P.turn('UpperChest',-6*e+shake(f,.9*e),shake(f+3,1.2*e),0);P.turn('Head',float(k['hd'][0])*.6+shake(f,1.6*e),shake(f+7,3.2*e),shake(f+1,2*e));k['lv']=k['lv']+np.array([shake(f,.018*e),shake(f+2,.018*e),shake(f+5,.018*e)]);k['rv']=k['rv']+np.array([0,shake(f+4,.012*e),shake(f+9,.012*e)]);k['mo']=min(1,float(k['mo'])+.06*shake(f,e));arms(k,f);claw(float(k['lc']),6,f*.55,9*e+3);looks(k,f,(30,128))
@clip('BurningGrab',90,False,scale=False)
def k_grab(t,f):
    """the burning arm draws back with open claws, then shoots forward and shuts. The claws close at frame 38"""
    K=full([(0,START),
     (14,dict(h=(.02,.04,-.085),hy=18,sp=(6,14,0),ch=(4,16,0),hd=(-8,-38,0),lv=(.92,-.10,-.10),le=(.5,1,.1),lf_=(.35,-.75,.55),lp_=(-.35,-.75,-.50),lc=.15,rv=(-.50,-.72,.10),ra=(.34,.10,.93),tv=(-.36,-.90,-.34),an=.8)),
     (28,dict(h=(.03,.065,-.095),hy=28,sp=(4,22,0),ch=(0,24,0),hd=(-6,-62,0),lv=(.74,.46,.12),le=(.9,.75,.25),lf_=(.42,-.60,.68),lp_=(-.10,-.80,-.58),ls=(0,14,-8),lc=.0,mo=.3,an=1,wd=.3)),
     (33,dict(lv=(.73,.49,.13),mo=.4)),
     (38,dict(h=(-.01,-.10,-.185),hy=-22,sp=(23,-16,0),ch=(18,-18,0),hd=(-30,44,0),lf=(.115,-.33,.095),rf=(-.13,.16,.118),rp=24,lv=(-.16,-1.04,-.80),le=(1,.05,.05),lf_=(-.12,-.88,-.42),lp_=(.10,-.42,-.88),ls=(0,-14,0),lc=.35,rv=(-.80,-.20,.16),ra=(.10,.42,.90),tv=(-.98,.06,-.72),ta=(-.70,-.60,-.05),te=(-.4,.9,-.4),mo=.95,wd=0)),
     (41,dict(lc=1.0,lv=(-.16,-1.03,-.82))),
     (52,dict(h=(-.01,-.09,-.125),sp=(14,-16,0),ch=(10,-18,0),hd=(-17,44,0),lv=(-.12,-1.10,-.10),lf_=(-.12,-.88,.40),lp_=(.10,-.42,-.90),lc=1.05,mo=.5)),
     (62,dict(lv=(.02,-1.0,.0),lf_=(-.10,-.75,.62),lp_=(-.0,-.62,-.75),lc=1.0,mo=.3,an=.8)),
     (78,dict(h=(0,-.03,-.085),hy=-14,sp=(9,-4,0),ch=(8,-6,0),hd=(-11,24,0),lf=GK['lf'],rf=GK['rf'],rp=0,ls=(0,0,0),lv=(.32,-.90,-.10),le=LGd['e'],lf_=LGd['f'],lp_=LGd['p'],lc=.5,rv=(-.64,-.55,.12),ra=RG['a'],tv=(-.52,-.76,-.34),ta=(.20,-.86,.36),te=TG['e'],mo=.1,an=.6)),
     (90,START)]);k=stage(K,f);arms(k,f);looks(k,f,(64,))
@clip('Hit',26,False,scale=False)
def k_hit(t,f):
    """a knock that turns his shoulder; he is too heavy to fly"""
    K=full([(0,dict(START,b=0)),(5,dict(h=(-.01,.075,-.075),hy=-26,sp=(-9,-9,4),ch=(-13,-13,6),hd=(12,30,-7),rv=(-.94,-.40,.06),ra=(.10,.16,.97),tv=(-.46,-.92,-.32),ta=(.12,-.76,.48),te=(-.4,.6,-.8),lv=(.72,-.70,-.02),lf_=(.25,-.45,.85),lc=.15,b=1,mo=.55)),(11,dict(h=(-.01,.085,-.090),rf=(-.135,.21,.095),b=.55,mo=.3)),(26,dict(START,b=0))]);k=stage(K,f);arms(k,f);b=float(k['b']);P.face(BlinkLeft=.85*b,BlinkRight=.85*b,Angry=.6,MouthOpen=float(k['mo']),Sad=.2*b)
# ---------------------------------------------------------------- the end of the fight
def drop(bone,f,f0,place,rot,ground,spin,T=11,slide=(0,0,0)):
    """from frame f0 the weapon leaves the hand: falls, knocks once and lies still. place/rot: where the grip lies at the end (metres; axes of the grip bone)"""
    n=bone+'HandProp'
    if f<f0:DROP[bone]=None;return
    if DROP.get(bone) is None:m=P.mat(n);DROP[bone]=(m.to_translation(),m.to_3x3().to_quaternion())
    p0,q0=DROP[bone];u=min(1,(f-f0)/T);p1=V(place);p=p0.lerp(p1,u);p.z=p0.z+(p1.z-p0.z)*u*u;q1=rot.to_quaternion();q1=q1 if q0.dot(q1)>0 else -q1;q=q0.slerp(q1,u**1.3)
    if f>f0+T:b=max(0,1-(f-f0-T)/9);w=abs(sin((f-f0-T)*pi/6))*b;p.z+=.07*w;q=(Quaternion(spin,.05*w))@q
    P.fixed[n]=q.to_matrix();P.M={};P.loc.pop(n,None);P.loc[n]=p-P.carry(n).to_translation();P.M={}
DROP={}
@clip('Yield',130,False,scale=False)
def k_yield(t,f):
    """beaten: both weapons fall from his hands (mace at frame 20, sword at 26), he sinks to one knee and lowers his head. Holds the last frame; the game turns him to smoke"""
    K=full([(0,dict(START,sd=0,b=0,rt=1,tt=1)),
     (12,dict(h=(0,.05,-.07),hy=-6,sp=(-3,0,0),ch=(-5,0,0),hd=(4,8,0),rv=(-.98,-.42,-.12),ra=(-.16,.10,.95),re=(-.9,.4,-.6),tv=(-.46,-.78,-.62),ta=(-.25,-.90,-.15),te=(-.4,.7,-.8),lv=(.55,-.66,-.30),lf_=(.1,-.65,.45),lp_=(-.40,-.55,-.70),lc=.3,rt=1,tt=1,an=.35,mo=.3,sd=.3,wd=.4)),
     (20,dict(h=(0,.055,-.075),rt=.75,tt=1,mo=.35)),
     (28,dict(h=(0,.04,-.085),sp=(4,0,0),ch=(4,0,0),hd=(8,4,0),rv=(-.86,-.34,-.70),ra=(-.45,.45,.60),rt=.25,tt=.35,tv=(-.44,-.60,-.86),lv=(.50,-.50,-.78),lf_=(.1,-.55,-.60),lp_=(-.75,.2,-.4),an=.1,sd=.6,wd=.1)),
     (44,dict(h=(-.004,.02,-.13),hy=0,sp=(8,0,0),ch=(8,0,0),hd=(10,0,0),lf=(.125,-.17,.095),ly=12,rf=(-.115,.19,.135),rp=34,ry=-12,rv=(-.52,-.26,-1.02),tv=(-.50,-.30,-.98),lv=(.44,-.42,-.92),mo=.2)),
     (66,dict(h=(-.004,.012,-.268),sp=(13,0,2),ch=(11,0,2),hd=(12,0,0),lf=(.125,-.215,.095),rf=(-.130,.285,.150),rp=66,rv=(-.42,-.34,-.98),re=(-.7,.8,0),tv=(-.42,-.42,-.90),te=(-.8,.7,0),lv=(.30,-.62,-.78),le=(.9,.5,-.2),lf_=(-.05,-.80,-.55),lp_=(-.15,.45,-.85),lc=.35,mo=.12,sd=.8)),
     (84,dict(h=(-.004,.012,-.280),sp=(17,0,2),ch=(15,0,2),hd=(20,0,0),mo=.05)),
     (112,dict(h=(-.004,.012,-.284),sp=(19,0,2),ch=(17,0,2),hd=(27,0,0),mo=0,sd=.9,b=.75)),(130,dict(b=.8))]);k=stage(K,f);u=ease((f-26)/14);sg=max(0,sin((f-88)*.09))*ease((f-88)/20)
    P.turn('UpperChest',1.6*sg)
    for a,v,e,ax,pl in(('Right','rv','re','ra',(.75,-.35,.1)),('Third','tv','te','ta',(.7,-.45,.1))):
        P.wield(a,k[v],k[ax],k[e],tight=float(k['rt' if a=='Right' else 'tt']))
        if u>0: # the empty hand turns down
            lo=P.mat(a+'LowerArm').to_3x3()@V((0,1,0));q0=P.mat(a+'Hand').to_3x3().to_quaternion();q1=P.frame(lo.lerp(V((0,-.35,-1)),.6),pl).to_quaternion();q1=q1 if q0.dot(q1)>0 else -q1;P.fixed[a+'Hand']=q0.slerp(q1,u).to_matrix();P.M={}
    P.reach('Left',k['lv'],k['le'],k['lf_'],k['lp_']);claw(float(k['lc']),4,f*.4,3*(1-u))
    yv=V((-.60,.79,.117)).normalized();drop('Right',f,20,(-1.75,-.45,.185),P.frame(yv,V((0,0,1))),0,V((1,0,0)),12);yv=V((-.45,-.89,-.02)).normalized();drop('Third',f,26,(-.95,-1.50,.15),P.frame(yv,V((0,.0,1))),0,V((0,1,0)),9)
    P.face(Sad=float(k['sd']),BlinkLeft=float(k['b']),BlinkRight=float(k['b']),Angry=float(k['an'])*.6,MouthOpen=float(k['mo']),EyesWide=float(k['wd']))
