# snap.py: plain numbers for the quick look: posed points of chosen frames, stretched edges, lowest points. Blender -b 4_moves_<clip>.blend -P snap.py -- out.npz clip frames
import bpy,sys,os,numpy as np;H=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,H+'/../../kit')
from pose import find
out,n,fr=sys.argv[sys.argv.index('--')+1:][:3];arm,info=find();S=bpy.context.scene;o=bpy.data.objects[arm.name+'_Body']
for t in arm.animation_data.nla_tracks:t.mute=t.name!=n
q=bpy.data.objects.new('Wake',None);S.collection.objects.link(q);bpy.context.view_layer.update()
def pts():e=o.evaluated_get(bpy.context.evaluated_depsgraph_get());m=e.to_mesh();a=np.empty(len(m.vertices)*3);m.vertices.foreach_get('co',a);e.to_mesh_clear();return a.reshape(-1,3)
rest=np.array([list(v.co) for v in o.data.vertices]);E=np.array([list(e.vertices) for e in o.data.edges]);l0=np.linalg.norm(rest[E[:,0]]-rest[E[:,1]],axis=1);N=info['clips'][n]['frames'];A=[];hi=np.zeros(len(E));lo=[]
for f in range(0,N+1,2):S.frame_set(f);p=pts();hi=np.maximum(hi,(np.linalg.norm(p[E[:,0]]-p[E[:,1]],axis=1)-l0));lo.append(p[:,2].min())
F=[int(round(float(x)*N)) for x in fr.split(',')]
for f in F:S.frame_set(f);A.append(pts())
size=info['height'];b=np.argsort(-hi)[:400];mid=(rest[E[b,0]]+rest[E[b,1]])/2;k=hi[b]>.035*size;print('N %-9s lowest %.0f mm | edges longer by >3.5%% of height: %d, worst %.0f mm at %s'%(n,min(lo)*1000,(hi>.035*size).sum(),hi.max()*1000,mid[0].round(2)),[tuple(x) for x in mid[k][::max(1,k.sum()//6)].round(2).tolist()],flush=True)
np.savez(out,A=np.array(A),F=F)
