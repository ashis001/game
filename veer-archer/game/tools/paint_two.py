# Paints the stone gargoyle and the horned brute (minotaur) by body part and by the tones of the plain skin. python3 tools/paint_two.py
import struct,json,numpy as np
from PIL import Image,ImageFilter
S=1024
def load(n):
    b=open(f'assets/characters/{n}_game.glb','rb').read();L=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+L]);B=b[28+L:]
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];dt={5126:'<f4',5123:'<u2',5125:'<u4',5121:'u1'}[a['componentType']];k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0);st=v.get('byteStride') or np.dtype(dt).itemsize*k
        r=np.stack([np.frombuffer(B,dt,k,o+q*st) for q in range(a['count'])]);return r.astype(float)/(np.iinfo(dt).max if a.get('normalized') else 1)
    P=j['meshes'][0]['primitives'][0];A=P['attributes'];V,N,U=acc(A['POSITION']),acc(A['NORMAL']),acc(A['TEXCOORD_0']);J=acc(A['JOINTS_0']).astype(int);W=acc(A['WEIGHTS_0']);F=acc(P['indices']).astype(int).reshape(-1,3)
    names=[j['nodes'][k].get('name','').lower() for k in j['skins'][0]['joints']];main=J[np.arange(len(J)),W.argmax(1)];pos=np.zeros((S,S,3));nor=np.zeros((S,S,3));bone=np.full((S,S),-1)
    for f in F:
        q=U[f]*S;lo=np.maximum(np.floor(q.min(0)).astype(int)-1,0);hi=np.minimum(np.ceil(q.max(0)).astype(int)+2,S)
        if (hi<=lo).any():continue
        y,x=np.mgrid[lo[1]:hi[1],lo[0]:hi[0]];d=(q[1,1]-q[2,1])*(q[0,0]-q[2,0])+(q[2,0]-q[1,0])*(q[0,1]-q[2,1])
        if abs(d)<1e-9:continue
        px,py=x+.5,y+.5;w0=((q[1,1]-q[2,1])*(px-q[2,0])+(q[2,0]-q[1,0])*(py-q[2,1]))/d;w1=((q[2,1]-q[0,1])*(px-q[2,0])+(q[0,0]-q[2,0])*(py-q[2,1]))/d;w2=1-w0-w1;m=(w0>-.35)&(w1>-.35)&(w2>-.35);yy,xx=y[m],x[m];w=np.stack([w0[m],w1[m],w2[m]],1);pos[yy,xx]=w@V[f];nor[yy,xx]=w@N[f];bone[yy,xx]=main[f[0]]
    c=np.asarray(Image.open(f'assets/characters/skins/{n}_plain.png').convert('RGB')).astype(float)/255
    return c,pos,nor,np.array(names+[''])[bone],V[:,1].max()
def noise(p,s,seed):
    k=np.random.default_rng(seed);out=0
    for i in range(4):
        d=k.normal(size=(5,3))*s*2**i*2.2;ph=k.uniform(0,6.28,5);out=out+sum(np.sin(p@d[n]+ph[n]) for n in range(5))/5/1.7**i
    return out/1.6
def mix(a,b,k):return a*(1-k[...,None])+np.asarray(b)*k[...,None]
def st(a,e0,e1):t=np.clip((a-e0)/(e1-e0),0,1);return t*t*(3-2*t)
def detail(c,r=14,p=1.6):
    l=c.mean(2);s=np.asarray(Image.fromarray((l*255).astype('u1')).filter(ImageFilter.GaussianBlur(r))).astype(float)/255;return l,np.clip(l/np.maximum(s,.08),.35,1.55)**p
def has(nm,*t):return np.array([[any(q in x for q in t) for x in row] for row in nm]) if False else np.isin(nm,[x for x in np.unique(nm) if any(q in x for q in t)])
def save(n,a,glow=None):
    Image.fromarray((np.clip(a,0,1)*255).astype('u1')).save(f'assets/characters/skins/{n}.png')
    if glow is not None:Image.fromarray((np.clip(glow,0,1)*255).astype('u1')).save(f'assets/characters/skins/{n}_glow.png')
# ---- gargoyle: old temple-wall stone, blue-black, moss on its back, light burning in cracks and eyes
c,pos,nor,nm,H=load('Gargoyle');l,d=detail(c,12,2.2);n1,n2=noise(pos,2.5,1),noise(pos,8,2);up=nor[...,1];h=pos[...,1]/H
col=np.zeros((S,S,3))+[.20,.235,.27];col=mix(col,[.31,.32,.31],st(n1,-.2,.7));col=mix(col,[.12,.145,.185],st(-n1,.1,.8))
wing=has(nm,'wing');col=mix(col,[.16,.13,.22],wing*.75);col=mix(col,[.42,.26,.40],wing*st(d,1.1,1.4)*.5)
moss=st(up+.5*n2,.45,.95)*(1-wing*.7);col=mix(col,[.24,.42,.10],moss*.9)
col=mix(col,[.10,.10,.12],has(nm,'hand','finger','foot','toe')*st(-h,-.16,-.02)*.8)
col=col*d[...,None]*(1+.10*n2[...,None]);mouth=(l<.30)&has(nm,'head','jaw');col=mix(col,[.35,.07,.05],mouth*.8)
v=np.abs(noise(pos,3.4,7));vein=(1-st(v,.0,.045))*st(noise(pos,1.6,9),-.05,.35)*(1-wing)*(1-moss)
g=vein[...,None]*np.array([.25,.95,.75])+(mouth&(l<.22))[...,None]*np.array([.12,.5,.4]);save('Gargoyle',mix(col,[.25,.9,.72],vein*.85),g)
# ---- horned brute: slate-blue hide, near-black mane, bone horns with dark tips, ash war paint
c,pos,nor,nm,H=load('Minotaur');l,d=detail(c,14,1.7);r,g,b=c[...,0],c[...,1],c[...,2];n1,n2=noise(pos,2.0,3),noise(pos,7,4);h=pos[...,1]/H;front=nor[...,2]
head=has(nm,'head');horn=head&(l>.50)&(r-b>.04)&(np.abs(pos[...,0])>.10);warm=st(r-b,.05,.14)*st(l,.24,.40)
col=np.zeros((S,S,3))+[.085,.095,.135];col=mix(col,[.15,.17,.22],st(n1,-.2,.7));skin=warm*(1-horn)*(~has(nm,'cloth','hips'));col=mix(col,[.12,.17,.22],skin);col=mix(col,[.17,.23,.27],skin*st(n2,.1,.9)*.6)
body=has(nm,'chest','spine','upperarm','lowerarm','shoulder');stripe=body*(np.abs(np.sin(pos[...,1]*15+np.abs(pos[...,0])*9+n1*.5))>.93);col=mix(col,[.72,.70,.62],stripe*skin*st(n2,-.8,-.2)*.85)
col=col*d[...,None]*(1+.10*n2[...,None])
gold=(r>.35)&(g>.28)&(b<g*.72)&has(nm,'hips','cloth','spine');leather=has(nm,'cloth','hips')&(r-b>.05)&~gold;col=mix(col,np.stack([l*1.1,l*.45,l*.22],2),leather*.9);col=mix(col,np.stack([l*1.5,l*1.1,l*.35],2),gold*1.)
tip=st(np.abs(pos[...,0]),.42,.62);col=mix(col,np.stack([l*1.05,l*.98,l*.80],2),horn*1.);col=mix(col,np.stack([l*.22,l*.2,l*.24],2),horn*tip*.9)
hand=has(nm,'righthand');metal=hand&(np.abs(r-b)<.05);wood=hand&(r-b>.05)&(l<.42);col=mix(col,np.stack([l*.85,l*.95,l*1.1],2),metal*1.);col=mix(col,np.stack([l*1.2,l*.75,l*.42],2),wood*.9)
eye=head&(r>.55)&(b<.35)&(front>.0);save('Minotaur',mix(col,[1,.55,.08],eye*1.),eye[...,None]*np.array([1,.45,.05]));print('horn px',int(horn.sum()),'eye px',int(eye.sum()),'gold',int(gold.sum()))
