import sys,json
from PIL import Image
o='../../game/assets/world/';m=json.load(open(o+'meta.json'));h=int(sys.argv[2]);S=Image.new('RGB',(2400,int(sys.argv[3])),(176,205,205));x=y=8
for t in sys.argv[4:]:
    L=[k for k in sorted(m) if k==t or k.startswith(t+'_')];W,H=m[L[0]][4:];k=h/H;im=Image.new('RGBA',(W,H))
    for n in L: a=Image.open(o+n+'.png');im.alpha_composite(a,(m[n][0],m[n][1]))
    im=im.resize((int(W*k),h))
    if x+im.width>2400: x=8;y+=h+12
    S.paste(im,(x,y),im);x+=im.width+6
S.save(sys.argv[1])
