# match.py: builds the head and renders it beside the client's sheet.   Blender -b --factory-startup -P match.py -- <out.png> words...
# words: main side calm fierce blink talk front clay; hair crown gold strap (parts); spp<number>; x<scale>
import sys,os,time,json,numpy as np,bpy
HERE=os.path.dirname(os.path.abspath(__file__));KIT=os.environ.get('KIT',HERE+'/../../kit');sys.path[:0]=[KIT,HERE]
from human import *;from studio import *;import look,skin
a=sys.argv[sys.argv.index('--')+1:];out=a[0];on=set(a[1:]);t0=time.time();clean();h=human('Lak',**look.BODY,scalp='cap');b=base();c0,U,Y0=h.chin
num=lambda k,d:float(next((w[len(k):] for w in a[1:] if w.startswith(k) and w[len(k):].replace('.','').replace('-','').isdigit()),d))
mat=skin.skin_material(h)
skin.tint(h);skin.photo_map(h);skin.fierce(h)
for n in('Head','Body'):o=h.H[n];o.data.materials[0]=mat;skin.attr(o,'Shine',skin.shine(units_of(h,co(o)),None) if n=='Head' else np.zeros(len(o.data.vertices)))
las=h.L['Lashes'];paint(las,hexc(h.look['lash']),'Hide');parts={}
if on&{'hair','crown','gold','strap'} or 'tilak' in on or 'clay' not in on:
    import crown;crown.tilak(h)
if 'hair' in on:import hair;parts['hair']=hair.wear(h)
if 'crown' in on:parts['crown']=crown.crown(h)
if 'gold' in on:import jewels;parts['gold']=jewels.wear(h)
if 'strap' in on:import jewels;parts['strap']=jewels.strap(h)
print('INFO build s',round(time.time()-t0,1))
def retilak(k):
    if 'H_Tilak' in D.objects:D.objects.remove(D.objects['H_Tilak'],do_unlink=True);crown.tilak(h)
q=next(n for n in h.H['Eyes'].data.materials[0].node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Coat Weight'].default_value=.35;q.inputs['Specular IOR Level'].default_value=.25
F=skin.Faces(h,(retilak,)+((lambda k:skin.hairs(h,k),) if 'clay' not in on else ()))
for o in D.objects:
    if o.name.startswith('L_'):o.hide_render=True
s=bpy.context.scene;studio(int(num('spp',16)));s.cycles.transparent_max_bounces=48;s.cycles.max_bounces=6;s.cycles.use_adaptive_sampling=True;s.view_settings.view_transform='Standard';s.view_settings.look='None';s.view_settings.exposure=num('exp',0)
for o in D.objects:
    if o.type=='LIGHT' or o.name=='Floor':o.hide_render=True
rig=link(D.objects.new('Lamps',None));rig.location=(0,0,0)
def lamp(e,col,size,p,gl=1.):
    L=D.lights.new('n','AREA');L.energy=e;L.color=col;L.size=size;L.specular_factor=gl;o=link(D.objects.new('n',L));t=Vector((0,0,h.J['EYE'][2]-.05));o.location=Vector(p)+t;o.rotation_euler=(-Vector(p)).to_track_quat('-Z','Y').to_euler();o.parent=rig;o.visible_glossy=gl>.5
lamp(52,(1,.93,.83),.55,(-1.30,-1.35,1.25));lamp(9,(1,.80,.66),1.6,(1.7,-1.2,-.1),.3);lamp(9,(1,.80,.58),.4,(1.25,.85,.35));lamp(16,(1,.88,.74),.6,(-1.5,.7,.6))
w=next(n for n in s.world.node_tree.nodes if n.bl_idname=='ShaderNodeBackground');w.inputs[0].default_value=(.95,.86,.74,1);w.inputs[1].default_value=.22
if 'clay' in on:m=D.materials.new('Clay');m.use_nodes=True;q=next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Base Color'].default_value=(.45,.43,.41,1);q.inputs['Roughness'].default_value=.6;bpy.context.view_layer.material_override=m
cam=s.camera;s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
def render(n):s.render.filepath=out[:-4]+'_%s.png'%n;bpy.ops.render.render(write_still=True)
def ortho(n,cx,cz,wd,hg,scale,rot=0):
    """window in sheet units (from the middle line or from D=0, above the chin). rot: how far he turns to his left; 90 = profile facing right"""
    cam.data.type='ORTHO';rig.rotation_euler=(0,0,np.radians(-62 if rot==90 else 0));s.render.resolution_x,s.render.resolution_y=int(wd*scale),int(hg*scale);cam.data.shift_x=cam.data.shift_y=0;cam.data.ortho_scale=max(wd,hg)*U;r=np.radians(rot);d=np.array([-np.sin(r),-np.cos(r),0]);rt=np.array([np.cos(r),-np.sin(r),0]);ce=np.array([0,Y0,c0+cz*U])+rt*cx*U;cam.location=ce+d*3;cam.rotation_euler=(pi/2,0,-r);render(n)
# ---- the main drawing: find the camera from landmarks (pixels of the whole sheet)
P=h.P;E=np.array(h.J['EYE']);R=h.J['ER'];R_=lambda p:p*[-1,1,1]
def pick(X,H,front=True):
    q=units_of(h,P);k=np.nonzero(b.on(['head']))[0];return P[k[np.argmin((q[k,0]-X)**2+(q[k,1]-H)**2+.02*q[k,2])]]
nn=b.limit(b.V);ear=np.nonzero(b.on(['head'])&(earzone(h.n0)>.5)&(h.n0[:,0]<0))[0];eb=ear[np.argmax(P[ear,1])];rm={x:np.array(b.rim[x]) for x in'LR'}
inn=lambda x:P[rm[x][np.argmin(np.abs(P[rm[x],0]))]];ex=lambda x:P[rm[x][np.argmax(np.abs(P[rm[x],0]))]]
LM=[(R_(E)+[0,-R,0],(304.3,521),2),(E+[0,-R,0],(429.3,523),2),(inn('R'),(337.7,530),1),(inn('L'),(401.7,529),1),(ex('R'),(268,522),.7),(ex('L'),(461.7,521.7),.7),(P[297],(376.5,597),1),(P[343],(381,623),1),(P[7272]*[-1 if P[7272][0]>0 else 1,1,1],(311.5,660.5),1),(P[7272]*[1 if P[7272][0]>0 else -1,1,1],(415.3,662.5),1),(P[466],(376,648),1),(P[780]+[0,-.012,0],(368,745),1),(P[eb],(143,533),.5)]
Q=np.array([l[0] for l in LM]);T=np.array([l[1] for l in LM]);Wt=np.array([l[2] for l in LM]);ce0=np.array([0,Y0+.01,c0+150*U])
def proj(v,p):
    yaw,pitch,roll,f,cx,cy=v;dist=1.35;r=np.radians(yaw);e=np.radians(pitch);d=np.array([-np.sin(r)*np.cos(e),-np.cos(r)*np.cos(e),np.sin(e)]);rt=np.array([np.cos(r),-np.sin(r),0]);up=np.cross(rt,-d);q=np.asarray(p)-ce0;z=dist-q@d;x=q@rt/z*dist/U*f;y=q@up/z*dist/U*f;t=np.radians(roll);return np.c_[cx+x*np.cos(t)-y*np.sin(t),cy-(x*np.sin(t)+y*np.cos(t))]
v=np.array([14.,0,0,1.,367,600.])
for _ in range(40):
    r0=((proj(v,Q)-T)*Wt[:,None]).ravel();J=np.array([(((proj(v+d,Q)-T)*Wt[:,None]).ravel()-r0)/1e-3 for d in np.eye(6)*1e-3]).T;v=v-np.linalg.solve(J.T@J+np.eye(6)*1e-6,J.T@r0)*.7
print('INFO camera yaw %.1f pitch %.1f roll %.1f f %.3f'%tuple(v[:4]),'errors',[(round(float(x),1),round(float(y),1)) for x,y in proj(v,Q)-T])
def main(n,box,scale):
    yaw,pitch,roll,f,cx,cy=v;dist=1.35;rig.rotation_euler=(0,0,np.radians(-yaw*.6));r=np.radians(yaw);e=np.radians(pitch);d=np.array([-np.sin(r)*np.cos(e),-np.cos(r)*np.cos(e),np.sin(e)]);wd,hg=box[2]-box[0],box[3]-box[1];s.render.resolution_x,s.render.resolution_y=int(wd*scale),int(hg*scale);cam.data.type='PERSP';big=max(wd,hg);cam.data.sensor_width=36;cam.data.lens=36*dist*f/U/big
    cam.location=ce0+d*dist;cam.rotation_mode='QUATERNION';from mathutils import Matrix
    qv=Vector(-d).to_track_quat('-Z','Y');cam.rotation_quaternion=qv@Matrix.Rotation(np.radians(-roll),4,'Z').to_quaternion();cam.data.shift_x=(((box[0]+box[2])/2)-cx)/big;cam.data.shift_y=-(((box[1]+box[3])/2)-cy)/big;render(n);cam.rotation_mode='XYZ'
def bare(v):
    for o in cr:o.hide_render=v
    k=getattr(getattr(sys.modules.get('crown'),'crown',None),'ring',None)
    if k:
        for n,p in (k.free if v else k.tight).items():put(D.objects[n],p)
X=num('x',1.);cr=[o for o in D.objects if o.name.startswith('C_')];pt=np.array([units_of(h,P[ear])[:,k] for k in(1,2)]);print('INFO ear H',pt[0].min().round(),pt[0].max().round(),'D',pt[1].min().round(),pt[1].max().round())
if 'main' in on:F.set();main('main',(40,131,606,1010),X)
if 'close' in on:F.set();main('close',(190,430,490,760),X*2)
if 'side' in on:F.set();ortho('side',104-(799.3-690)*2.61,(347.2-277)*2.61,240*2.61,312*2.61,X*.75,90)
if 'front' in on:F.set();bare(True);ortho('front',0,60,640,1000,X*.8);bare(False)
SM=(0,(988.6-890)*2.62,210*2.62,280*2.62,X)
for n,k in look.FACES.items():
    if n in on:bare(True);F.set(**k);ortho(n,*SM);bare(False)
if 'q' in on:F.set();ortho('q',0,150,620,820,X*.75,35)
if 'back' in on:F.set();ortho('back',0,150,620,820,X*.75,180)
