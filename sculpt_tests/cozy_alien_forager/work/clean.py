# sheet copy without the painted ground shadows and guide lines round the three figures (nothing of the figure is touched)
import numpy as np
from PIL import Image,ImageFilter
im=Image.open('reference/sheet.png').convert('RGB');a=np.asarray(im).astype(float)
pap=np.array([253,245,232.])
print(a[300,560],a[530,420],a[530,340],a[520,440])
out=a.copy()
def paper(x,y,w,h):
    global out
    s=a[y:y+h,x:x+w];d=np.abs(s-np.median(s[:3],axis=(0,1))).sum(2)
    from collections import deque
    free=d<175; seen=np.zeros_like(free);q=deque()
    for i in range(w):
        for j in (0,h-1):
            if free[j,i]:q.append((j,i));seen[j,i]=1
    for j in range(h):
        for i in (0,w-1):
            if free[j,i] and not seen[j,i]:q.append((j,i));seen[j,i]=1
    while q:
        j,i=q.popleft()
        for b,c in((j+1,i),(j-1,i),(j,i+1),(j,i-1)):
            if 0<=b<h and 0<=c<w and free[b,c] and not seen[b,c]:seen[b,c]=1;q.append((b,c))
    o=out[y:y+h,x:x+w];o[seen]=pap
paper(185,506,310,46);paper(572,506,212,46);paper(860,506,310,46)
Image.fromarray(out.astype('u1')).save('work/sheet_clean.png')
