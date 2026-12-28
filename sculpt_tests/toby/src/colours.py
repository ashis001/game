# colours.py: colour of the sheet and of the model at the same places, as numbers.
# python3 colours.py sheet.png CROP out_NAME/light_match0_raw.png hat:300,150 cheek:272,238:2 ...    CROP = x,y,w,h of the match entry; name:x,y[:radius] in sheet pixels
import sys,statistics as st
from PIL import Image
S=Image.open(sys.argv[1]).convert('RGB');x0,y0,w,h=map(int,sys.argv[2].split(','));T=Image.open(sys.argv[3]).convert('RGB').resize((w,h),3)
def med(I,x,y,q):
    p=[I.getpixel((a,b)) for a in range(max(0,x-q),min(I.width,x+q+1)) for b in range(max(0,y-q),min(I.height,y+q+1))]
    if not p:sys.exit(f'{x},{y} lies outside the picture')
    return [int(st.median(c)) for c in zip(*p)]
L=[]
for a in sys.argv[4:]:
    n,xy,*q=a.split(':');x,y=map(int,xy.split(','));q=int(q[0]) if q else 3;s,m=med(S,x,y,q),med(T,x-x0,y-y0,q);L.append((n,s,m,[(u+3)/(v+3) for u,v in zip(s,m)]))
mid=[st.median(l[3][i] for l in L) for i in range(3)]   # what the light does to everything
print('light of the whole picture, sheet / model:',*['%.2f'%v for v in mid])
for n,s,m,q in L:
    d=[a/b for a,b in zip(q,mid)];far=max(abs(v-1) for v in d)
    print('%-12s sheet #%02x%02x%02x  model #%02x%02x%02x  '%(n,*s,*m)+('ok' if far<.15 else 'CHANGE: multiply its red, green, blue by '+' '.join('%.2f'%v for v in d)))
