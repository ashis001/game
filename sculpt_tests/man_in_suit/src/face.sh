#!/bin/bash
./go.sh test_head ${1:-1.1} test_head 298,112,94,130,0 674,112,104,130,1 4.6
python3 -c "
from PIL import Image
a=Image.open('../work/look.png');b=Image.open('web_test_head/sheet.png').convert('RGB').crop((0,600,1600,1000));o=Image.new('RGB',(a.width,a.height+b.height));o.paste(a,(0,0));o.paste(b,(100,a.height));o.save('../work/v.png')"
