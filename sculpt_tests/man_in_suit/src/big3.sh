#!/bin/bash
# head in the viewer's own light, 900 px large, beside the closed-mouth sheet  ../work/z.png
[ -z "$SKIP" ] && THREE="/Users/nitishpradhan/Desktop/game/tiny-frontline/vendor" JOBS=7 ./web.sh test_head.mjs test_head ${1:-1} 2>&1 | grep -iE "rror|HOLE"
C="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
"$C" --headless=new --disable-gpu-sandbox --hide-scrollbars --allow-file-access-from-files --user-data-dir=$PWD/web_test_head/browser2 --screenshot=$PWD/../work/big.png --window-size=3600,2000 --virtual-time-budget=20000 "file://$PWD/web_test_head/test_head.html#sheet" >/dev/null 2>&1
python3 - <<'P'
from PIL import Image
b=Image.open('../work/big.png').convert('RGB');k=b.width/3600
R=Image.open('../reference/sheet_calm.png').convert('RGB')
z=900/(.3*1.15/.0028)
def ref(cx,cy):
    w=450/z;return R.crop((int(cx-w),int(cy-w),int(cx+w),int(cy+w))).resize((900,900),3)
o=Image.new('RGB',(1800,1800));t=lambda i:b.crop((int(900*i*k),int(900*k),int(900*(i+1)*k),int(1800*k))).resize((900,900),3)
o.paste(ref(344.5,176),(0,0));o.paste(t(0),(900,0));o.paste(ref(725,180),(0,900));o.paste(t(3) ,(900,900));o.save('../work/z.png');t(1).save('../work/z1.png');t(2).save('../work/z2.png')
P
