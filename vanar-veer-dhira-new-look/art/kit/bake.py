# bake.py: one sheet of paint for the whole character, taken from the H_ parts onto the L_ parts.
# gpu.sh Blender -b <work>/1_parts.blend -P bake.py -- <work folder> <Name> [size]   -> <work>/2_painted.blend + three pictures
import bpy,bmesh,json,sys,os,time,numpy as np
A=sys.argv[sys.argv.index('--')+1:];W,NAME=A[:2];SZ=int(A[2]) if len(A)>2 else 2048
C=bpy.context;D=bpy.data;t0=time.time()
def log(*a):print('T',*a,'%.0fs'%(time.time()-t0),flush=True)
def sel(os_,active=None):
    for x in C.selected_objects:x.select_set(False)
    for o in os_:o.hide_set(False);o.hide_render=False;o.select_set(True)
    C.view_layer.objects.active=active or os_[0]
low=[o for o in D.objects if o.name.startswith('L_')];hi=[o for o in D.objects if o.name.startswith('H_')];fur=[o for o in low if 'locks' in o];flat=[o for o in low if o.get('swatches') and 'src' not in o];rest=[o for o in low if o not in fur and o not in flat]
for o in low: # paint is taken in the resting face, whatever the sliders say (new shape keys start switched on)
    if o.data.shape_keys:
        o.active_shape_key_index=0
        for k in o.data.shape_keys.key_blocks:k.value=0
for o in rest:
    assert 'src' in o,o.name+' has no tag(): say which H_ parts it takes its looks from'
    for n in json.loads(o['src']):assert n in D.objects,(o.name,'wants',n,'which is not in the file')
STRIP=.115 if fur or flat or any(o.get('swatches') for o in rest) else 0. # bottom of the sheet: painted fur strips and plain colours
# ---------------- unwrap
def uvs(o):l=o.data.uv_layers.active.data;a=np.empty(len(l)*2);l.foreach_get('uv',a);return a.reshape(-1,2)
def setuv(o,a):o.data.uv_layers.active.data.foreach_set('uv',np.asarray(a).ravel())
for o in rest:
    if o.get('keep_uv') and o.data.uv_layers.active:continue
    sel([o]);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=np.radians(o.get('angle',80)),island_margin=.002,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT')
    if o.get('front'):
        co=np.array([v.co for v in o.data.vertices]);lv=np.array([l.vertex_index for l in o.data.loops]);q=co[lv];y0,y1=np.percentile(co[:,1],(2,70));w=1+.55*np.clip((q[:,1]-y0)/max(y1-y0,1e-6),0,1);setuv(o,np.c_[q[:,0]*w,q[:,2]-co[:,2].mean()]*2+.5)
for o in rest:
    if len(o.data.uv_layers)>1:
        for l in[l for l in o.data.uv_layers if not l.active]:o.data.uv_layers.remove(l)
    o.data.uv_layers.active.name='UVMap'
sel(rest);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.object.mode_set(mode='OBJECT')
for o in rest:setuv(o,uvs(o)*o.get('uv',1.))
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=.0032 if SZ>1024 else .005,shape_method='CONCAVE');bpy.ops.object.mode_set(mode='OBJECT')
al=np.concatenate([uvs(o) for o in rest]);log('packed',al.min(0).round(3),al.max(0).round(3))
for o in rest:a=uvs(o);a[:,1]=STRIP+a[:,1]*(1-STRIP);setuv(o,a)
# ---------------- painted strip: 24 fur tones, root at the bottom, tip at the top; then up to 6 plain colours (mouth, teeth, tongue)
K=24;CW=1/(K+6);cen=np.full((K,6),.1);rs=np.random.default_rng(1);SW=[]
if fur:
    data={o.name:json.loads(o['locks']) for o in fur};cols=np.concatenate([np.array(d['col']).reshape(-1,6) for d in data.values()]);cen=cols[rs.choice(len(cols),K,len(cols)<K)]
    for _ in range(30):
        b=((cols[:,None]-cen[None])**2).sum(2).argmin(1);cen=np.array([cols[b==k].mean(0) if (b==k).any() else cols[rs.integers(len(cols))] for k in range(K)])
    cen=cen[np.argsort(cen.sum(1))]
    for o in fur:
        d=data[o.name];cc=np.array(d['col']).reshape(-1,6);b=((cc[:,None]-cen[None])**2).sum(2).argmin(1);uv=np.zeros((len(o.data.vertices),2));jit=rs.uniform(-.12,.12,len(cc))
        for k,(st,rows,tg) in enumerate(d['kind']):
            x0=(b[k]+.5+jit[k])*CW
            for r in range(rows):
                for c,dx in enumerate((-.3*CW,0,.3*CW)):uv[st+r*3+c]=(x0+dx,(.04+.88*r/rows)*STRIP)
            uv[st+rows*3]=(x0,.93*STRIP)
        for l in list(o.data.uv_layers):o.data.uv_layers.remove(l)
        l=o.data.uv_layers.new(name='UVMap').data;lv=np.array([q.vertex_index for q in o.data.loops]);l.foreach_set('uv',uv[lv].ravel())
def swatch(o): # faces with a number in the 'swatch' attribute take plain colour <number> of o['swatches'] = [[r,g,b,roughness],..]
    tb=json.loads(o['swatches']);ids=[]
    for s in tb:
        if s not in SW:SW.append(s)
        ids.append(SW.index(s))
    assert len(SW)<=6,'at most 6 plain colours'
    if not o.data.uv_layers.active:o.data.uv_layers.new(name='UVMap')
    l=o.data.uv_layers.active.data;att=o.data.attributes['swatch']
    for p in o.data.polygons:
        k=att.data[p.index].value
        if k:
            for i in p.loop_indices:l[i].uv=((K+ids[k-1]+.5)*CW,.5*STRIP)
for o in low:
    if o.get('swatches'):swatch(o)
# ---------------- take the looks onto the sheet
s=C.scene;s.render.engine='CYCLES';pr=C.preferences.addons['cycles'].preferences;pr.compute_device_type='METAL';pr.get_devices()
for d in pr.devices:d.use=True
s.cycles.device='GPU';s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=False
if s.world is None:s.world=D.worlds.new('World')
for o in D.objects:
    if o.type=='LIGHT' or o.name in('Floor','Backdrop'):o.hide_render=True
SRC={o.name:json.loads(o['src']) for o in rest};[setattr(m,'name','old_'+m.name) for m in D.materials if m.name==NAME];mat=D.materials.new(NAME);mat.use_nodes=True;node=mat.node_tree.nodes.new('ShaderNodeTexImage');mat.node_tree.nodes.active=node
for o in low:o.data.materials.clear();o.data.materials.append(mat)
mats=list({m for v in SRC.values() for n in v for m in D.objects[n].data.materials});bsdf=lambda m:next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled')
has=lambda k:any(bsdf(m).inputs[k].links or bsdf(m).inputs[k].default_value>0 for m in mats)
glow=any(bsdf(m).inputs['Emission Strength'].default_value>0 and (bsdf(m).inputs['Emission Color'].links) for m in mats)
KIND=['color','normal','ao','rough']+(['metal'] if has('Metallic') else [])+(['glow'] if glow else [])
img={k:D.images.new(NAME+'_'+k,SZ,SZ,alpha=False,float_buffer=True) for k in KIND}
for k in img:img[k].colorspace_settings.name='Non-Color'
img['normal'].generated_color=(.5,.5,1,1);img['ao'].generated_color=(1,1,1,1)
def emit(kind,gain=1): # show one plain value from every material, or put the real material back
    for m in mats:
        t=m.node_tree;b=bsdf(m);o=next(n for n in t.nodes if n.bl_idname=='ShaderNodeOutputMaterial')
        for l in list(o.inputs['Surface'].links):t.links.remove(l)
        if kind is None:t.links.new(b.outputs[0],o.inputs['Surface']);continue
        e=t.nodes.get('EMIT_') or t.nodes.new('ShaderNodeEmission');e.name='EMIT_';sk=b.inputs[kind]
        for l in list(e.inputs['Color'].links):t.links.remove(l)
        e.inputs['Strength'].default_value=(b.inputs['Emission Strength'].default_value>0)*1. if kind=='Emission Color' else gain
        if sk.links:t.links.new(sk.links[0].from_socket,e.inputs['Color'])
        else:v=sk.default_value;e.inputs['Color'].default_value=(v,v,v,1) if isinstance(v,float) else tuple(v)
        t.links.new(e.outputs[0],o.inputs['Surface'])
def bake(kind,typ,samples,names=None,shade=None):
    node.image=img[kind];s.cycles.samples=samples
    for n in names or SRC:
        o=D.objects[n];show=set(SRC[n])
        if typ=='AO':show=set(json.loads(o['shade'])) if 'shade' in o else {h.name for h in hi if not h.get('no_shadow')};show|=set(SRC[n])
        for x in D.objects:x.hide_render=not(x.name in show or x is o)
        sel([D.objects[q] for q in SRC[n]]+[o],o);cage,ray=o.get('ray',(.006,.018));bpy.ops.object.bake(type=typ,use_selected_to_active=True,cage_extrusion=cage,max_ray_distance=ray,margin=5,margin_type='EXTEND',use_clear=False,normal_space='TANGENT')
    log(kind,'done')
for g in sorted({o.get('gain',1.) for o in rest}):emit('Base Color',g);bake('color','EMIT',12,[o.name for o in rest if o.get('gain',1.)==g])
emit('Roughness');bake('rough','EMIT',1)
if 'metal' in img:emit('Metallic');bake('metal','EMIT',1)
if 'glow' in img:emit('Emission Color');bake('glow','EMIT',12)
emit(None);bake('normal','NORMAL',12);s.world.light_settings.distance=.12;bake('ao','AO',64)
# ---------------- finish the sheet
def px(k):a=np.empty(SZ*SZ*4,np.float32);img[k].pixels.foreach_get(a);return a.reshape(SZ,SZ,4)[:,:,:3].copy()
col,nor,ao,ro=px('color'),px('normal'),px('ao')[:,:,0],px('rough')[:,:,0];me=px('metal')[:,:,0] if 'metal' in img else np.zeros_like(ro);gl=px('glow') if 'glow' in img else None
for n,a in(('color',col),('normal',nor),('ao',ao),('rough',ro)):assert np.isfinite(a).all(),n+' has broken numbers'
col*=(.45+.55*np.clip(ao,0,1)**.8)[:,:,None]
if STRIP:
    H=int(STRIP*SZ);yy=np.linspace(0,1,H)[:,None];strip=np.zeros((H,SZ,3));sr=np.full((H,SZ),.8)
    for k in range(K):
        a,b=int(k*CW*SZ),int((k+1)*CW*SZ);w=np.arange(b-a)/(b-a);r,t=cen[k,:3],cen[k,3:];g=np.clip(yy*1.08,0,1)**.9;line=.86+.14*np.sin(w*2*np.pi*7+.6*np.sin(yy*5+k))+.05*np.sin(w*2*np.pi*17+2*yy*3);edge=1-.28*np.abs(w-.5)*2;strip[:,a:b]=((r*(1-g)+t*g)[:,None,:]*(line*edge*(.62+.42*g))[:,:,None])
    for k,(r,g,b_,rg) in enumerate(SW):a,b=int((K+k)*CW*SZ),int((K+k+1)*CW*SZ);strip[:,a:b]=(r,g,b_);sr[:,a:b]=rg
    col[:H]=strip;nor[:H]=(.5,.5,1);ao[:H]=1;ro[:H]=sr;me[:H]=0
    if gl is not None:gl[:H]=0
srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055)
SHEET={}
def save(name,a,cs):
    if name in D.images:D.images[name].name='old_'+name # a base file may carry a sheet of the same name
    im=SHEET[name]=D.images.new(name,SZ,SZ,alpha=False);im.colorspace_settings.name=cs;o=np.ones((SZ,SZ,4),np.float32);o[:,:,:3]=np.clip(a,0,1);im.pixels.foreach_set(o.ravel());im.filepath_raw=W+'/'+name+'.png';im.file_format='PNG';im.save()
save(NAME+'_basecolor',srgb(col),'sRGB');save(NAME+'_nrm',nor,'Non-Color');save(NAME+'_orm',np.dstack([ao,ro,me]),'Non-Color')
if gl is not None:save(NAME+'_glow',srgb(gl),'sRGB')
for o in list(D.objects):
    if o not in low:D.objects.remove(o,do_unlink=True)
for k in list(img.values()):D.images.remove(k)
t=mat.node_tree;t.nodes.remove(node);b=bsdf(mat);L=t.links.new
def tex(n,cs):x=t.nodes.new('ShaderNodeTexImage');x.image=SHEET[NAME+n];x.image.colorspace_settings.name=cs;return x.outputs[0]
L(tex('_basecolor','sRGB'),b.inputs['Base Color']);sp=t.nodes.new('ShaderNodeSeparateColor');L(tex('_orm','Non-Color'),sp.inputs[0]);L(sp.outputs['Green'],b.inputs['Roughness']);L(sp.outputs['Blue'],b.inputs['Metallic']);nm=t.nodes.new('ShaderNodeNormalMap');L(tex('_nrm','Non-Color'),nm.inputs['Color']);L(nm.outputs[0],b.inputs['Normal']);mat.use_backface_culling=False
if gl is not None:L(tex('_glow','sRGB'),b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=2.
for o in low:o.hide_render=False;o.select_set(False)
D.orphans_purge(do_recursive=True);bpy.ops.wm.save_as_mainfile(filepath=W+'/2_painted.blend');log('saved')
