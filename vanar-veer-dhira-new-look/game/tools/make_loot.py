# blender -b -P tools/make_loot.py : coin, chest, clay pot, mango and three weapons, all modelled here (our own work)
import bpy, math, os
from mathutils import Vector
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','loot')
def mat(n,c,m=0.,r=.6,e=0.):
    x=bpy.data.materials.new(n);x.use_nodes=True;b=x.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(*c,1);b.inputs['Metallic'].default_value=m;b.inputs['Roughness'].default_value=r
    if e: b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=e
    return x
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True);global M;M=dict(gold=mat('gold',(.86,.36,.035),.55,.30),brass=mat('brass',(.80,.50,.16),.8,.35),iron=mat('iron',(.30,.32,.36),.85,.38),steel=mat('steel',(.72,.76,.82),.9,.22),w1=mat('wood1',(.27,.13,.055)),w2=mat('wood2',(.34,.17,.07)),w3=mat('wood3',(.21,.10,.045)),dark=mat('dark',(.05,.03,.02)),red=mat('red',(.62,.06,.04),0,.8),clay=mat('clay',(.62,.27,.13),0,.8),cream=mat('cream',(.90,.78,.55),0,.8),blue=mat('storm',(.02,.20,.85),0,.15,.55),teal=mat('teal',(.05,.42,.42),.2,.4),leaf=mat('leaf',(.12,.42,.08)),mango=mat('mango',(1,.50,.06),0,.45),blush=mat('blush',(.92,.22,.06),0,.45))
def fin(o,m,bev=0,par=None,smooth=True):
    o.data.materials.append(M[m])
    if bev: b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=2;b.limit_method='ANGLE'
    if smooth:
        for p in o.data.polygons:p.use_smooth=True
        o.modifiers.new('n','WEIGHTED_NORMAL')
    if par:o.parent=par
    return o
def box(p,s,m,bev=.01,rot=(0,0,0),par=None):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p,rotation=rot);o=bpy.context.object;o.scale=s;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);return fin(o,m,bev,par)
def cyl(p,r,h,m,seg=20,rot=(0,0,0),r2=None,bev=0,par=None):
    bpy.ops.mesh.primitive_cone_add(vertices=seg,radius1=r,radius2=r if r2 is None else r2,depth=h,location=p,rotation=rot);return fin(bpy.context.object,m,bev,par)
def ball(p,s,m,seg=16,par=None,rot=(0,0,0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg,ring_count=seg//2+1,location=p,rotation=rot);o=bpy.context.object;o.scale=s;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);return fin(o,m,0,par)
def ring(p,R,r,m,rot=(0,0,0),par=None,seg=24):
    bpy.ops.mesh.primitive_torus_add(major_radius=R,minor_radius=r,major_segments=seg,minor_segments=8,location=p,rotation=rot);return fin(bpy.context.object,m,0,par)
def lathe(prof,m,seg=24):
    v=[(r*math.cos(a*math.tau/seg),r*math.sin(a*math.tau/seg),z) for r,z in prof for a in range(seg)];f=[(i*seg+a,i*seg+(a+1)%seg,(i+1)*seg+(a+1)%seg,(i+1)*seg+a) for i in range(len(prof)-1) for a in range(seg)]
    d=bpy.data.meshes.new('l');d.from_pydata(v,[],f);d.update();o=bpy.data.objects.new('l',d);bpy.context.collection.objects.link(o);return fin(o,m)
def blade(pts,th,m):  # flat outline with a raised middle ridge, both sides
    n=len(pts);v=[(x,0,z) for x,z in pts];c=[(x*.12,s*th,z) for s in(1,-1) for x,z in pts];v+=c;f=[]
    for i in range(n):
        j=(i+1)%n;f+=[(i,j,n+j,n+i),(j,i,2*n+i,2*n+j)]
    f+=[tuple(range(n,2*n)),tuple(range(3*n-1,2*n-1,-1))];d=bpy.data.meshes.new('b');d.from_pydata(v,[],f);d.update();o=bpy.data.objects.new('b',d);bpy.context.collection.objects.link(o);return fin(o,m,smooth=False)
def join(name,obs,origin=None):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs:
        o.select_set(True);bpy.context.view_layer.objects.active=o
        for m in list(o.modifiers):bpy.ops.object.modifier_apply(modifier=m.name)
    bpy.context.view_layer.objects.active=obs[0]
    if len(obs)>1:bpy.ops.object.join()
    o=bpy.context.object;o.name=name;bpy.context.scene.cursor.location=origin or (0,0,0);bpy.ops.object.origin_set(type='ORIGIN_CURSOR');return o
def out(n):
    print('MADE',n,sum(len(o.data.polygons) for o in bpy.data.objects if o.type=='MESH'));bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,n+'.glb'),export_format='GLB',export_apply=True,export_yup=True)
def allm():return [o for o in bpy.data.objects if o.type=='MESH']
# coin: standing disc with a raised rim and an eight-petal lotus on both faces
reset();R=(math.pi/2,0,0);cyl((0,0,0),.15,.03,'gold',28,R,bev=.004);ring((0,0,0),.145,.018,'gold',R,seg=28)
for s in(1,-1):
    ball((0,s*.016,0),(.03,.012,.03),'gold',12)
    for k in range(8):
        a=k*math.tau/8;ball((math.cos(a)*.072,s*.015,math.sin(a)*.072),(.040,.010,.018),'brass',10,rot=(0,-a,0))
join('Coin',allm());out('coin')
# chest
reset();B=[]
for i in range(4):
    z=.07+i*.105;w=['w1','w2','w3','w2'][i]
    B+=[box((0,-.27,z),(.94,.05,.10),w),box((0,.27,z),(.94,.05,.10),['w2','w3','w1','w3'][i]),box((-.46,0,z),(.05,.52,.10),['w3','w1','w2','w1'][i]),box((.46,0,z),(.05,.52,.10),w)]
B+=[box((0,0,.03),(.9,.5,.04),'w3')]
for x in(-.30,.30):B+=[box((x,-.302,.235),(.075,.02,.45),'brass',.006),box((x,.302,.235),(.075,.02,.45),'brass',.006)]+[ball((x,-.314,z),(.016,.012,.016),'gold',8) for z in(.06,.17,.29,.40)]
for x in(-.47,.47):
    for y in(-.285,.285):B+=[box((x,y,.225),(.07,.07,.46),'brass',.01)]
    B+=[ring((x*1.06,0,.26),.075,.013,'iron',(0,math.pi/2,0)),box((x*1.05,0,.34),(.02,.09,.05),'iron',.005)]
B+=[box((0,-.30,.44),(.98,.03,.035),'brass',.006),box((0,.30,.44),(.98,.03,.035),'brass',.006)]
for x in(-.42,.42):
    for y in(-.24,.24):B+=[ball((x,y,-.005),(.06,.06,.045),'brass',12)]
import random;random.seed(4);B+=[ball((0,0,.33),(.40,.21,.13),'gold',20)]
for i in range(46):
    x,y=random.uniform(-.36,.36),random.uniform(-.18,.18);z=.33+.13*math.sqrt(max(0,1-(x/.40)**2-(y/.21)**2));B+=[cyl((x,y,z),.045,.012,'gold',12,(random.uniform(-.7,.7),random.uniform(-.7,.7),0))]
join('ChestBase',B);L=[]
N=9
for i in range(N):
    a=math.pi*(i+.5)/N;L+=[box((0,-math.cos(a)*.275,.46+math.sin(a)*.235),(.94,.105,.045),['w1','w2','w3'][i%3],.008,(a-math.pi/2,0,0))]
for x in(-.465,.465):
    L+=[cyl((x,0,.46),.285,.035,'w3',28,(0,math.pi/2,0))]
def arch(x,w,r,m):
    k=[]
    for i in range(14):a=math.pi*(i+.5)/14;k+=[box((x,-math.cos(a)*(r+.02),.46+math.sin(a)*r*.86),(w,.076,.02),m,.004,(a-math.pi/2,0,0))]
    return k
for x in(-.30,.30,-.475,.475):L+=arch(x,.075,.295,'brass')
for x in(-.30,.30):
    for i in range(5):a=math.pi*(i+.5)/5;L+=[ball((x,-math.cos(a)*.328,.46+math.sin(a)*.268),(.016,.016,.016),'gold',8)]
L+=[cyl((0,-.325,.43),.085,.03,'gold',24,(math.pi/2,0,0),bev=.006),cyl((0,-.345,.43),.03,.02,'dark',12,(math.pi/2,0,0))]
for k in range(12):a=k*math.tau/12;L+=[box((math.cos(a)*.10,-.325,.43+math.sin(a)*.10),(.05,.018,.018),'gold',.003,(0,-a,0))]
# cut away the half discs below the hinge line
for o in L[N:N+2]:
    for v in o.data.vertices:
        w=o.matrix_world@v.co
        if w.z<.46:w.z=.46;v.co=o.matrix_world.inverted()@w
join('ChestLid',L,(0,.29,.45));out('chest')
# clay pot with painted bands
reset();lathe([(0,0),(.13,0),(.20,.08),(.235,.19),(.21,.30),(.13,.37),(.115,.41),(.155,.445),(.15,.46),(.10,.43),(.09,.38)],'clay',28)
for z,r in((.24,.236),(.14,.222)):ring((0,0,z),r-.004,.011,'cream')
for k in range(14):a=k*math.tau/14;ball((math.cos(a)*.230,math.sin(a)*.230,.19),(.013,.013,.022),'cream',8)
join('Pot',allm());out('pot')
# mango: health
reset();ball((0,0,.12),(.095,.085,.125),'mango',20);ball((.025,-.015,.135),(.080,.076,.105),'blush',20);cyl((0,0,.255),.008,.04,'w1',8);ball((.06,0,.27),(.065,.028,.008),'leaf',12,rot=(0,-.3,0));join('Mango',allm());out('mango')
# weapons: the pole lies on the up axis, the hand holds it at 0
def pole(m,r=.019,a=-.80,b=.80):cyl((0,0,(a+b)/2),r,b-a,m,16)
def wrap(z0,z1,m,r):
    n=int((z1-z0)/.016)
    for i in range(n):ring((0,0,z0+i*.016),r,.009,m,seg=14)
reset();pole('w3',.021);wrap(-.11,.11,'red',.019)
for s in(1,-1):
    cyl((0,0,s*.70),.034,.26,'iron',12,bev=.004);ball((0,0,s*.85),(.043,.043,.043),'iron',14)
    for z in(.58,.66,.74,.82):ring((0,0,s*z),.034,.009,'brass',seg=18)
    for k in range(6):
        a=k*math.tau/6
        for z in(.62,.70,.78):ball((math.cos(a)*.036,math.sin(a)*.036,s*z),(.010,.010,.010),'steel',8)
join('Weapon',allm());out('iron_staff')
reset();pole('w2',.019,-.90,.80);wrap(-.11,.11,'teal',.018);P=[(0,1.30),(.045,1.16),(.068,1.03),(.055,.93),(.022,.86),(-.022,.86),(-.055,.93),(-.068,1.03),(-.045,1.16)];blade(P,.017,'steel');cyl((0,0,.82),.030,.10,'brass',16,r2=.022,bev=.003);ring((0,0,.77),.030,.010,'gold');ring((0,0,.865),.024,.008,'gold')
for k in range(9):a=k*math.tau/9;cyl((math.cos(a)*.036,math.sin(a)*.036,.70),.007,.13,'red',6,(math.sin(a)*.14,-math.cos(a)*.14,0),r2=.013)
cyl((0,0,-.93),.026,.10,'brass',12,r2=.004,rot=(math.pi,0,0));join('Weapon',allm());out('leaf_spear')
reset();pole('dark',.020);wrap(-.11,.11,'gold',.019)
for s in(1,-1):
    ball((0,0,s*.80),(.052,.052,.070),'blue',18);ring((0,0,s*.725),.030,.011,'gold');ring((0,0,s*.60),.026,.009,'gold')
    for k in range(4):
        a=k*math.tau/4+.4;pts=[(math.cos(a)*r,math.sin(a)*r,s*z) for r,z in((.025,.72),(.062,.76),(.072,.82),(.050,.89),(.015,.93))]
        for q,w in zip(pts,pts[1:]):q,w=Vector(q),Vector(w);d=w-q;cyl(tuple((q+w)/2),.009,d.length*1.15,'gold',8,d.to_track_quat('Z','Y').to_euler())
    for i in range(12):a=i*.9;ball((math.cos(a)*.022,math.sin(a)*.022,s*(.20+i*.032)),(.007,.007,.013),'blue',8)
join('Weapon',allm());out('storm_staff')
