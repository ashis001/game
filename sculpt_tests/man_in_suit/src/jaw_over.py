# sheet's lower-face outline (yellow, read by hand from the sheet) laid on sheet and FINISHED model (../work/f.png). ../work/over.png
from PIL import Image,ImageDraw
f=Image.open('../work/f.png');W=f.width//3;H=f.height//2;s=H/(.33*1.15/.0028);Z=5
Fr=[(29,206),(28.2,209),(27.3,212),(26,215),(23.9,218),(22.2,221),(20.3,224),(17.7,227),(15,230),(11.6,233),(6.5,235.6),(0,236.2)]
FR=[(-x,r) for x,r in Fr]+[(x,r) for x,r in Fr[::-1]]
SD=[(728,205),(727.5,212),(725,216),(720,220.5),(714,224.5),(709,227.6),(704,229),(698,230.4),(694,230),(690.5,227.5),(689.2,223),(690,217)]
o=Image.new('RGB',(1720,1500));d=ImageDraw.Draw(o)
for j,(pts,cx,ox,b) in enumerate([(FR,0,344.5,(-34,188,34,242)),(SD,725,725,(680,188,748,242))]):
  for i in(0,1):
    X=i*860;Y=j*750;q=[i*W+W/2+(b[0]-cx)*s,j*H+H/2+(b[1]-186)*s,i*W+W/2+(b[2]-cx)*s,j*H+H/2+(b[3]-186)*s];k=850/(b[2]-b[0])
    o.paste(f.resize((850,int((b[3]-b[1])*k)),3,box=q),(X,Y));d.line([(X+(x-b[0])*k,Y+(r-b[1])*k) for x,r in pts],fill=(255,240,0),width=3)
o.save('../work/over.png')
