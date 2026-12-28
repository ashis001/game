# veil.py: thin red veil over the back of the head, golden border along its front edge. One layer of cloth with an alpha picture.
import numpy as np
from parts import *
from human import *
import look
from shapes import Bunch,gridf,grid_uv,facing,line,noise2
from fabric import *
EDGE=[(0,482,226),(60,474,230),(118,448,236),(160,402,242),(182,330,252),(190,250,262),(196,170,264),(208,90,260),(232,0,248),(254,-60,242),(274,-104,242),(292,-138,246)]
BACK=[(0,482,228),(0,476,290),(0,440,345),(0,380,378),(0,300,392),(0,210,398),(0,120,400),(0,30,402),(0,-60,405),(0,-140,410),(0,-200,414),(0,-260,418),(0,-340,424),(0,-440,432)]
def wear(h,part):
    import hair;F=hair.Flow(h);U=h.chin[1];E,B=line(EDGE),line(BACK);nu,nv=300,130;v,t=grid_uv(nv,nu,False);sols=[]
    def half(v,t):
        e,b=E(t),B(t);th=v*np.pi/2;k=np.sin(th);bul=lay(t,(0,.12,.3,.5,.75,1),(0,10,26,26,20,14))*np.sin(2*th)
        f=ss(.25,.9,t)*ss(.06,.3,v);w=f*(7*np.sin(v*31+2*np.sin(t*5))+4*np.sin(v*67+3*t));turn=lay(t,(0,.15,.35,.62,1),(0,6,30,38,30))*ss(0,.16,v)*np.cos(th);p=np.c_[e[:,0]*np.cos(th)+bul+turn+w*np.cos(th),e[:,1]*(1-k)+b[:,1]*k,e[:,2]+(b[:,2]-e[:,2])*k+w*np.sin(th)];return p
    lay=np.interp
    C_=look.cloth(look.RED);W=40.;bc,bg,S=band(look.cloth(look.GOLDC),W);s_,w_=grid2(180,90,512);x=((s_/90)%1-.5)*90;y=((w_/90+.5*(np.floor(s_/90)%2))%1-.5)*90;g=plume(y,x,24.);sheer=np.dstack([mix(np.broadcast_to(hexc('#c42a2c'),(*s_.shape,3)),C_['gold'],g),.76+.22*g]);s2,w2=grid2(27,9,128);t2=teeth(s2,w2,9.,8.5);tr=np.dstack([np.broadcast_to(C_['gold'],(*s2.shape,3)),t2]);UV=[[],[],[]]
    def make(b,fine):
        for sg in(1,-1):
            p=half(v,t);low=p[:,1]<40
            q=p*[sg,1,1];q[low]=F.clear(q[low],3.);P=q.reshape(nu+1,nv+1,3)
            for _ in range(3):P[1:-1,1:-1]=(P[1:-1,1:-1]*2+P[:-2,1:-1]+P[2:,1:-1]+P[1:-1,:-2]+P[1:-1,2:])/6
            q=P.reshape(-1,3);d=np.cumsum(np.r_['1,2',np.zeros((nu+1,1)),np.linalg.norm(np.diff(P,axis=1),axis=2)],axis=1).ravel();a=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P[:,0],axis=0),axis=1))];a=np.repeat(a,nv+1)
            b.add(F.world(q),facing(F.world(q),gridf(nv,nu,False),F.world([[0,100,200]])[0]),np.c_[np.ones((len(q),3)),np.ones(len(q))]);UV[0].append(np.c_[a/180,d/90]);UV[1].append(np.c_[a/S,d/W]);UV[2].append(np.c_[a/27,(d-W)/9])
    m=silk('K_Veil',[('UVMap',sheer,g),('Teeth',tr,t2),('Border',bc,bg)],(.55,.34),.12,.35,alpha=True);o=part('Veil',m,make)
    for n,k in(('UVMap',0),('Border',1),('Teeth',2)):setuv(o,n,np.concatenate(UV[k]))
    return o
