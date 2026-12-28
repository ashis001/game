# Natural colours, bumps and fallen leaves for the jungle. Reads the leaves of paint_leaves.py, writes *_real.png, *_bump.png, litter.png
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
D='assets/jungle/';R=np.random.default_rng(4)
def cloud(h,w,n,s):r=np.random.default_rng(s);return np.asarray(Image.fromarray((r.random((n,max(2,n*w//h)))*255).astype('u1')).resize((w,h),3))/255.
def bump(l,k,n,a):
    l=np.asarray(Image.fromarray((np.clip(l,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(1)))/255.;y,x=np.gradient(l);v=np.dstack([-x*k,y*k,np.ones_like(l)]);v/=np.linalg.norm(v,axis=2,keepdims=True);Image.fromarray(((v*.5+.5)*255).astype('u1')).save(D+n+'_bump.png')
for n,dark,light,brown in[('banana',(.045,.105,.025),(.40,.52,.17),.55),('palm',(.04,.095,.03),(.36,.46,.16),.35),('bamboo',(.06,.12,.03),(.50,.56,.20),.4),('vine',(.04,.09,.03),(.34,.44,.15),.3)]:
    a=np.asarray(Image.open(D+n+'.png').convert('RGBA'))/255.;h,w=a.shape[:2];l=a[...,:3]@[.3,.6,.1];m=a[...,3]>.5;lo,hi=np.percentile(l[m],[3,97]);t=np.clip((l-lo)/(hi-lo),0,1);c1=cloud(h,w,9,1);c2=cloud(h,w,60,2);t=np.clip(t*.8+.12+(c1-.5)*.35+(c2-.5)*.18,0,1)[...,None]
    c=np.array(dark)*(1-t)+np.array(light)*t;b=np.clip((c1*.6+c2*.5-.74)*7,0,1)*brown;y=np.linspace(0,1,h)[:,None];b=np.maximum(b,np.clip(.10-y,0,1)*5*brown*(.5+c2));c=c*(1-b[...,None])+np.array((.30,.20,.08))*(.6+t*.8)*b[...,None]
    # colour bleeds under the edge, so far away no pale rim appears
    im=Image.fromarray((np.clip(c,0,1)*255).astype('u1'));mk=Image.fromarray((m*255).astype('u1'));acc=np.asarray(im).astype(float);k=m.astype(float)[...,None];f=np.asarray(Image.fromarray((acc*k).astype('u1')).filter(ImageFilter.GaussianBlur(12))).astype(float);g=np.asarray(mk.filter(ImageFilter.GaussianBlur(12))).astype(float)[...,None]/255;acc=np.where(k>0,acc,np.where(g>.02,f/np.maximum(g,.02),acc[m].mean(0)));Image.fromarray(np.dstack([np.clip(acc,0,255),a[...,3]*255]).astype('u1')).save(D+n+'_real.png');bump(l,5,n,m)
# fallen leaves: brown, ochre, a few green ones, each with a middle vein and its own small shadow
W=1024;im=Image.new('RGBA',(W*2,W*2),(52,38,22,0));P=[(92,62,30),(120,84,40),(70,46,24),(140,104,50),(98,74,40),(84,40,22),(96,98,40),(56,40,26)]
for i in range(330):
    r=abs(R.normal(0,.42));a=R.random()*6.28;x=W+np.cos(a)*r*W;y=W+np.sin(a)*r*W;L=R.uniform(45,110);B=L*R.uniform(.28,.5);t=R.random()*6.28;q=np.array(P[R.integers(len(P))])*R.uniform(.7,1.15)
    if not(130<x<2*W-130 and 130<y<2*W-130):continue
    u=np.array([np.cos(t),np.sin(t)]);v=np.array([-u[1],u[0]]);o=np.array([x,y]);s=np.linspace(0,1,14);bend=R.uniform(-.25,.25)
    e=[o+u*L*(k*2-1)+v*(B*np.sin(k*np.pi)**.8*g+bend*L*np.sin(k*np.pi)) for g,z in((1,s),(-1,s[::-1])) for k in z];sh=Image.new('RGBA',im.size,(0,0,0,0)) if i%1000==999 else None
    d=ImageDraw.Draw(im);d.polygon([tuple(p+np.array([7,9])) for p in e],fill=(16,11,6,255));d.polygon([tuple(p) for p in e],fill=tuple(int(z) for z in q)+(255,));h=[tuple(o+u*L*(k*2-1)+v*bend*L*np.sin(k*np.pi)) for k in s];d.polygon([tuple(p) for p in e[:14]]+h[::-1],fill=tuple(int(min(z*1.22,255)) for z in q)+(255,));d.line(h,fill=tuple(int(z*.62) for z in q)+(255,),width=4)
im=im.resize((W,W),1);im.save(D+'litter.png');bump(np.asarray(im.convert('L'))/255.,4,'litter',None)
