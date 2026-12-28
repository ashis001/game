# look.py: Shri Ram's face, skin and colours
import numpy as np,os
from parts import ss,hexc
from human import mix,PORTRAIT
FACE={'eyes/*-eye-bag-decr':.6,'neck/neck-scale-horiz-incr':.8,'nose/nose-width1-decr':.3,'nose/nose-width2-decr':.4,'nose/nose-point-width-decr':.3,'torso/measure-shoulder-dist-incr':.35,'torso/torso-vshape-incr':.6,'arms/measure-upperarm-circ-decr':.25}
px=lambda X,H:(X*.0005,.617+H*.0005) # the drawing's units, see PORTRAIT in kit/human.py
BROWS=([(20,248),(44,253),(68,257),(90,259.5),(103,256),(115,247)],(8.6,9.2,8.8,7.0,4.4,1.2)) # middle line (X, H) and half height, in units of the sheet
PHOTO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../cc0_packs/skins/toigo_light_skin_male_bronze/young_lightskinned_male_diffuse_Bronze.png')
BODY=dict(skin_detail=PHOTO,teeth='#bdb1a0',teeth_down=.0016,sex=1,age=25,muscle=.60,weight=.42,height_m=1.86,ideal=.8,head=1.,eyes=1.,lid=1,fit={**PORTRAIT,'ear':(1.28,2)},form=1.,closed=.6,targets=FACE,brow=dict(line=[px(*q) for q in BROWS[0]],width=[w*.00047 for w in BROWS[1]],colour='#14100f',paint=.86),
 skin='#7085a4',warm='#8d7480',light='#90a4c3',deep='#4b4a5c',lips='#77656f',lip_strength=.78,blush=.72,kajal=1.15,contour=1.2,lidshade=2.1,nails='#a9a9bb',aureola='#64789a',iris='#5b463b',iris_size=.415,white='#eee7de',hair='#191310',lash='#15100f',lashes=.17,rough=.54,scatter=.04)
SAFFRON=dict(main='#d18d2a',light='#ecb95c',deep='#8f540f',band='#7d2418',gold='#e3b75c')
MAROON=dict(main='#7d1626',light='#a82a38',deep='#430a14',band='#c98a1e',gold='#efc766')
def cloth(d):return {k:hexc(v) for k,v in d.items()}
