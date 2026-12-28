import numpy as np;from PIL import Image,ImageDraw,ImageFilter
rng=np.random.default_rng(5)
def fbm(n,o=5,s=4):
    a=np.zeros((n,n))
    for k in range(o):
        m=s*2**k;g=rng.random((m,m)).astype('f4');g=np.pad(g,2,mode='wrap');im=Image.fromarray(g).resize(((m+4)*n//m,)*2,3);q=2*n//m;a+=np.asarray(im)[q:q+n,q:q+n]/2**k
    a-=a.min();return a/a.max()
def save(a,p):Image.fromarray((np.clip(a,0,1)*255).astype('u1')).save(p)
N=1024
# wallpaper: one tile 0.55 m, a drawn damask flower, half-drop repeat
def motif(sz):
    im=Image.new('L',(sz*2,sz*2),0);d=ImageDraw.Draw(im);S=sz*2;c=S/2
    def leaf(x,y,l,w,a,f=255):
        t=np.linspace(0,1,40);px=np.r_[t,t[::-1]]*l;py=np.r_[np.sin(np.pi*t**.8)*w,-np.sin(np.pi*t[::-1]**.8)*w];ca,sa=np.cos(a),np.sin(a);d.polygon([(x+X*ca-Y*sa,y+X*sa+Y*ca) for X,Y in zip(px,py)],fill=f)
    U=-np.pi/2
    for s in(-1,1):
        for a,l,w,y in((.35,.30,.045,.62),(.8,.27,.05,.66),(1.25,.24,.045,.70),(1.9,.2,.04,.72),(.5,.2,.035,.40),(1.0,.17,.035,.42)):leaf(c,S*y,S*l,S*w,U+s*a)
        for a,l,w,y in((.35,.24,.012,.60),(.8,.21,.012,.645)):leaf(c+s*S*.01,S*y,S*l,S*w,U+s*a,0)
        d.arc([c+s*S*.17-S*.09,S*.70,c+s*S*.17+S*.09,S*.88],0,360,fill=255,width=int(S*.018))
    leaf(c,S*.62,S*.5,S*.06,U);leaf(c,S*.56,S*.34,S*.018,U,0);leaf(c,S*.70,S*.2,S*.05,-U);d.ellipse([c-S*.03,S*.63,c+S*.03,S*.69],fill=0);return np.asarray(im.resize((sz,sz),3))/255.
m=motif(N//2);M=np.zeros((N,N));M[:N//2,:N//2]=m;M[N//2:,N//2:]=m;M=np.maximum(M,0);n1=fbm(N,6,3);n2=fbm(N,4,64);w=np.clip(M*(.75+.5*n2)-.25*(n2>.72),0,1)[...,None]
A=np.array([.150,.050,.052]);B_=np.array([.33,.155,.105]);col=(A*(1-w)+B_*w)*(.62+.6*n1[...,None])*(.9+.2*n2[...,None]);save(col**(1/1.6),'tex/wall.png');save(.5+.4*(M-.5)*.8+.1*n2,'tex/wall_b.png')
# floor: old boards, 2.2 m tile
N=2048;c=np.zeros((N,N,3));b=np.ones((N,N));gr=fbm(N,6,4)
nb=16;W=N//nb
for i in range(nb):
    y0=rng.integers(0,N);g=np.asarray(Image.fromarray((rng.random((8,W))*1.).astype('f4')).resize((W,N),3));fine=np.asarray(Image.fromarray(rng.random((24,W)).astype('f4')).resize((W,N),3));base=np.array([.23,.125,.07])*(.7+.55*rng.random())
    for j,(s,e) in enumerate(((0,N//2+rng.integers(-300,300)),(0,N))):pass
    cut=N//2+rng.integers(-300,300);tint=np.where(np.arange(N)<cut,1,.78+.35*rng.random())[:,None];v=(.7+.35*g+.3*fine)*tint;c[:,i*W:(i+1)*W]=np.roll(base*v[...,None],y0,0);bb=np.ones((N,W));bb[:,:5]=0;bb[:,-3:]=.2;bb[cut:cut+6]=0;bb[:6]=0;b[:,i*W:(i+1)*W]=np.roll(bb*(.8+.2*fine),y0,0)
save((c*(.55+.7*gr[...,None])*np.clip(b*1.5,.15,1)[...,None])**(1/1.8),'tex/floor.png');save(b,'tex/floor_b.png');save(.28+.5*gr*(.6+.4*b)+.35*(1-b),'tex/floor_r.png')
# rug 0.95 x 1.9 m
w,h=700,1400;im=Image.new('RGB',(w,h),(74,14,20));d=ImageDraw.Draw(im)
for i,cl in((0,(30,10,14)),(26,(150,110,62)),(38,(40,12,18)),(92,(150,110,62)),(100,(84,16,22))):d.rectangle([i,-9,w-i,h+9],fill=cl)
for y in range(0,h,70):
    for x in(65,w-65):d.polygon([(x,y+8),(x+18,y+35),(x,y+62),(x-18,y+35)],fill=(150,110,62));d.polygon([(x,y+20),(x+9,y+35),(x,y+50),(x-9,y+35)],fill=(90,20,26))
for y in range(-175,h+175,350):
    for k,cl in((165,(120,84,50)),(148,(46,12,20)),(110,(134,96,56)),(98,(84,16,22)),(46,(150,110,62)),(34,(30,10,14))):d.polygon([(w/2,y+175-k),(w/2+k,y+175),(w/2,y+175+k),(w/2-k,y+175)],fill=cl)
a=np.asarray(im)/255.;q=np.asarray(Image.fromarray(fbm(1024,6,4).astype('f4')).resize((w,h)));a=a*(.45+.7*q[...,None])*(.8+.4*rng.random((h,w,1)));save(a,'tex/rug.png')
# portraits: faceless old family
for k,(coat,hair,bg) in enumerate([((22,24,30),(50,44,40),(58,44,30)),((60,24,26),(26,18,14),(38,46,40)),((30,36,28),(110,104,96),(64,40,34))]):
    im=Image.new('RGB',(480,640),bg);d=ImageDraw.Draw(im);d.ellipse([60,430,420,900],fill=coat);d.polygon([(205,440),(275,440),(240,540)],fill=(170,160,140));d.rectangle([212,380,268,460],fill=(150,118,92));d.ellipse([155,150,325,350],fill=hair);d.ellipse([170,180,310,410],fill=(164,130,102))
    if k==1:d.pieslice([140,130,340,420],180,360,fill=hair);d.rectangle([140,270,172,440],fill=hair);d.rectangle([308,270,340,440],fill=hair)
    for x in(208,272):d.ellipse([x-17,268,x+17,296],fill=(28,18,14))
    im=im.filter(ImageFilter.GaussianBlur(5));a=np.asarray(im)/255.;q=np.asarray(Image.fromarray(fbm(1024,6,6).astype('f4')).resize((480,640)));y,x=np.mgrid[-1:1:640j,-1:1:480j];save(a*(.35+.8*q[...,None])*np.clip(1.25-.7*(x*x+y*y),0,1)[...,None],f'tex/p{k}.png')
save(np.clip((fbm(1024,6,5)-.45)*1.6,0,1)*.6+np.clip(fbm(1024,3,90)-.72,0,1),'tex/dust.png')
