# mouth close up, one ruler: sheet | flat | viewer light (test_head tiles from big3.sh). ../work/mouth.png
from PIL import Image,ImageDraw
C=Image.open('../reference/sheet_calm.png').convert('RGB');Z=18
o=Image.new('RGB',(44*Z*2+30*Z*0+10,24*Z*2+10));d=ImageDraw.Draw(o)
def cut(v,b,m):
    if not m:return C.resize((int((b[2]-b[0])*Z),int((b[3]-b[1])*Z)),3,box=b)
    i=Image.open(f'web_test_head/light_match{v}_raw.png').convert('RGB');g=[(285,105),(668,105)][v];s=i.width/120
    return i.resize((int((b[2]-b[0])*Z),int((b[3]-b[1])*Z)),3,box=[(q-g[k%2])*s for k,q in enumerate(b)])
for v,(b,cx) in enumerate([((322.5,199,366.5,223),344.5),((680,199,724,223),0)]):
  for m in(0,1):
    X0=m*(44*Z+10);Y0=v*(24*Z+10);o.paste(cut(v,b,m),(X0,Y0))
    for r in range(200,223,5):d.line((X0,Y0+(r-b[1])*Z,X0+44*Z,Y0+(r-b[1])*Z),fill=(60,210,60));d.text((X0+2,Y0+(r-b[1])*Z),str(r),fill=(0,255,0))
    for k in range(-20,21,5) if v==0 else range(680,725,5):x=X0+(k+cx-b[0])*Z;d.line((x,Y0,x,Y0+24*Z),fill=(255,70,70));d.text((x+2,Y0),str(k),fill=(255,0,0))
o.save('../work/mouth.png')
