# median skin colour, sheet beside model, same face places (needs f.png from face3.sh)
from PIL import Image
import numpy as np,colorsys
f=Image.open('../work/f.png').convert('RGB');W=f.width//3;H=f.height//2
S=f.crop((0,0,W,H));M=f.crop((W,0,2*W,H));k=W/858.67   # displayed 2576 wide in notes
P={'forehead':(1.0,170,40),'cheek left':(-52,300,14),'cheek right':(52,300,14),'nose ridge':(0,275,6),'chin skin side':(-42,385,8),'lower lip':(0,374,5)}
for n,(dx,y,r) in P.items():
    o=[]
    for im,cx in((S,434),(M,1288-858.67)):
        a=np.asarray(im.crop([int(v*k) for v in(cx+dx-r,y-r/2,cx+dx+r,y+r/2)])).reshape(-1,3);c=np.median(a,0);h=colorsys.rgb_to_hsv(*(c/255));o.append((c.astype(int).tolist(),round(h[0]*360),round(h[1],2),round(h[2],2)))
    print(f'{n:15}',*o)
