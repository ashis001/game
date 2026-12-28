#!/bin/bash
# whole man and the head beside the sheet
JOBS=${JOBS:-7} ./go.sh man ${1:-1.4} man 100,105,490,472,0 650,105,160,668,1 885,105,450,472,2 1.0; cp ../work/look.png ../work/a.png; python3 look.py man 298,112,94,130,0 674,112,104,130,1 4.6; cp ../work/look.png ../work/b.png
python3 -c "
from PIL import Image
c=Image.open('web_man/sheet.png').convert('RGB').crop((0,370,1600,1115));c.save('../work/c.png')"
