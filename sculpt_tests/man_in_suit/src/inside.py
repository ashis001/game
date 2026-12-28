# inside lines: sheet and model at one scale with one ruler, close up. ../work/in_front.png, ../work/in_side.png, ../work/in_ear.png
from PIL import Image,ImageDraw
C=Image.open('../reference/sheet_calm.png').convert('RGB')
M=[Image.open(f'web_test_head/light_match{i}_raw.png').convert('RGB') for i in(0,1)]
org=[(285,105),(668,105)];cx=[344.5,0]
def pair(v,x0,y0,x1,y1,Z,step,name):
    w,h=int((x1-x0)*Z),int((y1-y0)*Z);o=Image.new('RGB',(w*2+10,h));sx=M[v].width/120
    a=C.resize((int((x1-x0)*Z),h),3,box=(x0,y0,x1,y1));b=M[v].resize((w,h),3,box=((x0-org[v][0])*sx,(y0-org[v][1])*sx,(x1-org[v][0])*sx,(y1-org[v][1])*sx))
    o.paste(a,(0,0));o.paste(b,(w+10,0));d=ImageDraw.Draw(o)
    import math
    for off in(0,w+10):
        x=math.ceil((x0-cx[v])/step)*step
        while x+cx[v]<x1:
            X=off+(x+cx[v]-x0)*Z;d.line((X,0,X,h),fill=(255,70,70));d.text((X+2,1),f'{x:g}',fill=(255,0,0));x+=step
        y=math.ceil(y0/step)*step
        while y<y1:Y=(y-y0)*Z;d.line((off,Y,off+w,Y),fill=(60,210,60));d.text((off+1,Y),f'{y:g}',fill=(0,110,0));y+=step
    o.save('../work/'+name)
pair(0,310,168,379,206,14,5,'in_front.png');pair(1,676,168,712,212,22,5,'in_side.png');pair(1,720,172,756,212,22,5,'in_ear.png')
