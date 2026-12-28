import bpy,sys,math,os,numpy as np
from mathutils import Matrix,Vector,Quaternion
HERE='/Users/nitishpradhan/Desktop/game/sculpt_tests/toby/film/';W=1.1
C=np.array([[1,0,0],[0,0,-1],[0,1,0.]]) # glTF -> Blender
sys_argv=sys.argv;sys.argv=['rig.py',HERE+'toby_fear.glb','x'];exec(open(HERE+'../rig/rig.py').read().split('# ---------- write')[0]);sys.argv=sys_argv
bpy.ops.wm.read_factory_settings(use_empty=True);SC_=bpy.context.scene
def col(n):
    c=bpy.data.collections.new(n);SC_.collection.children.link(c);return c
SET,WALLP,CAST=col('SET'),col('WALLP'),col('CAST')
def mat(name,color=(.5,.5,.5),rough=.6,metal=0,img=None,bump=None,rimg=None,scale=(1,1),emit=None,noise=0,nscale=40,coat=0,bs=.3):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;b=nt.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(*color,1);b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal;b.inputs['Coat Weight'].default_value=coat
    if emit:b.inputs['Emission Color'].default_value=(*emit[0],1);b.inputs['Emission Strength'].default_value=emit[1]
    uv=nt.nodes.new('ShaderNodeUVMap');mp=nt.nodes.new('ShaderNodeMapping');nt.links.new(uv.outputs[0],mp.inputs[0]);mp.inputs['Scale'].default_value=(*scale,1)
    def tx(p,data=False):
        t=nt.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(HERE+'tex/'+p,check_existing=True);nt.links.new(mp.outputs[0],t.inputs[0])
        if data:t.image.colorspace_settings.name='Non-Color'
        return t
    if img:nt.links.new(tx(img).outputs[0],b.inputs['Base Color'])
    if rimg:nt.links.new(tx(rimg,True).outputs[0],b.inputs['Roughness'])
    if bump or noise:
        bp=nt.nodes.new('ShaderNodeBump');bp.inputs['Strength'].default_value=bs if bump else noise;bp.inputs['Distance'].default_value=.004
        if bump:nt.links.new(tx(bump,True).outputs[0],bp.inputs['Height'])
        else:
            n=nt.nodes.new('ShaderNodeTexNoise');tc=nt.nodes.new('ShaderNodeTexCoord');nt.links.new(tc.outputs['Object'],n.inputs[0]);n.inputs['Scale'].default_value=nscale;nt.links.new(n.outputs[0],bp.inputs['Height'])
        nt.links.new(bp.outputs[0],b.inputs['Normal'])
    return m
WALL=mat('wall',rough=.72,img='wall.png',bump='wall_b.png',bs=.25);FLOOR=mat('floor',img='floor.png',bump='floor_b.png',rimg='floor_r.png',bs=.6);RUG=mat('rug',rough=.95,img='rug.png',noise=.5,nscale=500)
WOOD=mat('wood',(.055,.024,.014),.42,noise=.25,nscale=30,coat=.25);WOOD2=mat('wood2',(.085,.038,.02),.45,noise=.25,nscale=26,coat=.2);CEIL=mat('ceil',(.16,.13,.10),.95,noise=.5,nscale=9);BRASS=mat('brass',(.55,.36,.13),.32,1);GOLD=mat('gold',(.42,.27,.09),.38,1,noise=.5,nscale=60);BLACK=mat('black',(.012,.012,.014),.35);CLOTH=mat('curtain',(.10,.022,.03),.95,noise=.3,nscale=300);PLASTIC=mat('torch',(.02,.022,.025),.3,.6)
def obj(n,me,m,c=SET,loc=(0,0,0),rot=(0,0,0)):
    o=bpy.data.objects.new(n,me);c.objects.link(o);o.location=loc;o.rotation_euler=rot
    if m:me.materials.append(m)
    return o
def box(n,s,loc,m,c=SET,bev=.006,rot=(0,0,0)):
    x,y,z=[k/2 for k in s];v=[(a*x,b*y,d*z) for a in(-1,1) for b in(-1,1) for d in(-1,1)];f=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)];me=bpy.data.meshes.new(n);me.from_pydata(v,[],f);me.update();o=obj(n,me,m,c,loc,rot)
    if bev:
        b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=2
    return o
def quad(n,p,uv,m,c=SET):
    me=bpy.data.meshes.new(n);me.from_pydata(p,[],[(0,1,2,3)]);u=me.uv_layers.new();[setattr(u.data[i],'uv',uv[i]) for i in range(4)];return obj(n,me,m,c)
def lathe(n,prof,m,c=SET,loc=(0,0,0),seg=28,rot=(0,0,0)):
    v=[(r*math.cos(2*math.pi*k/seg),r*math.sin(2*math.pi*k/seg),z) for r,z in prof for k in range(seg)];f=[(i*seg+k,i*seg+(k+1)%seg,(i+1)*seg+(k+1)%seg,(i+1)*seg+k) for i in range(len(prof)-1) for k in range(seg)];me=bpy.data.meshes.new(n);me.from_pydata(v,[],f);[setattr(p,'use_smooth',True) for p in me.polygons];return obj(n,me,m,c,loc,rot)
Y0,Y1,HT=-4.2,9.0,2.75;L=Y1-Y0
quad('floor',[(-W,Y0,0),(W,Y0,0),(W,Y1,0),(-W,Y1,0)],[(0,0),(1,0),(1,L/2.2),(0,L/2.2)],FLOOR);quad('ceiling',[(-W,Y0,HT),(-W,Y1,HT),(W,Y1,HT),(W,Y0,HT)],[(0,0)]*4,CEIL)
rg=quad('rug',[(-.48,-3.2,.012),(.48,-3.2,.012),(.48,7.6,.012),(-.48,7.6,.012)],[(0,0),(1,0),(1,10.8/1.9),(0,10.8/1.9)],RUG)
MY,MZ0,MZ1,MH=2.05,.22,2.02,.47 # the mirror: centre y, bottom, top, half width
def wall(x,y0,y1,z0,z1,c):
    s=1 if x>0 else -1;p=[(x,y0,z0),(x,y1,z0),(x,y1,z1),(x,y0,z1)];t=.55;u=[(q[1]/t,q[2]/t) for q in p];quad('wall',p if s<0 else p[::-1],u if s<0 else u[::-1],WALL,c)
wall(-W,Y0,Y1,0,HT,SET)
for a in((Y0,MY-MH,0,HT),(MY+MH,Y1,0,HT),(MY-MH,MY+MH,0,MZ0),(MY-MH,MY+MH,MZ1,HT)):wall(W,*a,WALLP)
def panel(x,y0,y1,c):
    s=1 if x>0 else -1;box('wains',(.02,y1-y0,.92),(x-s*.01,(y0+y1)/2,.46),WOOD,c,.002);box('rail',(.05,y1-y0,.05),(x-s*.025,(y0+y1)/2,.94),WOOD2,c,.012);box('base',(.045,y1-y0,.16),(x-s*.022,(y0+y1)/2,.08),WOOD2,c,.01);n=max(1,round((y1-y0)/.62));w=(y1-y0)/n
    for i in range(n):
        yc=y0+w*(i+.5)
        for dy,dz,sy,sz in((0,.29,w-.16,.022),(0,-.29,w-.16,.022),(-(w-.16)/2,0,.022,.58),((w-.16)/2,0,.022,.58)):box('mould',(.02,sy,sz),(x-s*.028,yc+dy,.53+dz),WOOD2,c,.007)
def door(x,y,c,ajar=0):
    s=1 if x>0 else -1;w,h=.86,2.08
    for dy in(-w/2-.05,w/2+.05):box('jamb',(.07,.10,h+.1),(x-s*.035,y+dy,h/2+.05),WOOD2,c,.012)
    box('lintel',(.09,w+.28,.13),(x-s*.045,y,h+.11),WOOD2,c,.015);box('void',(.012,w,h),(x-s*.006,y,h/2),BLACK,c,0)
    a=ajar;hx,hy=x-s*.022,y-w/2;R=Matrix.Translation((hx,hy,0))@Matrix.Rotation(s*a,4,'Z')
    def pc(sz,l,m,b=.01):o=box('door',sz,(0,0,0),m,c,b);o.matrix_world=R@Matrix.Translation(l)
    pc((.035,w-.02,h),(0,w/2,h/2),WOOD)
    for zc,hh in((.50,.62),(1.42,.92)):
        for yc in(w*.27,w*.73):
            pc((.05,w*.36,hh),(0,yc,zc),WOOD2,.018);pc((.056,w*.36-.07,hh-.07),(0,yc,zc),WOOD,.02)
    k=lathe('knob',[(0,0),(.012,.0),(.012,.03),(.03,.04),(.034,.055),(.026,.072),(0,.078)],BRASS,c);k.matrix_world=R@Matrix.Translation((-s*.018,w-.09,1.0))@Matrix.Rotation(-s*math.pi/2,4,'Y')
DL=[4.9,.1];DR=[5.6,-1.3]
def run(x,ds,c,skip=None):
    e=sorted([(d-.55,d+.55) for d in ds]+([skip] if skip else []));y=Y0
    for a,b in e+[(Y1,Y1)]:
        if a-y>.12:panel(x,y,a,c)
        y=b
run(-W,DL,SET);run(W,DR,WALLP,(MY-MH-.13,MY+MH+.13));door(-W,4.9,SET);door(-W,.1,SET,ajar=.38);door(W,5.6,WALLP);door(W,-1.3,WALLP)
for x,c in((-W,SET),(W,WALLP)):
    s=1 if x>0 else -1
    for k,(a,b) in enumerate(((.05,.10),(.09,.05))):box('crown',(a,L,b),(x-s*a/2,(Y0+Y1)/2,HT-(.05 if k==0 else .115)),WOOD2,c,.02)
for y in(-2.6,.6,3.8,7.):box('beam',(2*W,.13,.12),(0,y,HT-.06),WOOD,SET,.012)
def picture(x,y,z,k,c,w=.36,h=.48,tilt=0):
    s=1 if x>0 else -1;P=mat(f'p{k}',rough=.35,img=f'p{k}.png',coat=.4);e=[(x-s*.03,y-s*w/2*1,z-h/2),(x-s*.03,y+s*w/2,z-h/2),(x-s*.03,y+s*w/2,z+h/2),(x-s*.03,y-s*w/2,z+h/2)];u=[(1,0),(0,0),(0,1),(1,1)]
    os=[quad('pic',e,u,P,c)]+[box('fr',(.045,sy,sz),(x-s*.02,y+dy,z+dz),GOLD,c,.014) for dy,dz,sy,sz in((0,h/2,w+.09,.055),(0,-h/2,w+.09,.055),(-w/2,0,.055,h),(w/2,0,.055,h))]
    if tilt:
        M=Matrix.Translation((0,y,z))@Matrix.Rotation(tilt,4,'X')@Matrix.Translation((0,-y,-z));bpy.context.view_layer.update()
        for o in os:o.matrix_world=M@o.matrix_world
picture(-W,1.55,1.62,0,SET);picture(-W,2.75,1.62,1,SET,tilt=.07);picture(-W,6.7,1.62,2,SET);picture(W,.35,1.62,2,WALLP);picture(W,3.9,1.62,0,WALLP);picture(W,7.0,1.62,1,WALLP);picture(-W,-1.6,1.62,2,SET)
# long clock
CK=(-W+.17,3.72);box('clock',(.30,.40,1.25),(*CK,.72),WOOD2,SET,.015);box('clock',(.34,.46,.12),(*CK,.06),WOOD2,SET,.02);box('clock',(.34,.48,.50),(*CK,1.58),WOOD2,SET,.02);box('clock',(.38,.54,.07),(*CK,1.86),WOOD2,SET,.02);box('cw',(.01,.24,.85),(CK[0]+.152,CK[1],.75),BLACK,SET,0)
FACE=mat('dial',(.55,.47,.33),.5,emit=((.5,.4,.25),.05));lathe('dial',[(0,0),(.17,0),(.175,-.01)],FACE,SET,(CK[0]+.178,CK[1],1.58),40,(0,math.pi/2,0));lathe('rim',[(.165,-.01),(.17,.012),(.19,.012),(.195,-.01)],BRASS,SET,(CK[0]+.178,CK[1],1.58),40,(0,math.pi/2,0))
for a,l in((-.12,.10),(.45,.14)):h=box('hand',(.004,.010,l),(0,0,0),BLACK,SET,0);h.matrix_world=Matrix.Translation((CK[0]+.186,CK[1],1.58))@Matrix.Rotation(a,4,'X')@Matrix.Translation((0,0,l/2))
PEND=lathe('pend',[(0,.01),(.05,.004),(.055,0),(.05,-.004),(0,-.01)],BRASS,SET);ROD=box('rod',(.006,.008,.6),(0,0,0),BRASS,SET,0);ROD.hide_render=True
# window
for x in(-1,1):wallw=quad('ew',[(x*W,Y1,0),(x*.52,Y1,0),(x*.52,Y1,HT),(x*W,Y1,HT)][::x],[(0,0),(1,0),(1,5),(0,5)],WALL)
quad('ew',[(-.52,Y1,0),(.52,Y1,0),(.52,Y1,.75),(-.52,Y1,.75)],[(0,0),(2,0),(2,1.4),(0,1.4)],WALL);quad('ew',[(-.52,Y1,2.35),(.52,Y1,2.35),(.52,Y1,HT),(-.52,Y1,HT)],[(0,0),(2,0),(2,.7),(0,.7)],WALL)
for sx,sz,x,z in((1.16,.09,0,.75),(1.16,.09,0,2.35),(.09,1.6,-.52,1.55),(.09,1.6,.52,1.55),(.035,1.6,0,1.55),(1.04,.035,0,1.28),(1.04,.035,0,1.82)):box('win',(sx,.08,sz),(x,Y1-.02,z),WOOD2,SET,.01)
SKY=mat('sky',(0,0,0),1,emit=((.16,.30,.52),1.2));quad('sky',[(-3,Y1+1.5,-1),(3,Y1+1.5,-1),(3,Y1+1.5,4),(-3,Y1+1.5,4)],[(0,0)]*4,SKY)
for sx in(-1,1):
    n=60;v=[];f=[]
    for i in range(n+1):
        u=i/n
        for z in(2.5,1.3,.08):
            sq=(.36 if z>2 else .24 if z>1 else .30);v.append((sx*(.60-sq*u+.0),Y1-.14+.028*math.sin(u*34)+.012*math.sin(u*13),z))
    for i in range(n):
        for k in(0,1):f.append((i*3+k,i*3+k+1,i*3+k+4,i*3+k+3))
    me=bpy.data.meshes.new('cur');me.from_pydata(v,[],f);[setattr(p,'use_smooth',True) for p in me.polygons];obj('curtain',me,CLOTH)
box('rod',(1.5,.03,.03),(0,Y1-.14,2.52),BRASS,SET,.012)
box('endwall',(2*W,.05,HT),(0,Y0,HT/2),WOOD,SET,0)
# table with a dead plant beside the far door
TB=(W-.2,4.35);TBC=WALLP
box('tb',(.32,.62,.035),(*TB,.80),WOOD2,TBC,.01);box('tb',(.27,.55,.09),(*TB,.74),WOOD,TBC,.006)
for a in(-.12,.12):
    for b in(-.26,.26):box('leg',(.035,.035,.72),(TB[0]+a,TB[1]+b,.36),WOOD2,TBC,.008)
VASE=mat('vase',(.05,.09,.10),.18,coat=.6);lathe('vase',[(0,0),(.05,0),(.085,.07),(.08,.14),(.04,.2),(.045,.235),(.035,.23)],VASE,TBC,(TB[0],TB[1]+.08,.818))
rg_=np.random.default_rng(3);TWIG=mat('twig',(.05,.032,.02),.9)
for i in range(9):
    p=np.array([TB[0],TB[1]+.08,1.02]);d=np.array([rg_.normal()*.35-.15,rg_.normal()*.45,1.]);d/=np.linalg.norm(d);cu=bpy.data.curves.new('tw','CURVE');cu.dimensions='3D';cu.bevel_depth=.0035;s=cu.splines.new('POLY');s.points.add(7)
    for k in range(8):s.points[k].co=(*p,1);s.points[k].radius=1-.1*k;d=d+rg_.normal(size=3)*.22+np.array([0,0,-.05*k]);d/=np.linalg.norm(d);p=p+d*.055
    o=bpy.data.objects.new('tw',cu);TBC.objects.link(o);cu.materials.append(TWIG)
# mirror: arched frame, old glass
def arch(hw,z0,z1,n=24):
    r=hw;zc=z1-r*.62;P=[(-hw,z0),(hw,z0)];P+=[(hw*math.cos(a),zc+r*.62*math.sin(a)) for a in np.linspace(0,math.pi,n)];return P
def curve2(n,loops,m,ext,bev,c,x):
    cu=bpy.data.curves.new(n,'CURVE');cu.dimensions='2D';cu.fill_mode='BOTH';cu.extrude=ext;cu.bevel_depth=bev;cu.bevel_resolution=3
    for P in loops:
        s=cu.splines.new('POLY');s.points.add(len(P)-1);s.use_cyclic_u=True
        for i,(a,b) in enumerate(P):s.points[i].co=(a,b,0,1)
    o=bpy.data.objects.new(n,cu);c.objects.link(o);cu.materials.append(m);o.matrix_world=Matrix.Translation((x,MY,0))@Matrix(((0,0,1,0),(1,0,0,0),(0,1,0,0),(0,0,0,1)));return o
FRM=col('FRAME')
curve2('mf',[arch(MH+.10,MZ0-.12,MZ1+.12),arch(MH-.025,MZ0+.02,MZ1-.03)],GOLD,.022,.016,FRM,W-.02);curve2('mf2',[arch(MH+.02,MZ0-.03,MZ1+.03),arch(MH-.045,MZ0+.04,MZ1-.05)],WOOD,.016,.01,FRM,W-.052);curve2('mf3',[arch(MH+.118,MZ0-.135,MZ1+.135),arch(MH+.075,MZ0-.095,MZ1+.095)],GOLD,.03,.014,FRM,W-.03)
for sg in(-1,1): # carved scrolls on top and leaves down the sides
    for k in range(3):lathe('sc',[(0,.03),(.03-.006*k,.024),(.042-.008*k,0),(.03-.006*k,-.02)],GOLD,FRM,(W-.06,MY+sg*(.07+.085*k),MZ1+.15-.028*k*k),20,(0,-math.pi/2,0))
    for z in np.arange(.4,1.7,.16):o=lathe('lf',[(0,.05),(.014,.03),(.02,0),(.012,-.03),(0,-.045)],GOLD,FRM,(W-.055,MY+sg*(MH+.05),z),10,(sg*.35,0,0))
lathe('sc',[(0,.05),(.045,.035),(.06,0),(.045,-.03)],GOLD,FRM,(W-.065,MY,MZ1+.185),24,(0,-math.pi/2,0))
GL=bpy.data.materials.new('glass');GL.use_nodes=True;nt=GL.node_tree;nt.nodes.clear();out=nt.nodes.new('ShaderNodeOutputMaterial');mx1=nt.nodes.new('ShaderNodeMixShader');tr=nt.nodes.new('ShaderNodeBsdfTransparent');tr.inputs[0].default_value=(.80,.86,.84,1);df=nt.nodes.new('ShaderNodeBsdfDiffuse');df.inputs[0].default_value=(.16,.15,.13,1);tx=nt.nodes.new('ShaderNodeTexImage');tx.image=bpy.data.images.load(HERE+'tex/dust.png');tx.image.colorspace_settings.name='Non-Color';ml=nt.nodes.new('ShaderNodeMath');ml.operation='MULTIPLY';ml.inputs[1].default_value=.16
nt.links.new(tx.outputs[0],ml.inputs[0]);nt.links.new(ml.outputs[0],mx1.inputs[0]);nt.links.new(tr.outputs[0],mx1.inputs[1]);nt.links.new(df.outputs[0],mx1.inputs[2]);nt.links.new(mx1.outputs[0],out.inputs[0]);GL.surface_render_method='BLENDED'
GLASS=quad('glass',[(W-.004,MY+MH,MZ0),(W-.004,MY-MH,MZ0),(W-.004,MY-MH,MZ1),(W-.004,MY+MH,MZ1)],[(0,0),(1,0),(1,2),(0,2)],GL,FRM);GLASS.visible_shadow=False
# lamps
BULB=[];LM={}
for i,y in enumerate((-1.15,2.05,5.4)):
    lathe('cord',[(.004,0),(.004,-.34)],BLACK,SET,(0,y,HT),8);lathe('shade',[(.03,.10),(.045,.09),(.06,.06),(.17,-.03),(.175,-.035),(.165,-.03),(.05,.055)],mat('shade',(.05,.09,.07),.35,.2),SET,(0,y,HT-.42),36)
    m=mat(f'bulb{i}',(0,0,0),.3,emit=((1,.62,.28),30));lathe('bulb',[(0,-.075),(.02,-.07),(.032,-.045),(.026,-.012),(.013,.01)],m,SET,(0,y,HT-.40),16);l=bpy.data.lights.new(f'lamp{i}','POINT');l.color=(1,.70,.42);l.shadow_soft_size=.04;o=bpy.data.objects.new(f'lamp{i}',l);SET.objects.link(o);o.location=(0,y,HT-.50);LM[i]=(l,m)
MOON=bpy.data.lights.new('moon','AREA');MOON.shape='RECTANGLE';MOON.size=1.0;MOON.size_y=1.4;MOON.color=(.36,.60,1);o=bpy.data.objects.new('moon',MOON);SET.objects.link(o);o.location=(.35,Y1+1.1,2.5);o.rotation_euler=(Vector((-.1,5.6,0))-o.location).to_track_quat('-Z','Y').to_euler()
# the room behind the glass
mi=bpy.data.objects.new('mirror_world',None);SC_.collection.objects.link(mi);mi.instance_type='COLLECTION';mi.instance_collection=SET;mi.scale=(-1,1,1);mi.location=(2*W,0,0)
# fog
vm=bpy.data.materials.new('fog');vm.use_nodes=True;nt=vm.node_tree;nt.nodes.clear();out=nt.nodes.new('ShaderNodeOutputMaterial');vs=nt.nodes.new('ShaderNodeVolumeScatter');vs.inputs['Color'].default_value=(.85,.9,1,1);vs.inputs['Density'].default_value=.05;vs.inputs['Anisotropy'].default_value=.45;nt.links.new(vs.outputs[0],out.inputs['Volume']);FOG=vs
fg=box('fog',(4*W+.2,L+3,HT+.2),(W,(Y0+Y1)/2+1,HT/2),vm,CAST,0)
SC_.world=bpy.data.worlds.new('w');SC_.world.use_nodes=True;SC_.world.node_tree.nodes['Background'].inputs[0].default_value=(.02,.035,.06,1);SC_.world.node_tree.nodes['Background'].inputs[1].default_value=.35
# dust in the air
DUST=mat('mote',(0,0,0),1,emit=((.9,.85,.75),.25));rs=np.random.default_rng(8);motes=[]
for i in range(130):
    me=bpy.data.meshes.new('m');r=.0011+.0016*rs.random();me.from_pydata([(r,0,0),(-r,0,0),(0,r,0),(0,-r,0),(0,0,r),(0,0,-r)],[],[(0,2,4),(2,1,4),(1,3,4),(3,0,4),(2,0,5),(1,2,5),(3,1,5),(0,3,5)]);motes.append((obj('m',me,DUST,CAST),rs.random(3),rs.normal(size=3)))
# ---------- Toby
def tune(o):
    for s in o.material_slots:
        m=s.material
        if m.get('tuned'):continue
        m['tuned']=1;nt=m.node_tree;b=[n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'][0];nm=m.name.split('.')[0]
        def bump(sc,st,ds):
            n=nt.nodes.new('ShaderNodeTexNoise');tc=nt.nodes.new('ShaderNodeTexCoord');bp=nt.nodes.new('ShaderNodeBump');n.inputs['Scale'].default_value=sc;n.inputs['Detail'].default_value=4;bp.inputs['Strength'].default_value=st;bp.inputs['Distance'].default_value=ds;nt.links.new(tc.outputs['Generated' if 0 else 'Object'],n.inputs[0]);nt.links.new(n.outputs[0],bp.inputs['Height']);nt.links.new(bp.outputs[0],b.inputs['Normal'])
        if nm=='Fleece':b.inputs['Roughness'].default_value=.92;b.inputs['Sheen Weight'].default_value=.25;bump(170,.35,.004)
        if nm=='Skin':b.inputs['Roughness'].default_value=.5;b.inputs['Subsurface Weight'].default_value=.18;b.inputs['Subsurface Radius'].default_value=(1,.35,.2);b.inputs['Subsurface Scale'].default_value=.018;bump(420,.06,.002)
        if nm=='Hair2':b.inputs['Roughness'].default_value=.46
        if nm=='Eye2':b.inputs['Roughness'].default_value=.12;b.inputs['Coat Weight'].default_value=1;b.inputs['Coat Roughness'].default_value=.02
        if nm=='Glow':b.inputs['Emission Strength'].default_value=.55
FP=('Head','Eyes','Catchlights','Teeth','Tongue','Eyebrows')
LIDM=mat('lid',(.62,.30,.17),.55)
class Toby:
    def __init__(s,name):
        s.root=bpy.data.objects.new(name,None);CAST.objects.link(s.root);s.face={}
        for kind in('fear','grin'):
            old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=HERE+f'toby_{kind}.glb');new=[o for o in bpy.data.objects if o not in old];ar=[o for o in new if o.type=='ARMATURE'][0]
            for o in new:
                base=o.name.split('.')[0]
                if o.type!='MESH' or not any(m.type=='ARMATURE' for m in o.modifiers):
                    if o is not ar:bpy.data.objects.remove(o);continue
                elif kind=='grin' and base not in FP:bpy.data.objects.remove(o);continue
                else:tune(o)
                for c in list(o.users_collection):c.objects.unlink(o)
                CAST.objects.link(o)
                if o is not ar and base in FP:s.face.setdefault(kind,[]).append(o)
            if kind=='fear':s.arm=ar;ar.parent=s.root
            else:
                for o in s.face['grin']:
                    o.parent=s.arm
                    for m in o.modifiers:
                        if m.type=='ARMATURE':m.object=s.arm
                bpy.data.objects.remove(ar)
        s.arm.animation_data_clear();s.arm.animation_data_create()
        for t in list(s.arm.animation_data.nla_tracks):s.arm.animation_data.nla_tracks.remove(t)
        s.lids=[]
        for k in(1,-1):
            R_=.0415+.0021;nu,nv=28,26;v=[];f=[]
            for i in range(nu+1):
                a=math.radians(50+104*i/nu)
                for j in range(nv+1):b=math.radians(-86+172*j/nv);v.append((R_*math.sin(b),-R_*math.cos(b)*math.cos(a),R_*math.cos(b)*math.sin(a)))
            for i in range(nu):
                for j in range(nv):f.append((i*(nv+1)+j,i*(nv+1)+j+1,(i+1)*(nv+1)+j+1,(i+1)*(nv+1)+j))
            me=bpy.data.meshes.new('lid');me.from_pydata(v,[],f);[setattr(p,'use_smooth',True) for p in me.polygons];o=obj(name+'lid',me,LIDM,CAST);o.parent=s.arm;o.location=(.048*k,-.1055,1.4055);so=o.modifiers.new('s','SOLIDIFY');so.thickness=.0012;g=o.vertex_groups.new(name='Head');g.add(list(range(len(v))),1,'REPLACE');am=o.modifiers.new('a','ARMATURE');am.object=s.arm;s.lids.append(o)
        # torch: axis +X
        s.torch=bpy.data.objects.new(name+'torch',None);CAST.objects.link(s.torch);s.torch.parent=s.root
        t=lathe('torch',[(0,-.085),(.014,-.085),(.0155,-.08),(.0155,.05),(.017,.055),(.026,.085),(.027,.115),(.024,.115),(.018,.1)],PLASTIC,CAST,rot=(0,math.pi/2,0));t.parent=s.torch;t.visible_shadow=False;s.lens=mat(name+'lens',(0,0,0),.2,emit=((1,.93,.78),60));e=lathe('lens',[(0,.109),(.0235,.109)],s.lens,CAST,rot=(0,math.pi/2,0));e.parent=s.torch;e.visible_shadow=False
        s.spot=bpy.data.lights.new(name+'spot','SPOT');s.spot.color=(1,.93,.80);s.spot.spot_size=math.radians(38);s.spot.spot_blend=.55;s.spot.shadow_soft_size=.02;o=bpy.data.objects.new(name+'spot',s.spot);CAST.objects.link(o);o.parent=s.torch;o.location=(.135,0,0);o.rotation_euler=(0,-math.pi/2,0)
        s.rb={b.name:np.array(b.matrix_local.to_3x3()) for b in s.arm.data.bones}
        for pb in s.arm.pose.bones:pb.rotation_mode='QUATERNION'
        s.prev={}
    def place(s,f,x,y,yaw,mirror=False):
        a=math.radians(yaw);r=s.root;r.scale=(-1,1,1) if mirror else(1,1,1);r.location=(2*W-x if mirror else x,y,0);r.rotation_euler=(0,0,-a if mirror else a);r.keyframe_insert('location',frame=f);r.keyframe_insert('rotation_euler',frame=f)
    def pose(s,f,P,lid=0,aim=None,yaw=0,xy=(0,0)):
        """aim: a point in the hallway for the torch, for a Toby at xy turned by yaw"""
        if aim is not None:
            a=math.radians(yaw);Rz=np.array([[math.cos(a),-math.sin(a),0],[math.sin(a),math.cos(a),0],[0,0,1]]);off=H[IX['RightHand']]*0+(A([-1,1,1])*hp([1.12,.0,.62])-H[IX['RightHand']]);hpz=P.pos('RightHand')
            d=C.T@(Rz.T@(np.array(aim)-np.array([*xy,0])))-hpz;d=nrm(d);Wl=P.world('RightLowerArm');t=Wl@np.array([0,0,1.]);ax=np.cross(t,d);sn_=np.linalg.norm(ax);an=math.atan2(sn_,t@d);P.D['RightHand']=Wl.T@(R(ax,an) if sn_>1e-5 else np.eye(3))@Wl
            P.fingers('Right',[62,64,66,68],thumb=34);p=P.pos('RightHand')+P.world('RightHand')@off;q=C@d;z=np.array([0,0,1.]);yv=nrm(np.cross(z,q));M=Matrix(np.stack([q,yv,np.cross(q,yv)],1).tolist()).to_4x4();M.translation=(C@p).tolist();s.torch.matrix_local=M;s.torch.rotation_mode='QUATERNION';s.torch.keyframe_insert('location',frame=f);s.torch.keyframe_insert('rotation_quaternion',frame=f)
        for k,rb in s.rb.items():
            if k not in P.D or k=='Root':continue
            D=C@P.D[k]@C.T;q=Matrix((rb.T@D@rb).tolist()).to_quaternion()
            if k in s.prev and q.dot(s.prev[k])<0:q.negate()
            s.prev[k]=q;pb=s.arm.pose.bones[k];pb.rotation_quaternion=q;pb.keyframe_insert('rotation_quaternion',frame=f)
        pb=s.arm.pose.bones['Hips'];pb.location=(s.rb['Hips'].T@(C@P.hip)).tolist();pb.keyframe_insert('location',frame=f)
        for o in s.lids:o.rotation_euler=(math.radians(lid),0,0);o.keyframe_insert('rotation_euler',frame=f)
    def show(s,f,kind,on=True):
        for k,os in s.face.items():
            for o in os:o.hide_render=not(on and k==kind);o.keyframe_insert('hide_render',frame=f)
    def hide(s):
        def h(o):
            o.hide_render=True
            for c in o.children:h(c)
        h(s.root)
        for o in CAST.objects:
            if any(m.type=='ARMATURE' and m.object is s.arm for m in o.modifiers):o.hide_render=True
    def torch_off(s,all=True):
        s.spot.energy=0
        if all:
            for o in s.torch.children:o.hide_render=True
