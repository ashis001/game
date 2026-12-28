# face_match.py: joins the pictures of match.py with the client's sheet into one labelled hand-over picture.   python3 face_match.py <prefix of the pictures> <out.png>
import sys,os
from PIL import Image,ImageDraw,ImageFont
o,out=sys.argv[1:3];S=Image.open(os.path.dirname(os.path.abspath(__file__))+'/../reference/Lakshman_face_sheet.png').convert('RGB');BG=(240,230,212);PAPER=(250,245,234)
def pic(n):q=Image.open(o+'_%s.png'%n).convert('RGBA');b=Image.new('RGBA',q.size,(*BG,255));b.alpha_composite(q);return b.convert('RGB')
F=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',24)
def row(items,H,W):
    q=[(t,i.resize((round(i.width*H/i.height),H),3)) for t,i in items];w=sum(i.width for _,i in q)+8*(len(q)-1);k=W/w;q=[(t,i.resize((round(i.width*k),round(H*k)),3)) for t,i in q];h=q[0][1].height;r=Image.new('RGB',(W,h+34),PAPER);d=ImageDraw.Draw(r);x=0
    for t,i in q:r.paste(i,(round(x),34));d.text((x+6,4),t,fill=(50,30,20),font=F);x+=i.width+8*k
    return r
C=lambda *b:S.crop(b)
rows=[row([('Sheet',C(40,131,606,1010)),('3D',pic('main')),('Sheet, side',C(570,121,810,433)),('3D, side',pic('side'))],1100,2600),
 row([('3D without crown',pic('front')),('Sheet, vigilant',C(608,750,818,1030)),('3D, vigilant',pic('calm')),('Sheet, fierce',C(604,430,814,710)),('3D, fierce',pic('fierce')),('3D, blink',pic('blink')),('3D, talking',pic('talk'))],700,2600)]
i=Image.new('RGB',(2600,sum(r.height for r in rows)+10),PAPER);y=0
for r in rows:i.paste(r,(0,y));y+=r.height+10
i.save(out)
