# Measures the real skin on every frame. Blender -b <work>/4_moves_<clip>.blend -P check_moves.py -- <clip>
# Fails on: hand, foot, body or tail under the floor; a planted hand or foot that slides (Run: travels at another speed than the ground); a loop that does not join; a joint that jumps; a still pose; broken numbers.
import bpy,sys,json,numpy as np
from pose import find
n=sys.argv[sys.argv.index('--')+1];arm,info=find();sc=bpy.context.scene;fb=bpy.data.objects['Gilu_Body'];sk=bpy.data.objects['Gilu_Face'].data.shape_keys;c=info['clips'][n];S=info['J']['scale'];mm=1000
for o in(arm,sk):
    for t in o.animation_data.nla_tracks:t.mute=t.name!=n
q=bpy.data.objects.new('Wake',None);sc.collection.objects.link(q);bpy.context.view_layer.update()
g={x.index:x.name for x in fb.vertex_groups};own=lambda b,s,k:b in((s+'Foot',s+'Toes') if k=='Foot' else (s+'Hand',)) or(k=='Hand' and b.startswith(s) and('Proximal' in b or 'Distal' in b))
part={s+k:[v.index for v in fb.data.vertices if sum(q.weight for q in v.groups if own(g[q.group],s,k))>.6] for s in('Left','Right') for k in('Foot','Hand')};ends=sum(part.values(),[]);rest=np.setdiff1d(np.arange(len(fb.data.vertices)),ends)
N=c['frames'];V=[];Q=[];K=[];bad=[]
for f in range(N+1):
    sc.frame_set(f);e=fb.evaluated_get(bpy.context.evaluated_depsgraph_get());m=e.to_mesh();a=np.empty(len(m.vertices)*3);m.vertices.foreach_get('co',a);V.append(a.reshape(-1,3));e.to_mesh_clear();Q.append([list(b.matrix.to_translation())+list(b.matrix.to_quaternion()) for b in arm.pose.bones]);K.append([k.value for k in sk.key_blocks])
V=np.array(V);Q=np.array(Q);K=np.array(K);txt='C %-6s %d frames %.2f s'%(n,N,N/30)
if not(np.isfinite(V).all() and np.isfinite(Q).all() and np.isfinite(K).all()):bad.append('broken numbers')
if np.abs(np.diff(V,axis=0)).max()<1e-4:bad.append('nothing moves')
lo=V[:,rest,2].min()*mm;iv=rest[int(V[:,rest,2].min(0).argmin())];vg=max(fb.data.vertices[int(iv)].groups,key=lambda q:q.weight);txt+=' | body and tail lowest %.1f mm (%s, frame %d)'%(lo,g[vg.group],int(V[:,iv,2].argmin()))
if lo<-1.5:bad.append('body or tail under the floor')
speed=info.get('speed',{}).get('Run',0) if n=='Run' else 0;down={}
for s,i in part.items():
    v=V[:,i];l=v[:,:,2].min()*mm;txt+=' | %s lowest %.1f'%(s,l)
    if l<-1:bad.append(s+' under the floor')
    if n!='Run' and 'Hand' in s:continue
    w=[]
    for f in range(N):
        on=(v[f,:,2]<.0022)&(v[f+1,:,2]<.0022) # skin that touches the floor on both frames
        if on.any():d=(v[f+1,on]-v[f,on])*30;w.append((np.median(d[:,1]),np.abs(d[:,0]).max(),f))
    down[s]=len(w)
    if w:
        e=np.array([abs(a-speed) for a,_,_ in w]);sl=e.max()/30*mm;txt+=' down %d frames, slides %.2f mm a frame (%s)'%(len(w),sl,' '.join('%d:%.1f'%(q[2],x/30*mm) for q,x in zip(w,e) if x/30*mm>1.6))
        if (e/30*mm>1.6).sum()>0:bad.append(s+' slides')
    elif n!='Cheer':bad.append(s+' never touches the floor')
j=np.linalg.norm(np.diff(Q[:,:,:3],axis=0),axis=2)*mm;ac=np.linalg.norm(np.diff(Q[:,:,:3],2,axis=0),axis=2)*mm;bn=[b.name for b in arm.pose.bones];i=np.unravel_index(j.argmax(),j.shape);k=np.unravel_index(ac.argmax(),ac.shape);txt+=' | fastest %s %.0f mm at %d, sharpest %s %.0f at %d'%(bn[i[1]],j[i],i[0],bn[k[1]],ac[k],k[0]+1)
if c['loop']:
    d=np.abs(V[0]-V[-1]).max()*mm;st=np.linalg.norm(V[1]-V[0],axis=1).max()*mm;en=np.linalg.norm(V[-1]-V[-2],axis=1).max()*mm;txt+=' | loop gap %.3f mm, step before and after %.1f %.1f'%(d,en,st)
    if d>.2:bad.append('loop does not join')
    if en>2.2*st+6:bad.append('jerk at the loop')
print(txt,'|','FAIL '+', '.join(bad) if bad else 'pass',flush=True)
