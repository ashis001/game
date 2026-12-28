# sari.py: gold blouse with sleeves and red silk sari over her left shoulder. Made from the body itself, smoothed and lifted, so it always covers.
# units as in look.py: X from the middle line (+ = her left), H above the chin, D backwards
import numpy as np
from parts import *
from human import *
import look
from shapes import Bunch,noise2,facing
from fabric import *
pi=np.pi;lay=np.interp
# ---------------------------------------------------------------- the smooth body under the cloth
NECK=((0,25,50,68,85,105,135,180),(-236,-229,-200,-158,-112,-84,-76,-82)) # neck line of the blouse: height at each angle round the neck
DC=165.
_A=np.arange(-60,241.);_N=np.convolve(lay(np.where(_A>180,360-_A,np.abs(_A)),*NECK),np.hanning(33)/np.hanning(33).sum(),'same')
def neckvalue(q):
    """units below (+) or above (-) the neck line"""
    a=np.degrees(np.arctan2(np.abs(q[:,0]),-(q[:,2]-DC)));return lay(a,_A,_N)-q[:,1]
def shell(h,gap,steps):
    b=base();on=b.on(['body']);keep=~on;Q=h.P.copy();n=h.nP;U=h.chin[1]
    Q=b.spread(Q,.6,steps,keep)
    for _ in range(4):d=((Q-h.P)*n).sum(1);Q=Q+n*np.maximum(gap*U-d,0)[:,None]*on[:,None];Q=b.spread(Q,.4,3,keep)
    d=((Q-h.P)*n).sum(1);return Q+n*np.maximum(gap*U*.8-d,0)[:,None]*on[:,None]
def snap(p,n,f,val,gradstep=1e-3):
    """bring the open edge of a cut cloth onto the line val=0"""
    e=np.sort(np.concatenate([f[:,[i,(i+1)%4]] for i in range(4)]),1);u,c=np.unique(e,axis=0,return_counts=True);i=np.unique(u[c==1]);q=p.copy()
    for _ in range(9):
        v0=val(q[i]);g=np.stack([(val(q[i]+gradstep*np.eye(3)[k])-v0)/gradstep for k in range(3)],1);g=g-n[i]*(g*n[i]).sum(1)[:,None];s=v0/np.maximum((g*g).sum(1),1e-3);m=np.abs(v0)<14;q[i]-=(g*s[:,None])*m[:,None]*.6
    return q
def cut_cloth(h,Q,inside,level=3):
    """the part of the shell where inside(points)>0, finely divided"""
    b=base();f=b.B[b.isl=='body'];v=inside(Q);f=f[(v[f].max(1)>-25)];(p,q),k=subdiv([Q,b.V],f,level);w=inside(p);k=k[w[k].min(1)>-1.5];used,inv=np.unique(k,return_inverse=True);k=inv.reshape(-1,4);p=p[used];n=surface_normals(p,k);return snap(p,n,k,inside),q[used],k
def close(b,p,f,n,c,depth):
    """turn the open edge in, so that the cloth has thickness; returns the numbers of the points it copies"""
    e=np.concatenate([f[:,[i,(i+1)%4]] for i in range(4)]);s=np.sort(e,1);u,ix,ct=np.unique(s,axis=0,return_index=True,return_counts=True);e=e[ix[ct==1]];a,z=e.T;b.add(np.r_[p[a],p[z],p[z]-n[z]*depth,p[a]-n[a]*depth],np.arange(len(e)*4).reshape(4,-1).T,np.r_[c[a],c[z],c[z]*.6,c[a]*.6]);return np.r_[a,z,z,a]
LOW=-620.
def blouse(h,part):
    U=h.chin[1];Q=shell(h,7.,26);SH,EL=np.array(h.J['SH']),np.array(h.J['EL']);ax=unit(EL-SH);L=np.linalg.norm(EL-SH);C_=look.cloth(look.GOLDC)
    def inside(p):
        q=units_of(h,p);m=mirrored(p);t=((m-SH)@ax)/L;arm=(.90-t)*L/U;arm=np.where(m[:,0]>SH[0]*.8,arm,200);return np.minimum(np.minimum(neckvalue(q),q[:,1]-LOW),arm)
    p,q0,f=cut_cloth(h,Q,inside);n=surface_normals(p,f);q=units_of(h,p);nv=neckvalue(q);m=mirrored(p);t=((m-SH)@ax)/L;arm=np.where(m[:,0]>SH[0]*.8,(.90-t)*L/U,200)
    a=np.arctan2(q[:,0],-(q[:,2]-DC));W=30.;W2=46.;r_=(m-SH-np.outer((m-SH)@ax,ax));sa=np.arctan2(r_[:,2],r_[:,1])*95
    fold=noise2(q[:,0]/38,q[:,1]/90,3)*2.2+1.3*np.sin((q[:,0]*.8+q[:,1]*.6)/19+2*noise2(q[:,0]/60,q[:,1]/60,5));free=ss(W,W+16,nv)*ss(W2,W2+16,arm);p=p+n*(fold*free*U)[:,None];k=1-.20*ss(.1,-1.8,fold)*free+.10*ss(.2,1.8,fold)*free;c=np.repeat(k[:,None],3,1);c=np.c_[c,np.ones(len(c))]
    s_,w_=grid2(44,44,512);x=((s_/22)%1-.5)*22;y=((w_/22+.5*(np.floor(s_/22)%2))%1-.5)*22;g=.7*plume(x,y,13.)+.16*(.5+.5*np.sin(s_*2*pi/2.2)*np.sin(w_*2*pi/2.2));field=np.dstack([mix(mix(np.broadcast_to(C_['main'],(*s_.shape,3)),C_['deep'],.18*(1-g)),C_['light'],.55*g),np.ones(s_.shape)]);bc,bg,S1=band(C_,W);b2,g2,S2=band(C_,W2)
    ix=[]
    def make(b,fine):b.add(p,f,c);ix.append(close(b,p,f,n,c,6*U))
    o=part('Blouse',silk('K_Blouse',[('UVMap',field,.35+.6*g),('Neck',bc,bg),('Sleeve',b2,g2)],(.62,.42),.28,.4,.0005),make);al=np.r_[np.arange(len(p)),ix[0]]
    setuv(o,'UVMap',(np.c_[q[:,0]+.5*(q[:,2]-60),q[:,1]]/44)[al]);setuv(o,'Neck',np.c_[a*130/S1,nv/W][al]);setuv(o,'Sleeve',np.c_[sa/S2,arm/W2][al]);return o
def sari(h,part):
    U=h.chin[1];C_=look.cloth(look.RED);Q=shell(h,20.,60)
    XI=lambda H:np.where(H<-150,130+(H+150)/1.10,np.minimum(130,130-(H+150)*.30));XO=lambda H:lay(H,(-620,-300,-130,-60),(215,236,240,235))
    def cw(q):
        """across the cloth: units from the inner edge, and the width there"""
        back=ss(150,215,q[:,2]);xi=XI(q[:,1])*(1-back)+112*back;xo=XO(q[:,1]);k=1/np.sqrt(1+(.91*(q[:,1]<-150)*(1-back))**2);return (q[:,0]-xi)*k,(xo-xi)*k
    def inside(p):q=units_of(h,p);w,W=cw(q);return np.minimum(np.minimum(np.minimum(w,W-w),q[:,1]-LOW),neckvalue(q)-6)
    p,q0,f=cut_cloth(h,Q,inside);n=surface_normals(p,f);q=units_of(h,p);w,W=cw(q);x=w/W;s=(q[:,1]*.74+q[:,0]*.67)*(1-ss(150,215,q[:,2]))+q[:,1]*ss(150,215,q[:,2]);B=44.
    out=W-w;B2=15.;free=ss(B-2,B+10,w)*ss(B2-2,B2+8,out)
    ph=np.clip((w-B)/np.maximum(W-B,20),0,1);nf=5.;wv=ph*nf+.10*np.sin(s/60+ph*5);fr=wv%1;ple=np.where(fr<.70,(fr/.70),(1-(fr-.70)/.30));ple=ple*ple*(3-2*ple);H=9.*ple*free+1.5*noise2(s/50,w/14,8)*free+1.2*np.sin(s/33+w/30);p=p+n*(H*U)[:,None];k=1+free*(-.42*ss(.5,.0,ple)+.16*ss(.6,1.,ple));c=np.c_[np.repeat(k[:,None],3,1),np.ones(len(p))]
    bc,bg,S1=band(C_,B);s_,w_=grid2(120,60,512);x=((s_/60)%1-.5)*60;y=((w_/60+.5*(np.floor(s_/60)%2))%1-.5)*60;g=plume(y,x,30.);fld=np.dstack([mix(np.broadcast_to(C_['main'],(*s_.shape,3)),C_['gold'],g*.95),np.ones(s_.shape)])
    s2,w2=grid2(36,12,128);t2=teeth(s2,w2,9.,11.);tr=np.dstack([np.broadcast_to(C_['gold'],(*s2.shape,3)),t2]);e2,eg,S3=band(C_,B2,128)
    ix=[]
    def make(b,fine):b.add(p,f,c);ix.append(close(b,p,f,n,c,16*U))
    o=part('Sari',silk('K_Sari',[('UVMap',fld,g),('Teeth',tr,t2),('Teeth2',tr,t2),('Border',bc,bg),('Edge',e2,eg)],(.50,.34),.5,.5),make);al=np.r_[np.arange(len(p)),ix[0]]
    big=lambda v:np.where(v<-6,1.5,v) # the picture lies only on its own side
    setuv(o,'UVMap',(np.c_[s,ph*3*40]/[120,60])[al]);setuv(o,'Border',np.c_[s/S1,w/B][al]);setuv(o,'Edge',np.c_[s/S3,out/B2][al]);setuv(o,'Teeth',np.c_[s/36,(w-B)/12][al]);setuv(o,'Teeth2',np.c_[s/36,(out-B2)/12][al]);return o
def trim_body(h):
    """no skin is kept under the cloth, nor any skin of the body that is not dressed yet"""
    o=h.H['Body'];p=co(o);v=neckvalue(units_of(h,p));f=np.empty(len(o.data.loops),int);o.data.loops.foreach_get('vertex_index',f);f=f.reshape(-1,4);bad=v[f].min(1)>95;bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table();bmesh.ops.delete(bm,geom=[bm.faces[i] for i in np.nonzero(bad)[0]],context='FACES');bm.to_mesh(o.data);bm.free();smooth(o)
