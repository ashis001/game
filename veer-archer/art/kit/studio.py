# The sculpt's studio (lights, backdrop) and a helper that renders views into one sheet.
import bpy,os
from mathutils import Vector
from math import sin,cos,pi
FF='/opt/homebrew/bin/ffmpeg'
def studio(samples=24,engine='CYCLES'):
    s=bpy.context.scene;D=bpy.data
    def light(n,e,c,size,p,t):
        L=D.lights.new(n,'AREA');L.energy=e;L.color=c;L.shape='DISK';L.size=size;o=D.objects.new(n,L);s.collection.objects.link(o);o.location=p;o.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler();return o
    light('Key',92,(1,.9,.78),1.9,(-1.7,-2.9,2.6),(0,0,.85));light('Fill',30,(.72,.84,1),2.6,(2.8,-2.2,1.4),(0,0,.8)).visible_glossy=False
    light('RimA',120,(1,.78,.5),.9,(1.7,2.3,2.3),(0,0,1));light('RimB',70,(.7,.85,1),.9,(-2,2,1.7),(0,0,.9));light('EyeLight',7,(1,.97,.92),.4,(-.75,-3.2,2.1),(0,0,1.24))
    w=s.world or D.worlds.new('World');s.world=w;w.use_nodes=True;b=next((n for n in w.node_tree.nodes if n.bl_idname=='ShaderNodeBackground'),None)
    if b is None:b=w.node_tree.nodes.new('ShaderNodeBackground');o=w.node_tree.nodes.new('ShaderNodeOutputWorld');w.node_tree.links.new(b.outputs[0],o.inputs[0])
    b.inputs[0].default_value=(.62,.56,.47,1);b.inputs[1].default_value=.22
    pr=[(-9,0),(1.6,0)]+[(1.6+2.4*sin(i/24*pi/2),2.4-2.4*cos(i/24*pi/2)) for i in range(1,25)]+[(4,12)];v=[];f=[]
    for y,z in pr:v+=[(-14,y,z),(14,y,z)]
    for i in range(len(pr)-1):f.append((2*i,2*i+1,2*i+3,2*i+2))
    m=D.meshes.new('Floor');m.from_pydata(v,[],f);m.polygons.foreach_set('use_smooth',[True]*len(f));o=D.objects.new('Floor',m);s.collection.objects.link(o)
    fm=D.materials.new('FloorM');fm.use_nodes=True;q=next(n for n in fm.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Base Color'].default_value=(.085,.15,.145,1);q.inputs['Roughness'].default_value=.9;m.materials.append(fm)
    s.render.engine='CYCLES' if engine=='CYCLES' else 'BLENDER_EEVEE'
    if engine=='CYCLES':
        p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='METAL';p.get_devices()
        for d in p.devices:d.use=True
        s.cycles.device='GPU';s.cycles.samples=samples;s.cycles.use_denoising=True;s.cycles.max_bounces=4;s.render.use_persistent_data=True
    s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast'
    c=D.objects.new('Cam',D.cameras.new('Cam'));s.collection.objects.link(c);s.camera=c;return c
def shot(path,loc,target,lens=100,size=(620,820)):
    s=bpy.context.scene;c=s.camera;c.location=loc;c.data.lens=lens;c.rotation_euler=(Vector(target)-Vector(loc)).to_track_quat('-Z','Y').to_euler();s.render.resolution_x,s.render.resolution_y=size;s.render.filepath=path;bpy.ops.render.render(write_still=True)
def sheet(out,files,cols):
    n=len(files);rows=[files[i:i+cols] for i in range(0,n,cols)];f=''
    k=0
    for r,row in enumerate(rows):f+=''.join('[%d]'%(k+i) for i in range(len(row)))+('hstack=%d'%len(row) if len(row)>1 else 'null')+'[r%d];'%r;k+=len(row)
    f+=''.join('[r%d]'%r for r in range(len(rows)))+('vstack=%d'%len(rows) if len(rows)>1 else 'null')
    os.system(FF+' -y -v error '+' '.join("-i '%s'"%q for q in files)+" -filter_complex '"+f+"' '"+out+"'")

def fit(U):
    """make lights, floor and exposure right for a character U times Dhira's height"""
    for o in bpy.context.scene.objects:
        if o.type=='LIGHT':o.location=o.location*U;o.data.energy*=U*U;o.data.size*=U
        elif o.name=='Floor':o.scale=(U,U,U)
