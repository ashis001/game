# parts.py: every part of ANY subject, tested against its own place on the sheet. It knows no hands, hoods or wheels: you list the parts, it measures them. Needs Python with numpy and Pillow, and Node for snap.mjs.
# python3 parts.py list  parts.md PARTS.json                 is the list complete? Which places of the drawing belong to no part? Writes parts_map0.png ... No model needed
# python3 parts.py test  parts.md PARTS.json model.glb OUT   photographs the model from the views of the sheet, measures every part, writes OUT/NN_part.png (sheet | model | what is missing in red) and OUT/result.md
# PARTS.json: web_NAME/parts/parts.json or out_NAME/parts_light/parts.json (they hold the match entries), or your own file {"match":[...]}. The sheet is looked for from the toolkit folder; --base DIR names another. --tol N, --fill x,y ..., --solid as in trace.py (--fill last)
# parts.md, one line for each part in each view that shows it. view = number of the match entry, box = X,Y,W,H in sheet pixels, tight round the part:
# | part | view | box | how it is shaped | how it meets its neighbours | what is on it, counted |
# No sheet (path 1): view = -, box = x,y,z,size,turn (a camera, as in closeups). Then it measures how bare each part is.
import sys,os,re,json,math,subprocess,numpy as np
from PIL import Image,ImageFilter,ImageDraw
A=sys.argv[1:];opt=lambda k,d=None:A[A.index(k)+1] if k in A else d
if len(A)<3 or A[0] not in('list','test'):sys.exit(open(__file__).read().split('import sys')[0])
H=os.path.dirname(os.path.abspath(__file__));src=open(H+'/trace.py').read();T={'__file__':H+'/trace.py'}
keep=sys.argv;sys.argv=['trace.py','none'];
try:exec(src.split('if len(A)<2 or A[0]')[0],T)
finally:sys.argv=keep
I=json.load(open(A[2]));here=os.path.dirname(os.path.abspath(A[2]));cand=[os.path.normpath(os.path.join(here,u)) for u in('../..','.','..')];base=opt('--base') or next((c for c in cand if (I.get('match') or [{}])[0].get('image') and os.path.exists(os.path.join(c,I['match'][0]['image']))),cand[0]);tol=float(opt('--tol',30));MT=I.get('match') or [];bad=[];R=[]
for l in open(A[1],encoding='utf8'):
    c=[x.strip() for x in l.strip().strip('|').split('|')]
    if len(c)<6 or c[0].lower() in('part','') or set(c[0])<=set('-: '):continue
    try:R.append((c[0],c[1],[float(v) for v in c[2].split(',')],c[3:6]))
    except ValueError:bad.append(f'{c[0]}: the box "{c[2]}" is not numbers')
W=lambda s:re.findall(r'\w+',s)
for n,v,b,d in R:
    for k,t in zip(('shape','joins','what is on it'),d):
        if len(W(t))<(2 if k=='what is on it' else 3) and not re.match(r'none\b',t,re.I):bad.append(f'{n}, view {v}: "{k}" needs a few words more, or "none"')
    if not re.search(r'\d|none|one|two|three|four|five|six|seven|eight|nine|ten|many|both',d[2],re.I):bad.append(f'{n}, view {v}: count what is on it')
T['A'][:]=['none']+(A[A.index('--fill'):] if '--fill' in A else [])+(['--solid'] if '--solid' in A else []) # gaps of the figure that have the colour of the paper
def sheet(i):
    m=MT[i];x,y,w,h=[int(v) for v in m['crop']];im=Image.open(os.path.join(base,m['image'])).convert('RGB');return im.crop((x,y,x+w,y+h)),T['figure'](im,m['crop'],tol,[])
def big(im,q=3):return im.resize((im.width*q,im.height*q),3)
def gray(im,s):return np.asarray(im.convert('L').filter(ImageFilter.GaussianBlur(s)),float)
def grow(m,r):return np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MaxFilter(2*int(r)+1)))>0
def edge(g):
    y,x=np.gradient(g);return np.hypot(x,y)
def lines(im,m,s):
    """the drawn or modelled lines inside the figure: thin ridges of strong change, strength measured against the picture itself"""
    q=np.asarray(im.filter(ImageFilter.GaussianBlur(s)),float);e=np.max([edge(q[...,k]) for k in range(3)],0);return e*m
def bare(l,m,step=2):
    """radius of the largest round place inside m that no line crosses"""
    free=m&~l;r=0
    while free.any():
        r+=step;free=np.asarray(Image.fromarray((np.pad(free,step)*255).astype('u1')).filter(ImageFilter.MinFilter(2*step+1)))[step:-step,step:-step]>0
        if r>400:break
    return r
if R and R[0][1]!='-':
    S=[sheet(i) for i in range(len(MT))]
    for i,(im,m) in enumerate(S):
        x0,y0,w,h=[int(v) for v in MT[i]['crop']];cov=np.zeros((h,w),bool);g=big(im);d=ImageDraw.Draw(g)
        for n,v,b,_ in R:
            if v!=str(i):continue
            x,y,bw,bh=[int(q) for q in b];s=m[max(0,y-y0):y-y0+bh,max(0,x-x0):x-x0+bw]
            if s.sum()>.35*m.sum():bad.append(f'{n}, view {i}: the box holds {100*s.sum()/m.sum():.0f}% of the figure. Divide it into smaller parts');continue
            if s.size==0 or s.sum()<20:bad.append(f'{n}, view {i}: nothing of the figure lies in this box');continue
            cov[max(0,y-y0):y-y0+bh,max(0,x-x0):x-x0+bw]=1;d.rectangle([(x-x0)*3,(y-y0)*3,(x-x0+bw)*3,(y-y0+bh)*3],outline=(255,0,0),width=2);d.text(((x-x0)*3+3,(y-y0)*3+2),n,fill=(200,0,0))
        miss=m&~cov;f=100*miss.sum()/m.sum();a=np.array(g);a[np.asarray(Image.fromarray((miss*255).astype('u1')).resize(g.size,0))>0]=[60,110,255];g=Image.fromarray(a);out=os.path.join(os.path.dirname(os.path.abspath(A[1])),f'parts_map{i}.png');g.save(out)
        if f>2:
            c=np.argwhere(miss);bad.append(f'view {i}: {f:.0f}% of the figure belongs to no part (blue in {out}), for example at pixel {int(np.median(c[:,1]))+x0},{int(np.median(c[:,0]))+y0}')
names=list(dict.fromkeys(n for n,*_ in R));print(f'{len(names)} parts, {len(R)} lines')
if len(names)<8:bad.append('fewer than 8 parts: look again, layer by layer from the outside in')
for b in bad:print('LIST  ',b)
if A[0]=='list':print('THE LIST IS COMPLETE' if not bad else f'{len(bad)} things to do in the list');sys.exit(1 if bad else 0)
glb,OUT=A[3],A[4];os.makedirs(OUT,exist_ok=True);res=[];safe=lambda s:re.sub(r'\W+','_',s)
if R and R[0][1]!='-':
    r=subprocess.run(['node',H+'/snap.mjs',glb,OUT+'/view','--match',A[2]],capture_output=True,text=True);print(*[l for l in (r.stdout+r.stderr).split('\n') if 'BACK' in l or 'rror' in l],sep='\n')
    V=[]
    for i,(im,m) in enumerate(S):
        M=Image.open(f'{OUT}/view_match{i}_raw.png').convert('RGBA');n=np.asarray(M)[...,3]>127;paper=tuple(int(v) for v in np.median(np.asarray(im)[~m],0)) if (~m).any() else (240,230,210);p=Image.new('RGB',M.size,paper);p.paste(M,(0,0),M);a=big(im);q=np.asarray(big(Image.fromarray((m*255).astype('u1'))))>127
        inn=lambda k:~grow(~k,7);V.append((a,p,q,n,lines(a,q&inn(q),3),lines(p,n&inn(n),3)))
    LV=np.percentile(np.concatenate([v[4][v[2]] for v in V]),72);LM=np.percentile(np.concatenate([v[5][v[3]] for v in V]),72)
    for i,v in enumerate(V): # colour in its place: soft pictures, the light of the whole view taken out
        a,p,q,m,e,f=v;fh=np.flatnonzero(q.any(1));fh=fh[-1]-fh[0];soft=lambda im:np.asarray(im.filter(ImageFilter.GaussianBlur(float(.007*fh))),float)+8;x,y=soft(a),soft(p);b=q&m;c=x/y;c=c/np.median(c[b],0);lc=np.log(c);br=lc.mean(2);d=np.maximum(np.abs(lc-br[...,None]).max(2)/.3,np.abs(br)/.75);V[i]=(a,p,q,m,e>LV,f>LM,d,fh)
    for j,(n,v,b,_) in enumerate(R):
        i=int(v)
        if i>=len(V):continue
        x0,y0,w,h=[int(q) for q in MT[i]['crop']];x,y,bw,bh=[int(q) for q in b];s=np.s_[max(0,(y-y0)*3):(y-y0+bh)*3,max(0,(x-x0)*3):(x-x0+bw)*3];a,p,q,m,L,K,d,fh=V[i]
        if q[s].sum()<100:continue
        P3=np.asarray(p)[s].astype(int);pink=((P3[...,0]>200)&(P3[...,1]<60)&(P3[...,2]>120)).mean()*100;q,m,L,K,d=q[s],m[s],L[s],K[s],d[s];both=q&m;iou=both.sum()/(q|m).sum();near=grow(K,.008*fh);lost=L&~near&both;rec=1-lost.sum()/max((L&both).sum(),1);amt=(K&both).sum()/max((L&both).sum(),1);bs,bm=bare(L&q,q)/fh*100,bare(K&m,m)/fh*100;col=(d[both]<1).mean() if both.any() else 0
        why=[]
        if iou<.85:why.append(f'SHAPE: only {iou*100:.0f}% of its outline agrees')
        if col<.8:why.append(f'PLACE: {100-col*100:.0f}% of it has another colour than the sheet at that spot')
        if rec<.8:why.append(f'LINES: {100-rec*100:.0f}% of the drawn lines are not in the model')
        if amt<.65 or bm>1.35*bs and bm-bs>.6:why.append(f'PLAIN: largest empty place {bm:.1f}% of the height, sheet {bs:.1f}%; amount of detail {amt:.2f} of the sheet')
        if pink>.5:why.append('BACK: pink places, the surface is inside out or open')
        g=np.asarray(a.crop((s[1].start,s[0].start,s[1].start+q.shape[1],s[0].start+q.shape[0]))).copy();g3=np.asarray(p)[s].copy();mk=(g*.35+150).astype('u1');mk[q&~m]=[60,110,255];mk[m&~q]=[255,150,40];mk[grow(lost,2)]=[230,0,0]
        z=max(1,520/max(q.shape));o=np.concatenate([g,np.full((q.shape[0],6,3),255,'u1'),g3,np.full((q.shape[0],6,3),255,'u1'),mk],1);o=Image.fromarray(o);f=f'{j+1:02d}_{safe(n)}_v{i}.png';o.resize((round(o.width*z),round(o.height*z)),3).save(f'{OUT}/{f}');res.append((n,v,iou,col,rec,amt,bs,bm,why,f))
else:
    C=[(n,b) for n,_,b,_ in R];r=subprocess.run(['node',H+'/snap.mjs',glb,OUT+'/all.png']+[','.join(str(q) for q in b) for n,b in C],capture_output=True,text=True,env={**os.environ,'SIZE':'420'});print(*[l for l in (r.stdout+r.stderr).split('\n') if 'BACK' in l or 'rror' in l],sep='\n');im=Image.open(OUT+'/all.png').convert('RGB');cols=im.width//420
    for j,(n,b) in enumerate(C):
        k=j+4;p=im.crop((k%cols*420,k//cols*420,k%cols*420+420,k//cols*420+420));g=np.asarray(p).astype(int);m=np.abs(g-g[0,0]).max(2)>10;m=grow(~grow(~m,2),2);e=lines(p,m&~grow(~m,3),1.2);K=e>4.5;bm=bare(K&m,m,2)/420*100;P3=g;pink=((P3[...,0]>200)&(P3[...,1]<60)&(P3[...,2]>120)).mean()*100;why=[]
        if m.mean()<.08:why.append('EMPTY: the camera hardly sees anything')
        if bm>9 and not re.match(r'none\b',R[j][3][2],re.I):why.append(f'PLAIN: a round place of {2*bm:.0f}% of the picture has no fold, edge, line or change of colour')
        if pink>.3:why.append('BACK: pink places, the surface is inside out or open')
        f=f'{j+1:02d}_{safe(n)}.png';p.resize((840,840),3).save(f'{OUT}/{f}');res.append((n,'-',1,1,1,1,0,bm,why,f))
    J=json.loads((lambda D:D[20:20+int.from_bytes(D[12:16],'little')])(open(glb,'rb').read()));low=' '.join(names).lower().replace('_',' ');un=[o for o in dict.fromkeys(q.get('name','part') for q in J['nodes'] if 'mesh' in q) if not any(len(w)>2 and w.rstrip('s') in low for w in re.split(r'[\W_]+',o.lower()))]
    if un:bad.append('in the model and not in the list: '+', '.join(un));print('LIST  ',bad[-1])
with open(OUT+'/result.md','w') as f:
    f.write('| part | view | outline | colour in place | lines | amount of detail | empty place, sheet | model | to do | picture |\n|---|---|---|---|---|---|---|---|---|---|\n')
    for n,v,iou,col,rec,amt,bs,bm,why,p in sorted(res,key=lambda r:(-len(r[8]),r[2]+r[3]+r[4])):f.write(f'| {n} | {v} | {iou*100:.0f}% | {col*100:.0f}% | {rec*100:.0f}% | {amt:.2f} | {bs:.1f} | {bm:.1f} | {"; ".join(why) or "ok"} | {p} |\n')
for r in sorted(res,key=lambda r:(-len(r[8]),r[2]+r[3]+r[4])):
    if r[8]:print(f'WEAK   {r[0]} (view {r[1]})  {OUT}/{r[9]}\n         '+'\n         '.join(r[8]))
for n,v,b,d in R:
    if re.match(r'none\b',d[2],re.I):print(f'ASK    {n} (view {v}) is written down as bare: "{d[2]}". Is that true on the sheet, or did you stop too early?')
weak=sum(bool(r[8]) for r in res);print(f'\n{len(res)-weak} of {len(res)} parts are close, {weak} weak, {len(bad)} things to do in the list. Table: {OUT}/result.md');
if not weak and not bad:print('EVERY PART IS CLOSE. Now look at each picture yourself: numbers do not see beauty')
sys.exit(1 if weak or bad else 0)
