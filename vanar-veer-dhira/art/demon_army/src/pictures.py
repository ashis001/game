# pictures.py: one row of pictures per character, one key moment per movement, from the finished game files. gpu.sh Blender -b --factory-startup -P pictures.py -- <out.png> <w,h> Name:turn ...
import bpy,sys,os,math;H=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,H+'/../../kit')
from studio import *
a=sys.argv[sys.argv.index('--')+1:];out=a[0];size=tuple(int(v) for v in a[1].split(','));D=bpy.data;S=bpy.context.scene;files=[];AT=dict(Idle=.1,Walk=.02,Run=.02,Strike=.42,Pounce=.41,Hit=.25,KnockBack=1,Yield=1,Fly=.30,Leap=.45,Cheer=.3)
for o in list(D.objects):D.objects.remove(o,do_unlink=True)
studio(10);lights=[(o,o.location.copy(),o.data.energy,o.data.size) for o in S.objects if o.type=='LIGHT'];cols=0
for it in a[2:]:
    n,turn=it.split(':');old=set(D.objects);bpy.ops.import_scene.gltf(filepath=H+'/../%s/%s_game.glb'%(n,n));new=[o for o in D.objects if o not in old];arm=next(o for o in new if o.type=='ARMATURE');body=next(o for o in new if o.type=='MESH' and '_Body' in o.name)
    for o in new:
        if o.type=='MESH' and o is not body:o.hide_render=True
    arm.animation_data.action=None;tr={t.name:t for t in arm.animation_data.nla_tracks};h=max((body.matrix_world@v.co).z for v in body.data.vertices);w=max(abs(v.co.x)+abs(v.co.y) for v in body.data.vertices);U=max(h,.85*w)/1.46
    for o,l,e,s in lights:o.location=l*U;o.data.energy=e*U*U*1.15;o.data.size=s*U
    D.objects['Floor'].scale=(U,U,U);r=D.objects.new('Turn',None);S.collection.objects.link(r);arm.parent=r;k=[c for c in AT if c in tr];cols=max(cols,len(k))
    for i in range(7):
        f=out[:-4]+'_%s_%d.png'%(n,i);files.append(f)
        if i>=len(k):os.system(FF+" -y -v error -f lavfi -i color=c=0x26312f:s=%dx%d -frames:v 1 '%s'"%(*size,f));continue
        c=k[i]
        for t in tr.values():t.mute=t.name!=c
        e=tr[c].strips[0];S.frame_set(int(round(e.frame_start+(e.frame_end-e.frame_start)*AT[c])));r.rotation_euler=(0,0,math.radians(float(turn)));dg=bpy.context.evaluated_depsgraph_get();q=body.evaluated_get(dg);P=[q.matrix_world@v.co for v in list(q.data.vertices)[::5]];lo=Vector([min(p[j] for p in P) for j in range(3)]);hi=Vector([max(p[j] for p in P) for j in range(3)]);m=(lo+hi)/2;d=max(hi.z-min(0,lo.z),(hi.x-lo.x)*size[1]/size[0],h*.9)*1.18;dist=d*95/36*max(1,size[0]/size[1])*1. if size[0]>=size[1] else d*95/36;shot(f,(m.x,m.y-dist,m.z+.12*dist),(m.x,m.y,m.z),95,size)
    for o in new+[r]:D.objects.remove(o,do_unlink=True)
    for t in list(D.actions):D.actions.remove(t)
sheet(out,files,7);print('PIC',out)
