# human.py: one ready body for every man, woman and demon: light parts with weights and face shapes, detailed parts to paint from, joints.
# NECK AND SHOULDERS: human(..., head=1, eyes=1, lid=1, fit=PORTRAIT, form=1.) gives a realistic man with neck muscles, collar bones, pit of the neck and jaw line; slim woman or boy: fit=PORTRAIT_SOFT, forms=FORM_SOFT, form=1. Change one measure: fit={**PORTRAIT,'neck':((12,98),(-14,104))}. Units: see PORTRAIT and FORM
# REAL SKIN: skin_detail=<picture from art/cc0_packs/skins> lays its pores, spots and lip lines (face, neck, arms, hands, feet) over your own colours; skin_share .8
# FACE: with fit= the eyes open to the lines upper/lower of PORTRAIT; look settings kajal (dark lash line), lashes (length), lidshade, iris_size .42-.46, contour 1.2 (painted planes), pores (1), rough .55, shade (warm shadow colour under the jaw)
# Made from the MakeHuman base mesh and shape targets (CC0), read straight from the files of the mpfb add-on on this Mac.
#
# HOW TO USE
#   build.py   from parts import *;from human import *
#              h=human('Sita',sex=0,age=22,muscle=.4,weight=.45,height_m=1.68,ideal=.9,head=1.2,eyes=1.4,targets={'head/head-oval':.7},skin='#c98f63',lips='#b0524e',hair='#0c0a0e')
#              ... clothes, hair ... ;save(W+'/1_parts.blend')
#   rig.py     from skeleton import *;from human import joints
#              r=Rig('Sita',joints(),hold='none');r.create()
#              r.merge(['L_Face','L_Scalp','L_Mouth','L_Eyes','L_Lashes'],'Face');r.merge(['L_Body',...],'Body')
#   No weights to set for the body: L_Body, L_Face ... already carry weights, tags and the 9 face shapes.
# BODY     sex 1 man, 0 woman; age 1..90; muscle, weight, ideal 0..1 (.5 average); height_m; race=(african,asian,caucasian) shares; head, hands, feet, eyes = size factors
#          face = sex of the face alone: .4 gives a young man a soft, noble face; aperture=(1.15,1.1) longer, taller eye opening; closed 1 = lips touch at rest
#          fit=PORTRAIT: realistic man matched to a face sheet (fitface: outline, profile, lids, neck); use head=1, eyes=1. Colours: skin, light, warm (warm shadow), deep, lips; contour = painted depth, scatter = light in the skin
#          (head 1.1 natural, 1.22 storybook hero; eyes 1.15 to 1.6; lid under 1 = thinner lids)
#          targets={'nose/nose-hump-incr':.5, 'eyes/*-eye-scale-incr':.4}: any file of mpfb/data/targets, * = both sides. morph=f(v,n0): your own change of the points before posing
# LIGHT    detail 1 = 17,000 triangles for the whole body, .55 = about 9,500 (crowd). hide=f(points)->bool drops skin under clothes: do it, it saves 1,500 to 5,000. scalp=False when hair covers the head
# COLOURS  skin, warm (cheeks, nose, knuckles), light, deep (lids), lips, lip_strength, nails, aureola, blush, iris, iris_size, white, spark, kajal, lash, lashes, beard (0..1 shadow), beard_colour
#          hair (short hair painted on; leave it out for a bald head), hairline (height, .796), brow={'line':((x,z),..),'width':(..),'colour':'#..'}, teeth, fold, rough (.58, shine of the skin)
#          paint=f(c,q,qn,p,n)->c for marks, scars, face paint; relief=f(q,qn,p,n)->metres for fine shapes. q = the same point on the neutral head/body, so marks sit right on every face:
#          eyes x .031 z .728, brow z .749, nose tip z .691, mouth z .662, chin z .617, crown z .849, front is -y
# DRESSING h.P, h.nP body points and normals; h.tree() a BVH of the skin; h.at(x,z,off) a place on the face; h.J joints; h.n0 neutral points
#          h.wear(part,bones) gives clothes the weights of the skin below; h.follow(part) makes a part on the face or scalp (beard, hair cap, horns, tilak) move with all face shapes
# RESULT   h.L light parts Face Scalp Body Eyes Mouth Lashes, h.H detailed parts Head Body Eyes Mouth. Example with clothes, hair and beads: art/shri_ram/src
import bpy,bmesh,json,os,gzip,numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree
from mathutils.bvhtree import BVHTree
from parts import *
DATA=os.path.expanduser('~/Library/Application Support/Blender/5.3/extensions/blender_org/mpfb/data')
SHAPES=['BlinkLeft','BlinkRight','EyesWide','MouthOpen','MouthO','Smile','Sad','BrowUp','Angry']
unit=lambda a:np.asarray(a,float)/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12)
gauss=lambda p,c,r:np.exp(-(((p-np.array(c,float))/np.array(r,float))**2).sum(-1)) # soft blob of radius r round c
mirrored=lambda p:np.c_[np.abs(p[:,0]),p[:,1:]]
def mix(a,b,t):t=np.asarray(t,float)[...,None];return np.asarray(a,float)*(1-t)+np.asarray(b,float)*t
# ================================================================ the base mesh
class Base:
    """points (Z up, facing -Y, metres), faces, groups, map islands. Loaded once"""
    def __init__(s):
        V=[];T=[];F=[];Q=[];G=[];g=''
        for l in open(DATA+'/3dobjs/base.obj'):
            if l[:2]=='v ':V.append(l.split()[1:4])
            elif l[:3]=='vt ':T.append(l.split()[1:3])
            elif l[:2]=='g ':g=l[2:].strip()
            elif l[:2]=='f ':q=[x.split('/') for x in l.split()[1:]];F.append([int(a[0])-1 for a in q]);Q.append([int(a[1])-1 for a in q]);G.append(g)
        s.V=np.array(V,float)*.1;s.V=np.c_[s.V[:,0],-s.V[:,2],s.V[:,1]];s.F=np.array(F);G=np.array(G);T=np.array(T,float);Q=np.array(Q);s.grp={k:s.F[G==k] for k in np.unique(G)}
        s.B=s.F[G=='body'];s.nb=13380;isl=s.islands(Q[G=='body'],len(T));s.UV=np.zeros((s.nb,2));s.UV[s.B.ravel()]=T[Q[G=='body']].reshape(-1,2)
        name={0:'head',565:'mouth',787:'body',1288:'sockR',8535:'sockL',2158:'handR',9392:'handL',5289:'footR',12499:'footL'};s.isl=np.array([name[i] for i in isl]) # region of each face
        s.J={k[6:]:s.V[np.unique(v)] for k,v in s.grp.items() if k.startswith('joint-')};s.Ji={k[6:]:np.unique(v) for k,v in s.grp.items() if k.startswith('joint-')}
        e=np.concatenate([s.B[:,[i,(i+1)%4]] for i in range(4)]);d=np.concatenate([s.B[:,[i,(i+2)%4]] for i in range(4)]);s.E=np.unique(np.sort(e,1),axis=0);s.D_=d
        s.val=np.bincount(s.E.ravel(),minlength=s.nb).astype(float)
        on=lambda r:np.isin(np.arange(s.nb),s.B[np.isin(s.isl,r)].ravel());s.on=on
        s.rim={x:np.nonzero(on(['head'])&on(['sock'+x]))[0] for x in 'LR'};s.lip=np.nonzero(on(['head'])&on(['mouth']))[0]
    @staticmethod
    def islands(F,n):
        l=np.arange(n);e=np.concatenate([F[:,[i,(i+1)%4]] for i in range(4)])
        while True:
            q=l.copy();np.minimum.at(q,e[:,0],l[e[:,1]]);np.minimum.at(q,e[:,1],l[e[:,0]]);q=q[q]
            if(q==l).all():return l[F[:,0]]
            l=q
    def limit(s,v):
        """where the smooth surface runs under each point of the cage (body points only)"""
        v=v[:s.nb];n=s.val[:,None];e=np.zeros_like(v);d=np.zeros_like(v);np.add.at(e,s.E[:,0],v[s.E[:,1]]);np.add.at(e,s.E[:,1],v[s.E[:,0]]);np.add.at(d,s.D_[:,0],v[s.D_[:,1]]);n=np.maximum(n,1);r=(n*n*v+4*e+d)/(n*(n+5));k=s.val<1;r[k]=v[k];return r
    def spread(s,x,k,steps=1,keep=None):
        """soften a value over the surface"""
        x=np.array(x,float);w=np.maximum(s.val,1)
        for _ in range(steps):
            a=np.zeros_like(x);np.add.at(a,s.E[:,0],x[s.E[:,1]]);np.add.at(a,s.E[:,1],x[s.E[:,0]]);a/=w if x.ndim==1 else w[:,None];y=x*(1-k)+a*k
            if keep is not None:y[keep]=x[keep]
            x=y
        return x
    def rings(s,seed,n):
        """how many edges each point is away from the seed points, up to n"""
        r=np.full(s.nb,n+1);r[seed]=0
        for k in range(1,n+1):
            a=r==k-1;t=np.zeros(s.nb,bool);t[s.E[a[s.E[:,0]],1]]=1;t[s.E[a[s.E[:,1]],0]]=1;r[t&(r>k)]=k
        return r
_BASE=None
def base():
    global _BASE
    if _BASE is None:_BASE=Base()
    return _BASE
_T={}
def target(path):
    """one shape target as a shift for every point"""
    if path not in _T:
        f=DATA+'/targets/'+path+'.target.gz';assert os.path.exists(f),'no such shape target: '+path
        q=np.array([l.split() for l in gzip.open(f,'rt') if l.strip() and l[0]!='#'],float).reshape(-1,4);d=np.zeros_like(base().V);d[q[:,0].astype(int)]=np.c_[q[:,1],-q[:,3],q[:,2]]*.1;_T[path]=d
    return _T[path]
RACE=('caucasian','asian','african')
def macro(sex,age,muscle,weight,tall,ideal,mixes):
    """all blends of the big sliders: [(target, amount)]"""
    def span(x,names,at):
        for a,b,n,m in zip(at,at[1:],names,names[1:]):
            if x<=b:t=(x-a)/(b-a);return {n:1-t,m:t}
        return {names[-1]:1.}
    S={'female':1-sex,'male':sex};A=span(max(age,1),('baby','child','young','old'),(1,11.5,25,90));M=span(muscle,('minmuscle','averagemuscle','maxmuscle'),(0,.5,1));W=span(weight,('minweight','averageweight','maxweight'),(0,.5,1));out=[]
    for g,a in S.items():
        for y,b in A.items():
            for r,c in zip(RACE,np.array(mixes,float)/sum(mixes)):out.append(('macrodetails/%s-%s-%s'%(r,g,y),a*b*c))
            for m,c in M.items():
                for w,d in W.items():
                    k=a*b*c*d;out.append(('macrodetails/universal-%s-%s-%s-%s'%(g,y,m,w),k))
                    if tall:out.append(('macrodetails/height/%s-%s-%s-%s-%sheight'%(g,y,m,w,'max' if tall>0 else 'min'),k*abs(tall)))
                    if ideal and y!='baby':out.append(('macrodetails/proportions/%s-%s-%s-%s-%sproportions'%(g,y,m,w,'ideal' if ideal>0 else 'uncommon'),k*abs(ideal)))
    return [(p,k) for p,k in out if k>1e-4]
# ================================================================ rest pose: Dhira's, so every movement fits
DJ=dict(SH=(.142,.008,.985),EL=(.292,.026,.79),WR=(.424,-.012,.602),HP=(.066,.004,.655),KN=(.092,-.02,.375),AN=(.106,.022,.095))
HANDF=np.array([(.56693,-.16321,-.80744),(-.05354,-.98541,.16158),(-.82203,-.04838,-.56739)]) # fingers, thumb side, out of the palm
SPREAD=(.15,.035,-.07,-.19);THUMB=((.688,.688,.229),(.86,.481,.172),(.942,.332,.055)) # how fingers fan out, thumb bones in the hand's own directions
def turnto(a,b):
    """smallest turn from direction a to b"""
    a=unit(a);b=unit(b);v=np.cross(a,b);c=a@b;K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]);return np.eye(3)+K+K@K/(1+c)
def twist(ax,ang):ax=unit(ax);K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]);return np.eye(3)+np.sin(ang)*K+(1-np.cos(ang))*K@K
def triad(y,h):y=unit(y);h=unit(h-y*(h@y));return np.array([y,h,np.cross(y,h)]).T
GROUP={} # their bones -> ours
for _a,_b in dict(root='Hips',spine05='Hips',spine04='Spine',spine03='Spine',spine02='Chest',spine01='UpperChest',neck01='Neck',neck02='Neck',neck03='Neck').items():GROUP[_a]=_b
for _x,_s in(('L','Left'),('R','Right')):
    for _a,_b in {'pelvis':'!Hips','breast':'!Chest','clavicle':'Shoulder','shoulder01':'Shoulder','upperarm01':'UpperArm','upperarm02':'UpperArm','lowerarm01':'LowerArm','lowerarm02':'LowerArm','wrist':'Hand','upperleg01':'UpperLeg','upperleg02':'UpperLeg','lowerleg01':'LowerLeg','lowerleg02':'LowerLeg','foot':'Foot','finger1-1':'ThumbMetacarpal','finger1-2':'ThumbProximal','finger1-3':'ThumbDistal'}.items():GROUP[_a+'.'+_x]=_b[1:] if _b[0]=='!' else _s+_b
    for _i,_f in enumerate(('Index','Middle','Ring','Little')):
        GROUP['metacarpal%d.%s'%(_i+1,_x)]=_s+_f+'Metacarpal'
        for _k,_n in enumerate(('Proximal','Intermediate','Distal')):GROUP['finger%d-%d.%s'%(_i+2,_k+1,_x)]=_s+_f+_n
    for _i in range(1,6):
        for _k in(1,2,3):GROUP['toe%d-%d.%s'%(_i,_k,_x)]=_s+'Toes'
_W=None
def rawweights():
    global _W
    if _W is None:
        w=json.load(open(DATA+'/rigs/standard/weights.default.json'))['weights'];_W={}
        for k,v in w.items():
            if v:a=np.zeros(len(base().V));q=np.array(v,float);a[q[:,0].astype(int)]=q[:,1];_W[k]=a
        t=sum(_W.values());t=np.maximum(t,1e-9);_W={k:v/t for k,v in _W.items()}
    return _W
def subdiv(cages,faces,level):
    """smooth, finer versions of the same faces for several sets of points: ([points..], quads)"""
    used,inv=np.unique(faces,return_inverse=True);f=inv.reshape(-1,4);out=[];q=None
    for c in cages:
        m=D.meshes.new('t');m.vertices.add(len(used));m.vertices.foreach_set('co',np.asarray(c[used],float).ravel());m.loops.add(f.size);m.loops.foreach_set('vertex_index',f.ravel().astype(np.int32));m.polygons.add(len(f));m.polygons.foreach_set('loop_start',np.arange(0,f.size,4,dtype=np.int32));m.update(calc_edges=True)
        o=link(D.objects.new('t',m));s=o.modifiers.new('s','SUBSURF');s.levels=s.render_levels=level;s.use_limit_surface=True;s.boundary_smooth='PRESERVE_CORNERS';e=o.evaluated_get(C.evaluated_depsgraph_get());n=e.to_mesh();a=np.empty(len(n.vertices)*3);n.vertices.foreach_get('co',a);out.append(a.reshape(-1,3))
        if q is None:q=np.empty(len(n.loops),np.int32);n.loops.foreach_get('vertex_index',q);q=q.reshape(-1,4)
        e.to_mesh_clear();D.objects.remove(o);D.meshes.remove(m)
    return out,q
def raw(name,v,f):
    """mesh from numbers, unused points dropped; also returns which points were kept"""
    f=np.asarray(f);used,inv=np.unique(f,return_inverse=True);f=inv.reshape(f.shape);k=f.shape[1];m=D.meshes.new(name);m.vertices.add(len(used));m.vertices.foreach_set('co',np.asarray(v)[used].astype(np.float32).ravel());m.loops.add(f.size);m.loops.foreach_set('vertex_index',f.ravel().astype(np.int32));m.polygons.add(len(f));m.polygons.foreach_set('loop_start',np.arange(0,f.size,k,dtype=np.int32));m.update(calc_edges=True);o=link(D.objects.new(name,m));smooth(o);return o,used
def picture(path,uv):
    """brightness of a mask picture at the places uv"""
    im=D.images.load(path);w,h=im.size;a=np.empty(w*h*4,np.float32);im.pixels.foreach_get(a);a=a.reshape(h,w,4)[:,:,0];D.images.remove(im);x=np.clip(uv[:,0]*w-.5,0,w-1.001);y=np.clip(uv[:,1]*h-.5,0,h-1.001);i=x.astype(int);j=y.astype(int);u=x-i;v=y-j;return a[j,i]*(1-u)*(1-v)+a[j,i+1]*u*(1-v)+a[j+1,i]*(1-u)*v+a[j+1,i+1]*u*v

def skin_photo(path,uv,q):
    """fine detail of a real skin picture that fits the base map: (tone N x 3 around 1, height N in metres). Only face, neck, arms, hands and feet; 0 change elsewhere"""
    im=D.images.load(path);w,h=im.size;a=np.empty(w*h*4,np.float32);im.pixels.foreach_get(a);a=a.reshape(h,w,4)[:,:,:3].astype(float);D.images.remove(im);r=max(4,w//90);b=a
    for _ in range(2): # soft copy: what is left over is the fine detail
        for ax in(0,1):c=np.cumsum(np.concatenate([np.repeat(np.take(b,[0],ax),r+1,ax),b,np.repeat(np.take(b,[-1],ax),r,ax)],ax),ax);b=(np.take(c,range(2*r+1,c.shape[ax]),ax)-np.take(c,range(0,c.shape[ax]-2*r-1),ax))/(2*r+1)
    t=np.clip(a/np.maximum(b,.02),.72,1.28);x=np.clip((uv[:,0]*w).astype(int),0,w-1);y=np.clip((uv[:,1]*h).astype(int),0,h-1);t=t[y,x];ax_=np.abs(q[:,0]);m=np.maximum.reduce([ss(.555,.585,q[:,2]),ss(.20,.24,ax_)*(q[:,2]>-.2),ss(-.74,-.78,q[:,2])]);t=1+(t-1)*m[:,None];return t,(t.mean(1)-1)*.0009
def pose(v,W,stand=(4.5,2.),toes=7.):
    """bring arms, fingers and legs of the morphed body into the shared rest pose. returns points and joints"""
    b=base();jc={k:v[i].mean(0) for k,i in b.Ji.items()};B={};HB={};J={};out=np.zeros_like(v);tot=np.zeros(len(v))
    for x,sg in(('L',1),('R',-1)):
        m=np.array([sg,1,1.]);j=lambda n:jc[x.lower()+'-'+n]*m;SH,EL,WR=j('shoulder'),j('elbow'),j('hand');D_={k:np.array(p) for k,p in DJ.items()};d0,f0=EL-SH,WR-EL;d1,f1=D_['EL']-D_['SH'],D_['WR']-D_['EL'];h0,h1=np.cross(d0,f0),np.cross(d1,f1)
        Ru=triad(d1,h1)@triad(d0,h0).T;Rl=triad(f1,h1)@triad(f0,h0).T;kn=[j('finger-%d-1'%i) for i in(2,3,4,5)];aF=unit(np.mean(kn[:3],0)-WR);aS=kn[0]-kn[3];aS=unit(aS-aF*(aS@aF));H0=np.array([aF,aS,np.cross(aF,aS)]);H1=np.array([unit(HANDF[0]),unit(HANDF[1]),np.cross(unit(HANDF[0]),unit(HANDF[1]))]);Rh=H1.T@H0
        T=Rh@Rl.T;ang=np.arctan2(unit(f1)@np.array([T[2,1]-T[1,2],T[0,2]-T[2,0],T[1,0]-T[0,1]]),np.trace(T)-1);fa=unit(f1)
        E1=SH+Ru@d0;W1=E1+Rl@f0
        fr={'upperarm01':(Ru,SH,SH),'upperarm02':(Ru,SH,SH),'lowerarm01':(twist(fa,ang*.22)@Rl,EL,E1),'lowerarm02':(twist(fa,ang*.68)@Rl,EL,E1),'wrist':(Rh,WR,W1)}
        for i in range(1,5):fr['metacarpal%d'%i]=(Rh,WR,W1)
        at=lambda p:W1+Rh@(p-WR);fingers=[]
        for i in range(2,6):
            p=[j('finger-%d-%d'%(i,k)) for k in(1,2,3,4)];q=[at(p[0])];mc=at(j('hand-3' if i<4 else 'hand-2'));e=np.radians
            for k in range(3):
                g=e((7,21.5,35)[k]);y=SPREAD[i-2];dn=H1.T@unit([np.cos(g),y,np.sin(g)]);dl=p[k+1]-p[k];R=turnto(Rh@dl,dn)@Rh;fr['finger%d-%d'%(i,k+1)]=(R,p[k],q[-1]);q.append(q[-1]+R@dl)
            c=W1+(q[0]-W1)*.34;fingers.append([c]+q)
        p=[j('finger-1-%d'%k) for k in(1,2,3,4)];q=[at(p[0])]
        for k in range(3):dl=p[k+1]-p[k];R=turnto(Rh@dl,H1.T@unit(THUMB[k]))@Rh;fr['finger1-%d'%(k+1)]=(R,p[k],q[-1]);q.append(q[-1]+R@dl)
        HP,KN,AN=j('upper-leg'),j('knee'),j('ankle');sp=lambda a,y:unit([np.sin(np.radians(a)),y,-np.cos(np.radians(a))]);t0,s0=KN-HP,AN-KN;Rt=turnto(t0,sp(stand[0],unit(t0)[1]*.8));Rs=turnto(s0,sp(stand[1],unit(s0)[1]*.9));K1=HP+Rt@t0;A1=K1+Rs@s0;Rf=twist((0,0,1),np.radians(toes))
        fr.update({'upperleg01':(Rt,HP,HP),'upperleg02':(Rt,HP,HP),'lowerleg01':(Rs,KN,K1),'lowerleg02':(Rs,KN,K1),'foot':(Rf,AN,A1)})
        for i in range(1,6):
            for k in(1,2,3):fr['toe%d-%d'%(i,k)]=(Rf,AN,A1)
        for n,(R,a,c) in fr.items():
            w=W.get(n+'.'+x)
            if w is not None:S=np.diag(m);out+=w[:,None]*((v-a*m)@(S@R@S).T+c*m);tot+=w
        if sg>0:ft=lambda n:A1+Rf@(j(n)-AN);J.update(SH=SH,EL=E1,WR=W1,HP=HP,KN=K1,AN=A1,ball=ft('foot-1'),toeEnd=ft('foot-2'),aF=H1[0],aS=H1[1],pN=H1[2],fingers=fingers,thumb=q,CL=jc['l-clavicle']*[1,.45,1]+[0,jc['l-shoulder'][1]*.55,0],heel=ft('ankle'))
    J.update({k:jc[n] for k,n in dict(pelvis='pelvis',s4='spine-4',s2='spine-2',s1='spine-1',neck='neck',head='head',top='head-2').items()});return out+v*(1-tot)[:,None],J
def surface_normals(v,f):
    n=np.zeros_like(v);c=np.cross(v[f[:,2]]-v[f[:,0]],v[f[:,-1]]-v[f[:,1]]) if f.shape[1]==4 else np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
    for i in range(f.shape[1]):np.add.at(n,f[:,i],c)
    return unit(n)
def resample(p,n,loop=False):
    """n points evenly along a line"""
    p=np.asarray(p,float);p=np.r_[p,p[:1]] if loop else p;d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))];t=np.linspace(0,d[-1],n+1)[:-1] if loop else np.linspace(0,d[-1],n);return np.c_[tuple(np.interp(t,d,p[:,k]) for k in range(3))]
class Human:
    """what human() gives back. P: skin points (13380, resting), n0: the same points on the neutral body, W: weights, J: joints, L: light parts, H: detailed parts"""
    # ------------------------------------------------ finding places on the skin
    def carry(s,p,faces,v=None):
        """nearest skin under the points p: (point numbers N x 3, shares N x 3), to bring over any value kept per skin point"""
        v=s.P if v is None else v;t=np.r_[faces[:,[0,1,2]],faces[:,[0,2,3]]];bv=BVHTree.FromPolygons([Vector(q) for q in v],[tuple(q) for q in t.tolist()]);I=np.zeros((len(p),3),int);Wt=np.zeros((len(p),3))
        for i,q in enumerate(p):
            c,n,k,d=bv.find_nearest(Vector(q));a,b_,c_=v[t[k]];u,w,x=b_-a,c_-a,np.array(c)-a;d00,d01,d11,d20,d21=u@u,u@w,w@w,x@u,x@w;D0=d00*d11-d01*d01
            if D0<1e-20:I[i]=t[k];Wt[i]=(1,0,0);continue
            g=(d11*d20-d01*d21)/D0;h=(d00*d21-d01*d20)/D0;z=np.clip([1-g-h,g,h],0,1);I[i]=t[k];Wt[i]=z/z.sum()
        return I,Wt
    def at(s,x,z,off=0.):
        """a place on the front of the face, given by its x and z on the neutral head (eyes .031 .728, mouth 0 .662, nose tip 0 .691): (point, outward direction)"""
        if not hasattr(s,'_front'):
            b=base();f=b.B[b.isl=='head'];f=f[(s.n0[f][:,:,1].mean(1)<-.02)&(s.nn0[f][:,:,1].mean(1)<.05)];s._front=(f,BVHTree.FromPolygons([Vector((q[0],0,q[2])) for q in s.n0],[tuple(q) for q in np.r_[f[:,[0,1,2]],f[:,[0,2,3]]].tolist()]),np.r_[f[:,[0,1,2]],f[:,[0,2,3]]])
        f,bv,t=s._front;best=None
        for c,n,k,d in bv.find_nearest_range(Vector((x,0,z)),.004):
            a,b_,c_=s.n0[t[k]][:,[0,2]];M=np.array([b_-a,c_-a]).T
            if abs(np.linalg.det(M))<1e-12:continue
            g=np.linalg.solve(M,np.array([x,z])-a);w=np.array([1-g.sum(),*g]);y=(s.n0[t[k]]*w[:,None]).sum(0)[1];e=max(0,-w.min())
            if best is None or (e,y)<best[0]:best=((round(e,3),y),k,w)
        _,k,w=best;p=(s.P[t[k]]*w[:,None]).sum(0);n=unit((s.nP[t[k]]*w[:,None]).sum(0));return p+n*off,n
    def tree(s):
        """the whole resting skin, for pushing clothes out of it"""
        if not hasattr(s,'_tree'):f=base().B[np.isin(base().isl,['body','head','handL','handR','footL','footR'])];s._tree=BVHTree.FromPolygons([Vector(q) for q in s.P],[tuple(q) for q in f.tolist()])
        return s._tree
    def wear(s,o,bones=None,k=8,soft=.006):
        """give a piece of clothing the weights of the skin below it. bones: only these may pull it"""
        from skeleton import setw
        on=np.nonzero(base().on(['body','head','handL','handR','footL','footR']))[0];q=s.P[on];n=list(s.W);M=np.stack([s.W[b][on] for b in n],1)
        if bones:M=M*np.array([b in bones for b in n]);keep=M.sum(1)>.05;q=q[keep];M=M[keep];M=M/M.sum(1)[:,None]
        kd=KDTree(len(q));[kd.insert(v,i) for i,v in enumerate(q)];kd.balance();p=co(o);R=np.zeros((len(p),len(n)))
        for i,v in enumerate(p):
            for c,j,d in kd.find_n(v,k):R[i]+=M[j]/(d+soft)
        R/=R.sum(1)[:,None];w={b:R[:,j] for j,b in enumerate(n) if R[:,j].max()>.004};setw(o,w);return w
    def follow(s,o):
        """a part that sits on the face (brows, moustache, beard, paint, jewels) moves with every face shape and the head"""
        from skeleton import setw
        b=base();f=b.B[b.isl=='head'];I,Wt=s.carry(co(o),f);p=co(o)
        if not o.data.shape_keys:o.shape_key_add(name='Basis',from_mix=False)
        for n in SHAPES:d=(s.D[n][I]*Wt[:,:,None]).sum(1);k=o.data.shape_keys.key_blocks.get(n) or o.shape_key_add(name=n,from_mix=False);k.data.foreach_set('co',(p+d).ravel());k.value=0
        setw(o,{'Head':np.ones(len(p))});return o
# A realistic noble young man, measured from the client's face sheet: H = height above the chin, eyes at 222; X = from the middle line; D = depth, small = forward.
# Use fit=PORTRAIT with head=1, eyes=1; for another person change single lines: fit={**PORTRAIT,'outline':...}
PORTRAIT=dict(outline=[(3,25),(13,46),(23,59),(33,71),(43,83),(53,93),(63,100),(73,105),(93,113),(113,118),(133,121),(153,125),(173,128),(193,130),(223,129),(250,126),(273,121),(300,115),(330,108)],
 profile={5243:(351,-52),251:(335,-57),244:(309,-64),237:(278,-69),227:(261,-72),220:(250,-72),169:(236,-70),132:(222,-65),131:(203,-72),201:(178,-82),294:(158,-92),297:(146,-97),307:(134,-90),343:(123,-66),362:(110,-65),466:(94,-68),468:(84.5,-61),494:(81.5,-59),495:(74,-60),496:(65,-60),492:(57,-54),491:(51,-47),733:(38,-52),5162:(27,-53),5171:(12,-46),780:(0,-14)},
 points={(.0062,-.159,.6695):(13,96,None),(.039,-.079,.638):(78,42,103),(.050,-.069,.652):(100,70,125),(.0565,-.062,.666):(113,98,139),(.026,-.105,.6245):(52,19,58),11685:(35,147,-37),7057:(28,129,-44),(.015,-.1495,.6836):(25,127,None),7272:(49,89.5,-12),7278:(28,85.5,None),(.0135,-.154,.6675):(28,91,None),(.0125,-.150,.654):(24,67.5,None)},
 upper=[(31.5,214),(38,223.5),(45,230.5),(55,236.5),(65,238),(75,236),(85,229),(92,219)],lower=[(31.5,214),(38,212.5),(45,211),(55,209),(65,209.5),(75,212),(85,215.5),(92,219)],eye=(62.5,222,18),ear=(.92,2),neck=((12,98),(-14,104)),throat={(0,-.0765,.605):(-14,56),(0,-.070,.585):(-46,66)},nape=((40,264),(-10,272)))
PORTRAIT_SOFT={**PORTRAIT,'neck':((30,80),(4,80),(-14,86)),'throat':{(0,-.0765,.605):(-14,64),(0,-.070,.585):(-46,76)},'nape':((40,238),(-10,246))}
def fitface(b,v,F,rounds=7):
    """moves the points of the face so that it matches measurements taken from a drawing: front view (X from the middle line, H above the chin) and side view (D backwards), all in units of eye-to-chin height / 222.
    F: outline=[(H,X)..] of the face from the front, profile={point:(H,D)}, points={point:(X,H,D)} (None = free), upper/lower=[(X,H)..] lid edges, eye=(X,H,D), ear=(width factor, moved back by)"""
    v=v.copy();v0_=v.copy();n0=b.V;n=b.limit(n0);nb=b.nb;hd=b.on(['head'])&~b.on(['mouth','sockL','sockR']);eb=np.unique(b.grp['helper-l-eye']);ec=lambda a:(a[eb].max(0)+a[eb].min(0))/2
    ear=(np.abs(n[:,0])>.0715)&(n[:,1]>-.072)&(n[:,1]<-.012)&(n[:,2]>.672)&(n[:,2]<.75);zone=hd&~ear&(n[:,1]<-.03)&(n[:,0]>0)&(n[:,2]>.6)
    fix=np.nonzero(b.on(['head','body'])&(((n[:,2]<.545)&(n[:,2]>.50))|((n[:,1]>-.005)&(n[:,2]>.685))|(n[:,2]>.832)))[0][::9];hold=[i for i in np.nonzero(ear&hd&(n[:,2]<.738)&(np.abs(n[:,0])>.073))[0][::12]]
    lay=lambda q,k:np.interp(q,[a[0] for a in k],[a[1] for a in k]);OL=sorted(F['outline'])
    ch=b.limit(v)[780].copy();U=(ec(v)[2]-ch[2])/F.get('eye_height',222);Y0=b.limit(v)[7782][1];px=lambda q:np.c_[q[:,0]/U,(q[:,2]-ch[2])/U,(q[:,1]-Y0)/U]
    c0_=px(b.limit(v))
    for it in range(rounds):
        c=px(b.limit(v));C=px(v);P=[[],[],[]];T=[[],[],[]]
        def want(p0,cur,tgt,mirror=True):
            for k,t in enumerate(tgt):
                if t is None:continue
                P[k].append(p0);T[k].append(t-cur[k])
                if mirror and p0[0]>1e-4:P[k].append(p0*[-1,1,1]);T[k].append((t-cur[k])*(-1 if k==0 else 1))
        for i in fix:want(n[i],c[i],c[i],False)
        for i,(H,Dp) in F.get('profile',{}).items():want(n[i],c[i],(0,H,Dp))
        for i,t in F.get('points',{}).items():
            if not isinstance(i,int):k=np.nonzero(hd)[0];i=k[np.argmin(((n[k]-np.array(i))**2).sum(1))] # a place on the neutral head
            want(n[i],c[i],t)
        for H in np.arange(OL[0][0],OL[-1][0]+1,8.):
            k=np.nonzero(zone&(np.abs(c[:,1]-H)<5))[0]
            if len(k):i=k[np.argmax(c[k,0])];want(n[i],c[i],(lay(c[i,1],OL),None,None))
        for H,X in F.get('neck',()):
            k=np.nonzero(b.on(['head','body'])&(n[:,2]<(.617 if H<0 else .65))&(n[:,2]>.55)&(n[:,0]>0)&(n[:,0]<.075)&(n[:,1]>(-1 if H<0 else -.045))&(np.abs(c[:,1]-H)<7))[0]
            if len(k):i=k[np.argmax(c[k,0])];want(n[i],c[i],(X,None,None))
        for p_,(H,Dp) in F.get('throat',{}).items():k=np.nonzero(b.on(['head','body'])&(np.abs(n[:,0])<.004)&(n[:,1]<-.03))[0];i=k[np.argmin(((n[k]-np.array(p_))**2).sum(1))];want(n[i],c[i],(0,H,Dp))
        for H,Dp in F.get('nape',()):
            k=np.nonzero(b.on(['head','body'])&(np.abs(n[:,0])<.02)&(n[:,1]>0)&(np.abs(c[:,1]-H)<14))[0]
            if len(k):i=k[np.argmax(c[k,2])];want(n[i],c[i],(None,None,Dp))
        up,lo=rimpath(b,'L')
        for path,Q in((up,F['upper']),(lo,F['lower'])):
            a,z=n[path[0],0],n[path[-1],0]
            for i in path[::1]:X=Q[0][0]+(Q[-1][0]-Q[0][0])*np.clip((n[i,0]-a)/(z-a),0,1);want(n[i],c[i],(X,lay(X,Q),None))
        e=ec(v);want(ec(n0),px(e[None])[0],F['eye'])
        for k,ax,sg in((0,0,1),(1,2,1),(2,1,1)):
            p=np.array(P[k]);t=np.array(T[k])*U;_,u=np.unique(p.round(5),axis=0,return_index=True);p,t=p[u],t[u];m=len(p);R=np.linalg.norm(p[:,None]-p[None],axis=2)-np.eye(m)*F.get('soft',4e-4);A=np.block([[R,np.ones((m,1)),p],[np.ones((1,m)),np.zeros((1,4))],[p.T,np.zeros((3,4))]]);w=np.linalg.solve(A+np.diag(np.r_[np.zeros(m),np.full(4,-1e-9)]),np.r_[t,0,0,0,0])
            g=np.nonzero(n0[:,2]>.525)[0];d=np.zeros(len(v))
            for j in range(0,len(g),4000):q=g[j:j+4000];d[q]=np.linalg.norm(n0[q][:,None]-p[None],axis=2)@w[:m]+w[m]+n0[q]@w[m+1:]
            d*=ss(.525,.57,n0[:,2]);v[:,ax]+=d
        log('fit',it,'largest move mm',round(float(max(np.abs(np.array(T[k])).max() for k in range(3))*U*1000),2))
    # the ears keep their own shape and move with the skin round them; ear=(width factor, how far they lie back)
    for sg in(1,-1):
        X=n0[:,0]*sg;box=(n0[:,1]>-.074)&(n0[:,1]<-.010)&(n0[:,2]>.655)&(n0[:,2]<.756);x0=np.interp(n0[:,2],(.688,.704),(.0664,.0690));w=ss(x0,x0+np.interp(n0[:,2],(.688,.704),(.0030,.0045)),X)*box*ss(-.074,-.066,n0[:,1])*ss(-.010,-.020,n0[:,1])*ss(.756,.742,n0[:,2])*ss(.655,.667,n0[:,2]);root=np.nonzero((np.abs(n0[:,1]+.045)<.020)&(np.abs(n0[:,2]-.712)<.030)&(X>.064)&(X<.0695))[0];q=v0_+(v[root]-v0_[root]).mean(0);k=F.get('ear',(1,0));c_=q[root].mean(0);q=c_+(q-c_)*[k[0],1,1]+[0,k[1]*U,0];v=v*(1-w[:,None])+q*w[:,None]
    # the lid edges lie on the eyeball
    for sg,x in((1,'L'),(-1,'R')):
        i=np.unique(b.grp['helper-%s-eye'%x.lower()]);cc=(v[i].max(0)+v[i].min(0))/2;R=(v[i].max(0)-v[i].min(0)).mean()/2*F.get('ball',1.05);L=b.limit(v);w=np.zeros((nb,3));rm=b.rim[x];g=b.rings(rm,9)
        for j in rm:q=L[j]-cc;yy=(R*1.03)**2-q[0]**2-q[2]**2;w[j,1]=np.clip(-np.sqrt(max(yy,(R*.45)**2))-q[1],-.012,.012)
        keep=np.ones(nb,bool);keep[(g>0)&(g<=5)]=False;v[:nb]+=b.spread(w,.6,40,keep)
    return v
def human(name='Body',sex=1.,age=25,muscle=.5,weight=.5,height_m=1.8,tall=0.,ideal=.6,race=(1,1,1),targets={},head=1.1,eyes=1.15,lid=.65,aperture=(1.,1.),face=None,fit=None,closed=1.,hands=1.,feet=1.,morph=None,detail=1.,hide=None,scalp=True,skin='#b98463',iris='#5a3418',**look):
    """a dressed-ready body, see HOW TO USE at the top of this file"""
    b=base();h=Human();h.name=name;v=b.V.copy();h.look=dict(skin=skin,iris=iris,fitted=bool(fit),**look)
    for p,k in macro(sex,age,muscle,weight,tall,ideal,race):v+=target(p)*k
    W=rawweights();ours={}
    for k,w in W.items():g=GROUP.get(k,'Head');ours[g]=ours.get(g,0)+w
    if face is not None and face!=sex: # a softer (or harder) face on the same body: the head of another mix, set on this neck
        u=b.V.copy()
        for p,k in macro(face,age,.5,.45,tall,ideal,race):u+=target(p)*k
        w=np.clip(ours['Head'],0,1);w=np.where(b.V[:,2]>.70,1,w);e=u-v;v=v+(e-e[b.Ji['head']].mean(0))*w[:,None]
    for p,k in targets.items(): # 'nose/nose-width1-decr' or 'eyes/*-eye-scale-incr' for both sides
        for q in([p.replace('*','l'),p.replace('*','r')] if '*' in p else [p]):v+=target(q)*k
    n0=b.V
    if fit:v=fitface(b,v,fit)
    # ---- larger head, eyes, hands: soft growth round a centre, nothing tears
    jm=lambda k:v[b.Ji[k]].mean(0);hw=np.clip(ours['Head'],0,1);hw=np.where(n0[:,2]>.70,1,hw);pv=jm('head')*[0,.6,0]+[0,0,jm('neck')[2]*.45+jm('head')[2]*.55];grow=lambda s,c,w:c+(v-c)*(1+(s-1)*w[:,None]);v=grow(head,pv,hw)
    ec={};calm=v.copy()
    for x in 'lr':
        i=np.unique(b.grp['helper-%s-eye'%x]);c=(v[i].max(0)+v[i].min(0))/2;R=(v[i].max(0)-v[i].min(0)).mean()/2;d=np.linalg.norm((v-c)*[1,.75,1.1],axis=1)/R;w=1-ss(1.2,4.0,d);back=np.array([0,(eyes-1)*R*.80,0]);old=v.copy();v=grow(eyes,c,w)+back*w[:,None];ec[x]=(c+back,R*eyes) # a larger eye sits deeper
        t=BVHTree.FromPolygons([tuple(q) for q in old[:b.nb]],[tuple(int(i) for i in q) for q in b.B[b.isl=='head']]);sn=np.nonzero(np.r_[b.on(['head']),np.zeros(len(v)-b.nb,bool)]&(w>1e-4)&(d>1.35))[0];k=ss(1.35,3.1,d[sn])[:,None];v[sn]=v[sn]*(1-k)+np.array([t.find_nearest(Vector(v[i]))[0] for i in sn])*k # and the skin around it slides over the old face without a bulge
    if tuple(aperture)!=(1.,1.): # a longer, taller opening between the lids; the ball keeps its size
        for x in 'lr':
            c,R=ec[x];on=np.r_[b.on(['head','sockL','sockR']),np.zeros(len(v)-b.nb,bool)]&(np.sign(v[:,0])==np.sign(c[0]));d=np.linalg.norm((v-c)*[.85,.6,1.2],axis=1)/R;w=(1-ss(.8,2.6,d))*on;v=v+(v-c)*np.array([aperture[0]-1,0,aperture[1]-1])*w[:,None]
            q=v[min(b.rim[x.upper()],key=lambda i:abs(n0[i,0]))];w=np.exp(-(np.linalg.norm(v-q,axis=1)/(.38*R))**2)*on;v=v+np.array([-np.sign(c[0])*.24*R,0,-.05*R])*w[:,None] # the inner corner runs to a point
    if eyes!=1 or tuple(aperture)!=(1.,1.): # the skin round the sockets takes the change softly, without a rim
        g=np.minimum(b.rings(b.rim['L'],12),b.rings(b.rim['R'],12));v[:b.nb]=calm[:b.nb]+b.spread(v[:b.nb]-calm[:b.nb],.55,14,~b.on(['head'])|(g<=5))
    if closed: # at rest the lips touch
        m=np.r_[np.where(b.on(['head','mouth'])&(n0[:b.nb,1]<-.09)&(n0[:b.nb,2]>.64)&(n0[:b.nb,2]<.685),b.rings(b.lip,7),9),np.full(len(v)-b.nb,9)];l=np.r_[b.limit(n0),n0[b.nb:]];w=(1-ss(1.5,6.5,m))*(1-ss(.019,.025,np.abs(n0[:,0])))*closed;v=v+w[:,None]*np.where((l[:,2]<.6609)[:,None],[0,-.0011,.0011],[0,.0002,-.0006])
    if lid!=1:
        for x,k in(('l','L'),('r','R')):c,R=ec[x];rg=np.full(len(v),9);rg[:b.nb]=b.rings(b.rim[k],9);t=1+(lid-1)*ss(8,3.5,rg);d=v-c;l=np.linalg.norm(d,axis=1);on=np.zeros(len(v),bool);on[:b.nb]=b.on(['head']);on&=(rg<9)&(l>R);v[on]=c+d[on]/l[on][:,None]*(R+(l[on]-R)*t[on])[:,None]
    if morph is not None:v=morph(v,n0) # a character's own changes, neutral points n0 say where on the body each point sits
    for f,k in(('hand',hands),('foot',feet)):
        if k!=1:
            for x,s in(('l','Left'),('r','Right')):w=sum(a for n,a in ours.items() if n.startswith(s) and any(t in n for t in(('Hand','Metacarpal','Proximal','Intermediate','Distal') if f=='hand' else('Foot','Toes'))));v=grow(k,jm(x+('-hand' if f=='hand' else '-ankle')),w)
    v,J=pose(v,W);body=v[:b.nb];z0=body[:,2].min();s=height_m/(b.limit(v)[:,2].max()-z0);fit=lambda p:(np.asarray(p,float)-[0,0,z0])*s;v=fit(v);h.k=height_m/1.8;C0_=fit(ec['l'][0])[2]
    h.scale=s;h.head=head;h.V=v;h.P=b.limit(v);h.chin=(h.P[780][2],(C0_-h.P[780][2])/222,h.P[7782][1]);h.W={k:a[:b.nb] for k,a in ours.items()};h.n0=b.limit(b.V);C0,R=ec['l'];C0=fit(C0)
    dirs=('aF','aS','pN');j={k:(J[k] if k in dirs else [[fit(q) for q in f] for f in J[k]] if k=='fingers' else [fit(q) for q in J[k]] if k=='thumb' else fit(J[k])) for k in J};top=h.P[:,2].max()
    kn=np.mean([f[1] for f in j['fingers'][:3]],0);L=np.linalg.norm(kn-j['WR']);nk=j['neck'];hd=j['head']
    h.J=dict(spine=[j['pelvis']*[0,1,1],j['s4']*[0,1,1],j['s2']*[0,1,1],j['s1']*[0,1,1],nk*[0,1,1],hd*[0,1,1],[0,hd[1]*.5+h.P[h.P[:,2]>top-.02*s][:,1].mean()*.5,top]],CL=j['CL'],SH=j['SH'],EL=j['EL'],WR=j['WR'],HP=j['HP'],KN=j['KN'],AN=j['AN'],ball=np.r_[j['ball'][:2],max(j['ball'][2],.012*s)],toeEnd=np.r_[j['toeEnd'][:2],max(j['toeEnd'][2],.009*s)],aF=j['aF'],aS=j['aS'],pN=j['pN'],fingers=j['fingers'],thumb=j['thumb'],palm=j['WR']+j['aF']*L*.70+j['pN']*L*.235,EYE=C0,ER=float(R*s))
    h.J={k:(np.asarray(a,float).tolist() if k!='ER' else a) for k,a in h.J.items()};log(name,'height %.3f eye %.4f hand %.3f'%(top,h.J['ER'],L))
    gf=lambda x:1+(eyes-1)*(1-ss(1.2,4.0,np.linalg.norm((V0-ec[x][0])*[1,.75,1.1],axis=1)/(ec[x][1]/eyes)));V0=h.V/s+[0,0,z0];h.fac=s*(1+(head-1)*hw)*gf('l')*gf('r');h.race=np.array(race,float)/sum(race);h.sex=sex;h.make(detail,hide,scalp);return h
# ================================================================ face shapes
def units(h,**amount):
    """sum of expression units as a shift per skin point (limit surface, this character's size). names: eye_left_closure=1 .."""
    d=np.zeros_like(h.V)
    for n,a in amount.items():
        for r,c in zip(RACE,h.race):d+=target('expression/units/%s/%s'%(r,n.replace('_','-')))*a*c
    return d*h.fac[:,None]
def units_of(h,p):
    """points as (X from the middle, H above the chin, D backwards from the eye corner), the frame of the face sheets"""
    c=h.chin;return np.c_[p[:,0]/c[1],(p[:,2]-c[0])/c[1],(p[:,1]-c[2])/c[1]]
# form of a young athletic man, in sheet units (1 = about .57 mm). lines: raised (+) or sunk (-) along a path, spots: round forms (centre, radii, height)
FORM=dict(lines=[
  (9,9.5,[(106,112,196),(94,62,168),(72,5,132),(44,-60,106),(24,-112,97),(13,-146,94)]),   # neck muscle from behind the ear to the pit
  (4.5,9,[(74,0,140),(62,-60,128),(56,-105,118),(52,-138,112)]),                              # its second head, to the collar bone
  (7,8.5,[(17,-152,92),(48,-150,100),(86,-141,112),(128,-128,130),(170,-114,150),(215,-104,176),(262,-96,205)]), # collar bone
  (4,16,[(110,70,222),(116,10,214),(132,-30,212),(168,-58,208),(220,-80,206)]),               # edge of the trapezius
  (-2.2,13,[(212,-128,150),(204,-170,135),(196,-215,130),(196,-255,135)]),                       # between shoulder and chest
  (-3.5,9,[(0,-170,85),(0,-230,72),(0,-300,62),(0,-360,60)]),
  (2.5,5,[(80,43,104),(101,70,125),(114,98,139),(112,96,142)]),                              # edge of the jaw
  (-3.,8,[(66,14,80),(88,34,122),(100,56,146)])],                               # and the hollow below it
 spots=[((0,-26,62),(10,14,30),3.6),((0,-52,72),(10,9,30),2.),((0,-140,93),(12,13,30),-8.),((94,-104,140),(32,17,40),-8.),((100,-45,170),(18,30,40),-4.),
  ((112,-262,90),(75,52,90),9.),((255,-165,185),(42,60,80),5.),
  ((92,176,20),(24,13,45),3.2),((88,118,30),(20,28,45),-3.8),((108,64,118),(20,18,40),2.2),((0,30,-52),(24,14,30),1.6),((30,24,-40),(12,12,30),1.2),((60,247,-40),(38,8,30),1.6),((0,250,-72),(16,10,20),1.),((104,262,20),(16,26,40),-2.2),
  ((20,56,-45),(16,7,25),-1.6),((0,54,-48),(18,6,20),-2.)])
# the same for a slim woman or a boy: no Adam's apple, finer neck muscles and collar bones, soft jaw. Use forms=FORM_SOFT with the neck of PORTRAIT_SOFT
FORM_SOFT=dict(lines=[(a*k,w,p) for (a,w,p),k in zip(FORM['lines'],(.50,.4,.72,.4,.3,.5,.3,.5))],spots=[(c,r,a*k) for (c,r,a),k in zip(FORM['spots'],(0,0,.75,.7,.5,.0,.4,.7,.6,.3,.5,.4,0,0,.6,.6,.7))])
def fitform(h,F):
    """the lines and spots below the chin, moved to where this body has its shoulders and chest"""
    b=base();px=units_of(h,h.P);k=b.on(['head','body'])&(h.n0[:,2]<.63)&(h.n0[:,2]>.35);t=px[k&(np.abs(np.abs(px[:,0])-220)<14)][:,1].max()+78;sx=h.J['SH'][0]/h.chin[1]/442.;log('form: shoulders %.0f lower, width %.2f'%(-t,sx));bv=BVHTree.FromPolygons([tuple(q) for q in px],[tuple(int(i) for i in f) for f in b.B[np.isin(b.isl,['body','head'])]])
    def mv(q):
        q=np.array(q,float)
        if q[1]>=0:return q
        q=q*[1+(sx-1)*ss(30,200,q[0]),1,1]+[0,t*ss(0,-100,q[1]),0];return np.array(bv.find_nearest(Vector(q))[0])
    return dict(lines=[(a,w,[mv(q) for q in p]) for a,w,p in F['lines']],spots=[(mv(c),r,a) for c,r,a in F['spots']])
def form(px,F=FORM):
    """height of muscles, bones and face planes at the points px (see units_of), same units"""
    m=mirrored(px);o=np.zeros(len(m));on=np.nonzero((m[:,1]>-420)&(m[:,1]<330)&(m[:,0]<330)&(m[:,2]<260))[0];q=m[on];v=np.zeros(len(on))
    for a,w,path in F['lines']:
        P=resample(np.array(path,float),70);d2=((q[:,None]-P[None])**2).sum(2);i=d2.argmin(1);t=i/69.;v+=a*np.exp(-d2[np.arange(len(q)),i]/w**2)*ss(-.02,.12,t)*ss(1.02,.86,t) if len(q) else 0
    for c,r_,a in F['spots']:v+=a*np.exp(-(((q-np.array(c,float))/np.array(r_,float))**2).sum(1))
    o[on]=v;return o
def flatface(h,p,q):
    """skin points in the measuring frame of fitface, written like neutral ones: x, neutral y, .617+H*.0005. For marks that must sit where the drawing has them"""
    c,U=h.chin[:2];return np.c_[p[:,0]/U*.0005,q[:,1],.617+(p[:,2]-c)/U*.0005]
def rimpath(b,x):
    """the lid edge as (upper points, lower points), both from the inner to the outer corner"""
    r=set(b.rim[x].tolist());nx={i:[] for i in r}
    fs=b.B[b.isl=='sock'+x]
    for i,j in np.concatenate([fs[:,[k,(k+1)%4]] for k in range(4)]):
        if i in r and j in r and j not in nx[i]:nx[i].append(j)
    for i in r:
        for j in nx[i]:
            if i not in nx[j]:nx[j].append(i)
    q=np.abs(b.V[:,0]);a=min(r,key=lambda i:q[i]);z=max(r,key=lambda i:q[i]);out=[]
    for s in nx[a]:
        p=[a,s]
        while p[-1]!=z:p.append(next(k for k in nx[p[-1]] if k!=p[-2]))
        out.append(p)
    out.sort(key=lambda p:-b.V[p][:,2].mean());return out
def ringpath(b,x,path,n):
    """the line n edges further out on the face than the lid edge: 2 or 3 is where the lashes grow"""
    rg=b.rings(b.rim[x],n+1);k=b.on(['head']);nb={}
    for i,j in b.E:
        if k[i] and k[j]:nb.setdefault(i,[]).append(j);nb.setdefault(j,[]).append(i)
    out=[]
    for i in path:
        for r in range(1,n+1):
            q=[j for j in nb[i] if rg[j]==r]
            if q:i=min(q,key=lambda j:abs(b.V[j,0]-b.V[i,0])+.3*np.linalg.norm(b.V[j]-b.V[i]))
        if not out or i!=out[-1]:out.append(i)
    return out
def eyezone(b):
    """per skin point: how many edges from the nearest lid edge (0 to 9), and 1 on upper lids, 0 on lower ones"""
    r=np.full(b.nb,9.);u=np.zeros(b.nb)
    for x in 'LR':
        up,lo=rimpath(b,x);R=b.rings(b.rim[x],8);a=b.rings(up[1:-1],10);l=b.rings(lo[1:-1],10);k=R<9;r[k]=R[k];u[k]=np.where(a[k]<l[k],1,np.where(a[k]==l[k],.5,0))
    return r,u
def make_shapes(h):
    b=base();P=h.P;nb=b.nb;lim=lambda d:b.limit(h.V+d)-P;h.D={};h.DV={};C=np.array(h.J['EYE']);R=h.J['ER'];S=h.k*h.head
    fade=ss(.622,.640,h.n0[:,2]+.35*np.clip(-h.n0[:,1]-.02,0,.1)) # nothing moves where the head meets the neck
    fade=np.where(h.n0[:,1]>.02,0,fade);cut=np.nonzero(b.on(['head'])&b.on(['body']))[0];ring=b.rings(cut,4);fade=fade*np.clip(ring/4,0,1)
    U={'BlinkLeft':dict(eye_left_closure=1.),'BlinkRight':dict(eye_right_closure=1.),
     'EyesWide':dict(eye_left_opened_up=1.,eye_right_opened_up=1.,eyebrows_left_up=.25,eyebrows_right_up=.25),
     'MouthOpen':dict(mouth_open=.50,mouth_part_later=.35,mouth_retraction=.25),'MouthO':dict(mouth_open=.30,mouth_pursing=.75,mouth_protusion=.35),
     'Smile':dict(mouth_corner_puller=.62,mouth_upward_retraction=.10,eye_left_slit=.16,eye_right_slit=.16),
     'Sad':dict(mouth_depression=.75,eyebrows_left_inner_up=1.,eyebrows_right_inner_up=1.,eye_left_closure=.12,eye_right_closure=.12),
     'BrowUp':dict(eyebrows_left_up=1.,eyebrows_right_up=1.),
     'Angry':dict(eyebrows_left_down=1.45,eyebrows_right_down=1.45,nose_left_elevation=.55,nose_right_elevation=.55,mouth_compression=.45,mouth_depression=.45,eye_left_slit=.35,eye_right_slit=.35)}
    for n,u in U.items():
        d=units(h,**u);h.DV[n]=d;h.D[n]=lim(d)*fade[:,None]
    h.lids={}
    for x,sg in(('L',1),('R',-1)):
        up,lo=rimpath(b,x);c=C*[sg,1,1];h.lids[x]=(up,lo,c);rg=b.rings(b.rim[x],9);skin=b.on(['head'])&(rg<=8);sock=b.on(['sock'+x])
        d=h.D['Blink'+('Left' if x=='L' else 'Right')];ax=lambda i:np.abs(P[i,0]);zu=lambda q:np.interp(q,ax(up),P[up,2]);zl=lambda q:np.interp(q,ax(lo),P[lo,2]);fix=np.zeros_like(P);ends={up[0],up[-1]}
        for path,rr,dz in((up,1.05,-.0003*S),(lo,1.032,.0002*S)):
            for i in path:
                if i in ends:fix[i]=-d[i];continue
                q=ax(i);a=min(1,min(q-ax(up[0]),ax(up[-1])-q)/(.004*S));z=zl(q)+.10*(zu(q)-zl(q))+dz*a;dx=P[i,0]-c[0];r=R*rr;yy=r*r-dx*dx-(z-c[2])**2;y=c[1]-np.sqrt(yy) if yy>0 else P[i,1];fix[i]=[0,min(y,P[i,1]+.001*S)-(P+d)[i,1],z-(P+d)[i,2]]
        rimv=b.rim[x];w=fix.copy();hold=np.ones(nb,bool);hold[(rg>0)&(rg<=6)&(skin|sock)]=False;w=b.spread(w,.6,40,hold);d+=w
        def out(d,t,m): # keep the lids outside the ball at share t of the shape
            q=P+d*t-c;l=np.linalg.norm(q,axis=1);k=skin&(rg<=5)&(l<R*m);d[k]+=q[k]/l[k][:,None]*(R*m-l[k])[:,None]/t;return int(k.sum())
        a=[out(d,1,1.03),out(d,.5,1.012),out(d,.25,1.008),out(d,.75,1.02)];log('lid',x,'points pushed out',a)
        if h.look.get('fitted'):h.D['Angry']=h.D['Angry']+gauss(mirrored(h.n0),(.047,-.115,.748),(.017,.05,.010))[:,None]*np.array([0,0,-.0042*h.k]) # the whole brow comes down, its outer end does not arch
        for n,m in(('EyesWide',1.02),('Smile',1.012),('Sad',1.012),('Angry',1.012)):out(h.D[n],1,m)
    for n in h.D:assert np.isfinite(h.D[n]).all(),n
# ================================================================ colours and fine shapes of the skin
def finger_spots(b,far):
    """places on the neutral hands and feet: (centres, radii, amount)"""
    o=[]
    for f in range(1,6):
        for k,(r,a) in enumerate(((.011,.8),(.0085,.8),(.007,.6),(.0085,.7)),1):o.append((b.V[b.Ji['l-finger-%d-%d'%(f,k)]].mean(0),r,a))
    for f in range(1,6):
        for k in((1,3) if f==1 else(1,2,4)):o.append((b.V[b.Ji['l-toe-%d-%d'%(f,k)]].mean(0),.010,.6))
    return o
def linedist(p,path):
    """distance of points to a line of points"""
    kd=KDTree(len(path));[kd.insert(q,i) for i,q in enumerate(path)];kd.balance();return np.array([kd.find(q)[2] for q in p])
def skin_look(h,p,n,q,qn,uv,reg,ring,upper):
    """colour (N x 3) and height (N, metres) of the detailed skin. q, qn: the same points and directions on the neutral body, uv: their place on the base map, reg: 1 inside the mouth, ring, upper: see eyezone"""
    b=base();L=h.look;m=mirrored(q);c0=hexc(L['skin']);warm=hexc(L['warm']) if 'warm' in L else np.clip(c0*[1.28,.70,.66],0,1);deep=hexc(L['deep']) if 'deep' in L else c0*[.62,.52,.50];lite=hexc(L['light']) if 'light' in L else c0+(1-c0)*.16
    P=lambda n_:DATA+'/textures/mpfb_%s.jpg'%n_;lips=ss(.12,.88,picture(P('lips'),uv))*L.get('lip_strength',.8);nail=np.maximum(picture(P('fingernails'),uv),picture(P('toenails'),uv));nail=ss(.4,.6,nail);aur=ss(.3,.8,picture(P('aureolae'),uv));blush=L.get('blush',1.)
    c=np.broadcast_to(c0,(len(p),3)).copy();g=lambda c_,r:gauss(m,c_,r)
    fq=flatface(h,p,q) if h.look.get('fitted') else q;hd=q[:,2]>.60;c=mix(c,lite,(.55*g((0,-.15,.79),(.05,.05,.03))+.45*g((.045,-.12,.705),(.018,.04,.012))+.5*g((0,-.16,.715),(.006,.03,.02))+.35*g((0,-.15,.622),(.018,.03,.012)))*hd)
    front=ss(.2,-.4,qn[:,1])*(q[:,2]<.56)*(q[:,2]>0);c=mix(c,lite,.28*front*gauss(q,(0,-.1,.32),(.10,.2,.25)))
    w=.62*g((.046,-.12,.690),(.021,.05,.017))+.55*g((0,-.167,.690),(.013,.02,.011))+.30*g((0,-.15,.625),(.016,.03,.010))+.65*g((.085,.0,.705),(.018,.03,.032))+.30*g((.033,-.137,.741),(.016,.02,.007))
    for ce,r,a in finger_spots(b,None):w=w+.55*a*gauss(m,ce,(r,r,r))
    kn=b.V[b.Ji['l-knee']].mean(0);el=b.V[b.Ji['l-elbow']].mean(0);w=w+.45*gauss(m,kn+[0,-.05,0],(.045,.05,.045))+.5*gauss(m,el+[.02,.04,0],(.035,.04,.035))+.25*gauss(m,(.16,.0,.56),(.05,.06,.04));c=mix(c,warm,np.clip(w*.75*blush,0,.8))
    palm=ss(.1,.6,-(qn@np.array([.6,-.35,.7]))*np.where(q[:,0]>0,1,0)-(qn@np.array([-.6,-.35,.7]))*np.where(q[:,0]<=0,1,0))*ss(.36,.40,m[:,0]);sole=ss(-.5,-.8,qn[:,2])*(q[:,2]<-.77);c=mix(c,mix(lite,warm,np.full(1,.3))[0],.5*np.maximum(palm,sole))
    ct=L.get('contour',0.)
    if ct: # painted depth, as in the drawing: hollow of the cheek, sides of the nose, temples, under the lip and the jaw, nostrils
        dk=.55*g((.058,-.085,.668),(.010,.04,.022))+.50*g((.0125,-.147,.712),(.0045,.02,.018))+.45*g((.0,-.15,.6475),(.016,.02,.0032))+.40*g((.062,-.08,.765),(.010,.04,.022))+.45*g((.017,-.14,.7395),(.007,.02,.007))+.62*g((.0205,-.146,.690),(.0030,.02,.008))+.70*g((.0258,-.137,.6615),(.0032,.02,.0028))+.35*g((.0,-.156,.6745),(.0035,.02,.005))+.36*ss(.622,.606,q[:,2])*ss(.0,-.05,q[:,1])*ss(.55,.61,q[:,2]);c=mix(c,warm,np.clip(ct*(.22*g((.066,-.070,.690),(.011,.035,.040))+.30*g((.050,-.095,.655),(.014,.03,.016))),0,1));c=mix(c,deep,np.clip(dk*ct,0,.8));no=np.exp(-((np.abs(fq[:,0])-.0100)/.0040)**2-((fq[:,2]-.6855-.10*(np.abs(fq[:,0])-.0100))/.0017)**2)*(q[:,1]<-.14)*(q[:,2]<.692);c=mix(c,hexc('#201b22'),np.clip(no*1.15*ct,0,.92))
        c=mix(c,lite,np.clip(.6*g((0,-.16,.715),(.0024,.03,.018))+.5*g((0,-.16,.692),(.0032,.02,.0032))+.5*g((.040,-.13,.7075),(.012,.03,.007))+.45*g((0,-.16,.692),(.004,.02,.004)),0,1)*ct)
    if ct and L.get('form'):
        px=units_of(h,p);sh=hexc(L.get('shade','#5b5966'))*.62;X_=np.abs(px[:,0]);under=ss(14,-4,px[:,1]-np.maximum(X_-45,0)*.75)*ss(-105,-25,px[:,1])*ss(215,120,px[:,2]);c=mix(c,sh,np.clip(.30*under+.12*ss(12,-10,px[:,1])*ss(-190,-120,px[:,1])*ss(240,150,px[:,2])*ss(150,95,X_),0,.7)*min(ct,1))
        f_=form(px,h.forms);c=mix(c,sh,np.clip(-f_/9,0,.40)*ss(0,-10,px[:,1])*ss(-190,-165,px[:,1]));c=mix(c,lite,np.clip(f_/16,0,.35)*ss(0,-10,px[:,1])*ss(-190,-165,px[:,1]))
    # eyes: soft darker lids, dark lash line
    rl=b.limit(b.V);face=np.nonzero(hd&(q[:,1]<-.10)&(q[:,2]>.70)&(q[:,2]<.76))[0]
    lid=g((.032,-.137,.7375),(.0165,.02,.0055));c=mix(c,deep,np.clip(.42*lid+.20*g((.029,-.137,.7185),(.012,.02,.0035))+.10*g((.0,-.14,.735),(.012,.03,.01)),0,1)*L.get('lidshade',1.))
    edge=ss(4.0,2.9,ring);c=mix(c,mix(warm,(.9,.75,.7),np.full(1,.25))[0],edge*(1-upper)*ss(2.4,1.4,ring)*.28);kj=L.get('kajal',.85);wing=ss(.020,.030,m[:,0]);c=mix(c,hexc(L.get('lash','#170d0c')),np.clip(kj*(edge*upper*(.85+.25*wing)+.55*np.exp(-((ring-2.6)/.8)**2)*(1-upper)*(.35+.65*wing)),0,1))
    # lips, mouth, nails, beard, hair shadow
    lc=hexc(L['lips']) if 'lips' in L else np.clip(c0*[1.05,.52,.52],0,1);lt=mix(lc*.82,np.clip(lc*1.36+.02,0,1),ss(.6605,.6540,q[:,2]));seam=np.exp(-((q[:,2]-np.interp(m[:,0],(0,.005,.012,.02,.0247),(.6633,.6630,.6618,.6622,.6615)))/.0011)**2)*(q[:,1]<-.13)*(m[:,0]<.026);c=c*(1-lips[:,None])+lt*lips[:,None];c=mix(c,lc*(.22 if L.get('contour') else .35),(.8 if L.get('contour') else .5)*seam);c=mix(c,hexc('#4a1518'),reg*.85)
    br=L.get('beard',0.)
    if br:bm=np.maximum(ss(.700,.672,q[:,2])*ss(.60,.615,q[:,2]),0)*ss(-.02,-.05,q[:,1])*(1-lips);bm=np.maximum(bm*(1-.75*g((.03,-.14,.68),(.018,.05,.012))),ss(.60,.63,q[:,2])*ss(.665,.655,q[:,2])*ss(.0,-.02,q[:,1])*.8)*(1-lips);c=mix(c,hexc(L.get('beard_colour','#3a3030')),.42*br*bm)
    c=mix(c,hexc(L['nails']) if 'nails' in L else np.clip(c0*.5+warm*.35+.12,0,1),nail*.8);c=mix(c,hexc(L['aureola']) if 'aureola' in L else c0*[.72,.55,.52],aur*.8*(q[:,2]<.55))
    # height
    k=h.k;H=np.zeros(len(p));H-=.00006*lips*(.5+.5*np.sin(q[:,0]*2600+2*np.sin(q[:,0]*700)))*(1-seam)+.0004*seam;H+=nail*.0006;
    cr=np.zeros(len(p))
    for x in 'LR': # the fold of the upper lid
        a,_=rimpath(b,x);A=rl[a];t=np.linspace(0,1,len(A));F=A+np.c_[0*t,.001+0*t,.0016+.0036*np.sin(np.pi*np.clip(t*.92+.05,0,1))**.7];cr[face]=np.maximum(cr[face],np.exp(-(linedist(q[face],resample(F,160))/.0011)**2))
        t=np.linspace(0,1,40)[:,None];W_=A[-1]+[-.0030*np.sign(A[-1,0]),0,.0006]+t*[.0070*np.sign(A[-1,0]),0,.0020]+t*t*[0,0,.0008];d=np.hypot(q[face,0][:,None]-W_[None,:,0],q[face,2][:,None]-W_[None,:,2]);i=d.argmin(1);c[face]=mix(c[face],hexc(L.get('lash','#170d0c')),(1-ss(.5,1.1,d[np.arange(len(face)),i]/(.00115*(1.08-t[i,0]))))*kj*.9) # the lash line runs on a little past the corner
    H-=.0008*cr*L.get('fold',1.);c=mix(c,deep*(.45 if ct else 1),(.95 if ct else .40)*cr*L.get('fold',1.))
    for f in range(2,6): # creases over the finger joints
        for j_ in(2,3):
            ce=b.V[b.Ji['l-finger-%d-%d'%(f,j_)]].mean(0);ax=unit(b.V[b.Ji['l-finger-%d-%d'%(f,j_+1)]].mean(0)-ce);u=(m-ce)@ax;w=gauss(m,ce,(.009,.009,.009));H-=.00022*w*(.5+.5*np.cos(u*2*np.pi/.0021))
    if 'paint' in L:c=np.asarray(L['paint'](c,q,qn,p,n),float)
    if 'relief' in L:H=H+np.asarray(L['relief'](q,qn,p,n),float)/k
    return np.clip(c,0,1),H*k
def hairline(q,front=.796):
    """on the neutral head: metres above (+) or below (-) the hair line: a soft peak in the middle, covered temples, a little hair in front of the ears"""
    a=np.degrees(np.arctan2(np.abs(q[:,0]),-(q[:,1]+.055)));k=np.interp(a,(0,7,18,30,42,54,64,74,82,88,96,104,112,122,135,155,180),np.array((-.0075,-.0030,.0040,.0045,-.001,-.013,-.028,-.050,-.076,-.090,-.092,-.092,-.066,-.066,-.105,-.140,-.150))+front);return q[:,2]-k
def strandlines(q,knot=(0,.02,.850)):
    """-1..1: fine lines that run from the hair line to the crown"""
    d=q-np.array(knot);a=np.arctan2(d[:,0],-d[:,1]);r=np.linalg.norm(d,axis=1);a=a+.03*np.sin(r*60+a*4);return (np.sin(a*61+2*np.sin(a*9))+.8*np.sin(a*137+3*np.sin(a*13)+r*25)+.6*np.sin(a*283+r*60))/2.4
def earzone(q):
    """1 on the ears of the neutral head, 0 on the scalp beside them: no hair there"""
    return ss(.0700,.0735,np.abs(q[:,0]))*ss(-.067,-.061,q[:,1])*ss(-.022,-.029,q[:,1])*ss(.674,.680,q[:,2])*ss(.741,.735,q[:,2])
# ================================================================ eyes, teeth, lashes, brows
def pores(o,much=1.):
    """fine pores in the skin material, for close pictures and for the baked normal map; much: human(pores=..)"""
    t=o.data.materials[0].node_tree
    if t.get('pores') or not much:return
    t['pores']=1;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBump');l=b.inputs['Height'].links[0];old=l.from_socket;k=next(n for n in t.nodes if n.bl_idname=='ShaderNodeTexCoord');s=next(n for n in t.nodes if n.bl_idname=='ShaderNodeTexNoise').inputs['Scale'].default_value/420.
    w=t.nodes.new('ShaderNodeTexVoronoi');w.inputs['Scale'].default_value=820*s;t.links.new(k.outputs['Object'],w.inputs['Vector']);r=t.nodes.new('ShaderNodeMapRange');r.inputs['From Min'].default_value=.05;r.inputs['From Max'].default_value=.42;t.links.new(w.outputs[0],r.inputs['Value'])
    a=t.nodes.new('ShaderNodeMath');a.operation='MULTIPLY_ADD';a.inputs[1].default_value=.8;t.links.new(r.outputs[0],a.inputs[0]);t.links.new(old,a.inputs[2]);t.links.new(a.outputs[0],b.inputs['Height']);b.inputs['Strength'].default_value=.26*much;b.inputs['Distance'].default_value*=.8
def eye_part(name,h,seg,rings,bulge):
    """front of both eyeballs, looking along -Y, with a round map: middle of the pupil in the middle"""
    V=[];F=[];U=[];T=np.radians(104);E=np.array(h.J['EYE']);R=h.J['ER']*.997
    for sg in(1,-1):
        o=len(V);c=E*[sg,1,1];V.append(c+[0,-R*(1+bulge),0]);U.append((.5,.5))
        for i in range(1,rings+1):
            t=T*(i/rings)**1.15;r=R*(1+bulge*np.exp(-(t/.42)**4))
            for k in range(seg):a=2*np.pi*k/seg;V.append(c+[r*np.sin(t)*np.cos(a),-r*np.cos(t),r*np.sin(t)*np.sin(a)]);U.append((.5+.5*t/T*np.cos(a),.5+.5*t/T*np.sin(a)))
        for k in range(seg):F.append((o,o+1+(k+1)%seg,o+1+k)[::-1])
        for i in range(rings-1):
            for k in range(seg):p=o+1+i*seg;F.append((p+k,p+(k+1)%seg,p+seg+(k+1)%seg,p+seg+k)[::-1])
    f=np.array([len(x) for x in F]);o=mesh(name,V,[x[::-1] for x in F]);U=np.array(U);off=(np.arange(len(V))>=len(V)//2)*1.05;l=o.data.uv_layers.new(name='UVMap').data;lv=np.array([q.vertex_index for q in o.data.loops]);l.foreach_set('uv',np.c_[U[:,0]+off,U[:,1]][lv].ravel());return o
def eye_paint(h):
    L=h.look;E=np.array(h.J['EYE']);I=hexc(L['iris']);W=hexc(L.get('white','#f3efe8'));big=L.get('iris_size',.58);rng=np.random.default_rng(3);ph=rng.uniform(0,6.28,24);am=rng.uniform(.3,1,24)
    def f(p,n):
        s=np.where(p[:,0]>0,1,-1);d=p-np.c_[E[0]*s,0*s+E[1],0*s+E[2]];d=unit(d);t=np.arccos(np.clip(-d[:,1],-1,1));a=np.arctan2(d[:,2],d[:,0]);T=np.arcsin(big);r=t/T
        fib=sum(am[i]*np.sin(a*(9+i*3)+ph[i]+2*np.sin(r*3+i)) for i in range(24))/24;k=1+.9*fib*ss(.35,.6,r);light=.70+1.05*ss(.7,-1,np.sin(a))*ss(.30,.75,r)*(1-ss(.86,1,r))+.35*np.exp(-((r-.52)/.10)**2)
        c=np.clip(I*k[:,None]*light[:,None],0,1);c=mix(c,I*.10,ss(.80,1.0,r)*.9);c=mix(c,(.004,.003,.004),1-ss(.40,.46,r));w=mix(W,W*[.95,.76,.72],.6*ss(2.0,3.1,r)+.25*ss(.5,1,np.cos(a)*-s)*ss(1.5,2.4,r));w=w*(1-.22*ss(.2,1,np.sin(a))*ss(.9,2,r))[:,None];c=mix(c,w,ss(.97,1.05,r))
        if L.get('spark',1):
            for x,z,q,g in((-.34,.20,.17,1.),(.36,-.34,.08,.35)):e=np.hypot(d[:,0]/np.sin(T)-x,d[:,2]/np.sin(T)-z);c=mix(c,(1,1,1),(1-ss(q*.75,q*1.1,e))*.95*g*L.get('spark',1))
        return c
    return f
ARC=dict(up=([(0,-.1511,.6791),(.0078,-.1508,.6792),(.0161,-.1454,.6801),(.021,-.137,.6811),(.0248,-.129,.6822),(.0282,-.1199,.6827)],[(0,-.1468,.6606),(.0089,-.1464,.661),(.0174,-.1412,.6624),(.0221,-.1342,.6642),(.0254,-.126,.6657),(.0284,-.1173,.6677)]),
 lo=([(0,-.1427,.6419),(.0097,-.1424,.6428),(.019,-.1377,.645),(.0235,-.1311,.6475),(.0264,-.1228,.6502),(.0287,-.1141,.6532)],[(0,-.1452,.6596),(.0091,-.1448,.6599),(.0177,-.1400,.6613),(.0222,-.1328,.6631),(.0256,-.1246,.6649),(.0284,-.1157,.6665)]))
WIDE=dict(up=(1.25,1.,1.05,.95,.95,1.3,1.3),lo=(.80,.86,1.,.98,1.,1.4,1.4))
def teeth(h,which,nu,nv,fine):
    """one row of teeth with its gum. fine: every tooth shaped"""
    b=base();ix=np.unique(b.grp['helper-%s-teeth'%('upper' if which=='up' else 'lower')]);A=np.c_[b.V[ix],np.ones(len(ix))];M=np.linalg.lstsq(A,h.V[ix],rcond=None)[0];rows=[]
    for r in ARC[which]:r=np.array(r,float);r=np.r_[(r*[-1,1,1])[:0:-1],r];rows.append(resample(r,nu+1))
    g,e=rows;e=e-[0,0,(.0030+h.look.get('teeth_down',0.))*(which=='up')];low=np.array([0,.0025,-.0042])*(which=='lo');g,e=g+low,e+low;w=np.array(WIDE[which]);cum=np.r_[0,np.cumsum(w)]/w.sum();V=[];K=[];big=.0
    for j in range(nv+1):
        v=j/nv
        for i in range(nu+1):
            u=abs(2*i/nu-1);n=min(int(np.searchsorted(cum,u,'right'))-1,6);t=2*(u-cum[n])/(cum[n+1]-cum[n])-1;p=g[i]*(1-v)+e[i]*v
            if fine:out=unit((p-[0,-.105,p[2]])*[1,1,0]);gum=1-ss(.22,.30,v+.07*t*t);p=p+out*(.0011*(1-abs(t)**5)*(1-gum)+.0010*gum)-out*.0012*ss(.8,1,v);p=p+np.array([0,0,(.0009*abs(t)**4)*(1 if which=='up' else -1)*v]);K.append(np.where(gum>.5,hexc('#9a4a48'),hexc(h.look.get('teeth','#d9cbb6'))*(.84+.16*(1-abs(t)**9))*(.55+.45*(1-u**2))))
            V.append(p)
    V=np.c_[np.array(V),np.ones(len(V))]@M;F=[(j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i+1,(j+1)*(nu+1)+i) for j in range(nv) for i in range(nu)];o=mesh('teeth',V,F if which=='lo' else [f[::-1] for f in F])
    if surface_normals(V,np.array([tuple(p.vertices) for p in o.data.polygons]))[len(V)//2+0][1]>0:o.data.flip_normals()
    return o,(np.array(K) if fine else None)
def tube_strands(name,items,sides=5):
    """many thin tapering hairs in one mesh: [(points along it, width)]"""
    V=[];F=[]
    for pts,w in items:
        pts=np.asarray(pts,float);n=len(pts);o=len(V);d=unit(np.gradient(pts,axis=0));u=unit(np.cross(d,[.3,-.9,.2]));q=np.cross(d,u)
        for i in range(n-1):
            r=w*(1-(i/(n-1))**2.2)*(.75 if i==0 else 1)
            for k in range(sides):a=2*np.pi*k/sides;V.append(pts[i]+u[i]*np.cos(a)*r+q[i]*np.sin(a)*r)
        V.append(pts[-1]);e=len(V)-1
        for i in range(n-2):
            for k in range(sides):F.append((o+i*sides+k,o+i*sides+(k+1)%sides,o+(i+1)*sides+(k+1)%sides,o+(i+1)*sides+k))
        for k in range(sides):F.append((o+(n-2)*sides+k,o+(n-2)*sides+(k+1)%sides,e))
    return mesh(name,V,F)
BROW=dict(line=((.0125,.7455),(.021,.7492),(.032,.7522),(.042,.7512),(.0515,.7462)),width=(.0030,.0038,.0034,.0026,.0008),colour='#1c1210')
def brow_mask(q,B):
    """0..1: soft brows with fine hair strokes, rising at the inner end and lying down towards the temple"""
    ln=np.array(B['line'],float);t=np.linspace(0,1,90);k=np.linspace(0,1,len(ln));c=np.c_[np.interp(t,k,ln[:,0]),np.interp(t,k,ln[:,1])]
    for _ in range(6):c[1:-1]=(c[:-2]+2*c[1:-1]+c[2:])/4
    w=np.interp(t,np.linspace(0,1,len(B['width'])),B['width']);x=np.abs(q[:,0]);o=np.zeros(len(q));on=np.nonzero((q[:,1]<-.08)&(q[:,2]>.72)&(q[:,2]<.80))[0];X=x[on];Z=q[on,2];D2=np.hypot(X[:,None]-c[None,:,0],Z[:,None]-c[None,:,1]);i=(D2/w).argmin(1);d=(D2/w)[np.arange(len(on)),i];T=t[i];side=np.sign(Z-c[i,1])*D2[np.arange(len(on)),i];run=T*.045-side*np.where(side>0,-.9,.9)*(1-T)*1.0
    hair=.5+.5*np.sin(run*2*np.pi/.00095+1.5*np.sin(run*900));o[on]=(1-ss(.70,1.25,d+.25*hair))*(.90+.10*hair)*(.60+.40*ss(0,.12,T));return o
def lashes(h):
    """upper lashes: a dark line with a soft wing at the outer corner, moves with the blinks"""
    from skeleton import setw
    L=h.look;a=L.get('lashes',.7)*.0062*h.k*h.head;V=[];F=[];tag_=[];b=base();n=13;src=[];tips=[]
    for x,sg in(('L',1),('R',-1)):
        up,lo,c=h.lids[x];up=ringpath(b,x,up,2);p=h.P[up];dl=[h.D[s][up] for s in SHAPES];d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))];t=np.linspace(.16,1,n)*d[-1];ip=lambda q:np.c_[tuple(np.interp(t,d,q[:,i]) for i in range(3))];r=ip(p);o=len(V);u=t/d[-1];out=unit(r-c);ln=a*(.30+.75*u**1.8)*np.where(u>.97,.55,1);side=np.c_[sg*(.15+1.0*u**2.5),0*u,0*u];e=unit(out*.75+side*.8+np.c_[0*u,0*u,.55+.1*u]);base_=r+out*.0015*h.k-np.c_[0*u,0*u,0*u+.0006*h.k];tip=base_+e*ln[:,None];mid=base_+e*ln[:,None]*.35+out*.0002
        V+=[*(base_-e*.0004),*mid];q=len(V)
        for i in range(n-1):F.append((o+i,o+i+1,o+n+i+1,o+n+i))
        for i in range(n-1):V.append(((tip[i]+tip[i+1])*.5*(.12+.55*u[i])+(mid[i]+mid[i+1])*.5*(.88-.55*u[i]))+side[i]*ln[i]*.25);F.append((o+n+i,o+n+i+1,q+i))
        k=np.r_[np.arange(n),np.arange(n),np.arange(n-1)];R=[ip(q_) for q_ in dl];closed=unit(out*.8+side*.5+[0,0,-.75]);cur=np.array(V[o:]);turn=(closed-e)*ln[:,None];src.append((np.array([1 if s=='Blink'+('Left' if x=='L' else 'Right') else 0 for s in SHAPES]),R,k,turn,np.r_[np.zeros(n),np.full(n,.35),np.ones(n-1)]))
    o=mesh('L_Lashes',V,F);p=co(o);o.shape_key_add(name='Basis',from_mix=False)
    for j,s in enumerate(SHAPES):d=np.concatenate([R[j][k]+turn[k]*z[:,None]*bl[j] for bl,R,k,turn,z in src]);K=o.shape_key_add(name=s,from_mix=False);K.data.foreach_set('co',(p+d).ravel());K.value=0
    c=hexc(L.get('lash','#170d0c'));o['swatches']=json.dumps([[*c.round(4).tolist(),.6]]);o.data.attributes.new('swatch','INT','FACE').data.foreach_set('value',[1]*len(F));setw(o,{'Head':np.ones(len(p))});return o
# ================================================================ putting the parts together
def merge_points(v,f):
    """weld points that share a place"""
    k=np.round(np.asarray(v)*2e6).astype(np.int64);_,i,inv=np.unique(k,axis=0,return_index=True,return_inverse=True);return np.asarray(v)[i],[tuple(inv.ravel()[list(q)]) for q in f]
def piece(h,faces,count=None,locked=None):
    """a patch of skin reduced to about count triangles; its open edges and the locked points stay as they are"""
    o,used=raw('piece',h.P,faces);n=2*len(faces)
    if count and n>count:
        e=np.sort(np.concatenate([faces[:,[i,(i+1)%4]] for i in range(4)]),1);u,c=np.unique(e,axis=0,return_counts=True);edge=np.unique(u[c==1]);w=np.ones(len(used));w[np.isin(used,edge)]=0
        if locked is not None:w[locked[used]]=0
        g=o.vertex_groups.new(name='d')
        for i in np.nonzero(w)[0]:g.add([int(i)],1.,'REPLACE')
        mod(o,'DECIMATE',ratio=max(.02,count/n),vertex_group='d',use_collapse_triangulate=False)
    v=co(o);f=[tuple(p.vertices) for p in o.data.polygons];D.objects.remove(o,do_unlink=True);return v,f
def assemble(h,name,pieces_,faces,shapes=False,seam=None):
    """patches -> one light part with weights, face shapes and normals that run on across its edges"""
    from skeleton import setw
    V=[];F=[]
    for v,f in pieces_:k=len(V);V+=list(v);F+=[tuple(i+k for i in q) for q in f]
    V,F=merge_points(V,F);F=[q for q in F if len(set(q))==len(q)];o=mesh(name,V,F);bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.delete(bm,geom=[x for x in bm.verts if not x.link_faces],context='VERTS');bm.to_mesh(o.data);bm.free()
    p=co(o);I,Wt=h.carry(p,faces);val=lambda a:(a[I]*(Wt if a.ndim==1 else Wt[:,:,None])).sum(1);setw(o,{b:val(a) for b,a in h.W.items() if a[np.unique(I)].max()>0})
    e={};
    for q in o.data.polygons:
        for a in q.edge_keys:e[a]=e.get(a,0)+1
    open_=np.unique([i for a,c in e.items() if c==1 for i in a]).astype(int);N=np.zeros((len(p),3));N[open_]=unit(val(h.nP))[open_];smooth(o)
    if len(open_):o.data.normals_split_custom_set_from_vertices([tuple(q) for q in N])
    if shapes:
        o.shape_key_add(name='Basis',from_mix=False)
        for s in SHAPES:K=o.shape_key_add(name=s,from_mix=False);K.data.foreach_set('co',(p+val(h.D[s])).ravel());K.value=0
    return o
def flat_map(o):
    """lay a face out flat with little stretching"""
    act(o);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.unwrap(method='ANGLE_BASED',margin=.002);bpy.ops.object.mode_set(mode='OBJECT');o['keep_uv']=1
def make(h,detail,hide,scalp):
    from skeleton import setw
    b=base();L=h.look;h.nP=surface_normals(h.P,b.B);h.nn0=surface_normals(h.n0,b.B);h.brow={**BROW,**(L.get('brow') or {})};make_shapes(h);h.L={};h.H={};isl=b.isl;vi=np.arange(b.nb)
    if L.get('form'): # muscles and planes: into the light body here, into the detailed one below
        h.forms=fitform(h,L.get('forms',FORM));h.P=h.P+h.nP*(form(units_of(h,h.P),h.forms)*L['form']*h.chin[1])[:,None]
    # ---------- detailed skin
    rz,uz=eyezone(b);uvc=np.c_[b.UV,rz];inside=np.where(b.on(['mouth'])&~b.on(['head']),1.,0.);inside=np.maximum(inside,np.where(np.isin(vi,b.lip),.3,0));ic=np.c_[inside,uz,0*inside]
    for nm,own,lev in(('Head',['head','mouth','sockL','sockR'],3),('Body',['body','handL','handR','footL','footR'],2)):
        o_=np.isin(isl,own);near=b.on(own);
        for _ in range(3):f=near[b.B].any(1);near=np.isin(vi,b.B[f].ravel())
        use=o_|near[b.B].any(1);(p,q,uv,ins),f=subdiv([h.V,b.V,uvc,ic],b.B[use],lev);n=surface_normals(p,f);qn=surface_normals(q,f);keep=np.repeat(o_[use],4**lev)
        c,H=skin_look(h,p,n,q,qn,uv[:,:2],np.clip(ins[:,0],0,1),uv[:,2],np.clip(ins[:,1],0,1))
        if L.get('form'):H=H+form(units_of(h,p),h.forms)*L['form']*h.chin[1]
        if L.get('skin_detail'):tn,dh=skin_photo(L['skin_detail'],uv[:,:2],q);k_=L.get('skin_share',.8)*(ins[:,0]<.2);c=np.clip(c*(1+(tn-1)*k_[:,None]),0,1);H=H+dh*k_*h.k
        if nm=='Head':
            fq=flatface(h,p,q) if L.get('fitted') else q
            if L.get('brow',1):c=mix(c,hexc(h.brow['colour']),np.clip(brow_mask(fq,h.brow)*1.35,0,1)*h.brow.get('paint',.92))
            if 'hair' in L:
                e=hairline(fq,L.get('hairline',.796));t=strandlines(q);ear=1-earzone(q);hc=hexc(L['hair']);c=mix(c,hc*.6+c*.25,.55*ss(-.009,.003,e)*ear);c=mix(c,hc*(1+.9*np.clip(t,-.6,1))[:,None],ss(-.0030,.0040,e+.0024*t)*L.get('hair_paint',.96)*ear)
        p=p+n*H[:,None];o,used=raw('H_'+nm,p,f[keep]);paint(o,lambda *_:c[used],L.get('material','Skin'),h.k);h.H[nm]=o
        if nm=='Head':h.move=lambda d,F_=b.B[use],l_=lev,u_=used:(subdiv([h.V+np.r_[d,np.zeros((len(h.V)-len(d),3))]],F_,l_)[0][0]-subdiv([h.V],F_,l_)[0][0])[u_] # carries a shape over to the detailed head
        next(n_ for n_ in o.data.materials[0].node_tree.nodes if n_.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=L.get('rough',.58)
        next(n_ for n_ in o.data.materials[0].node_tree.nodes if n_.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Subsurface Weight'].default_value=L.get('scatter',.12)
        if L.get('material','Skin')=='Skin':pores(o,L.get('pores',1.))
    # ---------- light skin
    c0=h.n0[b.B].mean(1);r=np.minimum(b.rings(b.rim['L'],3),b.rings(b.rim['R'],3))[b.B].max(1);rl=b.rings(b.lip,3)[b.B].max(1);hd=isl=='head';ear=hd&(np.abs(c0[:,0])>.069)&(c0[:,1]>-.066)&(c0[:,1]<-.018)&(c0[:,2]>.678)&(c0[:,2]<.744);front=hd&~ear&((c0[:,1]<-.040)&(c0[:,2]<.822));sock=np.isin(isl,['sockL','sockR'])&(r<=2);inm=(isl=='mouth')&(rl<=2)
    lock=(np.minimum(b.rings(b.rim['L'],3),b.rings(b.rim['R'],3))<=1)|(b.rings(b.lip,2)<=1);ff=front|sock|inm;h.faceF=b.B[ff]
    o=assemble(h,'L_Face',[piece(h,b.B[ff],int(2*ff.sum()*min(1,detail**1.3)) if detail<1 else None,lock)],b.B[ff],True);flat_map(o);tag(o,['H_Head','H_Body'],(.0025*h.k,.008*h.k),2.3);h.L['Face']=o
    back=hd&~ear&~front;ps=[piece(h,b.B[ear&(c0[:,0]*s>0)],int(330*detail)) for s in(1,-1)]
    if scalp:ps.append(piece(h,b.B[back],int(520*detail)))
    o=assemble(h,'L_Scalp',ps,b.B[ear|back],True);tag(o,['H_Head','H_Body'],(.004*h.k,.014*h.k),.8);h.L['Scalp']=o
    P0=h.P;seen=np.ones(len(b.B),bool)
    if hide is not None:t=np.asarray(hide(P0),bool);seen=~t[b.B].all(1)
    ps=[];sk=isl=='body'
    for s in 'LR':ps+=[piece(h,b.B[isl=='hand'+s],int(1500*detail)),piece(h,b.B[(isl=='foot'+s)&seen],int(720*detail))] if ((isl=='foot'+s)&seen).any() else [piece(h,b.B[isl=='hand'+s],int(1500*detail))]
    ps.append(piece(h,b.B[sk&seen],int(5600*detail*max(.12,(sk&seen).sum()/sk.sum()))));o=assemble(h,'L_Body',ps,b.B[np.isin(isl,['body','handL','handR','footL','footR'])]);tag(o,['H_Body','H_Head'],(.004*h.k,.012*h.k),1.);h.L['Body']=o;o['J']=json.dumps(h.J)
    # ---------- eyes
    o=eye_part('H_Eyes',h,96,56,.035);paint(o,eye_paint(h),'Eye',h.k);h.H['Eyes']=o;o=eye_part('L_Eyes',h,16,5,0);o['keep_uv']=1;tag(o,['H_Eyes'],(.003,.008),1.6);p=co(o);setw(o,{'LeftEye':(p[:,0]>0)*1.,'RightEye':(p[:,0]<=0)*1.});h.L['Eyes']=o
    # ---------- mouth: teeth, tongue, dark inside
    tf=b.grp['helper-tongue'];hp=[];lp=[]
    for w in('up','lo'):o,K=teeth(h,w,168,20,True);paint(o,lambda *_:K,'Paint',h.k);hp.append(o);o,_=teeth(h,w,14,2,False);lp.append((w,o))
    (p,),f=subdiv([h.V],tf,2);o,_=raw('tongue',p,f);paint(o,lambda p,n:mix(hexc('#8a3a3c'),hexc('#b05a58'),ss(-.2,.8,n[:,2])),'Paint',h.k);hp.append(o);h.H['Mouth']=join(hp,'H_Mouth');h.H['Mouth']['no_shadow']=1
    tg=dup(o_:=raw('tongue',h.V,tf)[0],'tl');D.objects.remove(o_,do_unlink=True);fewer(tg,110);bag=(isl=='mouth')&(rl>1);bo=assemble(h,'bag',[piece(h,b.B[bag],170)],b.B[bag],True);bo.vertex_groups.clear();lowt=np.unique(b.grp['helper-lower-teeth']);tv=np.unique(tf);out=[]
    from mathutils.kdtree import KDTree as KT
    kd=KT(len(tv));[kd.insert(h.V[i],int(i)) for i in tv];kd.balance()
    A=np.c_[h.V[lowt],np.ones(len(lowt))]
    for w,o in lp+[('tongue',tg)]:
        p=co(o);o.shape_key_add(name='Basis',from_mix=False)
        for s in SHAPES:
            d=np.zeros_like(p)
            if w=='lo':d=np.c_[p,np.ones(len(p))]@np.linalg.lstsq(A,h.DV[s][lowt],rcond=None)[0]
            if w=='tongue':d=np.array([h.DV[s][kd.find(q)[1]] for q in p])
            K=o.shape_key_add(name=s,from_mix=False);K.data.foreach_set('co',(p+d).ravel());K.value=0
        out.append(o)
    act(bo,out);bpy.ops.object.join();bo.name=bo.data.name='L_Mouth';setw(bo,{'Head':np.ones(len(bo.data.vertices))});tag(bo,['H_Mouth','H_Head'],(.002*h.k,.007*h.k),.55,shade=['H_Mouth']);h.L['Mouth']=bo
    if L.get('lashes',.7):h.L['Lashes']=lashes(h)
    for n,o in h.L.items():log('light',n,tris(o))
Human.make=make
def joints():
    """in rig.py: the joints that human() stored in the light body"""
    o=D.objects['L_Body'];J=json.loads(o['J']);del o['J'];return J
