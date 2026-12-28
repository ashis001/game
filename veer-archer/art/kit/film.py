# film.py: pictures of a movement. gpu.sh Blender -b <work>/4_moves_<clip>.blend -P film.py -- <out.png> <clip> <frames a,b,c or a:b:step> <turns, degrees> [w,h] [samples] [camera x,y,z,tx,ty,tz,lens] [hide=Part,Part]
# The camera fits the character by itself when none is given. One row per turn.
import bpy,sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from studio import *;from pose import find
a=sys.argv[sys.argv.index('--')+1:];hide=[x[5:].split(',') for x in a if x.startswith('hide=')];a=[x for x in a if not x.startswith('hide=')];out,clip,fr,turn=a[:4];size=tuple(int(v) for v in(a[4] if len(a)>4 else '300,400').split(','));sm=int(a[5]) if len(a)>5 else 8
arm,info=find();H=max(v.co.z for o in bpy.data.objects if o.type=='MESH' and o.name[len(arm.name):] in('_Body','_Face') for v in o.data.vertices);U=H/1.46;zoom=[float(v) for v in a[6].split(',')] if len(a)>6 else [0,-5.6*U,1.0*U,0,0,.78*U,95]
fs=list(range(*[int(v) for v in fr.split(':')])) if ':' in fr else [int(v) for v in fr.split(',')];fc=bpy.data.objects.get(arm.name+'_Face');sk=fc.data.shape_keys if fc else None
for o in(arm,sk):
    if o and o.animation_data:
        for t in o.animation_data.nla_tracks:t.mute=t.name!=clip
for h in(hide[0] if hide else []):bpy.data.objects[arm.name+'_'+h].hide_render=True
studio(sm);fit(U);root=bpy.data.objects.new('Turn',None);bpy.context.scene.collection.objects.link(root);arm.parent=root;files=[];ts=[float(v) for v in turn.split(',')]
for i,f in enumerate(fs):
    for j,tn in enumerate(ts):root.rotation_euler=(0,0,tn*pi/180);bpy.context.scene.frame_set(f);q=out[:-4]+'_%03d_%d.png'%(i,j);shot(q,zoom[:3],zoom[3:6],zoom[6],size);files.append(q)
if len(fs)<40:sheet(out,[q for j in range(len(ts)) for q in files[j::len(ts)]],len(fs))
