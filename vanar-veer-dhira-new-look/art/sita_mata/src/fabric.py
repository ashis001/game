# fabric.py: woven patterns as small pictures and the silk they sit on. A phone can use the same pictures.
import numpy as np
from parts import *
from human import mix
pi=np.pi
def bell(d,w):return np.exp(-(d/w)**2)
def scrollband(s,w,W):
    """running vine with round flowers, s along (repeats every 1.2 W), w across a band of width W"""
    L=W*1.2;x=((s/L)%1-.5)*L;y=w-W/2;r=np.hypot(x,y);a=np.arctan2(y,x);f=.035*W;o=bell(r-W*.25*(1+.17*np.cos(6*a)),f)+bell(r,W*.07)+.9*bell(r-W*.145*(1+.30*np.cos(6*a+pi)),f*.8)+.5*(r<W*.25*(1+.17*np.cos(6*a)))
    for sg in(1,-1):
        vx=x+0;vy=y-sg*0;p=np.sin((s/L)*2*pi*1.+(sg<0)*pi)*W*.33;o=o+.8*bell(y-p,f)*(r>W*.27)
        e=np.hypot(np.abs(x)-L/2,y-sg*W*.24);b=np.arctan2(y-sg*W*.24,np.abs(x)-L/2);o=o+.9*bell(e-W*.10*(1+.35*np.cos(4*b)),f*.8)
    return np.clip(o,0,1)
def lines(w,W):return np.clip(sum(bell(w-q,.9) for q in(1.4,6.5,W-6.5,W-1.4)),0,1)
def dots(s,w,at,step,r):return ss(r*1.15,r*.8,np.hypot((((s/step)%1)-.5)*step,w-at))
def teeth(s,w,step,high):x=np.abs((s/step)%1-.5)*2;return ss(-.07,.07,(1-x)-w/high)*(w>0)
def plume(x,y,size):
    """an upright pointed petal with a vein and three small dots below, woven in gold"""
    x=x/size;y=y/size;v=np.clip(y+.5,0,1);w=.21*np.sin(pi*np.clip(v,0,1)**.72)**.9*(1-.25*v);d=np.abs(x);on=(y>-.5)*(y<.5);o=ss(.02,-.02,np.abs(d-w)-.022)*on+ss(.02,-.02,d-w*.55)*on*(.55+.45*(np.sin(v*38+d*30)>-.2))
    for X,Y,r in((0,-.62,.055),(.14,-.56,.045),(-.14,-.56,.045)):o=np.maximum(o,ss(r*1.2,r*.8,np.hypot(x-X,y-Y)))
    return np.clip(o,0,1)
def grid2(S,W,n):
    """middle points of an n-high picture that covers S along and W across"""
    m=int(round(n*S/W));m=2**int(round(np.log2(m)));s,w=np.meshgrid((np.arange(m)+.5)/m*S,(np.arange(n)+.5)/n*W);return s,w
def picture_(name,rgb,data=False):
    h,w=rgb.shape[:2];im=D.images.new(name,w,h,alpha=True);im.alpha_mode='CHANNEL_PACKED'
    if data:im.colorspace_settings.name='Non-Color';s=rgb[:,:,:3]
    else:q=np.clip(rgb[:,:,:3],0,1);s=np.where(q<.0031308,q*12.92,1.055*q**(1/2.4)-.055)
    a=rgb[:,:,3] if rgb.shape[2]>3 else np.ones((h,w));im.pixels.foreach_set(np.dstack([s,a]).astype(np.float32).ravel());im.update();im.pack();return im
def silk(name,layers,rough=(.58,.34),metal=.55,sheen=.3,bump=.0007,alpha=False):
    """layers: (uv map, colour H x W x 4, gold H x W); the first repeats, the others lie on top inside their 0..1. colour is multiplied by the painted folds"""
    m=D.materials.new(name);m.use_nodes=True;t=m.node_tree;N=t.nodes.new;L=t.links.new;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');col=gold=al=None
    def mixn(a,b_,f,kind):
        n=N('ShaderNodeMix');n.data_type=kind;ins=[q for q in n.inputs if q.enabled];L(f,ins[0]);L(a,ins[1]);L(b_,ins[2]);return next(q for q in n.outputs if q.enabled)
    for k,(uv,rgb,g) in enumerate(layers):
        u=N('ShaderNodeUVMap');u.uv_map=uv;i=N('ShaderNodeTexImage');i.image=picture_('%s_%d'%(name,k),rgb);j=N('ShaderNodeTexImage');j.image=picture_('%s_%dg'%(name,k),np.dstack([g]*3),True)
        for q in(i,j):q.extension='REPEAT';L(u.outputs[0],q.inputs[0])
        if k==0:col,gold,al=i.outputs[0],j.outputs[0],i.outputs[1]
        else:
            x=N('ShaderNodeSeparateXYZ');L(u.outputs[0],x.inputs[0]);c=N('ShaderNodeMath');c.operation='LESS_THAN';L(x.outputs[1],c.inputs[0]);c.inputs[1].default_value=1.;c0=N('ShaderNodeMath');c0.operation='GREATER_THAN';L(x.outputs[1],c0.inputs[0]);c0.inputs[1].default_value=-.0 if uv.startswith('Teeth') else -9;c1=N('ShaderNodeMath');c1.operation='MULTIPLY';L(c.outputs[0],c1.inputs[0]);L(c0.outputs[0],c1.inputs[1]);c=c1;f=N('ShaderNodeMath');f.operation='MULTIPLY';L(c.outputs[0],f.inputs[0]);L(i.outputs[1],f.inputs[1]);col=mixn(col,i.outputs[0],f.outputs[0],'RGBA');gold=mixn(gold,j.outputs[0],f.outputs[0],'RGBA')
            o=N('ShaderNodeMath');o.operation='MAXIMUM';L(al,o.inputs[0]);L(f.outputs[0],o.inputs[1]);al=o.outputs[0]
    v=N('ShaderNodeVertexColor');v.layer_name='Color';x=N('ShaderNodeVectorMath');x.operation='MULTIPLY';L(col,x.inputs[0]);L(v.outputs[0],x.inputs[1]);L(x.outputs[0],b.inputs['Base Color'])
    def rng(lo,hi):n=N('ShaderNodeMapRange');n.inputs[3].default_value=lo;n.inputs[4].default_value=hi;L(gold,n.inputs[0]);return n.outputs[0]
    L(rng(*rough),b.inputs['Roughness']);L(rng(0,metal),b.inputs['Metallic']);b.inputs['Sheen Weight'].default_value=sheen;b.inputs['Sheen Roughness'].default_value=.4;u=N('ShaderNodeBump');u.inputs['Strength'].default_value=.6;u.inputs['Distance'].default_value=bump;L(gold,u.inputs['Height']);L(u.outputs[0],b.inputs['Normal'])
    if alpha:L(al,b.inputs['Alpha'])
    return m
def setuv(o,name,uv):
    f=np.empty(len(o.data.loops),int);o.data.loops.foreach_get('vertex_index',f);(o.data.uv_layers.get(name) or o.data.uv_layers.new(name=name)).data.foreach_set('uv',np.asarray(uv)[f].astype(np.float32).ravel())
def band(C_,W,n=256,ground=None):
    """picture of a golden border of width W: (colour, gold), and its length"""
    S=W*1.2;s,w=grid2(S,W,n);g=np.clip(scrollband(s,w-7,W-14)*((w>8)&(w<W-8))+lines(w,W)+dots(s,w,4,S/12,1.5)+dots(s,w,W-4,S/12,1.5),0,1);gr=C_['band']*.62 if ground is None else ground;c=mix(np.broadcast_to(gr,(*s.shape,3)),C_['gold'],g);return np.dstack([c,np.ones(s.shape)]),.35+.65*g,S
