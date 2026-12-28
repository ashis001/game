# Pictures of a movement. Blender -b <moves.blend> -P film.py -- <out.png> <clip> <frames,comma or a:b:step> <turn> [w,h] [samples] [zoom: locx,y,z,tx,ty,tz,lens]
import bpy,sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from studio import *
a=sys.argv[sys.argv.index('--')+1:];out,clip,fr,turn=a[:4];size=tuple(int(v) for v in(a[4] if len(a)>4 else '300,400').split(','));sm=int(a[5]) if len(a)>5 else 8;zoom=[float(v) for v in a[6].split(',')] if len(a)>6 else [0,-5.6,1.0,0,0,.78,95]
fs=list(range(*[int(v) for v in fr.split(':')])) if ':' in fr else [int(v) for v in fr.split(',')]
arm=bpy.data.objects['Dhira'];sk=bpy.data.objects['Dhira_Face'].data.shape_keys
for o in(arm,sk):
    for t in o.animation_data.nla_tracks:t.mute=t.name!=clip
if clip=='BlowConch':bpy.data.objects['Dhira_Staff'].hide_render=True
studio(sm);root=bpy.data.objects.new('Turn',None);bpy.context.scene.collection.objects.link(root);arm.parent=root;files=[]
for i,f in enumerate(fs):
    ts=[float(v) for v in turn.split(',')]
    for j,tn in enumerate(ts):
        root.rotation_euler=(0,0,tn*pi/180);bpy.context.scene.frame_set(f);q=out[:-4]+'_%03d_%d.png'%(i,j);shot(q,zoom[:3],zoom[3:6],zoom[6],size);files.append(q)
if out.endswith('.png') and len(fs)<40:sheet(out,[q for j in range(len(ts)) for q in files[j::len(ts)]],len(fs))
