# grid.py <folder> <Name>: draws the measuring lines on measure.py's pictures -> <Name>_grid.jpg
import sys,json,numpy as np;from PIL import Image,ImageDraw,ImageFont
O,N=sys.argv[1:3];I=json.load(open(f'{O}/{N}.json'));f=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',17);out=[]
for n,i in I.items():
    im=Image.open(f'{O}/{N}_{n}.png').convert('RGBA');bg=Image.new('RGBA',im.size,(120,130,135,255));bg.alpha_composite(im);d=ImageDraw.Draw(bg);st=.05 if i['size']>.45 else .02;c=np.array(i['c'])
    for k,v in(('r',0),('u',1)):
        a=np.array(i[k]);ax=int(np.argmax(abs(a)));sg=np.sign(a[ax]);lo,hi=c[ax]-i['size']/2,c[ax]+i['size']/2
        for q in np.arange(np.ceil(lo/st),hi/st)*st:
            p=500+(q-c[ax])*sg*1000/i['size'];p=p if v==0 else 1000-p;big=abs(round(q/st)%2)==0;col=(255,255,0,255) if big else (255,255,255,255);l=[(p,0),(p,1000)] if v==0 else [(0,p),(1000,p)];d.line(l,fill=col[:3]+(255,),width=1)
            if big:d.text((p+2,2) if v==0 else (2,p-18),'%s%.2f'%('xyz'[ax],q),fill=(255,60,0,255),font=f)
    d.text((400,970),N+' '+n,fill=(0,0,0,255),font=f);out.append(bg.convert('RGB'))
s=Image.new('RGB',(4000,2000))
for j,b in enumerate(out):s.paste(b,(j%4*1000,j//4*1000))
s.save(f'{O}/{N}_grid.jpg',quality=88)
