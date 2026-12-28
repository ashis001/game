# gold.py: all jewellery and the marks on the forehead. Each piece is its own part, so it can be hidden for the forest years.
# units: X from the middle line, H above the chin, D backwards (see look.py)
import numpy as np,json
from parts import *
from human import *
from shapes import Bunch,ball,tube,basis,gridf,facing,line,spaced,frames
from mathutils import Vector
from mathutils.bvhtree import BVHTree
pi=np.pi;lay=np.interp
GO,LI,DK,RB,PE=(hexc(c) for c in('#c0923f','#efd592','#6a4517','#97101f','#efe6d6'))
def gold_mat():
    """soft polished gold with fine wear, no black mirrors"""
    if 'K_SitaGold' in D.materials:return D.materials['K_SitaGold']
    m=material('Gold',1.17).copy();m.name='K_SitaGold';t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');b.inputs['Metallic'].default_value=.62
    for l in list(b.inputs['Roughness'].links):t.links.remove(l)
    b.inputs['Roughness'].default_value=.33;return m
def pearl_mat():
    if 'K_Pearl' in D.materials:return D.materials['K_Pearl']
    m=material('Shell',1.17).copy();m.name='K_Pearl';b=next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');b.inputs['Roughness'].default_value=.24;b.inputs['Coat Weight'].default_value=.5;b.inputs['Sheen Weight'].default_value=.3;return m
class Set:
    """one piece of jewellery: gold, pearls and stones together under one name"""
    def __init__(s,F,fine=True):s.F=F;s.g=Bunch();s.p=Bunch();s.r=Bunch();s.U=F.U;s.fine=fine
    def bead(s,p,r,kind='p',stretch=None,ax=None):
        """p in sheet units"""
        v,f=ball(*((16,11) if s.fine else (5,4)));v=v*(stretch if stretch is not None else 1.);v=v@np.asarray(ax).T if ax is not None else v;w=s.F.world(np.asarray(p)[None]+v*r);z=v[:,1]
        (s.p if kind=='p' else s.r if kind=='r' else s.g).add(w,f,PE if kind=='p' else mix(RB*.45,RB*1.5,ss(-.6,.9,z)) if kind=='r' else mix(GO,LI,ss(-.3,.9,z)))
    def wire(s,p,r,loop=False,col=None,sides=8,flat=1.,up=(0,0,1)):
        p=np.asarray(p,float);tube(s.g,s.F.world(p),np.asarray(r)*s.U,sides if s.fine else 4,mix(GO,LI,.35) if col is None else col,loop=loop,up=up,flat=flat)
    def plate(s,p,f,out,col):s.g.add(s.F.world(p),facing(s.F.world(p),f,('dir',out[0],out[2],out[1])),col)
    def out(s,name):
        o=[]
        for b,m,k in((s.g,gold_mat(),''),(s.p,pearl_mat(),'Pearls'),(s.r,None,'Stones')):
            if b.n:
                q=b.out('H_'+name+k,'Gem',1.17);o.append(q)
                if m:q.data.materials.clear();q.data.materials.append(m)
        return o
def tie(h,objs,centre=None):
    """moves with the skin below: every point, or (centre given: one place per point) as one stiff piece"""
    b=base();f=b.B[b.isl=='head']
    for o in objs:p=co(o) if centre is None else np.asarray(centre(co(o)));I,W=h.carry(p,f);o['tie']=json.dumps(dict(I=I.tolist(),W=W.round(4).tolist()))
def spiral(c,R,turns,a0,sg=1,n=60,end=.18):
    """points in the plane from outside to the middle"""
    t=np.linspace(0,1,n);r=R*(1-(1-end)*t**.85);a=a0+sg*t*turns*2*pi;return np.c_[c[0]+r*np.cos(a),c[1]+r*np.sin(a)]
def caster(h):
    bv=[]
    for n,g in(('H_Hair',3.),('H_HairCards',0.),('H_Head',0.),('H_Body',0.),('H_Blouse',0.),('H_Sari',0.)):
        o=D.objects.get(n)
        if o:bv.append((n,g,BVHTree.FromPolygons([tuple(q) for q in units_of(h,co(o))],[tuple(p.vertices) for p in o.data.polygons])))
    def cast(o,d,names=('H_Hair','H_HairCards','H_Head'),far=400.):
        """outermost surface seen from o+d*far, looking at o"""
        o=np.asarray(o,float);d=unit(np.asarray(d,float));best=0.
        for n,g,t in bv:
            if n in names:
                x=t.ray_cast(Vector(o+d*far),Vector(-d),far)[0]
                if x:best=max(best,(np.array(x)-o)@d+g)
        return o+d*best
    return cast
def wear(h,part):
    import hair;F=hair.Flow(h);U=F.U;cast=caster(h)
    C0=hair.C0;onhair=lambda p,off:np.array([cast(C0,np.asarray(q)-C0)+unit(np.asarray(q)-C0)*off for q in p])
    # ================================================================ tiara
    b_=np.linspace(-98,98,197);r=np.radians(b_);tgt=np.c_[158*np.sin(r),lay(np.abs(b_),(0,30,60,98),(455,445,416,366)),202-132*np.cos(r)];dr=unit(tgt-C0);R0=np.linalg.norm(onhair(tgt,2.)-C0,axis=1);R0=np.array([R0[max(0,i-14):i+15].max() for i in range(len(R0))])
    for _ in range(60):R0[1:-1]=(R0[:-2]+2*R0[1:-1]+R0[2:])/4
    B=C0+dr*R0[:,None]
    B=np.maximum(np.abs(B),0)*np.sign(B);al=np.r_[0,np.cumsum(np.linalg.norm(np.diff(B,axis=0),axis=1))];al-=al[98];half=al[-1];log('tiara half length',round(half,1))
    f_=lambda a:np.c_[tuple(np.interp(a,al,B[:,k]) for k in range(3))]
    def M(a,y,out=0.):
        """a along the band from the middle, y up, out away from the head"""
        a=np.asarray(a,float);y=np.broadcast_to(np.asarray(y,float),a.shape);p=f_(a);o=p-[0,0,165.];o=unit(o*[1,0,1]);up=unit(np.array([0,1,0])+o*-.10);return p+up*y[:,None]+o*(np.broadcast_to(out,a.shape))[:,None]
    def axes(a):o=unit((f_(np.array([a]))[0]-[0,0,165.])*[1,0,1]);u=np.array([0,1.,0]);return np.c_[np.cross(u,o),u,o]
    T=Set(F);a=np.linspace(-half*.985,half*.985,260);T.wire(M(a,0,1.),2.6);T.wire(M(a,14,1.),2.3);T.wire(M(a,-4.5,1.),1.3);_M=M;M=lambda a,y,out=0.:_M(a,np.asarray(y,float)*1.02,out)
    n=len(a);p=np.r_[M(a,0,-.5),M(a,14,-.5)];T.g.add(F.world(p),facing(F.world(p),gridf(n-1,1,False),lambda c:c*0+F.world([[0,460,165]])[0]),GO*.55)
    for x in np.arange(-half*.97,half*.97,8.3):T.bead(M([x],7,1.5)[0],3.5,'g')
    def leaf_(x,y,ang,L,W,out=0.,ribs=True):
        """a golden leaf in the plane of the tiara, pointing to ang (0 = up)"""
        m,k=(14,8);v,u=np.meshgrid(np.linspace(0,1,m+1),np.linspace(-1,1,k+1),indexing='ij');v=v.ravel();u=u.ravel();w=W*np.sin(pi*np.clip(v*.94+.05,0,1)**.8)**.85*(1-.15*v);lx=u*w;ly=v*L;X=x+lx*np.cos(ang)+ly*np.sin(ang);Y=y-lx*np.sin(ang)+ly*np.cos(ang);p=M(X,Y,out+1.+3.2*(1-u*u)*np.sin(pi*np.clip(v+.05,0,1))-1.6*np.exp(-(u/.13)**2));ax=axes(x)[:,2];T.plate(p,gridf(k,m,False),ax,mix(mix(DK*1.2,GO,ss(1,.6,np.abs(u))),LI,.55*np.exp(-((np.abs(u)-.45)/.22)**2)));q=np.r_[np.arange(m+1)*(k+1),(np.arange(m+1)*(k+1)+k)[::-1]];T.wire(p[q]+ax*.3,.9,sides=6)
    for i,g in enumerate(np.linspace(-126,126,13)):g=np.radians(g);leaf_(24*np.sin(g),52+31*np.cos(g)-3,g*.80,19 if i%2==0 else 17,6.6,0.)
    for g in(-.62,.62,-.3,.3):leaf_(7*np.sin(g)*1.5,90,g,20,5.4,1.)
    q=np.linspace(0,2*pi,80,endpoint=False);drop=lambda A,Bt,q:np.c_[A*np.sin(q)*(1-.30*np.maximum(np.cos(q),0)**1.5),Bt*np.cos(q)*np.where(np.cos(q)>0,1.18,1.)]
    def gem(x,y,A,Bt,out,ring=2.,S=T):
        ax=axes(x);v,f=ball(28,18);s_=np.clip(v[:,1],0,1);w=np.c_[v[:,0]*A*(1-.30*s_**1.5),v[:,1]*Bt*(1+.18*s_),v[:,2]*A*.62];S.r.add(F.world(M([x],y,out)[0]+w@ax.T),f,mix(RB*.35,RB*1.7,ss(-.5,1.,v[:,1]*.6+v[:,2]*.5-.3*v[:,0])));d=drop(A*1.10,Bt*1.08,q);S.wire(M(x+d[:,0],y+d[:,1],out),ring,loop=True)
    d=drop(27,33,q);pl=np.r_[M(d[:,0],50+d[:,1],3.),M([0.],[50.],6.)];i=np.arange(80);T.plate(pl,np.c_[i,(i+1)%80,0*i+80],axes(0)[:,2],GO*.8);T.wire(M(d[:,0],50+d[:,1],3.),2.5,loop=True);gem(0,48,11.5,17,7.)
    for x,y in resample(np.c_[drop(20,26,q),0*q],22,True)[:,:2]:T.bead(M([x],50+y,5.)[0],3.0)
    gem(0,101,5.,7.,4.,1.6);T.bead(M([0.],123,1.)[0],5.2);T.bead(M([0.],115,1.)[0],3.,'g');T.bead(M([0.],15,4.)[0],6.2,stretch=[.85,1.2,.8])
    for sg in(1,-1):
        for cx,cy,R,tn,st,prl in((64,40,20,1.55,-.35,1),(104,31,16,1.5,-.35,1),(141,25,13,1.45,-.3,1),(174,20,10,1.4,-.3,1),(202,17,7,1.3,-.2,1)):
            if cx>half-6:continue
            k=spiral((cx,cy),R,tn,pi-.2+st,-1);stem=line(np.array([(cx+R*1.15,13,0),(cx-R*.3,16,0),(cx-R*.98,cy-R*.35,0),(*k[1],0)]))(np.linspace(0,1,26))[:,:2];pth=np.r_[stem[:-1],k];pth=resample(np.c_[pth,0*pth[:,0]],110)[:,:2];w=lay(np.linspace(0,1,110),(0,.15,.5,1),(1.6,3.5,3.5,1.8));T.wire(M(sg*pth[:,0],pth[:,1],2.),w,sides=9);T.bead(M([sg*k[-1,0]],k[-1,1],2.4)[0],3.2,'g')
            c2=spiral((cx+R*.95,16+R*.42),R*.42,1.2,0.,1);T.wire(M(sg*c2[:,0],c2[:,1],1.5),1.7);T.bead(M([sg*(cx-R*.05)],cy+R*1.0+5,1.5)[0],3.0+R*.09);T.bead(M([sg*(cx+R*.15)],cy-R*.10,2.6)[0],R*.22+.5,'r');T.wire(M(sg*(cx-R*.9+np.linspace(-1,1,14)*5),cy+R*.75+6*(1-np.linspace(-1,1,14)**2),1.),1.4)
    T.out('Tiara')
    # ================================================================ maang tikka on the parting
    K=Set(F);e=np.linspace(66,34.5,24);ch=onhair(np.c_[0*e,250+200*np.sin(np.radians(e)),130-200*np.cos(np.radians(e))],5.)
    for q_ in spaced(ch,6.4,False):K.bead(q_,2.9,'g',stretch=[.8,1.,1.])
    cen=cast((0,349,130.),(0,0,-1.))+[0,0,-7.];z=unit([0,.24,-1.]);u=unit(np.array([0,1.,0])-z*z[1]);A=np.c_[np.cross(u,z),u,z]
    P=lambda x,y,o_=0.:cen+np.c_[np.asarray(x,float),np.asarray(y,float),np.broadcast_to(o_,np.shape(x))]@A.T
    def disc(S_,P_,R,o_,col,k=60):t=2*pi*np.arange(k)/k;V=np.r_[P_(R*np.cos(t),R*np.sin(t),o_),P_([0.],[0.],o_+2.)];i=np.arange(k);return V,np.c_[i,(i+1)%k,0*i+k],col
    V,f,c=disc(K,P,24,0.,GO*.8);K.plate(V,f,z,c);t=2*pi*np.arange(80)/80
    for R,w in((24,2.),(14.5,1.6)):K.wire(P(R*np.cos(t),R*np.sin(t),1.),w,loop=True)
    for R,k,s_ in((19.3,18,3.2),(27,24,2.3)):
        for g in 2*pi*np.arange(k)/k:K.bead(P([R*np.cos(g)],[R*np.sin(g)],2.)[0],s_,'g')
    v,f=ball(28,18);s_=np.clip(v[:,1],0,1);K.r.add(F.world(cen+np.c_[v[:,0]*8*(1-.3*s_**1.5),v[:,1]*11*(1+.2*s_)-1,v[:,2]*5+3]@A.T),f,mix(RB*.35,RB*1.7,ss(-.5,1.,v[:,1]*.6+v[:,2]*.5-.3*v[:,0])));d=drop(9.,12,q);K.wire(P(d[:,0],d[:,1]-1,3.),1.5,loop=True)
    for i,g in enumerate(np.linspace(-66,66,9)):g=np.radians(g);R=33.5+(4 if i==4 else 0);K.bead(P([R*np.sin(g)],[-R*np.cos(g)],1.5)[0],4.4 if i!=4 else 5.2,stretch=[.86,1.1,.86]);K.bead(P([(R-6)*np.sin(g)],[-(R-6)*np.cos(g)],1.5)[0],1.9,'g')
    K.bead(P([0.],[31.],1.)[0],5.5,'g');K.bead(P([0.],[39.],1.)[0],3.8,'g');K.out('Tikka')
    # ================================================================ pearl chains over the hair
    N_=Set(F)
    for sg in(1,-1):
        p0=f_(np.array([sg*half*.36]))[0];orn=np.array([sg*118,372,58.]);end=np.array([sg*160,352,222.]);p1=line(np.array([p0,(p0+orn)/2+[sg*4,2,0],orn]))(np.linspace(0,1,20));p2=line(np.array([orn,[sg*142,338,92],[sg*155,322,140],[sg*160,330,186],end]))(np.linspace(0,1,50));p1,p2=onhair(p1,4.),onhair(p2,4.)
        for q_ in spaced(p1,5.6,False):N_.bead(q_,2.5,'g')
        for q_ in spaced(p2,4.6,False):N_.bead(q_,2.1,'g')
        for q_ in spaced(p2,17.,False)[1:]:N_.wire([q_,q_+[0,-5,0]],.8);N_.bead(q_+[0,-9.5,0],4.4,stretch=[.85,1.15,.85])
        o_=onhair([orn],5.)[0];z=unit(o_-C0);X=unit(np.cross([0,1.,0],z));Y=np.cross(z,X);N_.bead(o_+z*2,4.2,'g')
        for g in 2*pi*np.arange(6)/6:N_.bead(o_+(X*np.cos(g)+Y*np.sin(g))*7.6,4.4,'g',stretch=[1,1,1]);N_.bead(o_+(X*np.cos(g+.52)+Y*np.sin(g+.52))*13,2.2,'g')
        N_.bead(o_-Y*20,4.8,stretch=[.85,1.15,.85])
    N_.out('HairChains')
    # ================================================================ nath: ring at her left nostril, fine chain to the hair
    R_=Set(F);al_=units_of(h,h.P[11685:11686])[0]*[1,1,1];z=unit([.62,0,-.78]);X=unit(np.cross([0,1.,0],z));cen=al_+[2.,-10.5,-1.5]+z*2.2;g=np.linspace(0,2*pi,70,endpoint=False);rg=cen+13.*(np.outer(np.cos(g),X)+np.outer(np.sin(g),[0,1,0]));R_.wire(rg,lay(np.sin(g),(-1,1),(1.5,.9)),loop=True)
    side=X if X[0]>0 else -X;pr=cen+13*(side*.97-np.array([0,.2,0]));R_.bead(pr+z,3.9);R_.bead(cen-[0,16.5,0],1.6,'g');R_.bead(cen-[0,20,0],2.1);[R_.bead(cen+13*(np.cos(a_)*side+np.sin(a_)*np.array([0,1,0])),1.7,'g') for a_ in(-1.3,-1.0,-.7,-1.6,-1.9)]
    way=np.array([(118,4),(116,34),(125,64),(146,96),(176,126),(206,146)],float);cp=[pr]
    for H_,D_ in line(np.c_[way,0*way[:,0]])(np.linspace(0,1,40))[:,:2]:cp.append(cast((0,H_,D_),(1,0,-.25),('H_Head',))+[1.6,0,0])
    cp=np.array(cp);m_=np.linspace(0,1,12)[:,None];cp=np.r_[pr*(1-m_)+cp[11]*m_-np.array([0,9.,0])*np.sin(pi*m_),cp[12:]] # from the pearl a free bow to the cheek
    for _ in range(3):
        for i in range(1,len(cp)):
            o_=np.array([0,cp[i][1],110.]);r_=np.linalg.norm(cp[i]-o_);d_=(cp[i]-o_)/r_;cp[i]=o_+d_*max(r_,np.linalg.norm(cast(o_,d_,('H_Head',))-o_)+1.9)
        cp[1:-1]=(cp[:-2]+2*cp[1:-1]+cp[2:])/4
    for q_ in spaced(cp,3.7,False):R_.bead(q_,1.35,'g')
    tie(h,R_.out('Nath'))
    # ================================================================ jhumkas
    J_=Set(F);b=base();ear=np.nonzero(b.on(['head'])&(earzone(h.n0)>.5))[0];px=units_of(h,h.P)
    for sg in(1,-1):
        i=ear[h.n0[ear,0]*sg>0];i=i[np.argsort(px[i,1])[:14]];c=px[i].mean(0)+[sg*5,1,-5];z=unit([sg*.75,0,-.66]);X=np.cross([0,1.,0],z);Ax=np.c_[X,[0,1,0],z];P=lambda x,y,o_=0.:c+np.c_[np.asarray(x,float),np.asarray(y,float),np.broadcast_to(o_,np.shape(x))]@Ax.T
        d=drop(9.5,14,q);V=np.r_[P(d[:,0],d[:,1],1.),P([0.],[0.],3.)];k=np.arange(80);J_.plate(V,np.c_[k,(k+1)%80,0*k+80],z,GO*.8);J_.wire(P(d[:,0],d[:,1],1.5),1.5,loop=True);v,f=ball(20,14);J_.r.add(F.world(c+(v*[4.6,6.6,3.4]+[0,0,2.5])@Ax.T),f,mix(RB*.4,RB*1.6,ss(-.6,.9,v[:,1])))
        for x,y in resample(np.c_[drop(7.3,10.6,q),0*q],15,True)[:,:2]:J_.bead(P([x],[y],2.5)[0],1.8,'g')
        for y in(-17,-22,-27):J_.bead(P([0.],[y])[0],2.6,'g')
        c2=P([0.],[0.])[0];m=72;prof=np.array([(-29,2),(-31,8),(-36,15),(-43,20),(-52,23),(-60,24.5),(-64,26.5),(-68,26.5),(-68,22),(-50,18)],float);tt=np.linspace(0,9,64);Y_,R2=(np.interp(tt,np.arange(10),prof[:,k]) for k in(0,1));a_=2*pi*np.arange(m)/m
        rel=.8*np.abs(np.sin(a_*8))[None]*ss(-34,-42,Y_)[:,None]*(Y_>-60)[:,None]+.7*(np.abs(((Y_+48)/1.2))<1)[:,None]+.7*(np.abs(((Y_+36)/1.2))<1)[:,None];RR=R2[:,None]+rel*(tt<6)[:,None];V=np.stack([c2[0]+np.cos(a_)*RR,c2[1]+np.repeat(Y_[:,None],m,1),c2[2]+np.sin(a_)*RR],2).reshape(-1,3);cc=mix(DK*1.1,LI*.9,np.clip(.35+.7*rel+.25*(tt>5)[:,None],0,1)).reshape(-1,3);J_.g.add(F.world(V),facing(F.world(V),gridf(m,63,True),lambda q_:np.c_[0*q_[:,0]+F.world([c2])[0][0],0*q_[:,0]+F.world([c2])[0][1],q_[:,2]]),cc)
        for g in 2*pi*np.arange(22)/22:J_.bead(c2+[np.cos(g)*25.5,-72.,np.sin(g)*25.5],3.1);J_.bead(c2+[np.cos(g+.14)*26.5,-66,np.sin(g+.14)*26.5],1.5,'g')
        J_.wire([c2+[0,-60,0],c2+[0,-82,0]],1.3);J_.bead(c2+[0,-81,0],2.6,'g');J_.bead(c2+[0,-91,0],6.6,stretch=[.86,1.15,.86])
    J_.out('Jhumkas')
    # ================================================================ choker with pendant
    body=('H_Body','H_Head','H_Blouse','H_Sari');Ck=Set(F);DC=160.
    def round_(H0,off,names=body,n=220):
        """a line round the neck: H0 = heights at the angles 0 30 60 90 130 180"""
        g=np.linspace(-pi,pi,n,endpoint=False);hh=np.where(np.abs(g)<pi/2,H0[3]+(H0[0]-H0[3])*np.maximum(np.cos(g),0)**1.15,lay(np.degrees(np.abs(g)),(90,130,180),H0[3:]));o_=[]
        for a_,H_ in zip(g,hh):o_.append(cast((0,H_,DC),(np.sin(a_),0,-np.cos(a_)),names,300.)+np.array([np.sin(a_),.25,-np.cos(a_)])*off)
        p=np.array(o_);fr_=np.abs(g)<pi/2;xm=np.abs(p[:,0]).max()
        for _ in range(4): # a round bow seen from the front
            hh=np.where(fr_,H0[3]+(H0[0]-H0[3])*np.sqrt(np.clip(1-(p[:,0]/xm/1.02)**2,0,1)),hh);p=np.array([cast((0,H_,DC),(np.sin(a_),0,-np.cos(a_)),names,300.)+np.array([np.sin(a_),.25,-np.cos(a_)])*off for a_,H_ in zip(g,hh)])
        r_=np.linalg.norm((p-[0,0,DC])[:,[0,2]],axis=1);r2=np.array([r_[np.arange(i-6,i+7)%n].max() for i in range(n)])
        for _ in range(12):r2=(np.roll(r2,1)+2*r2+np.roll(r2,-1))/4
        p[:,0]=np.sin(g)*r2;p[:,2]=DC-np.cos(g)*r2
        for _ in range(10):p=(np.roll(p,1,0)+2*p+np.roll(p,-1,0))/4
        return p
    top=round_((-142,-119,-86,-55,-38,-34),3.5);bot=round_((-171,-146,-111,-80,-60,-55),3.5);pr_=round_((-181,-156,-120,-88,-67,-62),3.);n=len(top)
    tp_=round_((-134,-111,-79,-49,-32,-28),3.);[Ck.bead(q_,4.3) for q_ in spaced(tp_,8.9)];[Ck.bead(q_,5.0) for q_ in spaced(pr_,10.6)]
    V=np.r_[top,bot];Ck.g.add(F.world(V),facing(F.world(V),gridf(n,1,True),lambda q_:np.c_[0*q_[:,0],0*q_[:,0]+F.Y0+DC*U,q_[:,2]]),GO*.62);Ck.wire(top,2.3,loop=True);Ck.wire(bot,2.3,loop=True)
    mi=(top+bot)/2;mi=np.roll(mi,-n//2,0);C1=spaced(mi,21.);k0=np.argmin(C1[:,2]);
    T1=unit(np.roll(C1,-1,0)-np.roll(C1,1,0))
    for i,q_ in enumerate(C1):
        z=np.cross(T1[i],[0,1.,0]);z=z*np.sign(z@((q_-[0,0,DC])*[1,0,1]));z=unit(z+[0,.25,0]);X=unit(np.cross([0,1.,0],z));Y=np.cross(z,X);t=2*pi*np.arange(24)/24;q_=q_+z*1.2
        Ck.wire(q_+8.6*(np.outer(np.cos(t),X)+np.outer(np.sin(t),Y)),1.4,loop=True,sides=6);Ck.wire(q_+z+spiral((0,0),6.,1.5,0)[:,:1]*X+spiral((0,0),6.,1.5,0)[:,1:]*Y,1.1,sides=6);Ck.bead(q_+z*1.5,1.8,'g')
        [Ck.bead(q_+(X*np.cos(a_)+Y*np.sin(a_))*11.4,1.5,'g') for a_ in(.75,-.75,pi-.75,pi+.75)]
    fr=mi[np.argmin(np.abs(mi[:,0])+(mi[:,2]>100)*999)]
    def jewel(S_,c,z,A,Bt,petal=10,y0=0):
        X=unit(np.cross([0,1.,0],z));Y=np.cross(z,X);v,f=ball(24,16);S_.r.add(F.world(c+(v*[A,Bt,A*.6])@np.c_[X,Y,z].T+z*3),f,mix(RB*.4,RB*1.7,ss(-.6,.9,v[:,1]*.7+v[:,2]*.4-.3*v[:,0])));t=2*pi*np.arange(48)/48;S_.wire(c+z*2+np.outer(np.cos(t)*A*1.15,X)+np.outer(np.sin(t)*Bt*1.12,Y),1.6,loop=True)
        if petal:
            V=np.r_[c+np.outer(np.cos(t)*A*1.9,X)+np.outer(np.sin(t)*Bt*1.7,Y),[c+z]];i=np.arange(48);S_.plate(V,np.c_[i,(i+1)%48,0*i+48],z,GO*.75);[S_.bead(c+X*np.cos(a_)*A*2.0+Y*np.sin(a_)*Bt*1.8+z,3.6,'g') for a_ in 2*pi*np.arange(petal)/petal]
    jewel(Ck,fr+[0,0,-3],unit([0,.3,-1]),6.5,9.5,0);pc=cast((0,-212,DC),(0,0,-1),body)+[0,0,-5.];jewel(Ck,pc,unit([0,.35,-1]),7.5,10,12);Ck.wire([pc+[0,16,2],(pc+fr)/2+[0,2,-2],fr+[0,-10,-2]],1.6);Ck.bead(pc+[0,-24,-2],2.6,'g');Ck.bead(pc+[0,-33,-3],5.8,stretch=[.85,1.2,.85]);Ck.out('Choker')
    # ================================================================ long string of pearls with a golden middle
    R3=Set(F);pp=[]
    for sg in(1,-1):
        g=line(np.array([(92,-66,0),(118,-120,0),(124,-180,0),(108,-250,0),(80,-330,0),(44,-410,0),(0,-450,0)],float))(np.linspace(0,1,70));p=np.array([cast((x*sg,y,DC),(.25*sg*ss(60,110,x),0,-1),body,320.)+[0,0,-6.] for x,y,_ in g])
        for _ in range(8):p[1:-1]=(p[:-2]+2*p[1:-1]+p[2:])/4
        d=unit(np.gradient(p,axis=0));s_=unit(np.cross(d,[0,0,-1.]));R3.wire(p,3.2,flat=.7);[R3.bead(q_+[0,0,-2.6],2.7,'g') for q_ in spaced(p,6.6,False)]
        for k in(1,-1):[R3.bead(q_,4.6) for q_ in spaced(p+s_*8.6*k,9.4,False)]
        jewel(R3,p[30]+[0,0,-3],unit([sg*.2,.1,-1]),4.6,6,0);jewel(R3,p[50]+[0,0,-3],unit([sg*.1,.1,-1]),4.6,6,0)
    R3.out('Rani')
    marks(h,F,cast)
def marks(h,F,cast):
    """bindi and chandan dots: thin discs of paint just above the skin, so the edge stays crisp; each moves as one stiff piece"""
    b=Bunch();cs=[]
    def dot(X,H,rx,ry,col,lift=.55,edge=None):
        c=cast((X*.6,H,90),(X*.4,0,-(90-lay(abs(X),(0,60,100,125),(-55,-40,-10,20)))),('H_Head',));k=40;t=2*pi*np.arange(k)/k;n=unit(c-cast((X*.6-3,H,90),(X*.4,0,-100),('H_Head',)));V=[]
        for s,z in((1.,.05),(.9,.8),(.5,1.),(0.,1.05)):
            for a in t:
                q=cast((X*.6,H+np.sin(a)*ry*s,90),(X*.4+np.cos(a)*rx*s,0,-(90-lay(abs(X),(0,60,100,125),(-55,-40,-10,20)))),('H_Head',));o=unit(q-[0,250,60]);V.append(q+o*lift*z)
        V=np.array(V);b.add(F.world(V),facing(F.world(V),gridf(k,3,True),F.world([[0,250,60]])[0]),col);cs.append((F.world([c])[0],len(V)))
    dot(0,268,9.,10.2,hexc('#a5141a'),.9);dot(0,250.5,2.1,2.4,hexc('#a5141a'))
    for sg in(1,-1):
        for j,(X,H) in enumerate(((27,265),(41,272),(56,277.5),(71,280),(86,279),(100,274),(112,265),(121,253))):dot(sg*X,H,2.9,2.9,hexc('#f3dfc0'));dot(sg*X+.4,H-.6,1.2,1.2,hexc('#b0502e'),.8) if j%2==0 and j<7 else None
    o=b.out('H_Marks','Paint',1.17);c=np.concatenate([np.repeat(c[None],n,0) for c,n in cs]);tie(h,[o],lambda p:c);next(n for n in o.data.materials[0].node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=.6
