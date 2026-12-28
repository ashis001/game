#!/bin/bash
# head beside the sheet, 7 times enlarged, and the outlines on top of each other
./face.sh; python3 look.py test_head 298,112,94,130,0 6.4 && cp ../work/look.png ../work/x.png; python3 - <<'P'
from PIL import Image
a=Image.open('../work/x.png');w=(a.width-12)//2;s=a.crop((0,0,w,a.height));m=a.crop((w+6,0,2*w+6,a.height));bl=Image.blend(s,m,.5)
b=Image.open('web_test_head/sheet.png').convert('RGB').crop((0,555,1200,1110));o=Image.new('RGB',(3*w+12,a.height+555));o.paste(s,(0,0));o.paste(m,(w+6,0));o.paste(bl,(2*w+12,0));o.paste(b,(200,a.height));o.save('../work/x.png')
P
