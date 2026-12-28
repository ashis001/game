# look.py NAME X,Y,W,H,match ... zoom : sheet and model side by side, same place, same size
import sys,json
from PIL import Image
n=sys.argv[1];z=float(sys.argv[-1]);J=json.load(open(f'web_{n}/parts/parts.json'))['match'];o=[]
for a in sys.argv[2:-1]:
    x,y,w,h,i=[int(v) for v in a.split(',')];m=J[i];X,Y,W,H=m['crop'];S=Image.open('../reference/sheet_calm.png').convert('RGB').crop((x,y,x+w,y+h));R=Image.open(f'web_{n}/light_match{i}_raw.png').convert('RGB');q=R.width/W
    T=R.crop((int((x-X)*q),int((y-Y)*q),int((x+w-X)*q),int((y+h-Y)*q)));s=(int(w*z),int(h*z));o+=[S.resize(s,3),T.resize(s,3)]
r=Image.new('RGB',(sum(i.width+6 for i in o),max(i.height for i in o)));x=0
for i in o:r.paste(i,(x,0));x+=i.width+6
r.save(f'../work/look.png')
