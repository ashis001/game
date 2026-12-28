# Numbers for every movement: feet on the floor, sliding, loops that join, limits. Blender -b <moves.blend> -P check_moves.py -- clip,clip
import bpy,sys,numpy as np
names=sys.argv[sys.argv.index('--')+1].split(',');arm=bpy.data.objects['Dhira'];sk=bpy.data.objects['Dhira_Face'].data.shape_keys;st=bpy.data.objects['Dhira_Staff'];S=bpy.context.scene;loops={'Idle','Walk','Run'}
fb=bpy.data.objects['Dhira_Body']
g={x.index:x.name for x in fb.vertex_groups};ft={s:[v.index for v in fb.data.vertices if any(g[q.group] in(s+'Foot',s+'Toes') and q.weight>.3 for q in v.groups)] for s in('Left','Right')}
for n in names:
    for o in(arm,sk):
        for t in o.animation_data.nla_tracks:t.mute=t.name!=n
    q=bpy.data.objects.new('Wake',None);S.collection.objects.link(q);bpy.context.view_layer.update() # a new object makes Blender notice the switched movement
    N=int([t for t in arm.animation_data.nla_tracks if t.name==n][0].strips[0].frame_end);grip=[];cy={'Left':[],'Right':[]};stz=[];P=[];K=[]
    for f in range(N+1):
        S.frame_set(f);dg=bpy.context.evaluated_depsgraph_get();e=fb.evaluated_get(dg);m=e.to_mesh();a=np.empty(len(m.vertices)*3);m.vertices.foreach_get('co',a);a=a.reshape(-1,3);e.to_mesh_clear()
        for s in cy:q=a[ft[s]];cy[s].append(q)
        mw=st.evaluated_get(dg).matrix_world;stz.append(min((mw@v.co).z for v in st.data.vertices));h=mw.inverted()@arm.pose.bones['LeftHandProp'].head;grip.append((h.x**2+h.y**2)**.5);P.append(np.array([list(b.matrix.to_translation())+list(b.matrix.to_quaternion()) for b in arm.pose.bones]));K.append([k.value for k in sk.key_blocks])
    P=np.array(P);K=np.array(K);assert np.abs(np.diff(P,axis=0)).max()>1e-3,'nothing moved: the check is not looking at the movement'
    j=np.linalg.norm(np.diff(P[:,:,:3],axis=0),axis=2);bn=[b.name for b in arm.pose.bones];w=np.unravel_index(j.argmax(),j.shape);txt='C %-10s frames %d'%(n,N)
    for s in cy:
        c=np.array(cy[s]);txt+=' | %s lowest %.0f mm'%(s,c[:,:,2].min()*1000)
        i=c[:-1,:,2].argmin(1);r=np.arange(len(i));on=(c[r,i,2]<.006)&(c[r+1,i,2]<.012) # follow the very point that touches the floor
        if on.sum():v=(c[r+1,i,1]-c[r,i,1])[on]*30;txt+=' ground speed %.2f (%.2f to %.2f)'%(np.median(v),v.min(),v.max())
    if n=='StaffCombo':txt+=' | left hand off the staff at most %.0f mm (frame %d)'%(max(grip)*1000,int(np.argmax(grip)))
    if n in loops:txt+=' | loop gap %.2f mm, face %.3f'%(np.linalg.norm(P[0,:,:3]-P[-1,:,:3],axis=1).max()*1000,np.abs(K[0]-K[-1]).max())
    print(txt,'| staff lowest %.0f mm'%(min(stz)*1000),'| fastest',', '.join('%s %.0f mm at %d'%(bn[b],j[a,b]*1000,a) for a,b in [(int(j[:,b].argmax()),b) for b in [bn.index(x) for x in('LeftHand','RightHand','LeftLowerArm','RightLowerArm','Tail10','ScarfA4')]]),'| all finite',bool(np.isfinite(P).all()),flush=True)
