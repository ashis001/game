# hair.py: Lakshman ji's dark wavy hair: combed back under the crown into a top knot tied with a plait and a gold cord, the rest falls in layers to the shoulders.
# A shell on the scalp carries many thin cards: curved strips with fine painted strands and see-through edges (the usual way for games). Every card is one row of quads
import numpy as np
from parts import *
from human import mix,unit,surface_normals,hairline,strandlines,flatface,base,raw,subdiv,resample
from shapes import *
VALLEY,STRAND,SHINE=(hexc(c) for c in('#0b0605','#2a1a12','#7a5a42'))
def strand_picture(n=1024,cols=8,seed=4):
    """8 columns of painted strands: 0-3 dense, 4-5 loose, 6-7 single hairs. Brightness in RGB, cover in A"""
    r=np.random.default_rng(seed);im=np.zeros((n,n,2),np.float32);w=n//cols;y=np.linspace(0,1,n);xs=np.arange(w)+.5
    for c in range(cols):
        cnt=(120,110,100,95,46,36,9,6)[c];B=np.zeros((n,w));Al=np.zeros((n,w))
        for k in range(cnt):
            x0=r.uniform(.07,.93);x0=.5+(x0-.5)*(1 if c<4 else .92);tip=.5+(x0-.5)*r.uniform(.25,.95)+r.normal(0,.05);L=r.uniform(.50,1.) if c<4 else r.uniform(.55,1.);s0=r.uniform(-.02,.05);cx=(x0+(tip-x0)*y**1.6+r.uniform(.004,.022)*np.sin(y*r.uniform(5,15)+r.uniform(0,6.3)))*w;wd=r.uniform(.8,2.1)*(1.05 if c<6 else .75);thin=np.clip((L-y)/.22,0,1)**.6*np.clip((y-s0)/.05,0,1);cov=np.clip(wd*thin[:,None]-np.abs(xs[None]-cx[:,None])+.5,0,1);br=r.uniform(.18,1.)*(.8+.2*np.sin(y*r.uniform(3,9)+r.uniform(0,6)));sh=1-.45*(np.abs(xs[None]-cx[:,None])/(wd+.3)).clip(0,1);B=B*(1-cov)+br[:,None]*sh*cov;Al=np.maximum(Al,cov)
        if c<4:edge=np.minimum(xs/w,1-xs/w)*2;fill=np.clip(edge*3.2-.35-3.2*np.clip(y-.42,0,1)[:,None],0,1)*np.clip(y/.06,0,1)[:,None];B=np.where(Al<.2,B*Al/.2,B);Al=np.maximum(Al,fill*.96)
        im[:,c*w:(c+1)*w,0]=B;im[:,c*w:(c+1)*w,1]=Al
    a=np.dstack([im[:,:,0]]*3+[im[:,:,1]]).astype(np.float32);i=D.images.new('LakStrands',n,n,alpha=True);i.colorspace_settings.name='Non-Color';i.alpha_mode='CHANNEL_PACKED';i.pixels.foreach_set(a.ravel());i.update();i.pack();return i
def card_material():
    m=D.materials.new('LakHair');m.use_nodes=True;t=m.node_tree;N=t.nodes.new;L=t.links.new;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');u=N('ShaderNodeUVMap');u.uv_map='UVMap';i=N('ShaderNodeTexImage');i.image=strand_picture();L(u.outputs[0],i.inputs[0]);a=N('ShaderNodeVertexColor');a.layer_name='Color'
    r=N('ShaderNodeValToRGB');e=r.color_ramp.elements;e[0].position=.02;e[0].color=(*VALLEY,1);e[1].position=1;e[1].color=(*SHINE,1);q=e.new(.55);q.color=(*STRAND,1);L(i.outputs['Color'],r.inputs[0]);s=N('ShaderNodeVectorMath');s.operation='MULTIPLY';L(r.outputs[0],s.inputs[0]);L(a.outputs['Color'],s.inputs[1]);L(s.outputs[0],b.inputs['Base Color']);L(i.outputs['Alpha'],b.inputs['Alpha'])
    bp=N('ShaderNodeBump');bp.inputs['Strength'].default_value=.55;bp.inputs['Distance'].default_value=.0008;L(i.outputs['Color'],bp.inputs['Height']);L(bp.outputs[0],b.inputs['Normal']);b.inputs['Roughness'].default_value=.42;b.inputs['Specular IOR Level'].default_value=.5;b.inputs['Specular Tint'].default_value=(1,.78,.58,1);b.inputs['Sheen Weight'].default_value=.12;b.inputs['Sheen Tint'].default_value=(.55,.38,.26,1);b.inputs['Sheen Roughness'].default_value=.45;return m
class Cards:
    def __init__(s):s.v=[];s.f=[];s.uv=[];s.c=[];s.n=0
    def add(s,P,out,width,col,tone=1.,bow=.22,roll=0.,taper=(.75,1.,.9,.45)):
        """P: points along the card; out: direction away from the head at each point; width in metres"""
        P=np.asarray(P,float);n=len(P);t=np.linspace(0,1,n);d=unit(np.gradient(P,axis=0));out=np.broadcast_to(out,P.shape);out=unit(out-d*(out*d).sum(1)[:,None]);sd=np.cross(d,out);c_,s_=np.cos(roll),np.sin(roll);o2=out*c_+sd*s_;sd=sd*c_-out*s_;w=np.interp(t,np.linspace(0,1,len(taper)),taper)*width/2
        for j,x in enumerate((-1,0,1)):s.v.append(P+sd*(x*w)[:,None]+o2*((1-abs(x))*bow*w*2)[:,None])
        u0=(col+.03)/8;u1=(col+.97)/8
        for x in(u0,(u0+u1)/2,u1):s.uv.append(np.c_[0*t+x,.004+.992*t])
        s.c.append(np.repeat((np.ones(3)*tone)[None],3*n,0));i=np.arange(n-1);k=s.n
        for j in(0,1):s.f.append(np.c_[k+j*n+i,k+(j+1)*n+i,k+(j+1)*n+i+1,k+j*n+i+1])
        s.n+=3*n
    def out(s,name,mat):
        v=np.concatenate(s.v);f=np.concatenate(s.f);uv=np.concatenate(s.uv);c=np.concatenate(s.c);o=raw(name,v,f)[0];paint(o,lambda *_:c);o.data.materials.append(mat);l=o.data.uv_layers.new(name='UVMap').data;l.foreach_set('uv',uv[f.ravel()].astype(np.float32).ravel());log(name,'cards',len(s.v)//3,'triangles',2*len(f));return o
class Frame:
    def __init__(s,h):
        s.h=h;s.c0,s.U,s.Y0=h.chin;s.K=Skin(h)
    def V(s,p):p=np.atleast_2d(np.asarray(p,float));return np.c_[p[:,0]*s.U,s.Y0+p[:,2]*s.U,s.c0+p[:,1]*s.U]
KNOT=np.array([-34.,464,250]);AX=unit(np.array([-.10,.90,.40])) # foot of the top knot and the way it points: (X,H,D)
def wear(h):
    B=base();fr=Frame(h);U=fr.U;V=fr.V;K=fr.K;rng=np.random.default_rng(7);out=[];mat=card_material()
    # ---------------------------------------------------------------- shell on the scalp
    def edge(p,q):
        x=np.stack([-.070-q[:,1],q[:,1]+.021,q[:,2]-.743,.672-q[:,2]]);d=np.where(x.max(0)>0,np.sqrt((np.maximum(x,0)**2).sum(0)),np.maximum(x.max(0),-.004));k=ss(.050,.066,np.abs(q[:,0]));e=hairline(flatface(h,p,q),.800);return e*(1-k)+np.minimum(e,d*.75)*k
    S=h.k;thick=lambda e:S*(.0190*ss(.004,.070,e)+.0016*ss(.0,.010,e)-.0022*(1-ss(-.001,.0045,e)))
    hd=B.isl=='head';e0=edge(h.P,h.n0);f=B.B[hd&(e0[B.B].max(1)>-.002)];(p,q),f=subdiv([h.V,B.V],f,3);n=surface_normals(p,f);e=edge(p,q);hh=(p[:,2]-fr.c0)/U;full=lambda n:1+1.6*np.abs(n[:,0])**1.3*(1-.9*ss(300,410,hh))+.55*ss(.5,1,n[:,2])-.5*ss(.1,.9,n[:,1]);p=p+n*(thick(e)*full(n))[:,None]
    kp=V(KNOT)[0];d=unit(p-(kp*[1,1,1]-[0,.03,.16]));a=np.arctan2(p[:,0]-kp[0],-(p[:,1]-kp[1]));g=.5+.5*np.sin(a*70+2*np.sin(a*17));g2=.5+.5*np.sin(a*190+3*np.sin(a*31));p=p+n*(S*.0010*g*ss(.004,.02,e))[:,None];c=mix(mix(VALLEY,STRAND,.8*g),SHINE,.25*g2*g)
    o,u=raw('H_Hair',p,f[e[f].max(1)>.0006]);cc=np.c_[c,a*9][u];paint(o,lambda *_:cc,'Hair',h.k);next(n for n in o.data.materials[0].node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=.75;out.append(o)
    T=BVHTree.FromPolygons(co(o).tolist(),[tuple(q.vertices) for q in o.data.polygons]);cen=V((0,250,165))[0]
    def cast(dr):
        o_=[]
        for v in dr:
            r=T.ray_cast(Vector(cen+v*.4),Vector(-v),.4);r2=K.t.ray_cast(Vector(cen+v*.4),Vector(-v),.4);o_.append(max([np.linalg.norm(np.array(x[0])-cen) for x in(r,r2) if x[0]] or [np.nan]))
        o_=np.array(o_);k=np.isnan(o_);o_[k]=np.interp(np.nonzero(k)[0],np.nonzero(~k)[0],o_[~k]) if (~k).any() else .1;return o_
    # ---------------------------------------------------------------- combed hair: from the hair line up to the knot
    A=Cards();kd=unit(V(KNOT)[0]-cen);pe=units=None;fl=flatface(h,h.P,h.n0);ln=np.nonzero(B.on(['head'])&(np.abs(e0)<.0032)&(h.P[:,2]>fr.c0+215*U))[0];an=np.arctan2(h.P[ln,0]-cen[0],-(h.P[ln,1]-cen[1]));od=np.argsort(an);L0=h.P[ln[od]];an=an[od]
    def start(x):return np.array([np.interp(x,an,L0[:,i]) for i in range(3)])
    def bandpt(x):d=np.array([np.sin(x),-np.cos(x),0]);o_=cen*[1,1,0]+[0,0,fr.c0+272*U];r=T.ray_cast(Vector(o_+d*.4),Vector(-d),.4)[0];return np.array(r) if r else o_+d*.09
    lim=np.degrees(an.max())-3
    for lay_,cnt,wd in((0,190,20),(1,150,15),(2,70,9)):
        for i in range(cnt):
            x=np.radians(np.clip((i+.5+rng.uniform(-.4,.4))/cnt*2-1,-1,1)*178);p0=start(x) if abs(np.degrees(x))<min(lim,92) else bandpt(x);p0=p0+[0,0,rng.uniform(-.001,.005+.020*(lay_==2))];d0=unit(p0-cen);t=np.linspace(0,1,13);w=np.arccos(np.clip(d0@kd,-1,1));sag=.10*np.sin(np.pi*t)*np.sign(x)*min(1,abs(x)/1.0);dr=unit((np.sin((1-t)*w)[:,None]*d0+np.sin(t*w)[:,None]*kd)/np.sin(w)+np.c_[sag,.6*np.abs(sag),-.9*np.abs(sag)]);r=cast(dr);r=np.convolve(np.r_[r[:1],r,r[-1:]],[.25,.5,.25],'valid')
            lift=S*(.0006+.0011*lay_+.0045*(lay_==2)*rng.uniform(0,1))*ss(0,.10,t)+S*.0022*rng.uniform(0,1)*np.sin(np.pi*t)**1.5*(1+lay_)-.0004*(1-ss(0,.05,t));P=cen+dr*(r+lift)[:,None];P=P+np.cross(dr,kd)*(S*.0022*np.sin(t*rng.uniform(4,7)+rng.uniform(0,6)))[:,None]
            A.add(P,dr,wd*U*rng.uniform(.8,1.2),int(rng.integers(0,4)) if lay_<2 else int(rng.integers(4,8)),rng.uniform(.7,1.25),.12,rng.uniform(-.10,.10),(1.,1.1,1.,.75))
    out.append(A.out('H_HairTop',mat))
    # ---------------------------------------------------------------- the long hair: guides on his left side, D backwards; mirrored with other random numbers
    G=np.array([ # u=0 beside the jaw ... u=1 middle of the back
     [(112,270,100),(136,262,150),(158,215,205),(163,130,206),(158,50,186),(166,-20,176),(172,-70,160)],
     [(120,268,140),(148,252,190),(172,200,232),(186,120,236),(188,40,226),(204,-35,222),(208,-85,210)],
     [(120,262,190),(142,246,245),(166,190,275),(182,110,290),(196,25,296),(222,-50,302),(232,-115,300)],
     [(80,262,262),(100,240,296),(122,180,318),(134,100,345),(146,10,366),(160,-70,388),(170,-140,398)],
     [(20,262,285),(30,238,318),(38,175,340),(44,90,362),(50,0,384),(56,-85,408),(60,-165,420)]],float)
    def guide(u):x=np.clip(u,0,1)*4;i=min(int(x),3);f_=x-i;return G[i]*(1-f_)+G[i+1]*f_
    C_=Cards()
    def long(sg,u,layer,ph,cnt,wd,amp,cut_=1.,flick=0.):
        """one lock: cards that share a wave"""
        g=guide(u).copy();c_=np.array([0,0,190.]);ot=unit((g-c_)*[1,0,1]);g=g+ot*np.array([0,3,9,11,14,18,20])[:,None]*(layer-.5)*1.5;g[4:]+=ot[4:]*np.array([.3,.7,1.2])[:,None]*flick
        cv=line(g);n=22;t=np.linspace(0,cut_,n);b0=cv(t);b0[:,0]*=sg;P0=V(b0);o0=unit((P0-V((0,0,190))[0])*[1,1,0]+[0,0,.02]);sd=unit(np.cross([0,0,1.],o0));kk=rng.uniform(14,16)
        cu=rng.normal(0,48);co_=rng.uniform(0,46)*(layer>0)
        for j in range(cnt):
            q=(j/(max(cnt-1,1))-.5)*2+rng.normal(0,.15);am=amp*ss(.16,.75,t)*(1+.25*rng.normal());sp=(1-.80*ss(.25,.95,t));w1=np.sin(t*kk+ph+.25*rng.normal()+.3*q);w2=np.cos(t*kk*.93+ph+.3*q);P=P0+sd*(q*wd*.62*sp*U+am*U*w1+cu*U*ss(.70,1.05,t)**1.5)[:,None]+o0*((rng.uniform(-3,6)+(1-q*q)*4)*U+.75*am*U*w2+co_*U*ss(.72,1.05,t)**1.5)[:,None];tt=ss(0,.25,t);P=K.lift(P,.0030+.004*rng.uniform(0,1)+.004*layer);P[1:-1]=(P[:-2]+2*P[1:-1]+P[2:])/4
            hot=rng.random();col=int(rng.integers(0,4)) if hot<.70 else int(rng.integers(4,6)) if hot<.90 else int(rng.integers(6,8));A_=wd*rng.uniform(.7,1.15)*U;C_.add(P,o0+sd*.35*w1[:,None],A_,col,rng.uniform(1.,2.3)*(1.25 if layer>.6 else .9),.16,rng.uniform(-.45,.45),(.8,1.,1.05,.8,.16))
    for sg in(1,-1):
        for layer,ks,wd,cnt in((0.,11,34,5),(.5,14,23,6),(1.,15,16,6)):
            for i in range(ks):u=(i+.5+rng.uniform(-.35,.35))/ks;long(sg,u,layer,u*7+layer*.8+rng.uniform(-.45,.45)+(0 if sg>0 else 1.7),cnt,wd,rng.uniform(32,46)*(.5+.55*layer),rng.uniform(.62,1.05) if layer else rng.uniform(.86,1.),rng.uniform(0,30)*(rng.random()<.45))
    out.append(C_.out('H_HairLong',mat))
    # ---------------------------------------------------------------- loose hairs: temples, nape, over the head
    L_=Cards()
    def wisp(pts,wd,col,amp=3.,tone=1.,gap=.0012,n=16):
        P=V(line(pts)(np.linspace(0,1,n)));t=np.linspace(0,1,n);P=P+np.c_[1+0*t,0*t,0*t]*(amp*U*np.sin(t*8+rng.uniform(0,6))*ss(.1,.8,t))[:,None];P=K.lift(P,gap)
        for _ in range(5):P[1:-1]=(P[:-2]+2*P[1:-1]+P[2:])/4
        L_.add(P,unit(P-cen),wd*U,col,tone,.25,rng.uniform(-.3,.3),(.8,1.,.9,.5))
    for sg in(1,-1):
        z=lambda *p:[(sg*x,H,Dp) for x,H,Dp in p]
        for k in range(5):q=rng.normal(0,2.6,3);wisp(z((92+k*3,366-k*5,34+k*3),(107+k*2+q[0],330-k*5,30+k*4),(112+k*2+q[1],296-k*6,40+k*4),(108+k*4+q[2],270-k*7+q[0]*3,34+k*8)),7-k*.6,int(6+k%2),1.6,1.)
        for k in range(8):q=rng.normal(0,3.,3);wisp(z((116+k*.8,292-k*3,70+k*5),(126+q[0],258,86+k*4),(131+q[1],222-k*3,98+k*3),(131+q[2],194-k*4+q[0]*5,112+k*2)),7,int((5,6,6,5,7,7,5,6,6)[k]),1.6,.9) # sideburn
        for k in range(46):f=rng.uniform(0,1);q=rng.normal(0,5,4);wisp(z((104+f*14,352-f*92,34+f*66),(136+q[0]*.5,330-f*76+q[0],84+f*46),(162+q[1]*.6,292-f*46+q[1],146+f*26),(172+q[2]*.6,232-f*16+q[2],202+f*10),(170+q[3],180,222)),26,int(rng.integers(0,5)),.8,.95+.3*rng.random(),np.interp(np.linspace(0,1,18),(0,.28,1),(.0002,.005,.008)),18) # over the top of the ear
        for k in range(16):u=rng.uniform(0,1);g=guide(u);q=rng.normal(0,9,(7,3));q[:2]=0;g=g+q+unit((g-[0,0,190])*[1,0,1])*np.array([0,2,10,18,26,44,66])[:,None]*rng.uniform(.4,1.15);wisp([(sg*x,H,Dp) for x,H,Dp in g],13,int(rng.integers(5,8)),7.,1.,.004,20)
    for k in range(34): # short hairs that stand off the combed hair
        x=rng.uniform(-1.5,1.5);d0=unit(np.array([np.sin(x)*.9,-np.cos(x)*.75,rng.uniform(.35,1.1)]));d1=unit(d0*(1-.5)+kd*.5+rng.normal(0,.10,3));t=np.linspace(0,1,9)[:,None];dr=unit(d0*(1-t)+d1*t);r=cast(dr);P=cen+dr*(r+S*rng.uniform(.004,.010)*np.sin(np.pi*np.clip(t[:,0]*.8+.05,0,1)))[:,None];L_.add(P,dr,8*U,int(rng.integers(6,8)),1.,.1,rng.uniform(-.5,.5))
    # ---------------------------------------------------------------- the top knot
    ax=unit(V(KNOT+AX)[0]-V(KNOT)[0]);bs=basis(ax,(0,-1,0));k0=V(KNOT)[0]-ax*14*U
    def prof(v):return np.interp(v,(0,.08,.2,.36,.52,.68,.82,.93,1),(56,63,75,83,84,75,55,31,4))*U,np.interp(v,(0,.08,.2,.36,.52,.68,.82,.93,1),(0,8,22,42,62,82,97,106,109))*U
    def at(a,v,g=0.):R,z=prof(v);sq=1+.05*np.cos(2*a+1);return k0+(np.c_[np.cos(a)*(R+g)*sq,np.sin(a)*(R+g)*.94,z+g*.6*ss(.6,1,v)])@bs.T
    b=Bunch()
    def fn(u_,v_):a=2*pi*u_;q=a+v_*3;g=.5+.5*np.sin(q*21+2*np.sin(q*5));return at(a,v_,-(5-1.5*g)*U),np.c_[mix(VALLEY,STRAND,g*.7),q]
    surf(b,fn,200,90,closed=True,out=k0+ax*60*U);out.append(b.out('H_Bun','Hair',h.k))
    M=Cards()
    for i in range(150):
        lay_=i%3;a0=rng.uniform(0,2*pi);turn=rng.uniform(1.4,3.2);v0=rng.uniform(.0,.35);v1=np.clip(v0+rng.uniform(.25,.85),0,.98);t=np.linspace(0,1,15);v=v0+(v1-v0)*ss(0,1,t)+.10*np.sin(np.pi*t)*rng.uniform(-1,1);v=np.clip(v,0,.985);a=a0+turn*t;g=(1.2+1.8*lay_+rng.uniform(0,4)*np.sin(np.pi*t))*U;P=at(a,v,g);M.add(P,P-(k0+ax*58*U),rng.uniform(17,26)*U,int(rng.integers(0,4)) if lay_<2 else int(rng.integers(3,6)),rng.uniform(.65,1.3),.15,rng.uniform(-.2,.2),(.7,1.,1.,.6))
    for i in range(22):a0=rng.uniform(0,2*pi);t=np.linspace(0,1,14);v=.35+.5*np.sin(np.pi*t*rng.uniform(.6,1));P=at(a0+rng.uniform(.8,1.9)*t,np.clip(v,0,.97),(2+rng.uniform(6,17)*np.sin(np.pi*t*.8))*U);M.add(P,P-(k0+ax*58*U),9*U,int(rng.integers(6,8)),1.,.1,rng.uniform(-.5,.5))
    out.append(M.out('H_BunHair',mat));out.append(L_.out('H_HairLoose',mat))
    # ---------------------------------------------------------------- plait and gold cord round the knot, two loose ends
    def plait(b,p,r,gold=None,step=2.9,up=(0,0,1),loop=False,taper=False):
        p=resample(p,int(np.linalg.norm(np.diff(p,axis=0),axis=1).sum()/r/.16),loop);n=len(p);d,s_,u_=frames(p,loop,up);L=np.linalg.norm(np.diff(p,axis=0),axis=1).mean()*n;tot=max(2,round(L/r/step));t=np.arange(n)/(n if loop else n-1);sc=(1-.35*ss(.5,1,t)) if taper else np.ones(n)
        for k in range(3):
            q=2*pi*(tot*t+k/3);c_=p+(s_*(np.sin(q)*.78)[:,None]+u_*(np.sin(2*q)*.36)[:,None])*(r*sc)[:,None]
            col=(lambda t_,a_:np.dstack([*np.moveaxis(mix(mix(VALLEY,STRAND,.5+.5*np.sin(a_*7+t_*160)),SHINE,.35*(np.sin(a_*13+t_*90)>.55)),2,0),a_])) if gold is None or k!=gold else (lambda t_,a_:mix(hexc('#33200f'),hexc('#74532c'),.5+.5*np.sin(a_*3+t_*tot*120)))
            tube(b,c_,r*.56*sc,14,col,loop=loop)
    b=Bunch();a=np.linspace(0,2*pi,160,endpoint=False)
    ring=lambda v,g,tl:k0+(np.c_[np.cos(a)*(prof(v)[0]+g*U)*1.03,np.sin(a)*(prof(v)[0]+g*U)*.96,prof(v)[1]+tl*U*np.sin(a+.6)])@bs.T
    plait(b,ring(.07,9,3),10.5*U,loop=True,up=ax);
    e1=[(-70,478,270),(-110,478,305),(-152,455,330),(-192,425,345),(-222,384,350),(-238,340,350)];e2=[(-55,466,310),(-95,450,350),(-132,412,376),(-160,366,388),(-186,322,394),(-214,284,396)]
    ends=[V(line(e)(np.linspace(0,1,60))) for e in(e1,e2)]
    for e in ends:plait(b,e[:52],7.2*U,2,taper=True)
    out.append(b.out('H_Plait','Hair',h.k))
    b=Bunch();gd=lambda t_,a_:mix(hexc('#6e4a1a'),hexc('#e0b45e'),.5+.5*np.sin(a_*2+t_*2*pi*46))
    for v_,g_,r_ in((.19,6,5.4),(.0,7,4.6)):
        c_=ring(v_,g_,4);tube(b,resample(c_,500,True),(r_*U*(1+.12*np.sin(np.arange(500)/500*2*pi*46)))[:,None]*np.ones(12),12,gd,loop=True,up=ax)
    for e in ends:c_=e[46:52];c_=c_[2:4];tube(b,np.linspace(c_[0],c_[-1],12),5.6*U*(1+.1*np.sin(np.arange(12)*2.)),14,hexc('#a87c3a'))
    out.append(b.out('H_Cord','Cloth',h.k));E=Cards()
    for e in ends:
        for i in range(14):q=e[50:];dr=unit(q[-1]-q[0])+rng.normal(0,.20,3);t=np.linspace(0,1,8)[:,None];P=q[2]+dr*t*rng.uniform(26,44)*U+np.array([0,.3,-1.])*t**2*10*U;E.add(P,rng.normal(0,1,3)+[0,-1,0],11*U,int(rng.integers(3,7)),1.,.2,0,(.7,1.,.8,.3))
    out.append(E.out('H_PlaitEnds',mat));return out
