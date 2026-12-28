# Jambavan, stage 3: skeleton, weights, face shapes, hanging cloth, staff in the right hand
import sys,json,bear;from skeleton import *;from parts import *
W=sys.argv[sys.argv.index('--')+1];J=bear.joints(W);J.pop('tail',None);C_=json.load(open(W+'/clothes.json'));k=C_['k'];ob=lambda n:D.objects['L_'+n]
r=Rig('Jambavan',J,hold='cane',**bear.INFO(W));r.info['tempo']=1.18;r.info['smile']=.34
bear.chain_beard(r,W);K=lambda *p:tuple(v*k for v in p)
for n,x in(('ShawlA',.135),('ShawlB',.255)):r.chain(n,'Chest',[K(x,.315,1.32),K(x+.004,.335,1.08),K(x+.008,.350,.82),K(x+.012,.362,.50)],(0,1,0),stiff=34,grav=8,drag=5,wind=.7,rad=.02,box=dict(bone='Hips',y=[.20*k,.02,9,0]))
r.create();bear.weights(r,W);body=ob('Body');TOP=['Chest','UpperChest','Neck','Spine']
def each(o,bones,pts=None): # every loose piece moves in one piece
    lab,cnt=pieces(o);p=co(o);c=np.array([p[lab==i].mean(0) for i in range(len(cnt))]);w=r.near(o,body,bones,apply=False,pts=c);setw(o,{b:v[lab] for b,v in w.items()})
CLOTH=dict(cloth=.55,mid=.10*k) # cloth, pleats and the front end of the shawl move alike, so they never cut through each other
for n in('Skirt','Pleats'):r.legs(ob(n),**CLOTH)
for n in('Belt','BeltGold','Pouch','Herbs'):r.rigid(ob(n),'Hips')
def shawl(p):
    up=r.near(None,body,TOP+['LeftShoulder','LeftUpperArm','Hips'],k=22,apply=False,pts=p);lo=r.legrule(p,**CLOTH);t=ss(.90*k,1.02*k,p[:,2]);w={b:up.get(b,0)*t+lo.get(b,0)*(1-t)*1. for b in set(up)|set(lo)}
    if 'LeftUpperArm' in w:w['LeftShoulder']=w.get('LeftShoulder',0)+w['LeftUpperArm']*.55;w['LeftUpperArm']=w['LeftUpperArm']*.45
    return w
for n in('Shawl','Fringe'):
    o=ob(n);p=co(o);q=p.copy()
    if n=='Fringe': # a thread follows the place where it is sewn on
        for a,m,t in json.loads(o['locks'])['kind']:q[a:a+m*3+1]=p[a:a+3].mean(0)
    base=shawl(q);r.cape(o,['ShawlA','ShawlB'],base=lambda _:base);N,M=getw(o);back=ss(.10*k,.20*k,p[:,1])*ss(1.40*k,1.26*k,p[:,2]);w={b:M[:,i]*back for i,b in enumerate(N)}
    for b,v in base.items():w[b]=w.get(b,0)+v*(1-back)
    setw(o,w)
for n in('BeadsWood','BeadsGold','Pendant'):each(ob(n),TOP)
q=np.array(C_['pendant'])*k;w=r.near(None,body,TOP,apply=False,pts=q[None]);setw(ob('Pendant'),{b:np.full(len(co(ob('Pendant'))),v[0]) for b,v in w.items()})
r.near(ob('FineString'),body,TOP,k=12);r.rigid(ob('Crown'),'Head');r.rigid(ob('WristBeads'),'*LowerArm')
o=ob('ArmGold');lab,cnt=pieces(o);p=co(o);c=np.array([p[lab==i].mean(0) for i in range(len(cnt))])[lab]/k;w={}
for b,on in(('Ear',c[:,2]>1.7),('UpperArm',(c[:,2]<=1.7)&(c[:,2]>1.12)),('LowerArm',(c[:,2]<=1.12)&(c[:,2]>.5)),('LowerLeg',c[:,2]<=.5)):w['Left'+b]=on&(c[:,0]>0);w['Right'+b]=on&(c[:,0]<=0)
setw(o,w)
# stones: crown, buckle, pendant, and the one in the lotus of the staff
o=ob('Gems');lab,cnt=pieces(o);p=co(o);c=np.array([p[lab==i].mean(0) for i in range(len(cnt))])[lab]/k;st=c[:,0]<-.6;s2=o.copy();s2.data=o.data.copy();s2.name='L_StaffGem';C.scene.collection.objects.link(s2);cut(o,st);cut(s2,~st);c=c[~st];pw=r.near(None,body,TOP,apply=False,pts=q[None]);w={'Head':(c[:,2]>1.8)*1.,'Hips':(c[:,2]<1.02)*1.};mid=(c[:,2]>=1.02)&(c[:,2]<=1.8)
for b,v in pw.items():w[b]=w.get(b,0)+mid*v[0]
setw(o,w)
r.merge(bear.face_parts(),'Face');r.merge(bear.body_parts()+['L_'+n for n in('Skirt','Pleats','Shawl','Fringe','Belt','BeltGold','Pouch','Herbs','BeadsWood','BeadsGold','FineString','Pendant','Crown','ArmGold','WristBeads','Gems')],'Body')
staff=join([ob(n) for n in('Staff','StaffGold','StaffTie','StaffGem')],'L_StaffAll');r.prop(staff,'Staff','RightHandProp',np.array(C_['grip'])*k,(0,0,1));r.finish(W+'/3_rigged.blend')
