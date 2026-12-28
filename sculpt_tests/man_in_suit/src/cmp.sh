#!/bin/bash
# head beside the closed-mouth sheet, large, then rows.py
./face.sh ${1:-1}; python3 look.py test_head 298,112,94,124,0 674,112,104,124,1 5; cp ../work/look.png ../work/x.png; python3 - <<'P'
from PIL import Image
a=Image.open('../work/x.png');b=Image.open('web_test_head/sheet.png').convert('RGB').crop((0,555,1600,1110));o=Image.new('RGB',(a.width,a.height+555));o.paste(a,(0,0));o.paste(b,(200,a.height));o.save('../work/x.png')
P
python3 rows.py test_head 4 | tail -62
