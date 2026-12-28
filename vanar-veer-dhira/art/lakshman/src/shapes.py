# shapes.py: small builders for parts (tubes, sheets, balls, curves). Taken from art/shri_ram/src/dress.py, so this folder stands alone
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
def spaced(p,step,loop=True):n=max(3,int(round((np.linalg.norm(np.diff(np.r_[p,p[:1]] if loop else p,axis=0),axis=1)).sum()/step)));return resample(p,n,loop)
