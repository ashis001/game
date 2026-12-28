import sys,glob
from PIL import Image
d=sys.argv[1];o=sys.argv[2];W=1500;R=[]
for n in sys.argv[3:]:
    im=Image.open(glob.glob(f'{d}/{n}_*.png')[0]).convert('RGB');z=min(740/im.width,300/im.height);R.append(im.resize((int(im.width*z),int(im.height*z))))
H=0;rows=[R[i:i+2] for i in range(0,len(R),2)];Hs=[max(a.height for a in r)+4 for r in rows]
c=Image.new('RGB',(W,sum(Hs)),(60,60,60));y=0
for r,h in zip(rows,Hs):
    for i,a in enumerate(r):c.paste(a,(i*750,y))
    y+=h
c.save(o)
