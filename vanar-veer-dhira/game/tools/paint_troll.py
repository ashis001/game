# Paints the cave troll by body part: dark stone skin, moss on back and shoulders, sandy belly, red war paint, wooden club.
import struct,json,io,numpy as np
from PIL import Image,ImageFilter
b=open('assets/characters/CaveTroll_game.glb','rb').read();L=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+L]);B=b[28+L:]
def acc(i):
    a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];dt={5126:'<f4',5123:'<u2',5125:'<u4',5121:'u1'}[a['componentType']];n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0);st=v.get('byteStride') or np.dtype(dt).itemsize*n
    r=np.stack([np.frombuffer(B,dt,n,o+k*st) for k in range(a['count'])]) if st!=np.dtype(dt).itemsize*n else np.frombuffer(B,dt,n*a['count'],o).reshape(-1,n)
    return r.astype(float)/(np.iinfo(dt).max if a.get('normalized') else 1)
P=j['meshes'][0]['primitives'][0];A=P['attributes'];V=acc(A['POSITION']);N=acc(A['NORMAL']);U=acc(A['TEXCOORD_0']);J=acc(A['JOINTS_0']).astype(int);W=acc(A['WEIGHTS_0']);F=acc(P['indices']).astype(int).reshape(-1,3)
names=[j['nodes'][k].get('name','') for k in j['skins'][0]['joints']];main=J[np.arange(len(J)),W.argmax(1)]
print('bones',names);print('size',V.min(0).round(2),V.max(0).round(2))
S=1024;pos=np.zeros((S,S,3));nor=np.zeros((S,S,3));bone=np.full((S,S),-1)
for f in F:
    q=U[f]*S;lo=np.maximum(np.floor(q.min(0)).astype(int)-1,0);hi=np.minimum(np.ceil(q.max(0)).astype(int)+2,S)
    if (hi<=lo).any():continue
    y,x=np.mgrid[lo[1]:hi[1],lo[0]:hi[0]];d=(q[1,1]-q[2,1])*(q[0,0]-q[2,0])+(q[2,0]-q[1,0])*(q[0,1]-q[2,1])
    if abs(d)<1e-9:continue
    px,py=x+.5,y+.5;w0=((q[1,1]-q[2,1])*(px-q[2,0])+(q[2,0]-q[1,0])*(py-q[2,1]))/d;w1=((q[2,1]-q[0,1])*(px-q[2,0])+(q[0,0]-q[2,0])*(py-q[2,1]))/d;w2=1-w0-w1;m=(w0>-.35)&(w1>-.35)&(w2>-.35);yy,xx=y[m],x[m];w=np.stack([w0[m],w1[m],w2[m]],1);pos[yy,xx]=w@V[f];nor[yy,xx]=w@N[f];bone[yy,xx]=main[f[0]]
src=Image.open('assets/characters/skins/CaveTroll_plain.png').convert('RGB');c=np.asarray(src).astype(float)/255;lum=c.mean(2);r,g,bl=c[...,0],c[...,1],c[...,2]
soft=np.asarray(Image.fromarray((lum*255).astype('u1')).filter(ImageFilter.GaussianBlur(14))).astype(float)/255;detail=np.clip(lum/np.maximum(soft,.08),.35,1.5)**1.8
def noise(p,s,seed):
    k=np.random.default_rng(seed);out=0
    for i in range(4):
        d=k.normal(size=(5,3))*s*2**i*2.2;ph=k.uniform(0,6.28,5);out=out+sum(np.sin(p@d[n]+ph[n]) for n in range(5))/5/1.7**i
    return out/1.6
def mix(a,bb,k):return a*(1-k[...,None])+np.asarray(bb)*k[...,None]
def st(a,e0,e1):t=np.clip((a-e0)/(e1-e0),0,1);return t*t*(3-2*t)
H=V[:,1].max();h=pos[...,1]/H;n1=noise(pos,2.2,1);n2=noise(pos,6.0,2);up=nor[...,1];front=nor[...,2]
col=np.zeros((S,S,3))+np.array([.150,.205,.200]);col=mix(col,[.235,.270,.225],st(n1,-.3,.7))
bn=np.array([n.lower() for n in names]+['']);nm=bn[bone];torso=np.isin(nm,[x for x in bn if any(t in x for t in('spine','chest','hip','pelvis'))]);belly=torso*st(front,.25,.8)*st(h,.38,.48)*(1-st(h,.66,.76));col=mix(col,[.46,.38,.23],belly*.9)
moss=st(up+.45*n2-.55*front,.30,.85)*st(h,.45,.62);col=mix(col,[.20,.36,.07],moss*.95);col=mix(col,[.40,.52,.10],moss*st(n2,.25,.9)*.8)
arm=np.isin(nm,[x for x in bn if 'arm' in x]);leg=np.isin(nm,[x for x in bn if 'leg' in x]);col=mix(col,[.09,.12,.13],np.isin(nm,[x for x in bn if any(t in x for t in('hand','foot','toe'))])*.6)
ax=np.abs(pos[...,0]);paint=arm*(np.sin(pos[...,1]*34+n1*.6)>.55)+torso*(front>.2)*(h>.62)*(np.abs(np.sin((pos[...,1]-ax*.8)*20+n2*.3))>.90);col=mix(col,[.50,.055,.03],np.clip(paint,0,1)*.85*st(n2,-.9,-.3))
col=col*detail[...,None]*(1+.12*n2[...,None])
warm=st((r-bl),.05,.12)*(1-st(r-g,.07,.13));pink=st(r-g,.06,.14);yellow=(r>.6)&(bl<.3)
col=mix(col,np.stack([lum*.95,lum*.62,lum*.30],2),warm*.95);col=mix(col,np.stack([lum*.62,lum*.22,lum*.18],2),pink*.9);dark=st(-lum,-.30,-.20);col=mix(col,c*np.array([1.0,.8,.6]),dark)
ib=acc(j['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1);hand=np.linalg.inv(ib[names.index('RightHand')])[:3,3];far=np.linalg.norm(pos-hand,axis=2);print('hand',hand.round(2),'far',far[nm=='righthand'].max().round(2));prop=(nm=='righthand')&(far>.42)&(pos[...,2]>hand[2]);col=mix(col,np.stack([.30*detail,.17*detail,.08*detail],2)*(1+.35*np.sin(pos[...,0:1]*60+n2[...,None]*3)*.5),prop*1.);bright=prop*st(far,.95,1.05);col=mix(col,np.stack([.17*detail,.16*detail,.15*detail],2),bright)
teeth=(lum>.80)&np.isin(nm,[x for x in bn if any(t in x for t in('head','jaw'))])&(front>.2)&(h>.70)&(np.abs(r-bl)<.03)&False
out=np.where(yellow[...,None],np.array([1,.62,.05]),np.clip(col,0,1));Image.fromarray((out*255).astype('u1')).save('assets/characters/skins/CaveTroll.png');print('bones used',{k:int((nm==k).sum()) for k in set(nm.ravel())})
