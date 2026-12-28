# test_poses.py: the pictures to look at before calling a character finished. gpu.sh Blender -b <work>/3_rigged.blend -P test_poses.py -- <out.png> look|face|hands|bend [hide=Part,Part]
import sys,os,bpy;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from studio import *;from pose import *
a=sys.argv[sys.argv.index('--')+1:];out,which=a[:2];P=Pose();arm=P.arm;J=P.J;H=max(v.co.z for o in (P.body,P.facemesh) if o for v in o.data.vertices);U=H/1.46;studio(24 if which=='look' else 12);fit(U);f=[];k=P.ka;h=P.kl
for x in a[2:]:
    if x.startswith('hide='):
        for n in x[5:].split(','):bpy.data.objects[arm.name+'_'+n].hide_render=True
if which=='hands':
    for o in bpy.data.objects:
        if o.parent is arm and o.parent_type=='BONE':o.hide_render=True
def snap(n,loc,tgt,lens,size,rot=0):P.write();arm.rotation_euler=(0,0,rot*pi/180);q=out[:-4]+'_%s.png'%n;shot(q,loc,tgt,lens,size);f.append(q)
body=dict(loc=(0,-5.6*U,1*U),tgt=(0,0,.76*U),lens=100,size=(420,560));E=J['EYE'];hs=(J['spine'][6][2]-J['spine'][5][2])/.245;ez=E[2]-.03*hs;fc=dict(loc=(-.25*hs,-1.3*hs+E[1],ez+.05*hs),tgt=(0,E[1]*.4,ez),lens=88,size=(420,420))
def stand():
    P.reset();P.hips(0,0,-.012)
    for s,x in(('Left',1),('Right',-1)):P.hand(s,(.30*x,-.03,.56),(.15*x,-.2,-1),(-.85*x,.45,0),(.5*x,.9,0));P.fist(s,.22,4,.15);P.foot(s,(.115*x,.01,.095),yaw=10*x)
    P.tail(5,10)
if which=='look':
    for n,r in(('front',0),('quarter',32),('side',90),('back',196)):stand();snap(n,**body,rot=r)
    stand();snap('face',**{**fc,'size':(560,560)});c=2
if which=='face':
    for n,v in(('calm',{}),('blink',dict(BlinkLeft=1,BlinkRight=1)),('half',dict(BlinkLeft=.5,BlinkRight=.5)),('smile',dict(Smile=1)),('talk',dict(MouthOpen=.6)),('open',dict(MouthOpen=1)),('o',dict(MouthO=1,BrowUp=.6)),('sad',dict(Sad=1,BlinkLeft=.2,BlinkRight=.2)),('angry',dict(Angry=1)),('wide',dict(EyesWide=1,BrowUp=.8)),('left',{}),('side',{})):
        stand();P.face(**v)
        if n=='left':P.turn('LeftEye',0,22);P.turn('RightEye',0,22)
        snap(n,**fc,rot=70 if n=='side' else 0)
if which=='hands':
    S=Vector(J['SH']);c=S+Vector((.06,-.27,.0))*k;cam=dict(loc=c+Vector((.10,-1.1,.30))*k,tgt=c+Vector((0,0,.075))*k,lens=88,size=(340,340))
    for n,g,sp in(('open',0,8),('half',.5,2),('bar',1,0),('fist',1.25,0)):
        for b,y in(('',-1),('b',1)):stand();P.hand('Left',c,(0,-.12,1),(0,y,.12),(.6,.3,-1),raw=True);P.fist('Left',g,sp);snap(n+b,**cam)
if which=='bend':
    stand();P.hips(0,.05,-.20)
    for s,x in(('Left',1),('Right',-1)):P.foot(s,(.15*x,.03,.095),yaw=12*x);P.hand(s,(.30*x,-.32,.72),(0,-1,0),(0,0,-1),(.6*x,.3,-.4))
    P.turn('Spine',14);P.turn('Chest',8);P.turn('Head',-16);snap('squat',**body,rot=35);snap('squat2',**body,rot=150)
    stand()
    for s,x in(('Left',1),('Right',-1)):P.hand(s,(.24*x,-.02,1.42),(.1*x,0,1),(0,-1,0),(1*x,.1,.1));P.turn(s+'Shoulder',0,0,-24*x)
    snap('up',**body);stand();P.foot('Left',(.09,-.30,.42),pitch=20);snap('step',**body,rot=70);stand();P.turn('Head',8,50,0);P.turn('Spine',0,22,0);P.turn('Chest',0,18,8);snap('twist',**body)
sheet(out,f,{'look':5,'face':6,'hands':8,'bend':5}[which]) if which!='look' else (sheet(out[:-4]+'_4.png',f[:4],4),os.system("%s -y -v error -i '%s' -i '%s' -filter_complex '[1]scale=560:560[b];[0][b]hstack' '%s'"%(FF,out[:-4]+'_4.png',f[4],out)))
