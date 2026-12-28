# look.py: Sita Mata's face, skin and colours, measured from reference/Sita_Mata_face_sheet.png
# units: H = height above the chin (iris at 222), X from the middle line, D = depth behind the corner of the eye (small = forward)
import numpy as np
from parts import ss,hexc
from human import FORM_SOFT
px=lambda X,H:(X*.0005,.617+H*.0005)
FIT=dict(outline=[(0,12),(6,29),(12,44),(21.5,62),(34,82),(47,97.5),(62,109),(91,120.5),(122,128),(154,131.5),(186,135.5),(205,137),(233,135.5),(262,134),(290,131),(315,125)],
 profile={5243:(351,-75),251:(335,-80),244:(309,-84.5),237:(278,-87.5),227:(261,-88),220:(250,-87),169:(236,-81),132:(222,-78.5),131:(203,-86),201:(178,-98),294:(158,-108),297:(146,-111),307:(134,-103),343:(123,-81),362:(110,-79),466:(94,-82.5),468:(84.5,-76),494:(81.5,-73),495:(74,-74),496:(65,-72.5),492:(57,-63),491:(51,-58.5),733:(38,-58.5),5162:(27,-58),5171:(12,-51),780:(0,-24)},
 points={(.0062,-.159,.6695):(10,97.5,None),(.039,-.079,.638):(91,42,95),(.050,-.069,.652):(112,70,120),(.0565,-.062,.666):(121,98,136),(.026,-.105,.6245):(52,17,45),11685:(34.5,143,-54),7057:(27,127,-60),(.015,-.1495,.6836):(23,126,None),7272:(50.5,86,-24),7278:(28,83.5,None),(.0135,-.154,.6675):(26,92.5,None),(.0125,-.150,.654):(24,64,None)},
 upper=[(31.5,208),(38,216.5),(46,224.5),(56,232),(67,235.5),(78,234.5),(90,228.5),(102,219)],lower=[(31.5,208),(38,206),(46,205),(56,204.5),(67,205.5),(78,207.5),(90,212),(102,219)],eye=(67,220.5,-2),ear=(.86,2),
 neck=((26,86),(4,84),(-14,87)),throat={(0,-.0765,.605):(2,46),(0,-.070,.585):(-35,60)},nape=((40,236),(-10,240)))
SHIFT=13. # the profile was measured from the lash end; the eye itself sits a little further forward
FIT['profile']={k:(h,d+SHIFT) for k,(h,d) in FIT['profile'].items()};FIT['points']={k:(x,h,None if d is None else d+(SHIFT if d<0 else 5)) for k,(x,h,d) in FIT['points'].items()};FIT['throat']={k:(h,d+SHIFT) for k,(h,d) in FIT['throat'].items()}
TARGETS={'eyes/*-eye-bag-decr':.7,'neck/neck-scale-horiz-decr':.3,'neck/measure-neck-height-incr':.25,'nose/nose-width1-decr':.3,'nose/nose-point-width-decr':.3,'head/head-oval':.35,'cheek/*-cheek-volume-incr':.55,'cheek/*-cheek-inner-incr':.35,'torso/measure-shoulder-dist-decr':.2}
BROW=dict(line=[px(25,251.5),px(50,258),px(80,265),px(103,261),px(121,248)],width=(.0029,.0037,.0035,.0026,.0005),colour='#2a1911',paint=.62)
# soft planes for a young woman's face: only the neck, collar bones and jaw line of the kit's form, no hollow cheeks
FORMS=dict(lines=FORM_SOFT['lines'],spots=[(c,r,a*(0. if c[1]>0 and a<0 else .6 if c[1]>0 else 1.)) for c,r,a in FORM_SOFT['spots']])
BODY=dict(sex=0,age=22,muscle=.42,weight=.44,height_m=1.68,ideal=.75,head=1.,eyes=1.,lid=1,fit=FIT,form=1.,forms=FORMS,closed=.6,targets=TARGETS,brow=BROW,
 skin='#dfa072',light='#f6cda2',warm='#cf7f58',deep='#935939',lips='#c4695a',lip_strength=.0,pores=.55,rosy=1.3,blush=.8,kajal=.9,contour=.42,lidshade=1.1,nails='#e0a58c',iris='#56301a',iris_size=.49,white='#efe8e0',hair='#1c120e',lash='#120a08',lashes=0,shade='#5e3320',rough=.55,scatter=.12)
def cloth(d):return {k:hexc(v) for k,v in d.items()}
RED=dict(main='#ae2528',light='#cf4a3c',deep='#6a1418',band='#b98c3e',gold='#d9b060')
GOLDC=dict(main='#d2ab66',light='#ecd08e',deep='#8a6430',band='#a57a34',gold='#e4c684')
REST=dict(Smile=.22) # a faint smile when she is calm
RESOLUTE=dict(Angry=.16);SERENE=dict(Smile=1.05,BrowUp=.08,BlinkLeft=.05,BlinkRight=.05);TALK=dict(MouthOpen=.30,MouthO=.12,Smile=.35,BrowUp=.15)
MAIN=dict(rot=-21.3,pitch=.3,roll=.9,cx=-91,cz=120,wd=632,hg=944) # the camera of the main drawing, solved from eleven landmarks

def hairline(q,front=.796):
    """her hair line on the neutral head: round and even, metres above (+) or below (-)"""
    a=np.degrees(np.arctan2(np.abs(q[:,0]),-(q[:,1]+.055)));return q[:,2]-np.interp(a,(0,7,15,24.5,36,51,64,77,86,96,104,112,122,135,155,180),np.array((.0085,.0080,.0055,-.0015,-.0205,-.032,-.041,-.0535,-.0755,-.088,-.090,-.066,-.066,-.105,-.140,-.150))+front)
