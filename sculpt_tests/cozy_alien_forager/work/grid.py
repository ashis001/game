import sys
from PIL import Image,ImageDraw
# grid.py out.png x,y,w,h[,cx] ...   each crop enlarged to ~900 px, side by side, lines every 5 px, numbers every 10 (x minus cx)
P=[]
for a in sys.argv[2:]:
    v=[float(q) for q in a.split(',')];x,y,w,h=map(int,v[:4]);cx=v[4] if len(v)>4 else 0
    z=900/h;im=Image.open('/Users/nitishpradhan/Desktop/game/sculpt_tests/cozy_alien_forager/reference/sheet.png').convert('RGB').crop((x,y,x+w,y+h)).resize((round(w*z),900),3)
    d=ImageDraw.Draw(im,'RGBA')
    import math
    q=5 if h>=40 else 2;g=math.ceil((x-cx)/q)*q
    while g<x+w-cx:
        X=(g+cx-x)*z;big=g%(2*q)==0;d.line([(X,0),(X,900)],(0,0,255,120 if big else 45))
        if big:d.text((X+2,2),str(g),(200,0,0,255))
        g+=q
    g=math.ceil(y/q)*q
    while g<y+h:
        Y=(g-y)*z;big=g%(2*q)==0;d.line([(0,Y),(im.width,Y)],(0,0,255,120 if big else 45))
        if big:d.text((2,Y+1),str(g),(200,0,0,255))
        g+=q
    P.append(im)
W=sum(p.width+8 for p in P);o=Image.new('RGB',(W,900),(0,0,0));X=0
for p in P:o.paste(p,(X,0));X+=p.width+8
o.save(sys.argv[1])
