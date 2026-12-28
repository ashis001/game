# extract.py: reads a movement library (.glb) and keeps only the joint places and turns. Blender -b --factory-startup -P extract.py -- <library.glb> <out.npz>
import bpy,sys,numpy as np
src,out=sys.argv[sys.argv.index('--')+1:][:2];sc=bpy.context.scene;sc.render.fps=30
for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.import_scene.gltf(filepath=src);arm=next(o for o in bpy.data.objects if o.type=='ARMATURE');N=[b.name for b in arm.data.bones];W=arm.matrix_world
def snap(ms):q=[W@m for m in ms];return np.array([[*m.to_translation(),*m.to_quaternion()] for m in q],np.float32)
d=dict(names=np.array(N),rest=snap([b.matrix_local for b in arm.data.bones]));arm.animation_data_create()
for t in list(arm.animation_data.nla_tracks):arm.animation_data.nla_tracks.remove(t)
for a in list(bpy.data.actions):
    for b in arm.pose.bones:b.matrix_basis.identity()
    ad=arm.animation_data;ad.action=a
    if getattr(ad,'action_slot',1) is None and a.slots:ad.action_slot=a.slots[0]
    f0,f1=a.frame_range;F=[]
    for f in range(int(round(f0)),int(round(f1))+1):sc.frame_set(f);F.append(snap([arm.pose.bones[n].matrix for n in N]))
    d['m_'+a.name]=np.stack(F);print('X',a.name,len(F),flush=True)
np.savez_compressed(out,**d)
