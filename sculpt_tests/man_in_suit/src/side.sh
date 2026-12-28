#!/bin/bash
# side view of the shoulder beside the sheet, with rulers   ../work/r.png
python3 - <<'P'
from PIL import Image,ImageDraw
A=Image.open('../reference/sheet_nobag.png').convert('RGB').crop((655,210,805,460)).resize((600,1000),3)
N=Image.open('web_man/light_match1_raw.png').convert('RGB');q=N.width/160
M=N.crop((int(5*q),int(105*q),int(155*q),int(355*q))).resize((600,1000),3)
S=Image.open('web_man/sheet.png').convert('RGB')
o=Image.new('RGB',(1810,1000));o.paste(A,(0,0));o.paste(M,(605,0));o.paste(S.crop((0,0,800,280)).resize((600,210)),(1210,0));o.paste(S.crop((800,280,1600,557)).resize((600,208)),(1210,215));o.paste(S.crop((1200,835,1600,1113)).resize((600,417),3),(1210,430));d=ImageDraw.Draw(o)
for X in(0,605):
    for s in range(660,805,20):d.line((X+(s-655)*4,0,X+(s-655)*4,1000),fill=(255,80,80));d.text((X+(s-655)*4+3,3),str(s),fill=(255,0,0))
    for r in range(220,460,20):d.line((X,(r-210)*4,X+600,(r-210)*4),fill=(80,200,80));d.text((X+3,(r-210)*4),str(r),fill=(0,150,0))
o.save('../work/r.png')
P
