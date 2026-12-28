# rig.py: Veer, stage 3: bones, hanging cloth and hair, weights, the bow in the left hand
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)));from skeleton import *;from human import joints
W=sys.argv[sys.argv.index('--')+1];b=D.objects['L_Body'];X=json.loads(b['DRESS']);del b['DRESS'];J=joints();J['hairTop']=(J['spine'][6],[0,J['spine'][6][1],J['spine'][6][2]+.15]);r=Rig('Veer',J,hold='bow',smile=.08,stance=1.,arm_out=.0)
r.chain('FrontCloth','Hips',X['front'],FWD,stiff=55,grav=9,drag=4.5,wind=.5,rad=.020,box=dict(bone='Hips',x=[0,-.06,0,.06],y=[None,0,X['front'][0][1]+.02,-.012]))
r.chain('BackCloth','Hips',X['back'],BACK,stiff=45,grav=9,drag=4,wind=.5,rad=.014,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[X['back'][0][1]-.01,.01,None,0]))
for n,t in zip(('SashA','SashB'),X['tails']):r.chain(n,'Hips',[t[0],t[1],t[2],t[4]],FWD,stiff=200,grav=9,drag=4,wind=.5,rad=.004,box=dict(bone='Hips',x=[t[4][0]-.05,0,max(t[0][0],t[4][0])+.025,0],y=[None,0,t[2][1]+.012,0]))
h=X['hang'];r.chain('Uttariya','UpperChest',[h[0],h[1],h[2],h[3],h[4],h[5]],BACK,stiff=26,grav=8,drag=3,wind=.8,rad=.014,box=dict(bone='UpperChest',x=[-.05,0,.26,0],y=[h[1][1]-.01,.02,None,0]))
for n,p in zip(('BandA','BandB'),X['band']):r.chain(n,'Head',p,BACK,stiff=60,grav=7,drag=4,wind=.9,rad=.008)
r.create();O=D.objects
r.legs(O['L_Dhoti'])
def panels(p):return {'Hips':np.ones(len(p))}
r.hang(O['L_Pleats'],['FrontCloth','BackCloth'],panels,reach=.3);r.rigid(O['L_Waist'],'Hips');r.rigid(O['L_Knot'],'Hips');r.hang(O['L_Tails'],['SashA','SashB'],{'Hips':1},reach=.12,longer=.03)
# upper cloth: worn on the body in front and on the shoulder, free behind
def blend(o,chain,share):
    p=co(o);n_,M_=getw(o);w={a:M_[:,i] for i,a in enumerate(n_)};pts=r.CH[chain];c,u=along(p,pts,[chain+str(i+1) for i in range(len(pts)-1)],.35);k=share(p);w={a:v*(1-k) for a,v in w.items()}
    for a,v in c.items():w[a]=w.get(a,0)+v*k
    setw(o,w)
blend(O['L_Upper'],'Uttariya',lambda p:ss(1.47,1.36,p[:,2])*(p[:,1]>h[1][1]-.03));
for n in('Bun','Locks','Band'):r.rigid(O['L_'+n],'Head')
r.hang(O['L_BandEnds'],['BandA','BandB'],{'Head':1},reach=.2,longer=.02)
for n in('Quiver','Arrows'):r.rigid(O['L_'+n],'UpperChest')
r.merge(['L_Face','L_Scalp','L_Mouth','L_Eyes','L_Lashes'],'Face');r.merge(['L_Body']+['L_'+n for n in('Hair','Bun','Locks','Band','BandEnds','Dhoti','Pleats','Waist','Knot','Tails','Upper','Beads','Guards','Quiver','Arrows','Strap')],'Body')
r.prop('L_Bow','Bow','LeftHandProp',X['bow'],(0,0,1));r.finish(W+'/3_rigged.blend')
