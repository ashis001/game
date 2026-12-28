# trace.py: reads the shape out of a drawing as numbers, and says in centimetres where the model differs from it. Needs Python with numpy and pillow.
# python3 trace.py read  sheet.png X,Y,W,H TOP,GROUND METRES out_prefix [--cx PIXEL] [--tol 30] [--cut x0,y0,x1,y1 ...]
#    crop with ONE figure in ONE view; TOP and GROUND = pixel rows of the top of the head and the soles, METRES = real height between them
#    -> out_prefix_grid.png (enlarged, pixel numbers on the grid, red line = the outline it found), out_prefix_mask.png and a table of widths from top to ground
# python3 trace.py score out_NAME/parts_draft [folder the picture paths in match start from] [--tol 30] [--cut ...] [--mask file.png] [--only Part,Part]
#    uses the match entries of the model -> how much of the outline agrees, the worst places in cm, and *_diff.png: grey = both, BLUE = only in the drawing (add there), RED = only in the model (take away)
# --bare: for the body before clothes and weapons: how much of the body lies inside the drawing, and only the places where it sticks out
# --fill x,y ...: this gap is body, not paper (a white shirt, a pale face on pale paper). --solid: fill every gap inside the outline. --tol: higher when paper is taken for figure, lower when bits of the figure are missing. --cut: boxes of text, arrows or a neighbour to ignore. --mask: your own black and white picture of the crop, white = figure
import sys,json,os,math,numpy as np
from PIL import Image,ImageDraw,ImageFilter
A=sys.argv[1:];num=lambda s:[float(v) for v in s.split(',')]
def opt(k,d=None):return A[A.index(k)+1] if k in A else d
def cuts():
    r=[]
    if '--cut' in A:
        for s in A[A.index('--cut')+1:]:
            if s.startswith('--'):break
            r.append([int(v) for v in num(s)])
    return r
def fills():
    r=[]
    if '--fill' in A:
        for s in A[A.index('--fill')+1:]:
            if s.startswith('--'):break
            r.append(num(s))
    return r
def flood(free,seeds):
    """all free pixels that can be reached from the seeds"""
    h,w=free.shape;seen=np.zeros_like(free);st=[(y,x) for y,x in seeds if free[y,x]]
    for y,x in st:seen[y,x]=1
    while st:
        y,x=st.pop()
        for b,a in((y+1,x),(y-1,x),(y,x+1),(y,x-1)):
            if 0<=b<h and 0<=a<w and free[b,a] and not seen[b,a]:seen[b,a]=1;st.append((b,a))
    return seen
def figure(img,crop,tol,cut):
    """the figure in the crop: what differs from the paper, holes filled, largest piece only"""
    x,y,w,h=[int(v) for v in crop];f=np.asarray(img.convert('RGB').crop((x,y,x+w,y+h)).filter(ImageFilter.GaussianBlur(.6)),float);Y,X=np.mgrid[0:h,0:w];X=X/w-.5;Y=Y/h-.5
    B=np.stack([np.ones_like(X),X,Y,X*Y,X*X,Y*Y],-1).reshape(-1,6);q=f.reshape(-1,3);e=(X*X+Y*Y).ravel();ok=(np.abs(X).ravel()>.46)|(np.abs(Y).ravel()>.46);med=np.median(q[ok],0);ok&=np.abs(q-med).sum(1)<90
    for i in range(8):
        c=np.linalg.lstsq(B[ok],q[ok],rcond=None)[0];d=np.abs(q-B@c).sum(1);ok=d<max(tol*.8,12)
    m=(d>tol).reshape(h,w)
    for a,b,c_,d_ in cut:m[max(0,b-y):max(0,d_-y),max(0,a-x):max(0,c_-x)]=0
    m=np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MaxFilter(3)))>0
    edge=[(0,i) for i in range(w)]+[(h-1,i) for i in range(w)]+[(i,0) for i in range(h)]+[(i,w-1) for i in range(h)]
    o=m;m=~flood(~m,edge);gap=m&~o
    while gap.any(): # a large patch of paper inside the outline is a gap, such as between the legs over a painted shadow
        s=tuple(np.argwhere(gap)[0]);p=flood(gap,[s]);gap&=~p
        if p.sum()>.004*m.sum() and '--solid' not in A and not any(0<=int(v-y)<p.shape[0] and 0<=int(u-x)<p.shape[1] and p[int(v-y),int(u-x)] for u,v in fills()):m&=~p;print('gap left open at picture pixel %d,%d. If that is body, add --fill %.0f,%.0f'%(lambda q:(q[1]+x,q[0]+y)*2)(np.argwhere(p)[len(np.argwhere(p))//2]))
    m=np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3)))>0
    best=None;left=m.copy()
    while left.any():
        s=tuple(np.argwhere(left)[0]);p=flood(left,[s]);left&=~p
        if best is None or p.sum()>best.sum():best=p
    if best is None:sys.exit('nothing found: lower --tol')
    return best
def border(m):
    p=np.pad(m,1);return m&~(p[:-2,1:-1]&p[2:,1:-1]&p[1:-1,:-2]&p[1:-1,2:])
def runs(r):
    d=np.flatnonzero(np.diff(np.concatenate([[0],r.astype(int),[0]])));return [(a,b) for a,b in zip(d[::2],d[1::2]) if b-a>2]
def read():
    img=Image.open(A[1]);crop=num(A[2]);top,gr=num(A[3]);H=float(A[4]);out=A[5];k=H/(gr-top);x0,y0=int(crop[0]),int(crop[1]);m=figure(img,crop,float(opt('--tol',30)),cuts())
    Image.fromarray((m*255).astype('u1')).save(out+'_mask.png')
    ys=np.flatnonzero(m.any(1));cx=float(opt('--cx',0)) or x0+np.median([np.flatnonzero(m[y]).mean() for y in ys[len(ys)//8:len(ys)//2]])
    z=max(2,min(4,int(2400//max(m.shape))));g=img.convert('RGB').crop((x0,y0,x0+m.shape[1],y0+m.shape[0])).resize((m.shape[1]*z,m.shape[0]*z),3);a=np.array(g);b=np.asarray(Image.fromarray((border(m)*255).astype('u1')).resize(g.size,0))>0;a[b]=[255,40,40];g=Image.fromarray(a);d=ImageDraw.Draw(g,'RGBA')
    for v in range((x0//25+1)*25,x0+m.shape[1],25):d.line([((v-x0)*z,0),((v-x0)*z,g.size[1])],(255,255,255,120 if v%50==0 else 50));v%50==0 and d.text(((v-x0)*z+2,1),str(v),(255,255,0,255))
    for v in range((y0//25+1)*25,y0+m.shape[0],25):d.line([(0,(v-y0)*z),(g.size[0],(v-y0)*z)],(255,255,255,120 if v%50==0 else 50));v%50==0 and d.text((1,(v-y0)*z+1),str(v),(255,255,0,255))
    g.save(out+'_grid.png');print('k = %.5f metres per pixel, cx = %.1f, ground = %g. match entry: {crop:[%s],k:%.5f,cx:%.1f,ground:%g}'%(k,cx,gr,A[2],k,cx,gr))
    print('Open %s_grid.png first: the red line must run round the figure and nothing else.\nheight%%  pixel row  z m    pieces across, left to right: from x to x in metres (width)'%out)
    for p in range(100,-1,-4):
        y=int(round(gr-(gr-top)*p/100))-y0
        if 0<=y<m.shape[0]:print('%5d %9d %7.3f   '%(p,y+y0,(gr-y-y0)*k)+'   '.join('%+.3f to %+.3f (%.3f)'%((a+x0-cx)*k,(b+x0-cx)*k,(b-a)*k) for a,b in runs(m[y])))
def score():
    d=A[1];base=A[2] if len(A)>2 and not A[2].startswith('--') else next((b for b in(os.path.join(os.path.abspath(d),'../..'),os.path.join(os.path.abspath(d),'..'),os.path.dirname(os.path.abspath(__file__))) if any(os.path.exists(os.path.join(b,q['image'])) for q in json.load(open(d+'/parts.json')).get('match',[]))),'.');I=json.load(open(d+'/parts.json'));only=opt('--only');bad=0
    if not I.get('match'):sys.exit('no match entry in M.done({match:[...]})')
    pts=[]
    for p in I['parts']:
        if only and p['name'] not in only.split(','):continue
        v=np.fromfile('%s/%s.p'%(d,p['name']),'<f4').reshape(-1,3);f=np.fromfile('%s/%s.f'%(d,p['name']),'<i4');s=np.fromfile('%s/%s.s'%(d,p['name']),'<i4');o=np.concatenate([[0],np.cumsum(s)[:-1]]);t=np.stack([f[o],f[o+1],f[o+2]],1);q=o[s==4];t=np.concatenate([t,np.stack([f[q],f[q+2],f[q+3]],1)]);pts.append((v,t))
    for i,c in enumerate(I['match']):
        k=c['k'];x0,y0,w,h=[int(v) for v in c['crop']];t=math.radians(c.get('turn',0));m=np.asarray(Image.open(opt('--mask')).convert('L').resize((w,h)))>127 if '--mask' in A else figure(Image.open(os.path.join(base,c['image'])),c['crop'],float(opt('--tol',30)),cuts());n=np.zeros((h,w),bool);rs=np.random.RandomState(1)
        for v,tr in pts:
            q=np.stack([c['cx']+(v[:,0]*math.cos(t)-v[:,1]*math.sin(t))/k-x0,c['ground']-v[:,2]/k-y0],1);T=q[tr];l=np.maximum(np.linalg.norm(T[:,1]-T[:,0],axis=1),np.linalg.norm(T[:,2]-T[:,0],axis=1));r=np.clip(np.ceil(l*l*2),1,20000).astype(int);R=np.repeat(np.arange(len(T)),r);u=rs.rand(len(R));e=np.sqrt(rs.rand(len(R)));P=np.concatenate([q,T[R,0]*(1-e)[:,None]+T[R,1]*(e*(1-u))[:,None]+T[R,2]*(e*u)[:,None]]).astype(int);g=(P[:,0]>=0)&(P[:,0]<w)&(P[:,1]>=0)&(P[:,1]<h);n[P[g,1],P[g,0]]=1
        iou=(m&n).sum()/(m|n).sum();im=np.full((h,w,3),25,'u1');im[m&n]=150;im[m&~n]=[60,110,255];im[n&~m]=[255,60,50];out='%s_match%d_diff.png'%(os.path.normpath(d),i);Image.fromarray(im).resize((w*2,h*2),0).save(out)
        print('match%d: %.0f%% %s. Picture: %s'%((i,100*(m&n).sum()/max(n.sum(),1),'of the bare body lies inside the drawing',out) if '--bare' in A else (i,iou*100,'of the two outlines agree',out)));H=np.flatnonzero(m.any(1));res=[]
        for a in np.linspace(H[0],H[-1],25)[:-1].astype(int):
            b=min(h,a+max(2,(H[-1]-H[0])//24));M=m[a:b];N=n[a:b]
            for s in runs((M^N).mean(0)>.6):
                if s[1]-s[0]<max(3,.012*(H[-1]-H[0])):continue
                blue=M[:,s[0]:s[1]].mean()>.5
                if blue and '--bare' in A:continue
                res.append(((s[1]-s[0])*k,blue,(c['ground']-y0-(a+b)/2)*k,((s[0]+s[1])/2+x0-c['cx'])*k,(s[0]+s[1])//2+x0,(a+b)//2+y0))
        res.sort(reverse=True)
        for s in res[:12]:print('  %5.1f cm %s at height %.2f m, x %+.2f m (picture pixel %d,%d)'%(s[0]*100,'MISSING, add clay' if s[1] else 'TOO MUCH, take away',*s[2:]))
        print('  widest difference %.1f%% of the height'%(100*res[0][0]/((H[-1]-H[0])*k)) if res else '  no difference wider than 1.2% of the height')
if len(A)<2 or A[0] not in('read','score'):sys.exit(open(__file__).read().split('import sys')[0])
read() if A[0]=='read' else score()
