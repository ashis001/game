# neck, mouth and jaw: sheet | model as measured (SHEET=1) | delivered slim man, one scale, ruler. ../work/neck.png
from PIL import Image,ImageDraw
import json
C=Image.open('../reference/sheet_calm.png').convert('RGB');Z=10
o=Image.new('RGB',(2*Z*94+0,0+2*Z*82));d=ImageDraw.Draw(o)
J=json.load(open('web_man_sheet/parts/parts.json'))['match']
def put(img,box,x,y,cx,off=0):
    w,h=int((box[2]-box[0])*Z),int((box[3]-box[1])*Z);o.paste(img[0].resize((w,h),3,box=tuple((b-img[1][i%2])*img[2] for i,b in enumerate(box))),(x,y))
    for g in range(int(box[0]),int(box[2])+1):
        if (g-round(cx))%10==0:X=x+(g-box[0]+(cx-round(cx)))*Z;d.line((X,y,X,y+h),fill=(255,70,70));d.text((X+2,y),str(g-round(cx)),fill=(255,0,0))
    for g in range(int(box[1]),int(box[3])+1):
        if g%10==0:Y=y+(g-box[1])*Z;d.line((x,Y,x+w,Y),fill=(60,210,60));d.text((x+1,Y),str(g),fill=(0,110,0))
for v,(box,cx) in enumerate([((298,194,391,275),344.5),((675,194,768,275),0)]):
    put((C,(0,0),1),box,0,v*Z*82,cx)
    m=Image.open(f'web_man_sheet/light_match{v}_raw.png').convert('RGB');c=J[v]['crop'];put((m,(c[0],c[1]),m.width/c[2]),box,Z*94,v*Z*82,cx)
o.save('../work/neck.png')
