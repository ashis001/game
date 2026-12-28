# rig.py: demon foot soldier, stage 3
import sys;from skeleton import *;import adopt
W=sys.argv[sys.argv.index('--')+1];J=json.loads(D.objects['L_Body']['J']);del D.objects['L_Body']['J'];O=lambda n:D.objects['L_'+n]
if 'J' in O('Own'):del O('Own')['J']
r=Rig('FootSoldier',J,hold='onehand',angry=.12,smile=.25,stance=1.12,arm_out=.03,tempo=1.06)
r.chain('FrontCloth','Hips',[(0,-.150,.90),(0,-.150,.74),(0,-.138,.58),(0,-.134,.43)],FWD,stiff=48,grav=9,drag=4,wind=.6,rad=.016,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[None,0,-.145,-.012]))
r.chain('BackCloth','Hips',[(0,.140,.88),(0,.142,.70),(0,.137,.48)],BACK,stiff=42,grav=9,drag=4,wind=.6,rad=.014,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[.135,.01,None,0]))
r.create()
o=O('Own');p=co(o);n,M=getw(o);w={b:M[:,i] for i,b in enumerate(n)}
leg=r.legrule(p);k=ss(.80,.68,p[:,2]) # trousers bend with the knee
for b in list(w):w[b]=w[b]*(1-k)
for b,v in leg.items():w[b]=w.get(b,0*k)+v*k
hip=ss(.150,.185,np.abs(p[:,0]))*ss(.60,.70,p[:,2])*(p[:,2]<.98) # hip plates follow the hips and half of the thigh
for b in list(w):w[b]=w[b]*(1-hip*.7)
w['Hips']=w.get('Hips',0*hip)+hip*.7
for c,on in(('FrontCloth',(p[:,1]<-.100)),('BackCloth',(p[:,1]>.085))):
    k=on*(np.abs(p[:,0])<.105)*ss(.90,.84,p[:,2]);a,u=along(p,r.CH[c],[c+str(i+1) for i in range(len(r.CH[c])-1)],.35)
    for b in w:w[b]=w[b]*(1-k)
    for b,v in a.items():w[b]=v*k
setw(o,w)
for q in('Belt','Boss'):r.rigid(O(q),'Hips' if q=='Belt' else 'Spine')
b=O('Cuirass');z=co(b)[:,2];k=ss(1.10,1.20,z);setw(b,{'Spine':(1-k)*.35,'Chest':(1-k)*.65+k*.45,'UpperChest':k*.55});b=O('Strap');z=co(b)[:,2];k=ss(1.10,1.20,z);setw(b,{'Spine':(1-k)*.35,'Chest':(1-k)*.65+k*.45,'UpperChest':k*.55})
b=O('Shoulder');q=co(b);S,E=np.array(J['SH']),np.array(J['EL']);t=(q-S)@(E-S)/((E-S)@(E-S));k=.35+.45*ss(-.1,.75,t);setw(b,{'LeftUpperArm':k,'LeftShoulder':1-k})
n,M=getw(O('Body'));r.near(O('Braces'),O('Body'),['UpperChest','Chest','LeftShoulder','RightShoulder','Neck']);
for q in('Horns','Crest'):r.rigid(O(q),'Head')
r.merge(['L_Face','L_Scalp','L_Mouth','L_Eyes','L_Tusks'],'Face');r.merge(['L_Body']+['L_'+q for q in('Own','Belt','Boss','Cuirass','Strap','Braces','Shoulder','ShinWraps','ArmWraps','Horns','Crest')],'Body')
r.prop('L_Club','Club','RightHandProp',(1.1,0,1.0),(0,0,1));r.finish(W+'/3_rigged.blend')
