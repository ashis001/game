# watch.py: makes the watcher compare every window of sheet and model, and refuses an empty or lazy answer. Needs Python with Pillow.
# python3 watch.py make out_NAME final watch_1        cuts every match view into windows: sheet left, model right. After web.sh write: make web_NAME light watch_1. Each half (sheet, model) needs 8 words or more of its own, no sentence twice. Writes watch_1/*.png and the form watch_1/watch.md
# python3 watch.py make out_NAME final watch_1 --words    no sheet (path 1): the close-up pictures instead, to compare with the user's words
# python3 watch.py check watch_1 [--model out_NAME/parts_final/parts.json]        ends with code 0 only when every window is judged and none is OPEN
import sys,os,re,json,glob
A=sys.argv[1:];HEAD='| # | picture | the sheet or the words show | the model shows | difference, with size and cause | verdict |\n|---|---|---|---|---|---|\n'
if len(A)<2 or A[0] not in('make','check'):sys.exit(open(__file__).read().split('import sys')[0])
if A[0]=='make':
    from PIL import Image,ImageStat
    O,mode,out=A[1:4];os.makedirs(out,exist_ok=True);md=os.path.join(out,'watch.md');rows=[]
    if os.path.exists(md):sys.exit(md+' exists: a new look gets a new folder, so that the old answers stay')
    J=json.load(open(f'{O}/parts_{mode}/parts.json'))
    if '--words' in A:
        rows=[os.path.relpath(p,out) for p in sorted(glob.glob(f'{O}/{mode}_*.png')) if not re.search('_(close|match).*png',p)]
    else:
        if not J.get('match'):sys.exit('no match entry in the model: use --words, or add one')
        for i,m in enumerate(J['match']):
            src=os.path.join(O,'..',m['image'])
            x,y,w,h=map(int,m['crop']);a=Image.open(src).convert('RGB').crop((x,y,x+w,y+h));b=Image.open(f'{O}/{mode}_match{i}_raw.png').convert('RGB').resize((w,h),3)
            nx=max(1,round(w/100)) if w<=400 else 4;ny=max(1,min(5,round(nx*h/w)));W,H=w/nx,h/ny;px,py=W*.15,H*.15      # windows overlap, so nothing falls between two
            for r in range(ny):
                for c in range(nx):
                    q=tuple(int(v) for v in(max(0,c*W-px),max(0,r*H-py),min(w,(c+1)*W+px),min(h,(r+1)*H+py)))
                    s=a.crop(q)
                    if max(ImageStat.Stat(s).stddev)<9:continue                                # empty paper
                    z=560/max(s.size);n=(round(s.width*z),round(s.height*z));p=Image.new('RGB',(n[0]*2+12,n[1]),(255,0,255));p.paste(s.resize(n,3),(0,0));p.paste(b.crop(q).resize(n,3),(n[0]+12,0))
                    f=f'view{i}_row{r+1}_col{c+1}.png';p.save(os.path.join(out,f));rows.append(f)
    open(md,'w').write('# What the watcher saw\n\nVerdict: SAME, OPEN (to be fixed) or ASK (only the user can decide). Answer the seven questions of "The watcher\'s look" for every line.\n\n'+HEAD+''.join(f'| {i+1} | {f} | | | | |\n' for i,f in enumerate(rows)));print(len(rows),'windows. Open each picture, then fill',md);sys.exit()
d=A[1];built=os.path.getmtime(A[A.index('--model')+1]) if '--model' in A else 0;bad=[];n=0;seen={};W=lambda s:re.findall(r'[a-z0-9.]+',s.lower());V={'SAME':0,'OPEN':0,'ASK':0}
for l in open(os.path.join(d,'watch.md'),encoding='utf8'):
    if not re.match(r'\|\s*\d+\s*\|',l):continue
    c=[x.strip() for x in l.strip().strip('|').split('|')];n+=1
    if len(c)!=6:bad.append(f'{c[0]}: {len(c)} columns instead of 6');continue
    k,pic,sheet,model,diff,v=c;p=os.path.join(d,pic);v=v.upper()
    if not os.path.isfile(p):bad.append(f'{k}: no picture {pic}')
    elif built and os.path.getmtime(p)<built:bad.append(f'{k}: the picture is older than the model: make a new folder and look again')
    if v not in V:bad.append(f'{k} {pic}: not judged');continue
    V[v]+=1
    if len(W(sheet))<8 or len(W(model))<8:bad.append(f'{k} {pic}: describe both halves, eight words or more each')
    elif W(sheet)==W(model):bad.append(f'{k} {pic}: both halves have the same words: describe what each one really shows')
    if ' '.join(W(model)) in seen and W(model):bad.append(f'{k} {pic}: copied from line '+seen[' '.join(W(model))])
    seen[' '.join(W(model))]=k
    if v=='OPEN':bad.append(f'{k} {pic}: OPEN: {diff or "say what differs"}')
    if v=='ASK' and len(W(diff))<5:bad.append(f'{k} {pic}: ASK needs a reason')
for b in bad:print(b)
print(f'\n{n} windows: {V["SAME"]} same, {V["OPEN"]} open, {V["ASK"]} for the user, {len(bad)} still to do')
if n and not bad:print('THE WATCHER FOUND NOTHING MORE')
sys.exit(0 if n and not bad else 1)
