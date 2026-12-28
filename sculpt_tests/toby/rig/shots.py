# blender -b -P shots.py -- file.glb out_prefix size "Action:frame:view:cx,cy,cz:scale" ...   (independent reader of the .glb)
import bpy,sys,mathutils,math
a=sys.argv[sys.argv.index('--')+1:];bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=a[0]);S=bpy.context.scene
arm=[o for o in S.objects if o.type=='ARMATURE'][0]
for o in S.objects:
    if o.type=='MESH' and o.parent is None and not o.modifiers:o.hide_render=True
S.render.engine='BLENDER_WORKBENCH';S.display.shading.light='STUDIO';S.display.shading.color_type='VERTEX';S.display.shading.show_cavity=True;S.display.shading.show_shadows=False;S.display.render_aa='8'
S.view_settings.view_transform='Standard';S.world=bpy.data.worlds.new('w');S.world.color=(.32,.32,.34)
cd=bpy.data.cameras.new('c');cam=bpy.data.objects.new('c',cd);S.collection.objects.link(cam);S.camera=cam;cd.type='ORTHO';S.render.resolution_x=S.render.resolution_y=int(a[2])
for t in arm.animation_data.nla_tracks:t.mute=True
for i,s in enumerate(a[3:]):
    n,f,v,c,sc=s.split(':');ac=bpy.data.actions[n] if n in bpy.data.actions else [x for x in bpy.data.actions if x.name.startswith(n)][0];arm.animation_data.action=ac
    if hasattr(arm.animation_data,'action_slot') and ac.slots:arm.animation_data.action_slot=ac.slots[0]
    S.frame_set(int(f));an=math.radians(float(v));c=[float(q) for q in c.split(',')];p=mathutils.Vector((c[0],-c[2],c[1]));dr=mathutils.Vector((math.sin(an),-math.cos(an),.08));cam.location=p+dr*4;cam.rotation_euler=(-dr).to_track_quat('-Z','Y').to_euler();cd.ortho_scale=float(sc);S.render.filepath=f'{a[1]}{i:02d}.png';bpy.ops.render.render(write_still=True)
