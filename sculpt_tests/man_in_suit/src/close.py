# close.py: looks at every part of ANY subject as closely as the user will. Finds what an outline test cannot: inner lines in the wrong place, one colour that is patchy or of another tone, and changes nobody asked for. Needs Python with numpy and Pillow.
# python3 close.py parts.md PARTS.json model.glb OUT [--before old.glb] [--meant "part,part"] [--only "part,part"] [--ink 3]
# --ink N: the sheet has dark ink lines round everything. The model gets the same for this comparison only, N pixels of a match picture wide (sheet pixels x 3); measure the drawn line first
#    parts.md, PARTS.json: the same as for parts.py. It photographs the model itself, in an even light, because a sheet has no lamp from one side
#    --before      the last version the user saw. --meant: the parts you wanted to change. Every other part must stay as it was
#    -> OUT/NN_part.png (sheet | model | sheet lines in cyan on the model | version before) and OUT/close.md
# DIVIDE  the box holds several things: give each its own line in parts.md, or a wrong one hides among right ones
# LINES   how far the drawn inner lines lie from the nearest line of the model, in hundredths of the box; share of drawn lines without a partner. EXTRA line: share of the model's lines that nobody drew (a fold, a dent, a seam between two pieces)
# TONE    the main colour of the part: how much brighter its light places are than its dark ones, on the sheet and on the model
# COLOUR  the main colour itself: difference to the sheet in hue (degrees), strength and brightness
# CHANGED part of the box that looks different from the version before
import sys,os,re,json,glob,colorsys,subprocess,numpy as np
from PIL import Image,ImageFilter,ImageDraw
A=sys.argv[1:]
if len(A)<4:sys.exit(open(__file__).read().split('import sys')[0])
opt=lambda k:A[A.index(k)+1] if k in A else None
low=lambda s:[q.strip().lower() for q in (s or '').split(',') if q.strip()]
MT=json.load(open(A[1]))['match'];here=os.path.dirname(os.path.abspath(A[1]));OUT=A[3];os.makedirs(OUT,exist_ok=True);old=opt('--before');meant=low(opt('--meant'));only=low(opt('--only'));ink=opt('--ink') or '0'
for f in glob.glob(OUT+'/[0-9][0-9]_*.png'):os.remove(f)
base=next((c for c in(os.path.join(here,'../..'),here,'.') if os.path.exists(os.path.join(c,MT[0]['image']))),'.')
H=os.path.dirname(os.path.abspath(__file__))
def shoot(g,name):return subprocess.Popen(['node',H+'/snap.mjs',g,f'{OUT}/{name}','--match',A[1]],env={**os.environ,'LIGHT':'even','INK':ink},stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
job=[(k,shoot(g,k)) for k,g in(('new',A[2]),('old',old)) if g]
for k,p in job:
    say=p.communicate()[0]
    if p.returncode:sys.exit(f'{k} model: {say}')
shots=lambda k:[Image.open(f'{OUT}/{k}_match{i}_raw.png').convert('RGB') for i in range(len(MT))]
sheets=[Image.open(os.path.join(base,m['image'])).convert('RGB') for m in MT];new=shots('new');was=shots('old') if old else None
N=420                                                            # the longer side of every part, in pixels: large parts and small ones are judged alike
def cut(im,i,b,sheet):
    x,y,w,h=b;c=MT[i]['crop'];z=N/max(w,h);k=1 if sheet else im.width/c[2];o=(0,0) if sheet else c[:2]
    return im.resize((max(8,round(w*z)),max(8,round(h*z))),3,box=((x-o[0])*k,(y-o[1])*k,(x-o[0]+w)*k,(y-o[1]+h)*k))
def cutsafe(im,i,b,sheet):
    c=MT[i]['crop'];x,y,w,h=b;x0,y0=max(x,c[0]),max(y,c[1]);x1,y1=min(x+w,c[0]+c[2]),min(y+h,c[1]+c[3]);return cut(im,i,(x0,y0,x1-x0,y1-y0),sheet)
def edges(im,s):
    q=np.asarray(im.filter(ImageFilter.GaussianBlur(s)),float).mean(2);y,x=np.gradient(q);return np.hypot(x,y),np.arctan2(y,x)
def thin(e,a):                                                    # keep only the crest of a line
    h,w=e.shape;Y,X=np.mgrid[0:h,0:w];dx,dy=np.rint(np.cos(a)).astype(int),np.rint(np.sin(a)).astype(int)
    g=lambda s:e[np.clip(Y+s*dy,0,h-1),np.clip(X+s*dx,0,w-1)];return (e>=g(1))&(e>g(-1))
def strong(im):                                                  # clear lines only: a fixed share of the strongest edge in this part
    e,a=edges(im,N/75);t=thin(e,a);m=int(N*.03);t[:m]=t[-m:]=0;t[:,:m]=t[:,-m:]=0;top=np.quantile(e,.985);t&=e>=max(1.1,.27*top);return t,a
def far(sa,ma):                                                   # distance from each line of the first picture to the nearest line of the second that runs the same way
    (s,a),(m,b)=sa,ma;P=np.argwhere(s);Q=np.argwhere(m);ta=a[s];tb=b[m];top=N*.15
    if len(P)<40:return np.zeros(1)
    if len(Q)<5:return np.full(9,top)
    k=max(1,len(P)//900);P,ta=P[::k],ta[::k];return np.array([min((np.hypot(*(Q-p).T)+np.where(np.abs(np.cos(tb-t))<.7,top,0)).min(),top) for p,t in zip(P,ta)])
PAPER=[np.median(np.concatenate([np.asarray(s.crop((m['crop'][0],m['crop'][1],m['crop'][0]+6,m['crop'][1]+6))).reshape(-1,3)]),0) for s,m in zip(sheets,MT)]
def main(im,paper):                                           # the largest even colour of the part and where it is
    q=np.asarray(im.filter(ImageFilter.GaussianBlur(3)),float);f=q.reshape(-1,3);f=f[np.abs(f-paper).max(1)>26]
    if len(f)<.05*q[...,0].size:return None,None
    s=f.sum(1)+1
    c=np.c_[f[:,0]/s,f[:,1]/s]*40;b=np.c_[np.rint(c),np.rint(f.mean(1)/28)].astype(int);u,n=np.unique(b[f.mean(1)>14],axis=0,return_counts=True)
    if not len(u):return None,None
    top=u[n.argmax()];near=(np.abs(b-top).max(1)<=1);return np.median(f[near],0),q
def places(q,c,wide):                                             # same kind of colour (hue), any brightness within reason
    s=q.sum(2)+1;d=np.hypot(q[...,0]/s-c[0]/c.sum(),q[...,1]/s-c[1]/c.sum());l=q.mean(2)/c.mean();return (d<.045)&(l>1/wide)&(l<wide)
def box(a,g):return np.asarray(Image.fromarray(a.astype('u1')).filter(ImageFilter.BoxBlur(g)),float)
rows=[]
for l in open(A[0],encoding='utf8'):
    c=[x.strip() for x in l.strip().strip('|').split('|')]
    if len(c)>5 and c[1].isdigit() and int(c[1])<len(MT):rows.append((c[0],int(c[1]),[float(v) for v in c[2].split(',')],c[5]))
T=[];bad=0
for j,(n,i,b,things) in enumerate(rows):
    if only and n.lower() not in only:continue
    S,M=cutsafe(sheets[i],i,b,1),cutsafe(new[i],i,b,0);M=M.resize(S.size,3);say=[]
    kinds=[t for t in re.split(r',|;| and ',things) if re.search(r'[a-z]{3}',t)]
    if len(kinds)>=4:say.append(f'DIVIDE: {len(kinds)} things in one box')
    q=(max(8,round(b[2])),max(8,round(b[3])));coarse=M.resize(q,Image.BOX).resize(S.size,3) # the model as coarse as the sheet, or its fine lines count as faults
    ls,lm=strong(S),strong(coarse);d,x=far(ls,lm),far(lm,ls);off,gone,extra=100*np.median(d)/N,100*(d>.045*N).mean(),100*(x>.045*N).mean();line=f'{off:.1f}, {gone:.0f}%, {extra:.0f}%'
    if off>1.8 or gone>15:say.append('LINES')
    if extra>25:say.append('EXTRA line')
    cs,qs=main(S,PAPER[i]);tone=col='-'
    if cs is not None:
        ps=places(qs,cs,1.7);qm=np.asarray(M.filter(ImageFilter.GaussianBlur(3)),float);both=np.asarray(Image.fromarray((ps*255).astype('u1')).filter(ImageFilter.MinFilter(9)))>0
        if both.sum()>.06*both.size:
            cm=np.median(qm[both],0);pm=places(qm,cm,1.9)&both
            if pm.sum()>.04*both.size:
                g=max(6,N//24);sp=[]
                for q in(qs,qm):
                    v=box(np.where(pm,q.mean(2),0),g);w=box(pm*255.,g)/255;k=(w>.35)&pm;v=v[k]/w[k];sp.append((np.quantile(v,.95)-np.quantile(v,.05))/np.median(v)*100 if k.sum()>50 else 0)
                tone=f'{sp[0]:.0f}% / {sp[1]:.0f}%'
                if sp[1]>max(1.45*sp[0],sp[0]+11):say.append('TONE patchy')
                hs,hm=[colorsys.rgb_to_hsv(*(np.median(q[pm],0)/255)) for q in(qs,qm)];dh=((hm[0]-hs[0])*360+180)%360-180
                col=f'{dh:+.0f} deg {100*(hm[1]-hs[1]):+.0f} {100*(hm[2]-hs[2]):+.0f}'
                if min(hs[1],hm[1])>.18 and abs(dh)>9 or min(hs[2],hm[2])>.3 and (abs(hm[1]-hs[1])>.055 or abs(hm[2]-hs[2])>.1):say.append('COLOUR')
    ch='-';O=None
    if was:
        O=cutsafe(was[i],i,b,0).resize(S.size,3);z=np.abs(np.asarray(O.filter(ImageFilter.GaussianBlur(3)),float)-np.asarray(M.filter(ImageFilter.GaussianBlur(3)),float)).max(2);f=100*(z>16).mean();ch=f'{f:.0f}%'
        if f>4 and n.lower() not in meant:say.append('CHANGED, not meant')
    w,h=S.size;pic=Image.new('RGB',(w*(4 if O else 3)+10*(3 if O else 2),h+16),(20,20,20));ov=np.asarray(M).copy();ln=np.asarray(Image.fromarray((ls[0]*255).astype('u1')).filter(ImageFilter.MaxFilter(3)))>0;ov[ln]=(0,255,255)
    for k,im in enumerate([S,M,Image.fromarray(ov)]+([O] if O else [])):pic.paste(im,(k*(w+10),16));ImageDraw.Draw(pic).text((k*(w+10)+2,2),('sheet','model','sheet lines on the model','before')[k],fill=(255,255,255))
    fn=f"{j+1:02d}_{re.sub(r'[^A-Za-z0-9]+','_',n)}_v{i}.png";pic.save(OUT+'/'+fn);bad+=bool(say);T.append((n,i,line,tone,col,ch,'; '.join(say) or 'ok',fn))
hd='| part | view | LINES off, missing, extra | TONE spread, sheet / model | COLOUR hue, strength, brightness | CHANGED | result | picture |'
s=hd+'\n|'+'---|'*8+'\n'+''.join('| '+' | '.join(str(v) for v in r)+' |\n' for r in T);open(OUT+'/close.md','w').write(s);print(s)
print(f'{len(T)-bad} of {len(T)} parts pass. '+('NOTHING LEFT FOR THE USER TO FIND BY NUMBERS. Now open every picture.' if not bad else 'Open the picture of every part that is not ok, repair the largest fault first, run again into a new folder.'));sys.exit(bad>0)
