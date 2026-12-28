# under.py: three pictures from below, without the floor. Blender -b out_NAME/NAME.blend --python under.py -- /full/path/out_folder
import bpy,sys
from mathutils import Vector
out=sys.argv[-1];o=bpy.data.objects.get('Backdrop')
if o:bpy.data.objects.remove(o)
P=[x.matrix_world@Vector(c) for x in bpy.data.objects if x.type=='MESH' for c in x.bound_box];lo=[min(p[i] for p in P) for i in range(3)];hi=[max(p[i] for p in P) for i in range(3)];H=max(hi[i]-lo[i] for i in range(3))
s=bpy.context.scene;s.render.engine='BLENDER_WORKBENCH';s.display.shading.light='STUDIO';s.display.shading.color_type='VERTEX';s.display.shading.show_cavity=True
s.render.resolution_x=s.render.resolution_y=900;u=bpy.data.objects.new('u',bpy.data.cameras.new('u'));s.collection.objects.link(u);s.camera=u;u.data.lens=62
for n,z,d in[('soles',0,(.15,-.5,-1)),('middle',.35,(.25,-.75,-1)),('top',.85,(0,-1,-.9))]:
    at=Vector(((lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]+z*(hi[2]-lo[2])));v=Vector(d).normalized();u.location=at+v*H*1.25;u.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler();s.render.filepath=f'{out}/under_{n}.png';bpy.ops.render.render(write_still=True)
