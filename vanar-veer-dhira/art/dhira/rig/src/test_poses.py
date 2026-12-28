import sys,bpy;SRC='/Users/nitishpradhan/Desktop/game/vanar-veer-dhira/art/dhira/rig/src';sys.path.insert(0,SRC)
from studio import *;from pose import *
a=sys.argv[sys.argv.index('--')+1:];which=a[1]
arm=bpy.data.objects['Dhira'];P=Pose(arm);c=studio(12);f=[];st=bpy.data.objects['Dhira_Staff']
def snap(n,loc,tgt,lens,size=(400,520),rot=0):arm.rotation_euler=(0,0,rot*pi/180);q=a[0]+'_%s.png'%n;shot(q,loc,tgt,lens,size);f.append(q)
def new():P.reset();P.curl_={};
full=dict(loc=(0,-5.6,1),tgt=(0,0,.76),lens=108)
if which=='body':
    st.hide_render=True
    new();P.write();snap('rest',**full)
    new();P.loc['Hips']=(0,.05,-.2)
    for s,x in(('Left',1),('Right',-1)):P.foot(s,(.15*x,.03,.095),yaw=12*x);P.hand(s,(.30*x,-.32,.72),(0,-1,0),(0,0,-1),(.6*x,.3,-.4))
    P.turn('Spine',14);P.turn('Chest',8);P.turn('Head',-16);P.write();snap('squat',**full,rot=35)
    new()
    for s,x in(('Left',1),('Right',-1)):P.hand(s,(.24*x,-.02,1.42),(.1*x,0,1),(0,-1,0),(1*x,.1,.1));P.turn(s+'Shoulder',0,0,-24*x)
    P.write();snap('up',**full)
    new();P.foot('Left',(.09,-.30,.42),pitch=20);P.turn('Hips',0,0,0);P.hand('Left',(.18,.2,.72),(0,.3,-1),(-1,0,0),(.3,1,0));P.hand('Right',(-.15,-.27,.95),(0,-.5,1),(1,0,0),(-.4,.2,-1));P.fist('Left',1.2);P.fist('Right',1.2);P.write();snap('kick',**full,rot=70)
    new();P.turn('Head',10,55,0);P.turn('Neck',4,15,0);P.turn('Spine',0,25,0);P.turn('Chest',0,20,8);P.tail(20,30);P.write();snap('twist',**full,rot=0)
    new();P.turn('Spine',-10);P.turn('Chest',-8);P.tail(-14,0,10,1);P.hand('Right',(-.42,-.1,1.0),(-.3,-1,.2),(1,0,0),(-.5,.4,-1));P.fist('Right',0,10);P.write();snap('back',**full,rot=200)
if which=='hand':
    st.hide_render=True
    cam=dict(loc=(.30,-1.0,1.28),tgt=(.23,-.32,1.03),lens=90,size=(420,420))
    for n,k,sp in(('open',0,9),('half',.5,2),('bar',1,0),('fist',1.25,0)):
        new();P.hand('Left',(.23,-.25,.98),(0,-.12,1),(0,-1,-.12),(.6,.3,-1));P.fist('Left',k,sp);P.write();snap(n,**cam)
        P.hand('Left',(.23,-.25,.98),(0,-.12,1),(0,1,.12),(.6,.3,-1));P.write();snap(n+'b',**cam)
if which=='grip':
    new();P.grip('Right',(-.22,-.30,.92),(-.35,0,1),(.3,-1,0),(-.6,.4,-1));P.fist('Left',0,4);P.write();snap('g1',(-.35,-1.6,1.1),(-.2,-.25,.92),90,(420,420));snap('g2',(-1.6,-.5,1.1),(-.2,-.28,.92),90,(420,420));snap('g3',(.5,-1.5,1.1),(-.2,-.28,.92),90,(420,420));snap('g4',(0,-5.6,1),(0,0,.76),108,(420,420),25)
if which=='legs':
    st.hide_render=True
    def sq(h):
        new();P.loc['Hips']=(0,.05,-h)
        for s,x in(('Left',1),('Right',-1)):P.foot(s,(.15*x,.03,.095),yaw=12*x)
        P.write()
    cam=dict(loc=(0,-2.6,.6),tgt=(0,0,.42),lens=95,size=(480,480))
    sq(.12);snap('s1',**cam,rot=20);sq(.24);snap('s2',**cam,rot=20);snap('s3',**cam,rot=80);snap('s4',**cam,rot=170)
    new();P.foot('Left',(.09,-.34,.45),pitch=20);P.foot('Right',(-.09,.25,.17),pitch=40);P.write();snap('s5',**cam,rot=70);snap('s6',**cam,rot=-70)
if which=='face':
    st.hide_render=True;cam=dict(loc=(-.25,-1.25,1.27),tgt=(0,0,1.235),lens=92,size=(400,400))
    for n,k in(('calm',{}),('blink',dict(BlinkLeft=1,BlinkRight=1)),('half',dict(BlinkLeft=.5,BlinkRight=.5)),('wink',dict(BlinkLeft=1,Smile=.7)),('open',dict(MouthOpen=1)),('o',dict(MouthO=1,BrowUp=.6)),('smile',dict(Smile=1)),('laugh',dict(Smile=1,MouthOpen=.8,BrowUp=.5)),('sad',dict(Sad=1,BlinkLeft=.2,BlinkRight=.2)),('angry',dict(Angry=1)),('fear',dict(EyesWide=1,BrowUp=.8,MouthOpen=.4,Sad=.6)),('look',{})):
        new();P.face(**k)
        if n=='look':P.turn('LeftEye',0,22);P.turn('RightEye',0,22)
        P.write();snap(n,**cam)
sheet(a[0]+'.png',f,{'body':6,'hand':8,'grip':4,'legs':6,'face':6}[which])
