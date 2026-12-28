# pictures.py: the pictures in renders/. kit/gpu.sh Blender -b <work>/3_rigged.blend -P pictures.py -- <out.png> look|faces|hands|bend [size]
# The kit's test_poses.py puts a character in a neutral stance; Krodhasura is shown in his own.
import sys,os,bpy;HERE=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[os.path.join(HERE,'../../../kit'),HERE]
import kpose;from kpose import *;from studio import *
a=sys.argv[sys.argv.index('--')+1:];out,which=a[:2];P=Pose();arm=P.arm;U=4.25/1.46;studio(32 if which=='look' else 14);fit(U);f=[];FT={s:P.rest[s+'Foot'].to_translation() for s in('Left','Right')};YW=kpose._data(P)['yaw'];Z=int(a[2]) if len(a)>2 else 420
def stand():
    P.reset()
    for s in FT:P.foot(s,FT[s],yaw=YW[s],raw=True)
def snap(n,loc,tgt,lens,size,rot=0):P.write();arm.rotation_euler=(0,0,rot*pi/180);q=out[:-4]+'_%s.png'%n;shot(q,loc,tgt,lens,size);f.append(q)
body=dict(loc=(0,-16.6,2.7),tgt=(0,0,2.25),lens=100,size=(Z,int(Z*1.25)));head=dict(loc=(-.55,-3.6,3.95),tgt=(0,-.12,3.78),lens=95,size=(Z,Z));prop=lambda n:bpy.data.objects[arm.name+'_'+n]
if which=='look':
    for n,r in(('front',0),('quarter',32),('side',90),('back',185)):stand();snap(n,**body,rot=r)
    stand();snap('face',**{**head,'size':(int(Z*1.25)*2,)*2})
    sheet(out[:-4]+'_4.png',f[:4],2);os.system("%s -y -v error -i '%s' -i '%s' -filter_complex '[1]scale=-1:%d[b];[0][b]hstack' '%s'"%(FF,out[:-4]+'_4.png',f[4],int(Z*1.25)*2,out))
if which=='faces':
    for n,v in(('calm',{}),('blink',dict(BlinkLeft=1,BlinkRight=1)),('half',dict(BlinkLeft=.5,BlinkRight=.5)),('smile',dict(Smile=1)),('talk',dict(MouthOpen=.45)),('roar',dict(MouthOpen=1,Angry=1)),('o',dict(MouthO=1,BrowUp=.6)),('sad',dict(Sad=1,BlinkLeft=.2,BlinkRight=.2)),('angry',dict(Angry=1)),('wide',dict(EyesWide=1,BrowUp=.8)),('left',{}),('side',dict(MouthOpen=1))):
        stand();P.face(**v)
        if n=='left':P.turn('LeftEye',0,22);P.turn('RightEye',0,22)
        snap(n,**head,rot=-62 if n=='side' else 0)
    sheet(out,f,6)
if which=='hands':
    for n in('Mace','Sword'):prop(n).hide_render=True
    for side in('Left','Right','Third'):
        S=P.rest[side+'UpperArm'].to_translation();x=1 if side=='Left' else -1;c=S+Vector((.35*x,-.85,-.05))
        for n,g in(('open',0),('half',.5),('fist',1.0),('tight',1.25)):
            for b,y in(('',-1),('b',1)):stand();P.hand(side,c,(0,-.12,1),(0,y,.12),(.8*x,.4,-1),raw=True);P.fist(side,g,6*(1-min(g,1)));snap(side+n+b,c+Vector((.25*x,-3.4,.75)),c+Vector((0,0,.24)),92,(int(Z*.7),)*2)
    sheet(out,f,8)
if which=='bend':
    stand();P.hips(0,.05,-.20)
    for s,x in(('Left',1),('Right',-1)):P.foot(s,(.15*x,.03,.095),yaw=14*x)
    P.reach('Left',(.35,-.95,-.45),(.6,.5,-.6));P.reach('Right',(-.35,-.85,-.35),(-.6,.5,-.6));P.reach('Third',(-.35,-.9,-.6),(-.6,.5,-.6));P.turn('Spine',14);P.turn('Chest',8);P.turn('Head',-16);snap('squat',**body,rot=35);snap('squat2',**body,rot=150)
    stand()
    for s,x in(('Left',1),('Right',-1),('Third',-1)):P.reach(s,(.35*x-(.35 if s=='Third' else 0),-.1,1.05-(.45 if s=='Third' else 0)),(1*x,.1,.1));P.turn(s+'Shoulder',0,0,-20*x)
    for n in('Mace','Sword'):prop(n).hide_render=True
    snap('up',**body);snap('upb',**body,rot=180);stand();P.foot('Left',(.09,-.30,.42),pitch=20);snap('step',**body,rot=70);stand();P.turn('Head',8,50,0);P.turn('Spine',0,22,0);P.turn('Chest',0,18,8);snap('twist',**body);sheet(out,f,6)
