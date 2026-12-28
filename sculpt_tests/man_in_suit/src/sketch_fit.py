# fit the outline sketch onto the first sheet (front, side, back heads each), write ../reference/line_{0,1,2}.png in sheet pixels x10, and overlay on the finished model
from PIL import Image,ImageFilter
import numpy as np
A=Image.open('../reference/sheet_calm.png').convert('L');S=Image.open('../reference/sheet_outline.png').convert('L')
edge=lambda im:np.abs(np.gradient(np.asarray(im.filter(ImageFilter.GaussianBlur(1.0)),float))[0])+np.abs(np.gradient(np.asarray(im.filter(ImageFilter.GaussianBlur(1.0)),float))[1])
R=[(300,112,390,245),(670,112,780,240),(1060,112,1160,240)];C=[(344.5,320),(725,682),(0,0)]
import json;out={}
for n,b in enumerate(R[:2]):
  a=edge(A.crop(b));a=(a-a.mean())/a.std();best=None
  def score(k,tx,ty):
    im=S.crop((0,0,S.width,S.height)).transform((b[2]-b[0],b[3]-b[1]),Image.AFFINE,(1/k,0,(b[0]-tx)/k,0,1/k,(b[1]-ty)/k),3)
    e=edge(im);e=(e-e.mean())/e.std();return (a*e).mean()
  k0=1.045;tx0=C[n][0]-C[n][1]*k0;ty0=183-165.8*k0
  if n==1:tx0=679.1-636.8*k0
  for st,sp in((1.5,6),(.5,2),(.15,.6)):
    c=[(score(k,x,y),k,x,y) for k in np.arange(k0-.02*st,k0+.021*st,.01*st) for x in (tx0-(k-k0)*C[n][1]+np.arange(-sp,sp+.01,st)) for y in (ty0-(k-k0)*166+np.arange(-sp,sp+.01,st))]
    best=max(c);_,k0,tx0,ty0=best
  print(n,best);out[n]=best[1:]
  z=10;S.transform(((b[2]-b[0])*z,(b[3]-b[1])*z),Image.AFFINE,(1/k0/z,0,(b[0]-tx0)/k0,0,1/k0/z,(b[1]-ty0)/k0),3).save(f'../reference/line_{n}.png')
json.dump({'box':R[:2],'z':10,'fit':{str(k):list(map(float,v)) for k,v in out.items()}},open('../reference/line.json','w'))
