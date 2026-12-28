# adopt.py: turns a downloaded ONE-PIECE model (closed skin, one colour/normal/orm sheet, no skeleton) into a character of this kit.
#
# HOW TO USE (worked example: art/foot_soldier/src)
#  1. Read the joints. gpu.sh Blender -b --factory-startup -P kit/adopt.py -- ruler <model.glb> <height in m> <out.png> [sole=.12] [crown=1.70]
#     draws front, side and back with a ruler every 10 cm (x, y, z in metres after scaling; the model's left hand is at +x). sole, crown: raw z of the model, when a base,
#     horns or a raised weapon spoil the height. A flat round base is found by itself.
#  2. src/adopt.json, the settings: {"model":"orc-warrior.glb","height":1.75,"sole":null,"crown":null,"J":{SH,EL,WR,HP,KN,AN,ball,toeEnd,CL,spine(7), "R":{"EL":..,"WR":..} where the right side differs}}
#     left side = +x, read off the ruler picture. fingers and thumb are only needed when the model keeps its own hands.
#  3. src/build.py    from parts import *;from adopt import *
#       m=Model(settings)                          loads, scales, welds, cuts the base off
#       m.slice(point,normal,radius)               a clean cut through a limb or a weapon near `point`; m.carve(test) deletes what test(points) says
#       m.keep()                                   keeps the largest piece (or the pieces that touch the given points) and closes the holes. A weapon falls off once both wrists are sliced
#       m.recolour(rule)                           rule(p,n,c,o)->c,o for every texel: place, direction, linear colour, (ao,rough,metal). m.like(c,'green') finds a colour family
#       m.repose(J_new,thick={bone:(x,y)})         a temporary skeleton takes the sculpted pose to J_new (usually the joints of a human.py body), stretches bones to length, thins or thickens them, repairs shoulder and elbow
#       own=m.parts('Own',triangles)               -> H_Own (looks) and L_Own (light, tagged, carrying weights in our bone names)
#     Hands, feet and a living face come from human.py (`donor` = human(..) with hide=): hide the cut under a band, collar or plate. A head that keeps its own face: own_face(H,L,{...}) after parts()
#  4. src/rig.py      from skeleton import *;import adopt;  r=Rig(..,adopt.stored(),..);r.create();adopt.stiff(r,o,test,bone) for armour plates;r.merge(..)
# Something still joined? m.path(a,b) prints the way over the surface from a to b: slice where it crosses.   No donor body? m.repose(apose(m.J))
# Tried on the ogre (1.95 m) without a donor, own face kept: J=spine (0,.25,.72)(0,.23,.92)(0,.22,1.12)(0,.23,1.32)(0,.15,1.60)(0,0,1.70)(0,-.05,1.95) CL .08,.22,1.52 SH .42,.26,1.50 EL .60,.30,1.13 WR .65,.20,.89 HAND .65,.16,.62
#   HP .20,.25,.72 KN .28,.28,.42 AN .30,.32,.14 ball .32,.05,.04 toeEnd .33,-.06,.03; both wrists: slice((+-.655,.2,.885),(0,0,1),.17), keep((0,.4,1.0)); own_face: eye .058,-.145,1.828 r .024, mouth (0,-.235,1.690)(.118,-.17,1.678), brow 1.858, chin 1.56,
#   head z>1.56 y<.03 |x|<.19, jaw 1.675<z<1.79 .075<|x|<.125 y<-.19. Hands, movements and weights of that body were not made.
import bpy,bmesh,json,os,sys,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE) if HERE not in sys.path else None
from mathutils import Vector,Matrix
from mathutils.kdtree import KDTree
from mathutils.bvhtree import BVHTree
from parts import *
unit=lambda a:np.asarray(a,float)/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12)
MODELS=os.path.dirname(HERE)+'/cc0_models/'
def pixels(im):a=np.empty(im.size[0]*im.size[1]*4,np.float32);im.pixels.foreach_get(a);return a.reshape(im.size[1],im.size[0],4)[:,:,:3].astype(float)
lin=lambda c:np.where(c<=.04045,c/12.92,((np.clip(c,0,1)+.055)/1.055)**2.4)
srgb_=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055)
def lum(c):return c@np.array([.2126,.7152,.0722])
class Model:
    def __init__(s,cfg,name='Own'):
        cfg=json.load(open(cfg)) if isinstance(cfg,str) else cfg;s.cfg=cfg;s.name=name;f=cfg['model'];f=f if os.path.isabs(f) else MODELS+f;old=set(D.objects);oldi=set(D.images)
        bpy.ops.import_scene.gltf(filepath=f);new=[o for o in D.objects if o not in old];o=next(x for x in new if x.type=='MESH');o.data.transform(o.matrix_world);link_=[x for x in new if x is not o];o.parent=None;o.rotation_mode='XYZ';o.matrix_world=Matrix.Identity(4);[D.objects.remove(x) for x in link_]
        o.name=o.data.name='W_'+name;s.o=o;b=bmesh.new();b.from_mesh(o.data);bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-5);b.to_mesh(o.data);b.free();o.data.normals_split_custom_set([(0,0,0)]*len(o.data.loops)) if o.data.has_custom_normals else None;smooth(o)
        im=[i for i in D.images if i not in oldi and i.size[0]>0];pick=lambda *k:next(i for i in im if any(q in i.name.lower() for q in k));s.img=dict(color=pick('diffuse','color','albedo'),normal=pick('normal'),orm=pick('orm','rough'))
        p=co(o);sole=cfg.get('sole');sole=s.base() if sole is None else sole;crown=cfg.get('crown');crown=p[:,2].max() if crown is None else crown;k=cfg['height']/(crown-sole);s.scale=k;s.sole=sole;put(o,(p-[0,0,sole])*k);s.J=cfg.get('J');log(name,'points',len(p),'sole',round(float(sole),3),'crown',round(float(crown),3),'scale',round(k,3))
        if sole>p[:,2].min()+1e-6:s.whole((0,0,.002),(0,0,1))
        s.p0=None
    def base(s):
        """raw height of the top of a flat round base, or the lowest point when there is none"""
        o=s.o;p=co(o);z0=p[:,2].min();H=np.ptp(p[:,2]);n=np.array([f.normal for f in o.data.polygons]);c=np.array([f.center for f in o.data.polygons]);a=np.array([f.area for f in o.data.polygons]);k=(n[:,2]>.97)&(c[:,2]<z0+.12*H)
        if a[k].sum()<.12*H*H:return z0
        h,e=np.histogram(c[k,2],40,(z0,z0+.12*H),weights=a[k]);i=int(h.argmax());m=k&(np.abs(c[:,2]-(e[i]+e[i+1])/2)<.006*H);return float((c[m,2]*a[m]).sum()/a[m].sum())+.003*H
    # ------------------------------------------------ cutting
    def whole(s,point,normal):
        """cut the whole model flat and drop everything behind the plane"""
        b=bmesh.new();b.from_mesh(s.o.data);bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-6,plane_co=point,plane_no=normal,clear_inner=True);b.to_mesh(s.o.data);b.free()
    def slice(s,point,normal,radius):
        """cut through whatever lies within radius of point; the two sides come apart"""
        b=bmesh.new();b.from_mesh(s.o.data);P=Vector(point);N=Vector(normal).normalized();f=[q for q in b.faces if min((v.co-P).length for v in q.verts)<radius];g=list({v for q in f for v in q.verts})+list({e for q in f for e in q.edges})+f
        r=bmesh.ops.bisect_plane(b,geom=g,dist=1e-6,plane_co=P,plane_no=N);e=[x for x in r['geom_cut'] if isinstance(x,bmesh.types.BMEdge)];bmesh.ops.split_edges(b,edges=e);b.to_mesh(s.o.data);b.free();log('slice',tuple(np.round(point,3)),'edges',len(e));return s
    def carve(s,test):
        """delete the faces whose centre passes test(points)"""
        b=bmesh.new();b.from_mesh(s.o.data);b.faces.ensure_lookup_table();t=np.asarray(test(np.array([f.calc_center_median() for f in b.faces])),bool);bmesh.ops.delete(b,geom=[b.faces[i] for i in np.nonzero(t)[0]],context='FACES');b.to_mesh(s.o.data);b.free();return s
    def keep(s,*touch,close=True,least=60):
        """keep the largest loose piece, or those nearest to the given points; close the holes"""
        lab,cnt=pieces(s.o);p=co(s.o);ids={int(cnt.argmax())} if not touch else {int(lab[((p-np.array(t))**2).sum(1)+1e9*(cnt[lab]<least)==(((p-np.array(t))**2).sum(1)+1e9*(cnt[lab]<least)).min()][0]) for t in touch};log('pieces',sorted(cnt.tolist())[::-1][:8],'kept',[int(cnt[i]) for i in ids]);cut(s.o,~np.isin(lab,list(ids)))
        if close:s.close()
        return s
    def path(s,a,b,step=.04):
        """the shortest way over the surface from a to b: shows where a weapon or arm is still joined. None when they are apart"""
        import heapq
        p=co(s.o);e=s.edges();l=np.linalg.norm(p[e[:,0]]-p[e[:,1]],axis=1);nb=[[] for _ in p]
        for (i,j),d in zip(e.tolist(),l):nb[i].append((j,d));nb[j].append((i,d))
        near=lambda q:int(((p-np.array(q))**2).sum(1).argmin());A,B=near(a),near(b);best={A:0.};prev={};h=[(0.,A)]
        while h:
            d,i=heapq.heappop(h)
            if i==B:break
            if d>best[i]:continue
            for j,w in nb[i]:
                if d+w<best.get(j,1e9):best[j]=d+w;prev[j]=i;heapq.heappush(h,(d+w,j))
        if B not in best:log('path: apart');return None
        r=[B]
        while r[-1]!=A:r.append(prev[r[-1]])
        r=p[r[::-1]];out=[r[0]]
        for q in r:
            if np.linalg.norm(q-out[-1])>step:out.append(q)
        log('path',[tuple(q.round(2).tolist()) for q in out]);return out
    def close(s,relax=8):
        """fill every hole with a soft cap; the caps are marked, they carry no paint of their own"""
        o=s.o;b=bmesh.new();b.from_mesh(o.data);L=b.faces.layers.int.get('cap') or b.faces.layers.int.new('cap');b.edges.ensure_lookup_table();r=bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0)['faces'];n=len(r)
        if r:
            t=bmesh.ops.triangulate(b,faces=r)['faces']
            for _ in range(3):
                for f in t:f[L]=1
                e=[x for x in {x for f in t for x in f.edges} if all(f[L] for f in x.link_faces) and x.calc_length()>.03]
                if not e:break
                bmesh.ops.subdivide_edges(b,edges=e,cuts=1);bmesh.ops.triangulate(b,faces=[f for f in b.faces if len(f.verts)>3 and f[L]]);t=[f for f in b.faces if f[L]]
            v=[x for x in b.verts if x.link_faces and all(f[L] for f in x.link_faces)]
            for _ in range(relax):bmesh.ops.smooth_vert(b,verts=v,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
        # a cap has no paint of its own: every hole takes one texel of its rim, the one of middle brightness
        uv=b.loops.layers.uv.active;im=s.img['color'];SZ=im.size[0];px=pixels(im);todo={f for f in b.faces if f[L]}
        while todo:
            st=[todo.pop()];grp=list(st)
            while st:
                q=st.pop()
                for e in q.edges:
                    for g in e.link_faces:
                        if g in todo:todo.discard(g);st.append(g);grp.append(g)
            rim=[l[uv].uv.copy() for g in grp for v in g.verts for l in v.link_loops if not l.face[L]]
            if rim and uv:
                c=[px[int(np.clip(r[1]*SZ,0,SZ-1)),int(np.clip(r[0]*SZ,0,SZ-1))].sum() for r in rim];r=rim[int(np.argsort(c)[len(c)//2])]
                for g in grp:
                    for l in g.loops:l[uv].uv=r
        bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free();smooth(o);log('holes closed',n);return s
    # ------------------------------------------------ paint
    def atlas(s):
        """place and direction (sculpted pose) of every texel, from the map of the model"""
        if hasattr(s,'_at'):return s._at
        o=s.o;SZ=s.img['color'].size[0];m=o.data;m.calc_loop_triangles();T=np.empty(len(m.loop_triangles)*3,int);m.loop_triangles.foreach_get('loops',T);T=T.reshape(-1,3);uv=np.empty(len(m.loops)*2);m.uv_layers.active.data.foreach_get('uv',uv);uv=uv.reshape(-1,2)*SZ-.5;lv=np.empty(len(m.loops),int);m.loops.foreach_get('vertex_index',lv);p=co(o);nn=normals(o);P=np.zeros((SZ,SZ,3));N=np.zeros((SZ,SZ,3));on=np.zeros((SZ,SZ),bool)
        for t in T:
            a,b_,c=uv[t];x0,y0=np.floor(np.minimum(np.minimum(a,b_),c)-1).astype(int);x1,y1=np.ceil(np.maximum(np.maximum(a,b_),c)+1).astype(int);x0,y0=max(x0,0),max(y0,0);x1,y1=min(x1,SZ-1),min(y1,SZ-1);d=(b_[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b_[1]-a[1])
            if abs(d)<1e-9 or x1<x0 or y1<y0:continue
            X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));u=((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/d;v=((b_[0]-a[0])*(Y-a[1])-(X-a[0])*(b_[1]-a[1]))/d;e=1.2/np.sqrt(abs(d));k=(u>-e)&(v>-e)&(u+v<1+e)
            if not k.any():continue
            w=np.stack([1-u-v,u,v],-1)[k];q=lv[t];P[Y[k],X[k]]=w@p[q];N[Y[k],X[k]]=w@nn[q];on[Y[k],X[k]]=True
        s._at=(P,unit(N),on);return s._at
    def recolour(s,rule):
        P,N,on=s.atlas();c=lin(pixels(s.img['color']));o=pixels(s.img['orm']);cc,oo=rule(P[on],N[on],c[on],o[on]);c[on]=cc;o[on]=oo
        for k,a in(('color',srgb_(np.clip(c,0,1))),('orm',np.clip(o,0,1))):
            im=s.img[k];z=np.ones((*a.shape[:2],4),np.float32);z[:,:,:3]=a;n=D.images.new(s.name+'_'+k,im.size[0],im.size[1],alpha=False);n.colorspace_settings.name='sRGB' if k=='color' else 'Non-Color';n.pixels.foreach_set(z.ravel());n.pack();s.img[k]=n
        log('recoloured',int(on.sum()),'texels');return s
    @staticmethod
    def like(c,what,soft=.10):
        """0..1: how much a linear colour belongs to a family: green, brown, grey, red, blue, dark"""
        m=c.max(1);d=m-c.min(1);sat=d/np.maximum(m,1e-6);r,g,b=c.T
        return dict(green=ss(-.02,soft,(g-np.maximum(r,b))/np.maximum(m,1e-6)),red=ss(.35,.6,(r-np.maximum(g,b))/np.maximum(m,1e-6)),brown=ss(.12,.3,(r-b)/np.maximum(m,1e-6))*(g<=r),blue=ss(0,soft,(b-r)/np.maximum(m,1e-6)),grey=1-ss(.12,.3,sat),dark=1-ss(.02,.05,m))[what]
    def material(s):
        m=D.materials.new('K_'+s.name);m.use_nodes=True;t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');L=t.links.new
        def tex(k,cs):x=t.nodes.new('ShaderNodeTexImage');x.image=s.img[k];x.image.colorspace_settings.name=cs;return x.outputs[0]
        L(tex('color','sRGB'),b.inputs['Base Color']);q=t.nodes.new('ShaderNodeSeparateColor');L(tex('orm','Non-Color'),q.inputs[0]);L(q.outputs['Green'],b.inputs['Roughness']);L(q.outputs['Blue'],b.inputs['Metallic']);n=t.nodes.new('ShaderNodeNormalMap');L(tex('normal','Non-Color'),n.inputs['Color']);n.inputs['Strength'].default_value=s.cfg.get('bumps',1.);L(n.outputs[0],b.inputs['Normal']);return m
    # ------------------------------------------------ pose
    def joints(s):
        J=s.J;R=J.get('R',{});out={}
        for a,x in(('Left',1),('Right',-1)):
            for k in('CL','SH','EL','WR','HP','KN','AN','ball','toeEnd','HAND'):
                if x<0 and k in R:out[a+k]=np.array(R[k],float)
                elif k in J:out[a+k]=np.array(J[k],float)*[x,1,1]
        out['spine']=np.array(J['spine'],float);return out
    @staticmethod
    def segments(j,hands=True):
        sp=j['spine'];B={n:(sp[i],sp[i+1]) for i,n in enumerate(('Hips','Spine','Chest','UpperChest','Neck','Head'))}
        for a in('Left','Right'):
            for n,p,q in(('Shoulder','CL','SH'),('UpperArm','SH','EL'),('LowerArm','EL','WR'),('Hand','WR','HAND'),('UpperLeg','HP','KN'),('LowerLeg','KN','AN'),('Foot','AN','ball'),('Toes','ball','toeEnd')):
                if a+p in j and a+q in j:B[a+n]=(j[a+p],j[a+q])
        return B
    def heat(s,B,skip=()):
        """Blender's weights for bones B (name: head, tail) on the closed skin; far points that got none take the nearest"""
        ar=D.armatures.new('tmp');a=link(D.objects.new('tmp',ar));act(a);bpy.ops.object.mode_set(mode='EDIT')
        for n,(p,q) in B.items():
            if n in skip:continue
            e=ar.edit_bones.new(n);e.head=p;e.tail=q
        bpy.ops.object.mode_set(mode='OBJECT');o=s.o;o.vertex_groups.clear();act(o,[a]);C.view_layer.objects.active=a;bpy.ops.object.parent_set(type='ARMATURE_AUTO');n=[g.name for g in o.vertex_groups];M=np.zeros((len(o.data.vertices),len(n)))
        for v in o.data.vertices:
            for g in v.groups:M[v.index,g.group]=g.weight
        for m in list(o.modifiers):o.modifiers.remove(m)
        o.parent=None;o.vertex_groups.clear();D.objects.remove(a);D.armatures.remove(ar);t=M.sum(1);bad=np.nonzero(t<.02)[0];good=np.nonzero(t>=.02)[0];log('heat: points without weight',len(bad))
        if len(bad):
            p=co(o);kd=KDTree(len(good));[kd.insert(p[i],int(i)) for i in good];kd.balance()
            far=M.copy();[M.__setitem__(i,far[kd.find(p[i])[1]]) for i in bad]
        return n,M/M.sum(1)[:,None]
    def edges(s):e=np.empty(len(s.o.data.edges)*2,int);s.o.data.edges.foreach_get('vertices',e);return e.reshape(-1,2)
    def blur(s,x,k=.5,steps=1,share=None):
        e=s.edges();n=len(x);d=np.maximum(np.bincount(e.ravel(),minlength=n),1).reshape(-1,*[1]*(x.ndim-1));sh=k if share is None else k*np.asarray(share).reshape(-1,*[1]*(x.ndim-1))
        for _ in range(steps):a=np.zeros_like(x);np.add.at(a,e[:,0],x[e[:,1]]);np.add.at(a,e[:,1],x[e[:,0]]);x=x*(1-sh)+a/d*sh
        return x
    def repose(s,J,thick={},stiff=(),soften=6,mend=14,weights=None,lean=False):
        """take the model from the joints it was sculpted with to J (kit format). thick: {bone: (side, front)} or one number. stiff: [(test(points), bone)] keep plates in one piece.
        lean: turn the trunk with the spine of J too; normally it only moves and stretches, because spine points of two bodies never tilt alike.
        The weights stay with the model (s.W) for the light part."""
        A=s.joints();t=type(s).__new__(type(s));t.J=J;Bj=t.joints();
        for a in('Left','Right'): # hands as straight continuations when none are given
            for q in(A,Bj):
                if a+'HAND' not in q:q[a+'HAND']=q[a+'WR']+.45*(q[a+'WR']-q[a+'EL'])
        B0=s.segments(A);B1=s.segments(Bj);n,M=s.heat(B0);M=s.blur(M,.5,soften);p=co(s.o)
        for test,b in stiff:
            k=np.asarray(test(p),float)[:,None];e=np.zeros((1,len(n)));e[0,n.index(b)]=1;M=M*(1-k)+e*k
        if weights:M=np.asarray(weights(p,n,M),float)
        M/=M.sum(1)[:,None];s.names=n;s.W=M;s.p0=p.copy();out=np.zeros_like(p);G={}
        for i,b in enumerate(n):
            (a0,b0),(a1,b1)=B0[b],B1[b];y0=b0-a0;y1=b1-a1;L0,L1=np.linalg.norm(y0),np.linalg.norm(y1);R=np.array(Vector(y0).rotation_difference(Vector(y1)).to_matrix());
            if not lean and b in('Hips','Spine','Chest','UpperChest'):R=np.eye(3);a1=np.array([a1[0],Bj['spine'][:4,1].mean()+a0[1]-A['spine'][:4,1].mean(),a1[2]]);L1=abs(b1[2]-a1[2])*L0/max(abs(y0[2]),1e-6)
            th=thick.get(b,thick.get(b.replace('Left','').replace('Right',''),1.));th=(th,th) if np.isscalar(th) else th;u=y0/L0
            f=np.array([0,-1.,0]);f=unit(f-u*(f@u)) if abs(u[1])<.9 else unit(np.array([0,0,1.])-u*u[2]);w=np.cross(u,f);S=np.outer(u,u)*(L1/L0)+np.outer(f,f)*th[1]+np.outer(w,w)*th[0];X=R@S;G[b]=(X,a0,a1);out+=M[:,i:i+1]*((p-a0)@X.T+a1)
        # joints lose volume or fold when weights mix: rebuild the small shapes there from the smoothed large one
        X=np.stack([G[b][0] for b in n]);Xm=np.einsum('vb,bij->vij',M,X);far=np.einsum('vb,vb->v',M,((X[None]-Xm[:,None])**2).sum((2,3)));k=ss(.01,.09,s.blur(far,.5,3));N0=p-s.blur(p,.5,mend);base=s.blur(out,.5,mend);D0=np.einsum('vij,vj->vi',Xm,N0);out=out*(1-k[:,None])+(base+D0)*k[:,None];put(s.o,out);s.J1=J;log('reposed, points mended',int((k>.3).sum()));return s
    def move(s,fn):
        """fn(points now, points as sculpted, normals)->points: your own reshaping"""
        put(s.o,fn(co(s.o),s.p0 if s.p0 is not None else co(s.o),normals(s.o)));return s
    # ------------------------------------------------ result
    def parts(s,name,triangles,ray=(.006,.02),uv=1.,dense=None,src=(),drop_=None):
        """H_<name> with its own paint, L_<name> reduced with weights. dense(points)->0..1 keeps more triangles there; drop_(points) removes light skin that is hidden under other parts"""
        from skeleton import setw
        o=s.o;h=link(o.copy());h.data=o.data.copy();h.name=h.data.name='H_'+name;h.data.materials.clear();h.data.materials.append(s.material());h.data.polygons.foreach_set('material_index',[0]*len(h.data.polygons));smooth(h)
        l=dup(o,'L_'+name);l.vertex_groups.clear()
        if drop_:drop(l,drop_)
        for i,b in enumerate(s.names):g=l.vertex_groups.new(name='w_'+b)
        q=co(l);kd=KDTree(len(o.data.vertices));[kd.insert(v,i) for i,v in enumerate(co(o))];kd.balance();nT=tris(l)
        if nT>triangles:
            dn=np.zeros(len(q)) if dense is None else np.clip(dense(q),0,1);g=l.vertex_groups.new(name='d')
            for i,x in enumerate(1-.85*dn):g.add([i],float(x),'REPLACE')
            mod(l,'DECIMATE',ratio=triangles/nT,vertex_group='d',vertex_group_factor=1.)
        l.vertex_groups.clear();q=co(l);R=np.zeros((len(q),len(s.names)))
        for i,v in enumerate(q):
            for c,j,d in kd.find_n(v,3):R[i]+=s.W[j]/(d+.002)
        R/=R.sum(1)[:,None];setw(l,{b:R[:,i] for i,b in enumerate(s.names) if R[:,i].max()>.004});smooth(l);tag(l,['H_'+name,*src],ray,uv);l['J']=json.dumps({k:np.asarray(v).tolist() if not isinstance(v,(dict,float)) else v for k,v in s.J1.items()});D.objects.remove(o);log(l.name,tris(l),'triangles');return h,l
def apose(J,arms=1.):
    """joints J with both arms in the kit's rest pose (the directions of Dhira, whom all movements are written for), lengths kept. For repose() without a donor body"""
    from human import DJ,HANDF
    K={k:v for k,v in J.items() if k!='R'};v=lambda k:np.array(J[k],float);d=lambda a,b:unit(np.subtract(DJ[b],DJ[a]));SH=v('SH');EL=SH+d('SH','EL')*np.linalg.norm(v('EL')-SH)*arms;WR=EL+d('EL','WR')*np.linalg.norm(v('WR')-v('EL'))*arms;K.update(EL=EL.tolist(),WR=WR.tolist(),aF=unit(HANDF[0]).tolist(),aS=unit(HANDF[1]).tolist(),pN=unit(HANDF[2]).tolist())
    if 'HAND' in J:K['HAND']=(WR+unit(HANDF[0])*np.linalg.norm(v('HAND')-v('WR'))).tolist()
    return K
def own_face(h,l,F,name='Face'):
    """a living face for a head that keeps its own looks: splits the head off L_Own as L_Face, cuts the lips apart, sets eyeballs, lids and a dark mouth with teeth, adds the 9 face shapes.
    F (metres, on the finished body, left side): head(points)->True for the head; eye=[x,y,z] centre of the eyeball, r radius (it should stand a few mm out of the skin), mouth=[[0,y,z],[x,y,z]] middle and corner of the line between the lips;
    brow=z of the brows, chin=z of the lowest chin point, jaw(points)->True for tusks and teeth above the line that belong to the lower jaw, skin, iris, white='#rrggbb', open=.05 how far the mouth opens.
    Returns the parts to merge into 'Face'. Joints EYE and ER for Rig are F['eye'], F['r']"""
    from skeleton import getw,setw
    M0,M1=np.array(F['mouth'],float);E=np.array(F['eye'],float);R=float(F['r']);u=R/.022;cx=M1[0];gap=F.get('open',.05);k=float(M1[2]-M0[2])/cx;zl=lambda x:M0[2]+k*np.abs(x);made=[]
    # split the head off; its shading runs on over the seam
    nv=normals(l);kd=KDTree(len(nv));[kd.insert(v,i) for i,v in enumerate(co(l))];kd.balance();g=dup(l,'L_'+name);t=lambda o:np.asarray(F['head'](np.array([q.center for q in o.data.polygons])),bool)
    for o,inv in((l,False),(g,True)):
        kill=t(o)!=inv;b=bmesh.new();b.from_mesh(o.data);b.faces.ensure_lookup_table();bmesh.ops.delete(b,geom=[b.faces[i] for i in np.nonzero(kill)[0]],context='FACES');b.to_mesh(o.data);b.free()
    near=lambda q:abs(q.calc_center_median().x)<cx*1.6 and q.calc_center_median().y<M1[1]+.03*u and abs(q.calc_center_median().z-zl(q.calc_center_median().x))<.06*u
    b=bmesh.new();b.from_mesh(g.data)
    def cutp(c,n,test):f=[q for q in b.faces if test(q)];return [q for q in bmesh.ops.bisect_plane(b,geom=list({v for q in f for v in q.verts})+list({e for q in f for e in q.edges})+f,dist=1e-5,plane_co=c,plane_no=n)['geom_cut'] if isinstance(q,bmesh.types.BMEdge) and not q.is_boundary]
    for x in(0,cx,-cx):cutp((x,0,0),(1,0,0),near) # edges exactly at the middle and the corners, then one straight cut for each half of the mouth
    lips=[]
    for x in(1,-1):lips+=cutp(M0,Vector((-k*x,0,1)).normalized(),lambda q:near(q) and 0<q.calc_center_median().x*x<cx)
    lips=[e for e in lips if all(abs(v.co.x)<cx+1e-4 for v in e.verts)];bmesh.ops.split_edges(b,edges=lips);b.to_mesh(g.data);b.free();log('lip edges',len(lips))
    p=co(g);side=np.zeros(len(p));cnt=np.zeros(len(p))
    for q in g.data.polygons:
        s=np.sign(q.center[2]-zl(q.center[0]))
        for v in q.vertices:side[v]+=s;cnt[v]+=1
    low=side<0;jw=np.asarray(F['jaw'](p),bool) if F.get('jaw') else np.zeros(len(p),bool);low=low|jw;bra=np.array(F.get('brow',E[2]+R*1.2));ch=F.get('chin',M0[2]-.07*u);hinge=np.array([0,M1[1]+.075*u,M0[2]+.02*u]);ang=np.arcsin(min(.6,gap/abs(M0[1]-hinge[1])))
    G=lambda q,c,r:np.exp(-(((np.c_[np.abs(q[:,0]),q[:,1:]]-np.array(c))/np.array(r))**2).sum(1))
    def field(q,low,s):
        """shift of the points q for face shape s"""
        d=np.zeros_like(q);ax=np.abs(q[:,0]);sg=np.sign(q[:,0]);dz=q[:,2]-zl(q[:,0]);inside=ss(1.25,.95,ax/cx);front=ss(M1[1]+.07*u,M1[1]+.01*u,q[:,1])*ss(ch-.05*u,ch-.005*u,q[:,2])
        w=np.where(low,1,0)*inside+(1-inside)*ss(.02*u,-.045*u,dz);w=w*front;w=np.where(low&(ax<cx*.98),np.maximum(w,.0)*(1-.55*ss(.75,1,ax/cx)*ss(-.02*u,0,dz)),w)
        def jaw(a):c,s_=np.cos(ang*a*w),np.sin(ang*a*w);y,z=q[:,1]-hinge[1],q[:,2]-hinge[2];return np.c_[0*y,y*c-z*s_-y,y*s_+z*c-z]
        lip=np.exp(-(dz/(.018*u))**2)*front;cor=G(q,M1,(.022*u,.03*u,.020*u))*front;bi=G(q,(E[0]*.45,E[1]-R,bra),(.022*u,.05*u,.014*u));bo=G(q,(E[0]*1.35,E[1]-R,bra),(.024*u,.05*u,.015*u))
        Z=lambda a:np.c_[0*a,0*a,a*u];X=lambda a:np.c_[sg*a*u,0*a,0*a]
        if s=='MouthOpen':d=jaw(1)
        if s=='MouthO':d=jaw(.6)+X(-.010*lip*ss(.2,1,ax/cx))+np.c_[0*w,-.006*u*lip*inside,0*w]
        if s=='Smile':d=Z(.015*cor)+X(.010*cor)+Z(.004*G(q,(E[0]*1.2,E[1]-R,E[2]-R*1.7),(.02*u,.04*u,.012*u)))
        if s=='Sad':d=Z(-.012*cor+.010*bi-.004*bo)
        if s=='BrowUp':d=Z(.008*(bi+bo))
        if s=='Angry':d=Z(-.014*bi+.004*bo-.006*cor)+X(-.006*bi)+np.c_[0*w,-.004*u*bi,0*w]+Z(.004*G(q,(.012*u,M0[1],(M0[2]+E[2])/2),(.012*u,.05*u,.012*u)))
        return d
    N=['BlinkLeft','BlinkRight','EyesWide','MouthOpen','MouthO','Smile','Sad','BrowUp','Angry']
    def keys(o,fn):
        q=co(o);o.shape_key_add(name='Basis',from_mix=False)
        for s in N:K=o.shape_key_add(name=s,from_mix=False);K.data.foreach_set('co',(q+fn(q,s)).ravel());K.value=0
        o.active_shape_key_index=0;made.append(o)
    keys(g,lambda q,s:field(q,low,s));tag(g,json.loads(l['src']),tuple(l['ray']),F.get('uv',2.));h_n=[nv[kd.find(v)[1]] if not (low[i] and abs(v[0])<cx and abs(v[2]-zl(v[0]))<.004*u) else None for i,v in enumerate(p)]
    # eyeballs
    skin,iris,white=(hexc(F.get(a,b)) for a,b in(('skin','#46586e'),('iris','#ff9a12'),('white','#c9a13e')))
    def ball(nm,nu,nv_,rr,c0):
        V=[];Q=[]
        for x in(1,-1):
            o0=len(V)
            for j in range(nv_+1):
                for i in range(nu):a,t_=2*np.pi*i/nu,np.pi*.62*j/nv_;V.append(c0*[x,1,1]+rr*np.array([np.sin(t_)*np.cos(a),-np.cos(t_),np.sin(t_)*np.sin(a)]))
            Q+=[(o0+j*nu+i,o0+j*nu+(i+1)%nu,o0+(j+1)*nu+(i+1)%nu,o0+(j+1)*nu+i) for j in range(nv_) for i in range(nu)]
        return mesh(nm,V,Q)
    he=ball('H_Eyes',64,40,R,E);le=ball('L_Eyes',14,5,R,E)
    def eye(q,n):x=(np.abs(q[:,0])-E[0])/R;z=(q[:,2]-E[2])/R;r=np.hypot(x,z);c=np.where((r<.55)[:,None],iris*(.55+.6*ss(.1,.5,r))[:,None],white);c=np.where((np.abs(r-.55)<.06)[:,None],iris*.15,c);c=np.where((r<.22)[:,None],.004,c);return np.where((np.hypot(x+.2,z-.25)<.11)[:,None],1.,c)
    paint(he,eye,'Eye');tag(le,['H_Eyes'],(.003,.008),1.4);setw(le,{'LeftEye':(co(le)[:,0]>0)*1.,'RightEye':(co(le)[:,0]<=0)*1.});keys(le,lambda q,s:0*q)
    # lids: shells round the ball that turn over it
    tilt=F.get('lid',.30)
    def lids(nm,nu,nv_):
        V=[];Q=[];K=[]
        for x in(1,-1):
            for up in(1,-1):
                o0=len(V)
                for j in range(nv_+1):
                    for i in range(nu+1):b=np.pi*(i/nu);el=np.radians(105)*j/nv_;V.append((el,b));K.append((x,up,j/nv_))
                Q+=[tuple((o0+j*(nu+1)+i,o0+j*(nu+1)+i+1,o0+(j+1)*(nu+1)+i+1,o0+(j+1)*(nu+1)+i)[::x*up]) for j in range(nv_) for i in range(nu)]
        V=np.array(V);K=np.array(K);rr=R*np.where(K[:,1]>0,1.07,1.05)
        def place(op): # op: opening of the upper lid as a share of the ball, lower follows
            a=np.where(K[:,1]>0,np.arcsin(np.clip(op,-1,1)),np.arcsin(.45*np.clip(op,0,1)+.10*np.minimum(op,.0)))+V[:,0];x_=np.cos(V[:,1]);s_=np.sin(V[:,1]);return E*np.c_[K[:,0],1+0*a,1+0*a]+rr[:,None]*np.c_[x_,-s_*np.cos(a),K[:,1]*s_*np.sin(a)]
        return V,Q,K,place
    V,Q,K,place=lids('L',10,5);rest=place(tilt);o=mesh('L_Lids',rest,Q);V2,Q2,K2,place2=lids('H',40,20);ho=mesh('H_Lids',place2(tilt),Q2);paint(ho,lambda q,n:skin*(.75+.0*q[:,:1])*np.where(K2[:,2:]<.10,.25,1.),'Hide');tag(o,['H_Lids'],(.004,.012),.8);setw(o,{'Head':np.ones(len(rest))})
    def lid(q,s):
        op={'BlinkLeft':-.12,'BlinkRight':-.12,'EyesWide':tilt+.35,'Angry':tilt-.18,'Sad':tilt-.12,'Smile':tilt-.10,'BrowUp':tilt+.12}.get(s)
        if op is None:return 0*q
        d=place(op)-rest;return d*((K[:,:1]>0) if s=='BlinkLeft' else (K[:,:1]<0) if s=='BlinkRight' else 1)
    keys(o,lid)
    # mouth: a dark pocket and two rows of teeth behind the lips
    def pocket(nu,nv_):
        V=[];Q=[]
        for up in(1,-1):
            o0=len(V)
            for j in range(nv_+1):
                for i in range(nu+1):
                    a=np.pi*i/nu;t_=j/nv_;x=-np.cos(a)*cx*.97*(1-.35*t_);y=M1[1]+(M0[1]-M1[1])*np.sin(a)+.007*u+t_*.05*u;V.append((x,y,zl(x)+up*(.022*u*np.sin(np.pi*min(1,t_*1.15))*np.sin(a)-.0005*(j==0))))
            Q+=[tuple((o0+j*(nu+1)+i,o0+j*(nu+1)+i+1,o0+(j+1)*(nu+1)+i+1,o0+(j+1)*(nu+1)+i)[::up]) for j in range(nv_) for i in range(nu)]
        return V,Q
    def rows(n,fine):
        V=[];Q=[]
        for up in(1,-1):
            for i in range(n):
                a=np.pi*(.14+.72*(i+.5)/n);wd=cx*.62/n*(1.25 if i in(1,n-2) else 1.);x=-np.cos(a)*cx*.92;y=M1[1]+(M0[1]-M1[1])*np.sin(a)+.011*u;z=zl(x);ln=(.017 if i in(1,n-2) else .011)*u;o0=len(V);tx=np.array([np.sin(a),-np.cos(a)*.6]);b=[(-1,1,.0),(1,1,.0),(1,-1,.0),(-1,-1,.0)];base_=z+up*.012*u
                for sx,sy,_ in b:V.append((x+sx*wd*tx[0],y+sx*wd*tx[1]+sy*.003*u,base_))
                for sx,sy,_ in b:V.append((x+sx*wd*.55*tx[0],y+sx*wd*.55*tx[1]+sy*.0015*u,base_-up*ln))
                Q+=[(o0+4,o0+5,o0+6,o0+7),*[(o0+c,o0+(c+1)%4,o0+4+(c+1)%4,o0+4+c) for c in range(4)]]
        return V,Q
    tn=F.get('teeth',8);pv,pq=pocket(12,4);tv,tq=rows(tn,0);nP=len(pv);o=mesh('L_Mouth',[*pv,*tv],[*pq,*[tuple(i+nP for i in q) for q in tq]]);half=np.array([True]*(nP//2)+[False]*(nP//2)+[True]*(len(tv)//2)+[False]*(len(tv)//2));b=bmesh.new();b.from_mesh(o.data);b.faces.ensure_lookup_table();bmesh.ops.recalc_face_normals(b,faces=[f for f in b.faces if f.index>=len(pq)]);b.to_mesh(o.data);b.free();hm=link(o.copy());hm.data=o.data.copy();hm.name=hm.data.name='H_Mouth';isT=np.arange(nP+len(tv))>=nP;paint(hm,lambda q,n:np.where(isT[:,None],hexc(F.get('teeth_colour','#d8c9a0')),hexc('#3a1216')),'Paint');hm['no_shadow']=1;tag(o,['H_Mouth'],(.002,.006),.5,shade=['H_Mouth']);setw(o,{'Head':np.ones(len(o.data.vertices))});keys(o,lambda q,s:field(q,~half,s))
    for q in made:log('face part',q.name,tris(q))
    return made
def stored(part='L_Own'):o=D.objects[part];J=json.loads(o['J']);del o['J'];return J
def stiff(o,test,bone):
    """these points follow one bone only: plates, buckles, spikes"""
    from skeleton import getw,setw
    n,M=getw(o);k=np.asarray(test(co(o)),float);w={b:M[:,i]*(1-k) for i,b in enumerate(n)};w[bone]=w.get(bone,0)+k;setw(o,w);return o
def ruler(path,height,out,sole=None,crown=None):
    """front, side and back with lines every 10 cm"""
    from studio import studio,shot,sheet
    clean();m=Model(dict(model=os.path.abspath(path),height=height,sole=sole,crown=crown));m.o.data.materials.clear();m.o.data.materials.append(m.material());studio(6);[setattr(D.objects[n],'hide_render',True) for n in('Floor',)];C.scene.world.node_tree.nodes['Background'].inputs[1].default_value=.8 if 'Background' in C.scene.world.node_tree.nodes else .8
    for l in[o for o in D.objects if o.type=='LIGHT']:l.data.energy*=1.6
    mt=D.materials.new('line');mt.use_nodes=True;b=mt.node_tree.nodes[0] if mt.node_tree.nodes[0].bl_idname=='ShaderNodeBsdfPrincipled' else next(n for n in mt.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');b.inputs['Emission Color'].default_value=(1,.8,.1,1);b.inputs['Emission Strength'].default_value=.7;p=co(m.o);W=max(np.abs(p[:,:2]).max(),height*.4)+.05;top=p[:,2].max();f=[]
    G=[]
    def bar(a,b_,w=.0016):
        c=(np.array(a)+b_)/2;d=np.abs(np.subtract(b_,a))/2+w;o=mesh('bar',[(c[0]+x*d[0],c[1]+y*d[1],c[2]+z*d[2]) for x in(-1,1) for y in(-1,1) for z in(-1,1)],[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]);o.data.materials.append(mt);G.append(o)
    def text(t,c,r):
        q=D.curves.new('t','FONT');q.body=t;q.size=.045;q.align_x='CENTER';o=link(D.objects.new('t',q));o.location=c;o.rotation_euler=r;q.materials.append(mt);G.append(o)
    cam=D.objects['Cam'];cam.data.type='ORTHO';cam.data.ortho_scale=max(2*W,top+.16)
    for v in('front','side','back'):
        for o in G:D.objects.remove(o)
        G.clear();r=(np.pi/2,0,{'front':0,'side':np.pi/2,'back':np.pi}[v]);at=(lambda a,z,d=0:(a,-W+d,z)) if v=='front' else (lambda a,z,d=0:(W-d,a,z)) if v=='side' else (lambda a,z,d=0:(a,W-d,z))
        for i in range(int(top*10)+1):bar(at(-W,i/10),at(W,i/10),.0016 if i%5 else .003);text('%.1f'%(i/10),at(-W+.05 if v!='back' else W-.05,i/10+.005),r)
        for i in range(-int(W*10),int(W*10)+1):bar(at(i/10,0),at(i/10,top),.0016 if i else .003);text(('%.1f'%(i/10)).replace('0.','.'),at(i/10,-.05),r)
        q=out[:-4]+'_%s.png'%v;shot(q,{'front':(0,-6,top/2-.02),'side':(6,0,top/2-.02),'back':(0,6,top/2-.02)}[v],(0,0,top/2-.02),50,(900,int(900*(top+.16)/(2*W))));f.append(q);C.scene.render.resolution_x=900
    sheet(out,f,3)
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]
    if a[0]=='ruler':k=dict(x.split('=') for x in a[4:]);ruler(a[1],float(a[2]),a[3],**{q:float(v) for q,v in k.items()})
