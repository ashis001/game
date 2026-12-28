# face.py: what makes the painted face hers: soft highlights and blush, crisp lips, real brow hairs and lashes that move with the lids
import numpy as np,json,os
from parts import *
import human as HM
from human import *
from shapes import Bunch,tube,line
from skeleton import setw
OLD=HM.skin_look
PHOTO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../cc0_packs/skins/cutoff3d_indian_female_skin/indian_skin2e.png') # CC0, real skin of an Indian woman
_PH=None
def real(uv):
    """natural unevenness of real skin at the places uv: photo divided by its own soft version, so the colour stays that of the sheet"""
    global _PH
    if _PH is None:
        im=D.images.load(PHOTO);w,h=im.size;a=np.empty(w*h*4,np.float32);im.pixels.foreach_get(a);a=a.reshape(h,w,4)[:,:,:3].astype(float);D.images.remove(im);fy=np.fft.fftfreq(h)[:,None];fx=np.fft.rfftfreq(w)[None];soft_=lambda s:np.stack([np.fft.irfft2(np.fft.rfft2(a[:,:,k])*np.exp(-2*(np.pi*s)**2*(fx**2+fy**2)),(h,w)) for k in range(3)],2)
        _PH=np.clip(a/np.maximum(soft_(26.),.05),.90,1.09)
    h,w=_PH.shape[:2];x=np.clip(uv[:,0]*w-.5,0,w-1.001);y=np.clip(uv[:,1]*h-.5,0,h-1.001);i=x.astype(int);j=y.astype(int);u=(x-i)[:,None];v=(y-j)[:,None];return _PH[j,i]*(1-u)*(1-v)+_PH[j,i+1]*u*(1-v)+_PH[j+1,i]*(1-u)*v+_PH[j+1,i+1]*u*v
def soft(u,c,r):return np.exp(-(((np.c_[np.abs(u[:,0]),u[:,1:2]]-np.array(c,float))/np.array(r,float))**2).sum(1))
def skin_look(h,p,n,q,qn,uv,reg,ring,upper):
    """the kit's skin, then her own colours. u: X, H, D of the sheet"""
    c,H=OLD(h,p,n,q,qn,uv,reg,ring,upper);u=units_of(h,p);L=h.look;fr=(q[:,2]>.60)*ss(150,95,u[:,2])*(1-np.clip(reg*3,0,1));lite,warm=hexc(L['light']),hexc(L['warm']);X=np.abs(u[:,0]);Y=u[:,1]
    lip=(Y>56)&(Y<101)&(X<56)&(u[:,2]<30);k=fr*(1-lip)
    c=mix(c,warm,np.clip(.42*soft(u,(98,150),(34,30))+.16*soft(u,(0,136),(26,12))+.12*soft(u,(0,22),(24,14))+.14*soft(u,(66,238),(34,7)),0,.6)*k*L.get('rosy',1.))
    c=mix(c,lite,np.clip(.26*soft(u,(82,174),(32,20))+.42*soft(u,(0,190),(5.5,44))+.45*soft(u,(0,148),(7,7))+.30*soft(u,(0,300),(60,34))+.26*soft(u,(88,246),(20,5))+.28*soft(u,(0,32),(17,12))+.20*soft(u,(0,104),(5,6)),0,.7)*k)
    c=c*real(uv[:,:2])**(1.15*ss(-280,-250,Y))[:,None]
    # lips: the upper one darker, the lower one full and lighter, a fine edge, a dark line between them
    x=np.clip(X/52,0,1);seam=81.5+2.0*np.cos(np.pi*x*1.6)*(1-x)+4.0*x**2.4;top=np.interp(X,(0,4,10,20,34,46,52),(96.2,97.8,99.6,97.6,93.4,88.4,85.6));bot=np.interp(X,(0,12,22,34,44,52),(58.5,59.5,62.8,69.6,77.6,84.8));lc=hexc(L['lips']);on=(u[:,2]<30)&(X<54)&(q[:,1]<-.10)&(Y>52)&(Y<104)&(reg<.5)
    m=ss(-1.1,1.1,np.minimum(top-Y,Y-bot))*ss(53,49,X)*on;up=ss(seam-1,seam+1,Y);lcol=mix(np.clip(lc*1.12,0,1),lc*np.array([.62,.55,.55]),up);lcol=mix(lcol,np.clip(lc*1.7+.05,0,1),.55*soft(u,(8,71),(20,4.5))*(1-up));lcol=mix(lcol,lc*.45,.35*ss(5,0,np.minimum(top-Y,Y-bot)));g=.5+.5*np.sin(u[:,0]*2.1+1.5*np.sin(u[:,0]*.7));lcol=lcol*(1-.07*g*(1-up))[:,None]
    skin=np.broadcast_to(hexc(L['skin']),c.shape);out=on*ss(53,44,X)*(1-m);c=mix(c,skin,.7*out*ss(6,2,np.maximum(Y-top,bot-Y)));c=mix(c,lcol,m*.93);c=mix(c,hexc('#4a1d18'),.80*np.exp(-((Y-seam)/1.0)**2)*ss(55,50,X)*on);c=mix(c,hexc(L['deep']),.30*np.exp(-((Y-52)/4.5)**2)*ss(26,8,X)*(u[:,2]<20)*fr)
    c=mix(c,hexc('#7a4530'),.35*soft(u,(54,85),(4,4))*fr)
    cx=np.array([(27,158),(33,155),(37.5,149),(38.5,141),(36,133.5),(31,130)],float);w=line(np.c_[cx,0*cx[:,0]])(np.linspace(0,1,60))[:,:2];o=np.nonzero(fr*(X<48)*(X>20)*(Y>122)*(Y<166)*(u[:,2]<40)>0)[0]
    if len(o):d=np.sqrt(((np.c_[X[o],Y[o]][:,None]-w[None])**2).sum(2));i=d.argmin(1);g=.6*np.exp(-(d.min(1)/2.4)**2)*np.interp(i/59,(0,.25,.7,1),(0,.8,1,.4));c[o]=mix(c[o],hexc(L['deep'])*.8,.55*g);H=H.copy();H[o]-=.9*g*h.chin[1] # the fold round the wing of the nose
    return np.clip(c,0,1),H
def gloss(h):
    """soft shine on nose, brow bone, cheekbone and lower lip: kept in the 4th colour number, read by the roughness"""
    o=h.H['Head'];p=co(o);u=units_of(h,p);g=np.clip(.75*soft(u,(0,147),(9,9))+.5*soft(u,(0,190),(6,40))+.45*soft(u,(84,174),(32,18))+.40*soft(u,(88,246),(18,5))+.95*soft(u,(0,70),(32,8))+.35*soft(u,(0,34),(14,10))+.25*soft(u,(0,300),(46,30)),0,1)*(u[:,2]<90);a=o.data.color_attributes['Color'];c=np.empty(len(p)*4,np.float32);a.data.foreach_get('color',c);c=c.reshape(-1,4);c[:,3]=g;a.data.foreach_set('color',c.ravel())
    m=o.data.materials[0];t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');v=next(n for n in t.nodes if n.bl_idname=='ShaderNodeVertexColor');r=t.nodes.new('ShaderNodeMapRange');r.inputs[3].default_value=h.look.get('rough',.55);r.inputs[4].default_value=.33;t.links.new(v.outputs['Alpha'],r.inputs[0]);t.links.new(r.outputs[0],b.inputs['Roughness'])
    q=co(h.H['Body']);c=h.H['Body'].data.color_attributes['Color'];k=np.empty(len(q)*4,np.float32);c.data.foreach_get('color',k);k=k.reshape(-1,4);k[:,3]=0;c.data.foreach_set('color',k.ravel())
def brows(h,F,cast):
    """about 260 fine hairs on each side, lying along the brow over a soft shadow of paint"""
    from gold import tie
    ln=np.array(h.look['brow']['line'])-[0,.617];ln=np.abs(ln)/.0005;f=line(np.c_[ln,0*ln[:,0]]);wd=np.array([4.6,7.4,7.2,5.4,1.5]);r=np.random.default_rng(3);b=Bunch();col=hexc(h.look['brow']['colour'])
    for sg in(1,-1):
        for i in range(520):
            t=r.random()**.9;t=t if t>.1 or r.random()<.45 else r.uniform(.1,.9);c=f(np.array([t]))[0,:2];d=f(np.array([min(t+.02,1)]))[0,:2]-f(np.array([max(t-.02,0)]))[0,:2];d/=np.linalg.norm(d);nn=np.array([-d[1],d[0]]);w=np.interp(t,np.linspace(0,1,5),wd);s=r.uniform(-1,1);s=s*(1-.3*abs(s));lean=np.interp(t,(0,.12,.35,.7,1),(1.25,.80,.42,.12,.0))-s*np.interp(t,(0,.3,1),(.25,.45,.35));lean+=r.normal(0,.07);L=np.interp(t,(0,.15,.6,1),(10,14,14,9))*r.uniform(.8,1.1)
            p0=c+nn*s*w-d*L*.35;a=np.linspace(0,1,5);ang=lean*(1-.55*a);st=np.cumsum(np.c_[np.cos(ang),np.sin(ang)]*L/5,axis=0);p2=p0+st[:,:1]*d+st[:,1:]*nn
            pts=np.array([cast((x*.6,y,90),(x*.4,0,-(90-np.interp(x,(0,60,100,125),(-55,-40,-10,20)))),('H_Head',)) for x,y in p2]);pts=pts*[sg,1,1];o=unit(pts-[0,250,60]);pts=pts+o*(np.array([.1,.5,.7,.7,.4])[:,None]);tube(b,F.world(pts),np.array([.26,.34,.30,.20,.05])*F.U,3,col*r.uniform(.7,1.5),cap=False)
    o=b.out('H_Brows','Paint',1.17);bs=next(n for n in o.data.materials[0].node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');tie(h,[o]);return o
def lash_lines(h):
    """a fine dark line on the edge of the upper lid that runs out into a small wing, long curved upper lashes and short lower ones"""
    b=base();U=h.chin[1];B=Bunch();keys={s:[] for s in SHAPES};r=np.random.default_rng(9);col=hexc('#120907');n0=0
    for x,sg in(('L',1),('R',-1)):
        up,lo,c=h.lids[x]
        for path,isup in((ringpath(b,x,up,1),True),(ringpath(b,x,lo,1),False)):
            P=h.P[path];d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];d/=d[-1];at=lambda A,t:np.c_[tuple(np.interp(t,d,A[:,k]) for k in range(3))];from_=lambda A,t:at(blurline(A),t)
            def blurline(A):
                A=A.copy()
                for _ in range(2):A[1:-1]=(A[:-2]+2*A[1:-1]+A[2:])/4
                return A
            def add(pts,rad,tt,turn=None):
                tube(B,pts,rad,4,col,cap=False);k=np.repeat(np.arange(len(pts)),4)
                for s in SHAPES:
                    q=from_(h.D[s][path],tt)
                    if turn is not None and isup and s=='Blink'+('Left' if x=='L' else 'Right'):q=q+turn
                    keys[s].append(q[k])
            if isup:
                t=np.linspace(.03,1,60);p=from_(P,t);o=unit(p-c);p=p+o*.5*U;add(p,np.interp(t,(0,.15,.5,.85,1),(.6,1.4,2.4,2.9,2.0))*U,t)
                w=np.linspace(0,1,10)[:,None];e=p[-1];add(e+w*np.array([sg*9.5,1.5,4.2])*U+w*w*np.array([0,0,1.2])*U,(2.1*(1-w[:,0])**.8+.1)*U,np.ones(10))
            else:
                t=np.linspace(.25,1,40);p=from_(P,t);o=unit(p-c);add(p+o*.2*U,np.interp(t,(0.25,.6,1),(.1,.6,1.2))*U,t)
            for j in range(46 if isup else 24):
                t=(j+.5)/(46 if isup else 24)*.92+.07+r.uniform(-.008,.008);p=from_(P,np.array([t]))[0];o=unit(p-c);L=(np.interp(t,(0,.3,.75,1),(4.5,8.,12.,10.5)) if isup else np.interp(t,(0,.4,1),(1.5,3.2,5.)))*r.uniform(.85,1.12)*U;s_=np.linspace(0,1,7)[:,None];side=sg*(t-.36)*1.25
                dr=unit(np.array([side,0,0])+o*[.5,1.,0]+[0,-.35,(.30 if isup else -.55)]);cur=np.array([side*.25,0,.55 if isup else -.15]);pts=p+o*.6*U+dr*L*s_+cur*L*s_**2*.75;wdn=unit(np.array([side,0,0])+o*[.5,1,0]+[0,-.3,-.55]);clo=dr*0+wdn*L*s_+np.array([0,-.15,.20])*L*s_**2-(dr*L*s_+cur*L*s_**2*.75);add(pts,np.array([.50,.52,.46,.38,.28,.17,.04])*U*(1. if isup else .6),np.full(7,t),clo)
    o=B.out('H_Lashes','Paint',1.17);p=co(o);o.shape_key_add(name='Basis',from_mix=False)
    for s in SHAPES:k=o.shape_key_add(name=s,from_mix=False);k.data.foreach_set('co',(p+np.concatenate(keys[s])).ravel());k.value=0
    return o
