# Paints the textures of the new look. All made here from numbers; the wood, thatch and stone start from our CC0 pictures.
import numpy as np, cv2, os
R=np.random.default_rng(7); O='assets/vale/'; G='assets/ground/'
def noise(n,cells,seed,octv=4,gain=.5):
    r=np.random.default_rng(seed); out=np.zeros((n,n)); a=1;t=0
    for o in range(octv):
        c=cells*2**o; g=r.random((c,c)); g=np.pad(g,2,mode='wrap'); s=n//c
        b=cv2.resize(g.astype(np.float32),None,fx=s,fy=s,interpolation=cv2.INTER_CUBIC); out+=a*b[2*s:2*s+n,2*s:2*s+n]; t+=a; a*=gain
    return out/t
def norm(a): return (a-a.min())/(a.max()-a.min())
def kuwahara(im,k): # flat brush dabs with clean edges
    im=np.pad(im,((32,32),(32,32),(0,0)),mode='wrap').astype(np.float32); g=im.mean(2); d=k*2+1; best=None
    m=cv2.blur(im,(k+1,k+1)); m1=cv2.blur(g,(k+1,k+1)); v=cv2.blur(g*g,(k+1,k+1))-m1*m1; h=k//2; M=[];V=[]
    for dx,dy in ((-h,-h),(h,-h),(-h,h),(h,h)): M.append(np.roll(m,(dy,dx),(0,1))); V.append(np.roll(v,(dy,dx),(0,1)))
    i=np.argmin(np.stack(V),0); return np.take_along_axis(np.stack(M),i[None,...,None],0)[0][32:-32,32:-32]
def save(n,a): cv2.imwrite(O+n,np.clip(a*255,0,255).astype(np.uint8)[...,[2,1,0,3] if a.shape[2]==4 else [2,1,0]])
# ---- brush noise: r big soft patches, g brush dabs, b streaks
n=1024
def dabs(seed,cnt,lo,hi,ratio,ang):
    r=np.random.default_rng(seed); im=np.full((n,n),.5,np.float32)
    for i in range(cnt):
        x,y=r.random(2)*n; l=r.uniform(lo,hi); a=ang+r.normal(0,.35); v=float(np.clip(r.normal(.5,.2),0,1))
        for ox in(-n,0,n):
            for oy in(-n,0,n):
                if -hi<x+ox<n+hi and -hi<y+oy<n+hi: cv2.ellipse(im,(int(x+ox),int(y+oy)),(int(l),int(l*ratio)),np.degrees(a),0,360,v,-1,cv2.LINE_AA)
    b=np.pad(im,16,mode='wrap'); return cv2.GaussianBlur(b,(0,0),1.6)[16:-16,16:-16]
st=np.stack([norm(noise(n,4,1,4)),dabs(2,5200,14,46,.42,.5),dabs(3,5200,20,70,.13,1.57)],2); save('brush.png',st)
# ---- path: warm earth with round painted pebbles. rgb colour
p=noise(n,4,5,5)[...,None]; d=dabs(6,4200,16,50,.45,.1)[...,None]; base=np.array([.66,.47,.31])*(0.80+.24*p+.34*(d-.5)+.05); mask=np.ones((n,n),np.float32)
r=np.random.default_rng(9)
for i in range(330):
    x,y=r.random(2)*n; s=r.choice([r.uniform(5,10),r.uniform(11,24)],p=[.72,.28]); q=r.uniform(.6,.9); a=r.uniform(0,180); tone=np.array([.72,.60,.47])*r.uniform(.78,1.1)+r.normal(0,.015,3)
    for ox in(-n,0,n):
        for oy in(-n,0,n):
            X,Y=int(x+ox),int(y+oy)
            if not(-40<X<n+40 and -40<Y<n+40): continue
            def e(c,dx,dy,k):
                m=np.zeros((n,n),np.float32) if 0 else None
                x0,x1,y0,y1=max(X-40,0),min(X+40,n),max(Y-40,0),min(Y+40,n)
                if x0>=x1 or y0>=y1: return
                m=np.zeros((y1-y0,x1-x0),np.float32); cv2.ellipse(m,(int(X+dx-x0),int(Y+dy-y0)),(int(s*k),int(s*q*k)),a,0,360,1,-1,cv2.LINE_AA); m=cv2.GaussianBlur(m,(0,0),.8)[...,None]; base[y0:y1,x0:x1]=base[y0:y1,x0:x1]*(1-m)+c*m
            e(np.array([.40,.27,.19]),2.5,3.5,1.10); e(tone*.80,0,0,1.0); e(tone,-1,-1.5,.84); e(tone*1.13,-2,-3,.52)
save('path.png',base)
# ---- leaves. r = light on the leaf, g = which leaf, a = shape
def leaf(im,x,y,l,w,a,val,rib=True):
    t=np.linspace(0,1,14); wd=w*np.sin(np.pi*t**.78)**.85; ca,sa=np.cos(a),np.sin(a)
    P=np.concatenate([np.stack([t*l,wd],1),np.stack([t[::-1]*l,-wd[::-1]],1)]); Q=np.stack([x+P[:,0]*ca-P[:,1]*sa,y+P[:,0]*sa+P[:,1]*ca],1)
    U=np.concatenate([np.stack([t*l,wd],1),np.stack([t[::-1]*l,0*t],1)]); Q2=np.stack([x+U[:,0]*ca-U[:,1]*sa,y+U[:,0]*sa+U[:,1]*ca],1)
    g=float(R.random())
    cv2.fillPoly(im,[np.int32(Q*16)],(val*.80,g,0,1),cv2.LINE_AA,4); cv2.fillPoly(im,[np.int32(Q2*16)],(min(val*1.1,1),g,0,1),cv2.LINE_AA,4)
def cluster(name,cnt,ln,wd,spread,seed,size=512):
    global R; R=np.random.default_rng(seed); S=size*2; im=np.zeros((S,S,4),np.float32); c=S/2
    for i in range(cnt):
        k=1-i/cnt; rad=S*spread*np.sqrt(k)*R.uniform(.75,1); a=R.uniform(0,2*np.pi); x=c+np.cos(a)*rad; y=c+np.sin(a)*rad; l=S*ln*R.uniform(.8,1.2); aa=a+R.normal(0,.55); v=.46+.46*(1-k)+R.uniform(-.09,.09)
        leaf(im,x-np.cos(aa)*l*.4,y-np.sin(aa)*l*.4,l,S*wd*R.uniform(.85,1.15),aa,v)
    a=im[...,3]; m=(a>.5).astype(np.uint8); lab=cv2.distanceTransformWithLabels((1-m),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); L=lab[1]; ys,xs=np.nonzero(m); lut=np.zeros((L.max()+1,3),np.float32); lut[L[ys,xs]]=im[ys,xs,:3]; im[...,:3]=np.where(m[...,None]>0,im[...,:3],lut[L]) # colour bleeds past the edge
    save(name,cv2.resize(im,(size,size),interpolation=cv2.INTER_AREA))
cluster('leaves.png',120,.17,.036,.33,1); cluster('small_leaves.png',230,.105,.027,.37,2); cluster('petals.png',210,.085,.036,.37,3); cluster('long_leaves.png',90,.27,.024,.24,4)
# ---- clouds: 4 heaps, r = light, a = shape
S=1024; im=np.zeros((S,S,4),np.float32); W,H=512,512
for k in range(4):
    r=np.random.default_rng(30+k); X,Y=np.meshgrid(np.arange(W),np.arange(H)); hgt=np.full((H,W),-9e9); lit=np.zeros((H,W)); base=330
    for i in range(46):
        t=r.normal(0,.42); t=np.clip(t,-1,1); env=(1-abs(t)**1.6)*[.95,.6,1.1,.75][k]; rr=r.uniform(20,62)*(0.45+env*.75); cx=W/2+t*190; cy=base-rr*.35-r.random()*env*120
        d=np.hypot(X-cx,(Y-cy)*1.05); z=rr*rr-d*d; q=np.sqrt(np.maximum(z,0)); zz=np.where(z>0,q+r.uniform(-14,14),-9e9); up=hgt<zz; nx=(X-cx)/rr; ny=(Y-cy)/rr; l=.5-.32*nx*.8-.46*ny; lit=np.where(up,l,lit); hgt=np.where(up,zz,hgt)
    a=(hgt>-1e8).astype(np.float32); wob=noise(512,8,60+k,4); flat=1/(1+np.exp((Y-base-(wob-.5)*50)/9)); a=cv2.GaussianBlur(a,(0,0),2.0)*flat
    mx,my=(noise(512,16,70+k,4)-.5)*34,(noise(512,16,80+k,4)-.5)*34; rm=lambda q:cv2.remap(q.astype(np.float32),(X+mx).astype(np.float32),(Y+my).astype(np.float32),cv2.INTER_LINEAR)
    lit=cv2.GaussianBlur(cv2.GaussianBlur(np.where(a>.02,lit,.5).astype(np.float32),(0,0),7)*.7+lit.astype(np.float32)*.3,(0,0),2); lit=lit*(.62+.42*np.clip((base-Y)/170,0,1)); a=cv2.GaussianBlur(rm(a),(0,0),1.4); lit=rm(lit); x0,y0=(k%2)*W,(k//2)*H; im[y0:y0+H,x0:x0+W,0]=np.clip(lit,0,1); im[y0:y0+H,x0:x0+W,3]=a
im[...,1]=im[...,2]=im[...,0]; save('clouds.png',im)
# ---- wood, bamboo, thatch, stone repainted with brush dabs
for a,b,sat,k,gain in(('japanese_zelkova_bark_diff','bark',.9,14,1.25),('bamboo_wall_diff','bamboo',1.1,8,1.12),('thatch_roof_angled_diff','thatch',1.1,8,1.15)):
    q=cv2.imread(G+a+'_1k.jpg')[...,::-1]/255.; q=kuwahara(kuwahara(q,k),k//2+1); g=q.mean(2,keepdims=True); q=(g+(q-g)*sat)*gain; q=np.clip(.5+(q-.5)*1.05,0,1); save(b+'.png',q)
print('ok')
# ---- plank wood: long flowing strokes along x
r=np.random.default_rng(77); im=np.full((512,512,3),(.50,.36,.25),np.float32)
for i in range(1500):
    x,y=r.random(2)*512; l=r.uniform(40,150); h=r.uniform(1.5,6); c=np.array([.50,.36,.25])*r.uniform(.66,1.32)+r.normal(0,.012,3)
    for ox in(-512,0,512):
        for oy in(-512,0,512): cv2.ellipse(im,(int(x+ox),int(y+oy)),(int(l),max(1,int(h))),r.normal(0,1.5),0,360,tuple(map(float,c)),-1,cv2.LINE_AA)
save('wood.png',cv2.GaussianBlur(np.pad(im,((8,8),(8,8),(0,0)),mode='wrap'),(0,0),1.0)[8:-8,8:-8])
