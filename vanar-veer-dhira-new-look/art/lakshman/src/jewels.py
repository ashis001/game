# jewels.py: crescent earrings, gold choker with ruby and pearls, string of pearls and rudraksha, leather strap with buckle. Each its own part
import numpy as np
from parts import *
from human import mix,unit,base,earzone,resample
from shapes import *
from crown import gold,goldcol,GO,LI,DK,RB,PE,bump,lay
def fr(h):c0,U,Y0=h.chin;return U,lambda p:(lambda p:np.c_[p[:,0]*U,Y0+p[:,2]*U,c0+p[:,1]*U])(np.atleast_2d(np.asarray(p,float)))
def bead(b,c,r,fine=(24,16),col=PE,sq=(1,1,1)):v,f=ball(*fine);b.add(c+v*r*np.array(sq),f,col)
def pearl_material():
    if 'LakPearl' in D.materials:return D.materials['LakPearl']
    m=material('Shell',1.27).copy();m.name='LakPearl';q=next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Roughness'].default_value=.24;q.inputs['Subsurface Weight'].default_value=.1;return m
def earrings(h):
    U,V=fr(h);B=base();ear=np.nonzero(B.on(['head'])&(earzone(h.n0)>.5))[0];b=Bunch()
    for sg in(1,-1):
        i=ear[h.n0[ear,0]*sg>0];i=i[np.argsort(h.P[i,2])[:16]];n=unit(np.array([sg*.62,-.78,0]));s=unit(np.cross([0,0,1],n))*1.;c=h.P[i].mean(0)+n*.0045+[0,0,4*U];M=np.array([s,n,[0,0,1]]);P=lambda q:c+(np.asarray(q,float)*U)@M;ring=lambda x,z,r,q,k=40,ff=1.:tube(b,P(np.c_[np.cos(a:=2*pi*np.arange(k)/k)*r*ff,0*a,np.sin(a)*r+z]),q*U,10,LI*.9,loop=True,up=n)
        v,f=ball(36,20);b.add(P(v*[7.5,4.2,7.5]),f,goldcol(.45+.45*v[:,1]));ring(0,0,6.2,1.1);ring(0,-13,5.2,1.3,ff=.8);bead(b,P([[0,0,-21]])[0],3.*U,col=GO);bead(b,P([[0,0,-26.5]])[0],2.6*U,col=LI*.8)
        nu,nv=160,26;u,w=grid_uv(nu,nv,True);a=2*pi*u;R=20.;zc=-48.;ri=12.6;zi=-41.5 # a disc with a round opening set high: the crescent
        ox,oz=np.cos(a)*R,np.sin(a)*R+zc;ix,iz=np.cos(a)*ri,np.sin(a)*ri+zi;x=ix+(ox-ix)*w;z=iz+(oz-iz)*w;wd=np.hypot(ox-ix,oz-iz);dd=np.minimum(w,1-w)*wd;g=np.maximum(.9*bump(dd-1.2,1.3),.75*np.sqrt(np.clip(1-((((a*R/4.6)%1-.5)*4.6)**2+((w-.5)*wd)**2)/3.4,0,1))*(wd>7));y=2.+1.6*g
        for sgn in(1,-1):p=P(np.c_[x,sgn*y,z]);b.add(p,facing(p,gridf(nu,nv,True),('dir',*(n*sgn))),goldcol(.15+.8*g))
        ring(0,zc,R,1.5,80);ring(0,zi,ri,1.2,60)
        for t in np.radians(np.linspace(205,335,9)):bead(b,P([[np.cos(t)*(R+2.6),0,np.sin(t)*(R+2.6)+zc]])[0],1.9*U,(12,8),LI*.9)
        bead(b,P([[0,0,zc-R-7]])[0],4.6*U,col=GO);bead(b,P([[0,0,zc-R-13]])[0],2.*U,(14,10),LI)
    o=b.out('J_Earrings','Gold',h.k);o.data.materials[0]=gold();return o
def loopline(h,K,half,back,n=360,gap=1.5):
    """closed line round the neck that lies on the skin. half: (X,H) seen from the front, middle first; back: (X,H,D) from the side to the nape"""
    U,V=fr(h);c0,_,Y0=h.chin;f=line([(x,H,0) for x,H in half])(np.linspace(0,1,90));y=np.array([K.front(x*U,c0+H*U) for x,H,_ in f]);D_=(y-Y0)/U;ok=~np.isnan(D_)&(D_<215);ok[1:]&=np.diff(np.where(ok,D_,0))<16;m=np.nonzero(~ok)[0];m=m[0] if len(m) else len(f);P=np.r_[np.c_[f[:m,:2],D_[:m]],np.array(back,float)];P=np.r_[P,(P*[-1,1,1])[-2:0:-1]];P=resample(P,n,True)
    for _ in range(12):P=(np.roll(P,1,0)+2*P+np.roll(P,-1,0))/4
    Q=V(P)
    for _ in range(4):Q=K.lift(Q,gap*U);Q=(np.roll(Q,1,0)+2*Q+np.roll(Q,-1,0))/4
    return K.lift(Q,gap*U)
def choker(h,K):
    U,V=fr(h);b=Bunch();n=720
    T=loopline(h,K,[(0,-130),(36,-127),(70,-115),(99,-93),(121,-62),(134,-28)],[(138,-6,165),(124,8,212),(66,18,262),(0,20,276)],n);L=loopline(h,K,[(0,-178),(24,-172),(50,-166),(88,-148),(122,-117),(146,-77),(158,-36)],[(158,-20,170),(138,-6,220),(72,3,274),(0,5,288)],n)
    m=1440;A=np.linspace(0,n,m,endpoint=False);ip=lambda q:np.c_[tuple(np.interp(A,np.arange(n+1),np.r_[q[:,i],q[:1,i]]) for i in range(3))];T,L=(np.roll(ip(q),m//2,0) for q in(T,L));an=np.linspace(-180,180,m,endpoint=False)
    nv=48;v=np.linspace(0,1,nv+1);S=np.r_[0,np.cumsum(np.linalg.norm(np.diff((T+L)/2,axis=0),axis=1))]/U;S=S-S[m//2];W_=np.linalg.norm(T-L,axis=1)/U;nrm=unit(np.cross(np.roll(T,-3,0)-np.roll(T,3,0),L-T));nrm=nrm*np.sign((nrm*(T-V((0,-60,118))[0])).sum(1))[:,None];pts=[];cols=[]
    for x in v:
        y=x*W_;e=np.minimum(y,W_-y);g=np.full(m,.2);g=np.maximum(g,.9*bump(e-1.8,1.7));g=np.maximum(g,.6*bump(e-6,1.));fr_=np.abs(an)<27;q=(np.abs(S)/19.)%1-.5;q2=np.abs(q)*19;mid=(e>8);pan=(np.abs(an)>=27)&(np.abs(an)<112);g=np.where(pan&mid,np.maximum(g,.55*ss(9.0,7.2,q2)+.18*bump(q2-5.,1.2)),g)
        for X,R,sg in((26,9,1),(46,9,-1),(64,8,1)):d=np.hypot(np.abs(S)-X,y-W_*.5);f=np.arctan2(y-W_*.5,(np.abs(S)-X)*sg);g=np.where(fr_&mid&(d<R),np.maximum(g,.78*bump(((d/R*1.8-f/(2*pi))%1-.5)*R/1.8,1.4)),g);g=np.where(fr_&mid,np.maximum(g,.55*bump(d-R-1,1.1)),g)
        d=np.hypot(S/11.5,(y-W_*.5)/15.5);g=np.maximum(g,.95*bump((d-1.12)*12,1.7));g=np.maximum(g,.6*bump((d-1.42)*12,1.3)*(.6+.4*np.cos(np.arctan2(y-W_*.5,S)*16))*(d<1.7));pts.append(T*(1-x)+L*x+nrm*((3.+3.*np.sin(pi*x)**.5+2.6*g)*U)[:,None]);cols.append(goldcol(g))
    p=np.concatenate(pts);f=gridf(m,nv,True);f=facing(p,f,V((0,-60,118))[0]);b.add(p,f,np.concatenate(cols))
    for q in(T,L):tube(b,resample(q+nrm*2*U,900,True),1.9*U,8,GO,loop=True)
    tp=spaced(T+nrm*3.2*U+[0,0,3.4*U],7.2*U);[bead(b,q,3.2*U,(14,10),GO*.6+LI*.4) for q in tp]
    o=b.out('J_Choker','Gold',h.k);o.data.materials[0]=gold();i=m//2;c=(T[i]+L[i])/2+nrm[i]*6*U;u=unit(T[i]-L[i]);s=np.array([1.,0,0]);n_=np.cross(s,u);n_=n_ if n_[1]<0 else -n_;b=Bunch();v,f=ball(48,30);P=c+(v[:,:1]*s*11+v[:,1:2]*n_*7+v[:,2:]*u*14.5)*U;b.add(P,[facing(P,k,c) for k in f],mix(RB*.35,RB*1.7,ss(-.7,.9,-v[:,2]+.4*v[:,0])));g=b.out('J_ChokerRuby','Gem',h.k)
    b=Bunch();base_=L[i]+nrm[i]*5*U
    for x,z,r in((-21,1,4.6),(-11,-5,5.),(0,-8,5.4),(11,-5,5.),(21,1,4.6),(-6,-16,4.6),(6,-16,4.6),(0,-25,5.6)):q=base_+np.array([x,0,z])*U;yk=K.front(q[0],q[2]);q[1]=min(q[1],(yk if yk==yk else q[1])-r*U);bead(b,q,r*U)
    pr=b.out('J_ChokerPearls','Shell',h.k);pr.data.materials[0]=pearl_material();return [o,g,pr]
def string(h,K):
    """pearls at the neck, then rudraksha beads"""
    U,V=fr(h);half=[(136,-2,222),(152,-14,180),(158,-30,None),(152,-70,None),(143,-120,None),(130,-180,None),(112,-250,None),(84,-330,None),(46,-392,None),(0,-412,None)];b=Bunch();w=Bunch();g=Bunch();c0,_,Y0=h.chin;P=[]
    f=line([(x,H,0) for x,H,_ in half])(np.linspace(0,1,120))
    for x,H,_ in f:P.append([x*U,K.front(x*U,c0+H*U),c0+H*U])
    P=np.array(P);k=(f[:,1]>-40)|np.isnan(P[:,1]);t0=np.nonzero(~k)[0][0];P[:t0,1]=np.interp(f[:t0,1][::-1],[f[t0,1],2,28],[P[t0,1],Y0+165*U,Y0+215*U])[::-1]
    for _ in range(8):P[1:-1,1]=np.minimum(P[1:-1,1],(P[:-2,1]+2*P[1:-1,1]+P[2:,1])/4)
    P[:,1]-=9*U;P=K.lift(P,9.*U);rng=np.random.default_rng(3)
    for sg in(1,-1):
        d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];s=0.;i=0
        while True:
            H=np.interp(s,d,f[:,1]);pe=H>-92;gd=(not pe) and i in(12,13);r=(9.6 if pe else 7.2 if gd else 10.4)*U
            if s+r>d[-1]:break
            s+=r;c=np.array([np.interp(s,d,P[:,q]) for q in range(3)])*[sg,1,1];s+=r*1.02;i+=1
            if pe:bead(b,c,r,(28,18))
            elif gd:v,q=ball(24,16);g.add(c+v*r*(1+.06*np.cos(np.arctan2(v[:,1],v[:,0])*10))[:,None],q,goldcol(.6+.3*np.cos(np.arctan2(v[:,1],v[:,0])*10)))
            else:
                v,q=ball(44,30);j=int(np.clip(np.searchsorted(d,s),1,len(d)-1));ax=unit((P[j]-P[j-1])*[sg,1,1]);M=basis(ax,(0,-1,0));an=np.arctan2(v[:,1],v[:,0]);ph=rng.uniform(0,6);lobe=np.abs(np.sin(an*2.5+ph))**.45;nz=.5+.5*np.sin(an*13+ph+3*np.sin(v[:,2]*6+ph))*np.sin(v[:,2]*13+2*np.sin(an*4));R=r*(.84+.10*lobe+.10*nz);w.add(c+(v*R[:,None])@M.T,q,mix(hexc('#2a0f08'),hexc('#8a4326'),np.clip(.15+.35*lobe*nz+.45*nz**2,0,1)))
    o=b.out('J_Pearls','Shell',h.k);o.data.materials[0]=pearl_material();q=g.out('J_StringGold','Gold',h.k);q.data.materials[0]=gold();return [o,w.out('J_Rudraksha','Wood',h.k),q]
def wear(h):K=Skin(h);return [earrings(h),*choker(h,K),*string(h,K)]
def strap(h):
    """broad brown quiver strap over his right shoulder, stitched, with a brass buckle"""
    K=Skin(h);U,V=fr(h);C_=[(-170,-270,330),(-232,-140,300),(-268,-66,225),(-276,-56,150),(-260,-84,85),(-222,-125,60),(-164,-190,30),(-108,-262,20),(-40,-350,10),(40,-440,10),(110,-520,20)];p=V(line(C_)(np.linspace(0,1,240)));c0=V((0,-140,150))[0]
    q=[]
    for x in p:c,n,k,d=K.t.find_nearest(Vector(x));q.append(np.array(c))
    q=np.array(q)
    for _ in range(260):q[1:-1]=(q[:-2]+2*q[1:-1]+q[2:])/4
    q=resample(q,420);d=unit(np.gradient(q,axis=0));N_=[]
    for x in q:c,n,k,_=K.t.find_nearest(Vector(x));N_.append(np.array(n))
    N_=np.array(N_)
    for _ in range(160):N_[1:-1]=(N_[:-2]+2*N_[1:-1]+N_[2:])/4
    N_=unit(N_-d*(N_*d).sum(1)[:,None]);sd=np.cross(d,N_);s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]/U;b=Bunch();LE,LD,LL=hexc('#6b4229'),hexc('#2b170d'),hexc('#96623c');cols=64
    up_=np.zeros(len(q))
    for k in range(0,len(q),4):
        for y in(-34,-22,-11,0,11,22,34):pt=q[k]+sd[k]*y*U;hit=K.t.ray_cast(Vector(pt+N_[k]*.08),Vector(-N_[k]),.12);up_[k:k+4]=np.maximum(up_[k:k+4],(.08-hit[3])/U if hit[0] else 0)
    for _ in range(60):up_[1:-1]=np.maximum(up_[1:-1],(up_[:-2]+2*up_[1:-1]+up_[2:])/4)
    for _ in range(80):up_[1:-1]=(up_[:-2]+2*up_[1:-1]+up_[2:])/4
    def sheet_(w,h0,t0,t1,th,tone=1.,point=False):
        i=np.nonzero((s>=t0)&(s<=t1))[0];Vv=[];Cc=[];x=np.linspace(-1,1,cols+1);e=1-np.abs(x)
        for k in i:
            ww=w*(np.clip((s[k]-t0)/26,0,1)**.6 if point else 1);y=x*ww;pr=th*np.clip(e*ww/3.2,0,1)**.5;st=(np.abs(e*ww-6)<1.0)&((s[k]%7)<4.6);gr=np.abs(e*ww-9.5)<.9;pp=q[k]+sd[k]*y[:,None]*U;g=[]
            pp=pp+N_[k]*((h0+up_[k]+pr+.9*st-1.1*gr)*U)[:,None];Vv.append(pp);c=mix(LE,LL,np.clip(.35+.35*np.sin(s[k]*.11+y*.06)*np.sin(y*.21+s[k]*.05),0,1));c=mix(c,LD,np.clip(ss(4.5,0,e*ww)*.75+.8*gr,0,1));c=mix(c,hexc('#c99a62'),st*.85);Cc.append(c*tone)
        Vv=np.array(Vv)
        for _ in range(8):Vv[1:-1]=(Vv[:-2]+2*Vv[1:-1]+Vv[2:])/4;Vv[:,3:-3]=(Vv[:,2:-4]+2*Vv[:,3:-3]+Vv[:,4:-2])/4 if _<3 else Vv[:,3:-3]
        Vv=np.concatenate(Vv);b.add(Vv,facing(Vv,gridf(cols,len(i)-1,False),c0),np.concatenate(Cc))
    sheet_(34,3,0,s[-1],5.);i0=int(np.argmin(np.linalg.norm(q-V((-150,-200,30))[0],axis=1)));sb=s[i0];sheet_(23,7.5,sb-108,sb+4,4.,1.12,True);o=b.out('J_Strap','Leather',h.k);g=Bunch();M=np.array([sd[i0],d[i0],N_[i0]]);P=lambda z:q[i0]+(np.asarray(z,float)*U)@M;r=[];rc=lambda w,l:line(np.array([(-w,-l,0),(0,-l-1.5,0),(w,-l,0),(w+1,0,0),(w,l,0),(0,l+1.5,0),(-w,l,0),(-w-1,0,0),(-w,-l,0)],float))(np.linspace(0,1,120))[:-1]
    tube(g,P(rc(37,13)+[0,0,13]),3.6*U,12,mix(GO,LI,.35),loop=True,up=N_[i0]);tube(g,P([(0,-13,14),(0,0,17.5),(0,15,16)]),2.4*U,10,LI*.8)
    for z in((-10,-72,14),(10,-72,14)):bead(g,P([z])[0],3.4*U,(16,10),LI*.8)
    k=g.out('J_Buckle','Gold',h.k);k.data.materials[0]=gold();return [o,k]
