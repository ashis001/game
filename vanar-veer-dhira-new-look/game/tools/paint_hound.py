"""Hellhound skin -> Hellhound_fur.png (charcoal fur that shows its shape) and Hellhound_glow.png (only embers, cracks and eyes; used as light)"""
from PIL import Image,ImageFilter;import numpy as np
P='assets/characters/skins/';a=np.asarray(Image.open(P+'Hellhound.png').convert('RGB')).astype(float)/255;r,g,b=a[...,0],a[...,1],a[...,2]
hot=np.clip((r-np.maximum(b,0.04)*1.5-0.10)/0.22,0,1);red=((r>.55)&(g<.35)) # red = tongue and gums: colour, not light
glow=a*(hot*np.where(red,.25,1.0))[...,None];Image.fromarray((np.clip(glow*1.3,0,1)*255).astype('uint8')).save(P+'Hellhound_glow.png')
n=np.random.default_rng(4).normal(size=r.shape);n=np.asarray(Image.fromarray((n*40+128).clip(0,255).astype('uint8')).filter(ImageFilter.GaussianBlur(1.2))).astype(float)/255-.5
fur=np.stack([.125,.105,.10]*1)[None,None]+a*1.25*(1-hot[...,None])+n[...,None]*.22*np.array([1,.9,.85]);out=fur*(1-hot[...,None])+a*hot[...,None]
Image.fromarray((np.clip(out,0.02,1)*255).astype('uint8')).save(P+'Hellhound_fur.png')
