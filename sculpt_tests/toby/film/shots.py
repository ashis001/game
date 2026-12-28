# blender -b -P shots.py -- <shot> <still t,t,...|full> [scale%] [samples]
import sys;sys.path.insert(0,'/Users/nitishpradhan/Desktop/game/sculpt_tests/toby/film')
ARG=sys.argv[sys.argv.index('--')+1:];exec(open('/Users/nitishpradhan/Desktop/game/sculpt_tests/toby/film/world.py').read())
FPS=24;S_=ARG[0];MODE=ARG[1];PCT=int(ARG[2]) if len(ARG)>2 else 100;SMP=int(ARG[3]) if len(ARG)>3 else 32
def kf(t,*K): # eased track: (time, value) ...
    if t<=K[0][0]:return np.array(K[0][1],float)*1.
    for (a,u),(b,v) in zip(K,K[1:]):
        if t<=b:k=float(ss(a,b,t));return np.array(u,float)*(1-k)+np.array(v,float)*k
    return np.array(K[-1][1],float)*1.
def wob(t,s,a=1.):return a*(math.sin(t*1.9+s)+.6*math.sin(t*3.7+2.1*s)+.35*math.sin(t*7.3+3.3*s))/1.95
def flick(t,ev): # bulb: 1 with drop-outs (start, length)
    v=1.
    for a,l in ev:
        if a<=t<a+l:v=min(v,[.05,.55,.0,.8,.1,.35][int((t-a)*24)%6])
    return v
def lightning(t,t0):
    v=0
    for a,h,d in((0,1,.07),(.13,.5,.05),(.24,.9,.22)):
        x=t-t0-a
        if x>=0:v=max(v,h*math.exp(-x/d))
    return v
def blend(P,Q,k):
    if k<=0:return P
    if k>=1:return Q
    O=Pose();O.hip=P.hip*(1-k)+Q.hip*k
    for n in N:
        a=Matrix(P.D[n].tolist()).to_quaternion();b=Matrix(Q.D[n].tolist()).to_quaternion();O.D[n]=np.array(a.slerp(b,k).to_matrix())
    return O
def head(P,yaw=0,pitch=0,roll=0,eye=(0,0)):
    P.D['Neck']=ry(yaw*.4)@rx(pitch*.35)@rz(roll*.3);P.D['Head']=ry(yaw*.6)@rx(pitch*.65)@rz(roll*.7)
    for S in('Left','Right'):P.D[S+'Eye']=ry(eye[0])@rx(eye[1])
def stand(t,torch=True,breath=1.,yaw=0,pitch=0,roll=0,eye=(0,0),lean=0,twist=0,larm=None,rarm=None,fing=(9,12,14,16)):
    P=Pose();b=math.sin(t*2*math.pi/2.6)*breath;P.hip=A([.004*math.sin(t*.9),-.010+.0015*b,-.02*lean/10]);P.D['Spine']=rx(lean*.5)@ry(twist*.4);P.D['Chest']=rx(lean*.5-1.4*b)@ry(twist*.6);head(P,yaw,pitch-lean*.6,roll,eye)
    for S in('Left','Right'):P.leg(S,ANK[S])
    P.arm('Left',*(larm or down(20+b,4,16)),shrug=2*b);P.arm('Right',*(rarm or (down(17,8,52) if torch else down(20+b,4,16))),shrug=2*b);P.fingers('Left',fing,thumb=8);P.fingers('Right',fing,thumb=8);return P
CYC=1.12;STEP=2*STR/ST # seconds and metres of one walking cycle
def step(t,yaw=0,pitch=0,roll=0,eye=(0,0),off=0):
    u=(t/CYC+off)%1;P=walk(u);hy=P.D['Head'];nk=P.D['Neck'];head(P,yaw,pitch,roll,eye);P.D['Head']=hy@P.D['Head'];P.D['Neck']=nk@P.D['Neck'];P.arm('Right',*down(17,8+3*math.cos(2*math.pi*u),50));return P
VW=STEP/CYC
CAM=bpy.data.cameras.new('cam');CO=bpy.data.objects.new('cam',CAM);SC_.collection.objects.link(CO);SC_.camera=CO;CAM.sensor_width=36;CAM.clip_start=.02;CAM.dof.use_dof=True;CAM.dof.aperture_blades=0
def camera(f,pos,aim,lens=35,focus=None,fst=2.,roll=0,shake=.004,t=0):
    p=Vector([pos[i]+wob(t*.8,i*2.+1,shake) for i in range(3)]);a=Vector([aim[i]+wob(t*.7,i*3.+5,shake*1.4) for i in range(3)]);q=(a-p).to_track_quat('-Z','Y')@Quaternion((0,0,1),math.radians(roll));CO.location=p;CO.rotation_mode='QUATERNION';CO.rotation_quaternion=q;CAM.lens=float(lens);fo=Vector(focus if focus is not None else aim);CAM.dof.focus_distance=max(.05,(fo-p).dot((a-p).normalized()));CAM.dof.aperture_fstop=float(fst)
    CO.keyframe_insert('location',frame=f);CO.keyframe_insert('rotation_quaternion',frame=f);CAM.keyframe_insert('lens',frame=f);CAM.dof.keyframe_insert('focus_distance',frame=f);CAM.dof.keyframe_insert('aperture_fstop',frame=f)
def lights(f,l=(1,1,1),moon=1,bolt=0,torch=None,who=None,amb=1):
    for i,(li,m) in LM.items():
        li.energy=float(30*l[i]);li.keyframe_insert('energy',frame=f);e=m.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'];e.default_value=float(.02+26*l[i]);e.keyframe_insert('default_value',frame=f)
    MOON.energy=float(120*moon+3000*bolt);MOON.keyframe_insert('energy',frame=f);e=SKY.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'];e.default_value=float(.8*moon+16*bolt);e.keyframe_insert('default_value',frame=f)
    b=SC_.world.node_tree.nodes['Background'].inputs[1];b.default_value=float(.8*amb+1.5*bolt);b.keyframe_insert('default_value',frame=f)
    if who is not None:
        for w in who:
            w.spot.energy=float(150*torch);w.spot.keyframe_insert('energy',frame=f);e=w.lens.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'];e.default_value=float(.02+45*torch);e.keyframe_insert('default_value',frame=f)
def fill(loc,aim,e,size=.5,color=(1,.75,.5)):
    l=bpy.data.lights.new('fill','AREA');l.energy=e;l.size=size;l.color=color;l.volume_factor=0;o=bpy.data.objects.new('fill',l);CAST.objects.link(o);o.location=loc;o.rotation_euler=(Vector(aim)-Vector(loc)).to_track_quat('-Z','Y').to_euler();return l
def both(f,P,x,y,yaw,lid,aim=None,Q=None,lid2=None,aim2=None):
    TA.place(f,x,y,yaw);TA.pose(f,P,lid,aim,yaw,(x,y))
    if TB is not None:TB.place(f,x,y,yaw,True);TB.pose(f,Q or P,lid if lid2 is None else lid2,aim2 or aim,yaw,(x,y))
def blink(t,*at):return max([0]+[92*float(ss(a-.07,a,t)*ss(a+.15,a+.05,t)) for a in at])
TA=Toby('A');TB=Toby('B') if S_ not in('s1','s2') else None
CUR=None;EX={}
if S_ in('s1','s3','s4','s9'): # the hand that holds the torch must not cut the beam
    for o in CAST.objects:
        if o.name.startswith('Hands'):o.visible_shadow=False
# ================= the shots: name -> (seconds, function(frame, t))
def s1(f,t):
    y=7.3-VW*t;P=step(t,yaw=8*math.sin(t*.9),pitch=3);aim=(.75*math.sin(t*1.15+.4),y-3.2,.75+.35*math.sin(t*.8));TA.place(f,.02,y,0);TA.pose(f,P,6+blink(t,2.2),aim,0,(.02,y));TA.show(f,'fear')
    lights(f,(.0,.55*flick(t,[(3.1,.5)]),.0),1,lightning(t,1.35),1,[TA]);camera(f,(-.18,-2.6+.10*t,.62),(.03,5,1.02),27,(.02,y,1.2),2.8,t=t,shake=.003)
def s2(f,t):
    y=5.9-VW*t;P=step(t);TA.place(f,.0,y,0);TA.pose(f,P,6,(.3*math.sin(t),y-2.4,.0),0,(0,y));TA.show(f,'fear');EX.setdefault('q',fill((.9,3.2,1.5),(0,4.3,0),9,.4));lights(f,(0,1.,1.),1.6,0,1,[TA]);camera(f,(-.60,y-1.22,.12),(.03,y-.02,.24),34,(.06,y-.12,.15),1.6,t=t,shake=.004)
def s3(f,t):
    y=5.2-VW*t;yw=float(kf(t,(.4,0),(1.0,-24),(1.9,-24),(2.6,20),(3.4,24)));P=step(t,yaw=yw,pitch=2,eye=(float(kf(t,(.2,0),(.6,-16),(1.9,-10),(2.2,16),(3.6,8))),0));TA.place(f,.0,y,0);aim=(float(kf(t,(.5,.1),(1.3,-.8),(1.9,-.8),(2.8,.8))),y-2.0,.95);TA.pose(f,P,4+blink(t,1.75),aim,0,(0,y));TA.show(f,'fear')
    lights(f,(0,1.15*flick(t,[(2.7,.45)]),.22),1.3,0,1,[TA]);both_=0;l=EX.setdefault('b',fill((.1,4,.6),(0,5,1.4),.8,.5,(1,.88,.7)));o=[o for o in CAST.objects if o.data==l][0];o.location=(.35,y-.85,.75);o.keyframe_insert('location',frame=f);camera(f,(.16,y-1.55,1.22),(.02,y,1.25),43,(0,y-.13,1.38),1.6,t=t,shake=.007)
def s4(f,t):
    X0=-.50;y=4.75-VW*t;yS=3.55;ts=(4.75-yS)/VW;P=step(t,yaw=float(kf(t,(1.2,0),(2.0,-12),(3,-10))),pitch=2);aim=(X0-.1,y-2.6,.55);yb=max(y,yS);Q=P
    if t>ts-.15:Q=blend(P,stand(t,breath=.3,yaw=float(kf(t,(ts+1.0,0),(ts+2.9,44))),pitch=float(kf(t,(ts+1.,2),(ts+2.9,7))),roll=float(kf(t,(ts+2.6,0),(ts+3.8,9))),eye=(float(kf(t,(ts+.45,0),(ts+.8,22),(ts+2.9,2))),0),rarm=down(14,4,12)),float(ss(ts-.15,ts+.3,t)))
    TA.place(f,X0,y,0);TA.pose(f,P,5,aim,0,(X0,y));TA.show(f,'fear');TB.place(f,X0,yb,0,True);TB.pose(f,Q,float(kf(t,(ts,5),(ts+2,14))),aim if t<ts else (X0+.05,2.6,float(kf(t,(ts,.55),(ts+.8,.0)))),0,(X0,yb));TB.show(f,'fear')
    fl=flick(t,[(ts+1.75,.3)]);lights(f,(.25,1.25*fl,.35),1.2,0,1,[TA]);lights(f,(.25,1.25*fl,.35),1.2,0,float(kf(t,(ts,1),(ts+.6,.12))),[TB]);gl=EX.setdefault('c',fill((1.5,2.2,1.5),(2.7,3.55,1.35),0,.4,(.55,.75,1)));gl.energy=4.5*float(ss(ts+1,ts+3.2,t));gl.keyframe_insert('energy',frame=f);p=float(ss(2.2,3.9,t));q=float(ss(3.6,7.6,t));camera(f,(-.12+.10*q,.86+.10*q,1.34),(.62+.46*p,2.75-.70*p,1.12+.05*q),25+4*p+7*q,kf(t,(1.6,(X0,3.9,1.2)),(3.2,(2*W-X0,yS,1.3))),2.2,t=t,shake=.004)
def s5(f,t): # he hears knuckles on glass behind him
    k=float(ss(0,.45,t));yw=float(kf(t,(2.75,0),(4.5,62)));P=stand(t+1,breath=1.6,yaw=yw*.8,pitch=2-3*float(ss(1.15,1.3,t)),eye=(float(kf(t,(1.25,0),(1.45,0),(1.75,24),(3.2,24),(4.4,10))),0),twist=yw*.35,lean=2);x,y=-.10,-.35;TA.place(f,x,y,0);TA.pose(f,P,float(kf(t,(1.12,6),(1.2,-6)))+blink(t,.7,2.45),(-.1,y-2.2,float(kf(t,(1.1,.9),(1.6,.35)))),0,(x,y));TA.show(f,'fear')
    TB.place(f,-.12,2.35,20,True);TB.pose(f,stand(t,yaw=0,rarm=down(14,4,12)),14,(0,2,0),20,(-.12,2.35));TB.show(f,'fear');lights(f,(.55,.75,.2),1.2,0,.8,[TA]);lights(f,(.55,.75,.2),1.2,0,0,[TB]);camera(f,(-.44,y-1.30+.12*t/5,1.36),(x+.16,y,1.325),48,(x,y-.14,1.40),1.8,t=t,shake=.003)
WAVE_L=([.50,-.50,.42],[.10,.95,.26])
def larm(k):
    a=down(20,4,16);return (nrm(np.array(a[0])*(1-k)+np.array(WAVE_L[0])*k),nrm(np.array(a[1])*(1-k)+k*np.array(WAVE_L[1])+k*(1-k)*2*np.array([.25,0,.9])))
def s6(f,t): # face to face; he tests it with a raised hand
    k=float(ss(.9,1.7,t)*ss(3.35,2.75,t));kb=float(ss(.9,1.7,t));tl=6*float(ss(.2,.8,t)*ss(2.2,1.7,t));x,y,yaw=.02,2.02,90
    mk=lambda q,r=0:stand(t+2,breath=1.3,roll=tl+r,pitch=1,larm=larm(q),fing=(3,4,5,6) if q>.4 else(9,12,14,16));P,Q=mk(k),mk(kb,float(kf(t,(3.4,0),(4.6,9))));both(f,P,x,y,yaw,4+blink(t,.5),(1.1,2.0,.55),Q,4+(blink(t,.5) if t<3 else 0),(1.1,2.0,.55));TA.show(f,'fear');TB.show(f,'fear')
    lights(f,(0,1.2,.25),1.1,0,.35,[TA,TB]);EX.setdefault('g',fill((1.45,2.75,1.35),(2.15,2.02,1.3),.5,.35,(1,.8,.58)));p=t/5;camera(f,(-.88,2.62-.06*p,1.50),(1.25,1.93,1.24),36+3*p,(2*W-x-.12,2.02,1.38),2.2,t=t,shake=.004)
def s7(f,t): # he sees that his own hand is down
    e=float(kf(t,(0,0),(.35,0)));dn=float(ss(.2,.4,t)*ss(1.35,1.2,t));P=stand(t+4,breath=2.2,yaw=6*dn,pitch=9*dn-3*float(ss(1.3,1.5,t)),eye=(7*dn,16*dn),lean=-7*float(ss(1.35,1.75,t)));x,y=.02,2.02;TA.place(f,x-.07*float(ss(1.4,1.9,t)),y,90);TA.pose(f,P,float(kf(t,(0,6),(1.25,6),(1.36,-8)))+blink(t,1.27),(1.1,2,.55),90,(x,y));TA.show(f,'fear');TB.hide();TB.torch_off();lights(f,(0,1.15,.35),1.1,0,.3,[TA])
    if 'z' not in EX:EX['z']=1;FRMH();fill((1.0,1.75,1.0),(0,2.02,1.35),2.2,.5,(1,.8,.58))
    camera(f,(1.36-.16*t/2.6,1.84,1.34),(0,2.03,1.33),56,(.17,2.02,1.40),1.8,t=t,shake=.004)
def s8(f,t): # the face in the glass changes its mind
    g=t>=2.62;fl=flick(t,[(1.7,.3),(2.45,.17)])*(0 if 2.54<=t<2.72 else 1);rl=float(kf(t,(.3,2),(2.3,13)));w=float(ss(3.1,3.4,t));fg=[max(0,42*math.sin(5.2*(t-3.1)-.75*i))*w for i in range(4)];ar=larm(1);P=stand(t+2,breath=.15,roll=rl,pitch=float(kf(t,(2.5,2),(2.72,10))),larm=ar,fing=fg if g else(3,4,5,6),eye=(0,-9 if g else 0));x,y=.02 if not g else .30,2.02
    TB.place(f,x,y,90,True);TB.pose(f,P,24 if g else 5,(1.1,2,.55),90,(x,y));TB.show(f,'grin' if g else 'fear');TA.hide();TA.torch_off();lights(f,(0,1.2*fl,.15),1.,0,.12,[TB]);X=2*W-x;pp=float(ss(0,5,t));camera(f,(.62+.16*pp,2.10,1.38),(X-.1,2.0-.05*(1-pp),1.305),42+7*pp,(2*W-(.02 if not g else .30)-.17,2.02,1.40),2.,roll=float(kf(t,(1,0),(4.5,-4))),t=t,shake=.003)
def s9(f,t): # the lamp dies; the torch comes back; nobody is in the glass
    on=0 if t<2.35 else(.7 if t<2.42 else 0 if t<2.75 else 1);l=flick(t,[(.35,.45)]) if t<.8 else 0;GL.node_tree.nodes['Math'].inputs[1].default_value=.05;x,y=-.05-.10*float(ss(.2,.8,t)),2.12;sh=wob(t*3.5,2,.05);aim=(3.3,1.30+.28*float(ss(3.4,4.3,t))+sh,1.25+wob(t*3.1,4,.05)-.45*float(ss(3.4,4.3,t)));P=stand(t*1.3,breath=2.,lean=-4,rarm=down(20,30,62),yaw=float(kf(t,(3.3,0),(4.2,-8))));TA.place(f,x,y,90);TA.pose(f,P,0,aim,90,(x,y));TA.show(f,'fear')
    TB.place(f,.42,2.02,90,True);TB.pose(f,stand(t,breath=0,roll=8,pitch=8,larm=larm(1)),24,(1,2,0),90,(.42,2.02));TB.show(f,'grin',t<1.6)
    TBH(f,t>=1.6)
    lights(f,(0,1.1*l,0),.8,0,on*2.2,[TA],amb=.7);TB.spot.energy=0;EX.setdefault('r',fill((.95,2.0,1.2),(-.1,2.0,1.35),0,.3,(1,.93,.8))).energy=4*on;EX['r'].keyframe_insert('energy',frame=f);camera(f,(-.93,2.86,1.56),(1.3,1.86,1.18),30+2*t/5,(1.1,2.0,1.25),2.8,t=t,shake=.006)
def s10(f,t): # it is behind him
    x,y=-.16,1.0;cr=[float(ss(3.0+.16*i,3.35+.16*i,t)) for i in range(4)];ey=float(kf(t,(3.5,0),(3.8,24)));b=lightning(t,5.0);P=stand(t*1.5,breath=2.4,pitch=2,eye=(ey,3*float(ss(3.6,3.9,t))),yaw=float(kf(t,(.2,0),(.9,-16),(1.8,-6),(4.1,0))),lean=2,rarm=down(16,24,62));TA.place(f,x,y,0);TA.pose(f,P,float(kf(t,(3.2,4),(3.35,-8)))+blink(t,1.3),(-.1,-1.2,.55),0,(x,y));TA.show(f,'fear')
    r=float(ss(.9,3.1,t));bx,by=x+.35+.07*(1-r),y+.37+1.95*(1-r);Q=stand(t,torch=False,breath=0,roll=10*r,pitch=7,lean=3);Q.arm('Right',[.34,.02,1],[.10,.10,1],shrug=16);Q.D['RightHand']=R([-.72,-.69,0],-90*D2)@R([0,0,1],0);Q.fingers('Right',[62*(1-c)+20*c for c in cr],thumb=20);TB.place(f,bx,by,0);TB.pose(f,Q,20);TB.show(f,'grin')
    if 'f' not in EX:EX['f']=fill((-.2,-.35,.55),(x,y,1.35),1.5,.35,(1,.86,.66));EX['e']=fill((.75,.55,1.0),(x+.4,y+.42,1.4),0,.25,(.50,.70,1));only(EX['f'],TA)
    EX['f'].energy=7+1.2*wob(t*4,1);EX['f'].keyframe_insert('energy',frame=f);EX['e'].energy=float(kf(t,(1.9,0),(3.6,2.6)))+16*b;EX['e'].keyframe_insert('energy',frame=f)
    lights(f,(0,0,0),.8,b*1.3,.55,[TA],amb=.5);camera(f,(.02,y-1.50+.06*t,1.33),(x+.18,y,1.225),42+3*t/6,(x,y-.13,1.40),kf(t,(2.6,1.7),(4.6,4.5)),t=t,shake=.005)
def s11(f,t): # morning light in the hall; the wrong one is outside
    x,y=-.02,1.78;wv=float(ss(1.5,2.1,t)*ss(4.1,3.6,t));u=t-4.1;P=stand(t,torch=False,breath=1,yaw=float(kf(t,(.2,0),(1.1,-15),(3.7,-15),(4.2,0))),eye=(float(kf(t,(.1,0),(.4,-9),(1.1,-4),(3.7,-4),(4.1,3))),0),roll=float(kf(t,(.3,0),(1.6,8),(3.8,0))),pitch=4)
    if wv>0:
        a0,b0=down(20,4,16);a1,b1=nrm([.72,-.62,.25]),nrm([.22+.26*math.sin(7.*(t-1.9)),.95,.12]);P.arm('Right',nrm(np.array(a0)*(1-wv)+a1*wv),nrm(np.array(b0)*(1-wv)+np.array(b1)*wv+wv*(1-wv)*np.array([.5,0,1.4])));P.fingers('Right',[8*(1-wv)]*4,thumb=2)
    yaw=-90;yy=y
    if u>0:
        k=float(ss(0,.6,u));yaw=-90+90*k;WK=walk((u/CYC)%1);head(WK,yaw=-8*(1-k));P=blend(P,WK,float(ss(.05,.5,u)));yy=y-VW*1.25*max(0,u-.25)
    TB.place(f,x,yy,yaw);TB.pose(f,P,16+blink(t,.9,3.4));TB.show(f,'grin');TB.torch_off()
    HL=dict(Left=(2.6,3.5,4.9,5.8,6.6),Right=(2.6,3.5,5.35,6.2,6.6));up={S:max(float(ss(a-.34,a-.10,t)*(1-ss(a-.07,a,t))) for a in HL[S]) for S in HL};hit={S:max(math.exp(-max(0,t-a)/.12)*(t>=a-.01) for a in HL[S]) for S in HL};hb=max(hit.values());ub=max(up.values())
    Q=stand(t*1.4,torch=False,breath=2.5,lean=5+6*hb-7*ub,yaw=5*math.sin(t*1.7)+5*(up['Left']-up['Right']),pitch=-3+5*hb,roll=5*(up['Right']-up['Left']))
    for S in('Left','Right'):
        r=up[S];Q.arm(S,nrm(np.array([.42,-.34,.80])*(1-r)+np.array([.72,.42,.35])*r),nrm(np.array([-.06,.74,.60])*(1-r)+np.array([-.16,.98,.02])*r),shrug=6+16*r);Q.fingers(S,72,thumb=38)
    mx,my=.76,2.10;TA.place(f,mx,my,90,True);TA.pose(f,Q,-4+blink(t,4.4));TA.show(f,'fear');TA.torch_off()
    if 'k' not in EX:EX['k']=fill((-.95,1.3,2.2),(0,1.9,1.2),4.2,.7,(1,.80,.55));EX['m']=fill((1.55,1.35,1.9),(1.5,2.1,1.3),1.6,.3,(.55,.75,1))
    o1=float(1-ss(6.35,6.4,t));o2=flick(t,[(6.9,.35)])*float(1-ss(7.2,7.25,t));EX['k'].energy=4.2*o2;EX['k'].keyframe_insert('energy',frame=f);EX['m'].energy=1.6*o2;EX['m'].keyframe_insert('energy',frame=f)
    lights(f,(1.*o1,1.2*o2,.8*o1),1.2*(1 if t<7.2 else .12),amb=1 if t<7.2 else .1);p=float(ss(4.3,7.2,t));camera(f,(-1.02,2.12,1.40),(1.1,1.95+.13*p,1.27),24+9*p,kf(t,(0,(x-.1,y,1.4)),(4.3,(x-.1,y,1.4)),(5.0,(1.32,2.1,1.35))),2.,t=t,shake=.003)
cross_=np.cross
def only(l,T):
    o=[o for o in CAST.objects if o.data==l][0];c=bpy.data.collections.new('only');SC_.collection.children.link(c)
    for q in CAST.objects:
        if q.type=='MESH' and any(m.type=='ARMATURE' and m.object is T.arm for m in q.modifiers):c.objects.link(q)
    o.light_linking.receiver_collection=c
def FRMH():
    for c in(FRM,WALLP):c.hide_render=True
def TBH(f,h=True):
    for o in CAST.objects:
        if any(m.type=='ARMATURE' and m.object is TB.arm for m in o.modifiers) or o.parent is TB.torch:
            if h or not any(o in v for v in TB.face.values()):o.hide_render=h;o.keyframe_insert('hide_render',frame=f)
SH=dict(s1=(5.2,s1),s2=(2.6,s2),s3=(3.8,s3),s4=(7.6,s4),s5=(4.8,s5),s6=(4.8,s6),s7=(2.4,s7),s8=(5.0,s8),s9=(4.8,s9),s10=(5.45,s10),s11=(8.0,s11))
if __name__=='__main__':
    dur,fn=SH[S_];n=round(dur*FPS);times=None if MODE=='full' else [float(x) for x in MODE.split(',')]
    frames=range(0,n+2) if times is None else sorted({max(0,round(t*FPS)+1+d) for t in times for d in(-1,0,1)})
    for f in frames:
        t=max(0,(f-1)/FPS);fn(f,t)
        for o,a,b in motes:o.location=((a[0]*2-1)*1.05+.03*math.sin(t*.5+a[1]*9),(a[1]*13-4+b[1]*.02*t),a[2]*2.6+b[2]*.012*t);o.keyframe_insert('location',frame=f)
        sw=.10*math.sin(2*math.pi*t/2);PEND.matrix_world=Matrix.Translation((CK[0]+.162,CK[1]+.62*math.sin(sw),1.15-.62*math.cos(sw)))@Matrix.Rotation(math.pi/2,4,'Y');PEND.keyframe_insert('location',frame=f)
    # steps, not ramps, for things that switch
    for a in bpy.data.actions:
        for ly in a.layers:
            for st_ in ly.strips:
                for cb in st_.channelbags:
                    for fc in cb.fcurves:
                        for k in fc.keyframe_points:k.interpolation='CONSTANT' if 'energy' in fc.data_path or 'default_value' in fc.data_path or 'hide' in fc.data_path else 'LINEAR'
    s=SC_;s.render.engine='BLENDER_EEVEE';s.render.resolution_x=1920;s.render.resolution_y=804;s.render.resolution_percentage=PCT;s.render.fps=FPS;e=s.eevee;e.taa_render_samples=SMP;e.use_raytracing=True;e.ray_tracing_options.resolution_scale='2';e.use_shadows=True;e.shadow_pool_size='1024';e.shadow_resolution_scale=.5
    for k,v in dict(volumetric_end=14,volumetric_start=.05,volumetric_tile_size='8',volumetric_samples=64,use_volumetric_shadows=True,volumetric_shadow_samples=16,shadow_ray_count=1,shadow_step_count=6,use_volume_custom_range=True).items():
        try:setattr(e,k,v)
        except Exception as x:print('skip',k,x)
    s.render.use_motion_blur=times is None or len(times)<4;s.render.motion_blur_shutter=.42;s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';s.view_settings.exposure=1.0
    s.render.image_settings.file_format='JPEG';s.render.image_settings.quality=97;import time
    for t in(times or[]):
        t0=time.time();s.frame_set(round(t*FPS)+1);s.render.filepath=HERE+f'st/{S_}_{t:05.2f}.jpg';bpy.ops.render.render(write_still=True);print('STILL',S_,t,round(time.time()-t0,1),'s')
    if times is None:
        a,b=1,n
        if len(ARG)>4:a,b=[int(q) for q in ARG[4].split('-')]
        os.makedirs(HERE+f'fr/{S_}',exist_ok=True)
        for f in range(a,b+1):
            p=HERE+f'fr/{S_}/{f:04d}.jpg'
            if os.path.exists(p):continue
            t0=time.time();s.frame_set(f);s.render.filepath=p;bpy.ops.render.render(write_still=True)
            if f%24==0:print('FRAME',S_,f,round(time.time()-t0,2),flush=True)
