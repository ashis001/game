# Jambavan, stage 1: the bear body from the kit, then his cloth, belt, beads, crown and staff as light parts
import sys,json,subprocess,os;from parts import *;import bear,bmesh
from mathutils import Vector
W=sys.argv[sys.argv.index('--')+1];clean();HERE=os.path.dirname(os.path.abspath(__file__))
FUR=dict(base='#4a2f1d',dark='#22130b',tip='#8d6846',muzzle='#c9c0b0',chest='#8f8375',crescent='#efe4c8',brow='#d8d1c4',beard='#cfc7b9',limb='#2c1a10')
AGE=dict(age=1,grizzle=.3,iris='#a8641c',open=.86,brow=.062,browN=11,beard=.24,beardN=70)
# ---- the clothes, sculpted in the bear's own size (2.00 m)
OUT=W+'/clothes';os.makedirs(OUT,exist_ok=True);json.dump(dict(fur=FUR,face=AGE,shag=1.1,seed=77),open(OUT+'/opts.json','w'))
subprocess.run([bear.NODE,HERE+'/model.mjs',OUT,OUT+'/opts.json'],check=True);X=json.load(open(OUT+'/light.json'));LO=X['LO']
def light(n):
    d=LO[n];o=mesh('L_'+n,np.array(d['p']).reshape(-1,3),[tuple(q) for q in np.array(d['f']).reshape(-1,4)]);b=bmesh.new();b.from_mesh(o.data);bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-5);bmesh.ops.dissolve_degenerate(b,edges=b.edges,dist=1e-6);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free();return o
def outward(o,c=lambda p:np.array([0,-.01,0])): # an open cloth: its front looks away from the body
    s=sum(f.area*f.normal.dot(Vector((np.array(f.center)-c(f.center))*[1,1,0])) for f in o.data.polygons)
    if s<0:o.data.flip_normals()
    return o
L={n:light(n) for n in LO};[outward(L[n]) for n in('Skirt','Pleats')]
# the shawl goes over the shoulder: its front looks away from the middle of the chest
q=L['Shawl'];s=sum(f.area*f.normal.dot(f.center-Vector((.12,0,min(1.35,f.center.z)))) for f in q.data.polygons)
if s<0:q.data.flip_normals()
# ---- what the clothes hide
sh=L['Shawl'];b=bmesh.new();b.from_mesh(sh.data);edge=np.array([v.co for v in b.verts if v.is_boundary]);b.free();ts=tree(sh);AC=np.array(X['arm']);AX=np.array(X['armAx']);KC=np.array(X['crown']);KZ=np.array(X['crownAx'])
def skip(p):
    x,y,z=p.T;a=np.arctan2(y+.01,x);w=.905+.040*np.sin(a);hid=(np.abs(x)<.42)&(z>.545)&(z<w+.012)&~((np.abs(x)>.36)&(z>.80))
    for i in np.nonzero((x>.02)&(x<.40)&(z>.9)&~((y>.24)&(z<1.42)))[0]:
        h=ts.find_nearest(Vector(p[i]))
        if h[3]<.075 and np.linalg.norm(edge-np.array(h[0]),axis=1).min()>.026:hid[i]=True
    q=p*[1,1,1];q[:,0]=np.abs(q[:,0]);d=q-AC;t=d@AX;hid|=(np.abs(t)<.026)&(np.linalg.norm(d-t[:,None]*AX,axis=1)<.16)
    d=p-KC;t=d@KZ;hid|=(t>-.030)&(np.linalg.norm(d-t[:,None]*KZ,axis=1)<.128);return hid
B=bear.bear(W,2.15,fur=FUR,face=AGE,shag=1.1,skip=skip)
H=load_sculpt(OUT)
for n,o in H.items(): # every piece must be right side out, or it bakes black
    b=bmesh.new();b.from_mesh(o.data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free()
def few(n,count,keep=0,new=None):o=fewer(fewer(dup(H[n],'L_'+(new or n),keep),count*5),count);L[new or n]=o;return o

def flower(c,A,rings,n,back=.004): # a flat jewel: rings of (height, radius at a tip, radius between two tips), n points round
    c,A=np.array(c),np.array(A);P=lambda a,r,z:c+A[0]*np.sin(a)*r+A[1]*np.cos(a)*r+A[2]*z;v=[P(0,0,rings[0][0])];f=[]
    for z,r1,r2 in rings[1:]+[(-back,rings[-1][1]*.98,rings[-1][2]*.98)]:
        b=len(v);v+=[P(2*np.pi*i/n,r2 if i%2 else r1,z) for i in range(n)]
        f+=[(0,b+(i+1)%n,b+i) if b==1 else (b-n+i,b-n+(i+1)%n,b+(i+1)%n,b+i) for i in range(n)]
    o=mesh('fl',v,f);b=bmesh.new();b.from_mesh(o.data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free()
    if sum(f.area*f.normal.dot(Vector(A[2])) for f in o.data.polygons)<0:o.data.flip_normals()
    return o
L['BeltGold']=join([flower(X['buckle']['c'],X['buckle']['A'],[(.021,0,0),(.017,.040,.040),(.012,.060,.060),(.011,.0860,.0700)],24)]+[flower(d['c'],d['A'],[(.006,0,0),(.0045,.022,.022),(.003,.034,.034)],12) for d in X['discs']],'L_BeltGold')
L['Pendant']=flower(X['pend']['c'],X['pend']['A'],[(.0095,0,0),(.0085,.030,.030),(.0045,.0585,.041)],18);L['Pendant'].name='L_Pendant'
q=dup(H['Crown'],'L_Crown',300);lab,cnt=pieces(q);cut(q,cnt[lab]>20000);fewer(fewer(q,9000),1750);L['Crown']=join([q,L.pop('CrownBand')],'L_Crown');few('ArmGold',1500,250);few('WristBeads',900);few('Pouch',420,60);few('Herbs',240);few('StaffGold',260);few('Gems',440)
L['Fringe']=locks(H['Fringe'],'L_Fringe',lambda k,root,u:(1.25,(0,.5),'fringe'))
T=lambda n,src,ray,uv=1.0,**k:tag(L[n],['H_'+s for s in src.split()],ray,uv,**k)
T('Skirt','Skirt',(.022,.050),1.15);T('Pleats','Pleats',(.014,.032),1.2);T('Shawl','Shawl',(.014,.032),1.25);T('Belt','Belt BeltGold',(.010,.028),1.3);T('BeltGold','BeltGold Belt',(.010,.034),1.2);T('Pouch','Pouch',(.005,.014),1.0);T('Herbs','Herbs',(.004,.010),.8)
T('BeadsWood','BeadsWood',(.004,.010),1.1);T('BeadsGold','BeadsGold',(.004,.010),.9);T('FineString','BeadsGold',(.004,.010),.8);T('Pendant','BeadsGold',(.007,.016),1.4);T('Crown','Crown',(.005,.012),1.7,gain=1.6);T('ArmGold','ArmGold',(.004,.010),1.1);T('WristBeads','WristBeads',(.004,.010),.8)
T('Staff','Staff StaffTrim StaffGold',(.007,.018),1.1);T('StaffGold','StaffGold',(.004,.010),.8);T('StaffTie','StaffTie',(.008,.020),.9);T('Gems','Gems',(.003,.008),1.0)
B.scale(list(H.values())+list(L.values()));json.dump(dict(k=B.k,grip=X['grip'],pendant=X['pendant'],gemTop=X['gemTop'],pouch=X['pouch']),open(W+'/clothes.json','w'));save(W+'/1_parts.blend')
