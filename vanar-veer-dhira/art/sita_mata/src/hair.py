# hair.py: long wavy hair with a centre parting. A dark underlayer, then many thin locks on cards with a strand picture (alpha), then loose hairs.
# The same cards go into the game: about 9,000 triangles, one 1024 picture.
import numpy as np
from parts import *
from human import *
import look
from shapes import Bunch,gridf,grid_uv,facing,line,tube
from mathutils import Vector
from mathutils.bvhtree import BVHTree
pi=np.pi;lay=np.interp
DARK,MID,SHINE=hexc('#0b0605'),hexc('#24140d'),hexc('#5f402e')
C0=np.array([0,250.,130.]) # middle of the skull, sheet units
# ---------------------------------------------------------------- the strand picture: 4 columns, dense lock, open lock, thin strands, single hairs. top = root
def strand_picture(N=1024,seed=4):
    r=np.random.default_rng(seed);W=N//4;rgb=np.zeros((N,N,3),np.float32);al=np.zeros((N,N),np.float32);y=np.arange(N);v=y/(N-1);col=np.arange(W)
    rgb[:]=MID
    for k,(n,w0,w1,spread,short,fade) in enumerate(((330,1.3,3.0,.46,.45,.0),(120,1.1,2.6,.44,.55,.03),(34,.9,1.9,.40,.6,.05),(7,.8,1.3,.30,.35,.05))):
        A=np.zeros((N,W),np.float32);Cc=np.zeros((N,W,3),np.float32)+MID
        for i in range(n):
            x0=.5+spread*np.clip(r.normal(0,.55),-1,1)*(1 if k else 1.0);end=1-short*r.random()**1.6*(.35+.65*abs(x0-.5)/.5);tp=.5+(x0-.5)*(1-.55*v**2)+.018*np.sin(v*r.uniform(4,11)+r.uniform(0,6.3))*(1+k*.6)+(.05*r.normal()*v**2);w=r.uniform(w0,w1)*(1-.65*ss(.45*end,end,v))*np.where(v<end,1,0);st=r.uniform(0,.02+fade);w=w*ss(st*.3,st+.02,v)
            d=np.abs(col[None]-(tp*W)[:,None]);a=np.clip(w[:,None]*.5+.5-d,0,1)*np.minimum(1,w)[:,None];sh=r.beta(1.6,3.2);c=mix(mix(DARK,MID,np.full(1,min(1,sh*2)))[0],SHINE,np.full(1,max(0,sh*1.5-.45)))[0]*(1+.10*np.sin(v*9+i))[:,None]
            Cc=Cc*(1-a[:,:,None])+c[:,None]*a[:,:,None];A=1-(1-A)*(1-a)
        s=slice(k*W,(k+1)*W);rgb[:,s]=Cc;al[:,s]=A
    return rgb,al
def card_material():
    if 'K_Cards' in D.materials:return D.materials['K_Cards']
    rgb,al=strand_picture();N=len(al);im=D.images.new('SitaHair',N,N,alpha=True);im.alpha_mode='CHANNEL_PACKED';lin=np.clip(rgb,0,1);s=np.where(lin<.0031308,lin*12.92,1.055*lin**(1/2.4)-.055);im.pixels.foreach_set(np.dstack([s,al])[::-1].astype(np.float32).ravel());im.update();im.pack()
    m=D.materials.new('K_Cards');m.use_nodes=True;t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');i=t.nodes.new('ShaderNodeTexImage');i.image=im;a=t.nodes.new('ShaderNodeVertexColor');a.layer_name='Color';x=t.nodes.new('ShaderNodeVectorMath');x.operation='MULTIPLY';t.links.new(i.outputs['Color'],x.inputs[0]);t.links.new(a.outputs['Color'],x.inputs[1]);t.links.new(x.outputs[0],b.inputs['Base Color']);y=t.nodes.new('ShaderNodeMath');y.operation='MULTIPLY';t.links.new(i.outputs['Alpha'],y.inputs[0]);t.links.new(a.outputs['Alpha'],y.inputs[1]);t.links.new(y.outputs[0],b.inputs['Alpha']);b.inputs['Roughness'].default_value=.50;b.inputs['Specular IOR Level'].default_value=.34;b.inputs['Specular Tint'].default_value=(1,.80,.62,1)
    u=t.nodes.new('ShaderNodeBump');u.inputs['Strength'].default_value=.5;u.inputs['Distance'].default_value=.0012;t.links.new(i.outputs['Color'],u.inputs['Height']);t.links.new(u.outputs[0],b.inputs['Normal']);return m
class Cards:
    def __init__(s):s.V=[];s.F=[];s.T=[];s.C=[];s.n=0
    def add(s,p,nrm,width,kind,tint=1.,na=2,bow=.22,alpha=1.,flip=False,v0=0.,v1=1.):
        """p: points root to tip, nrm: which way the card looks, width: per point"""
        n=len(p);d=unit(np.gradient(p,axis=0));sd=unit(np.cross(d,nrm));nr=np.cross(sd,d);a=np.linspace(-1,1,na+1);w=np.broadcast_to(width,(n,))*.5
        v=p[:,None]+sd[:,None]*(a[None]*w[:,None])[:,:,None]+nr[:,None]*((1-a[None]**2)*w[:,None]*bow*2)[:,:,None];s.V.append(v.reshape(-1,3));s.F.append(gridf(na,n-1,False)+s.n);u=(a*(-1 if flip else 1)*.47+.5+kind)/4;t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))];t=v0+(v1-v0)*t/t[-1];s.T.append(np.c_[np.tile(u,n),1-np.repeat(t,na+1)]);al=np.broadcast_to(alpha,(n,));s.C.append(np.c_[np.full((n*(na+1),3),1.)*np.asarray(tint),np.repeat(al,na+1)]);s.n+=n*(na+1)
    def out(s,name):
        v=np.concatenate(s.V);f=np.concatenate(s.F);o=raw(name,v,f)[0];uv=np.concatenate(s.T)[f.ravel()];o.data.uv_layers.new(name='UVMap').data.foreach_set('uv',uv.astype(np.float32).ravel());c=np.concatenate(s.C);paint(o,lambda *_:c);o.data.materials.append(card_material());o['cards']=1;log(name,len(f)*2,'triangles');return o
# ---------------------------------------------------------------- how the hair lies: s along (0 parting, 1 behind the ear), t across (0 at the forehead, 1 from the crown)
FRONT=np.array([(1.5,37),(12,35.5),(26,31),(41,18.5),(54,6),(68,5),(84,8),(100,8)],float)
BACK=np.array([(4,93),(50,78),(80,58),(97,38),(108,20),(114,8),(117,0),(118,-8)],float)
class Flow:
    def __init__(s,h):
        s.h=h;s.z0,s.U,s.Y0=h.chin;px=units_of(h,h.P);b=base();f=b.B[b.isl=='head'];s.skull=BVHTree.FromPolygons([tuple(q) for q in px],[tuple(int(i) for i in q) for q in f]);s.fr=line(FRONT);s.bk=line(BACK);s.solid=[]
        for n in('H_Blouse','H_Sari','H_Body'):
            o=D.objects.get(n)
            if o:s.solid.append((BVHTree.FromPolygons([tuple(q) for q in units_of(h,co(o))],[tuple(p.vertices) for p in o.data.polygons]),9.))
        q=px.copy();s.solid.append((BVHTree.FromPolygons([tuple(q_) for q_ in q],[tuple(int(i) for i in q_) for q_ in b.B[(b.isl=='head')|(b.isl=='body')]]),4.))
    def world(s,p):p=np.asarray(p,float);return np.c_[p[:,0]*s.U,s.Y0+p[:,2]*s.U,s.z0+p[:,1]*s.U]
    def dirs(s,sv,t):a,e=np.radians(s.fr(sv)*(1-t)[:,None]+s.bk(sv)*t[:,None]).T;return np.c_[np.sin(a)*np.cos(e),np.sin(e),-np.cos(a)*np.cos(e)]
    def on(s,d):
        out=np.zeros((len(d),3))
        for i,q in enumerate(d):x=s.skull.ray_cast(Vector(C0+q*420),Vector(-q))[0];out[i]=np.array(x) if x else C0+q*150
        return out
    def lift(s,sv,t):
        """height of the hair above the skin: flat at the parting and at the hair line, full over the temple and the ear"""
        a=lay(sv,(0,.05,.14,.28,.5,.7,1),(2,10,24,37,42,43,40));edge=lay(t,(0,.05,.14,.3,1),(.34,.66,.92,1.,.74));return a*edge
    def sweep(s,sv,t,sg,up=0.):
        sv=np.asarray(sv,float);t=np.broadcast_to(np.asarray(t,float),sv.shape);t=np.clip(t+.030*np.sin(sv*8.5+t*5+(sg>0))*ss(.1,.35,sv)*ss(.0,.12,t),-.05,1.02);d=s.dirs(sv,t);up=up+3.*np.sin(sv*13+t*6)*ss(.2,.4,sv);p=s.on(d)+d*(s.lift(sv,t)+up)[:,None];return p*[sg,1,1],d*[sg,1,1]
    def clear(s,p,gap=0.):
        """keep the points outside skin and cloth"""
        p=p.copy()
        for bv,g in s.solid:
            for i,q in enumerate(p):
                c,n,k,d=bv.find_nearest(Vector(q),60)
                if c is None:continue
                e=(np.array(q)-np.array(c))@np.array(n)
                if e<g+gap:p[i]=q+np.array(n)*(g+gap-e)*[.6,.5,1.]
        return p
AX={('R','front'):[(180,196,284),(188,120,282),(182,40,204),(166,-40,120),(190,-120,66),(196,-200,34),(186,-290,14),(178,-370,8),(166,-450,0)],
    ('L','front'):[(180,196,288),(184,112,286),(156,40,206),(126,-30,122),(134,-95,84),(146,-150,54),(150,-190,40)],
    ('L','back'):[(182,196,292),(184,112,290),(170,40,250),(172,-40,246),(180,-120,282),(176,-230,312),(166,-390,330)],
    ('R','back'):[(182,196,292),(184,112,290),(170,40,250),(164,-40,250),(170,-120,284),(164,-230,312),(150,-390,330)]}
def fallpath(F,sg,which,t,ps,rad,seed,n=22,length=1.,wave=1.):
    """a lock from the gathering place behind the ear down along its axis; ps: place round the bundle (degrees), rad: 0 middle, 1 outside"""
    r=np.random.default_rng(seed);ax=line(AX[('L' if sg>0 else 'R',which)]);u=np.linspace(0,length,n);c=ax(u);A=np.radians(ps);wx=lay(u,(0,.2,.45,.7,1),(30,40,48,46,24))*(.8 if which=='front' and sg>0 else 1);wd=lay(u,(0,.2,.45,.7,1),(34,30,26,16,8));ph=u*(21. if sg<0 or which=='back' else 11)+.35*np.cos(A)+r.uniform(-.18,.18);am=wave*ss(.04,.35,u)*(21+6*r.random());o=np.c_[np.cos(A)*wx*rad+am*np.sin(ph),4*np.sin(ph*.5),-np.sin(A)*wd*rad+am*.55*np.cos(ph)];nr=np.c_[np.cos(A)+0*u,0*u,-np.sin(A)*1.3+0*u];return (c+o)*[sg,1,1],unit(nr*[sg,1,1])
def whole(F,sg,which,t,ps,rad,seed,up=0.,n=36,length=1.,s0=0.,wave=1.):
    """parting -> temple -> over the ear -> down, in one line"""
    sv=np.linspace(s0,.88,15);a,na=F.sweep(sv,t,sg,up);b,nb=fallpath(F,sg,which,t,ps,rad,seed,30,length,wave);b,nb=b[3:],nb[3:];p=np.r_[a,b];nn=np.r_[na,nb];q=p.copy()
    for _ in range(3):q[12:21]=(q[11:20]+2*q[12:21]+q[13:22])/4;nn[1:-1]=unit(nn[:-2]+2*nn[1:-1]+nn[2:])
    d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))];x=np.linspace(0,d[-1],n);f=lambda y:np.c_[tuple(np.interp(x,d,y[:,k]) for k in range(3))];q=f(q);nn=unit(f(nn));k=q[:,1]<150
    q0=q.copy()
    for _ in range(3): # soften only the push away from the body, so the waves stay
        q[k]=F.clear(q[k],up*.5);e=q-q0
        for _ in range(3):e[1:-1]=(e[:-2]+2*e[1:-1]+e[2:])/4
        q=q0+e
    q[k]=F.clear(q[k],up*.5)
    return q,nn
def wear(h,part):
    F=Flow(h);r=np.random.default_rng(7);W=F.world;dn=lambda n:np.c_[n[:,0],n[:,2],n[:,1]] # sheet units -> world directions
    # ---- underlayer: closed dark hair with soft grooves
    def mass(b,fine):
        for sg in(1,-1):
            nu,nv=(90,120) if fine else (10,9);t,sv=grid_uv(nu,nv,False);p,d=F.sweep(sv,t,sg,-5.);g=.5+.5*np.sin(t*62+3*np.sin(sv*5+t*9));g2=.5+.5*np.sin(t*171+4*np.sin(t*13)+sv*3);p=p+d*((3.2*g+1.2*g2)*ss(0,.12,sv))[:,None]*fine;c=mix(DARK,MID,.25+.6*g*g2);b.add(W(p),facing(W(p),gridf(nu,nv,False),W(C0[None])[0]),np.c_[c,t*9])
        nu,nv=(120,110) if fine else (12,8);u,v=grid_uv(nu,nv,False);an=np.radians(88+(272-88)*u);v0=v;v=np.minimum(v0/.55,1);el=np.radians(lay(v,(0,.35,.7,1),(92,48,8,-14)));d=np.c_[np.sin(an)*np.cos(el),np.sin(el),-np.cos(an)*np.cos(el)];g=.5+.5*np.sin(u*80+2*np.sin(v*5));p=F.on(d)+d*(lay(v,(0,.3,1),(7,22,30))*lay(np.abs(u-.5),(0,.36,.5),(1,1,.45))+2.5*g*fine)[:,None];dr=ss(0,1,(v0-.55)/.45)**.9*0+np.clip((v0-.55)/.45,0,1);p[:,1]-=dr*330;p[:,0]*=1-.30*ss(0,.3,dr);p[:,2]=np.maximum(p[:,2],np.where(v0>.5,150+80*ss(.5,.62,v0),-999));p[:,2]=p[:,2]+dr*40+6*np.sin(dr*12+u*9)*dr;b.add(W(p),facing(W(p),gridf(nu,nv,False),W(C0[None])[0]),np.c_[mix(DARK,MID,.3+.5*g),u*9])
        for sg,wh,n,rr in((-1,'front',5,.45),(1,'back',5,.55),(-1,'back',4,.55)):
            for j in range(n):
                q,nn=fallpath(F,sg,wh,.5,360*j/n+20,rr,40+j,30,.66)
                for _ in range(3):q=F.clear(q,6.);q[1:-1]=(q[:-2]+2*q[1:-1]+q[2:])/4;m=40 if fine else 6;tt=np.linspace(0,1,30);R=lay(tt,(0,.15,.5,.8,1),(9,20,18,8,.2));a_=np.linspace(0,2*pi,m,endpoint=False);RR=R[:,None]*(1+.10*np.sin(a_*7+j)+.05*np.sin(a_*15+tt[:,None]*5));tube(b,W(q),RR*F.U,m,lambda t_,a__:np.dstack([*np.moveaxis(mix(DARK,MID,.2+.4*(.5+.5*np.sin(a__*7+j))),2,0),a__+0*t_]),up=(0,-1,0),flat=.6)
    o=part('Hair','Hair',mass);next(n for n in o.data.materials[0].node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=.85
    next(n for n in o.data.materials[0].node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Specular IOR Level'].default_value=.12
    # ---- locks on cards
    K=Cards()
    def add(q,nn,wd,kind,**k):
        K.add(W(q),dn(nn),np.asarray(wd)*F.U,kind,flip=r.random()<.5,**k)
    for sg in(1,-1):
        groups=(('front',20,.9),('back',9,1.)) if sg<0 else (('back',18,1.),)
        for wh,n,ln in groups:
            for j in range(n):
                for layer,(kind,wd,up) in enumerate(((0,30,2.),(1,28,7.),(2,32,10.))):
                    if layer==2 and j%2:continue
                    t=np.clip((j+.5)/n+r.uniform(-.03,.03)+.02*layer,.01,.98);t=t**1.15;q,nn=whole(F,sg,wh,t,r.uniform(-40,220) if layer else 360*j/n,.75+.35*layer*.5+r.uniform(-.1,.2),100*j+layer+(7 if sg>0 else 0),up+r.uniform(-1,1.5),length=ln*r.uniform(.72,1.),n=38);x=np.linspace(0,1,38);w=wd*lay(x,(0,.08,.3,.5,.8,1),(.55,.9,1.,1.08,.85,.25))*r.uniform(.85,1.15);add(q,nn,w,kind,tint=r.uniform(.6,1.5)*np.array([1,.97,.94]),bow=.36)
        # shorter locks that keep the sweep over temple and ear full
        for j in range(26):
            t=((j+.5)/26)**1.2;x=np.linspace(0,1,16);sv=lay(x,(0,1),(r.uniform(0,.05),r.uniform(.75,.90)));p,d=F.sweep(sv,t+.02*np.sin(x*5+j),sg,r.uniform(1,10));add(p,d,26*lay(x,(0,.15,1),(.5,1,1.)),int(r.integers(0,2)),tint=r.uniform(.55,1.6),v1=.8,bow=.40)
        # hair line: short fine hairs that grow out of the skin into the sweep
        for j in range(30):
            s0=lay(j/29,(0,1),(.02,.80))+r.uniform(-.01,.01);x=np.linspace(0,1,9);p,d=F.sweep(np.clip(s0+x*.20,0,1),lay(x,(0,.3,1),(-.035,.0,.09)),sg);e=F.on(d*[sg,1,1])*[sg,1,1];k=ss(0,.6,x)[:,None];p=(e+d*1.0)*(1-k)+(p+d*3)*k;add(p,d,24*lay(x,(0,1),(.8,1.)),2,tint=1.0,alpha=lay(x,(0,.25,1),(.0,.8,1.)))
        # the edge itself stays light: open strands that wander over the hair line
        for j in range(16):
            x=np.linspace(0,1,16);sv=lay(x,(0,1),(r.uniform(.03,.35),r.uniform(.6,.95)));p,d=F.sweep(sv,r.uniform(-.05,.05)+.05*np.sin(x*6+j)*r.uniform(-1,1),sg,r.uniform(-4,5));add(p,d,26*lay(x,(0,.2,1),(.5,1,.8)),2 if j%3 else 3,tint=r.uniform(.8,1.5),alpha=lay(x,(0,.15,1),(0,1,1)))
    K.out('H_HairCards')
    # ---- loose hairs at the temple and in front of the ear, thin as threads
    def loose(b,fine):
        for sg in(1,-1):
            for j,(ps,m) in enumerate((([(96,320,2),(118,292,8),(138,262,26),(146,232,44),(144,206,56),(148,184,58)],5),([(108,304,6),(134,276,18),(153,240,36),(164,206,48),(163,172,56),(172,140,56),(168,112,60),(176,88,64)],6),([(120,286,20),(140,256,44),(150,222,72),(147,190,86),(154,160,94),(150,132,100),(156,108,104)],5),([(84,330,-6),(110,312,-2),(136,288,10),(155,260,28),(163,232,42),(160,206,50)],4),([(20,366,-44),(48,362,-36),(78,346,-20),(100,322,0),(116,298,14)],4),([(40,364,-40),(70,346,-24),(92,322,-6),(104,300,4),(112,284,12)],3))):
                for i in range(m):
                    x=np.linspace(0,1,34);e=r.uniform(.72,1.);q=line(np.array(ps,float)+r.normal(0,1.6,(len(ps),3)))(x*e);q[:,0]+=4.5*np.sin(x*8+j+i*.25)*x;q[:,2]+=3*np.cos(x*7+i*.3)*x;q=q*[sg,1,1];e=F.clear(q,-3.2)-q
                    for _ in range(10):e[1:-1]=(e[:-2]+2*e[1:-1]+e[2:])/4
                    q=q+e*1.1;tube(b,W(q),np.interp(x,(0,.1,.6,1),(.25,.55,.45,.08))*F.U,3,mix(MID,SHINE,np.full(1,r.uniform(0,.6)))[0],cap=False)
    part('LooseHair','Paint',loose)
    # ---- sindoor in the parting
    def red(b,fine):
        u,v=grid_uv(16,90,False);x=u*2-1;e=np.radians(lay(v,(0,1),(36.5,66)));d=np.c_[0*e,np.sin(e),-np.cos(e)];w=lay(v,(0,.06,.5,1),(5.,11.,8.,5.))*(1+.12*np.sin(v*70)+.08*np.sin(v*171));p=F.on(d)+d*(3.2+1.5*x*x)[:,None];p[:,0]=x*w;b.add(W(p),facing(W(p),gridf(16,90,False),W(C0[None])[0]),mix(hexc('#b3161a'),hexc('#7a0d12'),np.abs(x)**2))
    part('Sindoor','Paint',red);return F
