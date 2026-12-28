# Stage 1: light parts from the approved sculpt (../Krodhasura_sculpt.blend is only read). Parts that exist twice (legs, shoulder guards, horns, hip plates)
# are made once here, painted once, and copied to the other side in rig.py: that doubles the sharpness of the sheet.
import sys,os,json,subprocess
HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from parts import *;import face
W=sys.argv[sys.argv.index('--')+1];SCULPT=os.path.join(HERE,'../../Krodhasura_sculpt.blend');MARKS=os.environ.get('KRO_MARKS','paint');clean()
sys.stdout.flush();subprocess.run([os.environ.get('NODE','node'),HERE+'/joints.mjs',W+'/hands'],check=True,stdout=subprocess.DEVNULL);J=face.J
with D.libraries.load(SCULPT) as(a,b):b.objects=[n for n in a.objects if n not in('Backdrop','Stand','Floor')]
for o in list(b.objects):
    if o.type!='MESH':D.objects.remove(o);continue
    link(o);n=o.name.split('.')[0];o.name='H_'+n;o.parent=None;o.matrix_world.identity()
S=lambda n:D.objects['H_'+n];ar=np.array
# ---------------------------------------------------------------- no blood: rust on the blade, war paint on the skin (only in this working copy)
def colours(o):c=np.empty(len(o.data.vertices)*4,np.float32);o.data.color_attributes['Color'].data.foreach_get('color',c);return c.reshape(-1,4)
def setcol(o,c):o.data.color_attributes['Color'].data.foreach_set('color',np.clip(c,0,None).astype(np.float32).ravel())
def noise3(p,f,seed=0):
    from mathutils import noise as N;return ar([N.noise(Vector(q)*f+Vector((seed,0,0))) for q in p])
def polyline(L,x,z):
    """distance to the nearest mark and how far along it (0..1) each point is"""
    d=np.full(len(x),9.);t=np.zeros(len(x))
    for l in L:
        n=len(l)-1
        for i in range(n):
            (ax,az),(bx,bz)=l[i],l[i+1];ex,ez=bx-ax,bz-az;k=((x-ax)*ex+(z-az)*ez)/(ex*ex+ez*ez);k0=np.clip(k,0,1);q=np.hypot(x-ax-ex*k0,z-az-ez*k0);m=q<d;d=np.where(m,q,d);t=np.where(m,(i+k0)/n,t)
    return d,t
red=lambda c:np.clip((c[:,0]/(c[:,1]+c[:,2]+1e-4)-.85)/1.2,0,1)
if MARKS!='sculpt':
    o=S('Khadga');c=colours(o);p=co(o);n=1160;k=red(c)*(p[:,0]<-1.0);i=np.nonzero(k>.02)[0];r=noise3(p[i],26);r2=noise3(p[i],95,5);rust=hexc('#6e3d20')*(1+.55*r[:,None])+hexc('#a8602c')*np.clip(r2,0,1)[:,None]*.5
    steel=hexc('#8b857c');g=np.clip(k[i]*1.25-.10+.30*r2,0,.82)[:,None];c[i,:3]=steel*(1-g)+np.clip(rust,.004,1)*g;setcol(o,c);log('blade points turned to rust',len(i))
    o=S('Mace');c=colours(o);k=red(c)>.12;log('mace reddish points',int(k.sum()))
    o=S('Body');c=colours(o);p=co(o);fr=p[:,1]<.02;z=p[:,2];d=np.full(len(p),9.);t=np.zeros(len(p))
    for on,L in((fr,J['SC']),(fr,J['armSc']),(~fr,J['SB'])):
        x=np.abs(p[:,0]) if False else p[:,0];d1,t1=polyline(L,x,z);m=on&(d1<d);d=np.where(m,d1,d);t=np.where(m,t1,t)
    nb=np.nonzero((d<.085)&(z<3.35))[0];c0=c.copy() # first take the wound colour out: skin tone of the points around it
    far=(d>.034)&(d<.09)&(z<3.35)
    from mathutils.kdtree import KDTree
    fi=np.nonzero(far)[0];kd=KDTree(len(fi));[kd.insert(p[q],j) for j,q in enumerate(fi)];kd.balance()
    for q in nb:
        if d[q]<.034:h=kd.find_n(p[q],8);c[q,:3]=np.mean([c0[fi[j],:3] for _,j,_ in h],0)
    e=noise3(p[nb],22,2)*.007+noise3(p[nb],120,7)*.003;wd=.031*np.clip(np.minimum(t[nb]*9+.55,(1-t[nb])*5+.35),0,1)**.5;dry=np.clip(noise3(p[nb]*ar([1,1,1]),75,3)*2.2-.25,0,1)*ss(.45,1.,t[nb]);a=ss(.003,-.0015,d[nb]+e-wd)*(.96-.60*dry);c[nb,:3]=c[nb,:3]*(1-a[:,None])+hexc('#3a100c')*a[:,None];setcol(o,c);log('war paint points',int((a>.3).sum()))
    for n_ in('Straps','Pauldrons','Bracers','Greaves','Tassets'):pass
_few=fewer
def fewer(o,count):
    """the reducer sometimes stops early: ask again"""
    for _ in range(8):
        n0=tris(o);_few(o,count);b=bmesh.new();b.from_mesh(o.data);seen=set();kill=[]
        for f in b.faces: # flaps: two faces on the same three points
            k=frozenset(v.index for v in f.verts)
            if k in seen:kill.append(f)
            seen.add(k)
        for e in b.edges:
            if len(e.link_faces)>2:kill+=sorted(e.link_faces,key=lambda f:f.calc_area())[:len(e.link_faces)-2]
        bmesh.ops.delete(b,geom=list(set(kill)),context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS');b.to_mesh(o.data);b.free();n=tris(o)
        if n<=count*1.06 or n==n0:break
    lab,cnt=pieces(o)
    if (cnt<5).any():cut(o,cnt[lab]<5)
    if n>count*1.15:log('REDUCER STUCK',o.name,n,'wanted',count)
    return o
# ---------------------------------------------------------------- open hands (see joints.mjs)
P_=lambda n,k,t:np.fromfile('%s/hands/hand_%s.%s'%(W,n,k),t)
for n in('Left','Right','Third'):
    v=P_(n,'p',np.float32).reshape(-1,3);f=P_(n,'f',np.int32).reshape(-1,4);o=mesh('H_Hand'+n,v,f.tolist());o.data.color_attributes.new('Color','FLOAT_COLOR','POINT').data.foreach_set('color',P_(n,'c',np.float32));o.data.materials.append(S('Hands').data.materials[0]);o['no_shadow']=1
# ---------------------------------------------------------------- tools for parts that were made of rings
PC_={}
def pcs(n):
    if n not in PC_:o=S(n);lab,cnt=pieces(o);PC_[n]=(co(o),np.r_[0,np.cumsum(cnt)],cnt)
    return PC_[n]
def ringed(n,k,ns):
    """piece k of part n as rings: (rows, ns, 3) and its last point (the tip)"""
    p,st,cnt=pcs(n);q=p[st[k]:st[k+1]];r=(len(q)//ns);return q[:r*ns].reshape(r,ns,3),(q[-1] if len(q)-r*ns else None)
class Tubes:
    """many light tubes in one mesh, each with its own flat strip on the sheet"""
    def __init__(s):s.V=[];s.F=[];s.U=[];s.n=0;s.first=[]
    def tube(s,g,around,rows,tip=None,grow=None,turn=0,base=None):
        ns=g.shape[1];ix=[int(round(turn+i*ns/around))%ns for i in range(around)];b=s.n;q=g[np.ix_(rows,ix)];m=q.mean(1,keepdims=True);q=m+(q-m)*(grow or 1/np.cos(np.pi/around)**.55);s.first.append(b);s.V+=q.reshape(-1,3).tolist();s.n+=len(rows)*around;L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(m[:,0],axis=0),axis=1))];w=[np.linalg.norm(q[j]-np.roll(q[j],1,0),axis=1).sum()/around for j in range(len(rows))]
        for j in range(len(rows)-1):
            for i in range(around):s.F.append((b+j*around+i,b+j*around+(i+1)%around,b+(j+1)*around+(i+1)%around,b+(j+1)*around+i));c=around/2;W_=max(w);s.U.append([((i-c)*W_,L[j]),((i+1-c)*W_,L[j]),((i+1-c)*W_,L[j+1]),((i-c)*W_,L[j+1])])
        if tip is not None:
            s.V.append(list(tip));t=s.n;s.n+=1;e=np.linalg.norm(ar(tip)-m[-1,0]);j=len(rows)-1;W_=max(w)
            for i in range(around):c=around/2;s.F.append((b+j*around+i,b+j*around+(i+1)%around,t));s.U.append([((i-c)*W_,L[-1]),((i+1-c)*W_,L[-1]),((i+.5-c)*W_,L[-1]+e)])
        return s
    def out(s,name):
        o=mesh(name,s.V,s.F);u=o.data.uv_layers.new(name='UVMap').data;u.foreach_set('uv',ar([c for f in s.U for c in f]).ravel());o['keep_uv']=1;fix(o);return o
def fix(o):
    """all faces look outwards (each piece is closed or nearly so)"""
    b=bmesh.new();b.from_mesh(o.data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free();return o
def pick(n,ks,name):
    """a copy holding only pieces ks of part n"""
    p,st,cnt=pcs(n);o=dup(S(n),name);k=np.ones(len(p),bool)
    for i in ks:k[st[i]:st[i+1]]=False
    return cut(o,k)
def noback(o,out,lim=-.45):
    heal(o)
    """drop the hidden back of a plate: faces that look against out(points)"""
    m=ar([list(f.center) for f in o.data.polygons]);n=ar([list(f.normal) for f in o.data.polygons]);d=np.array(out(m),float);d/=np.linalg.norm(d,axis=1)[:,None]+1e-9;kill=(n*d).sum(1)<lim;b=bmesh.new();b.from_mesh(o.data);b.faces.ensure_lookup_table();bmesh.ops.delete(b,geom=[b.faces[i] for i in np.nonzero(kill)[0]],context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS');b.to_mesh(o.data);b.free();lab,cnt=pieces(o);return cut(o,cnt[lab]<40)
def dropface(o,test):
    m=ar([list(f.center) for f in o.data.polygons]);t=test(m);b=bmesh.new();b.from_mesh(o.data);b.faces.ensure_lookup_table();bmesh.ops.delete(b,geom=[b.faces[i] for i in np.nonzero(t)[0]],context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS');b.to_mesh(o.data);b.free();return o
def limb(a,b):a,b=ar(a),ar(b);return lambda m:m-(a+np.clip((m-a)@(b-a)/((b-a)@(b-a)),0,1)[:,None]*(b-a))
AR={n:{k:ar(v) for k,v in a.items() if k in('SH','EL','WR')} for n,a in J['arms'].items()}
def T_(o,src,ray=(.018,.05),uv=1.,**k):return tag(o,['H_'+s for s in src],ray,uv,**k)
# ---------------------------------------------------------------- skin
o=dup(S('Body'),'L_Body');voxel(o,.0115,1);quad(o,3500)
t_=tree(S('Body'));q=co(o);far_=0. # the reducer rounds the form off: back onto the sculpted skin
for i,v in enumerate(q):
    h=t_.find_nearest(v)
    if h[0] is not None and h[3]<.09:q[i]=h[0];far_=max(far_,h[3])
put(o,q);log('body points back onto the skin, furthest %.3f m'%far_)
def hidden(m):
    k=(m[:,2]<2.19)&(np.abs(m[:,0])<.52);k|=m[:,2]>3.407
    for n,(a,b) in dict(Right=(.24,1.2),Third=(.32,1.2),Left=(.62,1.2)).items():
        E_,W_=AR[n]['EL'],AR[n]['WR'];d=W_-E_;t=(m-E_)@d/(d@d);r=np.linalg.norm(m-E_-t[:,None]*d,axis=1);k|=(t>a)&(t<b)&(r<.2)
    return k
dropface(o,hidden);T_(o,['Body','Head'],(.03,.085),.95)
o=voxel(dup(S('Head'),'L_Scalp'),.012,3);isear=lambda m:(np.abs(m[:,0])>.192)&(np.linalg.norm(np.c_[np.abs(m[:,0]),m[:,1:]]-ar([.27,-.03,3.86]),axis=1)<.21)&(m[:,2]>3.70)&(m[:,2]<4.04)
drop(o,isear);voxel(o,.016,4);quad(o,460);fa=lambda m:(np.abs(np.arctan2(m[:,0],face.YC-m[:,1]))<np.radians(47))&(m[:,2]>3.485)&(m[:,2]<3.93)&(m[:,1]<-.1);inflate(o,-.003);dropface(o,lambda m:fa(m)|(m[:,2]<3.412));q=co(o);lw=ss(3.45,3.41,q[:,2]);q[:,2]-=.035*lw;q[:,:2]-=(q[:,:2]-ar([0,.05]))*.02*lw[:,None];put(o,q);T_(o,['Head'],(.025,.06),.45,shade=['H_Head','H_Dreads','H_Beard'])
o=voxel(dup(S('Head'),'L_Ear'),.007,1);dropface(o,lambda m:~((m[:,0]>.182)&(np.linalg.norm(m-ar([.27,-.03,3.86]),axis=1)<.21)&(m[:,2]>3.70)&(m[:,2]<4.04)));fewer(o,230);T_(o,['Head'],(.01,.03),.9)
fc,mo=face.build(S('Head'));T_(fc,['Head'],(.012,.035),2.2)
for n in('Left','Right','Third'):
    o=voxel(dup(D.objects['H_Hand'+n],'L_Hand'+n),.0075,1);quad(o,660);A=AR[n];d=(A['WR']-A['EL'])/np.linalg.norm(A['WR']-A['EL']);dropface(o,lambda m:(m-A['WR'])@d<-.135);T_(o,['Hand'+n],(.012,.035),1.15,shade=['H_Hand'+n])
o=voxel(dropface(dup(S('Feet'),'L_Foot'),lambda m:m[:,0]<0),.0075,1);quad(o,620);dropface(o,lambda m:m[:,2]>.37);T_(o,['Feet'],(.012,.035),1.0)
t=Tubes();[t.tube(*(lambda g,e:(g,5,[0,6,12,g.shape[0]-3],e))(*ringed('Claws',k,14))) for k in range(15)];T_(t.out('L_Claws'),['Claws'],(.008,.02),.8)
t=Tubes();[t.tube(*(lambda g,e:(g,6,[1,7,13,g.shape[0]-3],e))(*ringed('Toe_claws',k,16))) for k in range(5)];T_(t.out('L_Toe_claw'),['Toe_claws'],(.008,.02),.8)
# ---------------------------------------------------------------- eyes, teeth, horns, hair
v=[];f=[];uv=[];TT=[0,.17,.34,.52,.72,.95,1.2,1.45];n=18 # eyeballs share one round picture
for s in(1,-1):
    b=len(v);cE=ar(J['EYE'])*[s,1,1]
    for k,a in enumerate(TT):
        for i in range(n if k else 1):q=2*np.pi*i/n;v.append(cE+face.ER*ar([np.sin(a)*np.cos(q),-np.cos(a),np.sin(a)*np.sin(q)]));uv.append((.05+a*.04*np.cos(q),.05+a*.04*np.sin(q)))
    f+=[(b,b+1+i,b+1+(i+1)%n) for i in range(n)]+[(b+1+k*n+i,b+1+(k+1)*n+i,b+1+(k+1)*n+(i+1)%n,b+1+k*n+(i+1)%n) for k in range(len(TT)-2) for i in range(n)]
o=fix(mesh('L_Eyes',v,f));u=o.data.uv_layers.new(name='UVMap').data
for l in o.data.loops:u[l.index].uv=uv[l.vertex_index]
o['keep_uv']=1;T_(o,['Eyes'],(.006,.014),1.2)
t=Tubes();up=[0,1,2,3,4,10,11,12,13,14]
for k in range(20):
    ns=22 if k in(9,19) else 14 if k in(2,12) else 14;g,e=ringed('Teeth',k,ns);R_=g.shape[0]
    if ns==22:t.tube(g,9,[2,7,13,19,25,30,R_-2],e)
    elif k in(2,12):t.tube(g,5,[0,5,9,R_-3],e)
    else:t.tube(g,6,[0,8,14,R_-1],e)
o=t.out('L_Teeth');lowt=np.zeros(t.n)
for k in range(20):
    if k not in up:lowt[t.first[k]:(t.first[k+1] if k<19 else t.n)]=1
o['lower']=[int(q) for q in lowt];T_(o,['Teeth'],(.008,.02),1.1)
g,e=ringed('Horns',1,40);t=Tubes();rows=[0]
for k in range(24):
    for fr_ in(.12,.72):
        j=int(round((k+fr_)/24*260))
        if k<14 or(k<19 and fr_>.5) or(k>=19 and k%2 and fr_>.5):rows.append(j)
t.tube(g,9,rows+[256],e);T_(t.out('L_Horn'),['Horns'],(.014,.035),.9)
t=Tubes();dr=[]
for k in range(67):
    g,e=ringed('Dreads',k,12);fr_=k>=59;zz=g.mean(1);first=max(0,int(np.argmax(zz[:,2]<4.02))) if not fr_ else 0;rows=sorted({int(round(first+(71-first)*q)) for q in((0,.12,.25,.38,.52,.66,.8,.92,1) if fr_ else(0,.17,.36,.56,.78,1))});t.tube(g,6 if fr_ else 4,rows,e,grow=1.12);dr.append(k)
o=t.out('L_Dreads');o['first']=t.first;T_(o,['Dreads'],(.018,.05),.42,gain=1.45)
def fr3(src,name,rule,seed):o=locks(src,name,rule,seed);return o
fr3(S('TopHair'),'L_TopHair',lambda k,r,u:(2.1,(0,.5),'top') if u<.40 else None,3)
def beard(k,r,u):
    if k==90:return(1.7,(0,.34,.68),'chin') if u<.8 else None
    if k==44:return(1.5,(0,.5),'brow') if u<.72 else None
    return(2.5,(0,.5),'beard') if u<(.24 if abs(r[0])>.10 else .32) else None
fr3(S('Beard'),'L_Beard',beard,5)
o=dup(S('Rings'),'x');D.objects.remove(o);t=Tubes()
def loop(g,around,cols):
    """a closed ring (torus) made light: g rows along the ring"""
    t.tube(g,around,[int(round(i*(g.shape[0]-1)/cols)) for i in range(cols+1)])
for k in(0,1):loop(ringed('Rings',k,10)[0],4,12)
bead=[]
for k in range(2,23):
    g,e=ringed('Rings',k,18)
    if k<8 or k%2==0:t.tube(g,6,[2,6,10,14,18,g.shape[0]-3] if k<8 else [2,8,14,g.shape[0]-3]);bead.append(k)
o=t.out('L_Rings');o['first']=t.first;q=co(o);f_=list(t.first)+[len(q)]
for a_,b_ in list(zip(f_[:-1],f_[1:]))[2:]:q[a_:b_]=q[a_:b_].mean(0)+(q[a_:b_]-q[a_:b_].mean(0))*1.14 # hair beads: the light strands are a little thicker
put(o,q);T_(o,['Rings'],(.008,.02),.6)
t=Tubes();[t.tube(ringed('Cords',k,10)[0],4,list(range(0,201,8 if k==0 else 7))) for k in(0,1)]
T_(t.out('L_Cords'),['Cords'],(.008,.02),.5)
t=Tubes()
for k in range(34):
    p,st,cnt=pcs('Tooth_necklace')
    if cnt[k]==296:g,e=ringed('Tooth_necklace',k,14);t.tube(g,6 if k in(0,) else 5,[0,6,13,g.shape[0]-3],e)
    else:g,e=ringed('Tooth_necklace',k,12);t.tube(g,5,[2,5,8])
T_(t.out('L_Necklace'),['Tooth_necklace'],(.008,.02),.6)
t=Tubes();[t.tube(ringed('Necklace_caps',k,24)[0],9,[0,5,10,15,20]) for k in(0,1)];T_(t.out('L_Caps'),['Necklace_caps'],(.008,.02),.8)
# ---------------------------------------------------------------- crown, shoulder guards
o=pick('Crown',[0],'L_Crown');noback(o,lambda m:np.c_[m[:,0],m[:,1]+.03,0*m[:,0]],-.5);fewer(o,1900);q=fewer(noback(pick('Crown',[1],'sk'),lambda m:np.tile([0,-1,0],(len(m),1)),-.2),260);T_(join([o,q],'L_Crown'),['Crown'],(.010,.03),1.5)
PCn=ar(J['PC']);o=noback(pick('Pauldrons',[0],'L_Guard'),lambda m:m-PCn,-.3);fewer(o,520);q=noback(pick('Pauldrons',[1],'cr'),lambda m:m-PCn+ar([.25,-.2,0]),-.35);fewer(q,420);l=noback(pick('Pauldrons',[2],'li'),lambda m:np.tile([.82,-.55,.12],(len(m),1)),-.35);fewer(l,1250);T_(join([o,q,l],'L_Guard'),['Pauldrons'],(.014,.035),1.2)
V=[];F=[];U=[]
for k in range(3,111): # lion's mane: every lock again, three points across
    g,e=ringed('Pauldrons',k,14);b=len(V);ln=np.linalg.norm(e-g[0].mean(0))
    for r_,tt in((0,0),(5,.42),(9,.75)):
        w=g[r_];m=w.mean(0);lo_,hi_=(w[4]+w[3])/2,(w[-4]+w[-3])/2;V+=[m+(hi_-m)*1.15,w[7],m+(lo_-m)*1.15];ww=np.linalg.norm(hi_-lo_)*.62;U+=[(-ww,tt*ln),(0,tt*ln),(ww,tt*ln)]
    V.append(e);U.append((0,ln))
    for i in(0,1):q0=b+i*3;F+=[(q0,q0+1,q0+4,q0+3),(q0+1,q0+2,q0+5,q0+4)]
    q0=b+6;F+=[(q0,q0+1,q0+3),(q0+1,q0+2,q0+3)]
o=mesh('L_Mane',V,F);N_=ar([.82,-.55,.12]);nn=ar([list(f_.normal) for f_ in o.data.polygons]);log('mane faces looking out',float(((nn@N_)>0).mean()))
if ((nn@N_)>0).mean()<.5:o.data.flip_normals()
u=o.data.uv_layers.new(name='UVMap').data
for l_ in o.data.loops:u[l_.index].uv=U[l_.vertex_index]
o['keep_uv']=1;T_(o,['Pauldrons'],(.012,.03),.75)
o=noback(pick('Pauldrons',[222,223,224],'L_Lames'),lambda m:np.where((m[:,0]>0)[:,None],limb(AR['Left']['SH'],AR['Left']['EL'])(m),limb(AR['Right']['SH'],AR['Right']['EL'])(m)),-.3);fewer(o,720);T_(o,['Pauldrons'],(.012,.03),1.)
t=Tubes();[t.tube(*(lambda g,e:(g,4,[1,6,g.shape[0]-3],e))(*ringed('Lion_fangs',k,14))) for k in range(6)];g,e=ringed('Lion_fangs',6,24);t.tube(g,8,[1,8,16,24,32,40,47],e);T_(t.out('L_Fangs'),['Lion_fangs'],(.008,.022),.8)
# ---------------------------------------------------------------- straps, wraps, bracers
o=fewer(noback(pick('Straps',[0,1],'L_Straps'),lambda m:m-ar([0,.02,2.95]),-.55),620);T_(o,['Straps'],(.012,.03),.9)
st=tree(S('Straps'));wr=[]
for n,(a,b,sp) in dict(Right=(.045,.93,(2,9)),Third=(.13,.93,(9,16)),Left=(.44,.93,(16,20))).items(): # leather wraps: one sleeve that touches the outside of every band
    E_,W_=AR[n]['EL'],AR[n]['WR'];d=W_-E_;L=np.linalg.norm(d);d=d/L;x=np.cross(d,[0,0,1.]) if abs(d[2])<.9 else np.cross(d,[0,1.,0]);x/=np.linalg.norm(x);y=np.cross(d,x);p,s0,cnt=pcs('Straps');q=p[s0[sp[0]]:s0[sp[1]]];ti=(q-E_)@d/L;t0,t1=np.percentile(ti,1),np.percentile(ti,99);nr=15 if n!='Left' else 11;g=[]
    for j in range(nr):
        tt=t0+(t1-t0)*j/(nr-1);c=E_+d*tt*L;row=[]
        for i in range(28):
            a_=2*np.pi*i/28;v_=x*np.cos(a_)+y*np.sin(a_);h=st.ray_cast(Vector(c+v_*.34),Vector(-v_),.34);row.append(ar(h[0]) if h[0] and (ar(h[0])-c)@v_>.03 else None)
        rr=[np.linalg.norm(z_-c) for z_ in row if z_ is not None];m_=np.median(rr) if rr else .12;g.append([z_ if z_ is not None else c+(x*np.cos(2*np.pi*i/28)+y*np.sin(2*np.pi*i/28))*m_ for i,z_ in enumerate(row)])
    g=ar(g);g[0]=g[0].mean(0)+(g[0]-g[0].mean(0))*.93;g[-1]=g[-1].mean(0)+(g[-1]-g[-1].mean(0))*.93;t=Tubes();t.tube(g,12,list(range(nr)));w_=t.out('w'+n);nn_=ar([list(f_.normal) for f_ in w_.data.polygons]);mm_=limb(E_,W_)(ar([list(f_.center) for f_ in w_.data.polygons]))
    if (nn_*mm_).sum(1).mean()<0:w_.data.flip_normals()
    wr.append(w_)
o=join(wr,'L_Wraps');o['keep_uv']=1;T_(o,['Straps'],(.03,.07),.9)
o=noback(pick('Bracers',[0,1],'L_Bracers'),lambda m:np.where((m[:,2]>2.6)[:,None]|(m[:,0]<-1.1)[:,None],limb(AR['Right']['EL'],AR['Right']['WR'])(m),limb(AR['Third']['EL'],AR['Third']['WR'])(m)),-.3);fewer(o,560);q=noback(pick('Bracers',[2,3],'g'),lambda m:limb(AR['Left']['EL'],AR['Left']['WR'])(m),-.45);fewer(q,1150);T_(join([o,q],'L_Bracers'),['Bracers'],(.014,.035),1.15)
t=Tubes()
for k in range(15):g,e=ringed('Arm_spikes',k,16);t.tube(g,6,[0,5,10,15,g.shape[0]-3] if k>5 else [0,6,12,g.shape[0]-3],e)
T_(t.out('L_Arm_spikes'),['Arm_spikes'],(.010,.03),.8)
t=Tubes();[loop(ringed('Bosses',k,12)[0],4,18) for k in()]
o=noback(pick('Bosses',[0,1,2,3],'L_Discs'),lambda m:np.c_[0*m[:,0],np.sign(m[:,1]),0*m[:,0]],-.15);fewer(o,330);q=noback(pick('Bosses',[7],'d'),lambda m:np.tile([0,1.,0],(len(m),1)),-.2);fewer(q,50);T_(join([o,q],'L_Discs'),['Bosses'],(.010,.03),.9)
ar_=lambda m:np.where((m[:,0]>0)[:,None],limb(AR['Left']['SH'],AR['Left']['EL'])(m),np.where((m[:,2]>2.93)[:,None],limb(AR['Right']['SH'],AR['Right']['EL'])(m),limb(AR['Third']['SH'],AR['Third']['EL'])(m)))
o=noback(pick('Bosses',[4,5,6],'L_Armbands'),ar_,-.4);fewer(o,420);T_(o,['Bosses'],(.010,.03),.9)
t=Tubes()
for k in range(27):
    g,e=ringed('Spine_bones',k,14 if k%3==0 else 10);t.tube(g,5 if k%3==0 else 3,[0,6,12,g.shape[0]-3] if k%3==0 else [1,g.shape[0]-3],e)
T_(t.out('L_Spine'),['Spine_bones'],(.008,.02),.5)
# ---------------------------------------------------------------- hips
ax_=lambda m:np.c_[m[:,0],m[:,1]-.025,0*m[:,0]]
o=noback(dup(S('Belt'),'L_Belt'),ax_,-.3);fewer(o,340);T_(o,['Belt'],(.014,.03),.9)
t=Tubes()
for k in range(16):g,e=ringed('Belt_studs',k,24);t.tube(g[::-1],6,[2,10,g.shape[0]-1],g[0].mean(0),turn=0)
T_(t.out('L_Belt_studs'),['Belt_studs'],(.008,.02),.7)
locks(S('Belt_fur'),'L_Belt_fur',lambda k,r,u:(2.0,(0,.5),'fur') if u<(.12 if abs(r[0])<.2 and r[1]<0 else .52) else None,7)
o=noback(pick('Buckle',[0],'L_Buckle'),lambda m:np.tile([0,-1.,0],(len(m),1)),-.35);fewer(o,1350);q=noback(pick('Buckle',[19],'b'),lambda m:np.tile([0,-1.,0],(len(m),1)),-.3);fewer(q,110);t=Tubes()
for k in(1,2,10,11):g,e=ringed('Buckle',k,20);t.tube(g,7,[1,8,15,22,29,36],e)
for k in(3,12):g,e=ringed('Buckle',k,18);t.tube(g,6,[1,8,15,22,27],e)
for k in(4,5,6,7,8,9,13,14,15,16,17,18):g,e=ringed('Buckle',k,14);t.tube(g,4,[1,7,g.shape[0]-3],e)
t=t.out('L_Buckle_horns');T_(t,['Buckle'],(.010,.03),1.);T_(join([o,q],'L_Buckle'),['Buckle'],(.012,.03),1.3)
for i in range(4):o=noback(pick('Tassets',[i],'L_Tasset%d'%i),ax_,-.3);fewer(o,230 if i<3 else 280);T_(o,['Tassets'],(.012,.03),1.1)
for i in range(4,8):o=noback(pick('Tassets',[i],'L_Plate%d'%(i-4)),ax_,-.3);fewer(o,300 if i<7 else 150);T_(o,['Tassets'],(.012,.03),1.1)
V=[];F=[];U=[];CL=[]
for k,(nu,rows) in enumerate((((150,14),(0,18,45,80,115,150,180,203,220)),((80,18),(0,12,28,48,70,90,106,120)),((150,26),(0,16,34,52,68,80)),((150,26),(0,16,34,52,68,80)),((70,12),(0,16,36,58,80,97,110)))): # hanging cloth: one sheet, not two
    n2,m_=nu;p,s0,cnt=pcs('Cloth');q=p[s0[k]:s0[k+1]];g=q[:len(q)//(2*n2)*(2*n2)].reshape(-1,2*n2,3);b=len(V);u=np.unique(np.round(np.linspace(0,n2,m_+1)).astype(int));CL.append((b,len(u),len(rows)));w0=np.linalg.norm(np.diff(g[0][u%(2*n2)],axis=0),axis=1).sum()
    for j in rows:
        for c_ in u:a,z_=g[j][c_%(2*n2)],g[j][(2*n2-c_)%(2*n2)];V.append(a if 0<c_<n2 else (a+z_)/2);U.append((c_/n2*w0*1.1,-np.linalg.norm(g[j].mean(0)-g[0].mean(0))))
    wd=len(u);F+=[(b+j*wd+i,b+j*wd+i+1,b+(j+1)*wd+i+1,b+(j+1)*wd+i) for j in range(len(rows)-1) for i in range(wd-1)]
o=mesh('L_Cloth',V,F);b=bmesh.new();b.from_mesh(o.data);b.faces.ensure_lookup_table();fl=[f_ for f_ in b.faces if f_.normal.dot(Vector((f_.calc_center_median().x,f_.calc_center_median().y-.025,0)))<0]
lab,cnt=pieces(o);md=ar([list(q.center) for q in o.data.polygons]);nm=ar([list(q.normal) for q in o.data.polygons]);pf=ar([lab[q.vertices[0]] for q in o.data.polygons]);out_=((nm*ax_(md)).sum(1));bmesh.ops.reverse_faces(b,faces=[f_ for f_ in b.faces if out_[pf==pf[f_.index]].mean()<0]);b.to_mesh(o.data);b.free()
u=o.data.uv_layers.new(name='UVMap').data
for l_ in o.data.loops:u[l_.index].uv=U[l_.vertex_index]
o['keep_uv']=1;o['sheets']=json.dumps(CL);T_(o,['Cloth'],(.034,.09),.85,gain=1.25)
t=Tubes();[loop(ringed('Chains',k,8)[0],3,6) for k in range(44)];o=t.out('L_Chains');o['first']=t.first;T_(o,['Chains'],(.008,.02),.4)
# ---------------------------------------------------------------- legs
o=voxel(dup(S('Trousers'),'L_Trousers'),.022,2);quad(o,820);dropface(o,lambda m:(m[:,2]>2.12)|(m[:,2]<.965));T_(o,['Trousers'],(.025,.06),.8,gain=1.2)
o=dup(S('Boots'),'a');q=dup(S('Boot_straps'),'b');o=join([o,q],'L_Boot');dropface(o,lambda m:m[:,0]<0);noback(o,lambda m:m-np.c_[np.interp(m[:,2],[.2,1.05],[.69,.6]),np.interp(m[:,2],[.2,.7,1.03],[.055,.075,.0]),m[:,2]],-.2);fewer(o,620);T_(o,['Boots','Boot_straps'],(.016,.04),.9)
sh=lambda m:m-np.c_[np.interp(m[:,2],[.12,1.05],[.69,.6]),np.interp(m[:,2],[.12,1.1],[.05,.02]),m[:,2]];o=noback(pick('Greaves',[0],'L_Greaves'),sh,-.35);fewer(o,430);q=noback(pick('Greaves',[1],'k'),sh,-.35);fewer(q,360);r_=noback(pick('Greaves',[2],'i'),lambda m:np.tile([.2,-.7,.7],(len(m),1)),-.35);fewer(r_,130);T_(join([o,q,r_],'L_Greaves'),['Greaves'],(.014,.035),1.1)
t=Tubes();[t.tube(*(lambda g,e:(g,7,[0,7,14,20,g.shape[0]-3],e))(*ringed('Leg_spikes',k,18))) for k in range(4)];T_(t.out('L_Leg_spikes'),['Leg_spikes'],(.010,.03),.8)
# ---------------------------------------------------------------- weapons
t=Tubes()
for k in(0,1):g,e=ringed('Mace',k,48);t.tube(g,12,[0,18,36,60,84,102,120])
g,e=ringed('Mace',2,48);t.tube(g,9,[0,60,120]);g,e=ringed('Mace',3,80);t.tube(g,14,[0,12,26,40,56,72,86,100,116,134,150,160]);[t.tube(*(lambda g,e:(g,6,[8,20,26,g.shape[0]-1],g[-1].mean(0)))(*ringed('Mace',k,24))) for k in range(4,30)]
g,e=ringed('Grips',0,32);t.tube(g,10,list(range(0,261,37)));t.out('L_Mace_rings');o=fewer(pick('Mace',[30],'p'),110);q=quad(voxel(pick('Mace',[31],'L_Mace'),.010,1),620);T_(join([q,o],'L_Mace'),['Mace'],(.016,.04),1.);T_(D.objects['L_Mace_rings'],['Mace','Grips'],(.010,.03),.8)
o=fewer(pick('Khadga',[0],'L_Sword'),760);q=noback(pick('Khadga',[1,2,3,4],'g'),lambda m:np.c_[0*m[:,0],m[:,1]+.30,0*m[:,0]],-2);fewer(q,560);t=Tubes();g,e=ringed('Khadga',5,24);t.tube(g,8,[0,10,20,30,g.shape[0]-1]);g,e=ringed('Grips',1,24);t.tube(g,8,list(range(0,121,20)));T_(t.out('L_Sword_rings'),['Khadga','Grips'],(.008,.022),.8);T_(join([o,q],'L_Sword'),['Khadga'],(.010,.028),1.05)
for o in[q for q in D.objects if q.name.startswith('L_')]:
    for m_ in list(o.modifiers):o.modifiers.remove(m_)
# every loose piece looks outwards: some straps, chains and cords of the sculpt are inside out, which a picture forgives but a bake does not
def volumes(o):
    m=o.data;m.calc_loop_triangles();n=len(m.loop_triangles);t=np.empty(n*3,int);m.loop_triangles.foreach_get('vertices',t);t=t.reshape(-1,3);p=co(o);lab,cnt=pieces(o);k=len(cnt);c=np.stack([np.bincount(lab,p[:,i],k)/cnt for i in range(3)],1);l=lab[t[:,0]];a,b,d=(p[t[:,i]]-c[l] for i in range(3));x=np.cross(a,b);return lab,np.bincount(l,(x*d).sum(1)/6,k)/np.maximum(np.bincount(l,np.linalg.norm(np.cross(b-a,d-a),axis=1)/2,k),1e-12)**1.5
def flipped(o,lab,bad):
    m=o.data;q=np.array([p.vertices[0] for p in m.polygons]) if len(m.polygons)<2e5 else None
    if q is None:s_=np.empty(len(m.polygons),int);m.polygons.foreach_get('loop_start',s_);v=np.empty(len(m.loops),int);m.loops.foreach_get('vertex_index',v);q=v[s_]
    on=np.isin(lab[q],bad)
    if on.all():m.flip_normals()
    else:
        for i in np.nonzero(on)[0]:m.polygons[int(i)].flip()
    m.update()
for o in[q for q in D.objects if q.type=='MESH' and q.name.startswith('H_')]:
    lab,v=volumes(o);bad=np.nonzero(v<-.002)[0]
    if len(bad):flipped(o,lab,bad);log('turned outwards',o.name,len(bad),'of',len(v))
for o in[q for q in D.objects if q.type=='MESH' and q.name.startswith('L_')]:
    src=json.loads(o['src']) if 'src' in o else []
    if not src or o.name=='L_Cloth':continue
    hs=[D.objects[n] for n in src];ts=[tree(h) for h in hs];lab,v=volumes(o);f=o.data.polygons;fl=np.array([lab[p.vertices[0]] for p in f]);dot=np.zeros(len(v));tot=np.zeros(len(v))
    for i,p in enumerate(f):
        hit=min((t.find_nearest(p.center) for t in ts),key=lambda h:h[3] if h[0] is not None else 9);dot[fl[i]]+=p.area*hit[1].dot(p.normal);tot[fl[i]]+=p.area
    bad=np.nonzero(np.where(np.abs(v)>.012,v<0,dot<0))[0]
    if len(bad):flipped(o,lab,bad);log('turned outwards',o.name,len(bad),'of',len(v),'by volume',int((np.abs(v[bad])>.012).sum()))
save(W+'/1_parts.blend')
