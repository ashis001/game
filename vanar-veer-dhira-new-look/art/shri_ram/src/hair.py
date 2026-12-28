# hair.py: hair of the princes: brushed back from a natural hair line into a small knot with two strings of pearls, loose waves down to the shoulders
import numpy as np,json
from parts import *
from human import mix,unit,surface_normals,hairline,strandlines,flatface,base,raw,subdiv,piece
from dress import Bunch,Skin,surf,basis,tube,spaced,line
from crown import frame,pearls
from mathutils import Vector
pi=np.pi;COLOURS=('#0a0706','#33251d','#765f4e') # valleys, strands, shine
def tone(g,k=None):
    a,b,c=(hexc(x) for x in(k or COLOURS));return mix(mix(a,b,np.clip(g*1.15,0,1)),c,.60*ss(.70,1.12,g))
def lock(b,pts,width,fine,seed,wave,waves=9.,flat=.5,sides=6,n=15,up=(0,-1,0)):
    """a soft tapering lock with many fine strands and gentle waves; its end is a point"""
    n=130 if fine else n;k=64 if fine else sides;t=np.linspace(0,1,n);p=line(pts)(t);w=wave*np.sin(t*waves+seed*1.9)*ss(.05,.35,t);p=p+np.c_[w,.6*wave*np.sin(t*waves*.8+seed)*ss(.05,.4,t),0*t];R=width*(.55+.45*ss(0,.18,t))*(1+.10*np.sin(t*waves*1.3+seed*2))*np.clip(1-t**2.4,0,1)**.7+.0004;a=2*pi*np.arange(k)/k
    if not fine:tube(b,p,R*.97,k,(1,1,1),up=up,flat=flat);return
    q=a+t[:,None]*1.2;g=.5+.5*np.sin(q*5+seed+.8*np.sin(t[:,None]*6));f=.5+.5*np.sin(q*13+t[:,None]*4+seed);s=.5+.5*np.sin(q*31+3*np.sin(q*3)+t[:,None]*9);tube(b,p,R[:,None]*(.86+.10*g+.045*f+.02*s),k,np.dstack([*np.moveaxis(tone(.42*g+.33*f+.35*s),2,0),a+0*g]),up=up,flat=flat)
def strands(b,G,r,rng,n=46,sides=5,shade=0.,flat=.8):
    """one thin tapering strand along the points G (n x 3); r: thickness in the middle"""
    t=np.linspace(0,1,len(G));R=r*(.35+.65*ss(0,.12,t))*np.clip(1-t**3,0,1)**.8+.00012;g=np.clip(rng.uniform(.30,1.0)+shade+.22*np.sin(t*rng.uniform(5,11)+rng.uniform(0,6)),0,1.05);tube(b,G,R,sides,np.repeat(np.c_[tone(g),0*t+rng.uniform(0,6)][:,None],sides,1),flat=flat)
def bundle(b,pts,width,fine,rng,wave,length,phase,n=11,r=.00125,k=60):
    """a wavy lock: many strands that share one wave and spread at the end. pts: guide; length: of one wave in metres"""
    g=line(pts)(np.linspace(0,1,k));d=unit(np.gradient(g,axis=0));L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(g,axis=0),axis=1))];t=L/L[-1];s=unit(np.cross(d,[0,1,.0]));u=np.cross(s,d)
    A=wave*ss(.08,.55,t);q=L/length*2*pi+phase
    if not fine:
        j=np.linspace(0,1,10);W=np.c_[tuple(np.interp(j,t,(g+s*(A*np.sin(q))[:,None]+u*(.7*A*np.cos(q))[:,None])[:,c]) for c in range(3))];tube(b,W,width*(.60+.40*ss(0,.3,j))*np.clip(1-j**3,0,1)**.8*.72+.0004,3,(1,1,1),up=(0,-1,.2),flat=.45);return
    for i in range(n):
        a=rng.uniform(0,2*pi);rr=np.sqrt(rng.uniform(0,1))*width;sp=(.50+.55*ss(0,.35,t))*(1-.72*ss(.50,1,t));dp=rng.normal(0,.13);am=rng.uniform(.9,1.12);e=int(k*rng.uniform(.80,1));o=s*(np.cos(a)*rr*sp)[:,None]+u*(np.sin(a)*rr*.55*sp)[:,None];G=g+o+s*(am*A*np.sin(q+dp))[:,None]+u*(.7*am*A*np.cos(q+dp))[:,None]+s*(rng.normal(0,.0022)*ss(.7,1,t))[:,None];strands(b,G[:max(e,8)],r*rng.uniform(.7,1.5),rng,shade=.10*np.sin(a))
def wear(h,part=None):
    """part(name,kind,make,..) from build.py; without it only the detailed parts are made. Returns (detailed parts, locks for the bones)"""
    K=Skin(h);B=base();S=h.k*1.05;out=[];light=part is not None
    if part is None:
        def part(name,kind,make,**k):b=Bunch();make(b,True);o=b.out('H_'+name,kind,h.k);out.append(o);return o,None
    at=lambda x,y,z:(lambda i:(h.P[i],h.nP[i]))(np.argmin(((h.n0-[x,y,z])**2).sum(1)));z0,U,Y0=frame(h);V=lambda X,H,Dp:np.array([X*U,Y0+Dp*U,z0+H*U]);pi=np.pi
    # ---- the hair on the head: thin at the hair line, full towards the crown, strands follow the comb
    thick=lambda e:S*(.0190*ss(.003,.050,e)+.0016*ss(.0,.010,e)-.0022*(1-ss(-.001,.0045,e)))
    def edge(p,q): # near the ears the hair lies as flat as at the hair line
        x=np.stack([-.070-q[:,1],q[:,1]+.021,q[:,2]-.743,.672-q[:,2]]);d=np.where(x.max(0)>0,np.sqrt((np.maximum(x,0)**2).sum(0)),np.maximum(x.max(0),-.004));k=ss(.050,.066,np.abs(q[:,0]));e=hairline(flatface(h,p,q) if h.look.get('fitted') else q);return e*(1-k)+np.minimum(e,d*.75)*k
    hd=B.isl=='head';e0=edge(h.P,h.n0);f=B.B[hd&(e0[B.B].max(1)>-.002)];(p,q),f=subdiv([h.V,B.V],f,3);n=surface_normals(p,f);e=edge(p,q);t=strandlines(q);d=q-[0,.03,.85];an=np.arctan2(d[:,0],-d[:,1]);r=np.linalg.norm(d,axis=1);w_=an+.05*np.sin(r*55+an*3);big=.5+.5*np.sin(w_*21+1.6*np.sin(w_*5)+r*8);mid=.5+.5*np.sin(w_*57+2*np.sin(w_*7));g=.40*big+.30*mid+.42*(.5+.5*t)
    p=p+n*(thick(e)+S*ss(.002,.02,e)*(.0032*big**1.5+.0012*mid+.0006*t))[:,None];c=np.c_[tone(g*1.05),w_*9];o,u=raw('H_Hair',p,f[e[f].max(1)>.0005]);paint(o,lambda *_:c[u],'Hair',h.k);out.append(o)
    if light:
        class T:P=h.P+h.nP*(thick(e0)+S*.0016*ss(.002,.02,e0))[:,None]
        v,f=piece(T,B.B[hd&(e0[B.B].max(1)>.0)],1150);b=Bunch();b.add(v,[np.array(x) for x in([y for y in f if len(y)==4],[y for y in f if len(y)==3]) if x],(1,1,1));L=b.out('L_Hair');tag(L,['H_Hair','H_Head'],(.007,.020),1.15);h.follow(L);log('light Hair',tris(L))
    # ---- strands over the cap: they start thin and uneven at the hair line, part in the middle and sweep back to the knot
    from mathutils.bvhtree import BVHTree as BV
    HT=BV.FromPolygons(co(o).tolist(),[tuple(x.vertices) for x in o.data.polygons]);SK=K.t;ax=np.array([0,Y0+.095,z0+250*U]);kt,_=at(0,.004,.845)
    def over(p,gap):
        d=unit(p-ax);v=[]
        for q in d:
            x=[T_.ray_cast(Vector(ax+q*.3),Vector(-q),.3)[0] for T_ in(HT,SK)];v.append(max([np.linalg.norm(np.array(y)-ax) for y in x if y] or [.1]))
        return ax+d*(np.array(v)+gap)[:,None]
    def sideskin(sg,H,Dp): # the skin seen from the side
        y=SK.ray_cast(Vector((sg*.4,Y0+Dp*U,z0+H*U)),Vector((-sg,0,0)),.4)[0];return np.array(y) if y else V(sg*110,H,Dp)
    def comb(b,fine):
        if not fine:b.add(np.array([kt,kt+[.001,0,0],kt+[0,0,.001]]),np.array([[0,1,2]]),(1,1,1));return
        rng=np.random.default_rng(7);HL=[(0,356),(14,360),(34,364),(56,362),(76,352),(92,338),(104,318),(113,294),(119,270),(123,248),(126,226)];hx,hz=zip(*HL)
        for i in range(640):
            w=rng.uniform(0,1)**.85 if i%5<4 else rng.uniform(0,.16);sg=1 if i%2 else -1;m=w*10;X=np.interp(m,range(11),hx);H=np.interp(m,range(11),hz)-rng.uniform(-7,3.5);y=SK.ray_cast(Vector((sg*X*U,-1,z0+H*U)),Vector((0,1,0)),2.)[0]
            if y is None:continue
            p0=np.array(y)
            if i%5>1:p0=over((p0+(kt-p0)*rng.uniform(.02,.45))[None],0)[0] # many begin further up
            end=kt+np.array([sg*(.004+.030*w),-.026+.050*w,-.006-.030*w])
            if w>.62:end=np.array([sg*(150-20*rng.uniform())*U,Y0+(205+30*rng.uniform())*U,z0+(262-22*(w-.62)*2.6+rng.uniform(-8,8))*U]) # the lowest go back over the ears
            if True: # in front of the ears the hair runs down to a soft point
                f=rng.uniform(0,1);g_=rng.uniform(-1,1);a_,b_=np.array([40+100*f,274+4*g_]),np.array([101+27*f+4*g_,172+34*f*f+16*abs(g_)]);q=np.linspace(0,1-.45*rng.uniform()**2,26)[:,None];P=a_*(1-q)+b_*q+np.array([1.,-7.])*np.sin(pi*q)*(1-f);strands(b,K.lift(np.array([sideskin(sg,H_,D_) for D_,H_ in P]),.0010+.0016*rng.uniform()),.00095*rng.uniform(.6,1.3),rng);strands(b,K.lift(np.array([sideskin(sg,H_-7,D_+3) for D_,H_ in P[:20]]),.0007),.0009,rng,shade=-.2)
            t=np.linspace(0,1,34);side=np.array([sg*.012*np.sin(pi*1)*0,0,0]);p=p0*(1-t)[:,None]+end*t[:,None]+np.array([sg*.020*(1-w),-.004,.012*(1-w)])*np.sin(pi*t)[:,None]+side;p=p+np.c_[sg*.0022*np.sin(t*9+i),0*t,.0022*np.sin(t*8+i*.7)]*ss(0,.3,t)[:,None];g=over(p,.0004+.0022*ss(0,.25,t)*rng.uniform(.3,1.3));strands(b,g,.00115*rng.uniform(.6,1.5),rng,sides=5)
    def comb_back(b,fine):
        rng=np.random.default_rng(9) # from the band round the sides and the back up to the knot
        for i in range(620):
            a=np.radians(rng.uniform(84,180))*(1 if i%2 else -1);r_=rng.uniform(0,.55) if i%3 else 0;d=unit(np.array([np.sin(a),-np.cos(a),0])*1.);H=rng.uniform(210,262)-40*(abs(a)>1.9);o=np.array([0,Y0+.095,z0+H*U]);x=[T_.ray_cast(Vector(o+d*.3),Vector(-d),.3)[0] for T_ in(HT,SK)];x=[np.array(y) for y in x if y]
            if not x:continue
            p0=max(x,key=lambda y:np.linalg.norm(y-o));end=kt+np.array([np.sin(a)*.030,.012-np.cos(a)*.030,-.008]);t=np.linspace(r_,1,34);p=p0*(1-t)[:,None]+end*t[:,None]+d*.03*np.sin(pi*t)[:,None]+np.c_[.003*np.sin(t*7+i),.003*np.sin(t*6+i*.7),0*t];g=over(p,.0003+.0018*ss(r_,r_+.25,t)*rng.uniform(.3,1.3));strands(b,g,.00120*rng.uniform(.6,1.5),rng,sides=5,shade=-.12)
    for nm,make_ in(('H_Comb',comb),('H_CombBack',comb_back)):b_=Bunch();make_(b_,True);b_.out(nm,'Hair',h.k)
    if light:L['src']=json.dumps(['H_Hair','H_Comb','H_CombBack','H_Head']);L['ray']=[.009,.024]
    # ---- the knot, a little behind the middle of the head
    k0,kn=at(0,.004,.845);bs=basis(unit([0,.62,1.]),(0,-1,0));kk=S*1.12;k0=k0+kn*.006
    def bun(b,fine):
        def fn(u,v):
            a=2*pi*u;q=a+v*3.6;R,z=(np.interp(v,(0,.10,.22,.42,.62,.80,.93,1),y) for y in((.026,.030,.0355,.0385,.0345,.0245,.012,.001),(-.010,.000,.010,.025,.041,.052,.0575,.059)));lobe=np.abs(np.sin(q*1.5+.4));g=.5+.5*np.sin(q*15+2*np.sin(q*3));m=.5+.5*np.sin(q*47+3*np.sin(q*5));R=R*(1-.16*(1-lobe**.5)*ss(0,.2,v)*ss(1,.75,v))*(1+.05*np.sin(a*2+v*4))
            if fine:R=R+.0011*g+.0005*m
            return k0+np.c_[np.cos(a)*R,np.sin(a)*R,z]*kk@bs.T,np.c_[tone(.36*lobe**.5+.36*g+.36*m),q]
        surf(b,fn,*((420,220) if fine else (18,11)),closed=True,out=k0+bs@[0,0,.028*kk])
    part('Bun','Hair',bun,ray=(.007,.018),uv=1.,gain=1.1)
    def strings(b,fine):
        a=np.linspace(0,2*pi,80,endpoint=False)
        for R,z in((.0355,.004),(.0385,.0125)):
            q=spaced(k0+np.c_[np.cos(a)*R,np.sin(a)*R,0*a+z]*kk@bs.T,.0092)
            if fine:pearls(b,q,.0045,True)
            else:tube(b,q[::2],.0043,4,(1,1,1),loop=True)
    part('HairPearls','Shell',strings,ray=(.004,.010),uv=.9)
    # ---- a few loose hairs at the temples
    def temple(b,fine):
        rng=np.random.default_rng(3)
        for sg in(1,-1):
            for j,(w,ps) in enumerate(((.0009,((98,346),(110,322),(117,298),(114,274),(119,256))),(.0007,((104,336),(116,312),(121,286),(117,262))),(.0010,((114,302),(124,276),(128,248),(125,220),(129,196))),(.0012,((120,280),(127,250),(129,222),(131,196),(127,172),(130,154))),(.0008,((118,288),(126,262),(126,232),(130,206))),(.0010,((122,268),(130,240),(130,212),(134,186),(131,166))))):
                q=[]
                for x,H in ps:
                    y=None;m=min(x,121)
                    while y is None:y=K.t.ray_cast(Vector((sg*m*U,-1,z0+H*U)),Vector((0,1,0)),2.)[0];m-=2 # the skin may be narrower here
                    m+=2;q.append(np.array(y)+[sg*(x-m)*U*.5,(x-m)*U*2.6,0])
                P=K.lift(line(np.array(q))(np.linspace(0,1,30)),.0007)
                if fine:
                    for _ in range(3):strands(b,P+rng.normal(0,.0009,3)*np.linspace(.2,1.6,30)[:,None],w*rng.uniform(.6,1.1),rng)
                elif j in(0,3):tube(b,P[::4],np.linspace(.0009,.0003,len(P[::4])),3,(1,1,1))
    part('Temple','Hair',temple,ray=(.004,.011),uv=.9,gain=1.1)
    # ---- falling waves in layers: guides from beside the throat (0) round the shoulder (1) to the middle of the back (3)
    HH=(258,212,160,105,50,0,-45,-90);GD=np.array([
     [(138,186),(146,204),(150,212),(148,206),(143,190),(141,168),(147,142),(154,116)],
     [(144,196),(164,214),(182,218),(196,214),(210,206),(226,196),(246,186),(262,176)],
     [(134,226),(150,246),(162,258),(170,262),(178,262),(186,262),(196,264),(206,268)],
     [(0,300),(0,312),(0,318),(0,318),(0,318),(0,322),(0,330),(0,342)]],float)
    LK=[];rng=np.random.default_rng(11);N=17
    for lay_,(sc,nn) in enumerate(((1.,N),(.90,N-4))):
        for sg in(1,-1):
            for i in range(nn):
                u=3*(i+.5*lay_+rng.uniform(-.2,.2)+.3)/nn;u=np.clip(u,0,2.95);k=int(u);f=u-k;g=GD[k]*(1-f)+GD[min(k+1,3)]*f;m=len(HH);end=rng.uniform(-26,30);P=[]
                for (X,Dp),H in zip(g[:m],HH[:m]):P.append(V(sg*X*(sc if H<200 else 1),H+end*(1-(H+90)/348)+ (6 if sg<0 else 0),Dp-(1-sc)*(60 if u<1.7 else 180)*(H<200)))
                P=np.array(P);P[1:]=K.lift(P[1:],.0075);P[0]=P[0]+(np.array([0,ax[1],P[0][2]])-P[0])*.10;LK.append((P,(.0088 if u<1.7 else .0110)*rng.uniform(.85,1.15),(10 if sg>0 else 60)+i+30*lay_,rng.uniform(0,2*pi)*.35+u*1.7+(0 if sg>0 else 1.1),u))
    def locks(b,fine):
        rng=np.random.default_rng(5)
        for P,w,sd,ph,u in LK:bundle(b,P,w,fine,rng,.0088*rng.uniform(.75,1.3),.086*rng.uniform(.85,1.18),ph,n=30,r=.00098)
        if fine: # single hairs that stand off
            for P,w,sd,ph,u in LK[::2]:bundle(b,P+np.array([np.sign(P[2][0])*.006,0,0]),w*1.5,True,rng,.0100,.085,ph+.8,n=3,r=.0005)
    part('Locks','Hair',locks,ray=(.007,.018),uv=.8,gain=1.1);next(n for n in D.materials['K_Hair'].node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=.50;return out,[(P,w,i,p) for P,w,i,p,_ in LK]
