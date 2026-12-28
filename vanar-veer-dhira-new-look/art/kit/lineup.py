# lineup.py: finished characters standing together, to compare size and style. gpu.sh Blender -b --factory-startup -P lineup.py -- <out.png> <gap m> <w,h> file.glb[:clip:frame:turn] ...
import bpy,sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from studio import *
a=sys.argv[sys.argv.index('--')+1:];out,gap,size=a[0],float(a[1]),tuple(int(v) for v in a[2].split(','));C=bpy.context;D=bpy.data
for o in list(D.objects):D.objects.remove(o,do_unlink=True)
x=0.;top=0.;roots=[]
for k,s in enumerate(a[3:]):
    p=(s.split(':')+['Idle','10','0'])[:4] if s.count(':')==0 else s.split(':')+['Idle','10','0'][s.count(':'):];old=set(D.objects);acts=set(D.actions);bpy.ops.import_scene.gltf(filepath=p[0]);new=[o for o in D.objects if o not in old];arm=next(o for o in new if o.type=='ARMATURE')
    for o in new:
        q=o.animation_data or (o.data.shape_keys.animation_data if o.type=='MESH' and o.data.shape_keys else None)
        if q:
            q.action=None
            for t in q.nla_tracks:t.mute=t.name!=p[1] and not t.name.startswith(p[1]+'_')
    for o in new:
        if o.name.startswith('Icosphere'):o.hide_render=True
    C.scene.frame_set(int(p[2]));C.view_layer.update();dg=C.evaluated_depsgraph_get();P=[]
    for o in new:
        if o.type=='MESH' and not o.name.startswith('Icosphere'):e=o.evaluated_get(dg);P+=[e.matrix_world@v.co for v in list(e.data.vertices)[::7]]
    r=D.objects.new('Stand%d'%k,None);C.scene.collection.objects.link(r)
    for o in new:
        if o.parent is None:o.parent=r
    body=[v for v in P];lo=min(v.x for v in body);hi=max(v.x for v in body);h=max(v.z for v in body);top=max(top,h);r.rotation_euler=(0,0,float(p[3])*pi/180);r.location.x=x-lo;x+=hi-lo+gap;roots.append(r);print('LINE',os.path.basename(p[0]),'height %.2f wide %.2f'%(h,hi-lo),flush=True)
for r in roots:r.location.x-=(x-gap)/2
W=x-gap;U=max(top,.4)/1.46;studio(24);fit(U)
for o in C.scene.objects:
    if o.type=='LIGHT':o.data.energy*=1.25;o.data.size*=max(1,W/(1.2*top))
asp=size[0]/size[1];lens=70;need=max(W*1.06/asp,top*1.12);d=need*lens/36*max(1,asp)/1. if asp>=1 else need*lens/36;s=C.scene;s.camera.data.sensor_fit='HORIZONTAL' if asp>=1 else 'VERTICAL'
d=max(W*1.08,top*1.15*asp)*lens/36 if asp>=1 else need*lens/36;shot(out,(0,-d,top*.62),(0,0,top*.5),lens,size);print('LINE saved',out,flush=True)
