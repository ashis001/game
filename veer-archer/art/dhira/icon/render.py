# Blender -b ../Dhira_sculpt.blend -P render.py -- <out.png>: Dhira's portrait on a clear background, for the app icon (make.py puts it together)
import bpy,sys,math
from mathutils import Vector
s=bpy.context.scene;D=bpy.data.objects;D['Floor'].hide_render=True
hd=D['Head'];c=sum((hd.matrix_world@Vector(b) for b in hd.bound_box),Vector())/8
st=D['Staff'];st.hide_render=True
cam=bpy.data.objects.new('IconCam',bpy.data.cameras.new('IconCam'));s.collection.objects.link(cam);s.camera=cam;cam.data.lens=70
t=c+Vector((0.0,0,-.055));cam.location=t+Vector((-.62,-1.55,.06));cam.rotation_euler=(t-cam.location).to_track_quat('-Z','Y').to_euler()
s.render.film_transparent=True;s.render.resolution_x=s.render.resolution_y=1024;s.render.resolution_percentage=100;s.cycles.samples=96;s.cycles.use_denoising=True
s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA';s.render.filepath=sys.argv[-1];bpy.ops.render.render(write_still=True)
