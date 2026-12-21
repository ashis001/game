#!/usr/bin/env python3
"""Paints the effect textures: muzzle star, blood spray sheet, blood pools, shockwave. Run again to rebuild fx/."""
import numpy as np, os
from PIL import Image, ImageFilter
rng=np.random.default_rng(5); O=os.path.join(os.path.dirname(__file__),'..','fx')
def grid(n): y,x=np.mgrid[0:n,0:n]; return (x+.5)/n*2-1,(y+.5)/n*2-1
def fbm(n,o=5,s=4):
    a=np.zeros((n,n))
    for i in range(o):
        k=s*2**i; a+=np.asarray(Image.fromarray(rng.random((k,k)).astype('f4')).resize((n,n),Image.BICUBIC))/2**i
    return (a-a.min())/(a.max()-a.min())
def out(name,rgb,a): Image.fromarray((np.dstack([*(np.clip(c,0,1) for c in rgb),np.clip(a,0,1)])*255).astype('u1'),'RGBA').save(f'{O}/{name}.png')
# 2x2 muzzle stars, seen from the side of the barrel line
n=256; sheet=np.zeros((512,512,4))
for i in range(4):
    x,y=grid(n); r=np.hypot(x,y); t=np.arctan2(y,x); a=np.clip(1-r*2.6,0,1)**1.2*1.6
    for j in range(rng.integers(6,10)):
        d=rng.uniform(0,6.283); l=rng.uniform(.45,.95); w=rng.uniform(.05,.11); u=x*np.cos(d)+y*np.sin(d); v=-x*np.sin(d)+y*np.cos(d); a+=np.clip(1-u/l,0,1)*(u>0)*np.exp(-(v/(w*np.clip(1-u/l,.03,1)))**2)
    a*=.7+.6*fbm(n); a=np.clip(a,0,1); cell=np.dstack([np.ones((n,n)),.55+.45*a,.2+.75*a**2,a]); sheet[(i//2)*n:(i//2+1)*n,(i%2)*n:(i%2+1)*n]=cell
out('flash',[sheet[...,k] for k in range(3)],sheet[...,3])
# 2x2 blood spray: a core breaking into drops and threads
sheet=np.zeros((512,512,4))
for i in range(4):
    x,y=grid(n); a=np.zeros((n,n)); q=fbm(n,5,6); r=np.hypot(x,y); a=np.maximum(a,np.clip((.34+q*.36-r)*9,0,1))
    for j in range(46):
        d=rng.uniform(0,6.283); l=rng.uniform(.25,.92); s=rng.uniform(.012,.06)*(1.1-l*.6); cx,cy=np.cos(d)*l,np.sin(d)*l; u=(x-cx)*np.cos(d)+(y-cy)*np.sin(d); v=-(x-cx)*np.sin(d)+(y-cy)*np.cos(d); a=np.maximum(a,np.clip((1-np.hypot(u/(s*rng.uniform(1,3.5)),v/s))*3,0,1))
    lit=.55+.75*fbm(n,5,8)*np.clip(1.2-r,.4,1); sheet[(i//2)*n:(i//2+1)*n,(i%2)*n:(i%2+1)*n]=np.dstack([lit,lit,lit,a])
out('blood',[sheet[...,k] for k in range(3)],sheet[...,3])
# four pool decals
for i in range(4):
    n=256; x,y=grid(n); t=np.arctan2(y,x); r=np.hypot(x,y); ph=rng.uniform(0,6,6); R=.46+sum(np.sin(t*k+ph[j])*.09/(1+j*.6) for j,k in enumerate((2,3,5,8,13,21))); a=np.clip((R+.12*(fbm(n,4,5)-.5)-r)*16,0,1)
    for j in range(34):
        d=rng.uniform(0,6.283); l=rng.uniform(.45,.95); s=rng.uniform(.008,.05)*(1.3-l); cx,cy=np.cos(d)*l,np.sin(d)*l; a=np.maximum(a,np.clip((s*1.6-np.hypot(x-cx,y-cy))*60,0,1))
    sh=.65+.5*fbm(n,5,6); out(f'pool{i}',[sh,sh,sh],a*.94)
n=256; x,y=grid(n); r=np.hypot(x,y); out('shock',[np.ones((n,n))]*3,np.clip(np.exp(-((r-.84)/.05)**2)+.35*np.clip(r/.84,0,1)**5*(r<.84),0,1)*(.7+.5*fbm(n)))
