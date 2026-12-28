# blender -b -P tools/make_bows.py : the four bows and the arrow (our own work). The string is drawn by the game. Up is +Z, the arrow flies to -Y (in Godot: up +Y, ahead +Z); the grip is at the origin
import bpy,math,os
from mathutils import Vector,Matrix
from math import sin,cos,pi
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','loot')
def mat(n,c,m=0.,r=.6,e=0.):
    x=bpy.data.materials.new(n);x.use_nodes=True;b=x.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(*c,1);b.inputs['Metallic'].default_value=m;b.inputs['Roughness'].default_value=r
    if e:b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=e
    return x
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True);global M,OB;OB=[]
    M=dict(wood=mat('wood',(.36,.17,.06)),pale=mat('pale',(.62,.40,.17)),dark=mat('dark',(.13,.055,.025)),wrap=mat('wrap',(.55,.16,.035),0,.85),gold=mat('gold',(.78,.48,.12),.7,.32),iron=mat('iron',(.30,.32,.36),.85,.38),leafw=mat('leafw',(.23,.27,.08)),leaf=mat('leaf',(.20,.42,.08)),glow=mat('glow',(.55,1.,.45),0,.4,2.),blue=mat('blue',(.10,.14,.30),.4,.35),spark=mat('spark',(.45,.80,1.),0,.3,4.),white=mat('white',(.85,.80,.68),0,.8),red=mat('red',(.72,.20,.05),0,.8),steel=mat('steel',(.70,.74,.80),.9,.22))
def mesh(v,f,m,smooth=True):
    d=bpy.data.meshes.new('m');d.from_pydata(v,[],f);d.update();o=bpy.data.objects.new('m',d);bpy.context.collection.objects.link(o);d.materials.append(M[m])
    for p in d.polygons:p.use_smooth=smooth
    OB.append(o);return o
def tube(pts,rad,m,seg=12,flat=1.):
    n=len(pts);v=[];pts=[Vector(p) for p in pts];up=Vector((1,0,0))
    for i,p in enumerate(pts):
        t=(pts[min(i+1,n-1)]-pts[max(i-1,0)]).normalized();b=(up-t*up.dot(t)).normalized();c=t.cross(b);r=rad(i/(n-1)) if callable(rad) else rad
        v+=[p+(b*cos(a*2*pi/seg)+c*sin(a*2*pi/seg)*flat)*r for a in range(seg)]
    f=[(i*seg+a,i*seg+(a+1)%seg,(i+1)*seg+(a+1)%seg,(i+1)*seg+a) for i in range(n-1) for a in range(seg)]+[tuple(range(seg))[::-1],tuple(range((n-1)*seg,n*seg))];return mesh(v,f,m)
def limb(t,H=.62,deep=.24,curl=.075): # t -1..1 along the bow; the belly bows to the front, the tips curl forward again
    a=abs(t);return Vector((0,-.012+deep*(a**1.9)-curl*max(0,(a-.72)/.28)**1.7,H*t*(1-.04*a)))
def part(a,b,r,m,n=14,**k):return tube([limb(a+(b-a)*i/n,**k) for i in range(n+1)],r,m)
def leaf(p,d,s,m):
    d=Vector(d).normalized();x=d.cross(Vector((1,0,.2))).normalized();n=x.cross(d);v=[];f=[]
    for i in range(7):
        t=i/6;w=s*.30*sin(pi*t**.8);c=Vector(p)+d*s*t+n*s*.18*sin(pi*t);v+=[c-x*w+n*w*.4,c,c+x*w+n*w*.4]
        if i:f+=[(3*i-3,3*i-2,3*i+1,3*i),(3*i-2,3*i-1,3*i+2,3*i+1)]
    mesh(v,f+[q[::-1] for q in f],m)
def out(n):
    for o in OB:o.select_set(True)
    bpy.context.view_layer.objects.active=OB[0];bpy.ops.object.join();o=bpy.context.object;o.name=n;print('MADE',n,len(o.data.polygons),[round(x,3) for x in limb(1)]);bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,n+'.glb'),export_format='GLB',export_yup=True)
def bow(name,w,fat=1.,bands='wrap',extra=None):
    reset();r=lambda t:(.0165-.0085*abs(2*t-1)**1.3)*fat
    part(-1,1,r,w,44)
    part(-.13,.13,.0205*fat,'dark' if bands!='wrap' else 'wrap',8)
    for s in(1,-1):
        for t in(.15,.17):part(s*t,s*(t+.014),.0215*fat,'gold' if bands!='wrap' else 'dark',2)
        part(s*.955,s*1.0,.0115*fat,'dark' if bands=='wrap' else 'gold',3)
        if bands=='wrap':
            for t in(.42,.44,.70,.72):part(s*t,s*(t+.011),.0165*fat,'wrap',2)
    if extra:extra()
    out(name)
def iron():
    for s in(1,-1):
        for t in(.30,.52,.74):part(s*t,s*(t+.07),.0185,'iron',4);part(s*(t+.028),s*(t+.042),.0200,'gold',2)
        for i in range(3):p=limb(s*(.36+.2*i));mesh([p+Vector((x,-.030+y,z)) for x,y,z in((-.006,.02,-.03),(.006,.02,-.03),(0,-.018,0),(-.006,.02,.03),(.006,.02,.03))],[(0,1,2),(3,2,4),(0,2,3),(1,4,2)],'steel',False)
def vine():
    for s in(1,-1):
        P=[]
        for i in range(40):t=.16+.80*i/39;a=t*30;P.append(limb(s*t)+Vector((cos(a),sin(a),0))*.019)
        tube(P,.0045,'leaf',6)
        for i in range(9):t=.22+.085*i;a=i*2.4;leaf(limb(s*t)+Vector((cos(a),sin(a),0))*.017,(cos(a),sin(a)-.4,s*1.1),.075,'leaf' if i%3 else 'glow')
def storm():
    for s in(1,-1):
        P=[]
        for i in range(15):t=.18+.78*i/14;P.append(limb(s*t)+Vector((.014*(1 if i%2 else -1),-.015,0)))
        tube(P,.0042,'spark',5)
        for t in(.30,.62):part(s*t,s*(t+.03),.0225,'gold',3)
        for k in(-1,1):p=limb(s*.90);tube([p,p+Vector((.03*k,-.05,s*.03)),p+Vector((.02*k,-.085,s*.085))],lambda t:.008*(1-t)+.001,'gold',6)
bow('bow_forest','wood');bow('bow_iron','dark',1.12,'gold',iron);bow('bow_leaf','leafw',1.08,'gold',vine);bow('bow_storm','blue',1.15,'gold',storm)
# the arrow: tip ahead (-Y), the nock at the origin, 0.72 long
reset();tube([(0,-.72*i/6,0) for i in range(7)],.0062,'pale',8)
tube([(0,-.68,0),(0,-.71,0)],.0085,'dark',8);v=[(0,-.80,0)]+[(x,-.71,z) for x,z in((.020,0),(0,.006),(-.020,0),(0,-.006))]+[(0,-.690,0)];mesh(v,[(0,1,2),(0,2,3),(0,3,4),(0,4,1),(5,2,1),(5,3,2),(5,4,3),(5,1,4)],'steel',False)
for k in range(3):
    a=k*2*pi/3+pi/2;d=Vector((cos(a),0,sin(a)));q=[Vector((0,-.03,0))+d*.006,Vector((0,-.03,0))+d*.030,Vector((0,-.045,0))+d*.036,Vector((0,-.15,0))+d*.026,Vector((0,-.18,0))+d*.006];mesh(q,[(0,1,2,3,4),(4,3,2,1,0)],['red','white','white'][k],False)
tube([(0,-.185,0),(0,-.20,0)],.0075,'red',8);tube([(0,.004,0),(0,-.02,0)],.0078,'dark',8);out('arrow')
