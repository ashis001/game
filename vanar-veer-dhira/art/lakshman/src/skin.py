# skin.py: living skin, eyes and lashes: fine pores, soft shine on nose, brow bone, lower lip and cheekbone. Expressions of the detailed head
import os,numpy as np
import look
from parts import *
from human import *
from shapes import Bunch,tube,line,ball
def attr(o,name,v):a=o.data.attributes.get(name) or o.data.attributes.new(name,'FLOAT','POINT');a.data.foreach_set('value',np.asarray(v,np.float32))
CC0=os.path.dirname(os.path.abspath(__file__))+'/../../cc0_packs/skins/toigo_light_skin_male_bronze/young_lightskinned_male_diffuse_Bronze.png'
def photo():
    """real skin (CC0 photo skin made for this body): only its small spots and tone changes, half grey = no change"""
    if 'LakPhoto' in D.images:return D.images['LakPhoto']
    im=D.images.load(CC0);n,m=im.size;a=np.empty(n*m*4,np.float32);im.pixels.foreach_get(a);a=np.clip(a.reshape(m,n,4)[:,:,:3],.02,1).astype(np.float64);D.images.remove(im)
    def soft(x,r):
        for ax in(0,1):
            for _ in range(2):c=np.cumsum(np.pad(x,[(r+1,r) if i==ax else (0,0) for i in range(3)],mode='edge'),ax);k=2*r+1;x=(np.take(c,range(k,c.shape[ax]),ax)-np.take(c,range(0,c.shape[ax]-k),ax))/k
        return x
    f=a/soft(a,5);t=soft(a,5)/soft(a,42);o=np.clip(.5*np.clip(f,.6,1.4)**1.5*np.clip(t,.86,1.14)**.8,0,1);q=D.images.new('LakPhoto',n,m,float_buffer=True);q.colorspace_settings.name='Non-Color';q.pixels.foreach_set(np.dstack([o,np.ones((m,n))]).astype(np.float32).ravel());q.update();q.pack();return q
def photo_map(h):
    b=base();vi=np.arange(b.nb)
    for nm,own,lev in(('Head',['head','mouth','sockL','sockR'],3),('Body',['body','handL','handR','footL','footR'],2)):
        o_=np.isin(b.isl,own);near=b.on(own)
        for _ in range(3):f=near[b.B].any(1);near=np.isin(vi,b.B[f].ravel())
        use=o_|near[b.B].any(1);(uv,),f=subdiv([np.c_[b.UV,1.*(b.on(['sockL','sockR'])&~b.on(['head']))]],b.B[use],lev);used=np.unique(f[np.repeat(o_[use],4**lev)]);sk=uv[used,2];uv=uv[used,:2];o=h.H[nm];assert len(uv)==len(o.data.vertices);l=np.empty(len(o.data.loops),np.int32);o.data.loops.foreach_get('vertex_index',l);o.data.uv_layers.new(name='Photo').data.foreach_set('uv',uv[l].astype(np.float32).ravel());x=units_of(h,co(o));x[:,0]=np.abs(x[:,0]);w=np.ones(len(x))
        if nm=='Head':w=1-np.clip(ss(1.5,.8,np.hypot((x[:,0]-62)/38,(x[:,1]-228)/26))+ss(1.5,.9,np.hypot(x[:,0]/54,(x[:,1]-82)/20))+ss(300,340,x[:,1])+ss(1.4,.8,np.hypot(x[:,0]/34,(x[:,1]-130)/14))*.7,0,1)
        if nm=='Head': # inside of the lids: wet pink, not lash black
            c=np.empty(len(x)*4);a=o.data.color_attributes['Color'].data;a.foreach_get('color',c);c=c.reshape(-1,4);c[:,:3]=mix(c[:,:3],hexc('#c79a88'),ss(.35,.8,sk));a.foreach_set('color',c.astype(np.float32).ravel());w=w*(1-ss(.05,.3,sk))
        attr(o,'PhotoW',w)
def fierce(h):
    """Fierce / Protective: lips drawn back from closed teeth. Added to the shape Angry"""
    b=base();d=units(h,**look.FIERCE);n0=h.n0;x=units_of(h,h.P);X=np.abs(x[:,0]);U=h.chin[1];s_=np.sign(x[:,0]);f=x[:,2]<40;g=lambda c,r:np.exp(-((X-c[0])/r[0])**2-((x[:,1]-c[1])/r[1])**2)*f;m=np.zeros_like(h.P);m[:,2]=-13.*g((14,246),(34,17))-5.*g((58,254),(30,16))-9.*g((54,84),(15,14))+2.*g((20,98),(16,9))-2.*g((20,64),(20,9));m[:,0]=-s_*3.5*g((24,246),(16,14));m[:,1]=-3.*g((14,246),(9,14));d=d.copy();d[:b.nb]+=m[:b.nb]*U/h.scale**0;fade=ss(.622,.640,n0[:,2]+.35*np.clip(-n0[:,1]-.02,0,.1))*(n0[:,1]<.02);h.DV['Fierce']=d;h.D['Fierce']=(b.limit(h.V+d)-h.P)*fade[:,None]
    low=np.unique(b.grp['helper-lower-teeth']);d[low]*=.12
def skin_material(h,rough=.56):
    """puts a skin material with pores on the detailed head and body; attribute Shine lowers the roughness where skin is smooth and oily"""
    m=D.materials.new('LakSkin');m.use_nodes=True;t=m.node_tree;N=t.nodes.new;L=t.links.new;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled')
    def mt(op,x,y=None):
        n=N('ShaderNodeMath');n.operation=op
        for i,q in enumerate((x,y)):
            if q is None:continue
            if isinstance(q,(int,float)):n.inputs[i].default_value=q
            else:L(q,n.inputs[i])
        return n.outputs[0]
    crd=N('ShaderNodeTexCoord').outputs['Object']
    def nz(s,d=3,r=.5):n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=s;n.inputs['Detail'].default_value=d;n.inputs['Roughness'].default_value=r;L(crd,n.inputs['Vector']);return n.outputs[0]
    a=N('ShaderNodeVertexColor');a.layer_name='Color';sh=N('ShaderNodeAttribute');sh.attribute_name='Shine';sh=sh.outputs['Fac']
    w=N('ShaderNodeTexVoronoi');w.inputs['Scale'].default_value=780;L(crd,w.inputs['Vector']);pore=mt('POWER',mt('SUBTRACT',1.,mt('MINIMUM',mt('MULTIPLY',w.outputs['Distance'],1.7),1.)),3.) # small round pits, 1.3 mm apart
    hgt=mt('SUBTRACT',mt('MULTIPLY',nz(1100,4,.6),.55),mt('MULTIPLY',pore,.55));bp=N('ShaderNodeBump');bp.inputs['Strength'].default_value=.8;bp.inputs['Distance'].default_value=.00022;L(hgt,bp.inputs['Height']);L(bp.outputs[0],b.inputs['Normal'])
    ph=N('ShaderNodeTexImage');ph.image=photo();u_=N('ShaderNodeUVMap');u_.uv_map='Photo';L(u_.outputs[0],ph.inputs[0]);pw=N('ShaderNodeAttribute');pw.attribute_name='PhotoW'
    # colour: slightly uneven, redder and paler patches, darker pores
    mul=mt('ADD',mt('ADD',mt('MULTIPLY',nz(70,5,.6),.16),mt('MULTIPLY',nz(420,3),.10)),mt('SUBTRACT',.87,mt('MULTIPLY',pore,.05)));s=N('ShaderNodeVectorMath');s.operation='SCALE';L(a.outputs['Color'],s.inputs[0]);L(mul,s.inputs['Scale']);s2=N('ShaderNodeVectorMath');s2.operation='MULTIPLY';L(s.outputs[0],s2.inputs[0]);mx=N('ShaderNodeMix');mx.data_type='RGBA';L(pw.outputs['Fac'],mx.inputs[0]);mx.inputs[6].default_value=(1,1,1,1);g2=N('ShaderNodeVectorMath');g2.operation='SCALE';g2.inputs['Scale'].default_value=2.;L(ph.outputs['Color'],g2.inputs[0]);L(g2.outputs[0],mx.inputs[7]);L(mx.outputs[2],s2.inputs[1]);L(s2.outputs[0],b.inputs['Base Color'])
    L(mt('ADD',mt('SUBTRACT',rough+.03,mt('MULTIPLY',sh,.20)),mt('MULTIPLY',mt('SUBTRACT',nz(240,3),.5),.16)),b.inputs['Roughness'])
    for k,x in(('Subsurface Weight',.16),('Subsurface Scale',.0045),('Specular IOR Level',.42)):b.inputs[k].default_value=x
    b.inputs['Subsurface Radius'].default_value=(1.,.32,.16);return m
def shine(px_,q):
    """0..1 from places in sheet units (|X|,H,D)"""
    x=np.c_[np.abs(px_[:,0]),px_[:,1:]];g=lambda c,r:gauss(x,c,r)
    return np.clip(.9*g((0,150,-100),(15,20,30))+.7*g((0,195,-80),(8,34,30))+.4*g((70,240,-40),(40,10,40))+.34*g((92,172,-10),(26,18,50))+.8*g((0,70,-66),(30,9,30))+.45*g((0,28,-50),(24,16,30))+.4*g((0,300,-70),(60,30,60)),0,1)
def tint(h):
    """the warm shadows and lights of the drawing, placed in sheet units"""
    o=h.H['Head'];x=units_of(h,co(o));x[:,0]=np.abs(x[:,0]);c=np.empty(len(x)*4);a=o.data.color_attributes['Color'].data;a.foreach_get('color',c);c=c.reshape(-1,4);k=c[:,:3];dp,wm,li,rs=(hexc(q) for q in('#5e2f1a','#a85a34','#f4cfa8','#c4664a'));g=lambda ce,r:gauss(x,ce,r)
    def path(P,w):P=resample(np.array(P,float),60);on=np.nonzero((x[:,2]<60)&(x[:,1]>20)&(x[:,1]<300))[0];o_=np.zeros(len(x));o_[on]=np.exp(-(((x[on][:,None,:2]-P[None,:,:2])**2).sum(2).min(1))/w**2);return o_
    dark=.38*path([(17,146,0),(23,150.5,0),(30,147,0),(35,137,0),(34.5,127,0)],2.4)+.28*path([(18,205,0),(20,185,0),(20,165,0)],7)+.55*g((0,57,-55),(24,5,30))+.30*g((30,235,-60),(16,8,30))+.45*path([(53.5,86,0),(57,84,0)],3.2)
    warm_=.38*g((96,120,20),(24,38,60))+.40*g((118,215,60),(18,60,60))+.45*g((78,75,10),(28,24,60))+.35*g((60,205,-10),(34,9,40))+.40*path([(38,133,0),(51,110,0),(61,90,0)],6)+.35*g((14,111,-70),(9,10,20))+.30*g((100,290,0),(24,40,60))+.3*g((0,12,-45),(50,10,40))
    rose=.14*g((74,150,-25),(26,20,40))+.35*g((0,142,-103),(16,10,20))
    lite=.26*g((88,188,-10),(30,20,50))+.38*g((0,190,-80),(6,40,30))+.45*g((0,152,-103),(7,7,20))+.30*g((0,296,-75),(50,34,50))+.35*g((66,247,-40),(30,6,30))+.30*g((0,30,-54),(20,12,20))+.14*path([(0,97,0),(12,102,0),(24,97,0),(40,91,0)],1.5)*(x[:,1]>92)
    for w,cl in((warm_,wm),(rose,rs),(lite,li),(dark,dp)):k=mix(k,cl,np.clip(w,0,.85))
    ld=ss(52,41,x[:,0])*(x[:,1]>206)*(x[:,1]<230)*(x[:,2]<20)*ss(.16,.05,k.max(1));k=mix(k,hexc('#b98068'),ld) # the inner corner of the eye is skin, not lash line
    c[:,:3]=k;a.foreach_set('color',c.astype(np.float32).ravel());o.data.update()
class Faces:
    """moves the detailed head, mouth, lashes together"""
    def __init__(s,h,after=()):
        s.h=h;s.p0=co(h.H['Head']);s.m0=co(h.H['Mouth']);s.after=after;s.names=list(h.D);b=base();low=np.unique(b.grp['helper-lower-teeth']);A=np.c_[h.V[low],np.ones(len(low))];s.A=A;s.low=low;s.moves={}
        up=np.unique(b.grp['helper-upper-teeth']);zc=(h.V[low][:,2].mean()+h.V[up][:,2].mean())/2;s.lowp=s.m0[:,2]<zc
    def shape(s,n):
        if n not in s.moves:
            M=np.linalg.lstsq(s.A,s.h.DV[n][s.low],rcond=None)[0];s.moves[n]=(s.h.move(s.h.D[n]),(np.c_[s.m0,np.ones(len(s.m0))]@M)*s.lowp[:,None])
        return s.moves[n]
    def clear(s,p):
        """the eyeballs never show through the lids"""
        R=s.h.J['ER'];p=p.copy()
        for sg in(1,-1):c=np.array(s.h.J['EYE'])*[sg,1,1];d=p-c;l=np.linalg.norm(d,axis=1);k=(l<R*1.025)&(l>R*.5)&(d[:,1]<0);p[k]=c+d[k]/l[k][:,None]*R*1.025
        return p
    def set(s,**k):
        p=s.p0.copy();m=s.m0.copy()
        for n,v in k.items():a,b_=s.shape(n);p+=a*v;m+=b_*v
        p=s.clear(p);put(s.h.H['Head'],p);put(s.h.H['Mouth'],m)
        for q in s.h.L['Lashes'].data.shape_keys.key_blocks[1:]:q.value=k.get(q.name,0)
        for f in s.after:f(k)

def hairs(h,k,name='H_BrowLash'):
    """single hairs of brows and lashes, laid on the face as it is now (k: the expression)"""
    if name in D.objects:D.objects.remove(D.objects[name],do_unlink=True)
    rng=np.random.default_rng(5);b=base();c0,U,Y0=h.chin;o=h.H['Head'];p=co(o);f=np.empty(len(o.data.loops),np.int32);o.data.loops.foreach_get('vertex_index',f);f=f.reshape(-1,4);m=p[f].mean(1);T=BVHTree.FromPolygons(p.tolist(),f[(m[:,1]<Y0+10*U)&(m[:,2]>c0+190*U)&(m[:,2]<c0+300*U)].tolist());B=Bunch();dk=hexc('#1c100a')
    mv=lambda q:q+sum((h.D[n]*v for n,v in k.items()),0*q);P=mv(h.P);near=np.nonzero(b.on(['head'])&(h.n0[:,1]<-.08)&(h.n0[:,2]>.72)&(h.n0[:,2]<.78))[0];px=units_of(h,h.P)[near];ds=(P-h.P)[near]/U
    ln=np.array(h.brow['line'])/.0005-[0,.617/.0005];ln=ln[:,:2];cv=line(np.c_[ln,0*ln[:,0]]);wd=np.array(h.brow['width'])/.0005;wd[0]=8.
    def lay(X,H,off=.35):
        w=np.exp(-((px[:,0]-X)**2+(px[:,1]-H)**2)/60.)+1e-12;d=(ds*w[:,None]).sum(0)/w.sum();r=T.ray_cast(Vector(((X+d[0])*U,Y0-.2,c0+(H+d[2])*U)),Vector((0,1,0)),.5)
        return np.array(r[0]+r[1]*off*U) if r[0] else None
    for sg in(1,-1):
        for i in range(560):
            t=rng.uniform(0,1)**.9;c=cv(np.array([t]))[0];tn=cv(np.array([min(t+.02,1.)]))[0]-cv(np.array([max(t-.02,0)]))[0];tn=tn[:2]/np.linalg.norm(tn[:2]);nr=np.array([-tn[1],tn[0]]);w=np.interp(t,np.linspace(0,1,len(wd)),wd);s=rng.uniform(-1,1);q=c[:2]+nr*s*w*.92;ang=np.interp(t,(0,.12,.35,.7,1),(1.25,.85,.42,.12,-.05))-s*np.interp(t,(0,.3,1),(.1,.45,.25))+rng.normal(0,.10);d=tn*np.cos(ang)+nr*np.sin(ang);L=np.interp(t,(0,.2,.6,1),(9,12,12,8))*rng.uniform(.7,1.15);pt=[lay(sg*(q[0]+d[0]*L*z+tn[0]*z*z*2),q[1]+d[1]*L*z-nr[1]*z*z*2,.25+.9*np.sin(np.pi*z*.8)) for z in(0,.33,.66,1)]
            if any(x is None for x in pt):continue
            tube(B,line(pt)(np.linspace(0,1,7)),np.linspace(.29,.07,7)*U*rng.uniform(.8,1.15),5,dk*rng.uniform(1.,3.4))
    for x,sg,sh in(('L',1,'BlinkLeft'),('R',-1,'BlinkRight')):
        up,lo=rimpath(b,x);c=np.array(h.J['EYE'])*[sg,1,1];cl=float(np.clip(k.get(sh,0),0,1))
        for path,cnt,ln_,low in((up,120,5.6,False),(lo,50,2.8,True)):
            q=P[path];s_=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))];s_/=s_[-1]
            if not low:qq=resample(q[1:],40);tube(B,qq+unit(qq-c)*.25*U,np.interp(np.linspace(0,1,40),(0,.2,.6,.93,1),(.25,.6,.95,.8,.2))*U,8,dk*.8)
            for i in range(cnt):
                t=(i+rng.uniform(.1,.9))/cnt*.93+.06;r=np.array([np.interp(t,s_,q[:,j]) for j in range(3)]);out=unit(r-c);r=r+out*(.8 if not low else .5)*U;side=np.array([sg*(-.35+1.35*t),0,0]);L=ln_*np.interp(t,(0,.3,.75,.95,1),(.45,.8,1.,.95,.6))*rng.uniform(.75,1.1)*U;v=np.array([0,0,(-.55*cl+.10*(1-cl)) if not low else -.55]);e=unit(out*.95+side*.55+v+rng.normal(0,.08,3));lift=np.array([0,0,(.34*(1-cl)-.12*cl) if not low else -.05]);z=np.linspace(0,1,7)[:,None];tube(B,r+e*L*z+lift*L*z**2*1.2,np.linspace(.30 if not low else .17,.05,7)*U,5,dk)
    for sg,x in((1,'L'),(-1,'R')): # the small pink corner of the eye
        q=P[min(b.rim[x],key=lambda i:abs(P[i,0]))];v,f=ball(20,14);B.add(q+np.array([sg*7.5,3.0,.2])*U+v*np.array([9,4.4,5.])*U,f,hexc('#c08a78'));n0_=len(f)
    o=B.out(name);paint(o,lambda *_:np.concatenate(B.c));m=D.materials.get('LakLash') or D.materials.new('LakLash');m.use_nodes=True;q_=next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');a_=m.node_tree.nodes.new('ShaderNodeVertexColor');a_.layer_name='Color';m.node_tree.links.new(a_.outputs[0],q_.inputs['Base Color']);q_.inputs['Roughness'].default_value=.75;q_.inputs['Specular IOR Level'].default_value=.2;o.data.materials.append(m);m2=D.materials.get('LakCorner') or D.materials.new('LakCorner');m2.use_nodes=True;q_=next(n for n in m2.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q_.inputs['Base Color'].default_value=(.52,.24,.18,1);q_.inputs['Roughness'].default_value=.3;o.data.materials.append(m2);cc=np.concatenate(B.c);vi=np.array([p_.vertices[0] for p_ in o.data.polygons]);o.data.polygons.foreach_set('material_index',(cc[vi,0]>.2).astype(np.int32));o['no_shadow']=1;return o
