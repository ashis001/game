# crown.py: builders any of the princes can use: the golden crown of the Sun line, its peacock feather, pearl earrings, strings of pearls, the tilak.
# Measures are the units of the face sheet (kit/human.py, PORTRAIT): X from the middle line, H above the chin.
import numpy as np
from parts import *
from human import mix,unit,base,earzone,resample
from dress import Bunch,surf,ball,tube,basis,gridf,grid_uv,facing,spaced,line
from mathutils import Vector
from mathutils.bvhtree import BVHTree
pi=np.pi
FEATHER=[] # its barbs, for the sheet of strands.py: (across, along, width, colours)
GO,LI,DK,RB,PE=(hexc(c) for c in('#b98d47','#e9d093','#5f3f1a','#8e0f22','#e6dccb'))
def frame(h):
    """height of the chin, size of one unit, depth of the eye corner"""
    c=h.P[780];return c[2],(h.J['EYE'][2]-c[2])/222,h.P[7782][1]
lay=lambda x,xs,ys:np.interp(x,xs,ys)
bump=lambda d,w:np.exp(-(d/w)**2)
BOT=((0,9,20,34,50,66,82,100,135,180),(330,347,352,340,318,292,274,258,236,224)) # lower edge: height at each angle from the front
TOP=((0,3,9,17,23,28,31,33.5,37,40.5,44,48,52,55,59,64,70,77,86,97,135,180),(541,528,506,474,446,428,412,418,434,426,404,384,368,358,349,340,330,319,307,298,276,262)) # upper edge
STONES=((0,423,17.5,17.5),(0,503,6.5,9.5),(0,371,6,11),(97,391,8.5,11))
SCROLLS=((157,350,10,-1,.5),(103,362,8,1,1.4),(168,368,8,1,2.),(17,480,8,-1,.3),(88,372,7,1,2.4),(44,378,15,1,.4),(66,400,11,-1,2.),(30,474,10,1,1.),(120,372,13,1,.2),(141,350,11,-1,1.2),(76,366,10,-1,0),(205,280,13,1,0),(238,268,12,-1,1),(270,262,12,1,0),(302,255,12,-1,1),(335,250,12,1,0),(368,246,12,-1,1),(400,243,12,1,0),(432,242,12,-1,1),(462,241,11,1,0))
def relief(a,y):
    """raised work of the crown, 0..1. a: degrees from the front, y: height"""
    w=np.abs(a);x=np.radians(w)*150;b=lay(w,*BOT);t=lay(w,*TOP);r=np.full(len(x),.18);on=y>b+26
    def up(v):np.maximum(r,v,out=r)
    up(.85*bump(y-b-3,2.4));up(.75*bump(y-b-23,1.8));up(.85*bump(t-y-3,2.2)) # rims
    s=((x/11.5)%1-.5)*11.5;up(np.sqrt(np.clip(1-(s**2+(y-b-13)**2)/27,0,1))) # a row of beads
    q=np.hypot(x,y-423);th=np.arctan2(x,y-423)/(2*pi)*16;k=np.abs((th%1)-.5)*2;ln=np.where(np.floor(th)%2==0,52,46);up(np.where((q>25)&(q<ln)&(k<.86*(1-(q-25)/(ln-25)*.95)),.62+.30*(1-k),0));up(.95*bump(q-23.5,2.2));up(.6*bump(q-29,1.2));up(np.where((x<70)&on,.45*bump(q-56,1.6),0)) # the sun
    for X,Y,A,B in STONES:e=np.hypot((x-X)/A,(y-Y)/B);m=(A+B)/2;up(.95*bump((e-1.16)*m,1.7));up(np.where((e-1.42)*m<3,.7*bump((e-1.42)*m,1.4)*(.6+.4*np.cos(np.arctan2(y-Y,x-X)*14)),0))
    for X,Y,R,sg,ph in SCROLLS:
        d=np.hypot(x-X,y-Y);f=np.arctan2(y-Y,(x-X)*sg)+ph;v=((d/R*2.1-f/(2*pi))%1-.5)*R/2.1;up(np.where(d<R,.78*bump(v,1.25),0));up(.55*bump(d-R-1.5,1.2))
    up(np.where(on&(y<t-6),.30+.16*np.abs(np.cos((y+x*.8)*.30))*np.abs(np.cos((y-x*.8)*.30)),0))
    up(np.where((w<27)&on&(q>58),.35+.35*np.abs(np.cos((y-x*.9)*.22)),0));return np.clip(r,0,1)
WING=np.array([(-2,-50),(-20,-43),(-33,-27),(-39,-6),(-37,12),(-40,24),(-31,33),(-33,45),(-22,51),(-23,62),(-10,65),(-7,76),(8,77),(21,86),(41,92),(35,74),(33,58),(37,40),(37,20),(41,0),(38,-18),(29,-36),(14,-47)],float) # outline of the side pieces round their ruby (towards the back, up)
def inside(x,y,P):
    o=np.zeros(len(x),bool);j=len(P)-1
    for i in range(len(P)):
        a,b=P[i],P[j];k=(a[1]>y)!=(b[1]>y);o^=k&(x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1]+1e-9)+a[0]);j=i
    return o
def rimdist(x,y,P):
    """distance to the closed outline P"""
    d=np.full(len(x),1e9)
    for i in range(len(P)):a,b=P[i],P[(i+1)%len(P)];e=b-a;t=np.clip(((x-a[0])*e[0]+(y-a[1])*e[1])/(e@e),0,1);d=np.minimum(d,np.hypot(x-a[0]-t*e[0],y-a[1]-t*e[1]))
    return d
def round_line(P,n):
    """closed line through the points P, n points"""
    Q=np.r_[P[-3:],P,P[:3]];return line(Q)(np.linspace(3/(len(Q)-1),(len(P)+3)/(len(Q)-1),n+1))[:-1]
def plaque(b,outline,place,height,colour,fine,step=.8,light=1):
    """a flat piece of goldsmith's work with raised patterns. outline: closed line (x,y); place(x,y,z): point in space; height(x,y,d): raised by, d: distance from the edge"""
    if not fine:P=outline[::light];c=P.mean(0);X_,Y_=np.r_[P[:,0],c[0]],np.r_[P[:,1],c[1]];V=place(X_,Y_,np.r_[0*P[:,0]+1.,3.6]);k=np.arange(len(P));b.add(V,facing(V,np.c_[k,(k+1)%len(P),0*k+len(P)],('dir',*(place(X_,Y_,0*X_+9)-place(X_,Y_,0*X_)).mean(0))),(1,1,1));return
    lo,hi=outline.min(0),outline.max(0);nx,ny=(int((hi[k]-lo[k])/step)+3 for k in(0,1));X,Y=np.meshgrid(lo[0]-step+np.arange(nx)*step,lo[1]-step+np.arange(ny)*step);x,y=X.ravel(),Y.ravel();on=inside(x,y,outline);d=rimdist(x,y,outline)
    near=~on&(d<step*1.5) # points just outside slide onto the outline
    for i in np.nonzero(near)[0]:
        q=np.array([x[i],y[i]]);A=outline;E=np.roll(A,-1,0)-A;t=np.clip(((q-A)*E).sum(1)/((E*E).sum(1)+1e-9),0,1);C=A+t[:,None]*E;x[i],y[i]=C[np.argmin(((C-q)**2).sum(1))]
    d=np.where(on,d,0);z=height(x,y,d)*ss(0,1.6,d);p=place(x,y,z);f=gridf(nx-1,ny-1,False);f=f[(on|near)[f].all(1)&on[f].any(1)];b.add(p,facing(p,f,('dir',*(place(x[:9],y[:9],0*x[:9]+9)-place(x[:9],y[:9],0*x[:9])).mean(0))),colour(z))
def goldtone(z,top=5.):r=np.clip(z/top,0,1);return mix(mix(DK,GO,ss(.10,.50,r)),LI,ss(.55,1.,r)*.85)
class Crown:
    """finds the size of the head with its hair and gives points on the crown"""
    def __init__(s,h):
        s.h=h;s.z0,s.U,s.Y0=frame(h);names=[n for n in('H_Hair','H_Head','H_Comb','H_CombBack') if n in D.objects];s.T=[BVHTree.FromPolygons(co(D.objects[n]).tolist(),[tuple(p.vertices) for p in D.objects[n].data.polygons]) for n in names];A=np.arange(-180,181,4.);R=[];s.cy=s.Y0+.075
        for a in A:
            d=np.array([np.sin(np.radians(a)),-np.cos(np.radians(a)),0]);r=[.08]
            for up in(4,24):
                c=np.array([0,s.cy,s.z0+(lay(abs(a),*BOT)+up)*s.U])
                for t in s.T:
                    x=t.ray_cast(Vector(c+d*.4),Vector(-d),.4)[0]
                    if x:r.append(np.linalg.norm(np.array(x)-c))
            R.append(max(r))
        R=np.array(R);soft=lambda q:np.r_[(q[-2]+2*q[0]+q[1])/4,(q[:-2]+2*q[1:-1]+q[2:])/4,(q[-2]+2*q[-1]+q[1])/4]
        for _ in range(6):R=np.maximum(R,soft(R))
        for _ in range(3):R=soft(R)
        s.A,s.R=A,R+.0022
    def at(s,a,H,off=0.):
        """a: angle from the front in degrees, H: height"""
        w=np.abs(a);r=lay(a,s.A,s.R)-np.maximum(H-lay(w,*BOT)-26,0)*s.U*lay(w,(0,30,46,62,76,100),(.44,.34,.12,.0,.0,.0))+off;t=np.radians(a);return np.c_[np.sin(t)*r,s.cy-np.cos(t)*r,s.z0+H*s.U]
SIDE=[-180,-168,-156,-144,-132,-120,-109,-100,-94,-88,-83,-77,-70,-64,-59,-55,-52,-48,-44,-40.5,-37,-34,-31,-28.5,-26,-23,-20,-17,-14,-11,-8,-5.5,-3.5,-1.8] # corners of the light crown
def crown(h,part):
    """crown, stones and feather, each its own part. Call it after the hair"""
    K=Crown(h);U=K.U;axis=lambda c:np.c_[0*c[:,0],0*c[:,0]+K.cy,c[:,2]]
    def body(b,fine):
        A=np.linspace(-180,180,2001)[:-1] if fine else np.array(SIDE+[0.]+[-x for x in SIDE[:0:-1]]);nu=len(A);nv=200 if fine else 3;v=np.repeat(np.linspace(0,1,nv+1),nu);a=np.tile(A,nv+1);w=np.abs(a);B,T=lay(w,*BOT),lay(w,*TOP);H=B+(T-B)*v
        r=relief(a,H) if fine else np.full(len(a),.35);p=K.at(a,H,r*.0030);b.add(p,facing(p,gridf(nu,nv,True),axis),mix(mix(DK,GO,ss(.10,.55,r)),LI,ss(.6,1.,r)*.8))
        q=np.r_[K.at(A,B[:nu],-.0022),K.at(A,T[:nu],-.0010)];f=facing(q,gridf(nu,1,True),axis);b.add(q,f[:,::-1],GO*.6);i=np.arange(nu);j=(i+1)%nu
        for V,z in((np.r_[p[:nu],q[:nu]],-1),(np.r_[p[-nu:],q[nu:]],1)):b.add(V,facing(V,np.c_[i,j,nu+j,nu+i],('dir',0,0,z)),GO) # close the edges
        top=K.at(np.array([0.]),np.array([522.]),-.002)[0];z=np.array([(-26,5),(-14,15),(0,30),(4,34),(9,37),(13,35),(17,26),(20,20),(24,22),(28,29),(33,30),(37,25),(41,17),(45,15),(49,18),(53,24),(58,24),(66,18),(78,11),(90,4),(97,.5)],float);n=np.linspace(0,20,100) if fine else np.array([0,1,2,4,6,7,10,12,13,15,16,18,20]) # the spire
        Z,R=(np.interp(n,np.arange(21),z[:,k]) for k in(0,1));m=96 if fine else 10;an=2*pi*np.arange(m)/m;fl=np.ones((len(Z),m))
        if fine:fl=fl+.05*np.cos(an*16)[None]*(((Z>1)&(Z<16))|((Z>24)&(Z<40)))[:,None]
        V=np.stack([top[0]+np.cos(an)*R[:,None]*U*.86*fl,top[1]+np.sin(an)*R[:,None]*U*.80*fl,np.repeat((top[2]+Z*U)[:,None],m,1)],2).reshape(-1,3);g=ss(.94,1.05,fl.ravel());b.add(V,facing(V,gridf(m,len(Z)-1,True),lambda c:np.c_[0*c[:,0]+top[0],0*c[:,0]+top[1],c[:,2]]),mix(DK*1.6,LI*.92,.30+.70*g))
        for sg in(1,-1):
            o,ax_=wing(sg);W=round_line(WING,240)
            def hgt(x,y,d):
                e=np.hypot(x/15.,(y+2)/21.);m=18.;f=np.arctan2(y+22,x*1.15);z=1.6+2.6*np.abs(np.cos(f*7.5+.012*np.hypot(x,y)))**.7*ss(1.5,1.9,e);z=np.maximum(z,4.6*bump((e-1.12)*m,2.1));z=np.maximum(z,(3.6+.9*np.cos(np.arctan2(y+2,x)*26))*bump((e-1.42)*m,2.2));z=np.maximum(z,4.4*bump(d-2.4,1.7));return z+3.*np.clip(1-e*e/9,0,1)
            pl=lambda x,y,z:o+(np.c_[x,y,z]*U)@ax_
            if fine:plaque(b,W,pl,hgt,goldtone,True,.7)
            else:plaque(b,round_line(WING,240),pl,None,None,False,light=16)
            back=pl(W[:,0],W[:,1],0*W[:,0]-1.5) if fine else pl(W[::16,0],W[::16,1],0*W[::16,0]-1.5);k=np.arange(len(back));V=np.r_[back,back.mean(0)[None]];b.add(V,facing(V,np.c_[k,(k+1)%len(back),0*k+len(back)],('dir',*(-ax_[2]))),GO*.6)
    def wing(sg):
        """middle and axes (back, up, out) of a side piece"""
        a=62.*sg;p=K.at(np.array([a]),np.array([316.]),.0085)[0];s=unit(K.at(np.array([a+sg]),np.array([316.]))[0]-K.at(np.array([a]),np.array([316.]))[0]);n=np.array([np.sin(np.radians(a)),-np.cos(np.radians(a)),.10]);n=unit(n-s*(n@s));return p,np.array([s,unit([0,0,1.]-n*n[2]-s*s[2]),n])
    warm(part('Crown','Gold',body,ray=(.0065,.015),uv=1.9)[0])
    def stones(b,fine):
        for X,Y,A,B in STONES:
            for sg in((1,-1) if X else (1,)):
                a=np.array([np.degrees(X/150)*sg]);p=K.at(a,np.array([Y]),.0012)[0];s=unit(K.at(a+1,np.array([Y]),.0012)[0]-p);u=unit(K.at(a,np.array([Y+3.]),.0012)[0]-p);n=unit(np.cross(s,u));v,f=ball(*((40,24) if fine else (8,4)));V=p+(v[:,:1]*s*A+v[:,1:2]*n*min(A,B)*.55+v[:,2:]*u*B)*U*(1 if fine else .98);b.add(V,[facing(V,k,p) for k in f],mix(RB*.45,RB*1.5,ss(-.6,.9,v[:,2]+.4*v[:,0])))
        for sg in(1,-1):o,ax_=wing(sg);v,f=ball(*((40,24) if fine else (8,4)));V=o+((v*[14,19,7]+[0,-2,4.])*U)@ax_;b.add(V,[facing(V,k,o) for k in f],mix(RB*.45,RB*1.5,ss(-.6,.9,v[:,1]-.4*v[:,0])))
    part('Stones','Gem',stones,ray=(.003,.008),uv=1.2)
    def feather(b,fine):
        """one peacock feather behind the crown, leaning out on his right"""
        o=K.at(np.array([-21.]),np.array([415.]),-.006)[0];d=unit([-.60,.12,.80]);s=unit(np.cross([0,-1,.0],d));n=unit(np.cross(d,s));n=n if n[1]<0 else -n;L=214*U
        wide=lambda v:lay(v,(0,.12,.30,.50,.68,.82,.93,1),(.10,.17,.22,.255,.26,.22,.14,.04))*L;shaft=lambda v:o+d*(v*L)[:,None]+s*(.13*L*np.sin(v*1.7)-.02*L)[:,None]-n*(.020*v**2)[:,None]
        def tint(e,v,x):
            c=mix(hexc('#234f26'),hexc('#6c9a3f'),.5+.5*np.sin(v*70+x*9));c=mix(c,hexc('#a79a45'),.45*ss(.55,1,x))
            for R,cl in((.200,'#7f9440'),(.172,'#a8803c'),(.140,'#8a5526'),(.112,'#1d8a80'),(.086,'#1c9fa4'),(.064,'#1a2f96'),(.042,'#0d1444')):c=mix(c,hexc(cl),ss(R+.006,R-.006,e)[:,None][:,0])
            return c
        if fine:
            FEATHER.clear();rng=np.random.default_rng(4)
            for sg in(1,-1):
                for v0 in np.r_[np.linspace(.04,.40,60),np.linspace(.40,.985,210)]:
                    v0=v0+rng.uniform(-.004,.004);t=np.linspace(0,1,22);W=wide(np.array([v0]))[0]/L*(rng.uniform(.70,1.15) if rng.uniform()<.75 else rng.uniform(1.15,1.65));x=W*np.sin(t*1.35);v=v0+(.62+.25*v0)*W*t+.55*W*t**2+rng.normal(0,.034)*t**2;x=x+rng.normal(0,.020)*t**2;p=shaft(np.minimum(v,1.25))+s*(sg*x*L)[:,None]+n*(.006*(1-t*t)+rng.uniform(-.0008,.0008))[:,None];e=np.hypot(x,(v-.70)*.80+np.where(np.hypot(x,(v-.70)*.8)<.07,.018,0));c=tint(e,v,t);FEATHER.append((sg*x,v,.0085*(1-.6*t),c));tube(b,p,.00100*(1-.72*t),4,np.repeat(c[:,None],4,1),up=n,flat=.35)
            u,v=grid_uv(120,120,False);r_=v*.205;a=u*2*pi;x=np.cos(a)*r_;w=.70+np.sin(a)*r_/.80;p=shaft(w)+s*(x*L)[:,None]+n*(.0045);c=tint(np.hypot(x,(w-.70)*.80+np.where(r_<.07,.018,0)),w,np.abs(x)/.3);k=.86+.14*np.sin((w-np.abs(x)*.5)*420);b.add(p,facing(p,gridf(120,120,False),('dir',*n)),c*k[:,None]);X_=np.linspace(-.105,.105,60)
            for w_ in np.linspace(.57,.83,70):e_=np.hypot(X_,(w_-.70)*.8);k_=e_<.105;[FEATHER.append((X_[k_],0*X_[k_]+w_,.010,tint(np.hypot(X_,(w_-.70)*.80+np.where(e_<.07,.018,0)),0*X_+w_,np.abs(X_)/.3)[k_])) if k_.sum()>1 else 0]
            FEATHER.append((np.zeros(9),np.linspace(0,.80,9),.011,np.repeat(hexc('#cfc49c')[None],9,0)));tube(b,shaft(np.linspace(-.02,.80,40))+n*.0062,np.linspace(.0016,.0006,40),6,hexc('#cfc49c'))
        else:
            v=np.linspace(0,1.3,10);q=shaft(np.minimum(v,1.25))+d*(np.maximum(v-1.25,0)*L)[:,None];W=0*v+.45*L;p=np.r_[q-s*W[:,None],q+n*.004,q+s*W[:,None]];f=np.concatenate([gridf(9,1,False),gridf(9,1,False)+10]);f=facing(p,f,('dir',*n));b.add(p,f,np.ones((30,3)));b.add(p-n*.0006,f[:,::-1],np.ones((30,3)))
    part('Feather','Leaf',feather,ray=(.006,.014),uv=.12);return K
def warm(o):
    """old, softly polished gold: takes light like the drawing, without black mirrors"""
    m=D.materials.get('K_GoldWarm') or o.data.materials[0].copy();m.name='K_GoldWarm';o.data.materials[0]=m;t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');b.inputs['Metallic'].default_value=.55
    for l in list(b.inputs['Roughness'].links):t.links.remove(l)
    b.inputs['Roughness'].default_value=.36
def pearls(b,p,r,fine):
    for q in p:v,f=ball(*((20,14) if fine else (5,4)));b.add(q+v*r,f,PE)
def earrings(h,part):
    """gold stud, a drop with a pearl in a ring of small pearls, one pearl below"""
    z0,U,_=frame(h);B=base();ear=np.nonzero(B.on(['head'])&(earzone(h.n0)>.5))[0];P0={}
    for sg in(1,-1):i=ear[h.n0[ear,0]*sg>0];i=i[np.argsort(h.P[i,2])[:14]];n=unit([sg*.55,-1,0]);s=unit(np.cross([0,0,1],n));P0[sg]=(h.P[i].mean(0)+[sg*.0035,-.004,.0015],np.array([s,n,[0,0,1]]),n)
    S=1.04*U
    def gold(b,fine):
        for sg in(1,-1):
            c,m,n=P0[sg];v,f=ball(*((36,20) if fine else (7,4)));b.add(c+(v*[9.5,4.5,12]*S)@m,f,mix(GO,LI,ss(-.2,.8,v[:,2])));k=60 if fine else 10;a=2*pi*np.arange(k)/k
            for r,z,q in(((4.5,-17,1.6),(4.,-24,1.5)) if fine else ((4.2,-20,1.8),)):tube(b,c+(np.c_[np.cos(a)*r,0*a,np.sin(a)*r*(1 if fine else 1.6)+z]*S)@m,q*S,8 if fine else 3,GO,loop=True,up=n)
            R=1-.34*np.maximum(np.sin(a),0)**2;E=np.c_[np.cos(a)*12.5*R,0*a,np.sin(a)*19-49];tube(b,c+(E*S)@m,2.6*S,10 if fine else 4,LI*.85,loop=True,up=n);V=c+(np.r_[E,[[0,0,-49]]]*S)@m;i=np.arange(k);b.add(V,facing(V,np.c_[i,(i+1)%k,0*i+k],('dir',*n)),DK*1.5)
    warm(part('Earrings','Gold',gold,ray=(.003,.008),uv=1.1)[0])
    def pearl(b,fine):
        for sg in(1,-1):
            c,m,n=P0[sg];a=2*pi*(np.arange(13)+.5)/13+pi/2;pearls(b,c+(np.c_[np.cos(a)*18.5,0*a,np.sin(a)*25-50]*S)@m,4.4*S,fine)
            for z,rx,rz in((-50,6.2,10),(-86,7,8)):v,f=ball(*((28,18) if fine else (6,4)));b.add(c+((v*[rx,rx*.8,rz]+[0,2*(z==-50),z])*S)@m,f,PE)
    part('EarPearls','Shell',pearl,ray=(.003,.008),uv=1.1)
def tilak(h,mark=None,white='#efe6d2',red='#b8371f',drop='#e6d3a4'):
    """a layer of paint just above the skin: its edge stays sharp and it does not stretch in the picture. mark: points (X,H) of half of the U, top to bottom. Add 'H_Tilak' to the sources of L_Face"""
    z0,U,_=frame(h);o=D.objects['H_Head'];T=BVHTree.FromPolygons(co(o).tolist(),[tuple(q.vertices) for q in o.data.polygons]);b=Bunch()
    def put_(X,H,f,c):V=np.array([np.array(T.ray_cast(Vector((x*U,-1,z0+y*U)),Vector((0,1,0)),2.)[0])+[0,-.00022,0] for x,y in zip(X,H)]);b.add(V,facing(V,f,('dir',0,-1,0)),c)
    w=np.array(mark or [(24,329),(22.4,318),(21.,303),(19.9,286),(18.8,272),(16.6,262),(12.,254.2),(6,250.4),(0,249.2)],float);w=np.r_[w,(w*[-1,1])[-2::-1]];w=resample(np.c_[w[:,0],0*w[:,0],w[:,1]],240)[:,[0,2]];d=unit(np.gradient(w,axis=0));s=np.linspace(0,1,240);hw=2.3*ss(-.02,.10,np.minimum(s,1-s))**.8+.25;V=(w[None]+np.c_[-d[:,1],d[:,0]][None]*hw[None,:,None]*np.linspace(-1,1,7)[:,None,None]).reshape(-1,2);put_(V[:,0],V[:,1],gridf(239,6,False),hexc(white))
    def leaf(y0,y1,W,c):t=np.linspace(0,1,90);q=np.linspace(-1,1,9);put_((lay(t,*W)[None]*q[:,None]).ravel(),np.tile(y0+(y1-y0)*t,9),gridf(89,8,False),c)
    leaf(323,260,((0,.15,.4,.65,.80,.90,.97,1),(.1,1.,2.6,4.6,6.,5.8,3.4,.2)),hexc(red));leaf(243.5,227.5,((0,.06,.2,.4,.62,.85,1),(.2,3.,5.4,5.6,3.4,1.2,.1)),hexc(drop));r=b.out('H_Tilak','Paint',h.k);r['no_shadow']=1;return stick(h,r)
def stick(h,o):
    """remember which skin point each point of a paint layer or brow hair sits on, so it can follow the face shapes: o['skin']"""
    from mathutils.kdtree import KDTree
    p=co(D.objects['H_Head']);k=KDTree(len(p));[k.insert(q,i) for i,q in enumerate(p)];k.balance();a=o.data.attributes.new('skin','INT','POINT');a.data.foreach_set('value',[k.find(q)[1] for q in co(o)]);return o
def brows(h,line_,width,colour='#100b0a',n=230,seed=2):
    """single brow hairs over the painted brow. line_: middle of the brow [(X,H)..] from the nose outward, width: half height there. Add 'H_Brows' to the sources of L_Face"""
    z0,U,_=frame(h);o=D.objects['H_Head'];T=BVHTree.FromPolygons(co(o).tolist(),[tuple(q.vertices) for q in o.data.polygons]);b=Bunch();rng=np.random.default_rng(seed);L=np.array(line_,float);kx=np.linspace(0,1,len(L));W=np.linspace(0,1,len(width));at=lambda t:np.array([np.interp(t,kx,L[:,0]),np.interp(t,kx,L[:,1])])
    for sg in(1,-1):
        for i in range(n):
            t=rng.uniform(0,1)**.92;y=rng.uniform(-1,1);w=np.interp(t,W,width);c=at(t);d=unit(at(min(t+.05,1))-at(max(t-.05,0)));up=np.array([-d[1],d[0]]);c=c+up*y*w*.92;lean=np.radians(lay(t,(0,.12,.35,.7,1),(72,50,24,4,-4)))*(1 if y<.25 else .35)-np.radians(22)*max(y,0)*(t>.2);h0=d*np.cos(lean)+up*np.sin(lean);l=lay(t,(0,.2,.7,1),(10,14,14,9))*rng.uniform(.7,1.15);s=np.linspace(0,1,7);q=c+h0*(s*l)[:,None]+d*(s**2*l*.22)[:,None]-up*(s**2*l*.10)[:,None];P=[]
            for X,H in q:x=T.ray_cast(Vector((sg*X*U,-1,z0+H*U)),Vector((0,1,0)),2.)[0];P.append(np.array(x)+[0,-.00018,0])
            tube(b,np.array(P),np.array([.00020,.00024,.00023,.00020,.00016,.00010,.00004])*rng.uniform(.8,1.25),4,hexc(colour)*rng.uniform(.7,1.8))
    r=b.out('H_Brows','Paint',h.k);r['no_shadow']=1;return stick(h,r)
