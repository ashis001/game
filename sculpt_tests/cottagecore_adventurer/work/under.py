# under.py: the underside, photographed without the backdrop (the toolkit camera cannot see it)
import bpy,sys,math
from mathutils import Vector
out=sys.argv[-1];o=bpy.data.objects.get('Backdrop')
if o:bpy.data.objects.remove(o)
s=bpy.context.scene;s.render.engine='BLENDER_WORKBENCH';s.display.shading.light='STUDIO';s.display.shading.color_type='VERTEX';s.display.shading.show_cavity=True
s.render.resolution_x=s.render.resolution_y=900;c=bpy.data.cameras.new('u');u=bpy.data.objects.new('u',c);s.collection.objects.link(u);s.camera=u
for n,at,d in[('soles',(0,-.02,.0),(.15,-.5,-1)),('up_the_poncho',(0,0,.35),(.25,-.75,-1)),('hat_underside',(0,0,.95),(.0,-1,-.9))]:
 at=Vector(at);v=Vector(d).normalized();u.location=at+v*1.4;u.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler();c.lens=62;s.render.filepath=f'{out}/under_{n}.png';bpy.ops.render.render(write_still=True)
