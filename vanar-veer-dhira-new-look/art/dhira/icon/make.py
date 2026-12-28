# python3 make.py: puts portrait.png on a painted glow -> game/assets/app_icon (Android round icon parts, plain icon, start picture)
from PIL import Image, ImageFilter, ImageDraw
import numpy as np, math
out='../../../game/assets/app_icon/'; p=Image.open('portrait.png').convert('RGBA')
def ground(n):
    y,x=np.mgrid[0:n,0:n]/n-.5; r=np.hypot(x,y+.04); a=np.arctan2(y+.04,x); ray=.5+.5*np.cos(a*16)
    c0=np.array([250,214,120.]);c1=np.array([70,140,82.]);c2=np.array([14,52,44.])
    t=np.clip(r/.34,0,1)[...,None]; u=np.clip((r-.30)/.42,0,1)[...,None]; c=c0*(1-t)+c1*t; c=c*(1-u)+c2*u
    c+=(ray*np.clip(1-abs(r-.30)/.3,0,1)*26)[...,None]
    return Image.fromarray(np.clip(c,0,255).astype('uint8')).convert('RGBA')
def bust(n,k): # head in the middle, chest runs out at the bottom
    w=round(1024*k*n/432); q=p.resize((w,w),Image.LANCZOS); f=Image.new('RGBA',(n,n)); f.alpha_composite(q.crop((0,0,w,w)) if w<=n else q,(0,0)) if False else f.paste(q,(round(n*.5-482*w/1024),round(n*.53-425*w/1024)),q); return f
S=1728
bg=ground(S); fg=bust(S,.56)
sh=Image.new('RGBA',(S,S),(8,30,24,0)); sh.putalpha(fg.getchannel('A').filter(ImageFilter.GaussianBlur(26)).point(lambda v:int(v*.55))); f2=sh.copy(); f2.alpha_composite(fg)
bg.convert('RGB').resize((432,432),Image.LANCZOS).save(out+'adaptive_background_432x432.png'); f2.resize((432,432),Image.LANCZOS).save(out+'adaptive_foreground_432x432.png')
full=bg.copy(); full.alpha_composite(f2); c=full.crop((230,230,S-230,S-230))
c.convert('RGB').resize((512,512),Image.LANCZOS).save(out+'icon_512.png')
m=Image.new('L',(768,768)); ImageDraw.Draw(m).rounded_rectangle((0,0,767,767),150,fill=255); r=c.resize((768,768),Image.LANCZOS); r.putalpha(m); r.resize((192,192),Image.LANCZOS).save(out+'main_192x192.png'); r.resize((420,420),Image.LANCZOS).save(out+'start.png')
