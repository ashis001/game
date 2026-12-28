# Hanuman ji, stage 3: shared skeleton, upper cloth that falls from his left shoulder, cloth ends, golden gada in the right hand
import sys;from skeleton import *;import vanara
W=sys.argv[sys.argv.index('--')+1];J=vanara.joints(W);r=Rig('Hanuman',J,hold='onehand',arm_out=.045,stance=1.05,smile=.03,tempo=1.12)
# upper cloth: the front end is tucked in and lies on the chest; behind it hangs heavy and calm from the shoulder blade
c=co(D.objects['L_Stole']);BK=c[c[:,1]>.06];zt=J['SH'][2]-.16;zb=BK[:,2].min()
def col(k):
    pts=[]
    for z in np.linspace(zt,zb+.004,5):q=BK[np.abs(BK[:,2]-z)<.035];lo,hi=q[:,0].min(),q[:,0].max();x=lo+(hi-lo)*k;w=np.argsort(np.abs(q[:,0]-x)+np.abs(q[:,2]-z))[:6];pts.append((x,q[w,1].mean(),z))
    return pts
for nme,k in(('StoleA',.22),('StoleB',.78)):p=col(k);r.chain(nme,'Chest',p,BACK,stiff=34,grav=11,drag=5.5,wind=.22,rad=.014,box=dict(bone='Hips',x=[p[0][0]-.05,-.02,p[0][0]+.06,.03],y=[p[0][1]-.012,.02,None,0]))
P=co(D.objects['L_Pleats']);F_=P[P[:,1]<0];B_=P[P[:,1]>0];at=lambda Q,z:tuple(Q[np.argsort(np.abs(Q[:,2]-z))[:14]].mean(0)*[0,1,1])
hz=J['HP'][2];r.chain('FrontCloth','Hips',[at(F_,hz+.05),at(F_,hz-.14),at(F_,hz-.32),at(F_,F_[:,2].min()+.005)],FWD,stiff=50,grav=9,drag=4.5,wind=.5,rad=.02,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[None,0,at(F_,hz+.05)[1]+.004,-.01]))
r.chain('BackCloth','Hips',[at(B_,B_[:,2].max()-.01),at(B_,B_[:,2].mean()),at(B_,B_[:,2].min()+.005)],BACK,stiff=45,grav=9,drag=4,wind=.5,rad=.012,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[at(B_,hz)[1]-.004,.01,None,0]))
# points of the relief map that tip almost edge-on would shade as black specks in the fur: limit the tilt (gold keeps more)
def px(k):
    i=next(q for q in D.images if q.name.endswith(k));v=np.empty(len(i.pixels),np.float32);i.pixels.foreach_get(v);return i,v.reshape(-1,4)
i_,N_=px('_nrm');_,O_=px('_orm');v=N_[:,:3]*2-1;t=np.hypot(v[:,0],v[:,1]);m=np.where(O_[:,2]>.5,.80,.52);k=np.where(v[:,2]<=0,0.,np.minimum(1,m/np.maximum(t,1e-6)));log('relief limited on',float((k<1).mean()));v[:,0]*=k;v[:,1]*=k;v[:,2]=np.sqrt(np.maximum(0,1-v[:,0]**2-v[:,1]**2));N_[:,:3]=v*.5+.5;i_.pixels.foreach_set(N_.ravel());i_.update();i_.save()
if i_.packed_file:i_.pack()
r.create();vanara.weights(r);L=lambda n:D.objects['L_'+n];body=L('Body')
o=L('Mane');p=co(o);r.locks(o,body,lambda q,t:'Head');w=np.zeros(len(p)) # tips drape on the shoulders
for a,k,t in json.loads(o['locks'])['kind']:
    m=k*3+1;u=np.r_[np.repeat(np.arange(k)/k,3),1.];w[a:a+m]=.6*u*float(ss(1.70,1.54,p[a+m-1,2]))
setw(o,{'Head':1-w,'Neck':w*.45,'UpperChest':w*.55})
r.rigid(L('Crown'),'Head');r.legs(L('Dhoti'),mid=.035)
UP_=['UpperChest','Chest','Spine','Hips','Neck','LeftShoulder','RightShoulder']
r.near(L('Collar'),body,['UpperChest','Chest','Neck','LeftShoulder','RightShoulder'],k=10);r.near(L('Mala'),body,UP_,k=14);r.near(L('Thread'),body,UP_,k=14)
r.locks(L('Edge'),body,None) if False else r.near(L('Edge'),body,k=3)
o=L('Edge');n_,M_=getw(o);at_=0 # each lock moves as one piece with its root
for a,k,t in json.loads(o['locks'])['kind']:m=k*3+1;M_[a:a+m]=M_[a:a+3].mean(0)
setw(o,{k:M_[:,i] for i,k in enumerate(n_)})
r.legs(L('Girdle'));w={'Hips':.75,'Spine':.25};setw(L('Girdle'),{k:np.full(len(L('Girdle').data.vertices),v) for k,v in w.items()})
o=L('Armlets');p=co(o);w={}
for a,x in SIDES:
    on=p[:,0]*x>0;z=p[:,2];ear=z>1.62;up=(z>(J['EL'][2]+.02))&~ear;an=z<.35;f=(p-np.array(J['WR'])*[x,1,1])@(np.array(J['aF'])*[x,1,1]);h=.25*ss(-.03,.02,f);w[a+'Ear']=on*ear;w[a+'UpperArm']=on*up;w[a+'LowerLeg']=on*an*1.;fo=on*~ear*~up*~an;w[a+'LowerArm']=fo*(1-h);w[a+'Hand']=fo*h
setw(o,w)
r.near(L('Sash'),body,['Hips','Spine'],k=12)
r.hang(L('Pleats'),['FrontCloth','BackCloth'],{'Hips':1.},reach=.2)
o=L('Stole');p=co(o);r.near(o,body,UP_,k=16);n_,M_=getw(o);f_=ss(zt+.05,zt-.09,p[:,2])*(p[:,1]>.03) # above the shoulder blade with the body, below on the two chains
W_={k:M_[:,i]*(1-f_) for i,k in enumerate(n_)};xa,xb=[np.interp(-p[:,2],[-q[2] for q in r.CH[c]],[q[0] for q in r.CH[c]]) for c in('StoleA','StoleB')];k=np.clip((p[:,0]-xa)/(xb-xa),0,1)
for c,q in(('StoleA',1-k),('StoleB',k)):
    cw,u=along(p,r.CH[c],[c+str(i) for i in(1,2,3,4)],.3)
    for a,b in cw.items():W_[a]=W_.get(a,0)+b*q*f_
setw(o,W_)
r.merge(vanara.parts('FACE'),'Face');r.merge(vanara.parts('BODY')+['L_'+n for n in('Mane','Edge','Crown','Collar','Mala','Thread','Armlets','Girdle','Sash','Pleats','Dhoti','Stole')],'Body');r.prop('L_Gada','Gada','RightHandProp',(-1.0,0,0),(0,0,1));r.finish(W+'/3_rigged.blend')
