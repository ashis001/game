# skin colour only, no light: vertex colours of the finished model, front and side  ../work/alb.png
import json,struct,sys,numpy as np
from PIL import Image
f=open(sys.argv[1] if len(sys.argv)>1 else 'web_man/man.glb','rb').read()
n=struct.unpack('<I',f[12:16])[0];J=json.loads(f[20:20+n]);B=f[28+n:]
T={5126:'<f4',5121:'u1',5123:'<u2',5125:'<u4'};K={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def acc(i):
    a=J['accessors'][i];v=J['bufferViews'][a['bufferView']];d=np.dtype(T[a['componentType']]);k=K[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0);st=v.get('byteStride',d.itemsize*k)
    r=np.ndarray((a['count'],k),d,B,o,(st,d.itemsize)).astype(float)
    return r/np.iinfo(d).max if a.get('normalized') else r
P=[];Q=[]
for m in J['meshes']:
    for p in m['primitives']:
        a=p['attributes']
        if 'COLOR_0' in a:
            v=acc(a['POSITION']);c=acc(a['COLOR_0'])[:,:3];P.append(v);Q.append(c);print(m.get('name'),len(v),v.min(0).round(2),v.max(0).round(2))
P=np.vstack(P);Q=np.vstack(Q);top=P[:,1].max();h=.36;W=900
Q=np.where(Q<=.0031308,Q*12.92,1.055*np.clip(Q,1e-6,1)**(1/2.4)-.055)
o=Image.new('RGB',(2*W,W))
k=P[:,1]>top-h;P=P[k];Q=Q[k]
for i,(u,z) in enumerate(((P[:,0],P[:,2]),(P[:,2],P[:,0]))):
    im=np.zeros((W,W,3));Z=np.full((W,W),-9.);x=((u-(0 if i==0 else (P[:,2].min()+P[:,2].max())/2))/h*W+W/2).astype(int);y=((top-P[:,1])/h*W).astype(int)
    g=np.argsort(z);x,y,c=x[g],y[g],Q[g]
    for dx in(0,1):
        for dy in(0,1):
            a,b=x+dx,y+dy;q=(a>=0)&(a<W)&(b>=0)&(b<W);im[b[q],a[q]]=c[q]
    o.paste(Image.fromarray((im.clip(0,1)*255).astype('u1')),(i*W,0))
o.save('../work/alb.png')
