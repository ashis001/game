# outline.py: the outline of ONE part of a drawing (horn, blade, plate, sleeve, eye, wheel, window), also when it lies inside the figure. Draws it as a red line and gives its points. Needs Python with numpy and Pillow.
# python3 outline.py draw sheet.png X,Y,W,H OUT/name --in x,y ... [--out x,y ...] [--paper x,y ...] [--k METRES --cx PIXEL --ground PIXEL] [--own METRES] [--fine 0.7]
#    X,Y,W,H  box round the part, a little larger than it. Everything on the rim of the box counts as "not the part"
#    --in     places inside the part, --out places that are not: x,y or a stroke x,y-x,y-x,y. All in sheet pixels. A stroke through EVERY colour of the part.
#    --paper  places on the empty paper beside the part, one in every bay of it. The even area round each is taken away as a whole, which makes this edge exact
#    --k ...  as in the match entry: points in metres on the model. --own 0.42: the part alone, 0.42 m high, middle at 0,0 (for plate() of a blade or badge drawn apart)
#    --fine   how far a point may lie from the line, in pixels. Smaller = more points
#    -> OUT/name.png (red line, numbered points, grid; green = your --in, blue = --out, light blue = --paper), OUT/name.json, and the points as code
# python3 outline.py draw sheet.png X,Y,W,H OUT/name --line x,y x,y x,y ...    you read the corners off the grid yourself; the tool draws them so that you can see whether they lie on the part
# python3 outline.py match OUT/name.json CROP out_NAME/light_match0_raw.png    finds the same part in the picture of the model: red = drawing, blue = model, agreement and the widest differences. CROP = crop of the match entry
import sys,os,json,heapq,numpy as np
from PIL import Image,ImageDraw,ImageFilter
A=sys.argv[1:]
if len(A)<4 or A[0] not in('draw','match'):sys.exit(open(__file__).read().split('import sys')[0])
opt=lambda k,d=None:A[A.index(k)+1] if k in A else d
def many(k):
    r=[]
    if k in A:
        for s in A[A.index(k)+1:]:
            if s.startswith('--'):break
            r.append([[float(v) for v in p.split(',')] for p in s.split('-')])
    return r
def cells(seeds,x0,y0,w,h):
    r=set()
    for a,b in((p,q) for s in seeds for p,q in zip(s,s[1:] or s)):
        n=int(max(abs(a[0]-b[0]),abs(a[1]-b[1])))*2+1
        for t in np.linspace(0,1,n):
            x=int(a[0]+(b[0]-a[0])*t-x0);y=int(a[1]+(b[1]-a[1])*t-y0)
            if 0<=x<w and 0<=y<h:r.add((y,x))
            else:print('%g,%g lies outside the box'%tuple(a));break
    return r
def wand(I,seeds,tol=20):
    """the even area round a seed that has its colour: the paper, a wall, the sky"""
    h,w=I.shape[:2];m=np.zeros((h,w),bool)
    for y,x in seeds:
        if m[y,x]:continue
        c=np.median(I[max(0,y-2):y+3,max(0,x-2):x+3].reshape(-1,3),0);ok=np.abs(I-c).max(2)<tol;st=[(y,x)];m[y,x]=1
        while st:
            y,x=st.pop()
            for v,u in((y+1,x),(y-1,x),(y,x+1),(y,x-1)):
                if 0<=v<h and 0<=u<w and ok[v,u] and not m[v,u]:m[v,u]=1;st.append((v,u))
    return m
def near(m,r):return np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MaxFilter(2*r+1)))>0
def walk(I,seeds,extra):
    """cost of the cheapest way from the seeds to every pixel; a change of colour is expensive"""
    h,w=extra.shape;D=np.full((h,w),1e9);q=[];gx,gy=np.abs(I[:,1:]-I[:,:-1]).max(2),np.abs(I[1:]-I[:-1]).max(2);n=np.median(np.concatenate([gx.ravel(),gy.ravel()]));sx=(np.maximum(0,gx-n)/9+.03).tolist();sy=(np.maximum(0,gy-n)/9+.03).tolist();e=extra.tolist();d=D.tolist()
    for y,x in seeds:d[y][x]=0;q.append((0,y,x))
    heapq.heapify(q)
    while q:
        c,y,x=heapq.heappop(q)
        if c>d[y][x]:continue
        for b,a,s in((y,x+1,sx[y][x] if x<w-1 else 0),(y,x-1,sx[y][x-1] if x else 0),(y+1,x,sy[y][x] if y<h-1 else 0),(y-1,x,sy[y-1][x] if y else 0)):
            if s:
                n=c+s+e[b][a]
                if n<d[b][a]:d[b][a]=n;heapq.heappush(q,(n,b,a))
    return np.array(d)
def part(img,box,ins,outs,paper=()):
    """-> field: above 0 inside the part, for the box"""
    x0,y0,w,h=box;im=img.convert('RGB').crop((x0,y0,x0+w,y0+h));I=np.asarray(im.filter(ImageFilter.GaussianBlur(.5)),float);a=cells(ins,x0,y0,w,h);o=cells(outs,x0,y0,w,h);pap=wand(I,cells(paper,x0,y0,w,h));b={tuple(q) for q in np.argwhere(pap)}|o|{(y,x) for y in range(h) for x in(0,w-1)}|{(y,x) for x in range(w) for y in(0,h-1)};b-=a
    if not a:sys.exit('give at least one --in place inside the box')
    z=np.zeros((h,w));p,q=walk(I,a,z),walk(I,b,z);B=(I/22).astype(int)
    for _ in range(2): # learn the colours of both sides, then divide again
        m=p<q;H=[]
        for s in(m,~m):
            g=np.zeros((12,12,12));np.add.at(g,tuple(B[s].T),1);g=np.pad(g,1);g=sum(np.roll(g,(i,j,k),(0,1,2)) for i in(-1,0,1) for j in(-1,0,1) for k in(-1,0,1))[1:-1,1:-1,1:-1];H.append((g/max(g.sum(),1))[tuple(B.reshape(-1,3).T)].reshape(h,w)+1e-6)
        c=H[0]/(H[0]+H[1]);p,q=walk(I,a,.5*(1-c)),walk(I,b,.5*c)
    f=np.clip((q-p)/(p+q+1e-9)*4,-1,1);m=f>0;keep=np.zeros_like(m);st=[s for s in a if m[s]] # only what hangs together with a seed
    for s in st:keep[s]=1
    while st:
        y,x=st.pop()
        for v,u in((y+1,x),(y-1,x),(y,x+1),(y,x-1)):
            if 0<=v<h and 0<=u<w and m[v,u] and not keep[v,u]:keep[v,u]=1;st.append((v,u))
    if pap.any():
        r=max(2,round(.02*max(w,h)));keep|=near(keep,r)&near(pap,r)&~pap # the ink line between the part and the paper belongs to the part
    return np.where(keep,1.,0.)
def contour(f,s=4):
    """the longest edge line of the field, in pixels of the box"""
    h,w=f.shape;F=np.asarray(Image.fromarray((np.pad(f,2)*255).astype('u1')).resize(((w+4)*s,(h+4)*s),2).filter(ImageFilter.GaussianBlur(s*.6)),float)>127;seg={}
    E=np.pad(F,1).astype(int)
    for y,x in np.argwhere(E[1:-1,1:-1]==1): # edges of the enlarged pixels, inside on the left hand
        if not E[y,x+1]:seg.setdefault((x+1,y),[]).append((x,y))
        if not E[y+2,x+1]:seg.setdefault((x,y+1),[]).append((x+1,y+1))
        if not E[y+1,x]:seg.setdefault((x,y),[]).append((x,y+1))
        if not E[y+1,x+2]:seg.setdefault((x+1,y+1),[]).append((x+1,y))
    best=[];big=0
    while seg:
        p0=next(iter(seg));p=p0;L=[]
        while p in seg:
            L.append(p);n=seg[p].pop()
            if not seg[p]:del seg[p]
            p=n
        big+=len(L)>40*s*.5;best=max(best,L,key=len)
    if big>1:print('PIECES: %d lines were found, only the longest is used. A neighbour that cuts the part in two: run once for each piece, or read the hidden corners yourself with --line'%big)
    P=np.array(best,float);n=2*s+1;P=sum(np.roll(P,i,0) for i in range(-s//2,s//2+1))/(len(range(-s//2,s//2+1)));return P/s-2
def thin(P,e):
    """fewest points that stay within e of the line (Douglas-Peucker); corners stay"""
    def go(a,b):
        if b-a<2:return []
        d=P[b%len(P)]-P[a];l=np.hypot(*d);q=P[a+1:b]-P[a];r=np.abs(d[0]*q[:,1]-d[1]*q[:,0])/l if l>1e-9 else np.hypot(*q.T);i=int(r.argmax())
        return go(a,a+1+i)+[a+1+i]+go(a+1+i,b) if r[i]>e else []
    j=int(np.hypot(*(P-P[0]).T).argmax());i=int(np.hypot(*(P-P[j]).T).argmax());P=np.roll(P,-i,0);j=(j-i)%len(P);sys.setrecursionlimit(9999);return P[[0]+go(0,j)+[j]+go(j,len(P))]
def fill(P,w,h,s=4):
    m=Image.new('L',(w*s,h*s));ImageDraw.Draw(m).polygon([(x*s,y*s) for x,y in P],fill=255);return np.asarray(m)>127
def grid(img,box,z):
    x0,y0,w,h=box;g=img.convert('RGB').crop((x0,y0,x0+w,y0+h)).resize((w*z,h*z),3);d=ImageDraw.Draw(g,'RGBA');n=next(q for q in(5,10,25,50) if max(w,h)/q<=16)
    for v in range((x0//n+1)*n,x0+w,n):d.line([((v-x0)*z,0),((v-x0)*z,h*z)],(255,255,255,70));d.text(((v-x0)*z+2,1),str(v),(255,230,0,255),stroke_width=1,stroke_fill=(0,0,0,255))
    for v in range((y0//n+1)*n,y0+h,n):d.line([(0,(v-y0)*z),(w*z,(v-y0)*z)],(255,255,255,70));d.text((1,(v-y0)*z+1),str(v),(255,230,0,255),stroke_width=1,stroke_fill=(0,0,0,255))
    return g,d
def ring(d,P,z,col,w=2):q=[(x*z,y*z) for x,y in P];d.line(q+q[:1],col,w)
if A[0]=='draw':
    img=Image.open(A[1]);x0,y0,w,h=box=[int(float(v)) for v in A[2].split(',')];out=A[3];os.makedirs(os.path.dirname(os.path.abspath(out)),exist_ok=True);ins,outs,paper,line=many('--in'),many('--out'),many('--paper'),many('--line')
    if x0<0 or y0<0 or x0+w>img.width or y0+h>img.height:sys.exit('the box leaves the picture (%d x %d)'%img.size)
    if line:P=T=np.array([p[0] for p in line])-[x0,y0]
    else:P=contour(part(img,box,ins,outs,paper));T=thin(P,float(opt('--fine',.7)))
    z=max(2,min(10,1200//max(w,h)));g,d=grid(img,box,z);ring(d,P,z,(255,30,30,255),3)
    for i,(x,y) in enumerate(T):
        d.ellipse([x*z-3,y*z-3,x*z+3,y*z+3],fill=(255,255,255,255),outline=(255,0,0,255));(len(T)<40 or i%5==0) and d.text((x*z+4,y*z-5),str(i),(255,255,255,255),stroke_width=1,stroke_fill=(160,0,0,255))
    for S,c in((ins,(40,230,60,255)),(outs,(60,120,255,255)),(paper,(90,230,255,255))):
        for s in S:q=[((p[0]-x0)*z,(p[1]-y0)*z) for p in s];d.line(q,c,4) if len(q)>1 else None;a=q[0];d.ellipse([a[0]-5,a[1]-5,a[0]+5,a[1]+5],fill=c)
    g.save(out+'.png');lo,hi=T.min(0),T.max(0)
    if opt('--own'):k=float(opt('--own'))/(hi[1]-lo[1]);c=(lo+hi)/2;M=(T-c)*[k,-k]
    elif opt('--k'):k=float(opt('--k'));M=(T+[x0-float(opt('--cx')),y0-float(opt('--ground'))])*[k,-k]
    else:k=1;M=T+[x0,y0]
    if len(M)>2 and np.sum(M[:,0]*np.roll(M[:,1],-1)-M[:,1]*np.roll(M[:,0],-1))<0:M=M[::-1];T=T[::-1]
    json.dump({'sheet':os.path.abspath(A[1]),'box':box,'in':ins,'out':outs,'paper':paper,'pixels':(P[::max(1,len(P)//400)]+[x0,y0]).round(2).tolist(),'points':M.round(4).tolist()},open(out+'.json','w'))
    area=fill(P,w,h).mean();print('%s.png: %d points, %.1f x %.1f pixels%s'%(out,len(T),*(hi-lo),' = %.3f x %.3f m'%tuple((hi-lo)*k) if k!=1 else ''))
    if not line and area<.05:print('SMALL: the part fills only %.0f%% of the box. Give more --in places, or draw a tighter box'%(area*100))
    if not line and (lo.min()<1.5 or (np.array([w,h])-hi).min()<1.5):print('RIM: the line touches the box. Make the box larger there')
    print('LOOK at the picture: does the red line run round this part and nothing else?\nconst outline='+json.dumps(M.round(4 if k!=1 else 1).tolist(),separators=(',',':'))+';'+('' if k!=1 else '   // sheet pixels'))
else:
    J=json.load(open(A[1]));x0,y0,w,h=box=J['box'];cx,cy,cw,ch=[int(float(v)) for v in A[2].split(',')];M=Image.open(A[3]).convert('RGBA');bg=Image.new('RGB',M.size,(236,232,222));bg.paste(M,(0,0),M);M=bg.resize((cw,ch),3);full=Image.new('RGB',(max(cx+cw,x0+w),max(cy+ch,y0+h)),(236,232,222));full.paste(M,(cx,cy))
    P=np.array(J['pixels'])-[x0,y0];Q=contour(part(full,box,J['in'] or [[(P.mean(0)+[x0,y0]).tolist()]],J['out'],J.get('paper') or []));a,b=fill(P,w,h),fill(Q,w,h);z=max(2,min(10,900//max(w,h)));L=[]
    for im in(Image.open(J['sheet']),full):g,d=grid(im,box,z);ring(d,Q,z,(60,120,255,255),3);ring(d,P,z,(255,30,30,255),3);L.append(g)
    o=Image.new('RGB',(w*z*2+10,h*z),(255,255,255));o.paste(L[0],(0,0));o.paste(L[1],(w*z+10,0));f=A[1][:-5]+'_match.png';o.save(f);iou=(a&b).sum()/(a|b).sum();size=np.hypot(*np.ptp(P,0))
    print('%s: %.0f%% of the two outlines agree. Red: drawing, blue: model'%(f,iou*100));D=np.array([np.hypot(*(Q-p).T).min() for p in P]);seen=np.zeros(len(P),bool);n=0
    for i in np.argsort(-D):
        if seen[i] or D[i]<.03*size or n>5:continue
        n+=1;seen|=np.hypot(*(P-P[i]).T)<.15*size;q=Q[np.hypot(*(Q-P[i]).T).argmin()];print('  at sheet pixel %.0f,%.0f the line of the model lies %.1f pixels away (%.0f%% of the part): move it by %+.1f to the right, %+.1f down'%(*(P[i]+[x0,y0]),D[i],100*D[i]/size,*(P[i]-q)))
    print('OK: closer than 85%' if iou>=.85 else 'WEAK. First look whether BOTH lines found the right part; if the blue one did not, the model has another colour or no clear edge there');sys.exit(0 if iou>=.85 else 1)
