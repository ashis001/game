# Worked example: Dhira through the kit, stage 3. Body, hands and face keep the weights and face shapes they came with.
import sys,os,json;from skeleton import *
W=sys.argv[sys.argv.index('--')+1];ART=os.path.dirname(os.environ['PYTHONPATH'].split(':')[0]);J=json.load(open(ART+'/dhira/rig/src/joints.json'))
ec=J['earC'];J.update(spine=[(0,.012,.70),(0,.01,.755),(0,.008,.85),(0,.01,.94),(0,.016,1.03),(0,.026,1.115),(0,.026,1.36)],CL=(.028,.012,1.012),hairTop=((0,-.01,1.345),(0,.03,1.46)),ear=((.122,.018,ec[2]),(.205,.035,ec[2]+.012)))
J={k:v for k,v in J.items() if k in('spine','CL','SH','EL','WR','HP','KN','AN','ball','toeEnd','aF','aS','pN','fingers','thumb','EYE','ER','ear','hairTop','tail')}
r=Rig('Dhira',J,hold='staff')
for n,k,ln,dx in(('ScarfA',0,.5,.09),('ScarfB',1,.38,.2)):r.chain(n,'UpperChest',[(.05+.01*k,.118,1.075),(.06+dx*.35,.165,1.03),(.055+dx*.8,.205,.93-.02*k),(.05+dx*1.1,.19+.03*k,1.075-ln*.68),(.045+dx*1.35,.235+.03*k,1.075-ln)],BACK,stiff=16,grav=6,drag=2.6,wind=1,rad=.012,box=dict(bone='UpperChest',x=[-.10,0,.30,0],y=[.115,.03,None,0]))
q=(.088,-.07,.742)
for n,dx,l in(('SashA',.03,.17),('SashB',.062,.13)):r.chain(n,'Hips',[(q[0],q[1]-.02,q[2]),(q[0]+dx*.75,q[1]-.045,q[2]-l*.52),(q[0]+dx*1.15,q[1]-.05,q[2]-l)],FWD,stiff=40,grav=8,drag=3,wind=.6,rad=.008,box=dict(bone='Hips',x=[.07,0,.20,0],y=[None,0,-.085,-.03]))
r.chain('FrontCloth','Hips',[(0,-.105,.70),(0,-.121,.58),(0,-.117,.47),(0,-.106,.362)],FWD,stiff=55,grav=9,drag=4.5,wind=.5,rad=.016,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[None,0,-.105,-.012]))
r.chain('BackCloth','Hips',[(0,.115,.715),(0,.13,.62),(0,.125,.528)],BACK,stiff=45,grav=9,drag=4,wind=.5,rad=.012,box=dict(bone='Hips',x=[0,-.05,0,.05],y=[.115,.01,None,0]));r.chain('Conch','UpperChest',[(0,-.105,.955),(0,-.117,.85)],FWD)
r.create();r.merge(['L_Face','L_Scalp','L_Mouth','L_Eyes','L_FaceFur'],'Face');r.merge(['L_Body']+['L_'+n for n in('Hands','Feet','Dhoti','Scarf','Sash','Pleats','Cord','Conch','Leather','Wraps','Ears','Hair','Tufts')],'Body');r.prop('L_Staff','Staff','RightHandProp',(.60,-.05,.775),(0,0,1));r.finish(W+'/3_rigged.blend')
