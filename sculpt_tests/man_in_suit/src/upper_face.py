# upper face, sheet | model on one ruler. ../work/upper.png ; colours of the same spots
from PIL import Image,ImageDraw
import json,sys
N=sys.argv[1] if len(sys.argv)>1 else 'man_sheet'
Z=13;C=Image.open('../reference/sheet_calm.png').convert('RGB');J=json.load(open(f'web_{N}/parts/parts.json'))['match']
Wp,Hp=64,42;o=Image.new('RGB',(Wp*Z*2+10,Hp*Z*2+10));d=ImageDraw.Draw(o);T={}
for v,B,cx in((0,(312.5,164,376.5,206),344.5),(1,(676,164,740,206),0)):
  c=J[v]['crop'];m=Image.open(f'web_{N}/light_match{v}_raw.png').convert('RGB');s=m.width/c[2];W,H=Wp*Z,Hp*Z
  for k in(0,1):
    X=k*(W+10);Y=v*(H+10);im=m.resize((W,H),3,box=[(q-c[i%2])*s for i,q in enumerate(B)]) if k else C.resize((W,H),3,box=B);o.paste(im,(X,Y));T[v,k]=im
    for r in range(165,206,5):d.line((X,Y+(r-B[1])*Z,X+W,Y+(r-B[1])*Z),fill=(60,210,60));d.text((X+2,Y+(r-B[1])*Z),str(r),fill=(0,255,0))
    for g in(range(-30,31,5) if v==0 else range(680,740,5)):x=X+(g+cx-B[0])*Z;d.line((x,Y,x,Y+H),fill=(255,70,70));d.text((x+2,Y),str(g),fill=(255,0,0))
o.save('../work/upper.png')
for n,x,r in[('brow',13,175),('iris',14,183.5),('white',9.5,184),('lid',15,179.5),('forehead',5,167),('cheek',18,195),('nose mid',0,190),('nose side',6,190),('nose tip',0,197),('under eye',14,189)]:
  g=[]
  for k in(0,1):
    for sg in(-1,1):
      px,py=(x*sg+32)*Z,(r-164)*Z;g.append('#%02x%02x%02x'%T[0,k].crop((int(px-8),int(py-8),int(px+8),int(py+8))).resize((1,1),4).getpixel((0,0)))
  print(n,'sheet',g[:2],'model',g[2:])
