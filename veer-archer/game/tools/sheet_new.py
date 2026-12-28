"""sheet_new.py out.png pattern [columns] [minutes]: newest matching pictures from shots/fight side by side"""
import sys,glob,os,time
from PIL import Image
o,p=sys.argv[1:3];c=int(sys.argv[3]) if len(sys.argv)>3 else 5;age=float(sys.argv[4])*60 if len(sys.argv)>4 else 400
f=sorted(x for x in glob.glob('shots/fight/'+p) if time.time()-os.path.getmtime(x)<age);W,H=2400//c,1350//c
if not f:sys.exit('no pictures')
s=Image.new('RGB',(W*c,H*((len(f)+c-1)//c)))
for i,x in enumerate(f):s.paste(Image.open(x).convert('RGB').resize((W,H)),(i%c*W,i//c*H))
s.save(o);print([os.path.basename(x)[:-4] for x in f])
