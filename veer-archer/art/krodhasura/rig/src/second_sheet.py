# second_sheet.py: the colour sheet with the red marks as sculpted, for the same model.
# KRO_MARKS=sculpt build.py -- <orig>, then kit/gpu.sh Blender -b <orig>/1_parts.blend -P second_sheet.py -- <work with 2_painted.blend> <out.png>
import bpy,sys,json,numpy as np
W,OUT=sys.argv[sys.argv.index('--')+1:][:2];D=bpy.data;C=bpy.context;S=C.scene
for o in list(D.objects):
    if o.name.startswith('L_'):D.objects.remove(o)
NEW={'L_Body':'H_Body','L_Sword':'H_Khadga'}
with D.libraries.load(W+'/2_painted.blend') as(a,b):b.objects=[n for n in a.objects if n in NEW]
low=list(b.objects);[C.scene.collection.objects.link(o) for o in low]
def pic(n):im=D.images.load(W+'/Krodhasura_%s.png'%n);im.colorspace_settings.name='Non-Color';a=np.empty(im.size[0]*im.size[1]*4,np.float32);im.pixels.foreach_get(a);return a.reshape(im.size[1],im.size[0],4)
base,orm=pic('basecolor'),pic('orm');Z=base.shape[0];S.render.engine='CYCLES';pr=C.preferences.addons['cycles'].preferences;pr.compute_device_type='METAL';pr.get_devices()
for d in pr.devices:d.use=True
S.cycles.device='GPU';S.cycles.samples=12;S.cycles.use_denoising=False;S.cycles.use_adaptive_sampling=False;im=D.images.new('marks',Z,Z,alpha=True,float_buffer=True);im.colorspace_settings.name='Non-Color';im.pixels.foreach_set(np.full(Z*Z*4,-5.,np.float32))
mat=D.materials.new('bk');mat.use_nodes=True;n=mat.node_tree.nodes.new('ShaderNodeTexImage');n.image=im;mat.node_tree.nodes.active=n
for m in {m for h in NEW.values() for m in D.objects[h].data.materials}:
    t=m.node_tree;b=next(x for x in t.nodes if x.bl_idname=='ShaderNodeBsdfPrincipled');o=next(x for x in t.nodes if x.bl_idname=='ShaderNodeOutputMaterial');e=t.nodes.new('ShaderNodeEmission');k=b.inputs['Base Color']
    if k.links:t.links.new(k.links[0].from_socket,e.inputs['Color'])
    else:e.inputs['Color'].default_value=k.default_value
    t.links.new(e.outputs[0],o.inputs['Surface'])
for o in low:
    o.data.materials.clear();o.data.materials.append(mat);h=D.objects[NEW[o.name]]
    for x in D.objects:x.hide_render=x not in(h,o);x.select_set(False)
    h.hide_set(False);h.select_set(True);o.select_set(True);C.view_layer.objects.active=o;cage,ray=o['ray'];bpy.ops.object.bake(type='EMIT',use_selected_to_active=True,cage_extrusion=cage,max_ray_distance=ray,margin=5,margin_type='EXTEND',use_clear=False)
a=np.empty(Z*Z*4,np.float32);im.pixels.foreach_get(a);a=a.reshape(Z,Z,4);on=(a[:,:,:3].min(2)>-.5)&(a[:,:,:3].max(2)>1e-4);c=np.clip(a[:,:,:3],0,None)*(.45+.55*orm[:,:,:1]**.8);c=np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055);out=base.copy();out[on,:3]=np.clip(c[on],0,1)
d=np.abs(out-base)[:,:,:3].max(2);print('Z painted again %.3f of the sheet, really different %.4f'%(on.mean(),(d>.06).mean()),flush=True);r=D.images.new('out',Z,Z,alpha=False);r.pixels.foreach_set(out.ravel());r.filepath_raw=OUT;r.file_format='PNG';r.save()
