# Paints the jungle leaves (our own work): banana leaf, palm frond, bamboo spray, hanging vine. python3 tools/paint_leaves.py
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
R=np.random.default_rng(8);O='assets/jungle/'
def st(a,e0,e1):t=np.clip((a-e0)/(e1-e0),0,1);return t*t*(3-2*t)
def smooth(w,h,k,s):return np.asarray(Image.fromarray((np.random.default_rng(s).random((k*h//w+1,k))*255).astype('u1')).resize((w,h),3)).astype(float)/255
def bleed(rgb,a): # colour under the clear parts, so edges have no dark line
    im=Image.fromarray((np.clip(rgb,0,1)*255).astype('u1'));m=Image.fromarray(((a>.5)*255).astype('u1'));base=im
    for r in(2,5,12,30,80):
        w=np.asarray(m.filter(ImageFilter.GaussianBlur(r))).astype(float)[...,None]/255;q=np.asarray(Image.composite(im,Image.new('RGB',im.size),m).filter(ImageFilter.GaussianBlur(r))).astype(float)/255;f=np.clip(q/np.maximum(w,.02),0,1);k=(np.asarray(m)==0)[...,None]
        if r==2:out=np.where(k,f,rgb);done=(w>.02)
        else:out=np.where(k&~done,f,out);done=done|(w>.02)
    return out
def save(n,rgb,a):Image.fromarray((np.dstack([np.clip(bleed(rgb,a),0,1),np.clip(a,0,1)])*255).astype('u1')).save(O+n+'.png')
# ---- banana: tip at the top of the picture (v=0), stalk at the bottom
W,H=384,1024;y,x=np.mgrid[0:H,0:W];u=(x+.5)/W*2-1;v=(y+.5)/H;half=np.sqrt(np.clip(np.sin(np.clip(v,0,1)**.80*np.pi*.97),0,1))*.93+.02;au=np.abs(u)
slant=v*H+au*W*.32;vein=(.5+.5*np.sin(slant*.30+smooth(W,H,9,5)*5))*(.4+.6*smooth(W,H,5,6));big=smooth(W,H,3,1)*.6+smooth(W,H,24,11)*.4;fine=smooth(W,H,60,2);col=np.array([.17,.42,.08])*(1-big[...,None])+np.array([.36,.64,.14])*big[...,None]
col*=(.86+.20*vein*(.5+.5*fine))[...,None];col*=(.78+.24*st(au,.02,.5))[...,None];rib=1-st(au,.018,.034);col=col*(1-rib[...,None])+np.array([.62,.76,.34])*rib[...,None]
edge=st(au/half,.86,.99)*(fine>.45);col=col*(1-edge[...,None]*.7)+np.array([.55,.45,.14])*edge[...,None]*.7;a=(au<half).astype(float)
for i in range(15): # the wind tears a banana leaf along its veins
    s=1 if R.random()<.5 else -1;v0=R.uniform(.16,.88);dep=R.uniform(.25,.75);wd=R.uniform(.004,.013);cut=(np.sign(u)==s)&(np.abs(v+au*.12-v0)<wd*st(au,1-dep,1))&(au>1-dep);a[cut]=0
save('banana',col,a)
def leaflet(d,p,ang,L,w,c,sc):
    t=np.linspace(0,1,14);dx,dy=np.cos(ang),np.sin(ang);nx,ny=-dy,dx;b=np.sin(t**.8*np.pi)*w;dr=t*t*L*.12;P=[(p[0]+dx*L*q+nx*k,p[1]+dy*L*q+ny*k+z) for q,k,z in zip(t,b,dr)]+[(p[0]+dx*L*q-nx*k,p[1]+dy*L*q-ny*k+z) for q,k,z in list(zip(t,b,dr))[::-1]]
    d.polygon([(X*sc,Y*sc) for X,Y in P],fill=tuple(int(255*np.clip(z,0,1)) for z in c)+(255,));m=[(p[0]+dx*L*q,p[1]+dy*L*q+z) for q,z in zip(t,dr)];d.line([(X*sc,Y*sc) for X,Y in m],fill=tuple(int(255*np.clip(z*1.35+.04,0,1)) for z in c)+(255,),width=max(1,int(w*sc*.28)))
def shade(k):g=R.uniform(.75,1.15);return np.array([.16+.17*k,.42+.20*k,.07+.06*k])*g
def paint(n,w,h,f):
    sc=2;im=Image.new('RGBA',(w*sc,h*sc),(0,0,0,0));f(ImageDraw.Draw(im),sc);im=im.resize((w,h),1);q=np.asarray(im).astype(float)/255;save(n,q[...,:3]/np.maximum(q[...,3:],.02),q[...,3])
def palm(d,sc):
    for i in range(62):
        t=i/61;yy=20+t*930
        for s in(-1,1):L=232*np.sin(min(t*1.15+.10,1)*np.pi*.72)**.8*R.uniform(.88,1.05);leaflet(d,(256,yy+20),-np.pi/2+s*(1.05-.35*(1-t)),L,7.5,shade(1-t*.6),sc)
    d.line([(256*sc,30*sc),(256*sc,1024*sc)],fill=(118,140,52,255),width=11*sc)
paint('palm',512,1024,palm)
def bamboo(d,sc):
    for b in range(5):
        x0,y0=256,500;an=-np.pi/2+(b-2)*.55+R.uniform(-.1,.1);L=R.uniform(260,400);e=(x0+np.cos(an)*L,y0+np.sin(an)*L*.95);d.line([(x0*sc,y0*sc),(e[0]*sc,e[1]*sc)],fill=(120,140,60,255),width=5*sc)
        for i in range(15):t=.18+.8*i/14;p=(x0+(e[0]-x0)*t,y0+(e[1]-y0)*t);leaflet(d,p,an+R.choice([-1,1])*R.uniform(.35,1.1)+.25,R.uniform(70,125),R.uniform(5,8),shade(R.random()),sc)
paint('bamboo',512,512,bamboo)
def vine(d,sc):
    P=[(64+16*np.sin(i*.31)+6*np.sin(i*.83),i*8) for i in range(129)];d.line([(a*sc,b*sc) for a,b in P],fill=(92,84,46,255),width=7*sc,joint='curve')
    for i in range(3,126,3):s=1 if i%2 else -1;leaflet(d,P[i],np.pi/2-s*R.uniform(.5,1.25),R.uniform(28,52),R.uniform(8,13),shade(R.random()),sc)
paint('vine',128,1024,vine)
# ---- camp flags: raiders (dark, torn, a pale flame) and freed (green, golden banyan leaf)
def flag(n,base,sign,torn,shape):
    W,H=256,512;y,x=np.mgrid[0:H,0:W];big=smooth(W,H,5,21);weave=.93+.07*np.sin(x*1.6)*np.sin(y*1.6);fold=.82+.18*np.sin(x*.045+big*3);c=np.array(base)*(fold*weave*(.8+.35*big))[...,None];im=Image.new('L',(W*2,H*2),0);shape(ImageDraw.Draw(im));m=np.asarray(im.resize((W,H),1)).astype(float)[...,None]/255*(.75+.25*smooth(W,H,30,22)[...,None]);c=c*(1-m)+np.array(sign)*m
    edge=(x<14)|(x>W-15)|(y<14);c=np.where(edge[...,None],c*.4+np.array(sign)*.6*fold[...,None],c);cut=H-20-torn*(.5+.5*np.sin(x*.11)+smooth(W,H,16,23)[200]*.9);save(n,c,(y<cut).astype(float))
def flame(d):
    d.polygon([(256,210),(330,360),(370,500),(330,620),(256,680),(182,620),(142,500),(182,440),(214,470),(210,350)],fill=255);d.polygon([(256,420),(300,520),(290,600),(256,630),(222,600),(212,530)],fill=0);d.ellipse((236,540,276,580),fill=255)
def leafsign(d):
    P=[(256+np.sin(t*np.pi)**.8*130*s*(1-.25*t),250+t*380) for s,R_ in((1,range(41)),(-1,range(40,-1,-1))) for t in[i/40 for i in R_]];d.polygon(P,fill=255);d.line([(256,250),(256,740)],fill=255,width=16);d.line([(256,290),(256,620)],fill=0,width=9)
    for i in range(4):q=340+i*65;d.line([(256,q+40),(330,q-5)],fill=0,width=7);d.line([(256,q+40),(182,q-5)],fill=0,width=7)
flag('flag_raid',(.22,.05,.07),(.93,.72,.48),70,flame);flag('flag_free',(.10,.36,.12),(1,.80,.28),14,leafsign)
