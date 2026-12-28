# facetest.py: Blender -b <work>/3_rigged.blend -P facetest.py -- <Name> <out.jpg folder>: mouth shut / open, blink, hand open / closed
import sys,os,math;H=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[H,os.path.normpath(H+'/../../kit')]
import bpy,numpy as np;from mathutils import *;from pose import *;from table import T;from faces import F as FA
N,OUT=sys.argv[sys.argv.index('--')+1:][:2];D=bpy.data;S=bpy.context.scene;P=Pose();h=P.info['height'];SK=H+'/../../../game/assets/characters/skins/'
def mat(o,img,near=False):
    m=D.materials.new('x');m.use_nodes=True;n=m.node_tree.nodes.new('ShaderNodeTexImage');n.image=img;n.interpolation='Closest' if near else 'Linear';b=next(q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED');m.node_tree.links.new(n.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.25 if near else .75;o.data.materials.clear();o.data.materials.append(m)
PAL=dict(CaveTroll=['#080504','#ffd23a','#e06a08','#e8d9a8','#3b4a48'],Minotaur=['#04060a','#ffffff','#5fb4ff','#20242e','#191b28'],LizardWarrior=['#060804','#ffe04a','#e88f10','#d8d29a','#3c6a24'],GoblinShaman=['#0a0604','#ffc846','#c86a12','#efe6c4','#6d8468'],Gargoyle=['#0a0202','#ffb070','#ff4a1c','#4a1410','#39424f'],Hellhound=['#0a0301','#ffd060','#ff7a18','#5a1a08','#171518'])
lin=lambda c:[int(c[i:i+2],16)/255 for i in(1,3,5)]+[1]
im=D.images.new('pal',16,1);im.pixels[:]=sum([lin(c) for c in PAL[N]+['#6a1a20','#e9dfc2','#93343a','#1c0508']]+[[0,0,0,1]]*7,[])
body=D.objects[N+'_Body'];feat=D.objects[N+'_Features'];mat(body,D.images.load(SK+(N if N!='Hellhound' else 'Hellhound_fur')+'.png'));mat(feat,im,True)
S.render.engine='BLENDER_EEVEE' if 'BLENDER_EEVEE' in [e.identifier for e in S.render.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE_NEXT';S.render.resolution_x=S.render.resolution_y=480;S.view_settings.view_transform='Standard'
w=D.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.55,.6,.65,1);w.node_tree.nodes['Background'].inputs[1].default_value=.7
l=D.objects.new('l',D.lights.new('l','SUN'));l.data.energy=3;l.rotation_euler=(.9,.2,.5);S.collection.objects.link(l);cam=D.objects.new('c',D.cameras.new('c'));S.collection.objects.link(cam);S.camera=cam;cam.data.lens=70;cam.data.clip_start=.01
eye=(P.rest['LeftEye'].to_translation()+P.rest['RightEye'].to_translation())/2;s=dict(CaveTroll=.75,Minotaur=.5,LizardWarrior=.50,GoblinShaman=.40,Gargoyle=.5,Hellhound=.46)[N]*h/T[N]['read'];c=eye+Vector((0,.02*h,-.17*s));pics=[]
def shot(at,d,size,name):
    d=Vector(d).normalized();cam.matrix_world=Matrix.Translation(at+d*size*2.1)@(-d).to_track_quat('-Z','Y').to_matrix().to_4x4();S.render.filepath='/tmp/ft_%s_%s.png'%(N,name);bpy.ops.render.render(write_still=True);pics.append(S.render.filepath)
def pose(j=0,lid=0,f=0,look=0,ear=0):
    P.reset();P.curl('Jaw',0);P.turn('Jaw',j);[P.turn(a+'Lid',lid) for a in('Left','Right')];[P.turn(a+'Eye',0,look) for a in('Left','Right')];[P.turn(a+'Ear',0,0,ear*(1 if a=='Left' else -1)) for a in('Left','Right')]
    for n in('Index','Middle','Ring'):P.curl('Left'+n+'A',f);P.curl('Left'+n+'B',f*1.2)
    P.curl('LeftThumbA',f*.4);P.curl('LeftThumbB',f*.7);P.write()
pose();shot(c,(0,-1,.05),s,'a');shot(c,(.8,-1,.0),s,'b');pose(26,0,0,18);shot(c,(0,-1,.05),s,'c');shot(c,(.8,-1,.0),s,'d');shot(c,(1,-.25,.0),s,'e');pose(8,60);shot(c,(.3,-1,.05),s,'f')
if 'LeftMiddleA' in P.rest:
    q=P.rest['LeftMiddleA'].to_translation();z=.42*h/2.8 if N!='GoblinShaman' else .26;pose(0,0,-25);shot(q,(.6,-1,.1),z*1.5,'g');pose(0,0,50);shot(q,(.6,-1,.1),z*1.5,'h')
from subprocess import run
run(['/opt/homebrew/bin/ffmpeg','-v','error','-y']+sum([['-i',p] for p in pics],[])+['-filter_complex','hstack=%d'%len(pics),OUT+'/ft_%s.jpg'%N])
