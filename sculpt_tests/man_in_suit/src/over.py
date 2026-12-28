# the lines of the sheet (red) laid over the model, side view head; beside it the plain sheet. ../work/over.png
from PIL import Image,ImageDraw
import numpy as np
Z=9;box=(672,112,768,238)
C=Image.open('../reference/sheet_calm.png').convert('RGB').resize(((box[2]-box[0])*Z,(box[3]-box[1])*Z),3,box=box)
M=Image.open('web_man_sheet/light_match1_raw.png').convert('RGB');k=M.width/160
m=M.resize(C.size,3,box=((box[0]-650)*k,(box[1]-105)*k,(box[2]-650)*k,(box[3]-105)*k))
g=np.asarray(C).astype(float);l=g.mean(2)
def blur(a,n):
    for ax in(0,1):a=sum(np.roll(a,i,ax) for i in range(-n,n+1))/(2*n+1)
    return a
l=blur(l,4);gy,gx=np.gradient(l);G=np.hypot(gx,gy)
# thin edges: strongest along the gradient
a=np.arctan2(gy,gx);dx=np.round(np.cos(a)*3).astype(int);dy=np.round(np.sin(a)*3).astype(int);Y,X=np.indices(l.shape);h,w=l.shape
p=G[np.clip(Y+dy,0,h-1),np.clip(X+dx,0,w-1)];q=G[np.clip(Y-dy,0,h-1),np.clip(X-dx,0,w-1)]
e=(G>=p)&(G>=q)&(G>2.6)
o=np.asarray(m).copy();o[e]=(255,40,40);o=Image.fromarray(o)
r=Image.new('RGB',(C.width*2+8,C.height));r.paste(C,(0,0));r.paste(o,(C.width+8,0));r.save('../work/over.png')
