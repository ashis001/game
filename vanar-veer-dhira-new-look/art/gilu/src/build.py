# Gilu, stage 1: the detailed sculpt comes in, its light game parts are made. Still 3.8 times life size.
import sys,os,json;from parts import *
W=sys.argv[sys.argv.index('--')+1];clean();S=W+'/sculpt';J=json.load(open(S+'/joints.json'));load_sculpt(S);H=lambda n:D.objects['H_'+n]
for n in('Eyes','Thread','Seed'): # rolled shapes can come out inside out, and the paint stage does not see the inside of a face
    b=bmesh.new();b.from_mesh(H(n).data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(H(n).data);b.free()
A3=lambda k:np.array(J[k],float);norm=lambda v:np.asarray(v,float)/np.linalg.norm(v);rnd=np.random.default_rng(7);pi=np.pi
E,ER,eN,eU,eW,PC,MW=A3('EYE'),J['ER'],A3('eN'),A3('eU'),A3('eW'),A3('PC'),J['MW'];L0,FU,FL,TI=J['L0'],J['FU'],J['FL'],J['TILT'];m0,m1,m2,m3=J['mouth'];F0=J['floor'];NO=A3('nose')
mz=lambda x:m0+m1*np.minimum(np.abs(x),MW)**2+m2*np.exp(-(np.asarray(x)/m3)**2)
# ---------------------------------------------------------------- body: smooth skin half way up the fur
o=dup(H('Body'),'L_Body',500);voxel(o,.011,7);inflate(o,lambda p:.0095*ss(F0+.05,F0+.12,p[:,2])*(1-.55*ss(.72,.66,p[:,2])*(np.abs(p[:,0])>.215)));quad(o,1080)
drop(o,lambda p:p[:,2]>1.055);drop(o,lambda p:p[:,2]<F0+.040);tag(o,['H_Body','H_BodyFur'],(.028,.06),1.0)
# ---------------------------------------------------------------- hands and feet
def two(src,new,vox,n,quads=True,grow=None):
    o=dup(H(src),new,300);lab,c=pieces(o);p=co(o);out=[]
    for s in(1,-1):
        q=dup(o,new+str(s));cut(q,p[:,0]*s<0);voxel(q,vox,1)
        if grow:inflate(q,grow)
        if quads:quad(q,n)
        else:fewer(q,n)
        out.append(q)
    D.objects.remove(o);return join(out,new)
o=two('Hands','L_Hands',.0030,560,False);tag(o,['H_Hands'],(.004,.010),1.5)
ft=lambda p:(np.abs(p[:,0])-J['AN'][0])*J['Fd'][0]+(p[:,1]-J['AN'][1])*J['Fd'][1]
o=two('Feet','L_Feet',.0038,400,False,lambda p:.0050*ss(.16,.09,ft(p))*ss(F0+.012,F0+.03,p[:,2]));tag(o,['H_Feet','H_FeetFur'],(.012,.026),1.15)
# ---------------------------------------------------------------- head: one skin, laid out by hand. Rings round eyes and mouth, even points elsewhere, joined on a ball
hi=tree(H('Head'))
def skin(d): # outermost point of the head in direction d from its middle, and the outward side there
    d=Vector(norm(d));h=hi.ray_cast(Vector(PC)+d*.6,-d);return np.array(h[0]),np.array(h[1])
def eyep(s,a,g,r): # place on a ball round the eye: a = way round the opening, g = 1 on its edge
    l=L0*np.cos(a)*g;f=np.sin(a)*(FU if np.sin(a)>0 else FL)*g+TI*L0*np.cos(a)*min(g,1.3);v=E+r*(np.cos(f)*np.cos(l)*eN+np.cos(f)*np.sin(l)*eU+np.sin(f)*eW);return v*[s,1,1]
def lidd(p): # distance from the edge of the eye opening
    q=np.abs(np.atleast_2d(p)*[1,0,0])+np.atleast_2d(p)*[0,1,1];R_=np.array([eyep(1,a,1,ER+.004) for a in np.linspace(0,2*pi,72,False)]);return np.sqrt(((q[:,None]-R_[None])**2).sum(2).min(1))
nd=lambda p:np.sqrt((p[...,0]*.9)**2+(p[...,1]+.221)**2+((p[...,2]-1.10)*1.15)**2)
P=[];kind=[];pre={} # points, what they are, exact places
def add(p,k,exact=False):P.append(np.asarray(p,float));kind.append(k);(pre.__setitem__(len(P)-1,np.asarray(p,float)) if exact else None);return len(P)-1
NE=22;eyeR={}
for s in(1,-1):
    for j,g in enumerate((1,1.09,1.24,1.47)):
        for i in range(NE):
            a=2*pi*i/NE;p=eyep(s,a,g,ER+.0036)
            if j==3 and abs(p[0])<.02:continue
            q=add(p,'lid%d'%j,j==0)
            if j==0:eyeR.setdefault(s,[]).append(q)
xs=np.linspace(-1,1,21)*MW;line=[]
for x in xs:
    q,_=skin([x-PC[0],-.17,mz(x)-PC[2]])
    for _ in range(8):q,_=skin([x,q[1]-PC[1],mz(x)-PC[2]])
    line.append(add(q,'lip'))
for off,n in((.0062,26),(.0118,26),(.019,24)):
    for i in range(n):
        a=2*pi*(i+.0)/n;x=(MW+off*.8)*np.cos(a);z=mz(np.clip(x,-MW,MW))+off*np.sin(a)-(m2*np.exp(-(x/m3)**2) if off>.007 else 0);q=np.array([x,-.2,z])
        for _ in range(6):q=np.array([x,skin(q-PC)[0][1],z])
        add(q,'ring')
for r,n in((0,1),(.0125,8),(.0245,12)): # the nose
    for i in range(n):
        a=2*pi*(i+.5)/n;x,z=NO[0]+r*1.05*np.cos(a),NO[2]+r*.72*np.sin(a)
        if z<mz(x)+.0225:continue
        q=np.array([x,-.2,z])
        for _ in range(6):q=np.array([x,skin(q-PC)[0][1],z])
        add(q,'nose')
base=len(P);dirs=rnd.normal(size=(26000,3));dirs/=np.linalg.norm(dirs,axis=1)[:,None];cand=np.array([skin(d)[0] for d in dirs]);ld=lidd(cand);n_=nd(cand)
mr=np.array([[x,skin([x,-.17,mz(x)-PC[2]])[0][1],mz(x)] for x in np.linspace(-MW,MW,31)]);md=np.sqrt(((cand[:,None]-mr[None])**2).sum(2)).min(1)
sd=np.where(cand[:,:1]<0,-1,1);q_=cand*np.c_[sd,sd*0+1,sd*0+1]-E;inside=(np.linalg.norm(q_,axis=1)<ER+.003)|(q_@eN>0)&(np.hypot(np.arctan2(q_@eU,q_@eN)/L0,np.arctan2(q_@eW,np.hypot(q_@eU,q_@eN))/FU)<1.15)
ok=~inside&(ld>.0345)&(md>.0255)&(np.linalg.norm(cand-skin(NO-PC)[0],axis=1)>.030);cand=cand[ok];n_=n_[ok];sp=.0120+.0125*ss(.03,.13,n_)+.017*ss(-.02,.10,cand[:,1])+.012*ss(1.0,.95,cand[:,2]);allp=[p for p in P]
for c,s in zip(cand,sp):
    if c[0]<0:continue
    if c[0]<s*.5:c=skin(np.array([0,c[1],c[2]])-PC)[0]
    if ((np.array(allp)-c)**2).sum(1).min()>(s*.86)**2:
        allp.append(c);add(c,'free')
        if c[0]>1e-4:allp.append(c*[-1,1,1]);add(c*[-1,1,1],'free')
P=np.array(P);Dn=(P-PC)/np.linalg.norm(P-PC,axis=1)[:,None];b=bmesh.new();idl=b.verts.layers.int.new('id');bv=[b.verts.new(d) for d in Dn]
for i,v in enumerate(bv):v[idl]=i
bmesh.ops.convex_hull(b,input=bv);bmesh.ops.triangulate(b,faces=b.faces);F=[[v[idl] for v in f.verts] for f in b.faces];b.free()
V3=np.zeros_like(P);Nn=np.zeros_like(P)
for i,d in enumerate(Dn):V3[i],Nn[i]=skin(d)
lo=lidd(V3);fur=ss(.075,.17,nd(V3))*ss(.010,.040,lo);V3+=Nn*(.0085*fur)[:,None]
for i,p in pre.items():V3[i]=p
for i,k in enumerate(kind):
    if k=='lid1':V3[i]=P[i]+(P[i]-E*[np.sign(P[i][0]),1,1])*.012 # keep the soft edge of the lid clean
F=[f for f in F if not any(all(i in set(eyeR[s]) for i in f) for s in(1,-1))]
for i,f in enumerate(F): # outward side
    c=V3[f];F[i]=f if np.cross(c[1]-c[0],c[2]-c[0])@(c.mean(0)-PC)>0 else f[::-1]
o=mesh('L_Head',V3,F);bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();tagv=bm.verts.layers.int.new('lip');sw=bm.faces.layers.int.new('swatch')
rim=[e for e in bm.edges if e.is_boundary];log('head points',len(P),'faces',len(F),'open edges',len(rim),'expected',2*NE)
ri={v for e in rim for v in e.verts};g=bmesh.ops.extrude_edge_only(bm,edges=rim)['geom'] # lids turn in towards the eyeball
for v in g:
    if isinstance(v,bmesh.types.BMVert):
        c=Vector(E*[1 if v.co.x>0 else -1,1,1]);n=Vector(eN*[1 if v.co.x>0 else -1,1,1]);d=(v.co-c).normalized();d=(d+n*.05).normalized();v.co=c+d*(ER+.0004)
    if isinstance(v,bmesh.types.BMFace):v[sw]=4
bm.verts.ensure_lookup_table();L_=[bm.verts[i] for i in line];cutE=[]
for a,c in zip(L_,L_[1:]):
    e=bm.edges.get((a,c));cutE.append(e) if e else log('MOUTH EDGE MISSING',a.index,np.round(a.co,4),np.round(c.co,4),[(kind[e.other_vert(a).index],np.round(e.other_vert(a).co,3)) for e in a.link_edges][:9])
for v in L_:v.co.y-=.0030*(1-(abs(v.co.x)/MW)**4) # closed lips look closed
bmesh.ops.split_edges(bm,edges=cutE);rim=[e for e in bm.edges if e.is_boundary and all(abs(v.co.x)<=MW+1e-4 and v.co.y<-.1 and abs(v.co.z-mz(v.co.x))<1e-3 for v in e.verts)]
up=[e for e in rim if e.link_faces[0].calc_center_median().z>mz(e.link_faces[0].calc_center_median().x)];dn=[e for e in rim if e not in up];log('lip edges',len(cutE),len(up),len(dn))
for es,dz,k in((up,.0040,1),(dn,-.0040,2)):
    for v in {v for e in es for v in e.verts}:v[tagv]=k
    for v in bmesh.ops.extrude_edge_only(bm,edges=es)['geom']:
        if isinstance(v,bmesh.types.BMVert):v[tagv]=k;v.co.y+=.011;v.co.z+=dz*(1-min(1,abs(v.co.x)/MW)**2)
        if isinstance(v,bmesh.types.BMFace):v[sw]=1
bmesh.ops.delete(bm,geom=[f for f in bm.faces if all(v.co.z<.925 for v in f.verts)],context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
uvl=bm.loops.layers.uv.new('UVMap')
for f in bm.faces: # two islands: the front, with more room in its middle, and the back
    c=f.calc_center_median()-Vector(PC);front=c.normalized().dot(Vector((0,-1,0)))>.30
    for l in f.loops:
        d=(l.vert.co-Vector(PC)).normalized();s=-1 if front else 1;t=np.arccos(np.clip(d.y*s,-1,1));a=np.arctan2(d.z,d.x*(1 if front else -1));r=t**.80 if front else t;l[uvl].uv=(r*np.cos(a)*.3+(.5 if front else 1.9),r*np.sin(a)*.3+.5)
bm.to_mesh(o.data);bm.free();smooth(o);o['keep_uv']=1;SW=[[.115,.020,.016,.55],[.46,.125,.115,.42],[.86,.70,.44,.28],[.012,.006,.004,.45]];o['swatches']=json.dumps(SW);tag(o,['H_Head','H_HeadFur'],(.016,.036),1.75);log('head',tris(o))
# ---------------------------------------------------------------- mouth inside: pocket, two long front teeth above and below, tongue
ly=lambda x:np.interp(x,V3[line][:,0],V3[line][:,1]);J['lineY']=[V3[line][:,0].tolist(),V3[line][:,1].tolist()]
def pocket(s):
    def f(u,v):x=-MW*np.cos(u*pi);k=np.sin(u*pi);return(x*(1-.3*v),ly(x)+.0075+.055*v*max(k,0)**.6,mz(x*.92)+s*(.0036+.013*np.sin(v*pi)**.7)*max(k,0)**.5)
    return f
roof=grid('roof',10,3,pocket(1));floor=grid('floor',10,3,pocket(-1));tongue=grid('tongue',6,3,lambda u,v:(-.021*np.cos(u*pi),ly(0)+.017+.030*v+.006*np.cos(u*pi)**2,m0-.0088+.0065*np.sin(u*pi)*np.sin(min(1,v*1.3+.2)*pi/2)))
def tooth(x,z0,z1,w,y,lean): # little rounded chisel, open at the gum
    v=[];f=[]
    for z,k in((z0,.92),(z0+(z1-z0)*.7,1.),(z1,.80)):
        t=(z-z0)/(z1-z0)
        for a,c in((-1,.15),(-.55,-1),(.55,-1),(1,.15)):v.append((x+a*w*k,y+c*.0042+lean*t,z))
    for r in range(2):
        for i in range(3):q=r*4+i;f.append((q,q+1,q+5,q+4) if z1>z0 else(q,q+4,q+5,q+1))
    f.append((8,9,10,11) if z1>z0 else(8,11,10,9));return mesh('tooth',v,f)
t1=[tooth(s*.0082,mz(0)+.0085,mz(0)-.0150,.0078,ly(0)+.0110,-.0012) for s in(1,-1)];t2=[tooth(s*.0062,m0-.0150,m0-.0035,.0058,ly(0)+.0135,.000) for s in(1,-1)]
for q,c,l in[(roof,1,1),(floor,1,2),(tongue,2,2)]+[(t,3,1) for t in t1]+[(t,3,2) for t in t2]:
    a=q.data.attributes.new('swatch','INT','FACE');a.data.foreach_set('value',[c]*len(q.data.polygons));a=q.data.attributes.new('lip','INT','POINT');a.data.foreach_set('value',[l]*len(q.data.vertices))
o=join([roof,floor,tongue]+t1+t2,'L_Mouth');o['swatches']=json.dumps(SW)
# ---------------------------------------------------------------- eyes: the front of each ball
v=[];f=[];uv=[];T=[0,.22,.42,.62,.84,1.08,1.36];n=16
for s in(1,-1):
    b=len(v);N,U=eN*[s,1,1],eU*[s,1,1]*s;c=E*[s,1,1]
    for k,t in enumerate(T):
        for i in range(n if k else 1):a=2*pi*i/n;v.append(c+ER*(np.cos(t)*N+np.sin(t)*np.cos(a)*U+np.sin(t)*np.sin(a)*eW));uv.append((.5+t*.35*np.cos(a)+(s<0)*1.1,.5+t*.35*np.sin(a)))
    for i in range(n):f.append((b,b+1+i,b+1+(i+1)%n))
    for k in range(len(T)-2):
        for i in range(n):q=b+1+k*n;f.append((q+i,q+n+i,q+n+(i+1)%n,q+(i+1)%n))
f=[t if np.cross(np.subtract(v[t[1]],v[t[0]]),np.subtract(v[t[2]],v[t[0]]))@(np.array(v[t[0]])-E*[np.sign(v[t[0]][0]),1,1])>0 else t[::-1] for t in f]
o=mesh('L_Eyes',v,f);l=o.data.uv_layers.new(name='UVMap')
for q in o.data.loops:l.data[q.index].uv=uv[q.vertex_index]
o['keep_uv']=1;tag(o,['H_Eyes'],(.003,.008),1.5)
# ---------------------------------------------------------------- ears, tail, thread, seed
o=two('Ears','L_Ears',.0042,170,False);tag(o,['H_Ears','H_HeadFur'],(.006,.016),1.15)
tc=A3('tailC');tr=np.array(J['tailR']);K=17;ts=(np.linspace(0,1,K)**.94)*40
def ring(u,j):
    i=ts[j];c=np.array([np.interp(i,range(41),tc[:,k]) for k in range(3)]);d=norm([np.interp(min(40,i+1),range(41),tc[:,k])-np.interp(max(0,i-1),range(41),tc[:,k]) for k in range(3)]);u0=norm(np.array([1,0,0])-d*d[0]);s=np.cross(d,u0);r=np.interp(i,range(41),tr)*(1.0+.06*np.sin(j*2.4+u*12))*(1-.45*ss(K-3.2,K-1,j));return c+(np.cos(u*2*pi)*u0+np.sin(u*2*pi)*s)*r+d*.03*ss(K-2.5,K-1,j)
v=[ring(i/12,j) for j in range(K) for i in range(12)]+[ring(0,K-1)*0+np.mean([ring(i/12,K-1) for i in range(12)],0)+norm(tc[-1]-tc[-3])*.045];f=[(j*12+i,j*12+(i+1)%12,(j+1)*12+(i+1)%12,(j+1)*12+i) for j in range(K-1) for i in range(12)]+[((K-1)*12+i,(K-1)*12+(i+1)%12,K*12) for i in range(12)]
o=mesh('L_Tail',v,f);b=bmesh.new();b.from_mesh(o.data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free()
if sum(p.normal.dot(p.center-Vector(tc[int(np.argmin(((tc-np.array(p.center))**2).sum(1)))])) for p in o.data.polygons)<0:o.data.flip_normals()
smooth(o);tag(o,['H_TailCore','H_TailFur'],(.060,.15),1.15,1.3)
th=A3('thread');n=36;v=[];f=[]
for i in range(n):
    c=th[2*i];d=norm(th[(2*i+2)%72]-th[2*i-2]);u=norm(np.cross(d,[0,0,1]));w=np.cross(u,d)
    for k in range(5):a=2*pi*k/5;v.append(c+(np.cos(a)*u+np.sin(a)*w)*.0098)
    f+=[(i*5+k,i*5+(k+1)%5,((i+1)%n)*5+(k+1)%5,((i+1)%n)*5+k) for k in range(5)]
o=mesh('ring',v,f);b=bmesh.new();b.from_mesh(o.data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free();q=dup(H('Thread'),'knot');lab,c=pieces(q);cut(q,c[lab]>3000);fewer(q,150)
o=join([o,q],'L_Thread');tag(o,['H_Thread'],(.005,.014),.75,1.15,['H_Thread']);o=dup(H('Seed'),'L_Seed');voxel(o,.0035,1);fewer(o,130);tag(o,['H_Seed'],(.004,.012),1.5,shade=['H_Seed'])
# ---------------------------------------------------------------- fur, redrawn as strips
SZ={74:(8,8),44:(6,6),56:(6,8)};eT=A3('ear')[1];eC=A3('earC');earn=lambda r:np.linalg.norm(r*[np.sign(r[0]) or 1,1,1]-eC)
cnt={}
def every(k,n,at=0):i=cnt.get(k,0);cnt[k]=i+1;return i%n==at
def headrule(k,r,u):
    if k==74:
        if abs(r[0])<.07:return(1.7,(0,.4,.72),'crown') if every('crown',2) else None
        return(1.9,(0,.4,.72),'tuft') if every('tuft',3) else None
    if earn(r)<.088:return(2.2,(0,.5),'ear') if (r*[np.sign(r[0]),1,1]-eC)@A3('earN')<.003 and every('ear',3) else None
    low=r[2]<1.10 and r[1]<.10;return(2.5,(0,.5),'coat') if u<(.050 if low else .026) and nd(r)>.13 and r[2]>.985 else None
locks(H('HeadFur'),'L_HeadFur',headrule,sizes=SZ)
def bodyrule(k,r,u):
    arm=abs(r[0])>.15 and r[2]>.62;ruff=r[2]>.80 and r[1]<-.02 and not arm;cuff=arm and r[2]<.72
    return(2.0,(0,.5),'coat') if u<(.105 if ruff else .060 if cuff else .026) and r[2]>F0+.09 else None
locks(H('BodyFur'),'L_BodyFur',bodyrule,sizes=SZ)
def tailrule(k,r,u):i=cnt.get('t',0);cnt['t']=i+1;return(4.3,(0,.45),'tail') if i<7040 and i%14==0 or i>=7040 and i%11==0 else None
locks(H('TailFur'),'L_TailFur',tailrule,sizes=SZ)
def soften(n,a,b_,shrink=1.): # strips: root and tip colours closer together, so they read as soft fur and not as scales
    o=D.objects[n];d=json.loads(o['locks']);c=np.array(d['col']);R0,T0=c[:,:3].copy(),c[:,3:].copy();c[:,:3]=R0+(T0-R0)*a;c[:,3:]=T0+(R0-T0)*b_;d['col']=c.round(5).tolist();o['locks']=json.dumps(d);p=co(o)
    for st,n_,t in d['kind']:m=p[st:st+3].mean(0);q=p[st:st+n_*3+1];ax=q[-1]-m;p[st:st+n_*3+1]=q-np.outer(np.clip((q-m)@ax/(ax@ax),0,1),ax)*(1-(shrink(m) if callable(shrink) else shrink))
    put(o,p)
o=D.objects['L_TailFur'];d=json.loads(o['locks']);p=co(o) # comb the tail: tips lie closer to it and run along it, the last ones close to a brush point
for st,n_,t in d['kind']:
    q=p[st:st+n_*3+1];m=q[:3].mean(0);L=np.linalg.norm(q[-1]-m);k=np.clip(np.linalg.norm(q-m,axis=1)/L,0,1);i=np.argmin(((tc[None]-m)**2).sum(2));T=tc[min(40,i+1)]-tc[max(0,i-1)];T/=np.linalg.norm(T);e=float(ss(30,40,i));r=q-tc[i];r-=np.outer(r@T,T);p[st:st+n_*3+1]=q-r*(k*(.24+.16*e))[:,None]+np.outer(k*L*(.18+.24*e),T)
put(o,p)
soften('L_TailFur',.78,.52,lambda m:.92-.12*float(ss(20,39,np.argmin(((tc-m)**2).sum(1)))));soften('L_BodyFur',.35,.1);soften('L_HeadFur',.25,.0)
V=[];F=[];col=[];kd=[];dk,ti=hexc('#33231a'),hexc('#d8c09a') # whiskers
for s in(1,-1):
    for x,z,l,up,fw in((.034,.0165,.170,.34,.10),(.040,.012,.205,.12,.02),(.043,.006,.195,-.10,-.02),(.037,.001,.160,-.32,.04),(.026,.013,.120,.52,.25)):
        z=mz(MW)+z+.004;q=skin(np.array([x*s,-.17,z])-PC)[0]
        for _ in range(5):q=skin(np.array([x*s,q[1],z])-PC)[0]
        d=norm([s*1.,.30-fw,up]);w=norm(np.cross(d,[0,1,.2]));b=len(V)
        for t,k in((0,1.),(.36,.8),(.70,.55)):c=q+d*l*t+np.array([0,.045,-.050])*l*t*t*3;V+=[c-w*.0026*k,c+np.cross(w,d)*.0012,c+w*.0026*k]
        V.append(q+d*l+np.array([0,.045,-.050])*l*3)
        for i in range(2):a=b+i*3;F+=[(a,a+1,a+4,a+3),(a+1,a+2,a+5,a+4)]
        a=b+6;F+=[(a,a+1,a+3),(a+1,a+2,a+3)];col.append([*dk,*ti]);kd.append((b,3,'whisker'))
strips('L_Whiskers',V,F,col,kd)
json.dump(J,open(W+'/joints.json','w'));save(W+'/1_parts.blend')
