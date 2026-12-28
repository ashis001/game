# skeleton.py: the one skeleton every character shares, its skin weights, and the joining into game meshes.
# Same bone names for everybody, so every movement in moves.py works for everybody.
import bpy,bmesh,json,numpy as np
from mathutils import Vector,Matrix
from mathutils.kdtree import KDTree
from parts import *
FWD=(0,-1,0);BACK=(0,1,0);UP=(0,0,1);SIDES=(('Left',1),('Right',-1));FN=['Index','Middle','Ring','Little']
def seg(p,a,b):a=np.array(a,float);b=np.array(b,float);d=b-a;t=np.clip((p-a)@d/(d@d),0,1);return np.linalg.norm(p-a-t[:,None]*d,axis=1),t
def along(p,pts,names,soft=.22):
    """smooth weights down a chain of bones; also returns how far down (0..number of bones) each point is"""
    pts=[np.array(q,float) for q in pts];best=np.full(len(p),9e9);u=np.zeros(len(p))
    for i in range(len(pts)-1):d,t=seg(p,pts[i],pts[i+1]);k=d<best;best=np.where(k,d,best);u=np.where(k,i+t,u)
    w=[]
    for i in range(len(names)):lo=ss(i-soft,i+soft,u) if i else np.ones(len(p));h=1-ss(i+1-soft,i+1+soft,u) if i<len(names)-1 else np.ones(len(p));w.append(lo*h)
    return dict(zip(names,w)),u
def setw(o,w):
    """w: {bone: number per point}. Keeps the 4 strongest, sums to 1"""
    n=list(w);M=np.stack([np.broadcast_to(np.asarray(w[k],float),(len(o.data.vertices),)) for k in n],1);M=np.clip(M,0,None);assert np.isfinite(M).all(),o.name+' weights broken'
    if M.shape[1]>4:cut_=np.sort(M,1)[:,-4][:,None];M=np.where(M>=cut_,M,0);r=np.argsort(np.argsort(-M,1,kind='stable'),1,kind='stable');M=np.where(r<4,M,0)
    M[M<.004]=0;t=M.sum(1);assert (t>0).all(),(o.name,'points without weight',int((t<=0).sum()));M/=t[:,None];o.vertex_groups.clear()
    for j,k in enumerate(n):
        i=np.nonzero(M[:,j])[0]
        if len(i):
            g=o.vertex_groups.new(name=k)
            for q in i:g.add([int(q)],float(M[q,j]),'REPLACE')
def getw(o):
    n=[g.name for g in o.vertex_groups];M=np.zeros((len(o.data.vertices),len(n)))
    for v in o.data.vertices:
        for g in v.groups:M[v.index,g.group]=g.weight
    return n,M
class Rig:
    """J = joints (metres, facing -Y, left is +X), see README. Build bones, add your own with bone()/chain(), then create()"""
    def __init__(s,name,J,hold='none',**info):
        s.name=name;s.J=J;s.B={};s.CH={};s.info=dict(name=name,J={k:(np.asarray(v).tolist() if not isinstance(v,(dict,str)) else v) for k,v in J.items()},hold=hold,chains=[],props={},**info);b=s.bone
        sp=[tuple(p) for p in J['spine']];b('Root',None,(0,0,0),(0,-.15,0),UP,False);par='Root'
        for i,n in enumerate(('Hips','Spine','Chest','UpperChest','Neck','Head')):b(n,par,sp[i],sp[i+1]);par=n
        if J.get('hairTop'):b('HairTop','Head',*J['hairTop'],BACK)
        for side,x in SIDES:
            m=lambda p:(p[0]*x,p[1],p[2]);aF,aS,pN=(np.array(J[k],float) for k in('aF','aS','pN'));WR=np.array(J['WR'],float);E=np.array(J['EYE'],float);h=float(np.linalg.norm(np.subtract(J['fingers'][1][1],J['fingers'][1][0])))/.075 if J.get('fingers') else 1.
            b(side+'Eye','Head',m(E),m(E+[0,-.05,0]),UP)
            if J.get('ear'):b(side+'Ear','Head',m(J['ear'][0]),m(J['ear'][1]),FWD)
            b(side+'Shoulder','UpperChest',m(J['CL']),m(J['SH']));b(side+'UpperArm',side+'Shoulder',m(J['SH']),m(J['EL']));b(side+'LowerArm',side+'UpperArm',m(J['EL']),m(WR));b(side+'Hand',side+'LowerArm',m(WR),m(WR+aF*.05*h),m(pN))
            for f,q in zip(FN,J.get('fingers',[])):
                q=[m(p) for p in q];par=side+f+'Metacarpal';b(par,side+'Hand',q[0],q[1],m(pN))
                for k,(a,c) in enumerate(zip(q[1:-1],q[2:])):n=side+f+['Proximal','Intermediate','Distal'][k];b(n,par,a,c,m(pN));par=n
            if J.get('thumb'):
                T=[m(p) for p in J['thumb']];tz=np.array(m(pN))*.45+np.array(m(-aS))*.9;par=side+'Hand'
                for k,n in enumerate(('ThumbMetacarpal','ThumbProximal','ThumbDistal')):b(side+n,par,T[k],T[k+1],tz);par=side+n
            pc=np.array(J.get('palm',WR+aF*.066*h+pN*.024*h),float);b(side+'HandProp',side+'Hand',m(pc),m(pc+aS*.08),m(pN),False)
            b(side+'UpperLeg','Hips',m(J['HP']),m(J['KN']),BACK);b(side+'LowerLeg',side+'UpperLeg',m(J['KN']),m(J['AN']),BACK);b(side+'Foot',side+'LowerLeg',m(J['AN']),m(J['ball']),UP);b(side+'Toes',side+'Foot',m(J['ball']),m(J['toeEnd']),UP)
        if J.get('tail'):
            par='Hips';t=J['tail'];n=len(t)-1
            for i in range(n):b('Tail%d'%(i+1),par,t[i],t[i+1],UP if i<n/2 else FWD);par='Tail%d'%(i+1)
            s.follow(['Tail%d'%(i+1) for i in range(n)],150,2,5,.35)
        if J.get('hairTop'):s.follow(['HairTop'],420,0,9,.5)
        if J.get('ear') and J.get('soft_ears',True):s.follow(['LeftEar'],900,0,12,.3);s.follow(['RightEar'],900,0,12,.3)
    def bone(s,n,par,a,b,z=FWD,deform=True):s.B[n]=(par,Vector(a),Vector(b),Vector([float(q) for q in z]),deform)
    def follow(s,names,stiff,grav,drag,wind=1,rad=0,box=None):
        """these bones hang and swing. stiff: pull back to the rest place (cloth 16 to 55, hair 100 to 400). rad: thickness, 0 = may pass through legs.
        box: keeps it on its own side of the body, place in the rest pose, k = 0 at the root and 1 at the tip:
        dict(bone='Hips', x=[lo,lo_grow,hi,hi_grow], y=[lo,lo_grow,hi,hi_grow]) with None where free"""
        s.info['chains']=[c for c in s.info['chains'] if c['n']!=names]+[dict(n=names,k=stiff,g=grav,d=drag,w=wind,r=rad,box=box)]
    def chain(s,n,par,pts,z=BACK,**f):
        """hanging cloth, hair, beads: bones n1, n2.. through pts. Give stiff, grav, drag, wind, rad, box to make it swing"""
        s.CH[n]=[Vector(p) for p in pts];ns=[]
        for i in range(len(pts)-1):s.bone(n+str(i+1),par,pts[i],pts[i+1],z);par=n+str(i+1);ns.append(par)
        if f:s.follow(ns,f.get('stiff',30),f.get('grav',8),f.get('drag',4),f.get('wind',.6),f.get('rad',.01),f.get('box'))
        return ns
    def create(s):
        ar=D.armatures.new(s.name+'Skeleton');arm=link(D.objects.new(s.name,ar));act(arm);bpy.ops.object.mode_set(mode='EDIT')
        for n,(p,a,b,z,d) in s.B.items():
            assert (b-a).length>1e-4,n+' has no length';e=ar.edit_bones.new(n);e.head=a;e.tail=b;e.align_roll(z);e.use_deform=d
            if p:e.parent=ar.edit_bones[p];e.use_connect=(e.parent.tail-e.head).length<1e-5 and n!='Hips'
        bpy.ops.object.mode_set(mode='OBJECT');ar.display_type='STICK';s.arm=arm;s.ar=ar;log('bones',len(ar.bones));return arm
    # ------------------------------------------------ skin weights, one rule per kind of part
    def heat(s,o,bones):
        """Blender's own weights with only the named bones allowed. Needs one closed, clean skin"""
        for b in s.ar.bones:b.use_deform=b.name in bones
        o.vertex_groups.clear();act(o,[s.arm]);C.view_layer.objects.active=s.arm;bpy.ops.object.parent_set(type='ARMATURE_AUTO');n,M=getw(o)
        for m in list(o.modifiers):o.modifiers.remove(m)
        o.parent=None
        for b in s.ar.bones:b.use_deform=s.B[b.name][4]
        log('heat',o.name,'points without weight',int((M.sum(1)<.01).sum()));return {k:M[:,i] for i,k in enumerate(n)}
    CORE=['Hips','Spine','Chest','UpperChest','Neck']+[a+k for a in('Left','Right') for k in('Shoulder','UpperArm','LowerArm','UpperLeg','LowerLeg')]
    def skin(s,o,bones=None):
        w=s.heat(o,bones or s.CORE);t=np.sum(list(w.values()),0);w['Hips']=np.where(t<.02,1,w.get('Hips',0*t));setw(o,w)
    def hands(s,o):
        """the skin of both hands: palm and finger bones, each side on its own"""
        p=co(o);W2={}
        for a,x in SIDES:
            hb=[b for b in s.B if b.startswith(a) and any(k in b for k in('Metacarpal','Proximal','Intermediate','Distal'))]+[a+'LowerArm',a+'Hand'];w=s.heat(o,hb)
            for k,v in w.items():W2[k]=np.where(p[:,0]*x>0,v,0)
        setw(o,W2)
    def feet(s,o):
        p=co(o);J=s.J;w={};L=float(np.linalg.norm(np.subtract(J['ball'],J['AN'])[:2]))
        for a,x in SIDES:
            on=p[:,0]*x>0;d=np.subtract(J['ball'],J['AN'])*[1,1,0];d=d/np.linalg.norm(d);f=(p-np.array(J['AN'])*[x,1,1])@(d*[x,1,1]);toe=ss(L*.82,L*1.14,f);up=ss(J['AN'][2]*.79,J['AN'][2]*1.32,p[:,2]);w[a+'Toes']=on*toe;w[a+'Foot']=on*(1-toe)*(1-up);w[a+'LowerLeg']=on*(1-toe)*up
        setw(o,w)
    def legrule(s,p,cloth=1,knee=None,top=None,mid=.028):
        """trousers, dhoti, skirts: hips to thighs to shins, left and right blended down the middle"""
        J=s.J;hz,kz=J['HP'][2],J['KN'][2];k=(hz-J['AN'][2])/.56;a,b=knee or(kz+.08*k,kz-.04*k);t0,t1=top or(hz+.08*k,hz-.07*k);sd=ss(-mid,mid,p[:,0]);leg=ss(t0,t1,p[:,2]);low=cloth*ss(a,b,p[:,2])
        return {'Hips':1-leg,'LeftUpperLeg':leg*sd*(1-low),'RightUpperLeg':leg*(1-sd)*(1-low),'LeftLowerLeg':leg*sd*low,'RightLowerLeg':leg*(1-sd)*low}
    def legs(s,o,**k):setw(o,s.legrule(co(o),**k))
    def rigid(s,o,bone):
        """the whole part follows one bone. '*Hand' means the Left or Right bone, by side"""
        p=co(o)
        if bone[0]=='*':setw(o,{'Left'+bone[1:]:(p[:,0]>0)*1.,'Right'+bone[1:]:(p[:,0]<=0)*1.})
        else:setw(o,{bone:np.ones(len(p))})
    def near(s,o,body,bones=None,k=6,apply=True,pts=None):
        """borrow the weights of the skin underneath: armour, straps, tight cloth"""
        n,M=getw(body);q=co(body);kd=KDTree(len(q));[kd.insert(v,i) for i,v in enumerate(q)];kd.balance();p=co(o) if pts is None else pts;W_=np.zeros((len(p),len(n)))
        if bones:M=M*np.array([b in bones for b in n])[None]
        for i,v in enumerate(p):
            for c,j,d in kd.find_n(v,k):W_[i]+=M[j]/(d+.004)
        t=W_.sum(1)
        for i in np.nonzero(t<1e-6)[0]: # nothing allowed close by: take the nearest point that has a weight
            j=min(np.nonzero(M.sum(1)>1e-3)[0],key=lambda j:((q[j]-p[i])**2).sum());W_[i]=M[j]
        W_/=W_.sum(1)[:,None];w={b:W_[:,j] for j,b in enumerate(n) if W_[:,j].max()>0}
        if apply:setw(o,w)
        return w
    def locks(s,o,body,rule=None):
        """fur strips: each lock moves in one piece with its root. rule(root, tag) -> bone name, or None to follow the skin"""
        kd=[(a,r,t) for a,r,t in json.loads(o['locks'])['kind']];p=co(o);roots=np.array([p[a:a+3].mean(0) for a,r,t in kd]);r=s.near(o,body,apply=False,pts=roots);w={k:np.zeros(len(p)) for k in r}
        for j,(a,n,t) in enumerate(kd):
            i=slice(a,a+n*3+1);b=rule(roots[j],t) if rule else None
            if b:w.setdefault(b,np.zeros(len(p)))[i]=1
            else:
                for k in r:w[k][i]=r[k][j]
        setw(o,w)
    def hang(s,o,chains,base,reach=.045,longer=.1):
        """cloth with hanging ends: each loose piece longer than `longer` goes to the chain it lies closest to (within reach), the rest follows base ({bone: share} or a function of the points)"""
        lab,cnt=pieces(o);p=co(o);w=base(p) if callable(base) else {b:np.full(len(p),float(v)) for b,v in base.items()};w={a:np.array(b,float) for a,b in w.items()}
        for i in range(len(cnt)):
            on=lab==i;q=p[on];ds=[(np.min([seg(q,s.CH[n][j],s.CH[n][j+1])[0] for j in range(len(s.CH[n])-1)],0).mean(),n) for n in chains];d,n=min(ds)
            if d<reach and (q.max(0)-q.min(0))[2]>longer:
                nb=[n+str(j+1) for j in range(len(s.CH[n])-1)];cw,u=along(q,s.CH[n],nb,.35);root=ss(0,.35,u)
                for a in w:w[a][on]*=1-root
                for a,b in cw.items():w.setdefault(a,np.zeros(len(p)));w[a][on]+=b*root
                log(o.name,'piece',i,'hangs on',n,round(float(d),3))
        setw(o,w)
    def cape(s,o,cols,base,soft=.35):
        """one wide cloth (cape, sari end, coat tail) on several chains side by side: points blend between the nearest two"""
        p=co(o);W_={};D_=[]
        for n in cols:
            pts=s.CH[n];d=np.min([seg(p,pts[j],pts[j+1])[0] for j in range(len(pts)-1)],0);D_.append(1/(d+.01)**3);w,u=along(p,pts,[n+str(j+1) for j in range(len(pts)-1)],soft);W_[n]=(w,ss(0,.4,u))
        D_=np.array(D_);D_/=D_.sum(0);b=base(p) if callable(base) else {a:np.full(len(p),float(v)) for a,v in base.items()};root=sum(D_[i]*W_[n][1] for i,n in enumerate(cols));t={a:v*(1-root) for a,v in b.items()}
        for i,n in enumerate(cols):
            for a,v in W_[n][0].items():t[a]=t.get(a,0)+v*D_[i]*W_[n][1]
        setw(o,t)
    # ------------------------------------------------ joining
    def merge(s,objs,part):
        """join light parts into <Name>_<part>: Body (everything without face shapes) or Face (parts with face shapes)"""
        o=join([q if hasattr(q,'data') else D.objects[q] for q in objs],s.name+'_'+part)
        for a in list(o.data.attributes):
            if a.name in('swatch','lip','mouth'):o.data.attributes.remove(a)
        for k in list(o.keys()):
            if k in('src','uv','gain','front','ray','shade','locks','swatches'):del o[k]
        o.parent=s.arm;m=o.modifiers.new('Skeleton','ARMATURE');m.object=s.arm;return o
    def prop(s,o,part,bone,middle,up):
        """a thing held in the hand, its own mesh. middle: centre of the grip, up: direction of the handle on the thumb side, both where the part stands now"""
        o=o if hasattr(o,'data') else D.objects[o];o.name=o.data.name=s.name+'_'+part;R=Vector(up).normalized().rotation_difference(Vector((0,0,1))).to_matrix();a=(co(o)-np.array(middle))@np.array(R).T;put(o,a);o.vertex_groups.clear();o.parent=s.arm;o.parent_type='BONE';o.parent_bone=bone;L=s.ar.bones[bone].length;o.matrix_parent_inverse=Matrix.Translation((0,-L,0));o.matrix_basis=Matrix.Rotation(-np.pi/2,4,'X');s.info['props'][part]=bone
        for k in list(o.keys()):
            if k in('src','uv','gain','front','ray','shade','locks','swatches'):del o[k]
        return o
    def finish(s,path):
        """checks every mesh, stores what the movements need to know, saves"""
        ok=True
        for o in[q for q in D.objects if q.type=='MESH']:
            if o.data.shape_keys:
                o.active_shape_key_index=0
                for k in o.data.shape_keys.key_blocks:k.value=0
            assert o.name.startswith(s.name+'_'),o.name+' was not merged, made a prop or removed'
            bad=o.data.validate(verbose=False);o.data.update();smooth(o);t='tris %d points %d shapes %d'%(tris(o),len(o.data.vertices),len(o.data.shape_keys.key_blocks)-1 if o.data.shape_keys else 0)
            if o.vertex_groups:
                n,M=getw(o);un=int((M.sum(1)<.99).sum());mx=int((M>0).sum(1).max());no=[g for g in n if g not in s.ar.bones];ok&=un==0 and mx<=4 and not no;t+=' unweighted %d most bones %d no bone for %s'%(un,mx,no)
            log('CHECK',o.name,t,'repaired' if bad else 'sound')
        s.arm['info']=json.dumps(s.info);log('RESULT','weights good' if ok else 'WEIGHTS WRONG','total tris',sum(tris(q) for q in D.objects if q.type=='MESH'));C.view_layer.update();bpy.ops.wm.save_as_mainfile(filepath=path);return ok
