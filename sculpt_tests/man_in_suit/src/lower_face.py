import sys
from PIL import Image,ImageDraw
import json
Z=11;C=Image.open('../reference/sheet_calm.png').convert('RGB');J=json.load(open('web_man_sheet/parts/parts.json'))['match']
o=Image.new('RGB',(73*Z*2+10,46*Z*2+10));d=ImageDraw.Draw(o)
for v,B,cx in((0,(308,196,381,242),344.5),(1,(676,196,749,242),0)):
  c=J[v]['crop'];m=Image.open(f'web_man_sheet/light_match{v}_raw.png').convert('RGB');s=m.width/c[2];W,H=73*Z,46*Z
  for k in(0,1):
    X=k*(W+10);Y=v*(H+10);o.paste(m.resize((W,H),3,box=[(q-c[i%2])*s for i,q in enumerate(B)]) if k else C.resize((W,H),3,box=B),(X,Y))
    for r in range(200,242,5):d.line((X,Y+(r-B[1])*Z,X+W,Y+(r-B[1])*Z),fill=(60,210,60));d.text((X+2,Y+(r-B[1])*Z),str(r),fill=(0,255,0))
    for g in(range(-35,36,5) if v==0 else range(680,749,5)):x=X+(g+cx-B[0])*Z;d.line((x,Y,x,Y+H),fill=(255,70,70));d.text((x+2,Y),str(g),fill=(255,0,0))
o.save('../work/lower.png')