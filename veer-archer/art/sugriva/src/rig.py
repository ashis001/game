# Sugriva, stage 3: shared skeleton, swinging cape, sash, cloth ends; mace in the right hand
import sys;from skeleton import *;import vanara
W=sys.argv[sys.argv.index('--')+1];J=vanara.joints(W);r=Rig('Sugriva',J,hold='onehand',arm_out=.045,stance=1.12,smile=.12,tempo=.95)
c=co(D.objects['L_Cape']);n=len(c)//15;R=c.reshape(15,n,3) # rows of the cape, top to bottom
def col(x):
    pts=[]
    for k in(1,5,10,14):q=R[k];i=np.argsort(np.abs(q[:,0]-x*(np.abs(q[:,0]).max())))[:3];pts.append(tuple(q[i].mean(0)))
    return pts
for nme,x in(('CapeL',.72),('CapeM',0.),('CapeR',-.72)):
    p=col(x);r.chain(nme,'UpperChest',p,BACK,stiff=26,grav=8,drag=3.2,wind=.8,rad=.012,box=dict(bone='UpperChest',x=[None,0,None,0],y=[p[0][1]-.004,.05,None,0]))
s=co(D.objects['L_Sash']);lab,cnt=pieces(D.objects['L_Sash'])
g=s[(s[:,2]<J['spine'][1][2]-.10)];lowA=g[g[:,2]<g[:,2].min()+.03].mean(0) if len(g) else None
top=np.array(J['spine'][1])[2]-.02;xs=s[(s[:,2]>top-.10)&(s[:,2]<top-.06)&(s[:,1]<0)].mean(0)
r.chain('SashA','Hips',[(xs[0]-.02,xs[1]-.004,top),tuple(xs*.5+lowA*.5+[-.005,0,0]),tuple(lowA)],FWD,stiff=36,grav=8,drag=3.5,wind=.6,rad=.012,box=dict(bone='Hips',x=[xs[0]-.05,0,None,0],y=[None,0,xs[1]+.02,-.02]))
P=co(D.objects['L_Pleats']);F_=P[P[:,1]<0];B_=P[P[:,1]>0];at=lambda Q,z:tuple(Q[np.argsort(np.abs(Q[:,2]-z))[:14]].mean(0)*[0,1,1])
hz=J['HP'][2];r.chain('FrontCloth','Hips',[at(F_,hz+.05),at(F_,hz-.14),at(F_,hz-.32),at(F_,F_[:,2].min()+.005)],FWD,stiff=50,grav=9,drag=4.5,wind=.5,rad=.02,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[None,0,at(F_,hz+.05)[1]+.004,-.01]))
r.chain('BackCloth','Hips',[at(B_,B_[:,2].max()-.01),at(B_,B_[:,2].mean()),at(B_,B_[:,2].min()+.005)],BACK,stiff=45,grav=9,drag=4,wind=.5,rad=.012,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[at(B_,hz)[1]-.004,.01,None,0]))
r.create();vanara.weights(r);L=lambda n:D.objects['L_'+n];body=L('Body')
# room for the shoulder blades: the back hidden by the cape sinks in a little, the cape stands off a little (or they poke through when an arm swings back)
def ease(o,d,x1,z0,z1,y0):p=co(o);k=ss(x1+.05,x1-.03,np.abs(p[:,0]))*ss(z0,z0+.07,p[:,2])*ss(z1,z1-.05,p[:,2])*ss(y0,y0+.05,p[:,1]);p[:,1]+=d*k;put(o,p)
for n in('Body','Fur'):ease(L(n),-.020,.24,1.02,1.47,.05)
ease(L('Cape'),.016,.31,.90,1.47,.04)
o=L('Mane');p=co(o);r.locks(o,body,lambda q,t:'Head');w=np.zeros(len(p)) # tips drape on the shoulders
for a,k,t in json.loads(o['locks'])['kind']:
    m=k*3+1;u=np.r_[np.repeat(np.arange(k)/k,3),1.];w[a:a+m]=(.55 if t=='mane' else .0)*u*float(ss(1.66,1.52,p[a+m-1,2]))
setw(o,{'Head':1-w,'Neck':w*.45,'UpperChest':w*.55})
r.rigid(L('Crown'),'Head');r.legs(L('Dhoti'),mid=.035)
r.near(L('Collar'),body,['UpperChest','Chest','Neck','LeftShoulder','RightShoulder'],k=10);r.near(L('Clasps'),body,['UpperChest','LeftShoulder','RightShoulder'],k=10)
r.legs(L('Girdle'));w={'Hips':.75,'Spine':.25};setw(L('Girdle'),{k:np.full(len(L('Girdle').data.vertices),v) for k,v in w.items()})
o=L('Armlets');p=co(o);w={}
for a,x in SIDES:
    on=p[:,0]*x>0;z=p[:,2];ear=z>1.55;up=(z>(J['EL'][2]+.02))&~ear;an=z<.35;f=(p-np.array(J['WR'])*[x,1,1])@(np.array(J['aF'])*[x,1,1]);h=.25*ss(-.03,.02,f);w[a+'Ear']=on*ear;w[a+'UpperArm']=on*up;w[a+'LowerLeg']=on*an*1.;fo=on*~ear*~up*~an;w[a+'LowerArm']=fo*(1-h);w[a+'Hand']=fo*h
setw(o,w)
r.hang(L('Sash'),['SashA'],{'Hips':.75,'Spine':.25});o=L('Sash');p=co(o);z0=J['spine'][1][2]-.045;k=ss(z0,z0-.09,p[:,2]) # sash ends are one piece with the knot after joining
cw,u=along(p,r.CH['SashA'],['SashA1','SashA2'],.35);setw(o,{'Hips':.75*(1-k),'Spine':.25*(1-k),**{a:b*k for a,b in cw.items()}})
r.hang(L('Pleats'),['FrontCloth','BackCloth'],{'Hips':1.},reach=.2);r.cape(L('Cape'),['CapeL','CapeM','CapeR'],{'UpperChest':1.})
r.merge(vanara.parts('FACE'),'Face');r.merge(vanara.parts('BODY')+['L_'+n for n in('Mane','Crown','Collar','Armlets','Girdle','Clasps','Sash','Pleats','Dhoti','Cape')],'Body');r.prop('L_Mace','Mace','RightHandProp',(-1.0,0,0),(0,0,1));r.finish(W+'/3_rigged.blend')
