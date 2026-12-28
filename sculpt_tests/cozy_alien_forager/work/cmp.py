# cmp.py out.png [view x,y,w,h ...] : sheet left, model (even light) right. No boxes: whole figures
import sys,json,os,subprocess
from PIL import Image
B='/Users/nitishpradhan/Desktop/game/sculpt_tests/cozy_alien_forager/'
MT=json.load(open(B+'src/web_forager/parts/parts.json'))['match'];S=Image.open(B+'reference/sheet.png').convert('RGB')
if '--shoot' in sys.argv:
    sys.argv.remove('--shoot');subprocess.run(['node',B+'src/snap.mjs',B+'src/web_forager/forager.glb',B+'work/even','--match',B+'src/web_forager/parts/parts.json'],env={**os.environ,'LIGHT':'even'},check=True,capture_output=True)
R=[Image.open(f'{B}work/even_match{i}_raw.png').convert('RGBA') for i in range(3)]
P=[]
bx=sys.argv[2:] or ['0:185,138,310,402','1:572,138,212,402','2:860,138,310,402'];H=640 if len(bx)>2 else 900
for a in bx:
    i,b=a.split(':');i=int(i);x,y,w,h=[float(v) for v in b.split(',')];c=MT[i]['crop'];z=H/h
    A=S.resize((round(w*z),H),3,box=(x,y,x+w,y+h));bg=Image.new('RGB',R[i].size,(253,245,232));bg.paste(R[i],(0,0),R[i])
    D=bg.resize((round(w*z),H),3,box=((x-c[0])*3,(y-c[1])*3,(x-c[0]+w)*3,(y-c[1]+h)*3));P+=[A,D]
W=sum(p.width+6 for p in P);o=Image.new('RGB',(W,H));X=0
for p in P:o.paste(p,(X,0));X+=p.width+6
o.save(sys.argv[1]);print(o.size)
