# rows.py: outline and dark/skin borders of the face, row by row, sheet against model (sheet pixels, x from the middle)
import sys;from PIL import Image;import numpy as np
W=Image.open('../reference/sheet_calm.png').convert('RGB');n=sys.argv[1] if len(sys.argv)>1 else 'test_head'
N=Image.open(f'web_{n}/light_match0_raw.png').convert('RGB');X0,Y0,WW=(285,105,120) if n=='test_head' else (100,105,490);q=N.width/WW
Z=4;S=W.crop((296,112,393,240)).resize((97*Z,128*Z),3);M=N.crop((int((296-X0)*q),int((112-Y0)*q),int((393-X0)*q),int((240-Y0)*q))).resize((97*Z,128*Z),3)
def runs(im,r,bg):
    a=np.asarray(im).astype(float)[int((r-112)*Z)];d=np.abs(a-bg).sum(1);L=a.mean(1);k=np.where(d<60,0,np.where(L<78,2,1));o=[];s=0
    for i in range(1,len(k)+1):
        if i==len(k) or k[i]!=k[s]:
            if i-s>=5:o.append(('.sD'[k[s]],round(s/Z+296-344.5,1)))
            s=i
    return ' '.join(f'{c}{x:g}' for c,x in o)
bs=np.asarray(S).astype(float)[4:12,4:12].mean((0,1));bm=np.asarray(M).astype(float)[4:12,4:12].mean((0,1))
for r in range(150,236,4 if len(sys.argv)<3 else int(sys.argv[2])):print(r,'\n  sheet',runs(S,r,bs),'\n  model',runs(M,r,bm))
def c(im,x,r):
    a=np.asarray(im).astype(float);i=int((x+344.5-296)*Z);j=int((r-112)*Z);return a[j-5:j+6,i-5:i+6].mean((0,1)).round().astype(int)
for nm,x,r in[('forehead',0,162),('cheekL',-20,193),('cheekR',19,193),('nose',0,192),('chinskin',-14,215),('beard',-24,212),('chin',0,229),('hair',-10,140),('side',-32,168),('ear',-37,190),('lip',0,213.5)]:print(nm,c(S,x,r),c(M,x,r))
