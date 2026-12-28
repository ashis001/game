# build.py: Shri Ram, stage 1: body, dhoti, pleats, waist cloth, upper cloth, thread, beads, garland, hair, quiver, and the bow
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from parts import *;from human import *;from dress import *;import look
W=sys.argv[sys.argv.index('--')+1];ONLY=os.environ.get('ONLY_H');clean();U=1.27
TOP,HEM=1.075,.205;rng=np.random.default_rng(11)
h=human('Ram',**look.BODY,scalp='cap',hide=lambda p:(p[:,2]<TOP-.012)&(p[:,2]>HEM+.09)&(np.abs(p[:,0])<.33));J=h.J;K=Skin(h);Y=J['spine'][1][1];S=look.cloth(look.SAFFRON);M=look.cloth(look.MAROON)
def part(name,kind,make,src=None,ray=(.006,.018),uv=1.,gain=1.,**k):
    """make(bunch, fine) twice: once rich, once light"""
    b=Bunch();make(b,True);H=b.out('H_'+name,kind,U);b=Bunch();make(b,False);L=b.out('L_'+name);tag(L,[H.name]+(src or []),ray,uv,gain,**k);log(name,len(H.data.polygons),'->',tris(L));return H,L
# ---------------------------------------------------------------- dhoti: two wrapped legs, pleats in front, a tuck behind
dh=Dhoti(h,K,TOP,HEM)
def legs_(b,fine):
    for side in(0,1):surf(b,dh.leg(side,fine,cols=S),*((420,560) if fine else (30,27)),closed=True,out=lambda c:np.c_[dh.ax(c[:,2])[:,0]*(1 if side==0 else -1),dh.ax(c[:,2])[:,1:]])
part('Dhoti','Cloth',legs_,ray=(.026,.056),uv=.95,gain=1.15)
yf=min(K.front(0,z) for z in(1.0,1.04,1.07));yb=max(K.front(0,z,sg=-1) for z in(1.0,1.04,1.07))
FRONT=[(0,yf-.030,TOP-.005),(0,yf-.048,.92),(0,yf-.050,.70),(0,yf-.034,.46),(0,yf-.016,.222)];BACK_=[(0,yb+.030,TOP-.01),(0,yb+.040,.93),(0,yb+.030,.74),(0,yb+.015,.56)]
def pleats(b,fine):
    n=9;surf(b,fan(line(FRONT),.085,.250,n,.020,S,fine),*((324,300) if fine else (n*2,9)),out=('dir',0,-1,0))
    surf(b,fan(line(BACK_),.075,.13,6,.013,S,fine,sg=-1),*((200,200) if fine else (12,6)),out=('dir',0,1,0))
part('Pleats','Cloth',pleats,ray=(.010,.026),uv=1.,gain=1.15)
# ---------------------------------------------------------------- waist cloth with a knot and two ends
WZ=1.082
def waist(b,fine):
    N=96;a=2*pi*np.arange(N)/N;R=np.array([K.ray((0,Y,WZ-.012),(np.sin(t),-np.cos(t),0),.5) for t in a]);R=blur(np.tile(R,(2,1)),6,1,True)[0]
    def fn(u,v):
        r=np.interp(u%1,np.r_[np.arange(N)/N,1],np.r_[R,R[0]]);t=2*pi*u;q=2*v-1;tilt=-.012*np.cos(t)+.004*np.sin(2*t+.6);prof=np.sqrt(np.clip(1-np.abs(q)**2.6,0,1));fd=np.sin(v*5*2*pi+.9*np.sin(3*t+.5)+1.1*np.sin(t*2));fine_=np.sin(v*13*2*pi+2*np.sin(4*t));e=r+.006+.020*prof+(.0042*fd*prof if fine else 0)+(.0012*fine_*prof if fine else 0);z=WZ+tilt+q*.040;c=mix(M['deep'],M['main'],ss(-1,.2,fd));c=mix(c,M['light'],.7*ss(.3,1,fd));g=np.abs(v-.10)<.035;c=np.where((g|(np.abs(v-.90)<.035))[:,None],M['gold'],c);return np.c_[np.sin(t)*e,Y-np.cos(t)*e,z],c
    surf(b,fn,*((720,110) if fine else (36,5)),closed=True,out=(0,Y,WZ))
part('Waist','Silk',waist,ray=(.010,.025),uv=.9,gain=1.25)
ka=rad(38);kr=K.ray((0,Y,WZ),(np.sin(ka),-np.cos(ka),0),.5)+.030;KNOT=np.array([np.sin(ka)*kr,Y-np.cos(ka)*kr,WZ-.004]);out_=unit([np.sin(ka),-np.cos(ka),0]);sidew=np.array([np.cos(ka),np.sin(ka),0])
TAILS=[(.018,.46,.085),(-.030,.35,.075)]
TP=[[KNOT+sidew*dx*k+out_*o+[0,0,-ln*f] for k,o,f in((.3,.006,.02),(1.0,.024,.16),(1.5,.030,.45),(2.0,.026,.75),(2.3,.020,1.))] for dx,ln,w in TAILS]
def tails(b,fine):
    for i,(dx,ln,w) in enumerate(TAILS):
        surf(b,ribbon_on(line(TP[i]),lambda t:np.broadcast_to(sidew,(len(t),3)),lambda t,w=w:w*(.35+.65*ss(0,.55,t)),lambda t:np.broadcast_to(out_,(len(t),3)),M,fine,pleats=3,amp=.0055,band=.009,seed=i*2,end=(None,.055)),*((90,240) if fine else (6,9)),out=('dir',*out_))
        if fine:
            e=TP[i][-1];
            for k in range(15):x=(k/14-.5)*w*.96;p0=e+sidew*x+out_*(.0055+.004*np.sin(k*1.3));tube(b,[p0+[0,0,-.034*s_]+sidew*.002*np.sin(k*2.1)*s_ for s_ in np.linspace(0,1,6)],np.array([.0022,.0030,.0022,.0026,.0028,.0012]),8,M['gold'])
        else:e=TP[i][-1];q=np.array([e+sidew*x+out_*.0055+[0,0,z_] for z_ in(.0,-.036) for x in(-w*.47,0,w*.47)]);b.add(q,facing(q,np.array([[0,1,4,3],[1,2,5,4]]),('dir',*out_)),(1,1,1))
part('Tails','Silk',tails,ray=(.010,.022),uv=1.1,gain=1.25)
def knot(b,fine):
    v,f=ball(*((90,60) if fine else (10,6)));B=np.c_[sidew,[0,0,1],out_]
    for c,sz,tw in(((0,.0,.006),(.030,.036,.022),0.),((.030,-.010,.000),(.026,.018,.015),.5),((-.028,-.012,.000),(.024,.017,.014),-.5)):
        a=np.arctan2(v[:,1],v[:,0]);g=np.sin(5*v[:,0]*3+tw*4+2*v[:,1]);k=1+.055*g*fine;p=KNOT+((v*np.array(sz)*k[:,None])+np.array(c))@B.T;b.add(p,f,mix(M['deep'],mix(M['main'],M['light'],.5*ss(.4,1,g)),ss(-1,.2,g)))
part('Knot','Silk',knot,ray=(.008,.02),uv=1.,gain=1.25)
# ---------------------------------------------------------------- upper cloth: tucked in at the waist, over the left shoulder, long down the back
def onto(pts,sg,gap):return [(x,K.front(x,z,sg=sg)-sg*gap,z) for x,z in pts]
fr=onto([(.070,1.10),(.082,1.20),(.098,1.32),(.112,1.43),(.120,1.50)],1,.012);bk=onto([(.122,1.50),(.112,1.42)],-1,.016);top=[(.122,-.050,K.t.ray_cast(Vector((.122,-.05,2.2)),Vector((0,0,-1)))[0][2]+.012),(.124,-.005,K.t.ray_cast(Vector((.124,-.005,2.2)),Vector((0,0,-1)))[0][2]+.013)]
yk=bk[-1][1];HANG=[(.110,yk+.006,1.40),(.108,yk+.022,1.22),(.106,yk+.030,1.02),(.108,yk+.034,.82),(.112,yk+.030,.62)];UP=fr+top+bk+HANG[1:];um=line(UP);nf=len(fr)+len(top)+len(bk)-1
UW=line([(.115,),(.125,),(.130,),(.120,),(.105,),(.100,),(.105,),(.120,),(.135,),(.160,),(.180,),(.190,),(.200,)])
def upn(t):
    p=um(t);out=np.zeros_like(p)
    for i,q in enumerate(p):c,n,k,d=K.t.find_nearest(Vector(q));out[i]=n
    k=ss((nf+.3)/(len(UP)-1),(nf+1.2)/(len(UP)-1),t)[:,None];return unit(out*(1-k)+np.array([0,1,0])*k)
def upper(b,fine):
    tt=np.linspace(0,1,80);nn=blur(upn(tt),4,0,False);lift=lambda t:unit(np.c_[tuple(np.interp(t,tt,nn[:,i]) for i in range(3))]);free=lambda t:ss((nf-.2)/(len(UP)-1),(nf+.8)/(len(UP)-1),t);wd=lambda t:np.c_[np.ones_like(t),0*t,.10*(1-free(t))]
    surf(b,ribbon_on(um,wd,lambda t:UW(t)[:,0],lift,S,fine,pleats=6,amp=.0040,band=.017,skin=K,free=free,seed=1,end=(None,.075)),*((150,620) if fine else (9,34)),out=lambda c:np.c_[c[:,0]*0+.10,np.where(c[:,1]>yk-.01,yk-.4,-.03),np.minimum(c[:,2],1.40)])
part('Upper','Silk',upper,ray=(.012,.028),uv=1.,gain=1.2)
o=D.objects['L_Upper'];h.wear(o,['UpperChest','Chest','Spine','LeftShoulder','Hips','Neck'])
# ---------------------------------------------------------------- sacred thread, beads, garland
def loop_front(P,back_z,back_r,n,gap):
    """a string round the neck: P = four points (x, z) of a curve from the side of the neck down to the middle of the chest"""
    P=np.array(P,float);t=np.linspace(0,1,60)[:,None];c=(1-t)**3*P[0]+3*(1-t)**2*t*P[1]+3*(1-t)*t*t*P[2]+t**3*P[3];f=[(x,K.front(x,z)-gap,z) for x,z in c];f=np.array(f);y=f[:,1];k=np.isnan(y);y[k]=np.interp(np.nonzero(k)[0],np.nonzero(~k)[0],y[~k]);y=np.minimum(y,blur(np.tile(y[:,None],(1,2)),14,0,False)[:,0]);f[:,1]=y;bk=[]
    for a in np.linspace(12,168,24):a=rad(a);x=P[0][0]*np.cos(a)*1.02;z0=P[0][1]+(back_z-P[0][1])*np.sin(a);d=unit([x,np.sin(a)*back_r+.0,.0]);c0=np.array([0,-.005,z0]);r=K.ray(c0,d,.4);bk.append(c0+d*((.08 if np.isnan(r) else r)+gap))
    ring=np.r_[f[::-1],np.array(bk),f[1:]*[-1,1,1]]
    for _ in range(6):ring=(np.roll(ring,1,0)+2*ring+np.roll(ring,-1,0))/4
    return resample(ring,n,True)
sh=np.array([.105,-.01,1.545]);hp=np.array([-.135,Y,1.11]);cn=(sh+hp)/2;cn[1]=Y-.02;TH=K.slice(cn,sh-hp,(0,-1,.12),160,.0022)
for _ in range(3):TH=(np.roll(TH,1,0)+2*TH+np.roll(TH,-1,0))/4
TH=K.lift(TH,.0022)
def thread(b,fine):
    p=resample(TH,300 if fine else 84,True);d,s_,u_=frames(p,True)
    if fine:
        t=np.linspace(0,2*pi*26,len(p),endpoint=False)
        for k in range(3):a=t+k*2*pi/3;tube(b,p+(s_*np.cos(a)[:,None]+u_*np.sin(a)[:,None])*.0016+u_*0,.0017,8,hexc('#efe8d6'),loop=True)
    else:tube(b,p,.0032,4,(1,1,1),loop=True)
H,L=part('Thread','Cloth',thread,ray=(.004,.010),uv=.6);h.wear(L,['UpperChest','Chest','Spine','Hips','Neck','LeftShoulder']);H['no_shadow']=1
NK=loop_front([(.082,1.562),(.118,1.44),(.070,1.345),(0,1.340)],1.60,.075,400,.0095);WRL=[]
def ring_limb(a,b,t,r,step):
    """places of beads round a limb, t of the way from joint a to b"""
    a=np.array(a);b_=np.array(b);c=a+(b_-a)*t;d=unit(b_-a);x=unit(np.cross(d,(0,1,0)));y=np.cross(d,x);p=[]
    for q in np.linspace(0,2*pi,48,endpoint=False):v=x*np.cos(q)+y*np.sin(q);k=K.ray(c,v,.2);p.append(c+v*((.03 if np.isnan(k) else k)+r*.92))
    p=np.array(p)
    for _ in range(3):p=(np.roll(p,1,0)+2*p+np.roll(p,-1,0))/4
    return spaced(p,step)
flip=np.array([-1,1,1.])
def beads(b,fine):
    rudraksha(b,spaced(NK,.0185),.0096,1,True,fine=fine,sides=6)
    for sg in(1,-1):
        for t,r,sd in((.945,.0068,3),(.985,.0068,5)):p=ring_limb(J['EL'],J['WR'],t,r,r*1.95);rudraksha(b,p*(flip if sg<0 else 1),r,sd,True,fine=fine)
        p=ring_limb(J['SH'],J['EL'],.50,.0075,.0146);rudraksha(b,p*(flip if sg<0 else 1),.0075,7,True,fine=fine)
H,L=part('Beads','Wood',beads,ray=(.006,.016),uv=1.);h.wear(L)
GL=loop_front([(.094,1.560),(.158,1.40),(.120,1.115),(0,1.112)],1.592,.085,600,.020);GP=spaced(GL,.0265)
def garland(b,fine):
    r=np.random.default_rng(21);d,s_,u_=frames(GP,True);n=len(GP);kinds=['marigold','jasmine','marigold','champa']
    if not fine:tube(b,spaced(GL,.030),.0085,5,(1,1,1),loop=True)
    else:tube(b,resample(GL,500,True),.0045,8,hexc('#2c4a1c'),loop=True)
    for i,p in enumerate(GP):
        c,nn,k,q=K.t.find_nearest(Vector(p));nn=unit(np.array(nn)*[1,1,.6]+[0,-.0,.0]);z=unit(nn+r.normal(0,.16,3));sz=dict(marigold=.0215,jasmine=.0165,champa=.0185)[kinds[i%4]]*r.uniform(.94,1.08);c=p+nn*.003
        if fine:
            flower(b,c,z,sz,kinds[i%4],r)
            for sg in(1,-1):dr=unit(np.cross(nn,d[i])*sg+d[i]*r.uniform(-.6,.6)+nn*.25);leaf(b,p+dr*.008,dr,nn,r.uniform(.026,.036),.0065,r)
        else:
            flower_low(b,c,z,sz*1.02,8);r.uniform(size=2)
            for sg in(1,-1):dr=unit(np.cross(nn,d[i])*sg+d[i]*.2*sg+nn*.25);w=np.cross(dr,nn)*.0070;q=np.array([p+dr*.010-w,p+dr*.010+w,p+dr*.036+nn*.002]);b.add(q,facing(q,np.array([[0,1,2]]),('dir',*nn)),(1,1,1))
H,L=part('Garland','Leaf',garland,ray=(.012,.024),uv=1.35,gain=1.1);h.wear(L,['UpperChest','Chest','Neck','Spine'])
# ---------------------------------------------------------------- hair
import hair,crown,necklace;_,LK=hair.wear(h,part)
crown.tilak(h);crown.brows(h,*look.BROWS);f=D.objects['L_Face'];f['src']=json.dumps(['H_Head','H_Body','H_Tilak','H_Brows','H_Comb']);f['uv']=2.7;f=D.objects['L_Scalp'];f['src']=json.dumps(['H_Head','H_Body','H_Comb'])
# ---------------------------------------------------------------- royal set: crown, feather, earrings, necklaces (switchable)
crown.earrings(h,part);crown.crown(h,part);necklace.wear(h,part)
for n in('Pearls','Necklace','NeckStone','Chains'):h.wear(D.objects['L_'+n],['UpperChest','Chest','Neck','Spine','LeftShoulder','RightShoulder'])
import strands;strands.sheet(W+'/strands.png',crown.FEATHER,hair.tone)
for n in('Pearls','Necklace','NeckStone','Chains','Crown','Stones','Feather','Earrings','EarPearls','Garland','Beads'):D.objects['H_'+n]['no_shadow']=1 # what can be taken off leaves no painted shadow
# ---------------------------------------------------------------- quiver on the back, strap across the chest
QB=np.array([.055,K.front(.05,1.12,sg=-1)+.072,1.135]);QT=np.array([-.155,K.front(-.12,1.45,sg=-1)+.078,1.575]);qd=unit(QT-QB);ql=np.linalg.norm(QT-QB);QM=basis(qd,(0,1,0))
LE,LD,GO=hexc('#6b2a1c'),hexc('#35120c'),hexc('#c79a45')
def quiver(b,fine):
    def fn(u,v):
        a=2*pi*u;r=np.interp(v,(0,.02,.05,.5,.93,.97,1),(.018,.035,.041,.046,.052,.056,.054));z=v*ql;rel=0*v;c=np.broadcast_to(LE,(len(v),3)).copy();x=(a*4/(2*pi))%1-.5;y=(v*5.2)%1-.5
        d=np.hypot(x*1.0,y*1.35);vine=np.abs(np.sin(a*4)*.5-np.sin(v*5.2*2*pi)*.5);lot=1-ss(.20,.24,np.hypot(x*1.25,y)*(1+.35*np.cos(np.arctan2(y,x)*8)));ring=(1-ss(.02,.035,np.abs(d-.38)));m=np.maximum(lot,ring)*(v>.12)*(v<.86);c=mix(c*(.8+.25*noise2(u*30,v*30,4))[:,None],GO,m*.9);rel=rel+.0014*m
        for a0,a1 in((.03,.115),(.47,.515),(.865,.985)):on=(v>a0)&(v<a1);q=(v-a0)/(a1-a0);c[on]=GO*(.75+.3*np.sin(q[on]*pi))[:,None];rel=rel+np.where(on,.0032*np.sin(np.clip(q,0,1)*pi)**.4,0);bd=np.where(on,(1-ss(.5,.75,np.hypot(((a*14/pi)%1-.5)*1.4,(q-.5)*2.2))),0);rel=rel+.0022*bd;c=mix(c,hexc('#8a1c20'),bd*(a0>.4)*.0+0*bd)
        r=r+rel;return QB+np.c_[np.cos(a)*r,np.sin(a)*r,z]@QM.T,c
    surf(b,fn,*((300,420) if fine else (14,9)),closed=True,out=lambda c:QB+np.outer((c-QB)@qd,qd));v,f=ball(*((40,20) if fine else (10,4)));b.add(QB+(v*[.035,.035,.020]+[0,0,.004])@QM.T,f,GO);a=2*pi*np.arange(14)/14;q=QB+np.r_[np.c_[np.cos(a)*.053,np.sin(a)*.053,0*a+ql-.012],[[0,0,ql-.012]]]@QM.T;i=np.arange(14);b.add(q,facing(q,np.c_[i,(i+1)%14,0*i+14],('dir',*qd)),hexc('#0d0605'))
part('Quiver','Leather',quiver,ray=(.008,.02),uv=1.1)
AR=[(.030*np.cos(a)*q,.030*np.sin(a)*q,l,t) for a,q,l,t in((.2,1.1,.17,.3),(1.2,1.2,.20,1.),(2.3,1.15,.155,2.),(3.3,1.2,.185,.7),(4.3,1.1,.165,1.6),(5.3,1.2,.195,2.4),(.0,0.,.215,0.))]
def arrows(b,fine):
    for i,(x,y,l,t) in enumerate(AR):
        p0=QB+QM@np.array([x*.7,y*.7,ql-.10]);p1=QB+QM@np.array([x*1.25,y*1.25,ql+l]);d=unit(p1-p0);B=basis(d,(np.sin(t),np.cos(t),0));tube(b,np.linspace(p0,p1,12 if fine else 2),.0036 if fine else .0040,12 if fine else 4,hexc('#8a5a2c'));fc=hexc(['#efe6d2','#d98a1e','#efe6d2','#a8242a','#efe6d2','#2f6a58','#efe6d2'][i])
        for k in range(3):
            a=2*pi*k/3;w=B@np.array([np.cos(a),np.sin(a),0]);side=np.cross(d,w)
            if fine:
                u,v=grid_uv(8,60,False);h_=.0165*np.clip(np.minimum(v/.25,1),0,1)**.8*np.where(v>.9,1-(v-.9)*3,1);z=-.115+.10*v;cut=.0012*np.sin(v*160)*u;p=p1+np.outer(z-cut*2,d)+np.outer(.003+u*h_,w)+np.outer(.0010*np.sin(v*130+u*5),side);c=mix(fc,fc*.45,.45*(np.sin(v*130+u*5)>.6)+.5*((v>.42)&(v<.55)));f=gridf(8,60,False);b.add(p,f,c)
            else:p=np.array([p1+d*z+w*r for z,r in((-.115,.003),(-.088,.0185),(-.022,.0185),(-.015,.003))]);b.add(p,np.array([[0,1,2,3]]),(1,1,1))
        v,f=ball(*((12,8) if fine else (4,3)));b.add(p1+(v*[.0052,.0052,.008])@B.T,f,hexc('#c79a45'))
H,L=part('Arrows','Paint',arrows,ray=(.004,.010),uv=.7)
s0=np.array([-.112,-.005,1.55]);s1=np.array([.150,Y,1.19]);c0=(s0+s1)/2;c0[1]=Y-.01;SL=K.slice(c0,s0-s1,(0,-1,-.10),200,.004)
for _ in range(5):SL=(np.roll(SL,1,0)+2*SL+np.roll(SL,-1,0))/4
sn=unit(np.cross(s0-s1,(0,-1,-.10)))
def strap(b,fine):
    p=resample(SL,480 if fine else 44,True);n=len(p);wd_=.013
    cols=5 if not fine else 25;V=[];Cc=[]
    for j in range(cols):
        x=(j/(cols-1)-.5)*2;q=K.lift(p+sn*x*wd_,.0085+.0030*(1-abs(x)**4));V.append(q);t=np.arange(n);st=(np.abs(abs(x)-.72)<.07)&(t%8<5);stud=np.hypot((t/n*60%1-.5)*.5,x*.35)<.12;Cc.append(np.where(stud[:,None],GO,np.where(st[:,None],hexc('#d9a35a'),LE*(.75+.35*(1-abs(x)**2)))))
    V=np.array(V).transpose(1,0,2).reshape(-1,3);Cc=np.array(Cc).transpose(1,0,2).reshape(-1,3);f=gridf(cols-1,n,False);f=f%(n*cols);b.add(V,facing(V,f,(0,Y,1.36)),Cc)
H,L=part('Strap','Leather',strap,ray=(.005,.014),uv=.8);h.wear(L,['UpperChest','Chest','Spine','RightShoulder','Neck'])
# ---------------------------------------------------------------- the bow, standing beside him; grip in the middle
BO=np.array([1.0,0,.80])
def bow(b,fine):
    s_=np.linspace(-1,1,401 if fine else 37);L_=np.where(s_>0,.70,.64);z=s_*L_;x=.004-.150*np.abs(s_)**1.9+.070*ss(.80,1.02,np.abs(s_));p=BO+np.c_[x,0*x,z];r=np.interp(np.abs(s_),(0,.07,.10,.13,.45,.80,.93,.97,1),(.0150,.0150,.0190,.0165,.0160,.0110,.0085,.0125,.0040));n=len(p);k=20 if fine else 7
    wood,dark,gold=hexc('#5a2412'),hexc('#2a0e08'),hexc('#d0a04a')
    def col(t,a):
        s=np.abs(s_)[:,None]+0*a;v=np.sin(s*90+a*1.);c=mix(wood,dark,.35+.3*np.sin(a*3+s*20));vine=(np.abs(np.sin(s*55)*1.3-np.sin(a))<.22)&(s>.17)&(s<.78);c=mix(c,gold,vine*.95);g=((s>.085)&(s<.15))|((s>.44)&(s<.475))|((s>.78)&(s<.835))|(s>.925);c=mix(c,gold*(.8+.25*np.sin(s*260))[...,None],g*1.);grip_=(s<=.085);return mix(c,mix(hexc('#7a1420'),hexc('#3c0810'),(np.sin(s*620+a)>.2)*1.),grip_*1.)
    R=r[:,None]*np.ones((n,k))
    if fine:S_=np.abs(s_)[:,None];a=2*pi*np.arange(k)/k;R=R*(1+.05*np.sin(S_*260)*((S_>.085)&(S_<.15))+.10*((S_>.44)&(S_<.475))+.10*((S_>.78)&(S_<.835))+.05*np.sin(S_*620+a)*(S_<.085))
    tube(b,p,R,k,col if fine else (1,1,1),up=(0,1,0));i0,i1=(np.argmin(np.abs(s_-q)) for q in(-.955,.955));tube(b,np.linspace(p[i0],p[i1],3)+[-.004,0,0],.0014 if fine else .0018,8 if fine else 4,hexc('#e8dcc0'))
H,L=part('Bow','Paint',bow,ray=(.004,.012),uv=.9);H['no_shadow']=1;L['shade']=json.dumps(['H_Bow'])
GB=GL[np.argmin(GL[:,2]+9*(GL[:,1]>0))]
D.objects['L_Body']['DRESS']=json.dumps(dict(front=FRONT,back=BACK_,tails=[np.array(t).tolist() for t in TP],hang=[(UP[len(fr)+len(top)][0],yk+.004,1.45)]+[list(map(float,q)) for q in HANG],garland=[[0,float(K.front(0,1.32)-.02),1.32],[0,float(K.front(0,1.21)-.022),1.21],[0,float(GB[1]),1.108]],locks=[[i,[np.array(q).tolist() for q in p]] for p,w,i,_ in LK],cards=[[np.array(p).tolist(),float(w),int(i),float(q)] for p,w,i,q in LK],axis=[0.,float(J['EYE'][1]+.085)],bow=BO.tolist()),default=float)
q=D.materials['K_Hair'];next(n for n in q.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=.66 # combed, oiled hair, but not wet
log('TOTAL light',{o.name[2:]:tris(o) for o in D.objects if o.name[:2]=='L_'},sum(tris(o) for o in D.objects if o.name[:2]=='L_'))
save(W+'/1_parts.blend')
