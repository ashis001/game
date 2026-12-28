# Step 5: collect the movements in one file and export for the game.
# Blender -b <work>/3_rigged.blend -P 5_export.py -- <work folder> <folder for the finished files>
import bpy,sys,os,json
W,OUT=sys.argv[sys.argv.index('--')+1:][:2];CL=['Idle','Walk','Run','Jump','StaffCombo','BlowConch'];arm=bpy.data.objects['Dhira'];sk=bpy.data.objects['Dhira_Face'].data.shape_keys
for c in CL:
    with bpy.data.libraries.load(W+'/4_moves_%s.blend'%c) as (a,b):b.actions=[c,c+'_face']
    for o,n in((arm,c),(sk,c+'_face')):
        o.animation_data_create();act=bpy.data.actions[n];act.use_fake_user=True;t=o.animation_data.nla_tracks.new();t.name=c;s=t.strips.new(c,0,act);s.name=c
        if hasattr(s,'action_slot') and s.action_slot is None:s.action_slot=act.slots[0]
        t.mute=c!='Idle'
for i in bpy.data.images:
    if i.users and i.filepath:i.pack()
bpy.context.scene.render.fps=30;bpy.context.scene.frame_start=0;bpy.context.scene.frame_end=142
for c in list(bpy.data.objects):
    if c.name not in('Dhira','Dhira_Face','Dhira_Body','Dhira_Staff'):bpy.data.objects.remove(c)
bpy.ops.outliner.orphans_purge(do_recursive=True)
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/Dhira_rigged.blend',compress=True)
for o in(arm,sk):
    for t in o.animation_data.nla_tracks:t.mute=False
bpy.ops.export_scene.gltf(filepath=OUT+'/Dhira_game.glb',export_format='GLB',export_animation_mode='NLA_TRACKS',export_yup=True,export_skins=True,export_morph=True,export_morph_normal=True,export_def_bones=False,export_optimize_animation_size=True,export_image_format='WEBP' if 0 else 'AUTO',export_force_sampling=True,export_frame_range=False,export_apply=False,export_tangents=False)
print('X files',[(f,round(os.path.getsize(OUT+'/'+f)/1e6,1)) for f in('Dhira_rigged.blend','Dhira_game.glb')],flush=True)
