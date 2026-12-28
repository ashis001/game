# dress.py: clothes, beads, flowers and hair for the exile princes, shaped on the body that human() made.
# Every cloth is one function of (u, v); the detailed part and the light part are the same function with many and with few points.
import numpy as np
from parts import *
from human import gauss,mix,unit,resample,surface_normals,mirrored,base,hairline,earzone
from mathutils import Vector
from mathutils.bvhtree import BVHTree
pi=np.pi;rad=np.radians
def noise1(x,seed=0,oct_=3):
    """smooth wavy numbers about -1..1"""
    r=np.random.default_rng(seed);y=0*np.asarray(x,float)
    for k in range(oct_):f=2**k;y=y+np.sin(np.asarray(x,float)*f*r.uniform(.8,1.25)+r.uniform(0,6.28))/f*r.uniform(.7,1.1)
    return y/1.75
def noise2(x,y,seed=0,n=6):
    r=np.random.default_rng(seed);o=0
    for k in range(n):a=r.uniform(0,2*pi);f=r.uniform(.6,2.2);o=o+np.sin((np.cos(a)*x+np.sin(a)*y)*f+r.uniform(0,6.28))
    return o/n**.5/1.2
class Bunch:
    """many small pieces in one part"""
    def __init__(s):s.v=[];s.t=[];s.q=[];s.c=[];s.n=0
    def add(s,v,f,c):
        v=np.asarray(v,float);c=np.broadcast_to(np.asarray(c,float),(len(v),np.asarray(c).shape[-1]));c=np.c_[c,np.zeros((len(v),4-c.shape[1]))] if c.shape[1]<4 else c;s.v.append(v);s.c.append(c)
        for a in(f if isinstance(f,(list,tuple)) and len(np.shape(f[0]))==2 else [f]):a=np.asarray(a,int)+s.n;(s.t if a.shape[1]==3 else s.q).append(a)
        s.n+=len(v);return s
    def out(s,name,kind=None,U=1.27):
        v=np.concatenate(s.v);q=np.concatenate(s.q) if s.q else np.zeros((0,4),int);t=np.concatenate(s.t) if s.t else np.zeros((0,3),int);m=D.meshes.new(name);m.vertices.add(len(v));m.vertices.foreach_set('co',v.astype(np.float32).ravel());idx=np.r_[q.ravel(),t.ravel()].astype(np.int32);m.loops.add(len(idx));m.loops.foreach_set('vertex_index',idx);m.polygons.add(len(q)+len(t));m.polygons.foreach_set('loop_start',np.r_[np.arange(len(q))*4,len(q)*4+np.arange(len(t))*3].astype(np.int32));m.update(calc_edges=True)
        o=link(D.objects.new(name,m));smooth(o)
        if kind:c=np.concatenate(s.c);paint(o,lambda *_:c,kind,U)
        return o
def gridf(nu,nv,closed):
    w=nu if closed else nu+1;i,j=np.meshgrid(np.arange(nu),np.arange(nv));i=i.ravel();j=j.ravel();k=(i+1)%w;return np.c_[j*w+i,j*w+k,(j+1)*w+k,(j+1)*w+i]
def grid_uv(nu,nv,closed):v,u=np.meshgrid(np.linspace(0,1,nv+1),np.linspace(0,1,nu+1)[:-1] if closed else np.linspace(0,1,nu+1),indexing='ij');return u.ravel(),v.ravel()
def facing(v,f,out):
    """turn the faces so that they look away from `out` (points inside), or along it when it is one direction given as ('dir',x,y,z)"""
    n=np.cross(v[f[:,2]]-v[f[:,0]],v[f[:,-1]]-v[f[:,1]]) if f.shape[1]==4 else np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]);c=v[f].mean(1);d=(n@np.array(out[1:],float)).sum() if isinstance(out,tuple) and out[0]=='dir' else (n*(c-(out(c) if callable(out) else np.asarray(out,float)))).sum();return f if d>0 else f[:,::-1]
def surf(bunch,fn,nu,nv,closed=False,out=(0,0,1)):
    """fn(u,v) -> points, colours"""
    u,v=grid_uv(nu,nv,closed);p,c=fn(u,v);f=facing(p,gridf(nu,nv,closed),out);bunch.add(p,f,c);return p
def frames(p,loop=False,up=(0,0,1)):
    """direction, side and up along a line of points, without sudden turns"""
    p=np.asarray(p,float);d=unit(np.roll(p,-1,0)-np.roll(p,1,0)) if loop else unit(np.gradient(p,axis=0));b=np.zeros_like(p);w=np.array(up,float)
    for i in range(len(p)):
        w=w-d[i]*(w@d[i])
        if np.linalg.norm(w)<1e-3:w=np.array([1.,.1,.2]);w=w-d[i]*(w@d[i])
        w=w/np.linalg.norm(w);b[i]=w
    return d,np.cross(d,b),b
def tube(bunch,p,r,sides,col,loop=False,up=(0,0,1),flat=1.,cap=True,turn=0.):
    """round or flat rope through points p; r: one number or one per point (or points x sides)"""
    p=np.asarray(p,float);n=len(p);d,s,b=frames(p,loop,up);a=2*pi*np.arange(sides)/sides;r=np.asarray(r,float);r=np.broadcast_to(r[:,None] if r.ndim==1 else r,(n,sides));t=np.linspace(0,1,n)[:,None]*turn;v=(p[:,None]+s[:,None]*(np.cos(a+t)*r)[:,:,None]+b[:,None]*(np.sin(a+t)*r*flat)[:,:,None]).reshape(-1,3)
    f=gridf(sides,n if loop else n-1,True);f=f%(n*sides);c=np.asarray(col(np.linspace(0,1,n)[:,None]+0*a,0*t+a) if callable(col) else col,float);c=(c if c.ndim==3 else np.broadcast_to(c,(n,sides,c.shape[-1]))).reshape(n*sides,-1);f=[f[:,::-1]]
    if cap and not loop:k=len(v);v=np.r_[v,p[:1],p[-1:]];c=np.r_[c,c[:1],c[-1:]];i=np.arange(sides);j=(i+1)%sides;f+=[np.c_[j,i,0*i+k][:,::-1],np.c_[(n-1)*sides+i,(n-1)*sides+j,0*i+k+1][:,::-1]]
    if (np.cross(v[f[0][:,2]]-v[f[0][:,0]],v[f[0][:,3]]-v[f[0][:,1]])*(v[f[0]].mean(1)-np.repeat(p[:n if loop else n-1],sides,0))).sum()<0:f=[x[:,::-1] for x in f]
    bunch.add(v,f,c);return v
def ball(nu,nv):
    """unit ball: points, faces, (around, down)"""
    v=[(0,0,1)];i=np.arange(nu)
    for j in range(1,nv):t=pi*j/nv;v+=[(np.sin(t)*np.cos(2*pi*k/nu),np.sin(t)*np.sin(2*pi*k/nu),np.cos(t)) for k in i]
    v+=[(0,0,-1)];j=(i+1)%nu;f=[np.c_[0*i,1+i,1+j]]
    if nv>2:g=gridf(nu,nv-2,True)+1;f.append(np.c_[g[:,0],g[:,3],g[:,2],g[:,1]])
    e=1+(nv-2)*nu;f.append(np.c_[e+i,0*i+len(v)-1,e+j]);return np.array(v,float),f
def basis(z,up=(0,0,1)):
    """axes (x, y, z) as columns with z as given"""
    z=unit(np.array(z,float));x=np.cross(up,z);x=x if np.linalg.norm(x)>1e-3 else np.cross((0,1,0),z);x=unit(x);return np.c_[x,np.cross(z,x),z]
# ================================================================ measuring the body
class Skin:
    def __init__(s,h):s.h=h;s.t=h.tree()
    def ray(s,o,d,far=2.):
        """distance to the skin from o along d (nan when nothing is there)"""
        q=s.t.ray_cast(Vector(o),Vector(d),far);return q[3] if q[0] else np.nan
    def front(s,x,z,y0=-1.,sg=1):
        """the skin seen from the front (sg=-1: from the back) at x, z: y, or nan"""
        q=s.t.ray_cast(Vector((x,y0*sg,z)),Vector((0,sg,0)),2.);return q[0][1] if q[0] else np.nan
    def lift(s,p,gap):
        """points pushed out to at least gap above the skin"""
        p=np.array(p,float);g=np.broadcast_to(gap,(len(p),))
        for i,q in enumerate(p):
            c,n,k,d=s.t.find_nearest(Vector(q))
            if (Vector(q)-c).dot(n)<g[i]:p[i]=np.array(c+n*g[i])
        return p
    def slice(s,c,a,b,n=120,gap=.004):
        """closed line round the body where the plane through c (directions a, b) cuts it"""
        c=np.array(c,float);a=unit(np.array(a,float));b=np.array(b,float);b=unit(b-a*(a@b));o=[]
        for t in np.arange(n)/n*2*pi:d=a*np.cos(t)+b*np.sin(t);r=s.ray(c,d,.6);o.append(np.nan if np.isnan(r) else r+gap)
        o=np.array(o);k=~np.isnan(o);o=np.interp(np.arange(n),np.nonzero(k)[0],o[k],period=n);t=np.arange(n)/n*2*pi;return c+np.outer(np.cos(t)*o,a)+np.outer(np.sin(t)*o,b)
def blur(a,k,axis,wrap):
    """soften a table of numbers"""
    for _ in range(k):l=np.roll(a,1,axis);r=np.roll(a,-1,axis)
    n=a.shape[axis]
    for _ in range(k):
        l=np.roll(a,1,axis);r=np.roll(a,-1,axis)
        if not wrap:
            ix=[slice(None)]*2;ix[axis]=0;l[tuple(ix)]=a[tuple(ix)];ix[axis]=n-1;r[tuple(ix)]=a[tuple(ix)]
        a=(l+2*a+r)/4
    return a
class Table:
    """smooth look-up of numbers on (angle 0..1 wrapping, height 0..1)"""
    def __init__(s,a):s.a=np.asarray(a,float)
    def __call__(s,u,v):
        nv,nu=s.a.shape;x=(np.asarray(u,float)%1)*nu;y=np.clip(np.asarray(v,float),0,1)*(nv-1);i=np.floor(x).astype(int);j=np.minimum(np.floor(y).astype(int),nv-2);f=x-i;g=y-j;f=f*f*(3-2*f)*.5+f*.5;A=lambda a,b:s.a[a,b%nu];return (A(j,i)*(1-f)+A(j,i+1)*f)*(1-g)+(A(j+1,i)*(1-f)+A(j+1,i+1)*f)*g
def line(p):
    """smooth curve through points -> f(t)"""
    p=np.asarray(p,float);n=len(p)-1
    def f(t):
        s=np.clip(np.asarray(t,float),0,1)*n;i=np.minimum(s.astype(int),n-1);u=(s-i)[...,None];g=lambda k:p[np.clip(k,0,n)];a,b,c,d=g(i-1),g(i),g(i+1),g(i+2);return .5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3)
    return f
# ================================================================ dhoti
class Dhoti:
    """cloth wrapped round each leg, falling from hips, thighs and calves with long folds that sweep from the middle of the waist to the outside of the shins"""
    def __init__(s,h,skin,top,hem,seed=4,ease=(.008,.016,.018)):
        J=h.J;s.h=h;s.top=top;s.hem=hem;HP,KN,AN=(np.array(J[k]) for k in('HP','KN','AN'));s.nz=70;s.na=72;z=np.linspace(top,hem,s.nz);hip=J['spine'][0][1]
        s.axis=line([(HP[0]*.80,hip,top),(HP[0]*.92,hip*.6+HP[1]*.4,HP[2]+.02),HP+(KN-HP)*.45,KN+[0,.012,.02],KN+(AN-KN)*.45,AN+(KN-AN)*max(0,(hem-AN[2])/(KN[2]-AN[2]))]);zz=s.axis(np.linspace(0,1,400));o=np.argsort(zz[:,2]);s.ax=lambda q:np.c_[np.interp(q,zz[o,2],zz[o,0]),np.interp(q,zz[o,2],zz[o,1]),q]
        A=s.ax(z);R=np.zeros((s.nz,s.na));a=2*pi*np.arange(s.na)/s.na;s.wall=.0035
        for j in range(s.nz):
            for i in range(s.na):
                d=(np.sin(a[i]),-np.cos(a[i]),0);r=skin.ray(A[j],d,.5);w=(A[j,0]-s.wall)/max(1e-6,-d[0]) if d[0]<-1e-6 else 9;R[j,i]=min(.4 if np.isnan(r) else r,w-.004)
        g=np.interp(np.linspace(0,1,s.nz),(0,.35,1),ease);tp=np.interp(z,(hem,J['KN'][2]-.05,J['KN'][2]+.08,J['HP'][2],top),(.03,.06,.20,.20,.16));dz=z[0]-z[1];C=R.copy()
        for j in range(s.nz):C[j]=R[j]+g[j] if j==0 else np.maximum(R[j]+g[j],C[j-1]-tp[j]*dz)
        C=blur(blur(C,5,1,True),2,0,False)
        for j in range(s.nz):
            for i in range(s.na):
                dx=np.sin(a[i])
                if dx<-1e-6:C[j,i]=min(C[j,i],(A[j,0]-s.wall)/-dx)
        s.T=Table(C);s.z=z;s.folds=[]
        for side in(0,1):
            r=np.random.default_rng(seed+side);f=[]
            for k in range(13):p=k/12;f.append((-66+50*p+r.uniform(-3,3),22+142*p**.85+r.uniform(-6,6),r.uniform(0,.08)+.08*(1-p),r.uniform(.72,.95),6.5+4*r.uniform(0,1),r.uniform(.75,1.2)))
            for k in range(8):p=k/7;f.append((252-66*p+r.uniform(-4,4),176-52*p+r.uniform(-7,7),r.uniform(0,.12),r.uniform(1.,1.4),10+6*r.uniform(0,1),r.uniform(.6,1.0)))
            for k in range(4):p=k/3;f.append((-80+20*p,-50+30*p,.45+.1*p,1.,12,.6))
            s.folds.append(f)
    def relief(s,deg,t,side,fine):
        """height of the folds at angle deg (0 front, 90 outside, 180 back) and share t of the way down"""
        o=0
        for a,b,t0,p,w,am in s.folds[side]:
            m=a+(b-a)*np.clip(t,0,1)**p;d=(deg-m+180)%360-180;d=d+2.2*np.sin(t*9+a);w_=w*(.75+.55*t);x=d/w_;ridge=np.exp(-np.abs(x)**1.7)-.42*np.exp(-((np.abs(x)-1.35)/.55)**2);o=o+am*ridge*ss(t0,t0+.22,t)*(.45+.75*t)
        if fine:o=o+.10*noise2(deg/7.,t*14,3+side)*ss(.05,.3,t)+.05*np.sin((deg+t*160)/2.6+3*np.sin(t*7))
        return o
    def leg(s,side,fine=True,amp=.0130,cols=None,band=.036):
        sg=1 if side==0 else -1;c=cols
        def fn(u,v):
            t=np.clip(v/.985,0,1);am=amp*(1 if fine else .60);tuck=v>.985;deg=u*360;e0=(deg-s.wrap(1.)+180)%360-180;hemw=.010*np.sin(rad(deg*2+40))+.006*noise1(rad(deg)*3,side+11)+.055*np.exp(-np.abs(e0/np.where(e0>0,16,42))**1.5);z=s.top+(s.hem-s.top)*t+hemw*t**4;a=rad(deg);A=s.ax(z);F=s.relief(deg,t,side,fine);r=s.T(u,(s.top-z)/(s.top-s.hem));inner=ss(-.35,-.8,np.sin(a))*ss(.75,.35,t);r=r+am*F*(1-.85*inner)
            if fine:r=r+.0016*ss(.0,.0035,((s.wrap(t)-deg+180)%360-180)*rad(1)*r)*ss(.04,.1,t)
            r=np.where(tuck,r-.007,r);z=np.where(tuck,z+.006,z);p=A+np.c_[np.sin(a)*r,-np.cos(a)*r,0*r];p[:,2]=z;p[:,0]*=sg
            if c is None:return p,np.zeros((len(p),3))
            k=mix(c['deep'],c['main'],ss(-.40,.40,F));k=mix(k,c['light'],.75*ss(.40,1.1,F));k=k*(1+.05*noise2(deg/9.,t*20,5))[:,None];up=(s.top-s.hem)*(1-t);k=border(k,up,r*a*1.0,c,band)
            e=((s.wrap(t)-deg+180)%360-180)*rad(1)*r;on=(e>-.0)&(e<.034)&(t>.05);k2=border(k,np.where(on,e,9),up,c,.024);k=np.where(on[:,None],k2,k);return p,k
        return fn
    def wrap(s,t):
        """where the free edge of the cloth runs across the leg"""
        return 4+100*np.clip(t,0,1)**1.1
def border(k,d,run,c,w=.036):
    """a woven border: d = distance from the edge, run = distance along it. Gold lines, a maroon band and a row of lotus buds"""
    b=d<w;x=d/w;k=k.copy();band=np.broadcast_to(c['band'],k.shape).copy();gold=np.asarray(c['gold']);p=w*.86;q=(np.asarray(run)/p+.5)%1-.5;y=(x-.50)
    bud=np.minimum(np.hypot(q*p/w*1.25,(y+.02)*1.35)/.17,np.minimum(np.hypot((np.abs(q)*p/w-.135)*1.6,(y+.03)*1.2)/.10,np.hypot(q*p/w*2.6,(y-.13)*1.1)/.13));band=mix(band,gold,1-ss(.85,1.05,bud));dot=np.hypot((np.abs(q)-.5)*p/w,y)/.055;band=mix(band,gold,1-ss(.85,1.1,dot))
    for a,e in((.0,.07),(.13,.17),(.83,.87),(.93,1.0)):band[(x>=a)&(x<e)]=gold
    k[b]=band[b];return k
# ================================================================ pleats, sashes, upper cloth
def pleat_wave(x,n,sharp=.75):
    """zig-zag of n pleats over x 0..1, -1..1, softly rounded"""
    s=np.sin(x*n*2*pi);return np.sign(s)*np.abs(s)**sharp
def fan(path,w0,w1,n,depth,cols,fine,drop=.03,lean=.0,band=.036,sg=1):
    """pleats in front (sg=1) or behind (sg=-1): path(t) = middle line downwards, w0 to w1 wide"""
    L=np.linalg.norm(path(1.)-path(0.))
    def fn(u,v):
        t=np.clip(v,0,1);x=u-.5;w=w0+(w1-w0)*ss(0,1.15,t)**.8;P=path(t);z_=pleat_wave(u+.01*np.sin(t*5),n,.8);d=depth*(.55+.75*t);p=P.copy();p[:,0]+=x*w+lean*t*t;arch=(1-(2*x)**2)*.018*(.4+.6*t);p[:,1]-=sg*(arch+d*z_*.5);p[:,2]+=-drop*x*2*t-.010*t*z_
        if fine:p[:,1]-=sg*.0012*noise2(x*30,t*9,2)
        c=mix(cols['deep'],cols['main'],ss(-.8,.5,z_));c=mix(c,cols['light'],.7*ss(.5,1,z_));up=L*(1-t);c=border(c,up,x*w1*1.6,cols,band);return p,c
    return fn
def ribbon_on(mid,wide,width,lift,cols,fine,pleats=5,amp=.004,band=.020,skin=None,free=None,seed=0,end=(None,.05),curl=.0):
    """a folded cloth along mid(t); wide(t) = direction across it, lift(t) = direction away from the body. skin: keeps it above the body where free(t)=0"""
    L=np.linalg.norm(np.diff(mid(np.linspace(0,1,200)),axis=0),axis=1).sum()
    def fn(u,v):
        x=u-.5;m=mid(v);W=width(v);d=unit(wide(v));n=unit(lift(v));f=np.sin(u*pleats*2*pi+1.2*np.sin(v*6+seed)+seed);f2=np.sin(u*pleats*4.3*pi+v*9+seed);p=m+d*(x*W)[:,None]
        if skin is not None:
            k=free(v)<.999;q=skin.lift(p[k],.006);p[k]=q*(1-free(v)[k])[:,None]+p[k]*free(v)[k][:,None]
        e=ss(0,.06,np.minimum(u,1-u));h=amp*(f+.35*f2*(1 if fine else 0))*e+curl*(np.abs(2*x)**3)
        if fine:h=h+.0007*noise2(u*40,v*L*60,seed)
        p=p+n*(h+amp)[:,None];c=mix(cols['deep'],cols['main'],ss(-1.,.3,f+.3*f2));c=mix(c,cols['light'],.6*ss(.3,1.2,f+.3*f2));s_=v*L;edge=np.minimum(u,1-u)*W;c=border(c,edge,s_,cols,band) if band else c
        if end[0] is not None or end[1]:
            for q,w in((v*L,end[0]),((1-v)*L,end[1])):
                if w:c=np.where((q<w)[:,None],border(c,q,x*W,cols,w),c)
        return p,c
    return fn
# ================================================================ beads, threads, flowers
def spaced(p,step,loop=True):n=max(3,int(round((np.linalg.norm(np.diff(np.r_[p,p[:1]] if loop else p,axis=0),axis=1)).sum()/step)));return resample(p,n,loop)
def rudraksha(bunch,p,r,seed=0,loop=True,col=('#5a2a14','#a35a2c'),fine=True,sides=5):
    """a string of rudraksha seeds along the places p. light version: one tube with a bulge for every seed"""
    a,b=(hexc(c) for c in col)
    if not fine:
        d,s,u=frames(p,loop);n=len(p);q=[];R=[]
        for i in range(n):q+=[p[i]-d[i]*r*.93,p[i]];R+=[r*.42,r*1.02]
        tube(bunch,q,R,sides,a,loop=loop);return
    rng=np.random.default_rng(seed);V,F=ball(20,12);d,s,u=frames(p,loop);ph=np.arctan2(V[:,1],V[:,0]);la=np.sqrt(np.clip(1-V[:,2]**2,0,1))
    for i,c in enumerate(p):
        t=rng.uniform(0,6);g=np.abs(np.sin(2.5*ph+t))**.35;k=1+la*(.10*g-.07)+.035*np.sin(ph*17+t)*np.sin(V[:,2]*14+t);k=k*(1-.35*np.exp(-(la/.22)**2));v=V*k[:,None]*r*rng.uniform(.94,1.05)*[1,1,.93];M=np.c_[u[i],s[i],d[i]];bunch.add(c+v@M.T,F,mix(a*.5,b*rng.uniform(.8,1.15),np.clip(g*.75+.12*np.sin(ph*17+t)*np.sin(V[:,2]*14+t)+.1,0,1)))
def bowl(n_r,n_a):
    r,a=np.meshgrid(np.linspace(0,1,n_r+1),np.linspace(-1,1,n_a+1),indexing='ij');return r.ravel(),a.ravel(),gridf(n_a,n_r,False)
def flower(bunch,c,z,size,kind,rng):
    """marigold, jasmine or champa, facing z"""
    M=basis(z)@np.array([[np.cos(t:=rng.uniform(0,6)),-np.sin(t),0],[np.sin(t),np.cos(t),0],[0,0,1]]);r,a,f=bowl(5,4)
    def petals(n,l,w,rise,curl,h,ca,cb,off=0.):
        for k in range(n):
            q=2*pi*(k+off)/n+rng.uniform(-.08,.08);L=l*rng.uniform(.9,1.08);wd=w*np.sin(pi*np.clip(r*.86+.10,0,1))**.7;x=L*r*np.cos(rise)-0;zz=h+L*r*np.sin(rise)-curl*L*r**2.2+.18*wd*a*a;y=wd*a;v=np.c_[x*np.cos(q)-y*np.sin(q),x*np.sin(q)+y*np.cos(q),zz]@M.T;bunch.add(c+size*v,facing(v,f,('dir',*M[:,2])),mix(ca,cb,r**1.3))
    if kind=='marigold':
        a_,b_=(hexc(x) for x in rng.choice(np.array([['#b84a06','#f59a1c'],['#c96a08','#fbbd2a'],['#a83a08','#ef7a18']])))
        for n,l,w,ri,cu,h,o in((13,1.0,.20,.12,.30,.10,0),(11,.84,.19,.50,.35,.16,.5),(9,.62,.17,.85,.35,.22,.2),(6,.42,.14,1.15,.3,.28,.6)):petals(n,l,w,ri,cu,h,a_,b_,o)
    elif kind=='jasmine':
        petals(6,.95,.24,.28,.35,.05,hexc('#e6d9a0'),hexc('#fbf7ea'));petals(5,.6,.18,.7,.25,.10,hexc('#e6cf7a'),hexc('#fffaf0'),.5);V,F=ball(8,6);bunch.add(c+size*(V*.13+[0,0,.2])@M.T,F,hexc('#d98a1a'))
    else:
        petals(5,1.05,.33,.35,.45,.05,hexc('#f2b93a'),hexc('#fff3d8'));V,F=ball(8,6);bunch.add(c+size*(V*.11+[0,0,.14])@M.T,F,hexc('#c98a18'))
def leaf(bunch,c,d,n,l,w,rng,cols=('#1f4a1c','#4f8a34')):
    r,a,f=bowl(7,4);d=unit(d);n=unit(n-d*(n@d));s=np.cross(d,n);wd=w*np.sin(pi*r**.8)**.9;p=c+np.outer(l*r,d)+np.outer(wd*a,s)+np.outer(.10*l*np.sin(pi*r)-.25*l*r**2+.25*wd*np.abs(a),n);k=mix(hexc(cols[0]),hexc(cols[1]),.35+.5*np.abs(a)*r+.2*rng.uniform(-1,1)*np.ones(len(r)));k=mix(k,hexc('#9ab858'),np.exp(-(a/.13)**2)*.6);bunch.add(p,facing(p,f,('dir',*n)),k)
def flower_low(bunch,c,z,size,n=8):
    """a button that carries the picture of one flower"""
    M=basis(z);a=2*pi*np.arange(n)/n;V=np.r_[np.c_[np.cos(a)*1.0,np.sin(a)*1.0,0*a-.02],np.c_[np.cos(a)*.58,np.sin(a)*.58,0*a+.34],[[0,0,.46]]];i=np.arange(n);j=(i+1)%n;bunch.add(c+size*V@M.T,[np.c_[i,j,j+n,i+n],np.c_[i+n,j+n,0*i+2*n]],(1,1,1))
# ================================================================ hair wound into a high knot
class Hair:
    """combed up from the hair line to a knot on the crown"""
    def __init__(s,h,knot=(0,.000,.846),strands=64,thick=.0085,cols=('#060507','#1d1719','#4a3a36')):
        s.h=h;s.k=np.array(knot,float);s.N=strands;s.th=thick*h.k*h.head;s.c=[hexc(c) for c in cols]
    def flow(s,q):
        """angle round the knot (one number per strand direction) and distance from it, on the neutral head"""
        d=q-s.k;return np.arctan2(d[:,0],-d[:,1]*.9-(d[:,2]*.25)),np.linalg.norm(d*[1,1,1.1],axis=1)
    def groove(s,q):
        a,r=s.flow(q);w=a+.05*np.sin(r*70+a*5)+.02*np.sin(r*160+a*17);x=w*s.N/2/pi;big=np.abs(((x*.36+.3*np.sin(a*3))%1)*2-1);sm=np.abs((x%1)*2-1);fi=np.abs((x*3.1%1)*2-1);return .62*big**.8+.30*sm+.16*fi,x
    def cap(s,fine):
        b=base();h=s.h;hd=(b.isl=='head')&(earzone(h.n0)[b.B].max(1)<.05)
        if fine:
            from human import subdiv,raw
            f=b.B[hd&(hairline(h.n0)[b.B].max(1)>-.004)];(p,q),f=subdiv([h.V,b.V],f,3);n=surface_normals(p,f);e=hairline(q)+.0022*np.sin(s.flow(q)[0]*31)+.0014*np.sin(s.flow(q)[0]*67+1);g,x=s.groove(q);up=ss(-.001,.022,e);p=p+n*(s.th*up*(.55+.62*g)+.0009*ss(-.002,.002,e)-.0025*(1-ss(-.004,-.001,e)))[:,None];c=mix(s.c[0],s.c[1],g*.9);c=mix(c,s.c[2],.45*ss(.75,1.15,g)*ss(.0,.03,e));c=mix(c,s.c[0]*.8,.5*(1-ss(0,.012,e)));c=np.c_[c,x*.21];keep=e[f].max(1)>-.0012;o,u=raw('H_Hair',p,f[keep]);paint(o,lambda *_:c[u],'Hair',h.k);return o
        e=hairline(h.n0);f=b.B[hd&(e[b.B].max(1)>-.0035)];off=s.th*ss(-.004,.016,e)*.98+.0010-.0022*(e<-.0035)
        class T:P=h.P+h.nP*off[:,None]
        from human import piece
        v,f=piece(T,f,1150);b_=Bunch();q4=[x for x in f if len(x)==4];t3=[x for x in f if len(x)==3];b_.add(v,[np.array(x) for x in(q4,t3) if x],(1,1,1));return b_.out('L_Hair')
    def edge_hairs(s,n=420,seed=5):
        """fine short hairs that soften the hair line"""
        from human import tube_strands
        h=s.h;b=base();q=h.n0;hd=np.nonzero(b.on(['head']))[0];e=hairline(q);r=np.random.default_rng(seed);f=b.B[(b.isl=='head')];f=f[(e[f].min(1)<.004)&(e[f].max(1)>-.004)];it=[]
        for _ in range(n):
            g=f[r.integers(len(f))];w=r.dirichlet(np.ones(4)*1.2);p=(h.P[g]*w[:,None]).sum(0);nn=unit((h.nP[g]*w[:,None]).sum(0));q0=(q[g]*w[:,None]).sum(0);d=s.k-q0;d=unit(d-nn*(d@nn));side=np.cross(d,nn);l=r.uniform(.010,.022)*h.k;d=unit(d+side*r.uniform(-.35,.35));it.append(([p+d*l*t+nn*(.0002+.0030*np.sin(t*1.5))*h.k for t in np.linspace(0,1,5)],r.uniform(.00016,.0003)*h.k))
        o=tube_strands('H_HairEdge',it,4);c=s.c[1];paint(o,lambda p,n:c*r.uniform(.5,1.3,(len(p),1)),'Hair',h.k);o['no_shadow']=1;return o
    def place(s,x,y,z):
        """point and direction on the skin for a neutral place"""
        i=np.argmin(((s.h.n0-[x,y,z])**2).sum(1));return s.h.P[i],s.h.nP[i]
    def rope(s,bunch,p,r,fine,twist=9.,strands=5,sides=None,seed=0,flat=1.):
        """a thick lock whose strands wind round each other"""
        n=len(p);k=sides or 40;t=np.linspace(0,1,n)[:,None];a=2*pi*np.arange(k)/k;r=np.broadcast_to(r,(n,))[:,None]
        if fine:w=a+t*twist;g=np.abs(np.cos(w*strands/2))**.6;h=np.abs(np.sin(w*strands*2.5+1.3*np.sin(t*20)));R=r*(.80+.22*g+.05*h);tube(bunch,p,R,k,lambda T,A:np.dstack([*np.moveaxis(mix(mix(s.c[0]*.7,s.c[1],np.clip(g*.8+.25*h,0,1)*np.ones((n,k))),s.c[2],.4*ss(.8,1.15,g*.85+.3*h)*np.ones((n,k))),2,0),(w*strands/6.28*.33)*np.ones((n,k))]),flat=flat)
        else:tube(bunch,p,r*.96,k,(1,1,1),flat=flat)
    def lock(s,bunch,pts,width,fine,seed=0,flat=.55,n=None,sides=None,up=(0,-1,0),wave=0.):
        """one loose tapering lock through the points pts"""
        n=n or 60;f=line(pts);t=np.linspace(0,1,n);p=f(t);w_=wave*np.sin(t*7.5+seed)*ss(0,.3,t);p=p+np.c_[w_,.4*w_,0*t];R=width*np.clip(1-t**2.6,.02,1)*(.75+.25*ss(0,.12,t))*(1+.06*np.sin(t*11+seed));k=sides or 36;a=2*pi*np.arange(k)/k;ph=seed*1.7
        if fine:g=np.abs(np.sin(a*3.5+ph+.7*np.sin(t[:,None]*7+ph)))**.7;h=np.abs(np.sin(a*11+t[:,None]*5+ph));Q=R[:,None]*(.84+.17*g+.05*h);tube(bunch,p,Q,k,np.dstack([*np.moveaxis(mix(mix(s.c[0]*.7,s.c[1],g*.75+.25*h),s.c[2],.45*ss(.75,1.15,g*.85+.3*h)),2,0),a*1.6+0*g]),up=up,flat=flat)
        else:tube(bunch,p,R*.97,k,(1,1,1),up=up,flat=flat)
