#!/bin/bash
# arms lowered and lifted: does the shoulder hold?   ../work/p.png
export THREE="/Users/nitishpradhan/Desktop/game/tiny-frontline/vendor"
(POSE=-29 JOBS=2 ./web.sh man.mjs man_down 1.8 2>&1 | grep -i error) & (POSE=50 JOBS=2 ./web.sh man.mjs man_up 1.8 2>&1 | grep -i error) & wait
python3 - <<'P'
from PIL import Image
o=Image.new('RGB',(1600,1115));y=0
for n in('man_down','man_up'):
    s=Image.open(f'web_{n}/sheet.png').convert('RGB');o.paste(s.crop((0,0,1600,371)),(0,y));o.paste(s.crop((800,371,1600,742)),(0 if n=='man_down' else 800,744));y+=372
o.save('../work/p.png')
P
