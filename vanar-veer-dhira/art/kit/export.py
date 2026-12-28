# export.py: collect the movements in one file and write the game file. Blender -b <work>/3_rigged.blend -P export.py -- <work folder> <out folder> clip,clip,..
import bpy,sys,os,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pose import find
W,OUT,CL=sys.argv[sys.argv.index('--')+1:][:3];CL=CL.split(',');arm,info=find();N=arm.name;fc=bpy.data.objects.get(N+'_Face');sk=fc.data.shape_keys if fc else None;info['clips']={};end=1
for c in CL:
    with bpy.data.libraries.load(W+'/4_moves_%s.blend'%c) as (a,b):b.actions=[x for x in a.actions if x in(c,c+'_face')]
    for o,n in((arm,c),(sk,c+'_face')):
        if o is None or n not in bpy.data.actions:continue
        o.animation_data_create();act=bpy.data.actions[n];act.use_fake_user=True;t=o.animation_data.nla_tracks.new();t.name=c;s=t.strips.new(c,0,act);s.name=c
        if hasattr(s,'action_slot') and s.action_slot is None:s.action_slot=act.slots[0]
        t.mute=c!=CL[0]
        if o is arm:info['clips'][c]=int(round(act.frame_range[1]));end=max(end,info['clips'][c])
for i in bpy.data.images:
    if i.users and i.filepath:i.pack()
S=bpy.context.scene;S.render.fps=30;S.frame_start=0;S.frame_end=end;keep={arm}|{o for o in bpy.data.objects if o.type=='MESH' and o.name.startswith(N+'_')}
for o in list(bpy.data.objects):
    if o not in keep:bpy.data.objects.remove(o)
arm['info']=json.dumps(info);bpy.ops.outliner.orphans_purge(do_recursive=True);bpy.context.preferences.filepaths.save_version=0;bpy.ops.wm.save_as_mainfile(filepath=OUT+'/'+N+'_rigged.blend',compress=True)
for o in(arm,sk):
    if o and o.animation_data:
        for t in o.animation_data.nla_tracks:t.mute=False
bpy.ops.export_scene.gltf(filepath=OUT+'/'+N+'_game.glb',export_format='GLB',export_animation_mode='NLA_TRACKS',export_yup=True,export_skins=True,export_morph=True,export_morph_normal=True,export_def_bones=False,export_optimize_animation_size=True,export_force_sampling=True,export_frame_range=False,export_apply=False,export_tangents=False)
print('X files',[(f,round(os.path.getsize(OUT+'/'+f)/1e6,1)) for f in(N+'_rigged.blend',N+'_game.glb')],'movements',info['clips'],flush=True)
