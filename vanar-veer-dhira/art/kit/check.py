# check.py: numbers for one movement: feet on the floor, sliding, loops that join. Blender -b <work>/4_moves_<clip>.blend -P check.py -- <clip>
# Fails (prints FAIL) on: feet under the floor, a planted foot that changes speed in Walk or Run, a loop that does not join, a still pose, broken numbers.
import bpy,sys,os,json,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pose import find
n=sys.argv[sys.argv.index('--')+1].split(',')[0];arm,info=find();S=bpy.context.scene;fb=bpy.data.objects[arm.name+'_Body'];fc=bpy.data.objects.get(arm.name+'_Face');sk=fc.data.shape_keys if fc else None;c=info['clips'][n];size=max(b.tail_local.z for b in arm.data.bones)/1.46
for o in(arm,sk):
    if o and o.animation_data:
        for t in o.animation_data.nla_tracks:t.mute=t.name!=n
q=bpy.data.objects.new('Wake',None);S.collection.objects.link(q);bpy.context.view_layer.update() # a new object makes Blender notice the switched movement
g={x.index:x.name for x in fb.vertex_groups};ft={s:[v.index for v in fb.data.vertices if any(g[q.group] in(s+'Foot',s+'Toes') and q.weight>.3 for q in v.groups)] for s in('Left','Right')};N=c['frames'];cy={'Left':[],'Right':[]};Q=[];K=[];bad=[]
for f in range(N+1):
    S.frame_set(f);dg=bpy.context.evaluated_depsgraph_get();e=fb.evaluated_get(dg);m=e.to_mesh();a=np.empty(len(m.vertices)*3);m.vertices.foreach_get('co',a);a=a.reshape(-1,3);e.to_mesh_clear()
    for s in cy:cy[s].append(a[ft[s]])
    Q.append(np.array([list(b.matrix.to_translation())+list(b.matrix.to_quaternion()) for b in arm.pose.bones]));K.append([k.value for k in sk.key_blocks] if sk else [0])
Q=np.array(Q);K=np.array(K)
if not np.isfinite(Q).all():bad.append('broken numbers')
if np.abs(np.diff(Q,axis=0)).max()<1e-3:bad.append('nothing moves')
mv=np.linalg.norm(np.diff(Q[:,:,:3],axis=0),axis=2).max(1)>1e-4*size;still=N-1-int(np.nonzero(mv)[0].max()) if mv.any() else N # frames at the end in which nothing moves
if still>.5*N:bad.append('frozen for the last %d frames'%still)
txt='C %-10s frames %d (%.2f s)'%(n,N,N/30)
for s in cy:
    v=np.array(cy[s]);lo=v[:,:,2].min()*1000;txt+=' | %s lowest %.0f mm'%(s,lo)
    if lo<-4*size and not info.get('flies'):bad.append(s+' foot under the floor')
    i=v[:-1,:,2].argmin(1);r=np.arange(len(i));on=(v[r,i,2]<.006*size)&(v[r+1,i,2]<.012*size)
    if on.sum() and n in('Walk','Run','March'):
        w=(v[r+1,i,1]-v[r,i,1])[on]*30;txt+=' ground speed %.2f m/s (%.2f to %.2f)'%(np.median(w),w.min(),w.max())
        if (np.abs(w-np.median(w))>.08*np.median(w)).sum()>1:bad.append(s+' foot slides') # one frame may be the moment of landing
j=np.linalg.norm(np.diff(Q[:,:,:3],axis=0),axis=2);bn=[b.name for b in arm.pose.bones];w=[(j[:,i].max()*1000/size,x,int(j[:,i].argmax())) for i,x in enumerate(bn) if x in('LeftLowerArm','RightLowerArm','LeftLowerLeg','RightLowerLeg','Head')];w=max(w);txt+=' | fastest joint %s %.0f mm at %d'%(w[1],w[0],w[2])
if c['loop']:
    d=np.linalg.norm(Q[0,:,:3]-Q[-1,:,:3],axis=1).max()*1000;txt+=' | loop gap %.2f mm'%d
    if d>1:bad.append('loop does not join')
print(txt,'|','FAIL '+', '.join(bad) if bad else 'pass',flush=True)
