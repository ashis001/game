# gear.py: what the foot soldier wears besides the orc's waist: bronze cuirass with hammered fangs, one shoulder plate, bone and bead belt, wraps, horns, tusks, crest, club
from parts import *;from human import mix,raw,unit,surface_normals,resample
pi=np.pi;rng=np.random.default_rng(7);U=1.2
class Bunch:
    """collects surfaces with colours; out() makes one object"""
    def __init__(s):s.V=[];s.F=[];s.C=[];s.n=0
    def add(s,v,f,c):v=np.asarray(v,float);s.V.append(v);s.F+=[tuple(int(i)+s.n for i in q) for q in f];s.C.append(np.broadcast_to(np.asarray(c,float),(len(v),3)));s.n+=len(v);return s
    def surf(s,fn,nu,nv,closed=False,flip=False):
        """fn(u,v arrays) -> points, colours"""
        w=nu if closed else nu+1;v,u=[a.ravel() for a in np.meshgrid(np.arange(nv+1)/nv,np.arange(w)/nu,indexing='ij')];p,c=fn(u,v);i,j=[a.ravel() for a in np.meshgrid(np.arange(nu),np.arange(nv),indexing='ij')];a=j*w+i;b=j*w+(i+1)%w;q=np.stack([a,b,b+w,a+w],1);return s.add(p,q[:,::-1] if flip else q,c)
    def tube(s,path,rad,seg,col,cap=True,shape=None):
        """round rod through the points; rad one per point. shape(angle array)->factor"""
        P=np.asarray(path,float);T=unit(np.gradient(P,axis=0));a=np.array([0,0,1.]) if abs(T[0][2])<.9 else np.array([1.,0,0]);n=unit(np.cross(T[0],a));V=[];t=2*pi*np.arange(seg)/seg;k=1 if shape is None else shape(t)
        for p,d,r in zip(P,T,np.broadcast_to(rad,(len(P),))):n=unit(n-d*(n@d));b=np.cross(d,n);V.append(p+(np.cos(t)[:,None]*n+np.sin(t)[:,None]*b)*(r*k)[:,None] if shape is not None else p+(np.cos(t)[:,None]*n+np.sin(t)[:,None]*b)*r)
        m=len(P);f=[(i*seg+j,i*seg+(j+1)%seg,(i+1)*seg+(j+1)%seg,(i+1)*seg+j) for i in range(m-1) for j in range(seg)]
        if cap:f+=[tuple(range(seg))[::-1],tuple((m-1)*seg+j for j in range(seg))]
        c=np.asarray(col,float);c=np.repeat(c,seg,0) if c.ndim==2 else c;return s.add(np.concatenate(V),f,c)
    def ball(s,c,r,nu,nv,col,axes=np.eye(3)):
        r=np.broadcast_to(r,(3,));fn=lambda u,v:(np.array(c)+(np.c_[np.sin(pi*v)*np.cos(2*pi*u),np.sin(pi*v)*np.sin(2*pi*u),-np.cos(pi*v)]*r)@np.asarray(axes),np.broadcast_to(np.asarray(col,float),(len(u),3)));return s.surf(fn,nu,nv,True)
    def out(s,name,kind=None):
        o=mesh(name,np.concatenate(s.V),s.F);C_=np.concatenate(s.C);b=bmesh.new();b.from_mesh(o.data);bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-7) if kind is None else None;b.to_mesh(o.data);b.free()
        if kind:paint(o,lambda *_:C_,kind,U)
        return o
H=hexc;BR,BRd,BRl=H('#8a5f36'),H('#2a1a0e'),H('#c79a62');BONE,BONEd=H('#cdbb92'),H('#5b4a33');LEA,LEAd=H('#3f281b'),H('#160d09');RED=H('#7a1a15');VER=H('#3f6b58')
def outward(o,centre=None):
    """turn every loose sheet so that it looks away from its middle: inside-out pieces bake black"""
    lab,cnt=pieces(o);p=co(o);v=np.array([q.vertices[0] for q in o.data.polygons]);n=np.array([q.normal for q in o.data.polygons]);c=np.array([q.center for q in o.data.polygons]);a=np.array([q.area for q in o.data.polygons]);l=lab[v];b=bmesh.new();b.from_mesh(o.data);b.faces.ensure_lookup_table();bad=[]
    mid=np.stack([np.bincount(lab,p[:,k],len(cnt))/cnt for k in range(3)],1) if centre is None else np.broadcast_to(centre,(len(cnt),3));s=np.bincount(l,a*((c-mid[l])*n).sum(1),len(cnt));bad=[b.faces[i] for i in np.nonzero(s[l]<0)[0]]
    if bad:bmesh.ops.reverse_faces(b,faces=bad);b.to_mesh(o.data)
    b.free();o.data.update();return o
def make(name,kind,fn,ray=(.006,.018),uv=1.,src=(),**k):
    b=Bunch();fn(b,True);h=b.out('H_'+name,kind);b=Bunch();fn(b,False);l=b.out('L_'+name);cn=k.pop('centre',None);outward(h,cn);outward(l,cn);tag(l,['H_'+name,*src],ray,uv,**k);log(name,len(h.data.polygons),'->',tris(l));return h,l
class Torso:
    """distance of the skin from the body's axis, without the arms"""
    def __init__(s,h):
        from human import base
        P=h.P;arm=sum(h.W.get(a+b,0*P[:,0]) for a in('Left','Right') for b in('UpperArm','LowerArm','Hand'));B=base().B[base().isl=='body'];keep=arm[B].max(1)<.35;s.t=BVHTree.FromPolygons([Vector(q) for q in P],[tuple(q) for q in B[keep].tolist()]);z=np.array(h.J['spine'])[:,2];y=np.array(h.J['spine'])[:,1];s.ax=lambda q:np.interp(q,z[:5],y[:5])
        s.A=np.arange(96)*2*pi/96;s.Z=np.linspace(1.0,1.42,43);R=np.full((43,96),np.nan)
        for i,q in enumerate(s.Z):
            for j,a in enumerate(s.A):
                r=s.t.ray_cast(Vector((np.sin(a)*.6,s.ax(q)-np.cos(a)*.6,q)),Vector((-np.sin(a),np.cos(a),0)),.6)[0]
                if r:R[i,j]=np.hypot(r[0],r[1]-s.ax(q))
        side=np.abs(np.sin(s.A))>.80
        for i in range(43):
            if s.Z[i]>1.20:R[i,side]=np.minimum(R[i,side],R[np.searchsorted(s.Z,1.20)][side]) # no shoulders under the arm holes
            b=np.isnan(R[i]);R[i,b]=np.interp(np.nonzero(b)[0],np.nonzero(~b)[0],R[i,~b],period=96) if (~b).any() else .1
        for _ in range(3):R=(R+np.roll(R,1,1)+np.roll(R,-1,1))/3;R[1:-1]=(R[1:-1]*2+R[2:]+R[:-2])/4
        s.R=R
    def r(s,a,z):
        a=(a%(2*pi))/(2*pi)*96;z=np.clip((z-1.0)/.01,0,41.999);i=z.astype(int);j=a.astype(int)%96;f=z-i;g=a-np.floor(a);R=s.R;k=(j+1)%96;return (R[i,j]*(1-g)+R[i,k]*g)*(1-f)+(R[i+1,j]*(1-g)+R[i+1,k]*g)*f
    def at(s,a,z,off):r=s.r(a,z)+off;return np.c_[np.sin(a)*r,s.ax(z)-np.cos(a)*r,z]
# ---------------------------------------------------------------- cuirass
def cuirass(T):
    lo=lambda a:1.080-.020*np.cos(a)**2*(np.cos(a)>0)
    def hi(a):f=np.cos(a);return np.where(f>0,1.215+.150*ss(.18,.66,f)-.030*ss(.90,1.,f),1.215+.160*ss(.18,.70,-f)-.010*ss(.92,1,-f))
    def relief(a,z,v,l,h_):
        """height and shade of the hammered pattern"""
        x=((a+pi)%(2*pi)-pi);w=x*.15;front=np.cos(a)>0;H_=np.zeros_like(a);dark=np.zeros_like(a)
        # two rows of hanging fangs and a mouth of large fangs on the breast
        for z0,n,ln,wd in((h_-.030,34,.040,.5),(l+.075,30,.034,.5)):
            q=(a/(2*pi)*n)%1-.5;t=(z0-z)/ln;k=(np.abs(q)-.46*(1-np.clip(t,0,1))**.8);e=ss(.05,-.05,k)*(t>0)*(t<1.02);H_+=.0062*e*np.sqrt(np.clip(1-(q/.5)**2,0,1));dark=np.maximum(dark,(np.abs(k)<.07)*(t>-.02)*(t<1.05)*.8);b=np.exp(-((z-z0)/.0035)**2);H_+=.0035*b;dark=np.maximum(dark,.8*np.exp(-((np.abs(z-z0)-.0065)/.002)**2))
        cz=l+.165;d=np.hypot(w/.062,(z-cz)/.054);fr=front*1.
        H_+=fr*(.007*np.exp(-((d-1)/.10)**2)+.010*np.sqrt(np.clip(1-(d/.42)**2,0,1)));dark=np.maximum(dark,fr*(np.exp(-((d-.80)/.05)**2)+np.exp(-((d-1.20)/.05)**2)+np.exp(-((d-.46)/.05)**2))*.8)
        an=np.arctan2(z-cz,w);q=(an/(2*pi)*12)%1-.5;ray_=(d>.48)*(d<.80)*ss(.05,-.05,np.abs(q)-.45*(.82-d)/.34);H_+=fr*.0045*ray_ # a ring of teeth closing on a boss
        rm=np.exp(-((z-l)/.010)**2)+np.exp(-((z-h_)/.010)**2);H_+=.0065*rm;dark=np.maximum(dark,.7*(np.exp(-((z-l-.018)/.003)**2)+np.exp(-((z-h_+.018)/.003)**2)))
        ham=np.sin(a*61+3*np.sin(z*90))*np.sin(z*230+2*np.sin(a*37));H_+=.0003*ham;return H_,np.clip(dark,0,1),ham
    def fn(fine):
        def f(u,v):
            a=2*pi*u;l,h_=lo(a),hi(a);vv=np.clip((v-.06)/.88,0,1);z=l+(h_-l)*vv;inn=np.maximum(ss(.06,0,v),ss(.94,1,v));z=z+.012*ss(.06,0,v)-.012*ss(.94,1,v);off=.017*(1-inn)-.002*inn+.006*np.maximum(np.cos(a),0)*np.sin(pi*vv)
            if fine:H_,dk,ham=relief(a,z,vv,l,h_);off=off+H_*(1-inn);c=mix(BR,BRl,.12*ss(.3,1,ham)+.75*ss(.0025,.008,H_));c=mix(c,BRd,.85*dk);gr=.5+.5*np.sin(a*5+3*np.sin(z*31))*np.sin(z*47+a*3);c=mix(c,VER,.40*ss(.62,.95,gr)*(.4+.6*dk));c=mix(c,LEAd,inn)
            else:c=np.zeros((len(u),3))
            return T.at(a,z,off),c
        return f
    return make('Cuirass','Gold',lambda b,fine:b.surf(fn(fine),*((1100,300) if fine else (30,9)),True,flip=False),ray=(.014,.034),uv=1.25)
# ---------------------------------------------------------------- shoulder plate on the left: three layered lames with a horn edge
def shoulder(h):
    S=np.array(h.J['SH']);E=np.array(h.J['EL']);d=unit(E-S);out=unit(np.array([.75,-.10,.75]));out=unit(out-d*(out@d));fw=np.cross(d,out);fw=fw if fw[1]<0 else -fw
    def f(b,fine):
        for k,(t0,ln,r,op) in enumerate(((.150,.075,.094,1.25),(.085,.085,.100,1.35),(-.060,.150,.101,1.42))):
            def g(u,v,k=k,t0=t0,ln=ln,r=r,op=op):
                a=(u*2-1)*op;vv=np.clip((v-.08)/.84,0,1);inn=np.maximum(ss(.08,0,v),ss(.92,1,v));inn=np.maximum(inn,ss(.965,1,np.abs(u*2-1))*.8);t=t0+ln*vv;dome=np.sqrt(np.clip(1-(np.clip(.0-t,0,1)/.075)**2,.05,1)) if k==2 else 1.;flare=.010*vv**3;rr=(r+flare)*dome;H_=0*u;c=np.zeros((len(u),3))
                if fine:
                    e=np.exp(-((vv-.93)/.05)**2)+np.exp(-((np.abs(u*2-1)-.955)/.025)**2);q=(u*(13 if k<2 else 11))%1-.5;tz=(vv-(.30 if k<2 else .52))/.50;fg=ss(.06,-.06,np.abs(q)-.46*(1-np.clip(tz,0,1))**.8)*(tz>0)*(tz<1);H_=.004*e+.0035*fg;dk=np.clip((np.abs(np.abs(q)-.46*(1-np.clip(tz,0,1))**.8)<.07)*(tz>0)*(tz<1)*.8+np.exp(-((vv-.80)/.02)**2)*.7,0,1)
                    ham=np.sin(u*70+3*np.sin(v*20))*np.sin(v*37+2*np.sin(u*31));c=mix(BR,BRl,.35*ss(.3,1,ham)+.45*np.clip(e,0,1));c=mix(c,BRd,.85*dk);c=mix(c,VER,.35*ss(.6,.95,.5+.5*np.sin(u*9+k)*np.sin(v*7+2)));c=mix(c,LEAd,inn*.8)
                rr=rr+(H_)*(1-inn)-.012*inn;return S+d*t[:,None]+(out*np.cos(a)[:,None]+fw*np.sin(a)[:,None])*rr[:,None],c
            b.surf(g,*((420,130) if fine else (9,4 if k<2 else 5)))
    return make('Shoulder','Gold',f,ray=(.012,.030),uv=1.2,centre=tuple(S))
# ---------------------------------------------------------------- strap that holds it, over the cuirass
def strap(T,h):
    A=np.array(h.J['SH'])
    def f(b,fine):
        def g(u,v):
            a=-1.62+u*(2.35);z=1.140+.205*ss(0,1,u)**.9;w=.017;q=2*v-1;off=.0245+.004*np.sqrt(np.clip(1-q**4,0,1));zz=z+q*w;c=mix(LEA,LEAd,ss(.80,.95,np.abs(q))+.0*u)
            if fine:st=(np.abs(np.abs(q)-.72)<.05)*(np.sin(u*420)>0);c=mix(c,H('#a98a5c'),st*.8);off=off+.0008*st;d=((u*9)%1-.5);k=np.exp(-((d/.07)**2+(q/.45)**2)*1.2);off=off+.005*k;c=mix(c,BRl,ss(.4,.6,k))
            return T.at(a,zz,off),c
        b.surf(g,*((900,40) if fine else (14,1)))
    return make('Strap','Leather',f,ray=(.008,.02),uv=.7,centre=(0,0,1.25))
def braces(T,h):
    """two short leather straps with bronze studs over the shoulders join front and back plate"""
    t=h.tree()
    def f(b,fine):
        for sx in(1,-1):
            A=T.at(np.array([.50*sx]),np.array([1.345]),np.array([.020]))[0];B=T.at(np.array([pi-.50*sx]),np.array([1.355]),np.array([.020]))[0];m=40;P=[]
            for q in np.linspace(0,1,m):
                c=A*(1-q)+B*q+[sx*.052*np.sin(pi*q)**.7,0,0];up=unit(np.array([0,-np.cos(pi*q)*.8,np.sin(pi*q)+.25]));r=t.ray_cast(Vector(c+up*.13),Vector(-up),.3)[0];r=np.array(r) if r else c;P.append((r+up*.007 if .06<q<.94 else c,up))
            Q=np.array([p[0] for p in P]);N_=np.array([p[1] for p in P])
            for _ in range(4):Q[1:-1]=(Q[1:-1]*2+Q[2:]+Q[:-2])/4
            def g(u,v):
                x=u*(m-1);p=np.c_[tuple(np.interp(x,np.arange(m),Q[:,k]) for k in range(3))];o=unit(np.c_[tuple(np.interp(x,np.arange(m),N_[:,k]) for k in range(3))]);T_=unit(np.gradient(Q,axis=0));tg=np.c_[tuple(np.interp(x,np.arange(m),T_[:,k]) for k in range(3))];sd=unit(np.cross(tg,o));q=2*v-1;off=.004*np.sqrt(np.clip(1-q**4,0,1));c=mix(LEA,LEAd,ss(.78,.95,np.abs(q)))
                if fine:c=mix(c,H('#a98a5c'),.8*(np.abs(np.abs(q)-.66)<.06)*(np.sin(u*170)>0));k=np.exp(-(((np.abs(u-.5)-.42)/.035)**2+(q/.42)**2)*1.2);off=off+.007*k;c=mix(c,BRl,ss(.4,.6,k))
                return p+sd*(q*.019)[:,None]+o*off[:,None],c
            b.surf(g,*((300,40) if fine else (8,1)))
    return make('Braces','Leather',f,ray=(.008,.02),uv=.8,centre=(0,0,1.25))
# ---------------------------------------------------------------- belt of bone and beads on the orc's old belt, with a fanged boss over the place of the buckle
def belt(t,h):
    """t: tree of the orc part"""
    y0=h.J['spine'][1][1];n=72;a=2*pi*np.arange(n)/n;zz=lambda a:.985-.030*np.maximum(np.cos(a),0)**2+.004*np.sin(5*a)
    def hit(a,z):
        r=t.ray_cast(Vector((np.sin(a)*.6,y0-np.cos(a)*.6,z)),Vector((-np.sin(a),np.cos(a),0)),.6)[0];return np.hypot(r[0],r[1]-y0) if r else np.nan
    R=np.array([max(hit(x,zz(x)),hit(x,zz(x)+.012),hit(x,zz(x)-.012)) for x in a]);R=np.where(np.isnan(R),np.nanmean(R),R);R=np.maximum(R,(np.roll(R,1)+np.roll(R,-1))/2)
    for _ in range(3):R=(R*2+np.roll(R,1)+np.roll(R,-1))/4
    P=lambda x,o,dz=0:np.array([np.sin(x)*(np.interp(x%(2*pi),np.r_[a,2*pi],np.r_[R,R[0]])+o),y0-np.cos(x)*(np.interp(x%(2*pi),np.r_[a,2*pi],np.r_[R,R[0]])+o),zz(x)+dz])
    def f(b,fine):
        if fine:
            x=0;k=0
            while x<2*pi-.02:
                w=(.150,.062,.050,.062)[k%4];m=x+w/2;c,e=P(m,.010),P(m+.01,.010)-P(m-.01,.010);tx=unit(e);up=np.array([0,0,1.]);nr=np.cross(tx,up);ax=np.array([tx,nr,unit(np.cross(nr,tx))])
                b.ball(c,(w*.5*.19,.0125 if k%4 else .0095,.0130 if k%4 else .0100),20,12,(BONE,BR,RED,BR)[k%4]*(.85+.3*rng.random()),ax);x+=w;k+=1
            b.tube([P(q,.006) for q in np.linspace(0,2*pi,160)],.0045,8,LEAd,False)
        else:
            q=np.linspace(0,2*pi,31)[:-1];pts=np.array([P(x,.008) for x in q]);V=[];
            for x,p in zip(q,pts):o=np.array([np.sin(x),-np.cos(x),0]);V+=[p-o*.012+[0,0,.013],p+o*.014,p-o*.012-[0,0,.013]]
            b.add(V,[(i*3+j,((i+1)%30)*3+j,((i+1)%30)*3+j+1,i*3+j+1) for i in range(30) for j in range(2)],(0,0,0))
        for x,ln in((.62,.052),(.80,.040),(1.0,.048),(-.60,.046),(-.80,.054),(-1.0,.040),(2.6,.045),(2.9,.052),(-2.75,.047)): # hanging fangs
            p=P(x,.016,-.008);o=np.array([np.sin(x),-np.cos(x),0]);q=np.linspace(0,1,14 if fine else 3)[:,None];path=p+q*[0,0,-ln]+o*(.010*np.sin(q*2.2));b.tube(path,(.0085*(1-q[:,0]**1.4)+.0008),16 if fine else 4,mix(BONEd,BONE,ss(-.1,.35,q[:,0])),True)
    make('Belt','Shell',f,ray=(.010,.028),uv=1.1)
    C0=P(0,.0,.070);C0[1]=min(hit(0,z)*-1+y0 for z in(1.0,1.03,1.06))-.004
    def boss(b,fine):
        def g(u,v):
            r=v*.062;t_=2*pi*u;an=(u*10)%1-.5;d=v;H_=.020*(1-d**2)+.004*np.exp(-((d-.90)/.06)**2)+.006*(d<.40)*np.sqrt(np.clip(1-(d/.4)**2,0,1));tt=ss(.05,-.05,np.abs(an)-.46*(.84-d)/.40)*(d>.44)*(d<.84);H_+=.004*tt;dk=np.clip(np.exp(-((d-.42)/.03)**2)+np.exp(-((d-.82)/.025)**2)+.9*(d>.44)*(d<.82)*(1-tt),0,1);c=mix(mix(BR,BRl,.6*tt+.4*(d>.86)),BRd,.85*dk);c=mix(c,RED*1.2,ss(.33,.29,d));return np.c_[C0[0]+np.cos(t_)*r,C0[1]+.010-H_,C0[2]+np.sin(t_)*r],c
        b.surf(g,*((240,70) if fine else (12,3)),True)
    make('Boss','Gold',boss,ray=(.008,.020),uv=1.4,centre=(0,0,1.03))
# ---------------------------------------------------------------- strips wound round shins and forearms
def wind(name,h,parts_,cols,turns,nu,nv,uv=1.,kind='Cloth',band=None):
    """parts_: (A,B,t0,t1,extra cuff). one side; the other is mirrored"""
    t=h.tree()
    def f(b,fine):
        for sx in(1,-1):
            for A,B,t0,t1,thick in parts_:
                A_,B_=np.array(A)*[sx,1,1],np.array(B)*[sx,1,1];d=unit(B_-A_);s1=unit(np.cross(d,[0,1.,0]));s2=np.cross(d,s1);N=48;M=26;R=np.zeros((M,N))
                for i in range(M):
                    c=A_+(B_-A_)*(t0+(t1-t0)*i/(M-1))
                    for j in range(N):
                        q=s1*np.cos(2*pi*j/N)+s2*np.sin(2*pi*j/N);r=t.ray_cast(Vector(c),Vector(q),.14);R[i,j]=(Vector(c)-r[0]).length if r[0] else np.nan
                R=np.where(np.isnan(R),np.nanmedian(R,1)[:,None],R)
                for _ in range(2):R=(R*2+np.roll(R,1,1)+np.roll(R,-1,1))/4;R[1:-1]=(R[1:-1]*2+R[2:]+R[:-2])/4
                def g(u,v):
                    x=u*N%N;i=np.clip(v*(M-1),0,M-1.001);a,k=i.astype(int),x.astype(int)%N;p,q=i-a,x-np.floor(x);r=(R[a,k]*(1-q)+R[a,(k+1)%N]*q)*(1-p)+(R[a+1,k]*(1-q)+R[a+1,(k+1)%N]*q)*p;an=2*pi*u;inn=np.maximum(ss(.05,0,v),ss(.95,1,v));off=np.interp(v,(0,1),thick)*(1-inn)-.003*inn;c=np.zeros((len(u),3))
                    if fine:
                        s_=v*turns+u*sx+.10*np.sin(an+1)+.06*np.sin(3*an+v*9);w=s_%1;off=off+.0050*(w**.7)*(1-inn);idx=np.floor(s_);tone=.5+.5*np.sin(idx*2.4+1);c=mix(hexc(cols[0]),hexc(cols[1]),tone);c=mix(c,hexc(cols[2]),.9*ss(.16,.0,w)+.5*ss(.93,1,w));c=c*(.82+.25*np.sin(w*17+np.sin(an*6)*.7)[:,None]*.5+.09);off=off+.0006*np.sin(w*30+2*np.sin(an*5))
                    if band is not None:
                        for lo_,hi_ in band:e=ss(lo_-.012,lo_+.012,v)*ss(hi_+.012,hi_-.012,v);off=off+.005*e;
                    return A_+(B_-A_)*(t0+(t1-t0)*v)[:,None]+(s1*np.cos(an)[:,None]+s2*np.sin(an)[:,None])*(r+off)[:,None],c
                b.surf(g,*((260,300) if fine else (nu,nv)),True,flip=False)
    H_,L_=make(name,kind,f,ray=(.010,.026),uv=uv);h.wear(L_);return L_
# ---------------------------------------------------------------- head: horns, tusks, crest
def horns(h):
    p,n=h.at(.040,.802);k=h.J['spine'][6][2]-h.J['spine'][5][2]
    K=np.array([(-.03,.10,-.10),(.03,0,.05),(.17,.10,.24),(.32,.36,.40),(.42,.72,.46),(.44,1.08,.42),(.40,1.42,.52)])*k
    from mathutils import geometry
    def crv(m):
        t=np.linspace(0,len(K)-1,m);i=np.minimum(t.astype(int),len(K)-2);f=(t-i)[:,None];q=np.r_[[2*K[0]-K[1]],K,[2*K[-1]-K[-2]]];a,b,c,d=q[i],q[i+1],q[i+2],q[i+3];return p+.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3)
    def f(b,fine):
        m=260 if fine else 10;t=np.linspace(0,1,m);r=.135*k*(1-t**1.25)+.008*k
        if fine:rg=np.sin(t**.8*2*pi*17);r=r*(1+.075*rg*ss(1,.75,t)*ss(.0,.06,t));c=mix(mix(H('#2a2320'),H('#8c7a62'),ss(.02,.45,t)),H('#1b1716'),ss(.72,1,t));c=mix(c,H('#171210'),.6*ss(-.2,-1,rg)*ss(.95,.7,t))
        else:c=np.zeros((m,3))
        for sx in(1,-1):
            q=crv(m)*[sx,1,1];b.tube(q,r,40 if fine else 7,c,True)
    return make('Horns','Shell',f,ray=(.008,.022),uv=1.1)
def tusks(h):
    P=[]
    def f(b,fine):
        for sx in(1,-1):
            p,n=h.at(.0185*sx,.6535,-.004);m=30 if fine else 5;t=np.linspace(0,1,m)[:,None];q=p+n*(.012*np.sin(t*1.9))+np.array([.010*sx,0,.036])*t*h.k*1.15-np.array([0,0,.004]);r=(.0068*(1-t[:,0]**1.8)+.0006)*h.k*1.1;b.tube(q,r,20 if fine else 5,mix(BONEd,BONE*1.1,ss(-.05,.4,t[:,0])),True);P.append((sx,p))
    H_,L_=make('Tusks','Shell',f,ray=(.004,.012),uv=1.3)
    from human import SHAPES,base
    from skeleton import setw
    b=base();I,W=h.carry(np.array([x[1] for x in P[-2:]]),b.B[b.isl=='head']);p=co(L_);L_.shape_key_add(name='Basis',from_mix=False)
    for s in SHAPES:d=(h.D[s][I]*W[:,:,None]).sum(1);K=L_.shape_key_add(name=s,from_mix=False);K.data.foreach_set('co',(p+np.where(p[:,:1]>0,d[0],d[1])).ravel());K.value=0
    setw(L_,{'Head':np.ones(len(p))});return L_
def crest(h):
    t=h.tree();C_=np.array(h.J['EYE'])*[0,1,1]+[0,.075,.035];V=[];F=[];col=[];kind=[];n=46
    for i in range(n):
        s_=i/(n-1);a=np.radians(-52+s_*185);x=((i*.618)%1-.5)*.040;d=np.array([x*2.5,np.sin(a),np.cos(a)]);d=unit(d);r=t.ray_cast(Vector(C_+d*.5+[x,0,0]),Vector(-d),.6)
        if not r[0]:continue
        p=np.array(r[0]);nn=np.array(r[1]);back=np.array([x*3,.75,-.10-.55*s_]);g=unit(nn*(.95-.65*s_)+back*(.65+.5*s_));ln=(.060+.034*np.sin(pi*min(s_*1.15,1))+.010*s_)*(.85+.35*((i*.37)%1));side=unit(np.cross(g,nn)+[1e-6,0,0]);side=side if side[0]>0 else -side;w=.0165;b=len(V);R=(0,.38,.72)
        for q in R:c=p-nn*.004+g*ln*q+np.array([x*.3,.25*q*q*ln,-.42*q*q*ln*(.3+s_)]);ww=w*(1.15-.55*q);up=unit(np.cross(side,g));up=up if up@nn>0 else -up;V+=[c-side*ww,c+up*w*.55,c+side*ww]
        V.append(p+g*ln+np.array([x*.3,.25*ln,-.42*ln*(.3+s_)]))
        for j in range(2):q0=b+j*3;F+=[(q0,q0+1,q0+4,q0+3),(q0+1,q0+2,q0+5,q0+4)]
        q0=b+6;F+=[(q0,q0+1,q0+3),(q0+1,q0+2,q0+3)];k=.8+.4*((i*.71)%1);col.append([*(H('#0d0c10')*k),*(H('#33293a')*k)]);kind.append((b,3,'crest'))
    return strips('L_Crest',V,F,col,kind)
# ---------------------------------------------------------------- club: a short knotted cudgel with bronze bands and studs
CLUB=np.array([1.1,0,1.0])
def club():
    prof=[(-.105,.0),(-.105,.017),(-.085,.024),(-.068,.0175),(.0,.0165),(.08,.0170),(.115,.022),(.165,.030),(.26,.042),(.36,.053),(.425,.055),(.462,.046),(.475,.0)];Z=np.array([p[0] for p in prof]);R=np.array([p[1] for p in prof]);studs=[(z,2*pi*(j+.5*(i%2))/6) for i,z in enumerate((.225,.305,.385)) for j in range(6)]
    def wood(b,fine):
        def g(u,v):
            z=np.interp(v,np.linspace(0,1,len(Z)),Z);a=2*pi*u;r=np.interp(z,Z[1:-1],R[1:-1]);r=np.where(v<1/(len(Z)-1),R[1]*v*(len(Z)-1),r);r=np.where(v>1-1/(len(Z)-1),R[-2]*(1-v)*(len(Z)-1),r);z=np.where(v<1/(len(Z)-1),Z[0]-.004*(1-v*(len(Z)-1)),z);c=np.zeros((len(u),3))
            if fine:
                gr=np.sin(a*7+4*np.sin(z*22)+2*np.sin(a*2));knot=np.exp(-(((a-2)/.5)**2+((z-.27)/.03)**2))+np.exp(-(((a-4.7)/.5)**2+((z-.35)/.03)**2));r=r*(1+.020*gr*(z>.10)+.10*knot*(z>.1))
                lw=(z>-.062)*(z<.105);w=((z*55+u)%1);r=r+lw*(.0010+.0022*np.sin(pi*w));c=mix(mix(H('#4a3020'),H('#7a5534'),.5+.5*gr),H('#20130c'),.6*knot);c=np.where((lw>0)[:,None],mix(LEA*1.2,LEAd,ss(.35,.0,np.sin(pi*w))),c)
            return CLUB+np.c_[np.cos(a)*r,np.sin(a)*r,z],c
        b.surf(g,*((200,520) if fine else (9,len(Z)-1)),True,flip=False)
    b=Bunch();wood(b,True);hw=b.out('H_ClubWood','Wood');b=Bunch();wood(b,False);m=Bunch()
    rr=lambda z:np.interp(z,Z[1:-1],R[1:-1])
    for z,w in((.175,.011),(.430,.012),(-.088,.008),(.112,.006)):
        fn=lambda u,v:(CLUB+np.c_[np.cos(2*pi*u)*(rr(z)+.0065*np.sqrt(np.clip(1-(2*v-1)**4,0,1))),np.sin(2*pi*u)*(rr(z)+.0065*np.sqrt(np.clip(1-(2*v-1)**4,0,1))),z+w*(2*v-1)],mix(BR,BRd,ss(.75,1,np.abs(2*v-1))))
        m.surf(fn,120,14,True)
    for z,a in studs:
        o=np.array([np.cos(a),np.sin(a),0]);c=CLUB+o*(rr(z)-.002)+[0,0,z]
        for B,seg,k in((m,28,16),(b,5,2)):t=np.linspace(0,1,k)[:,None];B.tube(c+o*t*.024,(.0125*np.sqrt(np.clip(1-t[:,0]**2.2,0,1))+.0004) if B is m else np.array([.0125,.0060]),seg,mix(BR,BRl,t[:,0]) if B is m else (0,0,0),True)
    outward(hw);outward(m.out('H_ClubMetal','Gold'));l=outward(b.out('L_Club'));tag(l,['H_ClubWood','H_ClubMetal'],(.007,.020),1.);log('Club',tris(l))
