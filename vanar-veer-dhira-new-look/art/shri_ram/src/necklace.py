# necklace.py: gold and pearls for the neck and chest, laid on the skin (or on the clothes): string of pearls, broad collar with pendant, two long chains.
# Measures are the units of the face sheet: X from the middle, H above the chin (minus = below), D behind the corner of the eye. wear(h,part) makes the parts Pearls, Necklace, Pendantstones and Chains.
import numpy as np
from parts import *
from human import mix,unit,surface_normals
from dress import Skin,tube,ball,gridf,facing,spaced,line
from crown import frame,pearls,warm,plaque,round_line,goldtone,bump,lay,GO,LI,DK,RB,PE
from mathutils import Vector
pi=np.pi
STRING=[(0,-128,92),(38,-120,96),(70,-97,104),(94,-64,122),(112,-28,150),(116,2,190),(98,18,236),(56,24,264),(0,26,276)]
COLLAR=([(0,-138,92),(42,-131,97),(78,-108,106),(106,-74,124),(128,-38,152),(132,-8,192),(108,12,240),(60,20,270),(0,22,282)],[(0,-186,92),(52,-178,97),(100,-150,106),(136,-108,124),(158,-66,156),(158,-26,200),(130,-6,250),(74,4,280),(0,6,292)])
CHAIN=([(0,-470,60),(52,-440,62),(98,-370,66),(128,-280,78),(148,-190,98),(158,-120,120),(162,-62,156),(154,-22,204),(118,2,250),(62,12,280),(0,14,290)],[(0,-500,60),(64,-466,62),(120,-386,66),(154,-288,78),(176,-192,98),(186,-120,120),(188,-70,156),(176,-34,206),(134,-10,256),(70,0,286),(0,2,296)])
class Drape:
    def __init__(s,h,K=None):s.h=h;s.K=K or Skin(h);s.z0,s.U,s.Y0=frame(h)
    def points(s,P):P=np.asarray(P,float);return np.c_[P[:,0]*s.U,s.Y0+P[:,2]*s.U,s.z0+P[:,1]*s.U]
    def on(s,p,gap):return np.array([(lambda c,n:np.array(c+n*gap))(*s.K.t.find_nearest(Vector(q))[:2]) for q in p])
    def ring(s,path,gap,n=241):
        """closed line round the neck from a half path (middle of the front to the middle of the back)"""
        H=np.array(path,float);F=np.r_[(H*[-1,1,1])[:0:-1],H];p=s.on(s.points(line(F)(np.linspace(0,1,n))),gap)
        for _ in range(8):q=p.copy();q[1:-1]=(p[:-2]+2*p[1:-1]+p[2:])/4;m=(p[-2]+2*p[0]+p[1])/4;q[0]=q[-1]=m;p=q
        return s.K.lift(p,gap)
    def band(s,inner,outer,gap,n=241,rows=15):
        """grid of points and outward directions between two such lines"""
        I,O=(np.array(q,float) for q in(inner,outer));G=np.array([s.ring(I*(1-k)+O*k,gap,n) for k in np.linspace(0,1,rows)])
        for _ in range(3):G[1:-1]=(G[:-2]+2*G[1:-1]+G[2:])/4
        G=s.K.lift(G.reshape(-1,3),gap).reshape(G.shape);N=unit(np.cross(np.gradient(G,axis=1),np.gradient(G,axis=0)).reshape(-1,3));c=G.reshape(-1,3)
        for i in range(0,len(c),7):pass
        near=np.array([(lambda r:np.array(r[1]))(s.K.t.find_nearest(Vector(q))) for q in c[::9]]);N=N if (N[::9]*near).sum()>0 else -N;L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(G[rows//2],axis=0),axis=1))]/s.U;return G,N.reshape(G.shape),L-L[n//2]
def sheet(b,g,height,fine,U,edge=None,nu=2600,nv=80,light=64):
    """band of goldsmith's work over the grid g=(points, directions, length along). height(l,v): raised by, v 0..1 across; edge(l): how far the outer edge reaches, 0..1"""
    G,N,L=g;rows,n,_=G.shape;nu,nv=(nu,nv) if fine else (light,1);t=np.linspace(0,n-1,nu+1);l=np.interp(t,np.arange(n),L);e=edge(l) if edge and fine else np.ones(nu+1);v=np.linspace(0,1,nv+1);V=(v[:,None]*e[None]).ravel();T=np.tile(t,nv+1);l=np.tile(l,nv+1)
    y=V*(rows-1);j=np.minimum(y.astype(int),rows-2);f=(y-j)[:,None];i=np.minimum(T.astype(int),n-2);k=(T-i)[:,None];at=lambda A:(A[j,i]*(1-k)+A[j,i+1]*k)*(1-f)+(A[j+1,i]*(1-k)+A[j+1,i+1]*k)*f
    p=at(G);d=unit(at(N));z=height(l,V)*ss(0,.03,V)*np.repeat(np.where(v>=1,0,1),nu+1) if fine else np.full(len(l),2.);q=p+d*(z*U)[:,None];F=gridf(nu,nv,False);c=np.cross(q[F[:,2]]-q[F[:,0]],q[F[:,3]]-q[F[:,1]]);F=F if (c*d[F[:,0]]).sum()>0 else F[:,::-1];b.add(q,F,goldtone(z) if fine else np.ones((len(q),3)))
def leaves(l,v,P,lo,hi,w):
    """a row of drop shaped leaves, one every P units, from lo to hi across a band of width w"""
    x=((l/P+.5)%1-.5)*P;y=(v-lo)/(hi-lo);h=P*.46*np.sqrt(np.clip(np.sin(pi*np.clip(y,0,1)**.62),0,1));e=h-np.abs(x);on=(y>0)&(y<1)&(e>0);d=np.minimum(e,np.minimum(y,1-y)*(hi-lo)*w);core=np.hypot(x/(P*.20),(y-.42)/.22);return np.where(on,np.maximum(1.4+3.2*bump(d-1.6,1.3),np.where(core<1,1.4+3.6*np.sqrt(np.clip(1-core**2,0,1)),0)),0)
def beads(l,v,P,at,r,w):
    """a row of small balls"""
    x=((l/P)%1-.5)*P;d2=(x**2+((v-at)*w)**2)/r**2;return np.where(d2<1,r*1.05*np.sqrt(np.clip(1-d2,0,1)),0)
def wear(h,part,K=None):
    D_=Drape(h,K);U=D_.U
    s1=D_.ring(STRING,.0036);g=D_.band(*COLLAR,.0016);G,N,L=g;s2=G[-1]+N[-1]*.0030;W=48.
    P=np.array([(0,-138),(16,-140),(30,-148),(44,-150),(52,-160),(46,-172),(32,-174),(26,-184),(28,-196),(18,-204),(12,-214),(12,-226),(5,-238),(0,-252)],float);P=np.r_[P,(P*[-1,1])[-2:0:-1]];OUT=round_line(P,300)
    ax,ay=np.meshgrid(np.linspace(-64,64,17),np.linspace(-262,-128,17));pg=D_.on(D_.points(np.c_[ax.ravel(),ay.ravel(),0*ax.ravel()+92]),.0044);A=np.c_[np.ones(289),ax.ravel(),ay.ravel()/100,(ax.ravel()/50)**2,(ay.ravel()/100)**2,(ax*ay).ravel()/5e3*0];co_=np.linalg.lstsq(A,pg[:,1],rcond=None)[0];off=max(0,float((np.c_[A@co_]-pg[:,1:2]).max())) # a smooth shield in front of the skin
    yy=lambda x,y:np.c_[np.ones(len(x)),x,y/100,(x/50)**2,(y/100)**2,0*x]@co_-off
    def place(x,y,z):return np.c_[x*U,yy(x,y)-z*U,D_.z0+y*U]
    def string(b,fine):
        for s_,r,gp in((s1,6.0,12.4),(s2,5.0,10.4)):
            if fine:pearls(b,spaced(s_[:-1],gp*U),r*U,True)
            elif s_ is s1:
                for q in spaced(s_[:-1],gp*U):v,f=ball(5,3);b.add(q+v*r*1.05*U,f,(1,1,1))
            else:tube(b,spaced(s_[:-1],38*U),r*.95*U,4,(1,1,1),loop=True)
        a=2*pi*np.arange(16)/16;q=place(np.cos(a)*15,np.sin(a)*19-178,0*a+6.5)
        if fine:pearls(b,q,3.4*U,True)
        q=place(np.array([0.]),np.array([-258.]),np.array([2.]))
        if fine:pearls(b,q,6.5*U,True)
        else:v,f=ball(5,4);b.add(q[0]+v*6.5*U,f,(1,1,1))
    part('Pearls','Shell',string,ray=(.004,.010),uv=1.1)
    def gold(b,fine):
        def hgt(l,v):z=np.full(len(l),1.2);z=np.maximum(z,3.4*bump((v-.05)*W,2.2));z=np.maximum(z,beads(l,v,7.,.17,2.9,W));z=np.maximum(z,2.8*bump((v-.27)*W,1.4));z=np.maximum(z,leaves(l,v,25.,.31,.97,W));return z
        sheet(b,g,hgt,fine,U,edge=lambda l:.90+.10*np.abs(np.cos(pi*l/25.))**.6)
        def pend(x,y,d):
            X=np.abs(x);e=np.hypot(x/10.,(y+178)/14.);z=1.6+3.2*bump(d-2.2,1.7)
            for cx,cy,R,sg,ph in((36,-160,12,1,.4),(20,-190,8,-1,1.6),(24,-152,8,-1,0),(7,-216,6,1,2)):r=np.hypot(X-cx,y-cy);f=np.arctan2(y-cy,(X-cx)*sg)+ph;v=((r/R*2.-f/(2*pi))%1-.5)*R/2.;z=np.where(r<R,np.maximum(z,1.6+3.4*bump(v,1.5)),z)
            z=np.maximum(z,5.*bump((e-1.15)*12,1.8));return np.where(e<2.1,np.maximum(z,3.),z)
        plaque(b,OUT,place,pend,goldtone,fine,.6,light=22)
    warm(part('Necklace','Gold',gold,ray=(.005,.013),uv=2.1)[0])
    def stone(b,fine):
        v,f=ball(*((36,20) if fine else (7,4)));q=place(v[:,0]*10,v[:,2]*14-178,3.5-v[:,1]*5.5);b.add(q,[facing(q,k,q.mean(0)) for k in f],mix(hexc('#6b3d16'),hexc('#d79a4c'),ss(-.7,.9,v[:,2]*.6-v[:,1]*.3+.4*v[:,0])))
    part('NeckStone','Gem',stone,ray=(.003,.008),uv=1.)
    gc=D_.band(*CHAIN,.0030)
    if 'H_Upper' in D.objects: # over the shawl, where there is one
        from mathutils.bvhtree import BVHTree
        o=D.objects['H_Upper'];T=BVHTree.FromPolygons(co(o).tolist(),[tuple(q.vertices) for q in o.data.polygons]);G,N,L=gc;r=np.zeros(G.shape[:2])
        for i in range(G.shape[0]):
            for j in range(G.shape[1]):
                x=T.ray_cast(Vector(G[i,j]+N[i,j]*.06),Vector(-N[i,j]),.06)
                if x[0]:r[i,j]=.06-x[3]+.0025
        r[:]=r.max(0)[None];k=r[0]
        for _ in range(2):k=np.maximum(k,np.r_[k[1:],k[:1]]);k=np.maximum(k,np.r_[k[-1:],k[:-1]])
        for _ in range(4):k[1:-1]=(k[:-2]+2*k[1:-1]+k[2:])/4
        gc=(G+N*k[None,:,None],N,L)
    def chains(b,fine):
        w=30.
        def hgt(l,v):z=np.full(len(l),1.);z=np.maximum(z,beads(l,v,6.6,.13,2.9,w));z=np.maximum(z,2.8*bump((v-.29)*w,1.4));z=np.maximum(z,leaves(l,v,15.,.34,.98,w));return z
        sheet(b,gc,hgt,fine,U,edge=lambda l:.72+.28*np.abs(np.cos(pi*l/15.))**.8,nu=5200,nv=56,light=110)
    warm(part('Chains','Gold',chains,ray=(.0045,.012),uv=1.7)[0])
