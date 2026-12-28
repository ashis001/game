# jasmine.py: white flowers in the hair behind each ear
import numpy as np
from parts import *
from human import *
from shapes import basis,bowl,ball,facing,leaf
PLACES=((206,176,262,43,0),(202,222,280,38,1),(210,130,270,38,2),(200,180,300,36,3),(204,140,304,30,4),(208,214,246,25,5))
def bloom(b,c,z,size,r,fine):
    M=basis(z);t=r.uniform(0,6);M=M@np.array([[np.cos(t),-np.sin(t),0],[np.sin(t),np.cos(t),0],[0,0,1]]);R,a,f=bowl(*((9,6) if fine else (3,2)))
    for n,l,w,rise,h,off in((7,1.,.23,.16,.0,0),(6,.78,.21,.55,.06,.5),(4,.45,.15,1.0,.10,.2)):
        for k in range(n):
            q=2*np.pi*(k+off)/n+r.uniform(-.1,.1);L=l*r.uniform(.9,1.08);wd=w*np.sin(np.pi*np.clip(R*.93+.05,0,1))**.75*(1-.25*R);x=L*R*np.cos(rise);zz=h+L*R*np.sin(rise)-.22*L*R**2.4+.35*wd*a*a+.02*np.cos(a*3);y=wd*a;v=np.c_[x*np.cos(q)-y*np.sin(q),x*np.sin(q)+y*np.cos(q),zz]@M.T;c_=mix(mix(hexc('#d9d3a4'),hexc('#f4efe2'),ss(0,.45,R)),hexc('#cfc8b4'),.35*np.exp(-(a/.12)**2)*(R<.85));b.add(c+size*v,facing(v,f,('dir',*M[:,2])),c_)
    for k in range(6 if fine else 1):V,F=ball(8,6);q=k*2.4;b.add(c+size*(V*[.035,.035,.07]+[.06*np.cos(q),.06*np.sin(q),.20])@M.T,F,hexc('#d9b23a'))
def wear(h,part):
    import hair;F=hair.Flow(h);U=h.chin[1]
    def make(b,fine):
        r=np.random.default_rng(5)
        for sg in(1,-1):
            for X,H,Dp,s,i in PLACES:
                n=unit([sg*1.,.10*(H-170)/40,.45*(Dp-270)/40-.25]);c=F.world(np.array([[sg*(X+14),H,Dp]]))[0];nw=np.array([n[0],n[2],n[1]]);bloom(b,c,nw,s*.96*U,r,fine)
                if i<4:d=unit(np.array([0,np.cos(i*2.),np.sin(i*2.)]));leaf(b,c-nw*4*U+d*10*U,d,nw,34*U,9*U,r)
    o=part('Jasmine','Leaf',make);return o
