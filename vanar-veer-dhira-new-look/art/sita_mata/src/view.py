# view.py: pictures beside the sheet. Blender -b -P view.py -- <out folder/name> words...
# words: hair gold veil jasmine = parts; clay = grey; views: front side main quarter faces close; spp24, px1.6
import sys,os;KIT=os.environ.get('KIT',os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../kit'));sys.path[:0]=[KIT,os.path.dirname(os.path.abspath(__file__))]
from human import *;from studio import studio;import sita,look,json
a=sys.argv[sys.argv.index('--')+1:];out=a[0];num=lambda k,d:float(next((w[len(k):] for w in a if w.startswith(k) and w[len(k):].replace('.','').replace('-','').isdigit()),d));h=sita.make(a)
U,z0=h.chin[1],h.chin[0];Y0=h.chin[2];s=bpy.context.scene;studio(int(num('spp',16)))
for o in D.objects:
    if o.type=='LIGHT':o.hide_render=True
    if o.name.startswith('L_'):o.hide_render=o.name!='L_Lashes' or 'clay' in a
D.objects['Floor'].hide_render=True;las=D.objects.get('L_Lashes');
if las:paint(las,hexc(h.look['lash']),'Hide')
def lamps(turn):
    """soft warm key from the picture's upper left, weak cool-warm fill, a little rim"""
    for o in [o for o in D.objects if o.name.startswith('n_')]:D.objects.remove(o,do_unlink=True)
    r=np.radians(turn);R=np.array([[np.cos(r),-np.sin(r),0],[np.sin(r),np.cos(r),0],[0,0,1]])
    for e,c,size,p in((num('key',34),(1,.925,.82),.55,(-.95,-1.45,1.25)),(num('fill',5.),(1,.90,.82),1.5,(1.6,-1.3,-.1)),(9,(1,.76,.52),.45,(1.15,.95,.55)),(5,(1,.86,.70),.6,(-1.4,.9,.7))):
        L=D.lights.new('n_','AREA');L.energy=e;L.color=c;L.size=size;o=D.objects.new('n_',L);s.collection.objects.link(o);t=np.array([0,Y0+.05,h.J['EYE'][2]-.04]);p=R@np.array(p);o.location=t+p;o.rotation_euler=Vector(-p).to_track_quat('-Z','Y').to_euler()
w=next(n for n in s.world.node_tree.nodes if n.bl_idname=='ShaderNodeBackground');w.inputs[0].default_value=(.95,.86,.74,1);w.inputs[1].default_value=num('amb',.36);s.view_settings.view_transform='Standard';s.view_settings.look='None';s.view_settings.exposure=num('exp',0)
s.cycles.transparent_max_bounces=32;s.cycles.max_bounces=5
if 'clay' in a:m=D.materials.new('Clay');m.use_nodes=True;q=next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Base Color'].default_value=(.45,.42,.39,1);q.inputs['Roughness'].default_value=.6;bpy.context.view_layer.material_override=m
cam=s.camera;cam.data.type='ORTHO';s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
def view(n,cx,cz,wd,hg,scale,rot=0,pitch=0.,roll=0.,light=None,dy=0):
    """rot: degrees the camera walks round her; 90 = her left side (she looks to the picture's left), negative = her right side. cx, cz: middle of the picture, units from the point (0, Y0+dy, chin)"""
    lamps(rot*.75 if light is None else light);s.render.resolution_x,s.render.resolution_y=int(round(wd*scale)),int(round(hg*scale));cam.data.ortho_scale=max(wd,hg)*U;r=np.radians(rot);pt=np.radians(pitch);d=np.array([np.sin(r)*np.cos(pt),-np.cos(r)*np.cos(pt),np.sin(pt)]);q=Vector(-d).to_track_quat('-Z','Y');M=np.array(q.to_matrix());t=np.radians(roll);x=M[:,0]*np.cos(t)+M[:,1]*np.sin(t);y=-M[:,0]*np.sin(t)+M[:,1]*np.cos(t);ce=np.array([0,Y0+dy*U,z0])+x*cx*U+y*cz*U;cam.location=ce+d*3
    from mathutils import Matrix;cam.rotation_euler=Matrix(np.c_[x,y,M[:,2]].tolist()).to_euler();s.render.filepath=out+'_%s.png'%n;bpy.ops.render.render(write_still=True)
MAIN=look.MAIN if hasattr(look,'MAIN') else dict(rot=-28,pitch=0,roll=0,cx=0,cz=60,wd=600,hg=900)
k=num('px',1.)
H=h.H['Head'];p0=co(H);H0=h.H['Mouth'];m0=co(H0);ties=[(o,co(o),json.loads(o['tie'])) for o in D.objects if 'tie' in o]
def show(key):
    """put a face on: amounts of the kit's face shapes; jewels, marks and brows follow the skin"""
    dl=sum((h.D[q]*v for q,v in key.items()),0*h.P);put(H,p0+h.move(dl))
    if hasattr(h,'mouthmove'):put(H0,m0+sum((h.mouthmove(q)*v for q,v in key.items()),0*m0))
    for o,p1,t in ties:put(o,p1+(dl[np.array(t['I'])]*np.array(t['W'])[:,:,None]).sum(1))
    for o in D.objects:
        if o.name.startswith('H_') and o.type=='MESH' and o.data.shape_keys:
            for q in o.data.shape_keys.key_blocks[1:]:q.value=key.get(q.name,0)
show(look.REST)
if 'front' in a:view('f',0,75,640,800,k)
if 'main' in a:view('m',**{q:v for q,v in MAIN.items()},scale=k)
if 'side' in a:view('s',70,105,640,860,k,90)
if 'quarter' in a:view('q',40,75,640,800,k,35)
if 'close' in a:view('c',0,165,330,400,k*2.4)
if 'faces' in a:
    for n,key in(('r',look.RESOLUTE),('e',look.SERENE),('b',dict(look.REST,BlinkLeft=1.,BlinkRight=1.)),('t',look.TALK)):show(key);view(n,0,75,640,800,k)
if 'save' in a:bpy.ops.wm.save_as_mainfile(filepath=out+'.blend')
