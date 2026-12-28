import sys
from PIL import Image,ImageDraw
d=sys.argv[1]
for v,(R,C) in enumerate([(4,3),(4,2),(4,3)]):
    ims=[[Image.open(f'{d}/view{v}_row{r+1}_col{c+1}.png').convert('RGB') for c in range(C)] for r in range(R)]
    for h in (0,1):
        rows=ims[h*2:h*2+2];w,hh=rows[0][0].size;z=800/w if C==3 else 1000/w
        o=Image.new('RGB',(int(w*z)*C+8*C,sum(int(r[0].height*z)+6 for r in rows)),'red');y=0
        for r in rows:
            for c,i in enumerate(r):i=i.resize((int(i.width*z),int(i.height*z)));o.paste(i,(c*(int(w*z)+8),y))
            y+=int(r[0].height*z)+6
        o.save(f'{d}/m{v}{h}.png');print(o.size)
