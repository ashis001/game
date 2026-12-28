# look.py: Veer, a young archer of a forest ashram. An invented person: warm brown skin, short dark tousled hair with a small knot, gerua (ochre) clothes, leather guards.
from parts import hexc
from human import PORTRAIT_SOFT,FORM_SOFT
STYLE=dict(sex=1,age=21,muscle=.66,weight=.44,height_m=1.86,ideal=.9,head=1.13,eyes=1.22,lid=.8,aperture=(1.06,1.12),face=.80,race=(.05,.55,.40),closed=.8,
 targets={'neck/neck-scale-horiz-incr':.55,'torso/measure-shoulder-dist-incr':.35,'torso/torso-vshape-incr':.55,'nose/nose-width2-decr':.2,'chin/chin-width-incr':.25,'eyes/*-eye-bag-decr':.6})
SKIN=dict(skin='#a9693f',warm='#a34f30',light='#c98d5c',deep='#5d3220',lips='#8f4a3b',lip_strength=.62,blush=.7,kajal=.75,nails='#c08f70',aureola='#7a4330',iris='#4a2a14',iris_size=.44,white='#efe8dc',hair='#120d0b',lash='#0f0b0a',lashes=.16,rough=.56,scatter=.06,
 brow=dict(line=((.013,.7465),(.024,.7505),(.036,.7535),(.047,.7520),(.056,.7455)),width=(.0040,.0044,.0038,.0028,.0010),colour='#15100d',paint=.8))
OUTLINE=[(3,30),(13,50),(23,62),(33,73),(43,84),(53,93),(63,100),(73,105),(93,113),(113,118),(133,122),(153,126),(173,129),(193,131),(223,130),(250,129),(273,126),(300,122),(330,116)]
BODY={**STYLE,**SKIN,'head':1.10,'eyes':1.12,'lid':1,'fit':{**PORTRAIT_SOFT,'outline':OUTLINE},'form':1.,'forms':FORM_SOFT,'skin':'#a06a47','warm':'#8f4a30','light':'#c4936a','deep':'#583424'};BODY.pop('aperture')
GERUA=dict(main='#c65a1c',light='#e58a3c',deep='#74290c',band='#6d2314',gold='#e0a94e')
DARK=dict(main='#7c2c17',light='#a94a28',deep='#3d120a',band='#c4872c',gold='#dcae58')
def cloth(d):return {k:hexc(v) for k,v in d.items()}
