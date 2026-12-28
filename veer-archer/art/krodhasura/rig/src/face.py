# face.py: Krodhasura's face laid out by hand in rings round the eyes and the open mouth, so it can blink and roar. Used by build.py (shapes) and rig.py (face shapes).
# The face is drawn on a sheet wrapped round the head: s = R * angle round the axis (0, YC), z = height.
import json,os,numpy as np
from parts import *
from mathutils.geometry import delaunay_2d_cdt
HERE=os.path.dirname(os.path.abspath(__file__));J=json.load(open(HERE+'/joints.json'));E=np.array(J['EYE']);ER=.0465
YC=.03;R=.26;SMAX=R*np.radians(51)
wrap=lambda x,y:R*np.arctan2(x,YC-y)
# ---- the mouth: edge of the opening, read from the sculpt (x, height of the upper edge, height of the lower edge)
MX=np.array([0,.025,.05,.075,.1,.1125,.125,.135,.142]);MU=np.array([.684,.684,.681,.671,.655,.643,.625,.608,.590])+3;ML=np.array([.605,.6045,.603,.597,.584,.576,.571,.576,.588])+3;MW=.142
up_=lambda x:np.interp(np.abs(x),MX,MU);lo_=lambda x:np.interp(np.abs(x),MX,ML);mid_=lambda x:(up_(x)+lo_(x))/2
def lid(off,n=24):
    """outline of the right-hand side eye opening (x>0), as x,z, grown by off. Same formula as the sculpt"""
    r=[]
    for k in range(n):
        a=2*np.pi*k/n;u=.0468*np.cos(a);q=1-(u/.047)**2;r.append((u,(.0157 if np.sin(a)>=0 else -.0187)*q))
    r=np.array(r);t=np.roll(r,-1,0)-np.roll(r,1,0);nr=np.c_[t[:,1],-t[:,0]];nr/=np.linalg.norm(nr,axis=1)[:,None]+1e-9;r=r+nr*off
    for _ in range(int(off*260)):r=(r*2+np.roll(r,1,0)+np.roll(r,-1,0))/4
    return np.c_[E[0]+r[:,0],E[2]-.004+.34*r[:,0]+r[:,1]]
def lips(off,n=17):
    """closed ring round the opening, grown by off; starts at the left corner and runs over the top"""
    x=np.sin(np.linspace(-1,1,n)*np.pi/2)*MW;r=np.r_[np.c_[x,up_(x)],np.c_[x[::-1][1:-1],lo_(x[::-1][1:-1])]]
    if off:
        t=np.roll(r,-1,0)-np.roll(r,1,0);nr=np.c_[-t[:,1],t[:,0]];nr/=np.linalg.norm(nr,axis=1)[:,None]+1e-9;r=r+nr*off
        for _ in range(int(off*150)):r=(r*2+np.roll(r,1,0)+np.roll(r,-1,0))/4
    return r
def inpoly(q,P):
    c=False;n=len(P);j=n-1
    for i in range(n):
        if(P[i][1]>q[1])!=(P[j][1]>q[1]) and q[0]<(P[j][0]-P[i][0])*(q[1]-P[i][1])/(P[j][1]-P[i][1])+P[i][0]:c=not c
        j=i
    return c
def build(head):
    T=tree(head)
    def front(x,z):h=T.ray_cast(Vector((x,-1,z)),Vector((0,1,0)));return h[0].y if h[0] else -.1
    def radial(s,z):
        a=s/R;d=Vector((np.sin(a),-np.cos(a),0));h=T.ray_cast(Vector((0,YC,z))+d*1.2,-d);return np.array(h[0]) if h[0] else np.array(Vector((0,YC,z))+d*.2)
    P=[];ed=[];Q=[] # Q: exact place when the ring already knows it
    def ring(pts,where):
        b=len(P);n=len(pts);P.extend(pts);Q.extend(where);ed.extend((b+i,b+(i+1)%n) for i in range(n));return b
    eyes={};EO=(.0012,.0055,.0115,.020)
    for s in(1,-1):
        for k,off in enumerate(EO):
            r=lid(off);w=[np.array((x*s,front(x*s,z) if k else min(front(x*s,z),E[1]-.030),z)) for x,z in r]
            if k==0: # a ray can slip through the rim: use the skin just outside it
                o=lid(.0040);w=[np.array((x*s,front(X_*s,Z_)+.004,z)) for (x,z),(X_,Z_) in zip(r,o)]
            b=ring([(wrap(q[0],q[1]),q[2]) for q in w],w)
            if k==0:eyes[s]=(b,len(r))
    LO=(.0,.009,.021,.036)
    for k,off in enumerate(LO):
        r=lips(off)
        if k==0:o=lips(.006);w=[np.array((x,front(X_,Z_)+.004,z)) for (x,z),(X_,Z_) in zip(r,o)]
        else:w=[np.array((x,front(x,z),z)) for x,z in r]
        b=ring([(wrap(q[0],q[1]),q[2]) for q in w],w)
        if k==0:mb=(b,len(r))
    top=lambda s:3.965-.02*np.abs(s/SMAX);bot=3.462
    border=[(x,bot) for x in np.linspace(-SMAX,SMAX,19)]+[(SMAX,z) for z in np.linspace(bot,top(SMAX),21)[1:-1]]+[(x,top(x)) for x in np.linspace(SMAX,-SMAX,19)]+[(-SMAX,z) for z in np.linspace(top(SMAX),bot,21)[1:-1]]
    ring(border,[None]*len(border))
    have=np.array(P);rn=np.random.default_rng(4);c=np.c_[rn.uniform(0,SMAX,60000),rn.uniform(bot,3.97,60000)];c=c[c[:,1]<top(c[:,0])]
    ex=np.array([(wrap(x,front(x,z)),z) for x,z in lid(.026)]);mx=np.array([(wrap(x,front(x,z)),z) for x,z in lips(.045)]);c=np.array([q for q in c if not inpoly(q,ex) and not inpoly(q,mx)])
    sp=np.where(np.hypot(c[:,0],(c[:,1]-3.765)*.8)<.075,.0115,np.where(c[:,1]<3.53,.030,np.where(c[:,0]>.19,.027,.021)));al=[tuple(q) for q in P]
    for q,s in zip(c,sp):
        if q[0]<s*.45:q=np.array((0.,q[1]))
        if((np.array(al)-q)**2).sum(1).min()>(s*.82)**2:
            al.append(tuple(q));Q.append(None)
            if q[0]>0:al.append((-q[0],q[1]));Q.append(None)
    v,_,f,ov,_,_=delaunay_2d_cdt([Vector(q) for q in al],ed,[],0,1e-7);v=np.array([tuple(q) for q in v]);H=[v_ for v_ in([al[i] for i in range(b,b+n)] for b,n in(eyes[1],eyes[-1],mb))];F=[]
    for t in f:
        m=v[list(t)].mean(0)
        if any(inpoly(m,h) for h in H):continue
        F.append(tuple(t))
    V=[]
    for i,(s,z) in enumerate(v):q=Q[ov[i][0]] if ov[i] else None;V.append(q if q is not None else radial(s,z))
    V=np.array(V);o=mesh('L_Face',V,F);b=bmesh.new();b.from_mesh(o.data);bmesh.ops.recalc_face_normals(b,faces=b.faces)
    if sum(q.normal.y for q in b.faces)>0:bmesh.ops.reverse_faces(b,faces=b.faces)
    b.verts.ensure_lookup_table();lip=b.verts.layers.int.new('lip');uv=b.loops.layers.uv.new('UVMap');sheet={i:(s,z-3.7) for i,(s,z) in enumerate(v)}
    # lid edge: one more ring turned in to the eyeball
    eye_r=[e for e in b.edges if e.is_boundary and all(np.hypot(abs(q.co.x)-E[0],q.co.z-E[2])<.056 for q in e.verts)];new={}
    for q in[g for g in bmesh.ops.extrude_edge_only(b,edges=eye_r)['geom'] if isinstance(g,bmesh.types.BMVert)]:
        c=Vector((E[0]*(1 if q.co.x>0 else -1),E[1],E[2]));q.co=c+(q.co-c).normalized()*(ER+.0012)
    # lips: roll the edge in, then a dark pocket behind it (upper half stays with the skull, lower half goes with the jaw)
    lp_r=[e for e in b.edges if e.is_boundary and all(abs(q.co.x)<.15 and 3.55<q.co.z<3.70 and q.co.y<-.2 for q in e.verts)]
    for q in{q for e in lp_r for q in e.verts}:q[lip]=1 if abs(q.co.z-up_(q.co.x))<abs(q.co.z-lo_(q.co.x)) else 2
    for q in[g for g in bmesh.ops.extrude_edge_only(b,edges=lp_r)['geom'] if isinstance(g,bmesh.types.BMVert)]:
        s=1 if abs(q.co.z-up_(q.co.x))<abs(q.co.z-lo_(q.co.x)) else 2;q[lip]=s;q.co.y+=.022;q.co.z+=(.005 if s==1 else -.004)*(1-(abs(q.co.x)/MW)**4)
    log('face rings: eye edges',len(eye_r),'lip edges',len(lp_r));bmesh.ops.recalc_face_normals(b,faces=b.faces)
    if sum(q.normal.y for q in b.faces)>0:bmesh.ops.reverse_faces(b,faces=b.faces)
    for fc in b.faces:
        for l in fc.loops:
            c=l.vert.co;k=l.vert.index;l[uv].uv=sheet[k] if 0<=k<len(v) else None or (wrap(c.x,c.y)*1.0,c.z-3.7)
    b.to_mesh(o.data);b.free();smooth(o);o['keep_uv']=1
    # inside of the mouth
    ph=np.linspace(0,np.pi,13)
    def half(top):
        g=[]
        for v_ in np.linspace(0,1,6):
            for a in ph:
                x=-np.cos(a)*MW*(1-.35*v_);y0=-.262-.085*np.sin(a)**.8;y=y0+(.02+.17*v_*np.sin(a)**.7);edge=(up_(x)+.005 if top else lo_(x)-.004);hub=3.640;z=edge+(hub+(.03 if top else -.03)*np.sin(a)-edge)*v_**2+(.022 if top else -.022)*np.sin(np.pi*v_)*np.sin(a);g.append((x,y,z))
        w=13;return mesh('up' if top else 'dn',g,[(j*w+i,j*w+i+1,(j+1)*w+i+1,(j+1)*w+i) for j in range(5) for i in range(12)])
    tong=grid('tg',8,6,lambda u,v_:(-.062*np.cos(u*np.pi)*(1-.45*max(0,(.45-v_)/.45)**2),-.312+.15*v_,3.583+.030*np.sin(u*np.pi)*np.sin(min(1,v_*1.4+.2)*np.pi/2)-.006*np.exp(-((u-.5)/.07)**2)));parts=[half(True),half(False),tong]
    for q,c in zip(parts,(1,2,3)):q.data.attributes.new('swatch','INT','FACE').data.foreach_set('value',[c]*len(q.data.polygons))
    m=join(parts,'L_Mouth');m['swatches']=json.dumps([[.020,.0055,.006,.55],[.028,.0065,.007,.5],[.115,.022,.020,.42]])
    return o,m
# ================= face shapes =================
gs=lambda d,r:np.exp(-(d/r)**2);KEYS=['BlinkLeft','BlinkRight','EyesWide','MouthOpen','MouthO','Smile','Sad','BrowUp','Angry'];PIV=(-.035,3.735);JAW=25.
def jaww(p,low=0):
    """how much each point follows the jaw. low: 1 surely lower, -1 surely upper, 0 by its place"""
    ax=np.abs(p[:,0]);k=.045*ss(.085,.150,ax)+.003;w=ss(-k,k,mid_(ax)-p[:,2]);w=np.where(low==1,np.maximum(w,.5+.5*ss(MW,.11,ax)),np.where(low==-1,np.minimum(w,.5-.5*ss(MW,.11,ax)),w))
    return w*ss(-.03,-.15,p[:,1])*(1-ss(3.545,3.475,p[:,2])*ss(-.27,-.15,p[:,1]))
def turnjaw(q,w,deg):a=np.radians(deg)*w;y,z=q[:,1]-PIV[0],q[:,2]-PIV[1];q[:,1]=PIV[0]+y*np.cos(a)-z*np.sin(a);q[:,2]=PIV[1]+z*np.cos(a)+y*np.sin(a)
def lidline(s):
    r=lid(.0012,48);u=r[:,0]-E[0];v=r[:,1]-E[2]-.34*u;a,b=u.argmin(),u.argmax();out=[]
    for k in(v>=np.interp(u,[u[a],u[b]],[v[a],v[b]])-1e-9,v<=np.interp(u,[u[a],u[b]],[v[a],v[b]])+1e-9):i=np.argsort(u[k]);out.append((u[k][i],v[k][i]))
    return out
LID=lidline(1)
def shape(name,p,low=0,rigid=False):
    """the points p in face shape `name`. low as in jaww"""
    q=p.copy();x=p[:,0];ax=np.abs(x);sg=np.where(x>=0,1,-1);y=p[:,1];z=p[:,2];fr=ss(-.10,-.20,y)
    corner=gs(np.hypot(ax-MW,(z-3.588)*.8),.055)*fr;upl=gs(np.maximum(np.abs(z-up_(x)-.02)-.012,0),.02)*(1-ss(.09,.15,ax))*fr*(low!=1)*(z>mid_(x)-.004)
    bz=3.868+.42*(ax-.03)*(ax<.13)+.042*(ax>=.13);brow=gs(np.where(z>bz,(z-bz)/.052,(z-bz)/.022),1)*(1-ss(.13,.19,ax))*fr;inner=1-ss(.03,.10,ax)
    if name=='MouthOpen':turnjaw(q,jaww(p,low),JAW);q[:,2]+=.010*upl;q[:,1]-=.004*upl;ch=gs(np.hypot(ax-.125,z-3.72),.05)*fr;q[:,2]+=.007*ch
    elif name=='MouthO':turnjaw(q,jaww(p,low),11);k=gs(np.hypot(x*.75,(z-3.63)*.9),.12)*fr*(1-.75*ss(3.70,3.75,z));q[:,0]-=x*.30*k;q[:,1]-=.012*k
    elif name=='Smile':q[:,0]+=sg*.014*corner;q[:,2]+=.030*corner;q[:,1]+=.006*corner;ch=gs(np.hypot(ax-.125,z-3.735),.045)*fr;q[:,2]+=.012*ch;q[:,1]-=.006*ch
    elif name=='Sad':q[:,2]-=.020*corner;q[:,0]-=sg*.006*corner;q[:,2]+=brow*(.022*inner-.010*(1-inner));turnjaw(q,jaww(p,low),-3)
    elif name=='BrowUp':q[:,2]+=.022*brow
    elif name=='Angry':
        q[:,2]+=brow*(-.017*inner+.006*(1-inner));q[:,0]-=sg*.007*brow*inner;q[:,1]-=.006*brow*inner;q[:,2]+=.012*upl;n=gs(np.hypot(ax-.045,z-3.80),.028)*fr;q[:,2]+=.006*n;q[:,1]-=.004*n
    elif name in('BlinkLeft','BlinkRight','EyesWide') and not rigid:
        for s in((1,) if name=='BlinkLeft' else (-1,) if name=='BlinkRight' else (1,-1)):
            c=E*[s,1,1];u=(x-c[0])*s;v=z-c[2]-.34*u;up,lo=np.interp(u,*LID[0]),np.interp(u,*LID[1]);r=np.linalg.norm(p-c,axis=1);on=(np.abs(u)<.060)&(y<E[1]+.02)&(np.abs(v)<.07)&(r<.095);hi=v>=(up+lo)/2;wd=1-ss(.044,.060,np.abs(u))
            if name=='EyesWide':k=np.where(hi,1-ss(0,.030,v-up),-(1-ss(0,.020,lo-v)))*on*wd;q[:,2]+=.0085*k*np.where(k<0,.5,1)*np.clip(1-(u/.05)**2,0,1);continue
            x_=np.clip((u+.0468)/.0936,0,1);meet=np.interp(u,[-.0468,.0468],[LID[0][1][0],LID[0][1][-1]])-.0095*(1-np.abs(2*x_-1)**2.4);k=np.where(hi,1-ss(.001,.030,v-up),1-ss(.001,.018,lo-v))*on*wd;dv=np.where(hi,meet-.0012-up,meet+.0006-lo)*k;nv=v+dv
            inside=r<ER+.0032;keep=np.where(inside,ER+.0026,np.maximum(r,ER+np.where(hi,.0065,.0052)));rr=r*(1-k)+keep*k;dz=nv+.34*u;dy=np.sqrt(np.maximum(rr**2-u**2-dz**2,1e-6));mv=k>1e-3;q[mv,2]=c[2]+dz[mv];q[mv,1]=c[1]-dy[mv]
    assert np.isfinite(q).all(),name;return q
def addkeys(o,low=0,groups=None,still=False):
    """low as in jaww (number per point or one number). groups: [(first,last)] pieces that move as one, with their root. still: no change at all (eyeballs)"""
    p=co(o);o.shape_key_add(name='Basis')
    for k in KEYS:
        if still:q=p
        elif groups is None:q=shape(k,p,low)
        else:
            q=p.copy()
            for a,b in groups:
                root=p[a:a+3].mean(0)[None]
                if k in('MouthOpen','MouthO','Sad'): # hair on the jaw turns with it
                    w=jaww(root,0);t=p[a:b].copy();turnjaw(t,np.full(b-a,w[0]),dict(MouthOpen=JAW,MouthO=11,Sad=-3)[k]);q[a:b]=t+(shape(k,root,0,True)-shape_jaw(root,k,w))
                else:q[a:b]+=shape(k,root,0,True)-root
        if k in('Smile','Sad'):q=p+1.4*(q-p) # tusks and teeth cover the mouth, so these two are drawn stronger
        s=o.shape_key_add(name=k,from_mix=False);s.data.foreach_set('co',q.ravel());s.slider_min=0;s.slider_max=1
def addteeth(o,lower):
    """teeth and tusks are hard: they only turn with the jaw"""
    p=co(o);o.shape_key_add(name='Basis')
    for k in KEYS:
        q=p.copy()
        if k in('MouthOpen','MouthO','Sad'):turnjaw(q,lower.astype(float),dict(MouthOpen=JAW,MouthO=11,Sad=-3)[k])
        if k in('Smile','Sad'):q=p+1.4*(q-p) # tusks and teeth cover the mouth, so these two are drawn stronger
        s=o.shape_key_add(name=k,from_mix=False);s.data.foreach_set('co',q.ravel());s.slider_min=0;s.slider_max=1
def shape_jaw(root,k,w):t=root.copy();turnjaw(t,w,dict(MouthOpen=JAW,MouthO=11,Sad=-3)[k]);return t
