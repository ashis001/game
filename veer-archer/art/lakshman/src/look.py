# look.py: Lakshman ji's face, measured from the client's sheet (frontal "Vigilant" portrait and the profile), and his colours.
# Units: H above the chin, X from the middle line, D backwards from the outer eye corner; eye line = 222 (see PORTRAIT in kit/human.py)
from human import PORTRAIT,FORM
TARGETS={'eyes/*-eye-bag-decr':.6,'neck/neck-scale-horiz-incr':.9,'torso/measure-shoulder-dist-incr':.30,'torso/torso-vshape-incr':.55,'nose/nose-point-width-decr':.2,'ears/*-ear-scale-incr':.45,'ears/*-ear-trans-backward':.35,'ears/*-ear-wing-incr':.15}
FIT={**PORTRAIT,
 'outline':[(3,27),(8,40),(19,56),(30,68),(41,79),(52,90),(63,98),(73,105),(84,111),(106,119),(128,124),(150,128),(172,131),(193,132),(215,132),(236,131),(258,129),(280,124),(303,117),(330,109)],
 'profile':{5243:(351,-60),251:(335,-66),244:(309,-73),237:(278,-80),227:(261,-85),220:(250,-88),169:(236,-83),132:(222,-72),131:(203,-80),201:(178,-91),294:(158,-101),297:(145,-104),307:(133,-97),343:(122,-73),362:(109,-72),466:(95,-74.5),468:(86,-67),494:(83,-65),495:(75,-66),496:(66,-62),492:(57,-54),491:(51,-52),733:(39,-55),5162:(27,-55),5171:(12,-48),780:(0,-20)},
 'points':{(.0062,-.159,.6695):(12,97.5,None),(.039,-.079,.638):(78,42,103),(.050,-.069,.652):(100,70,125),(.0565,-.062,.666):(113,98,139),(.026,-.105,.6245):(54,19,55),11685:(36,144,-42),7057:(29,128,-49),(.015,-.1495,.6836):(25,127,None),7272:(53,86,-16),7278:(29,86.5,None),(.0135,-.154,.6675):(27,93,None),(.0125,-.150,.654):(25,68,None)}, # brow, cheek, jaw, nostrils, lips
 'upper':[(30.5,213),(37,221),(44,227.8),(54,233.2),(64,235),(74,234.2),(85,229.5),(93,222)],
 'lower':[(30.5,213),(37,211),(44,210),(54,209.3),(64,209.8),(74,212),(85,217),(93,222)],
 'eye':(62.5,222,21),'neck':((26,103),(4,104),(-14,109))}
FORMS=dict(lines=[(a*(.35 if p[0]==(80,43,104) else .5 if p[0]==(66,14,80) else 1),w,p) for a,w,p in FORM['lines']]+[
  (-2.6,3.2,[(17,146,-74),(23,150,-66),(30,147,-54),(35,137,-46),(34.5,127,-46)]),   # groove round the wing of the nose
  (-1.1,5,[(38,132,-42),(51,110,-32),(61,94,-20)]),                               # soft fold from nose to mouth
  (-2.2,13,[(268,-130,92),(292,-205,70),(306,-290,70)]),(-2.4,13,[(338,-160,112),(356,-245,112),(362,-340,122)]),(-2.4,13,[(334,-160,212),(352,-245,202),(358,-340,186)]), # parts of the shoulder muscle
  (1.4,3,[(9,122,-74),(10,110,-76),(11,101,-76)])],                               # edges of the philtrum
 spots=FORM['spots']+[((31,134,-56),(8,10,16),1.8),((0,148,-103),(9,10,14),1.2),((88,174,0),(28,17,45),1.8),((92,124,14),(24,20,50),-2.2),((0,151,-104),(7,7,12),1.3),((14,152,-88),(5,9,14),-1.)]) # wing, tip, cheekbone
px=lambda X,H:(X*.0005,.617+H*.0005)
BROW=dict(line=[px(20,244.5),px(35,247.5),px(57,253.5),px(79,259),px(96,260.5),px(109,255.5),px(119,246)],width=(.0022,.0043,.0042,.0038,.0030,.0020,.0004),colour='#23140c',paint=.62)
def morph(v,n0):
    """shorter back of the head as in the profile; skin round the eyes stays outside the eyeball"""
    import numpy as np
    from parts import ss
    from human import base
    b=base();v=v.copy();z=n0[:,2];x_=np.abs(n0[:,0]);y_=n0[:,1];w=(ss(.036,.050,x_)*ss(-.072,-.056,y_)*ss(.022,.004,y_)*ss(.588,.608,z)*ss(.684,.668,z))[:b.nb];v[:b.nb]+=(b.spread(v[:b.nb],.6,14)-v[:b.nb])*w[:,None]*.9;w=ss(.67,.74,z);v[:,1]-=.12*np.maximum(v[:,1]-(-.03),0)*w;n=b.nb
    for x in 'LR':
        i=np.unique(b.grp['helper-%s-eye'%x.lower()]);c=(v[i].max(0)+v[i].min(0))/2;R=(v[i].max(0)-v[i].min(0)).mean()/2;rg=b.rings(b.rim[x],7)
        for _ in range(4):
            L=b.limit(v);d=L-c;l=np.linalg.norm(d,axis=1);on=b.on(['head'])&(rg<=6);need=np.where(on&(d[:,1]<0),np.maximum(R*(1.012+.008*np.minimum(rg,4))-l,0),0);v[:n]+=d/l[:,None]*need[:,None]*1.1
    return v
BODY=dict(morph=morph,forms=FORMS,sex=1,age=24,muscle=.62,weight=.42,height_m=1.83,ideal=.8,head=1.,eyes=1.,lid=1,fit=FIT,form=1.,closed=.6,targets=TARGETS,brow=BROW,
 skin='#d59d76',warm='#bd6a45',light='#ecc29d',deep='#74432a',lips='#a4523f',lip_strength=.80,blush=.85,kajal=1.5,contour=.4,shade='#96502e',pores=0,lidshade=1.1,teeth='#efe6d6',nails='#dcae8e',iris='#5a3a20',iris_size=.46,white='#e6ded2',hair='#17100d',lash='#120c0a',lashes=.34,rough=.60,scatter=.08)
FACES=dict(calm={},fierce=dict(Angry=1.,Fierce=1.),blink=dict(BlinkLeft=1.,BlinkRight=1.),talk=dict(MouthOpen=.38))
FIERCE=dict(mouth_part_later=.50,mouth_retraction=.12,mouth_upward_retraction=.30,mouth_depression_retraction=.45,nose_left_elevation=.5,nose_right_elevation=.5,nose_left_dilatation=.5,nose_right_dilatation=.5,eyebrows_left_down=.45,eyebrows_right_down=.45)
