# measure.py: pictures of a model with a measuring grid in the numbers table.py uses. Blender -b --factory-startup -P measure.py -- <out folder> <Name> ; then grid.py draws the lines
import sys,os,json;H=os.path.dirname(os.path.abspath(__file__));K=os.path.normpath(H+'/../../kit');sys.path[:0]=[H,K]
from adopt import *;from table import T
OUT,N=sys.argv[sys.argv.index('--')+1:][:2];t=T[N];clean();m=Model(dict(model=t['model']+'.glb',height=t['read']),N);o=m.o;h=t['read'];S=C.scene;sp=t['spine']
im=D.images.load(H+'/../../../game/assets/characters/skins/'+(N if N!='Hellhound' else 'Hellhound_fur')+'.png');mt=D.materials.new('M');mt.use_nodes=True;nd=mt.node_tree.nodes.new('ShaderNodeTexImage');nd.image=im;mt.node_tree.nodes.active=nd;o.data.materials.clear();o.data.materials.append(mt);o.data.polygons.foreach_set('material_index',[0]*len(o.data.polygons))
S.render.engine='BLENDER_WORKBENCH';S.display.shading.light='STUDIO';S.display.shading.color_type='TEXTURE';S.display.shading.show_cavity=True;S.render.resolution_x=S.render.resolution_y=1000;S.render.image_settings.file_format='PNG';S.view_settings.view_transform='Standard'
cam=D.objects.new('c',D.cameras.new('c'));S.collection.objects.link(cam);S.camera=cam;cam.data.type='ORTHO';info={}
hd=(np.array(sp[5])+np.array(sp[6]))/2;L=t['L'];hl=(np.array(L['WR'])*.3+np.array(L['HAND'])*.7);s=dict(CaveTroll=1.0,Minotaur=.62,LizardWarrior=.55,GoblinShaman=.5,Gargoyle=.7,Hellhound=.5)[N];g=s*.62
from mathutils import Matrix
for n,c,size,d in(('side',hd,s,(1,0,0)),('front',hd,s,(0,-1,0)),('top',hd,s,(0,0,1)),('hside',hl,g,(1,0,0)),('hfront',hl,g,(0,-1,0)),('hin',hl,g,(-1,0,0)),('hback',hl,g,(0,1,0))):
    d=np.array(d,float);cam.data.ortho_scale=size;q=Vector(-d).to_track_quat('-Z','Y');cam.matrix_world=Matrix.Translation(Vector(c+d*3))@q.to_matrix().to_4x4();cam.data.clip_start=3-(size*.5 if n in('hin','hback','hfront') else 2.5);r=q@Vector((1,0,0));u=q@Vector((0,1,0));S.render.filepath=OUT+'/%s_%s.png'%(N,n);bpy.ops.render.render(write_still=True);info[n]=dict(c=[float(v) for v in c],size=size,r=list(r),u=list(u))
json.dump(info,open(OUT+'/%s.json'%N,'w'))
