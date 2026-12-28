# the edge of beard and jaw, measured by the same rule on sheet and model (SHEET=1 build). prints rows; draws ../work/jaw.png
from PIL import Image,ImageDraw
import numpy as np,json,sys
N=sys.argv[1] if len(sys.argv)>1 else 'man_sheet'
Z=8;C=Image.open('../reference/sheet_calm.png').convert('RGB');J=json.load(open(f'web_{N}/parts/parts.json'))['match']
def get(v,box,model):
    if not model:return C.resize(((box[2]-box[0])*Z,(box[3]-box[1])*Z),3,box=box)
    m=Image.open(f'web_{N}/light_match{v}_raw.png').convert('RGB');c=J[v]['crop'];s=m.width/c[2];return m.resize(((box[2]-box[0])*Z,(box[3]-box[1])*Z),3,box=[(b-c[i%2])*s for i,b in enumerate(box)])
F=(305,165,385,242);S=(676,165,752,242);res={}
o=Image.new('RGB',(2*Z*80,2*Z*77));d=ImageDraw.Draw(o)
for v,B in((0,F),(1,S)):
  for m in(0,1):
    im=get(v,B,m);a=np.asarray(im).astype(float).mean(2);th=78 if not m else 74;X0,Y0=m*Z*80,v*Z*77;o.paste(im,(X0,Y0))
    if v==0:
      for r in range(206,238,3):
        y=int((r-B[1])*Z);cx=int((344.5-B[0])*Z);row=[]
        for sg in(-1,1):
          # dark run nearest the outline, from outside in
          xs=range(cx+sg*int(31*Z),cx,-sg);hit=[x for x in xs if 0<=x<a.shape[1] and a[y-3:y+4,x].mean()<th and a[y,max(0,min(a.shape[1]-1,x-sg*10))]<th+12 and (r<217 or abs(x-cx)<(24.5-(r-217)*.55)*Z)]
          x=hit[0] if hit else cx;row.append((x-cx)/Z);d.ellipse((X0+x-4,Y0+y-4,X0+x+4,Y0+y+4),fill=(0,255,255))
        res.setdefault(('f',r),[]).append((round(row[0],1),round(row[1],1)))
    else:
      for s in range(692,729,4):
        x=int((s-B[0])*Z);ys=[y for y in range(a.shape[0]-1,int(40*Z),-1) if a[y,x-3:x+4].mean()<th and a[max(0,y-14),x]<th+10];y=ys[0] if ys else 0
        d.ellipse((X0+x-4,Y0+y-4,X0+x+4,Y0+y+4),fill=(0,255,255));res.setdefault(('s',s),[]).append(round(B[1]+y/Z,1))
for q,w in res.items():print(q,'sheet',w[0],'model',w[1])
o.save('../work/jaw.png')
