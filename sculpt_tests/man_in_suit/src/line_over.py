# sketch lines (cyan) over the finished model ../work/f.png and beside it. ../work/lo.png
from PIL import Image,ImageDraw
import numpy as np
f=Image.open('../work/f.png');W=f.width//3;H=f.height//2;s=H/(.33*1.15/.0028)
B=[(300,112,390,245),(670,112,780,240)];cx=[344.5,725];o=Image.new('RGB',(2000,1900))
for j in(0,1):
  b=B[j];k=950/(b[3]-b[1]);w=int((b[2]-b[0])*k);x0=W+W/2+(b[0]-cx[j])*s;y0=j*H+H/2+(b[1]-186)*s
  m=f.resize((w,950),3,box=(max(x0,0),max(y0,j*H),x0+(b[2]-b[0])*s,min(y0+(b[3]-b[1])*s,(j+1)*H))) if y0>=j*H and y0+(b[3]-b[1])*s<=(j+1)*H else None
  if m is None:
    t=f.crop((W,j*H,2*W,j*H+H));q=Image.new('RGB',(W,H*2),(74,69,64));q.paste(t,(0,H//2));m=q.resize((w,950),3,box=(x0-W,y0-j*H+H//2,x0-W+(b[2]-b[0])*s,y0-j*H+H//2+(b[3]-b[1])*s))
  l=Image.open(f'../reference/line_{j}.png').convert('L').resize((w,950));a=np.asarray(l).astype(float);al=np.clip((150-a)/90,0,1)[...,None]
  v=np.asarray(m).astype(float);v=v*(1-al)+np.array([0,255,255])*al
  X=j*0;o.paste(l.convert('RGB'),(0,j*950));o.paste(Image.fromarray(v.astype('uint8')),(w+5,j*950));o.paste(m,(2*w+10,j*950)) if 2*w+10<2000 else None
o.save('../work/lo.png')
