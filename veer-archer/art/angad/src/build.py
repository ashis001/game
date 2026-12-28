# Angad, stage 1: body from vanara.py, prince's gear from model.mjs, crest grown here
import sys,os,subprocess,numpy as np;from parts import *;from vanara import *;import vanara as VM
W=sys.argv[sys.argv.index('--')+1];HERE=os.path.dirname(os.path.abspath(__file__));clean()
# his resting face has a confident half smile: the left corner of the mouth sits higher than the right
_shape=VM.shape
def shape(name,p,lids):
    if name!='HalfSmile':return _shape(name,p,lids)
    q=_shape('Smile',p,lids);return p+(q-p)*ss(-.030,.034,p[:,0])[:,None]
VM.shape=shape
J=vanara('Angad',1.78,proportions=dict(heads=6.75,hip=.500,knee=.284,shoulder=.781,muscle=.55,broad=.97,chest=.94,waist=.86,hips=.90,depth=.93,neck=.86,arm=.84,leg=.90,hand=.95,foot=.96,tail=dict(girth=.82,path=[(0,.10,.945),(-.01,.24,.88),(-.03,.40,.86),(-.07,.54,.93),(-.12,.61,1.07),(-.17,.60,1.22),(-.21,.51,1.33),(-.24,.40,1.35),(-.26,.32,1.27),(-.27,.33,1.17),(-.27,.40,1.13)])),
 face=dict(muzzle=.012,muzzle_w=.92,muzzle_h=.94,nose=1.0,nose_w=.94,brow=.0075,brow_low=.0035,jaw=.98,chin=.004,chin_out=.007,cheek=1.05,hollow=.55,length=1.03,forehead=.90,slope=.010,width=.945,eye=.86,eye_gap=.985,eye_in=.003,eye_tilt=7,ear=.92,ear_up=.004,wrinkles=0,rest=dict(Blink=.13,HalfSmile=.42,Smile=.06,Angry=.16),fur_line=.003,brows=1.15,top=.05,top_lift=.12),
 fur=dict(coat='#b04a1c',dark='#6e2410',light='#e58a3e',belly='#f0c08a',crown='#8a2c10',ruff='#d9702c',brow='#4a160a',face='#cf8660',muzzle='#ecc399',blush='#c05640',lip='#9c4a3a',iris='#93a62e',iris_in='#3c4a0e',palm='#b87a5c',tip='#f0b060',length=.80,size=.80,density=1.5,amount=.34,keep=dict(arm=1.5,chest=1.6,shin=1.2,tail=1.3)),work=W)
H=1.78;s=vanara.last;C=s.C;r=np.random.default_rng(21);hd=D.objects['H_Head'];bt=tree(s.body);PV=s.PV
if os.environ.get('FACE'):D.objects.remove(s.body,do_unlink=True);save(W+'/1_parts.blend');sys.exit()
