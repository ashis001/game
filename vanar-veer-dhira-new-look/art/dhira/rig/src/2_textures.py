# Step 2: one texture sheet for the whole hero, taken from the sculpt. Blender -b <work>/1_light.blend -P 2_textures.py -- <work folder> [size]
import bpy,bmesh,json,sys,os,numpy as np,time
A=sys.argv[sys.argv.index('--')+1:];W=A[0];SZ=int(A[1]) if len(A)>1 else 2048
C=bpy.context;D=bpy.data;t0=time.time()
def log(*a):print('T',*a,'%.0fs'%(time.time()-t0),flush=True)
def sel(os,active=None):
    for x in C.selected_objects:x.select_set(False)
    for o in os:o.hide_set(False);o.hide_render=False;o.select_set(True)
    C.view_layer.objects.active=active or os[0]
low=[o for o in D.objects if o.name.startswith('L_')];fur=[o for o in low if o.name in('L_Hair','L_Tufts')];mouth=D.objects['L_Mouth'];eyes=D.objects['L_Eyes'];rest=[o for o in low if o not in fur+[mouth,eyes]]
STRIP=.115 # bottom of the sheet: painted fur strips and mouth colours
# ---- unwrap
SC={'L_Face':2.3,'L_Hands':1.35,'L_Conch':1.4,'L_Ears':1.2,'L_Scalp':.75,'L_Staff':.8,'L_Cord':.6,'L_Body':.85,'L_Scarf':.9,'L_Dhoti':.9,'L_Wraps':.8,'L_Feet':1.1}
for o in rest:
    sel([o]);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=np.radians(89 if o.name in('L_Face','L_Scarf','L_Sash','L_Conch','L_Leather','L_Cord','L_Pleats') else 74),island_margin=.002,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT')
def uvs(o):
    l=o.data.uv_layers.active.data;a=np.empty(len(l)*2);l.foreach_get('uv',a);return a.reshape(-1,2)
def setuv(o,a):o.data.uv_layers.active.data.foreach_set('uv',a.ravel())
if D.objects.get('L_Face'): # the face as one flat piece, seen from the front, spread at the sides
    o=D.objects['L_Face'];co=np.array([v.co for v in o.data.vertices]);lv=np.array([l.vertex_index for l in o.data.loops]);q=co[lv];w=1+.55*np.clip((q[:,1]+.15)/.1,0,1);setuv(o,np.c_[q[:,0]*w,q[:,2]-1.25]*2+.5)
sel(rest+[eyes]);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.object.mode_set(mode='OBJECT')
for o in rest+[eyes]:
    k=SC.get(o.name,1.0) if o is not eyes else 1.5;setuv(o,uvs(o)*k)
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=.0032,shape_method='CONCAVE');bpy.ops.object.mode_set(mode='OBJECT')
al=np.concatenate([uvs(o) for o in rest+[eyes]]);log('packed',al.min(0).round(3),al.max(0).round(3))
for o in rest+[eyes]:a=uvs(o);a[:,1]=STRIP+a[:,1]*(1-STRIP);a[:,0]*=1;setuv(o,a)
# ---- painted strip: 24 fur tones, root at the bottom and tip at the top, then mouth colours
data=json.load(open(W+'/locks.json'))
for s in('Hair','Tufts'): # the crown stands free in the light, so its paint is lighter than the coat's (measured against the sculpt)
    data[s]['col']=[(np.array(c).reshape(6)*np.tile((1.4,1.45,2.0),2)).tolist() if k[2]=='crown' else np.array(c).reshape(6).tolist() for c,k in zip(data[s]['col'],data[s]['kind'])]
cols=np.concatenate([np.array(data[s]['col']).reshape(-1,6) for s in('Hair','Tufts')]);K=24;rs=np.random.default_rng(1);cen=cols[rs.choice(len(cols),K,False)]
for _ in range(30):
    d=((cols[:,None]-cen[None])**2).sum(2);b=d.argmin(1);cen=np.array([cols[b==k].mean(0) if (b==k).any() else cols[rs.integers(len(cols))] for k in range(K)])
cen=cen[np.argsort(cen.sum(1))];CW=1/(K+6)
i0=0
for s in('Hair','Tufts'):
    o=D.objects['L_'+s];n=len(data[s]['col']);cc=np.array(data[s]['col']).reshape(-1,6);b=((cc[:,None]-cen[None])**2).sum(2).argmin(1)
    uvv=np.zeros((len(o.data.vertices),2));jit=rs.uniform(-.12,.12,n)
    for k,(st,rows,tag) in enumerate(data[s]['kind']):
        x0=(b[k]+.5+jit[k])*CW;hw=.3*CW
        for r in range(rows):
            y=(.04+.88*r/rows)*STRIP
            for c,dx in enumerate((-hw,0,hw)):uvv[st+r*3+c]=(x0+dx,y)
        uvv[st+rows*3]=(x0,.93*STRIP)
    l=o.data.uv_layers.new(name='UVMap').data;lv=np.array([q.vertex_index for q in o.data.loops]);l.foreach_set('uv',uvv[lv].ravel())
def swatch(o,f):
    l=o.data.uv_layers.active.data;att=o.data.attributes.get('swatch')
    for p in o.data.polygons:
        k=att.data[p.index].value if att else 0
        if k:
            for i in p.loop_indices:l[i].uv=((K+k+.5)*CW,.5*STRIP)
mouth.data.uv_layers.new(name='UVMap');swatch(mouth,None);swatch(D.objects['L_Face'],None)
# ---- take the sculpt's looks onto the sheet
s=C.scene;s.render.engine='CYCLES'
pr=C.preferences.addons['cycles'].preferences;pr.compute_device_type='METAL';pr.get_devices()
for d in pr.devices:d.use=True
s.cycles.device='GPU';s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=False
for o in D.objects:
    if o.type=='LIGHT' or o.name=='Floor':o.hide_render=True
SRC={'L_Body':['Body','Tufts'],'L_Hands':['Hands'],'L_Feet':['Feet'],'L_Scalp':['Head','Hair'],'L_Ears':['Head'],'L_Face':['Head'],'L_Dhoti':['Dhoti'],'L_Scarf':['Scarf'],'L_Sash':['Sash'],'L_Pleats':['Pleats'],'L_Cord':['Cord'],'L_Conch':['Conch'],'L_Leather':['Leather'],'L_Wraps':['Wraps'],'L_Staff':['Staff'],'L_Eyes':['Eyes']}
RAY={'L_Body':(.022,.05),'L_Scalp':(.02,.045),'L_Dhoti':(.012,.03),'L_Wraps':(.008,.02),'L_Staff':(.006,.014),'L_Face':(.004,.012),'L_Eyes':(.003,.008)}
mat=D.materials.new('Dhira');mat.use_nodes=True;node=mat.node_tree.nodes.new('ShaderNodeTexImage');mat.node_tree.nodes.active=node
for o in low:o.data.materials.clear();o.data.materials.append(mat)
img={k:D.images.new('Dhira_'+k,SZ,SZ,alpha=False,float_buffer=True) for k in('color','normal','ao','rough')}
for k in img:img[k].colorspace_settings.name='Non-Color'
img['normal'].generated_color=(.5,.5,1,1);img['ao'].generated_color=(1,1,1,1)
hi=sorted({n for v in SRC.values() for n in v});mats={m for n in hi for m in D.objects[n].data.materials}
# the sculpt's cloth has a soft sheen that the one game material lacks; brighter paint makes up for it (measured)
gain={m:g for n,g in(('Scarf',1.55),('Sash',1.35)) for m in D.objects[n].data.materials}
def emit(kind): # show one plain value from every sculpt material, or put the real material back
    for m in mats:
        t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');o=next(n for n in t.nodes if n.bl_idname=='ShaderNodeOutputMaterial')
        for l in list(o.inputs['Surface'].links):t.links.remove(l)
        if kind is None:t.links.new(b.outputs[0],o.inputs['Surface']);continue
        e=t.nodes.get('EMIT_') or t.nodes.new('ShaderNodeEmission');e.name='EMIT_';e.inputs['Strength'].default_value=gain.get(m,1) if kind=='Base Color' else 1;sk=b.inputs[kind]
        for l in list(e.inputs['Color'].links):t.links.remove(l)
        if sk.links:t.links.new(sk.links[0].from_socket,e.inputs['Color'])
        else:v=sk.default_value;e.inputs['Color'].default_value=(v,v,v,1) if isinstance(v,float) else tuple(v)
        t.links.new(e.outputs[0],o.inputs['Surface'])
def bake(kind,typ,samples,names):
    node.image=img[kind];s.cycles.samples=samples
    for n in names:
        o=D.objects[n]
        for x in D.objects:x.hide_render=not(x.name in(SRC[n] if typ!='AO' else (SRC[n] if n in('L_Scarf','L_Sash') else [h for h in hi if n in('L_Conch','L_Cord') or h not in('Conch','Cord')])) or x is o)
        sel([D.objects[q] for q in SRC[n]]+[o],o);cage,ray=RAY.get(n,(.006,.018))
        bpy.ops.object.bake(type=typ,use_selected_to_active=True,cage_extrusion=cage,max_ray_distance=ray,margin=5,margin_type='EXTEND',use_clear=False,normal_space='TANGENT')
    log(kind,'done')
emit('Base Color');bake('color','EMIT',12,SRC);emit('Roughness')
for m in mats:
    if m.name=='Fur':m.node_tree.nodes['EMIT_'].inputs['Color'].default_value=(.86,.86,.86,1)
bake('rough','EMIT',1,SRC);emit(None);bake('normal','NORMAL',12,SRC)
s.world.light_settings.distance=.12;bake('ao','AO',64,[n for n in SRC if n!='L_Eyes'])
# ---- finish the sheet
def px(k):a=np.empty(SZ*SZ*4,np.float32);img[k].pixels.foreach_get(a);return a.reshape(SZ,SZ,4)[:,:,:3].copy()
col,nor,ao,ro=px('color'),px('normal'),px('ao')[:,:,0],px('rough')[:,:,0]
H=int(STRIP*SZ);yy=np.linspace(0,1,H)[:,None];xx=np.arange(SZ)/SZ
ey=D.objects['L_Eyes'];eu=uvs(ey);
strip=np.zeros((H,SZ,3));sr=np.full((H,SZ),.8)
for k in range(K):
    a,b=int(k*CW*SZ),int((k+1)*CW*SZ);w=np.arange(b-a)/(b-a);r,t=cen[k,:3],cen[k,3:];g=np.clip(yy*1.08,0,1)**.9
    line=.86+.14*np.sin(w*2*np.pi*7+.6*np.sin(yy*5+k))+.05*np.sin(w*2*np.pi*17+2*yy*3);edge=1-.28*np.abs(w-.5)*2
    strip[:,a:b]=((r*(1-g)+t*g)[:,None,:]*(line*edge*(.62+.42*g))[:,:,None])
for k,c,rg in((1,(.30,.035,.03),.5),(2,(.36,.05,.045),.42),(3,(.86,.80,.68),.25),(4,(.55,.13,.13),.4),(5,(.20,.055,.04),.6)):
    a,b=int((K+k)*CW*SZ),int((K+k+1)*CW*SZ);strip[:,a:b]=c;sr[:,a:b]=rg
if True:
    dark=.45+.55*np.clip(ao,0,1)**.8
    col=col*dark[:,:,None]
col[:H]=strip;nor[:H]=(.5,.5,1);ao[:H]=1;ro[:H]=sr
srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055)
def save(name,a,cs):
    im=D.images.new(name,SZ,SZ,alpha=False);im.colorspace_settings.name=cs;o=np.ones((SZ,SZ,4),np.float32);o[:,:,:3]=np.clip(a,0,1);im.pixels.foreach_set(o.ravel());im.filepath_raw=W+'/'+name+'.png';im.file_format='PNG';im.save();return im
save('Dhira_basecolor',srgb(col),'sRGB');save('Dhira_nrm',nor,'Non-Color');save('Dhira_orm',np.dstack([ao,ro,np.zeros_like(ro)]),'Non-Color')
for o in list(D.objects):
    if not o.name.startswith('L_'):D.objects.remove(o,do_unlink=True)
for k in list(img.values()):D.images.remove(k)
# ---- the one game material
t=mat.node_tree;t.nodes.remove(node);b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled')
def tex(n,cs):x=t.nodes.new('ShaderNodeTexImage');x.image=D.images[n];x.image.colorspace_settings.name=cs;return x
t.links.new(tex('Dhira_basecolor','sRGB').outputs[0],b.inputs['Base Color']);o=tex('Dhira_orm','Non-Color');sp=t.nodes.new('ShaderNodeSeparateColor');t.links.new(o.outputs[0],sp.inputs[0]);t.links.new(sp.outputs['Green'],b.inputs['Roughness']);t.links.new(sp.outputs['Blue'],b.inputs['Metallic'])
nm=t.nodes.new('ShaderNodeNormalMap');t.links.new(tex('Dhira_nrm','Non-Color').outputs[0],nm.inputs['Color']);t.links.new(nm.outputs[0],b.inputs['Normal']);mat.use_backface_culling=False
for o in low:o.hide_render=False;o.select_set(False)
D.orphans_purge(do_recursive=True)
bpy.ops.wm.save_as_mainfile(filepath=W+'/2_textured.blend');log('saved')
