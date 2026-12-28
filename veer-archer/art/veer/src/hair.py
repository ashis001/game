# hair.py: Veer's hair. A cap with strands, about a hundred short thick locks swept back and to the sides, a small knot, a gerua head band with two loose ends
import numpy as np
from parts import *
from human import mix,unit,hairline,base,earzone
from dress import *
pi=np.pi
def wear(h,part,K,M):
    B=base();HR=Hair(h,knot=(0,.030,.842),thick=.012,cols=('#070505','#1b1412','#4a372d'));HR.cap(True);L=HR.cap(False);tag(L,['H_Hair','H_Head'],(.007,.020),1.15);h.follow(L);k=h.k*h.head
    e=hairline(h.n0)*(1-0*h.n0[:,0]);hd=np.nonzero(B.on(['head'])&(e>.004)&(earzone(h.n0)<.05))[0];rng=np.random.default_rng(8);T=h.P[hd];N=h.nP[hd];Q=h.n0[hd];pick=[];far=np.full(len(hd),9.)
    j=int(np.argmin(Q[:,1]+abs(Q[:,0])))
    for _ in range(210):pick.append(j);far=np.minimum(far,np.linalg.norm(T-T[j],axis=1));j=int(np.argmax(far*(1+.25*rng.uniform(size=len(far)))))
    kt,kn=HR.place(0,.030,.842);LK=[]
    for i in pick:
        p,n,q=T[i],N[i],Q[i];sg=np.sign(q[0]) if abs(q[0])>.006 else rng.choice([-1,1]);front=ss(-.03,-.075,q[1]);low=ss(.80,.74,q[2])
        d=np.array([sg*(.35+.35*front),1.0-.35*low,.25*front-1.1*low-.10]);d=unit(d+rng.normal(0,.27,3));d=unit(d-n*(d@n));ln=k*(.058+.024*rng.uniform()-.020*low);lift=k*(.008+.009*rng.uniform()+.010*front)
        t=np.linspace(0,1,6)[:,None];c=p+d*ln*t+n*(lift*np.sin(t*2.3)+.001*k)-np.array([0,0,1])*(.012*k*t**2);c[1:]=K.lift(c[1:],.004*k);LK.append((c,k*(.0066+.0030*rng.uniform()-.0015*low)))
    def locks(b,fine):
        for i,(c,w) in enumerate(LK):HR.lock(b,c,w,fine,i,flat=.42,n=None if fine else 5,sides=None if fine else 4,up=unit(c[0]-[0,.0,c[0][2]-.02]))
    part('Locks','Hair',locks,ray=(.008,.02),uv=.9,gain=1.15)
    bs=basis(unit(kn*[1,1,1.2]+[0,.35,0]),(0,-1,0));o=kt+kn*.008*k
    def bun(b,fine):
        def fn(u,v):
            a=2*pi*u;q=a+v*4;R=np.interp(v,(0,.12,.28,.5,.72,.88,1),(.020,.019,.028,.033,.027,.016,.001));z=np.interp(v,(0,.12,.28,.5,.72,.88,1),(-.006,.006,.016,.030,.045,.053,.056));g=np.abs(np.sin(q*2.5));m=.5+.5*np.sin(q*21+2*np.sin(q*4))
            if fine:R=R*(.88+.14*g+.04*m)
            c=np.c_[mix(mix(HR.c[0],HR.c[1],.6*g+.4*m),HR.c[2],.4*ss(.8,1.1,g*.7+.4*m)),q*.3];return o+np.c_[np.cos(a)*R,np.sin(a)*R,z]*k@bs.T,c
        surf(b,fn,*((260,140) if fine else (12,8)),closed=True,out=o+bs@[0,0,.028*k]);a=np.linspace(0,2*pi,60 if fine else 12,endpoint=False)
        for z in(.004,.010):tube(b,o+np.c_[np.cos(a)*.0225,np.sin(a)*.0225,0*a+z]*k@bs.T,.0048*k,10 if fine else 4,M['light'] if fine else (1,1,1),loop=True)
    part('Bun','Hair',bun,ray=(.007,.018),uv=1.,gain=1.1)
    # ---- the band runs just below the hair line in front, over the ears, to a knot at the back
    c0=(h.P[np.argmin(((h.n0-[0,-.09,.776])**2).sum(1))]+h.P[np.argmin(((h.n0-[0,.085,.742])**2).sum(1))])/2;fz=HR.place(0,-.09,.776)[0][2]+.036;bz=HR.place(0,.085,.742)[0][2]
    A=np.linspace(0,2*pi,97)[:-1]
    def ray(a,z):
        r=K.ray((0,c0[1],z),(np.sin(a),-np.cos(a),0),.4);return .1 if np.isnan(r) else r
    mid=np.array([(fz+bz)/2+(fz-bz)/2*np.cos(a) for a in A]);R=np.array([[ray(a,z+dz) for a,z in zip(A,mid)] for dz in(-.012,0,.012)]);R=blur(np.max([np.roll(R,q,1) for q in(-2,-1,0,1,2)],0),2,1,True);R[:]=np.maximum(R,R.max(0)-.004)
    def band(b,fine):
        def fn(u,v):
            a=2*pi*u;q=2*v-1;z=np.interp(u%1,np.r_[A/(2*pi),1],np.r_[mid,mid[0]]);r=np.stack([np.interp(u%1,np.r_[A/(2*pi),1],np.r_[x,x[0]]) for x in R]);r=np.where(q<0,r[1]*(1+q)-r[0]*q,r[1]*(1-q)+r[2]*q);back=ss(-.1,-.7,np.cos(a));pr=np.sqrt(np.clip(1-np.abs(q)**4,0,1));fd=np.sin(q*7+1.3*np.sin(a*3)+a)
            r=r+(.0030+.0050*pr+.007*back+(.0010*fd*pr if fine else 0))*k;c=mix(M['deep'],M['main'],ss(-1,.1,fd));c=mix(c,M['light'],.7*ss(.3,1,fd));c=np.where((np.abs(np.abs(q)-.80)<.07)[:,None],M['gold'],c);return np.c_[np.sin(a)*r,c0[1]-np.cos(a)*r,z+q*.0135*k],c
        surf(b,fn,*((420,60) if fine else (30,3)),closed=True,out=(0,c0[1],(fz+bz)/2))
    part('Band','Cloth',band,ray=(.005,.014),uv=1.2,gain=1.2)
    kb=np.array([.0,c0[1]+R[1][48]+.012*k,bz]);G=[]
    for sg,l in((1,.20),(-1,.16)):G.append([kb+[sg*.004,0,0],kb+[sg*.022,.020,-.03*1],kb+[sg*.032,.030,-l*.5],kb+[sg*.040,.030,-l]])
    def ends(b,fine):
        for i,g in enumerate(G):surf(b,ribbon_on(line(g),lambda t:np.tile(unit([1.,.1,.15]),(len(t),1)),lambda t:.010+.022*ss(0,.5,t),lambda t:np.tile([0,1.,0],(len(t),1)),M,fine,pleats=2,amp=.0025,band=.005,seed=i*3,end=(None,.02)),*((40,140) if fine else (2,7)),out=('dir',0,1,0))
        v,f=ball(*((40,24) if fine else (8,5)));b.add(kb+v*np.array([.014,.010,.012])*k,f,M['main'])
    part('BandEnds','Cloth',ends,ray=(.006,.014),uv=1.1,gain=1.2)
    return G
