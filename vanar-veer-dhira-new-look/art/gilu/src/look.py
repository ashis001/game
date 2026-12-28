# Pictures to judge Gilu by. gpu.sh Blender -b <work>/3_rigged.blend -P look.py -- <out.png> look|face|hands|bend
import sys,os,bpy
from studio import *;from pose import *
from squirrel import *
a=sys.argv[sys.argv.index('--')+1:];out,which=a[:2];G=Gilu();P=G.P;arm=P.arm;S=G.S;U=1.12*S;studio(24 if which=='look' else 14);fit(U);f=[]
def snap(n,loc,tgt,lens,size,rot=0):P.write();arm.rotation_euler=(0,0,rot*pi/180);q=out[:-4]+'_%s.png'%n;shot(q,Vector(loc)*S,Vector(tgt)*S,lens,size);f.append(q)
body=dict(loc=(0,-6.2,1.0),tgt=(0,.12,.60),lens=108,size=(420,560));face=dict(loc=(0,-2.9,.98),tgt=(0,0,.875),lens=118,size=(420,420))
def stand():P.reset();G.stand()
if which=='look':
    for n,r_,t in(('front',0,(0,0,.60)),('quarter',35,(-.10,0,.60)),('side',90,(-.18,0,.60)),('back',200,(.0,0,.60))):stand();snap(n,**{**body,'tgt':t},rot=r_)
    stand();P.face(Smile=.35);snap('face',**{**face,'size':(560,560)},rot=14)
if which=='face':
    for n,v in(('calm',{}),('blink',dict(BlinkLeft=1,BlinkRight=1)),('half',dict(BlinkLeft=.5,BlinkRight=.5)),('smile',dict(Smile=1)),('talk',dict(MouthOpen=.55)),('open',dict(MouthOpen=1,Smile=.5)),('o',dict(MouthO=1,BrowUp=.6)),('sad',dict(Sad=1)),('angry',dict(Angry=1)),('wide',dict(EyesWide=1,BrowUp=1)),('wink',dict(BlinkLeft=1,Smile=.7)),('side',{}),('blinkside',dict(BlinkLeft=1,BlinkRight=1)),('openside',dict(MouthOpen=1)),('smile3',dict(Smile=1)),('sad3',dict(Sad=1))):
        stand();P.face(**v);snap(n,**{**face,'size':(340,340)},rot=78 if 'side' in n else 35 if '3' in n else 0)
if which=='hands':
    for n,k in(('open',0),('half',.5),('fist',1),('point','point')):
        for b,y in(('',1),('b',-1)):
            stand();c=Vector((.12,-.36,.62));P.hand('Left',c*S,(0,-.1,1),(0,y,.1),(1,.3,-.6),raw=True);G.fingers('Left',1,.4,index=0) if k=='point' else G.fingers('Left',k);snap(n+b,(.2,-1.75,.80),(.12,-.36,.68),130,(300,300))
    stand();snap('feet',(.35,-1.7,.55),(.0,-.05,.07),75,(300,300));snap('feetb',(1.6,.5,.5),(.0,-.02,.10),85,(300,300))
if which=='bend':
    stand();G.hip(0,.05,.185,-14);[P.turn(n,14) for n in('Spine','Chest')];P.turn('Head',-18)
    for s,x in SD:P.foot(s,G.v(.165*x,.085,.066),yaw=6*x,raw=True)
    snap('squat',**body,rot=40);snap('squat2',**body,rot=140);stand()
    for s,x in SD:P.turn(s+'Shoulder',0,0,-26*x);P.hand(s,G.v(.20*x,-.03,.94),(.1*x,0,1),(0,-1,0),(1*x,.2,0),raw=True)
    snap('up',**body);G.four();snap('four',**{**body,'tgt':(0,0,.35),'size':(560,560)},rot=80);G.four(1);snap('arch',**{**body,'tgt':(0,0,.35),'size':(560,560)},rot=60);G.four(-1);snap('long',**{**body,'tgt':(0,0,.35),'size':(560,560)},rot=80);snap('longback',**{**body,'tgt':(0,0,.35),'size':(560,560)},rot=150);stand();P.turn('Head',4,62,0);P.turn('Chest',0,16,0);snap('twist',**body)
if which=='look':sheet(out[:-4]+'_4.png',f[:4],4);os.system("%s -y -v error -i '%s' -i '%s' -filter_complex '[1]scale=560:560[b];[0][b]hstack' '%s'"%(FF,out[:-4]+'_4.png',f[4],out))
else:
    if which=='bend':os.system(' && '.join("%s -y -v error -i '%s' -vf 'scale=-2:480' '%s'"%(FF,q,q+'.t.png') for q in f));f=[q+'.t.png' for q in f]
    sheet(out,f,{'face':8,'hands':5,'bend':8}[which])
