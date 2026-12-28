#!/bin/bash
# the finished man (collar on) beside the sheet in the viewer light: front, side, three-quarter  ../work/f.png
C="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
"$C" --headless=new --hide-scrollbars --allow-file-access-from-files --user-data-dir=$PWD/web_man/browser3 --screenshot=$PWD/../work/bigm.png --window-size=3600,2900 --virtual-time-budget=20000 "file://$PWD/web_man/man.html#sheet" >/dev/null 2>&1
python3 - <<'P'
from PIL import Image
b=Image.open('../work/bigm.png').convert('RGB');w=b.width/4;h=563*w/900;
R=Image.open('../reference/sheet_calm.png').convert('RGB')
def tile(i,j=1):return b.crop((int(i*w),int(j*h),int((i+1)*w),int((j+1)*h)))
T=[tile(i) for i in(0,1,2)];n=T[0].height;s=n/(.33*1.15/.0028)
def ref(cx,cy):a=T[0].width/2/s;c=n/2/s;return R.crop((int(cx-a),int(cy-c),int(cx+a),int(cy+c))).resize(T[0].size,3)
W,H=T[0].size;o=Image.new('RGB',(W*3,H*2),(66,62,58));o.paste(ref(344.5,186),(0,0));o.paste(T[0],(W,0));o.paste(T[1],(2*W,0));o.paste(ref(725,186),(0,H));o.paste(T[2],(W,H));o.paste(tile(0,0),(2*W,H));o.save('../work/f.png')
P
