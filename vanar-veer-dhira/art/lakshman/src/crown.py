# crown.py: Lakshman ji's tilak, and his gold warrior crown with the serpents of Shesha
import numpy as np
from parts import *
from human import mix,unit,base,resample
from shapes import *
lay=lambda x,xs,ys:np.interp(x,xs,ys)
bump=lambda d,w:np.exp(-(d/w)**2)
GO,LI,DK,RB,PE=(hexc(c) for c in('#b48c42','#f0dda2','#644a20','#8e0f22','#e2d2b8'))
def tilak(h,white='#f1e6d2',red='#b3301c'):
    """a layer of paint just above the skin: crisp edge, no stretching, because it is laid on again after every expression"""
    z0,U,_=h.chin;o=D.objects['H_Head'];p=co(o);f=np.empty(len(o.data.loops),np.int32);o.data.polygons.foreach_get;o.data.loops.foreach_get('vertex_index',f);f=f.reshape(-1,4);near=(np.abs(p[f].mean(1)[:,0])<.03)&(p[f].mean(1)[:,2]>z0+215*U)&(p[f].mean(1)[:,2]<z0+350*U)&(p[f].mean(1)[:,1]<0);T=BVHTree.FromPolygons(p.tolist(),f[near].tolist());b=Bunch()
    def put_(X,H,f,c):V=np.array([np.array(T.ray_cast(Vector((x*U,-1,z0+y*U)),Vector((0,1,0)),2.)[0] or (x*U,0,z0+y*U))+[0,-.00025,0] for x,y in zip(X,H)]);b.add(V,facing(V,f,('dir',0,-1,0)),c)
    w=np.array([(19.5,331),(18.8,315),(18.,298),(17.2,282),(16.,270),(12.6,261.5),(7.,256.),(1.2,253.)],float);w=np.r_[w,(w*[-1,1])[::-1]];w=resample(np.c_[w[:,0],0*w[:,0],w[:,1]],240)[:,[0,2]];d=unit(np.gradient(w,axis=0));s=np.linspace(0,1,240);n=np.c_[-d[:,1],d[:,0]]
    hw=(1.9+.7*ss(.0,.35,np.minimum(s,1-s)))*ss(-.02,.05,np.minimum(s,1-s))**.7+.15;hw=hw*(1+.02*np.sin(s*90));V=(w[None]+n[None]*hw[None,:,None]*np.linspace(-1,1,7)[:,None,None]).reshape(-1,2);put_(V[:,0],V[:,1],gridf(239,6,False),hexc(white))
    def leaf(y0,y1,W,c):t=np.linspace(0,1,90);q=np.linspace(-1,1,9);put_((lay(t,*W)[None]*q[:,None]).ravel(),np.tile(y0+(y1-y0)*t,9),gridf(89,8,False),c)
    leaf(327,267,((0,.15,.4,.65,.82,.92,.98,1),(.1,.8,2.2,3.9,5.1,4.9,3.2,.2)),hexc(red));leaf(257,236,((0,.12,.35,.6,.8,.93,1),(3.4,3.2,3.6,4.2,3.6,2.,.1)),hexc(white));r=b.out('H_Tilak','Paint',h.k);r['no_shadow']=1
    m=r.data.materials[0];q=next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Coat Weight'].default_value=0;q.inputs['Roughness'].default_value=.8;return r
# ================================================================ the crown. a: degrees from the front, H: height above the chin
BOT=((0,5,13,26,42,58,76,98,130,180),(313,321,332,335,328,314,294,276,263,257)) # lower edge
TOP=((0,1.3,3.,5.8,8.3,11.,14.,17.3,19.3,20.4,25,38,48,54,57,60,66,76,100,140,180),(524,508,494,474,458,444,432,420,406,384,376,376,388,402,404,394,378,360,338,320,311)) # upper edge
STONES=((0,384,14.5,18.5),(0,470,6.,10.5),(0,430,3.6,4.6),(0,337,6.,8.5)) # rubies: X, H, half width, half height
RAD=172.
SPIRALS=((78,352,13,1,.4),(98,352,9,-1,2.),(116,346,13,1,1.),(150,338,0,1,0),(178,331,13,-1,.3),(207,322,12,1,1.6),(236,316,12,-1,.2),(265,311,12,1,2.),(294,306,12,-1,1.),(323,302,12,1,.4),(352,299,12,-1,2.4),(381,296,12,1,1.2),(410,293,12,-1,.1),(439,291,12,1,1.),(468,290,12,-1,2.),(497,289,11,1,.6),(156,362,11,-1,.8),(140,380,0,1,0))
def relief(a,y):
    """raised work, 0..1"""
    w=np.abs(a);x=np.radians(w)*RAD;b=lay(w,*BOT);t=lay(w,*TOP);r=np.full(len(x),.24)
    def up(v):np.maximum(r,v,out=r)
    leaf=lay(y,(376,384,406,420,432,444,458,474,494,508,524),(61,60.5,58,52,42,33,25,17.5,9,4,0));inl=(x<leaf+2)&(y>348) # the pointed centre piece
    up(.80*bump(y-b-2.5,2.2));up(.72*bump(y-b-21,1.7));up(np.where(x>60,.85*bump(t-y-2.8,2.2),0));up(np.where((x>62)&(t-y>7),.45*bump(t-y-9,1.4),0))
    s=((x/10.2)%1-.5)*10.2;up(.95*np.sqrt(np.clip(1-(s**2+(y-b-12)**2)/20,0,1))) # row of beads
    dl=(leaf-x)*np.where(y>440,.80,.95);up(np.where(inl,.98*bump(dl-3,2.8),0));up(np.where(inl,.62*bump(dl-10,1.7),0))
    q=np.hypot(x,(y-384)*.93);th=np.arctan2(x,y-384)/(2*pi)*18;k=np.abs((th%1)-.5)*2;ln=np.where(np.floor(th)%2==0,42,34);up(np.where((q>20)&(q<ln)&(k<1-(q-20)/(ln-20)*.95),.52+.38*(1-k),0));up(np.where(inl,.8*bump(q-19.5,2.),0))
    for X,Y,A,B in STONES:e=np.hypot((x-X)/A,(y-Y)/B);m=(A+B)/2;up(.95*bump((e-1.15)*m,1.6));up(np.where(np.abs((e-1.42)*m)<3,.6*bump((e-1.42)*m,1.3)*(.6+.4*np.cos(np.arctan2(y-Y,x-X)*16)),0))
    for X,Y,R,sg,ph in((13,449,7,-1,1.2),(24,429,7,-1,.2),(40,414,8,1,2.),(43,400,7,-1,1.4),(31,360,9,1,.5),(47,362,8,-1,1.)): # leaf scrolls round the rubies
        d=np.hypot(x-X,y-Y);f=np.arctan2(y-Y,(x-X)*sg)+ph;up(np.where((d<R)&(q>42),.70*bump(((d/R*1.6-f/(2*pi))%1-.5)*R/1.6,1.5),0));up(np.where(q>42,.5*bump(d-R-1,1.1),0))
    for X,Y,R,sg,ph in SPIRALS:
        if R:d=np.hypot(x-X,y-Y);f=np.arctan2(y-Y,(x-X)*sg)+ph;v=((d/R*2.1-f/(2*pi))%1-.5)*R/2.1;up(np.where(d<R,.72*bump(v,1.35),0));up(.60*bump(d-R-1.2,1.2))
    up(np.where((y>b+25)&(y<t-9)&(x>62),.16+.16*np.abs(np.sin(x*.42+np.sin(y*.16)*2.2))*np.abs(np.cos(y*.24)),0));return np.clip(r,0,1)
class Ring:
    """how far the crown stands from the middle of the head at each angle"""
    def __init__(s,h):
        s.h=h;s.z0,s.U,s.Y0=h.chin;T=[BVHTree.FromPolygons(co(o).tolist(),[tuple(p.vertices) for p in o.data.polygons]) for o in(D.objects.get('H_Hair'),D.objects.get('H_HairTop'),D.objects['H_Head']) if o];A=np.arange(-180,181,4.);R=[];s.cy=s.Y0+118*s.U
        for a in A:
            d=np.array([np.sin(np.radians(a)),-np.cos(np.radians(a)),0]);r=[.06]
            for up in(3,24,44):
                c=np.array([0,s.cy,s.z0+(lay(abs(a),*BOT)+up)*s.U])
                for t in T:
                    x=t.ray_cast(Vector(c+d*.4),Vector(-d),.4)[0]
                    if x:r.append(np.linalg.norm(np.array(x)-c)-(.0045 if up==44 else 0))
            R.append(max(r))
        R=np.array(R);R=(R+R[::-1])/2;soft=lambda q:np.r_[(q[-2]+2*q[0]+q[1])/4,(q[:-2]+2*q[1:-1]+q[2:])/4,(q[-2]+2*q[-1]+q[1])/4]
        for _ in range(6):R=np.maximum(R,soft(R))
        for _ in range(3):R=soft(R)
        s.A,s.R=A,R+.0030+10*s.U*ss(22,60,np.abs(A))*ss(165,120,np.abs(A))
    def at(s,a,H,off=0.):
        a=np.asarray(a,float);H=np.asarray(H,float);w=np.abs(a);y=H-lay(w,*BOT);r=lay(a,s.A,s.R)-np.maximum(y-40,0)*s.U*lay(w,(0,25,50,80,120),(.24,.20,.10,.0,.0))+4*s.U*np.exp(-(w/17)**4)*ss(20,50,y)+off;t=np.radians(a);return np.c_[np.sin(t)*r,s.cy-np.cos(t)*r,s.z0+H*s.U]
def gold(kind='LakGold',rough=.36,dark='#3a200c'):
    """old hand-polished gold: dark in the hollows"""
    if kind in D.materials:return D.materials[kind]
    m=D.materials.new(kind);m.use_nodes=True;t=m.node_tree;N=t.nodes.new;L=t.links.new;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');a=N('ShaderNodeVertexColor');a.layer_name='Color';crd=N('ShaderNodeTexCoord').outputs['Object'];z=N('ShaderNodeTexNoise');z.inputs['Scale'].default_value=160;z.inputs['Detail'].default_value=4;L(crd,z.inputs['Vector']);r=N('ShaderNodeMapRange');r.inputs['To Min'].default_value=rough-.09;r.inputs['To Max'].default_value=rough+.13;L(z.outputs[0],r.inputs['Value']);L(r.outputs[0],b.inputs['Roughness']);bp=N('ShaderNodeBump');bp.inputs['Strength'].default_value=.25;bp.inputs['Distance'].default_value=.0003;L(z.outputs[0],bp.inputs['Height']);L(bp.outputs[0],b.inputs['Normal']);L(a.outputs['Color'],b.inputs['Base Color']);b.inputs['Metallic'].default_value=.62;return m
def goldcol(g):return mix(mix(DK,GO,ss(.02,.42,g)),LI,.85*ss(.55,1.,g))
def crown(h):
    K=Ring(h);U=K.U;out=[];tuck(h,K);crown.ring=K
    # ---- band
    b=Bunch();axis=lambda c:np.c_[0*c[:,0],0*c[:,0]+K.cy,c[:,2]];A=np.r_[np.linspace(-180,-62,520)[:-1],np.linspace(-62,62,1300)[:-1],np.linspace(62,180,520)[:-1]];nu=len(A);nv=190;v=np.repeat(np.linspace(0,1,nv+1),nu);a=np.tile(A,nv+1);w=np.abs(a);B,T=lay(w,*BOT),lay(w,*TOP);H=B+(T-B)*v;r=relief(a,H);p=K.at(a,H,r*.0034);b.add(p,facing(p,gridf(nu,nv,True),axis),goldcol(r))
    q=np.r_[K.at(A,B[:nu],-.0030),K.at(A,T[:nu],-.0018)];f=facing(q,gridf(nu,1,True),axis);b.add(q,f[:,::-1],GO*.5);i=np.arange(nu);j=(i+1)%nu
    for V,z in((np.r_[p[:nu],q[:nu]],-1),(np.r_[p[-nu:],q[nu:]],1)):b.add(V,facing(V,np.c_[i,j,nu+j,nu+i],('dir',0,0,z)),GO)
    o=b.out('C_Crown','Gold',h.k);o.data.materials[0]=gold();out.append(o)
    # ---- the two serpents, rearing towards the centre piece
    b=Bunch();e=Bunch();S=np.array([(66,372,1,1.5),(63,380,2,2.6),(58.5,379,3,3.6),(57.5,370,4,4.6),(61,363,5,5.4),(58,354,6,6.2),(50,350,7,7.),(42,351,8,7.6),(36.5,356,9,8.),(30.5,365,10,8.),(28.2,377,11,7.8),(31,389,12,7.6),(35,400,13,8.2),(36,412,14,9.4),(33.5,423,15,8.6),(30,428,16,7.)],float);cv=line(S);t=np.linspace(0,1,260);c=cv(t);n=len(t)
    for sg in(1,-1):
        P=K.at(c[:,0]*sg,c[:,1],c[:,2]*U*.72);rr=c[:,3]*U;d,s_,u_=frames(P,False,(0,-1,0));N_=unit((P-np.array([0,K.cy,0]))*[1,1,0]);k=28;an=2*pi*np.arange(k)/k;sd=np.cross(d,N_);hood=1+.42*np.exp(-((t-.855)/.045)**2)
        ring=[];col=[]
        for i in range(k):
            f_=np.cos(an[i]);g_=np.sin(an[i]);row=t*62;sc=np.abs(np.sin((an[i]*4+pi*(np.floor(row)%2)/2)))*np.sin(pi*(row%1));m=np.where(g_>-.2,sc,.5+.5*np.sin(t*62*2*pi));R=rr*(1+.09*m);ring.append(P+sd*(f_*R*hood)[:,None]+N_*(g_*R*(1-.25*(hood-1)))[:,None]);col.append(goldcol(.30+.55*m))
        V=np.stack(ring,1).reshape(-1,3);f=gridf(k,n-1,True);ax_=np.repeat(P[:-1],k,0);nr=np.cross(V[f[:,2]]-V[f[:,0]],V[f[:,3]]-V[f[:,1]]);f=f if (nr*(V[f].mean(1)-ax_)).sum()>0 else f[:,::-1];b.add(V,f,np.stack(col,1).reshape(-1,3))
        hd=P[-1];dh=unit(d[-1]*.75+np.array([-sg*.5,-.25,-.25]));bb=np.c_[unit(np.cross(dh,N_[-1])),dh,N_[-1]];v,f=ball(36,24);x=v[:,1];sh=np.c_[v[:,0]*(7.6-2.6*ss(-.2,1,x)),x*12.5+6,v[:,2]*(5.6-2.2*ss(-.1,1,x))]*U;b.add(hd+sh@bb.T,[facing(hd+sh@bb.T,q,hd+bb@np.array([0,6*U,0])) for q in f],goldcol(.62+.25*v[:,2]))
        for q in(1,-1):v,f=ball(14,10);b_=hd+bb@(np.array([q*4.6,8.5,3.2])*U);e.add(b_+v*1.55*U,f,RB*.6)
        tg=[hd+bb@(np.array(z,float)*U) for z in((0,17,0),(0,21,0),(1.5,25,1.),(2.6,27,1.6))];tube(b,line(tg)(np.linspace(0,1,10)),np.linspace(.9,.4,10)*U,6,LI)
    o=b.out('C_Serpents','Gold',h.k);o.data.materials[0]=gold();out.append(o)
    # ---- rubies
    b=e
    for X,Y,A_,B_ in STONES:
        p=K.at([np.degrees(X/RAD)],[Y],.0016)[0];q=K.at([np.degrees(X/RAD)],[Y+3.],.0016)[0];u=unit(q-p);s_=np.array([1.,0,0]);n_=np.cross(s_,u);v,f=ball(48,30);V=p+(v[:,:1]*s_*A_+v[:,1:2]*n_*min(A_,B_)*.60+v[:,2:]*u*B_)*U;b.add(V,[facing(V,k,p) for k in f],mix(RB*.35,RB*1.7,ss(-.7,.9,-v[:,2]*.8+.4*v[:,0])))
    out.append(b.out('C_Rubies','Gem',h.k));return out

def tuck(h,K,gap=6.):
    """hair near the band lies under it; K.free keeps the hair as it falls without the crown"""
    K.free={};K.tight={}
    for o in D.objects:
        if not o.name.startswith('H_Hair'):continue
        p=co(o);d=p-[0,K.cy,0];r=np.hypot(d[:,0],d[:,1]);a=np.degrees(np.arctan2(d[:,0],-d[:,1]));H=(p[:,2]-K.z0)/K.U;w=np.abs(a);B,T=lay(w,*BOT),np.minimum(lay(w,*TOP),lay(w,*BOT)+62);e=np.maximum(np.maximum(B-H,H-T),0);k=ss(26,2,e);lim=lay(a,K.A,K.R)-gap*K.U;over=np.maximum(r-lim,0)*k;p[:,:2]-=d[:,:2]/np.maximum(r,1e-6)[:,None]*over[:,None];K.free[o.name]=co(o);K.tight[o.name]=p.copy();put(o,p)
