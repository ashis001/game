# vanara.py: the shared body of the monkey people. Every vanara (king, soldier, villager, grandmother, child) starts here.
#
# STAGE 1, in src/build.py                                              STAGE 3, in src/rig.py
#   from parts import *; from vanara import *                             from skeleton import *; import vanara
#   clean()                                                               J=vanara.joints(W)
#   J=vanara('Angad',1.78,kind='man',                                     r=Rig('Angad',J,hold='none')      # add your cloth chains here
#       proportions=dict(muscle=1.1),                                     r.create(); vanara.weights(r)     # every body part, face shapes included
#       face=dict(muzzle=.02,eye=.75,rest=dict(Smile=.3)),                ... weights of your clothes ...
#       fur=dict(coat='#8a3d1c',belly='#d9a070'),work=W)                  r.merge(vanara.parts('FACE'),'Face'); r.merge(vanara.parts('BODY')+['L_Dhoti',..],'Body'); r.finish(..)
#   ... clothes, then vanara.cover(['H_Dhoti',..]) and save(W+'/1_parts.blend')
#
# Makes H_Body H_Fur H_Head H_Hair H_Hands H_Feet H_Eyes and L_Body L_Fur L_Face L_Scalp L_Ears L_Eyes L_Mouth L_FaceFur L_Hair L_Hands L_Feet, all tagged for bake.py.
# Give W as work=: it then holds joints.json and clay.mjs, the finished body for sculpt.mjs, so clothes can hug it:
#   const {J,body}=await import(process.argv[3]);   // body(x,y,z) = distance to the skin (fur not counted), good within 8 cm of it; use it with strapOn, push, settle, smax
#
# kind          'man' 'woman' 'old' (stooped woman) 'child': a set of starting values, everything below changes them.
# detail        'hero' (about 28,000 triangles bare, fur included) or 'crowd' (about 8,500: soldiers, villagers).
# proportions   heads (total height / head height), hip knee shoulder (share of the height), and widths that multiply: broad (shoulders) chest waist hips depth belly neck arm leg hand foot,
#               arm_len, muscle 0 to 1.5, bust 0 to 1, stoop (degrees), tail=dict(length=1,girth=1,path=[(x,y,z)..] in metres, first point at the root), head=(x,y,z) shift in metres.
# face          muzzle (metres forward) muzzle_w muzzle_h nose nose_w brow (ridge, metres) brow_low jaw chin chin_out cheek hollow length (below the eyes) forehead slope width depth
#               eye (size) eye_gap eye_up eye_in eye_tilt ear ear_up wrinkles 0 to 1.5, rest=dict(Blink=.1,Smile=.2,Sad=.1,Angry=.1,BrowUp=.1): the mood of the resting face,
#               fur_line (metres the short fur grows into the bare face), brows=1 (thickness, 0 = none), crown=True keeps Dhira's hair on top (almost never wanted),
#               top (length of the hair on top in metres, 0 = bare for your own), top_lift 0 flat to .7 upright, top_back 1 swept back, 0 falling to the sides.
# fur           colours '#rrggbb': coat dark light belly crown ruff brow face muzzle blush lip iris iris_in palm nail tip (tail end) ear; length size (of each lock) density,
#               skip=fn(points Nx3 in metres)->True where clothes hide the fur, amount (share of locks kept in the light version). keep=dict(arm=2,chest=1.5): the same share per place (tail arm neck shin chest torso tip), times amount.
# Own hair:     f=Fur('Mane',seed=1); f.add(root,bend,tip,out,width,thick,root colour,tip colour,tag); f.make(keep,wide,rows) -> H_Mane + L_Mane.  roots(H_part, n, where) gives points on a skin.
# After the call: vanara.last.warp(points in Dhira's metres) -> places on this body; vanara.last.body = smooth skin, for hug().
import bpy,bmesh,json,os,sys,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from parts import *
ART=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));J0=json.load(open(ART+'/dhira/rig/src/joints.json'));HZ,MW,ER=J0['HZ'],J0['MW'],J0['ER'];E0=np.array(J0['EYE']);A3=lambda *k:[np.array(J0[q],float) for q in k];SH,EL,WR,HP,KN,AN=A3('SH','EL','WR','HP','KN','AN');aF,aS,pN=A3('aF','aS','pN');EAR=np.array(J0['earC']);PIV=np.array([0,.026,1.115]);SKULL=1.412
FACE=['L_Face','L_Scalp','L_Mouth','L_Eyes','L_FaceFur'];BODY=['L_Body','L_Fur','L_Hands','L_Feet','L_Ears','L_Hair','L_Top']
nrm=lambda v:v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-12);gs=lambda d,r:np.exp(-(d/r)**2);mix=lambda a,b,t:a+(b-a)*np.asarray(t)[...,None]
# ---------------------------------------------------------------- starting values
KIND=dict(
 man=dict(p=dict(heads=6.7,hip=.482,knee=.272,shoulder=.776,broad=1,chest=1,waist=1,hips=.95,depth=1,belly=0,neck=1,arm=1,leg=1,hand=1,foot=1,arm_len=1,muscle=.8,bust=0,stoop=0,tail=None,head=(0,0,0)),
          f=dict(muzzle=.020,muzzle_w=1.12,muzzle_h=1.05,nose=1.15,nose_w=1.1,brow=.009,brow_low=.004,jaw=1.08,chin=.006,chin_out=.004,cheek=1.,hollow=0,length=1.06,forehead=.88,slope=.014,width=.97,depth=1.,eye=.70,eye_gap=1.,eye_up=0,eye_in=.005,eye_tilt=0,ear=.86,ear_up=0,wrinkles=.35,rest=dict(Blink=.16,Sad=.28),fur_line=.004,brows=1.,crown=False,top=.055,top_lift=.32,top_back=1.)),
 woman=dict(p=dict(heads=6.6,hip=.49,shoulder=.777,broad=.82,chest=.84,waist=.86,hips=1.02,depth=.86,neck=.74,arm=.74,leg=.88,hand=.88,foot=.90,muscle=.25,bust=.7),
            f=dict(muzzle=.011,muzzle_w=1.0,nose=.95,nose_w=1.,brow=.001,brow_low=0,jaw=.95,chin=.002,chin_out=.0,length=1.02,forehead=.94,slope=.006,width=.93,eye=.84,ear=.80,wrinkles=0,rest=dict(Blink=.08,Sad=.05),fur_line=.002,brows=.75,top=.05,top_lift=.16)),
 old=dict(p=dict(heads=5.6,hip=.45,knee=.25,shoulder=.772,broad=.80,chest=.86,waist=1.0,hips=1.08,depth=1.0,belly=.4,neck=.76,arm=.70,leg=.80,hand=1.0,foot=.98,muscle=.1,bust=.5,stoop=22),
          f=dict(muzzle=.016,muzzle_w=1.02,nose=1.18,nose_w=1.15,brow=.004,brow_low=.002,jaw=.98,chin=.004,chin_out=.006,cheek=.99,hollow=.5,length=1.02,forehead=.92,slope=.008,width=.95,eye=.80,ear=.98,wrinkles=1.3,rest=dict(Blink=.14,Smile=.35),fur_line=.003,brows=1.1,top=.05,top_lift=.12)),
 child=dict(p=dict(heads=3.75,hip=.425,knee=.235,shoulder=.685,broad=.86,chest=.92,waist=1.05,hips=.98,depth=1.06,belly=.7,neck=.7,arm=.80,leg=.86,hand=.86,foot=.88,muscle=0),
            f=dict(muzzle=.0,muzzle_w=.92,muzzle_h=.9,nose=.82,nose_w=.9,brow=-.002,brow_low=-.002,jaw=1.0,chin=-.008,chin_out=-.002,cheek=1.05,length=.92,forehead=1.04,slope=-.004,width=1.03,eye=1.04,ear=1.12,wrinkles=0,rest={},fur_line=0,brows=.6,top=.06,top_lift=.55)))
PAL=dict(coat='#a4622c',dark='#5a3014',light='#cf8b42',belly='#e6c794',crown=None,ruff=None,brow='#4a2812',face='#d29468',muzzle='#ecd0a0',blush='#c4634a',lip='#a85a44',iris='#e09a24',iris_in='#7a3a0a',palm='#c08463',nail='#4a3024',tip=None,ear=None,white='#f4ece0',line='#2a140a')
# ---------------------------------------------------------------- small tools
def curve(xs,ys): # smooth curve through knots that never overshoots
    xs=np.array(xs,float);ys=np.array(ys,float);h=np.diff(xs);d=np.diff(ys)/h;m=np.r_[d[0],[0 if a*b<=0 else 3*(h1+h0)/((2*h1+h0)/a+(h1+2*h0)/b) for a,b,h0,h1 in zip(d[:-1],d[1:],h[:-1],h[1:])],d[-1]]
    def f(x):
        x=np.asarray(x,float);i=np.clip(np.searchsorted(xs,x)-1,0,len(h)-1);t=(x-xs[i])/h[i];tc=np.clip(t,0,1);y=(2*tc**3-3*tc**2+1)*ys[i]+(tc**3-2*tc**2+tc)*h[i]*m[i]+(-2*tc**3+3*tc**2)*ys[i+1]+(tc**3-tc**2)*h[i]*m[i+1];return y+np.where(t<0,t*h[i]*m[i],0)+np.where(t>1,(t-1)*h[i]*m[i+1],0)
    return f
def spl(pts,n): # Catmull-Rom through points, n+1 places
    P=np.array(pts,float);k=len(P)-1;s=np.linspace(0,k,n+1);i=np.minimum(s.astype(int),k-1);u=(s-i)[:,None];g=lambda j:P[np.clip(j,0,k)];a,b,c,d=g(i-1),g(i),g(i+1),g(i+2);return .5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(-a+3*b-3*c+d)*u**3)
def even(q): # the same path with even steps
    s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))];t=np.linspace(0,s[-1],len(q));return np.stack([np.interp(t,s,q[:,i]) for i in range(3)],1)
def frames(q): # directions along a path that do not twist: rows (side, up, along)
    d=nrm(np.gradient(q,axis=0));u=np.array([1.,0,0]);r=[]
    for t in d:u=u-t*(u@t);u/=np.linalg.norm(u);r.append(np.stack([u,np.cross(t,u),t]))
    return np.array(r)
_p=list(range(256));_s=1337
for _i in range(255,0,-1):_s=_s*16807%2147483647;_j=int(_s/2147483647*(_i+1));_p[_i],_p[_j]=_p[_j],_p[_i]
_P=np.array(_p*2)
def noise(x,y,z):
    x,y,z=np.broadcast_arrays(*[np.asarray(v,float) for v in(x,y,z)]);X,Y,Z=[np.floor(v).astype(int) for v in(x,y,z)];x,y,z=x-X,y-Y,z-Z;f=lambda t:t*t*t*(t*(t*6-15)+10);u,v,w=f(x),f(y),f(z);X,Y,Z=X&255,Y&255,Z&255;l=lambda a,b,t:a+(b-a)*t
    def G(h,x,y,z):h=h&15;a=np.where(h<8,x,y);b=np.where(h<4,y,np.where((h==12)|(h==14),x,z));return np.where(h&1,-a,a)+np.where(h&2,-b,b)
    A=_P[X]+Y;AA=_P[A&511]+Z;AB=_P[(A+1)&511]+Z;B=_P[X+1]+Y;BA=_P[B&511]+Z;BB=_P[(B+1)&511]+Z;g=lambda a,i,j,k:G(_P[(a+k)&511],x-i,y-j,z-k)
    return l(l(l(g(AA,0,0,0),g(BA,1,0,0),u),l(g(AB,0,1,0),g(BB,1,1,0),u),v),l(l(g(AA,0,0,1),g(BA,1,0,1),u),l(g(AB,0,1,1),g(BB,1,1,1),u),v),w)
MP=np.array(J0['maskPoly'])
def polyd(P): # distance to the outline of the bare face, below 0 inside
    d=np.full(len(P),9.);s=np.ones(len(P))
    for p,q in zip(MP,np.roll(MP,-1,0)):
        e=q-p;w=P-p;h=np.clip((w@e)/(e@e+1e-12),0,1);d=np.minimum(d,((w-h[:,None]*e)**2).sum(1));c1=P[:,1]>=p[1];c2=P[:,1]<q[1];c3=e[0]*w[:,1]>e[1]*w[:,0];s=np.where((c1&c2&c3)|(~c1&~c2&~c3),-s,s)
    return s*np.sqrt(d)
bare=lambda p:np.where(p[:,1]>0,.05,polyd(np.c_[p[:,0],p[:,2]-HZ])+np.maximum(0,p[:,1]+.03)*.8)
mz=lambda x:HZ-.0835+7.2*np.clip(np.abs(x),0,.054)**2-420*np.clip(np.abs(x),0,.054)**4
# ---------------------------------------------------------------- face shapes, the same function Dhira's own were made with, in his metres
KEYS=['BlinkLeft','BlinkRight','EyesWide','MouthOpen','MouthO','Smile','Sad','BrowUp','Angry']
class Lids:
    def __init__(s,face): # the true edge of each open eye, read from the face
        b=bmesh.new();b.from_mesh(face.data);s.R={}
        for k in(1,-1):
            c=E0*[k,1,1];q=np.array([list(v.co) for v in b.verts if v.is_boundary and np.hypot(v.co.x-c[0],v.co.z-c[2])<.040]);u=(q[:,0]-c[0])*k;v=q[:,2]-c[2]-.16*u;a,z=u.argmin(),u.argmax();m=v[a]+(v[z]-v[a])*(u-u[a])/(u[z]-u[a]);e=np.arange(len(u));s.R[k]=[(u[i][np.argsort(u[i])],v[i][np.argsort(u[i])]) for i in((v>m+1e-6)|(e==a)|(e==z),(v<=m+1e-6)|(e==a)|(e==z))]
        b.free()
    def at(s,u,k):return np.interp(u,*s.R[k][0]),np.interp(u,*s.R[k][1])
    def meet(s,u,k):
        (a,v),_=s.R[k];ua,ub,va,vb=a[0],a[-1],v[0],v[-1];m=np.array([(ua+ub)/2]);up,lo=s.at(m,k);D_=lo[0]+.24*(up[0]-lo[0])-(va+vb)/2;x=np.clip((u-ua)/(ub-ua),0,1);return va+(vb-va)*x+D_*(1-np.abs(2*x-1)**2.4)
def shape(name,p,lids):
    q=p.copy();x=p[:,0];ax=np.abs(x);sg=np.where(x>=0,1,-1);y=p[:,1];zl=p[:,2]-HZ;corner=gs(np.hypot(ax-MW,p[:,2]-mz(MW)),.024)*(y<-.03);brow=ss(.024,.042,zl-(E0[2]-HZ)-(ax-E0[0])*.1)*gs(np.maximum(np.abs(zl-.056)-.006,0),.022)*(1-ss(.095,.125,ax))*(y<-.02);inner=1-ss(.02,.062,ax)
    if name=='Smile':q[:,0]+=sg*.0062*corner;q[:,1]+=.005*corner;q[:,2]+=.0085*corner;ch=gs(np.hypot(ax-.068,zl+.040),.026)*(y<-.03);q[:,2]+=.0055*ch;q[:,1]-=.002*ch
    elif name=='Sad':q[:,2]-=.0085*corner;q[:,0]-=sg*.002*corner;q[:,2]+=brow*(.011*inner-.004*(1-inner))
    elif name=='BrowUp':q[:,2]+=.0105*brow
    elif name=='Angry':q[:,2]+=brow*(-.0095*inner+.004*(1-inner));q[:,0]-=sg*.0035*brow*inner;q[:,1]-=.002*brow*inner
    else:
        for s in((1,-1) if name in('Blink','EyesWide') else (1,) if name=='BlinkLeft' else (-1,)):
            c=E0*[s,1,1];u=(p[:,0]-c[0])*s;v=p[:,2]-c[2]-.16*u;up,lo=lids.at(u,s);r=np.linalg.norm(p-c,axis=1);on=(np.abs(u)<.045)&(y<E0[1]+.012)&(np.abs(v)<.06)&(r<.075);hi=v>=(up+lo)/2
            if name=='EyesWide':q[:,2]+=.0052*np.where(hi,1-ss(0,.024,v-up),0)*on*np.clip(1-(u/.035)**2,0,1);continue
            meet=lids.meet(u,s);k=np.where(hi,1-ss(.001,.026,v-up),1-ss(.001,.016,lo-v))*on;nv=v+np.where(hi,meet-.0011-up,meet+.0003-lo)*k;rr=r*(1-k)+np.where(r<ER+.0030,ER+.0024,np.maximum(r,ER+np.where(hi,.0062,.0050)))*k;dz=nv+.16*u;dy=np.sqrt(np.maximum(rr**2-u**2-dz**2,1e-6));mv=k>1e-3;q[mv,2]=c[2]+dz[mv];q[mv,1]=c[1]-dy[mv]
    assert np.isfinite(q).all(),name;return q
# ---------------------------------------------------------------- the one smooth map from Dhira's body to the new one
class Warp:
    def __init__(s,H,P,F):
        s.H,s.P,s.F=H,P,F;g=H/1.46;s.g=g;hh=H/P['heads'];s.kh=kh=hh/(SKULL-1.117);s.top=H-.008*g;s.zp=zp=s.top-(SKULL-PIV[2])*kh;G=g*(1.25 if P['heads']>5 else 1.02);s.fk=fk=1.09*g**.55*P['foot'] if P['heads']>5 else g*1.06*P['foot'];s.hk=hk=(g*1.03 if P['heads']>5 else g)*P['hand']
        an=AN[2]*fk;kn=P['knee']*H;hp=P['hip']*H;sh=P['shoulder']*H;s.Z=curve([0,AN[2],KN[2],HP[2],.76,SH[2],1.03,PIV[2]],[0,an,kn,hp,hp+(sh-hp)*.30,sh,sh+(zp-sh)*.42,zp]);w,c,h,b=P['waist'],P['chest'],P['hips'],P['broad'];dp=P['depth']
        s.gx=curve([.55,.66,.745,.84,.925,.985,1.04,1.12],[G*h*.93,G*h*.95,G*w*1.04,G*(w+c)*.53,G*c*1.13,G*b*1.03,G*b*.94,G*.8*(1+P['neck'])/2]);s.gy=curve([.55,.66,.745,.84,.925,.985,1.04,1.12],[G*h*.98,G*h*1.0*dp,G*w*1.04*dp,G*(w+c)*.53*dp,G*c*1.14*dp,G*c*1.10*dp,G*(c+P['neck'])*.52,G*P['neck']])
        l,a=P['leg'],P['arm'];s.gl=curve([0,.095,.17,.285,.375,.50,.655],[fk,fk*.99,(fk+G*l)*.5,G*l*1.0,G*l*1.02,G*l*1.16,G*l*1.12]);s.ga=curve([0,.18,.5,.86,1.,1.28,1.72,2.],[G*b*.98,G*a*1.18,G*a*1.28,G*a*1.36,G*a*1.24,G*a*1.08,(G*a+hk)*.5,hk])
        s.LU=np.linalg.norm(EL-SH);s.LF=np.linalg.norm(WR-EL);s.DU=(EL-SH)/s.LU;s.DF=(WR-EL)/s.LF;s.DB=nrm(s.DU+s.DF);s.ka=P['arm_len']*(1.10*g if P['heads']>5 else .96*g)
        s.th=0;s.SH1=None;s.SH1=s.torso(SH[None])[0]+[.004*g,0,0];s.EL1=s.SH1+s.DU*s.LU*s.ka;s.WR1=s.EL1+s.DF*s.LF*s.ka*.985;hx=float(s.gx(HP[2]))*HP[0];st=max(.90,min(1.05,h));s.leg0=curve([AN[2],KN[2],HP[2]],[AN[0],KN[0],HP[0]]);s.leg1=curve([AN[2],KN[2],HP[2]],[AN[0]*G*.86*st,KN[0]*G*.93*st,hx]);s.leg0y=curve([AN[2],KN[2],HP[2]],[AN[1],KN[1],HP[1]]);s.leg1y=curve([AN[2],KN[2],HP[2]],[AN[1]*fk,KN[1]*G*.9,HP[1]*G])
        c0=[(0,.06,.70)]+[(0,.15,.665),(.01,.27,.60),(.03,.40,.60),(.06,.50,.70),(.075,.50,.86),(.05,.42,.985),(0,.34,1.),(-.03,.315,.93)];s.t0=even(spl(c0,400));s.f0=frames(s.t0);T=P['tail'] or {};rt=s.torso(np.array([[0,.06,.70]]))[0];kt=G*.98*T.get('length',1);s.tg=G*T.get('girth',1)*.92;pt=T.get('path');s.t1=even(spl(pt,400)) if pt is not None else rt+(s.t0-s.t0[0])*kt;s.f1=frames(s.t1)
        s.stz=hp+(sh-hp)*.10;s.sth=np.radians(P['stoop']);s.HD=np.array(P['head'],float);py=float(s.gy(PIV[2]))*.012+.012*g;s.PV=np.array([0,py,zp])
        m=P['muscle'];ub=lambda t:SH+(EL-SH)*t;fb=lambda t:EL+(WR-EL)*t # pushes: centre, reach, how far, direction (None: away from the bone)
        s.blobs=[(SH+[.018,-.002,-.022],(.044,.050,.050),.0085*m,(1,0,-.25)),(ub(.52)+[0,-.02,0],(.060,.034,.070),.0095*m,(-.1,-1,0)),(ub(.5)+[.0,.02,.0],(.060,.034,.075),.0085*m,(.1,1,0)),(fb(.26),(.060,.050,.070),.0040*m,None),
          (np.array([.056,-.075,.958]),(.05,.04,.036),.013*m,(0,-1,-.05)),(np.array([.105,.03,.90]),(.05,.06,.07),.012*m,(1,.35,0)),(np.array([.05,.03,1.055]),(.045,.04,.03),.014*m,(0,.25,1)),(np.array([.05,.09,.95]),(.05,.04,.07),.009*m,(0,1,0)),
          (np.array([.108,.050,.27]),(.045,.04,.08),.0040*(.4+.6*m),(0.2,1,0)),(np.array([.075,-.055,.53]),(.05,.045,.08),.010*(.3+.7*m),(.15,-1,0)),(np.array([.055,.085,.665]),(.055,.05,.05),.010*(.5+.5*h),(0,1,0)),
          (np.array([0,-.085,.80]),(.085,.05,.075),.030*P['belly'],(0,-1,-.12)),(np.array([.09,-.02,.79]),(.05,.07,.06),.014*P['belly'],(1,0,0)),(np.array([.050,-.078,.945]),(.034,.045,.034),.019*P['bust'],(.12,-1,-.12))]
    # -------- pieces of the body
    def torso(s,p):z=p[:,2];return np.c_[p[:,0]*s.gx(z),(p[:,1]-.004)*s.gy(z)+.006*s.g,s.Z(z)]
    def legs(s,p):x,y,z=p.T;S=np.tanh(x/.016);g=s.gl(z);zz=np.maximum(z,AN[2]);return np.c_[S*s.leg1(zz)+g*(x-S*s.leg0(zz)),s.leg1y(zz)+g*(y-s.leg0y(zz)),np.where(z<AN[2],z*s.fk,s.Z(z))]
    def arm(s,q): # q already on the left side
        r=q-SH;t=r@s.DU;U=s.SH1+s.DU*(t*s.ka)[:,None]+(r-t[:,None]*s.DU)*s.ga(np.clip(t/s.LU,-.2,1.2))[:,None];r=q-EL;t2=r@s.DF;V=s.EL1+s.DF*(t2*s.ka*.985)[:,None]+(r-t2[:,None]*s.DF)*s.ga(1+np.clip(t2/s.LF,-.2,1.05))[:,None];o=mix(U,V,ss(-.035,.035,(q-EL)@s.DB));return mix(o,s.WR1+(q-WR)*s.hk,ss(-.045,.004,(q-WR)@s.DF))
    def tail_at(s,p):
        i=np.zeros(len(p),int);d=np.full(len(p),9.);k=np.nonzero(p[:,1]>.05)[0]
        for a in range(0,len(k),4000):j=k[a:a+4000];D_=((p[j][:,None]-s.t0[None,::4])**2).sum(2);b=D_.argmin(1)*4;lo=np.clip(b[:,None]+np.arange(-4,5),0,400);E_=((p[j][:,None]-s.t0[lo])**2).sum(2);n=E_.argmin(1);i[j]=lo[np.arange(len(j)),n];d[j]=np.sqrt(E_.min(1))
        return i,d
    def tailmask(s,p):i,d=s.tail_at(p);return i,ss(.070,.125,p[:,1])*(1-ss(.055,.075,d))
    def armmask(s,p):x=np.abs(p[:,0]);z=p[:,2];return ss(-.045,.045,(x-SH[0])*.92-(z-SH[2])*.39)*ss(-.10,-.06,x-(SH[0]+(SH[2]-z)*.77))*(z>.42)
    def headmask(s,p):return np.maximum(ss(1.07,1.15,p[:,2]),ss(-.032,-.055,p[:,1])*ss(1.085,1.115,p[:,2]))
    # -------- the face, still in Dhira's metres
    def face(s,p0):
        F=s.F;p=p0.copy();x,y,zl=p[:,0].copy(),p[:,1].copy(),p[:,2]-HZ;ax=np.abs(x);sg=np.sign(x);fr=ss(.02,-.05,y);X,Y,Zl=x.copy(),y.copy(),zl.copy()
        Mz=np.exp(-((x/.066)**2+((zl+.078)/.054)**2)**1.35)*ss(-.02,-.085,y);Y-=F['muzzle']*Mz;X*=1+(F['muzzle_w']-1)*Mz;Zl+=(F['muzzle_h']-1)*(zl+.083)*Mz*.8
        N=np.exp(-((x/.032)**2+((zl+.040)/.021)**2)**1.2)*ss(-.105,-.135,y);X*=1+(F['nose_w']*F['nose']-1)*N;Zl+=(F['nose']-1)*(zl+.040)*N;Y-=.018*(F['nose']-1)*N;br=np.exp(-((x/.016)**2)-((zl+.004)/.032)**2)*fr;Y-=(F['muzzle']*.30+.010*(F['nose']-1))*br
        B=np.exp(-((zl-.050)/.021)**2)*(1-ss(.075,.118,ax))*fr;Y-=F['brow']*B;Zl-=F['brow_low']*B
        Jm=np.exp(-((zl+.088)/.042)**2)*ss(.07,-.01,y)*ss(.015,.05,ax);X*=1+(F['jaw']-1)*Jm;C=ss(-.088,-.128,zl)*ss(.01,-.05,y);Zl-=F['chin']*C;Y-=F['chin_out']*C
        K=np.exp(-((ax-.082)/.034)**2-((zl+.030)/.030)**2)*fr;X*=1+(F['cheek']-1)*K;HO=np.exp(-((ax-.068)/.022)**2-((zl+.068)/.028)**2)*fr;Y+=.012*F['hollow']*HO;X-=sg*.004*F['hollow']*HO
        Zl=np.where(zl<0,Zl+(F['length']-1)*zl*fr,Zl+(F['forehead']-1)*np.maximum(zl-.045,0)*ss(.045,.09,zl));Y+=F['slope']*ss(.045,.135,zl)*ss(.09,-.06,y);X*=F['width'];Y=.018+(Y-.018)*F['depth'];q=np.c_[X,Y,Zl+HZ]
        for k in(1,-1): # eyes and ears keep their round shape: moved and sized as a whole
            c=E0*[k,1,1];t=np.array([k*(E0[0]*F['width']*F['eye_gap']),.018+(E0[1]-.018)*F['depth']+F['eye_in']-F['brow']*.35,E0[2]+F['eye_up']-F['brow_low']*.5]);r=np.hypot(x-c[0],p[:,2]-c[2]);w=ss(.080,.040,r)*ss(0,.017,x*k)*ss(.0,-.045,y);a=np.radians(F['eye_tilt'])*k;d=(p-c)*F['eye'];d=np.c_[d[:,0]*np.cos(a)-d[:,2]*np.sin(a),d[:,1],d[:,0]*np.sin(a)+d[:,2]*np.cos(a)];q=mix(q,t+d,w)
            c=np.array([.128*k,.018,EAR[2]]);e=ss(.118,.140,x*k)*(np.linalg.norm(p-EAR*[k,1,1],axis=1)<.085);t=np.array([.128*k*F['width'],.018,EAR[2]+F['ear_up']]);q=mix(q,t+(p-c)*F['ear'],e)
        return q
    def eye(s,k=1):F=s.F;return np.array([k*(E0[0]*F['width']*F['eye_gap']),.018+(E0[1]-.018)*F['depth']+F['eye_in']-F['brow']*.35,E0[2]+F['eye_up']-F['brow_low']*.5])
    def head(s,p,raw=False):return s.PV+s.HD+((p if raw else s.face(p))-PIV)*s.kh
    # -------- all together
    def warp(s,p,only=None,bend=True):
        """points in Dhira's metres -> places on this body. only='head' treats everything as head (hair that hangs over the neck)"""
        p=np.atleast_2d(np.asarray(p,float))
        if only=='head':q=s.head(p);h=np.ones(len(p))
        else:
            P0=p;b=p.copy();b[:,0]=np.abs(b[:,0]);sg=np.where(p[:,0]<0,-1.,1.);am=s.armmask(b)
            for c,r,a,d in s.blobs:
                if a==0:continue
                w=a*np.exp(-(((b-c)/r)**2).sum(1))
                if d is None: # away from the arm bone
                    o=SH if c[2]>.93 else EL;u=s.DU if c[2]>.93 else s.DF;v=b-o;v=v-(v@u)[:,None]*u;b=b+nrm(v)*w[:,None]
                else:b=b+nrm(np.array(d,float))*w[:,None]
            b[:,0]*=np.where(P0[:,0]<0,-1,1);b=np.where(np.abs(P0[:,:1])<1e-9,b*[0,1,1],b)
            q=mix(s.torso(b),s.legs(b),ss(.745,.575,p[:,2]));m=b*np.c_[sg,np.ones(len(p)),np.ones(len(p))];A=s.arm(m);A[:,0]*=sg;q=mix(q,A,am);i,tm=s.tailmask(p);k=np.nonzero(tm>0)[0]
            if len(k):v=np.einsum('nij,nj->ni',s.f0[i[k]],p[k]-s.t0[i[k]])*s.tg;q[k]=mix(q[k],s.t1[i[k]]+np.einsum('nji,nj->ni',s.f1[i[k]],v),tm[k])
            h=s.headmask(p);k=np.nonzero(h>0)[0]
            if len(k):q[k]=mix(q[k],s.head(p[k]),h[k])
        return s.bend(q,h,am if only!='head' else 0*h,tm if only!='head' else 0*h) if bend and s.sth else q
    def bend(s,q,h,am,tm=0): # stooped back: turns more and more above the waist; the head turns back up
        z=q[:,2];z1=s.SH1[2];th=s.sth;L=z1-s.stz;t=np.clip((z-s.stz)/L,0,1);tl=(q[:,1]>.0)*0;a=th*t*t*(3-2*t)*1.;zz=np.linspace(0,1,41);aa=th*zz*zz*(3-2*zz);cy=-np.r_[0,np.cumsum((np.sin(aa[1:])+np.sin(aa[:-1]))/2)]*L/40;cz=np.r_[0,np.cumsum((np.cos(aa[1:])+np.cos(aa[:-1]))/2)]*L/40;oy=np.interp(t,zz,cy);oz=np.interp(t,zz,cz)+s.stz;over=np.maximum(z-z1,0)
        # arms hang from the shoulder: they follow it without turning
        y=oy+q[:,1]*np.cos(a)-over*np.sin(a);zn=np.where(z>s.stz,oz-(-q[:,1])*0+q[:,1]*np.sin(a)*1.+over*np.cos(a),z);r=np.c_[q[:,0],np.where(z>s.stz,y,q[:,1]),zn]
        if not hasattr(s,'sh2'):
            S=s.SH1;yy=cy[-1]+S[1]*np.cos(th);zz_=cz[-1]+s.stz+S[1]*np.sin(th);s.sh2=np.array([S[0],yy,zz_])-S;pv=s.PV+s.HD;ov=pv[2]-z1;s.pv2=np.array([pv[0],cy[-1]+pv[1]*np.cos(th)-ov*np.sin(th),cz[-1]+s.stz+pv[1]*np.sin(th)+ov*np.cos(th)]);s.pv=pv
        w=am*(1-h);r=mix(r,q+s.sh2,w);b=th*.22;d=q-s.pv;hd=s.pv2+np.c_[d[:,0],d[:,1]*np.cos(b)-d[:,2]*np.sin(b),d[:,1]*np.sin(b)+d[:,2]*np.cos(b)];r=mix(r,hd,h);return mix(r,q,tm*np.ones(len(q)))
    def joints(s):
        w=lambda p,**k:s.warp(np.array(p,float).reshape(-1,3),**k);o=lambda p,**k:w(p,**k)[0].tolist();J={}
        z=[.70,.755,.85,.94,1.03];J['spine']=[o((0,.012,q)) for q in z]+[s.warp(PIV[None],only='head')[0].tolist(),s.warp(np.array([[0,.026,1.40]]),only='head')[0].tolist()];J['CL']=o((.030,.012,1.012));fx=lambda p:(p+(s.sh2 if s.sth else 0)).tolist()
        if s.sth:o((0,0,1.))
        J['SH'],J['EL'],J['WR']=fx(s.SH1),fx(s.EL1),fx(s.WR1);J['HP'],J['KN'],J['AN']=o(HP),o(KN),o(AN);J['ball'],J['toeEnd']=o(J0['ball']),o(J0['toeEnd']);J['aF'],J['aS'],J['pN']=aF.tolist(),aS.tolist(),pN.tolist();hd=lambda p:fx(s.WR1+(np.array(p,float)-WR)*s.hk);J['fingers']=[[hd(p) for p in f] for f in J0['fingers']];J['thumb']=[hd(p) for p in J0['thumb']]
        e=s.headraw(s.eye());J['EYE']=e.tolist();J['ER']=ER*s.F['eye']*s.kh;J['ear']=[s.warp(np.array([q]),only='head')[0].tolist() for q in((.130,.018,EAR[2]),(.205,.035,EAR[2]+.012))];J['tail']=s.t1[np.linspace(0,400,11).astype(int)].tolist();J['tail'][0]=o((0,.06,.70));J['height']=s.H;J['ks']=dict(body=s.g,head=s.kh,hand=s.hk,foot=s.fk);J['neck']=[o((0,.018,1.0)),s.warp(np.array([[0,.022,1.155]]),only='head')[0].tolist()];return J
    def headraw(s,q):q=s.head(np.array(q,float).reshape(-1,3),raw=True);return (s.bend(q,np.ones(len(q)),np.zeros(len(q))) if s.sth else q)[0]
# ---------------------------------------------------------------- fur: real locks for the looks, flat strips for the game
class Fur:
    def __init__(s,name,seed=1):s.name=name;s.r=np.random.default_rng(seed);s.L=[];s.tags=[]
    def add(s,a,b,c,n,w,th,c0,c1,tag='fur',side=0.,seg=7,ns=6):
        """locks from root a over bend b to tip c. n: outward. w, th: half width and thickness. c0, c1: linear colours of root and tip. Numbers may be one for all or one per lock"""
        a=np.atleast_2d(np.asarray(a,float));N=len(a);f=lambda v,k:np.broadcast_to(np.asarray(v,float).reshape((-1,3) if k==3 else (-1,)),(N,3) if k==3 else (N,)).copy()
        if N:s.L.append((a.copy(),f(b,3),f(c,3),nrm(f(n,3)),f(w,1),f(th,1),f(c0,3),f(c1,3),f(side,1),seg,ns));s.tags+=[tag]*N if isinstance(tag,str) else list(tag)
        return s
    def make(s,keep=1.,wide=1.5,rows=(0,.36,.7),mat='Fur',U=1.,light=True):
        """-> H_<name> and L_<name>. keep, wide and rows may be {tag: value}"""
        V=[];F=[];S=[];K=[];o0=0;lv=[];lf=[];lc=[];kd=[];ln=0;at=0;g=lambda d,t:d.get(t,d.get('',1)) if isinstance(d,dict) else d
        for a,b,c,n,w,th,c0,c1,sd,seg,ns in s.L:
            N=len(a);t=np.linspace(0,1,seg+1);sv=nrm(np.cross(c-a,n));Ln=np.linalg.norm(c-a,axis=1);q=lambda t:(a[:,None]*((1-t)**2)[None,:,None]+b[:,None]*(2*t*(1-t))[None,:,None]+c[:,None]*(t*t)[None,:,None])+sv[:,None]*((sd*Ln)[:,None]*(np.sin(t*np.pi*1.5)*t)[None])[:,:,None]
            m=q(t);d=nrm(q(np.minimum(1,t+.02))-q(np.maximum(0,t-.02)));o=nrm(n[:,None]-d*(d*n[:,None]).sum(2,keepdims=True));x=np.cross(d,o);k=np.where(t<.25,.7+.3*ss(0,.25,t),np.maximum(.015,1-np.maximum(0,(t-.25)/.75)**1.55));an=np.arange(ns)/ns*2*np.pi-np.pi/2;up=np.sin(an)>0;sx=np.cos(an);sy=np.sin(an)*np.where(up,.78*(1+.3*np.cos(np.cos(an)*np.pi*2.6)),.5)
            R=m[:,:,None]+x[:,:,None]*(sx[None,None,:]*(w[:,None]*k[None])[:,:,None])[...,None]+o[:,:,None]*(sy[None,None,:]*(th[:,None]*np.sqrt(k)[None])[:,:,None])[...,None]
            M=(seg+1)*ns+2;vv=np.concatenate([R.reshape(N,-1,3),m[:,:1],m[:,-1:]],1);ridge=np.maximum(0,np.sin(an));tt=np.repeat(t,ns);rr=np.tile(ridge,seg+1);u=np.tile(np.arange(ns)/ns,seg+1);g0=np.clip(1-ss(0,.4,tt),0,1);col=c0[:,None]*(1-ss(.0,1,tt))[None,:,None]+c1[:,None]*ss(.0,1,tt)[None,:,None];col=col*(1-.30*g0-.10*(1-rr)*(1-tt)+.10*rr)[None,:,None];col=np.concatenate([col,col[:,:1],col[:,-1:]],1);al=np.r_[.05+.9*u,.5,.5]
            i=np.arange(ns);j=(i+1)%ns;fs=[];ls=[]
            for r in range(seg):fs.append(np.stack([r*ns+i,r*ns+j,(r+1)*ns+j,(r+1)*ns+i],1).ravel());ls+=[4]*ns
            fs.append(np.stack([j,i,np.full(ns,M-2)],1).ravel());fs.append(np.stack([seg*ns+i,seg*ns+j,np.full(ns,M-1)],1).ravel());ls+=[3]*(2*ns);fs=np.concatenate(fs)
            if N and volume(np.concatenate([R[0].reshape(-1,3),m[0,:1],m[0,-1:]]),fs,ls)<0:fs=np.concatenate([q[::-1] for q in np.split(fs,np.cumsum(ls)[:-1])]) # outside out, or the paint rays pass through
            V.append(vv.reshape(-1,3));K.append(np.concatenate([col.reshape(-1,3),np.tile(al,N)[:,None]],1));F.append((fs[None]+np.arange(N)[:,None]*M+o0).ravel());S.append(np.tile(ls,N));o0+=N*M
            pick=s.r.random(N);tg=s.tags[at:at+N];at+=N
            if light:
                yes=np.array([pick[i]<g(keep,tg[i]) for i in range(N)],bool)
                for i_ in np.nonzero(yes)[0]:
                    rw=g(rows,tg[i_]);wd=g(wide,tg[i_]);b_=ln
                    for t_ in rw:
                        h=int(round(t_*seg));e=x[i_,h]*w[i_]*k[h]*wd;tp=o[i_,h]*th[i_]*np.sqrt(k[h])*.9*min(wd,1.5);lv+=[m[i_,h]-e,m[i_,h]+tp,m[i_,h]+e]
                    lv.append(m[i_,-1]);nr=len(rw);ln+=nr*3+1
                    for h in range(nr-1):z=b_+h*3;lf+=[(z,z+1,z+4,z+3),(z+1,z+2,z+5,z+4)]
                    z=b_+(nr-1)*3;lf+=[(z,z+1,z+3),(z+1,z+2,z+3)];kd.append((b_,nr,tg[i_]));lc.append([*(c0[i_]*.86),*(c1[i_]*1.02)])
        hi=raw('H_'+s.name,np.concatenate(V),np.concatenate(F),np.concatenate(S),np.concatenate(K));hi.data.materials.append(material(mat,U))
        lo=strips('L_'+s.name,lv,lf,np.array(lc),kd,at) if light and kd else None;return hi,lo
def volume(v,f,l):
    t=0;a=0
    for n in l:q=v[f[a:a+n]];a+=n;t+=sum(np.dot(q[0],np.cross(q[i],q[i+1])) for i in range(1,n-1))
    return t
def raw(name,V,F,S,K):
    m=D.meshes.new(name);m.vertices.add(len(V));m.vertices.foreach_set('co',np.asarray(V,np.float32).ravel());m.loops.add(len(F));m.loops.foreach_set('vertex_index',np.asarray(F,np.int32));m.polygons.add(len(S));m.polygons.foreach_set('loop_start',np.r_[0,np.cumsum(S)[:-1]].astype(np.int32));m.polygons.foreach_set('loop_total',np.asarray(S,np.int32));m.update(calc_edges=True);m.validate();o=link(D.objects.new(name,m));smooth(o);m.color_attributes.new('Color','FLOAT_COLOR','POINT').data.foreach_set('color',np.asarray(K,np.float32).ravel());return o
def roots(o,n,seed=1,where=None,space=None):
    """n random places on the skin of o, evenly by area, thinned to at least `space` metres apart: points, outward directions, and (face, share) to look up other data"""
    r=np.random.default_rng(seed);m=o.data;m.calc_loop_triangles();T=np.empty(len(m.loop_triangles)*3,int);m.loop_triangles.foreach_get('vertices',T);T=T.reshape(-1,3);p=co(o);nn=normals(o)
    if where is not None:T=T[where(p)[T].all(1)]
    a=np.linalg.norm(np.cross(p[T[:,1]]-p[T[:,0]],p[T[:,2]]-p[T[:,0]]),axis=1);i=r.choice(len(T),n,p=a/a.sum());b=np.sort(r.random((n,2)),1);w=np.c_[b[:,0],b[:,1]-b[:,0],1-b[:,1]];q=(p[T[i]]*w[...,None]).sum(1)
    if space is not None:k=thin(q,space);i,w,q=i[k],w[k],q[k]
    return q,nrm((nn[T[i]]*w[...,None]).sum(1)),(T[i],w)
def thin(q,space): # first come, first served
    sp=np.broadcast_to(np.asarray(space,float),(len(q),));c=float(sp.max());cell={};out=[]
    for i,p in enumerate(q):
        g=(int(p[0]//c),int(p[1]//c),int(p[2]//c));s2=sp[i]**2;ok=True
        for a in(-1,0,1):
            for b in(-1,0,1):
                for d in(-1,0,1):
                    for e in cell.get((g[0]+a,g[1]+b,g[2]+d),()):
                        if (e[0]-p[0])**2+(e[1]-p[1])**2+(e[2]-p[2])**2<s2:ok=False;break
                    if not ok:break
                if not ok:break
            if not ok:break
        if ok:cell.setdefault(g,[]).append(p);out.append(i)
    return np.array(out,int)
def bring(path,names):
    with D.libraries.load(path) as (a,b):b.objects=[n for n in a.objects if n in names]
    r={}
    for o in b.objects:
        n=o.name.split('.')[0];link(o);o.parent=None;o.matrix_world.identity();o.animation_data_clear();[o.modifiers.remove(m) for m in list(o.modifiers)];r[n]=o
    return r
def getcol(o):c=np.empty(len(o.data.vertices)*4);o.data.color_attributes['Color'].data.foreach_get('color',c);return c.reshape(-1,4)
def setcol(o,c):o.data.color_attributes['Color'].data.foreach_set('color',np.clip(c,0,None).astype(np.float32).ravel())
# ---------------------------------------------------------------- lines of age, in Dhira's face: (points x,height; width; depth), left side, mirrored
def wrinkle_lines():
    ring=lambda r,a0,a1,sq=.8:[(.052+r*np.cos(a),.012+sq*r*np.sin(a)) for a in np.radians(np.linspace(a0,a1,14))]
    return [(ring(.047,205,335),.0024,.0016),(ring(.056,212,325),.0026,.0013),(ring(.066,225,300),.0026,.0007),([(.024,-.040),(.036,-.050),(.050,-.064),(.060,-.082),(.063,-.098)],.0040,.0026),([(.070,-.045),(.077,-.062),(.076,-.080)],.0032,.0010),
      ([(.0065,.020),(.0085,.033),(.007,.046)],.0024,.0020),([(.0,.006),(.008,.007),(.013,.011)],.0020,.0015),([(.0,-.002),(.008,-.001),(.012,.002)],.0018,.0012),([(.092,.020),(.100,.028),(.106,.038)],.0022,.0016),([(.093,.012),(.102,.014),(.109,.018)],.0022,.0016),([(.091,.003),(.099,-.002),(.105,-.008)],.0022,.0014),([(0,-.104),(.014,-.1025),(.027,-.100)],.0030,.0016),([(.044,-.098),(.050,-.108),(.048,-.119)],.0028,.0012),([(.018,.060),(.035,.066),(.055,.0685),(.075,.064)],.0024,.0012)]
def segdist(P,L):
    d=np.full(len(P),9.);t=np.zeros(len(P));L=np.array(L);n=len(L)-1
    for i in range(n):e=L[i+1]-L[i];w=P-L[i];h=np.clip((w@e)/(e@e),0,1);q=np.linalg.norm(w-h[:,None]*e,axis=1);k=q<d;d=np.where(k,q,d);t=np.where(k,(i+h)/n,t)
    return d,t
def wrinkles(p): # depth at each point, 0 to about .0026
    q=np.c_[np.abs(p[:,0]),p[:,2]-HZ];out=np.zeros(len(p));k=np.nonzero((p[:,1]<-.03)&(bare(p)<.004))[0]
    for L,w,dp in wrinkle_lines():d,t=segdist(q[k],L);out[k]=np.maximum(out[k],dp*np.exp(-(d/w)**2)*np.minimum(1,np.minimum(t+.15,1.15-t)*3))
    return out
# ---------------------------------------------------------------- colours
def lidopen(ax,z):u=ax-E0[0];v=z-E0[2]-u*.16;q=1-(u/np.where(u>0,.0352,.0342))**2;up=.0205*np.maximum(q,1e-6)**.6*(1+u*3.2);return np.where(q<0,np.hypot(np.maximum(0,np.abs(u)-.0335),np.maximum(0,np.abs(v)-.004))+.0015,np.maximum(v-up,-.0175*np.maximum(q,1e-6)**.8-v))
def head_colour(p,C,F,wr,ear):
    ax=np.abs(p[:,0]);y=p[:,1];z=p[:,2];zl=z-HZ;m=bare(p)+F['fur_line']*(1-.55*np.exp(-((ax/.05)**2+((zl+.08)/.05)**2)));n=len(p);full=lambda c:np.broadcast_to(c,(n,3)).copy()
    f=mix(full(C['coat']),C['dark'],ss(-.01,.12,y)*.65+ss(.08,.16,zl)*.3);a=np.arctan2(zl+.02,p[:,0]);f=mix(f,C['light'],np.clip(noise(a*16+3,(np.hypot(p[:,0],zl)+y)*17,2)*.6,0,.35));f=mix(f,C['ruff'],ss(.035,.0,m)*ss(.03,-.06,zl)*.8);f=mix(f,C['dark'],ss(.012,.002,m)*ss(.04,.07,zl)*.4);f*=(.66+.22*noise(a*40,(np.hypot(p[:,0],zl)+y)*14,7))[:,None]
    s=mix(full(C['face']),C['blush'],.45*np.exp(-((ax-.078)**2+(zl+.043)**2)/.0005));s=mix(s,C['muzzle'],.85*ss(.078,.048,np.hypot(ax,(zl+.088)*1.2))*ss(-.026,-.055,zl));s=mix(s,C['muzzle'],.12*np.exp(-((ax-.05)/.03)**2-((zl-.052)/.014)**2));s=mix(s,mix(C['blush'][None],C['lip'],[.5])[0]*.92,.70*ss(.027,.012,np.hypot(ax*.85,(zl+.0425)*1.45)))
    nos=np.sqrt(((ax-.0115)/.0062)**2+((zl+.0486)/.0042)**2);s=mix(s,C['line']*1.6,.85*ss(1.35,.75,nos)*(y<-.13));dz=z-mz(ax)*1.;me=1-ss(MW*.8,MW*1.05,ax);k=(y<-.09);s=mix(s,C['lip'],.55*me*ss(.0125,.005,np.abs(dz+.0005))*k);s=mix(s,C['line']*1.4,.85*me*np.exp(-((dz/.0022)**2))*k)
    lo=lidopen(ax,z);up=z>E0[2]+(ax-E0[0])*.16;s=mix(s,np.where(up[:,None],C['line'],C['dark']),np.where(up,.95,.45)*ss(.041,.036,np.abs(ax-E0[0]))*ss(-.036,-.024,ax-E0[0])*ss(np.where(up,.0062,.004),.002,lo)*((y<-.05)&(lo<.0075)));s=mix(s,C['blush']*.8,.28*np.exp(-(((np.hypot(ax-E0[0],zl-.012)-.043)/.007)**2)));s*=(1+.10*noise(p[:,0]*42,y*42,z*42)+.06*noise(p[:,0]*110,y*110,z*110))[:,None];s=mix(s,C['dark']*.55+s*.35,np.clip(wr/.0026,0,1)*.62)
    c=mix(s,f,ss(-.004,.004,m));e=ear;c=np.where((e>0)[:,None],np.where((e>1)[:,None],mix(full(C['ear']),C['blush'],[.30]),mix(full(C['coat']),C['dark'],[.35])),c);return c
def unmix(c,old,new): # colours that were blends of three known ones -> the same blends of new ones
    w=np.clip(c@np.linalg.inv(np.array(old)),0,None);w/=w.sum(1)[:,None]+1e-9;return w@np.array(new)
# ---------------------------------------------------------------- the call
last=None
def vanara(name,height_m,kind='man',proportions={},face={},fur={},detail='hero',work=None):
    global last
    P={**KIND['man']['p'],**KIND[kind]['p'],**proportions};F={**KIND['man']['f'],**KIND[kind]['f'],**face};FU=dict(length=1.,size=1.,density=1.,skip=None,amount=1.,keep=None)
    for d,ok in((proportions,P),(face,F)):
        for k in d:assert k in KIND['man']['p' if ok is P else 'f'],'vanara() does not know '+k
    C_=dict(PAL)
    for k,v in fur.items():
        if k in FU:FU[k]=v
        else:assert k in PAL,'vanara() does not know the fur colour '+k;C_[k]=v
    C_['crown']=C_['crown'] or C_['coat'];C_['ruff']=C_['ruff'] or C_['light'];C_['tip']=C_['tip'] or C_['dark'];C_['ear']=C_['ear'] or C_['face'];C={k:hexc(v) for k,v in C_.items()};hero=detail=='hero'
    s=last=vanara.last=Warp(height_m,P,F);s.C=C;s.name=name;U=height_m/1.45;log('vanara',name,kind,detail,'head %.3f'%(s.kh),'body %.3f'%s.g)
    lo=bring(ART+'/kit/base/vanara_light.blend',['L_Face','L_Scalp','L_Ears','L_Eyes','L_Mouth','L_Hands','L_Feet','L_FaceFur','L_Hair']);hi=bring(ART+'/dhira/Dhira_sculpt.blend',['Body','Hands','Feet','Head','Hair'])
    for n,o in lo.items():
        o.name=o.data.name=n;[o.data.uv_layers.remove(u) for u in list(o.data.uv_layers)]
    for n,o in hi.items():
        o.name=o.data.name='H_'+n
        for m in list(o.data.materials):o.data.materials.clear()
        o.data.materials.append(material('Fur' if n in('Body','Hair') else 'Skin',U))
    for k,v in(('Fur',.84),('Skin',.56)): # dry fur, no wet shine
        q=next(n for n in material(k,U).node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Roughness'].default_value=v
    lids=Lids(lo['L_Face']);rest=F['rest'];blink=rest.get('Blink',0.)
    def settle(p): # the resting mood, in Dhira's metres
        d=np.zeros_like(p)
        for k,v in rest.items():d+=(shape(k,p,lids)-p)*v
        return p+d
    # ---- face parts with their face shapes
    for n in('L_Face','L_Scalp','L_Mouth','L_FaceFur'):
        o=lo[n];kb=o.data.shape_keys.key_blocks;g=lambda k:(lambda a:(kb[k].data.foreach_get('co',a),a.reshape(-1,3))[1])(np.empty(len(o.data.vertices)*3));base=g('Basis')
        if n=='L_FaceFur':sh={};kd=[(a,r,t) for a,r,t in json.loads(o['locks'])['kind']]
        def rs(p):
            if n=='L_Mouth':return p
            if n!='L_FaceFur':return settle(p)
            q=p.copy();R=np.array([p[a:a+3].mean(0) for a,r,t in kd]);dv=settle(R)-R
            for (a,r,t),v in zip(kd,dv):q[a:a+r*3+1]+=v
            return q
        r0=rs(base);only='head';out=s.warp(r0,only);keys={}
        for k in KEYS:
            dl=g(k)-base
            if k.startswith('Blink'):dl=dl+(base-r0)*(np.abs(dl).sum(1)>1e-6)[:,None]*min(1,blink*2.5)*0+dl*(-blink)
            keys[k]=s.warp(r0+dl,only)
        kb['Basis'].data.foreach_set('co',out.ravel());put(o,out);[kb[k].data.foreach_set('co',v.ravel()) for k,v in keys.items()];o.data.update()
    # ---- plain light parts
    put(lo['L_Ears'],s.warp(co(lo['L_Ears']),'head'))
    for n in('L_Hands','L_Feet'):put(lo[n],s.warp(slim(co(lo[n])) if n=='L_Hands' else co(lo[n])))
    # ---- detailed head: resting mood, age lines, new shape, new colours
    o=hi['Head'];p=co(o);old=getcol(o);ax=np.abs(p[:,0]);isear=(ax>.118)&(np.linalg.norm((np.c_[ax,p[:,1:]]-EAR),axis=1)<.075);kind_=np.zeros(len(p));k=np.nonzero(isear)[0];inn=hexc('#d9986a')*.55+hexc('#c4634a')*.45;kind_[k]=np.where(np.abs(old[k,:3]-inn).sum(1)<.02,2,np.where(np.abs(old[k,:3]-(hexc('#a4622c')*.65+hexc('#643516')*.35)).sum(1)<.02,1,0))
    wr=wrinkles(p)*min(1.6,F['wrinkles']) if F['wrinkles'] else np.zeros(len(p));setcol(o,np.c_[head_colour(p,C,F,wr,kind_),old[:,3]]);nn=normals(o);p2=settle(p)-nn*wr[:,None]*1.7;put(o,s.warp(p2,'head'));velvet(s,o,p,C,F)
    # ---- hands, feet
    od=[hexc(q) for q in('#643516','#c98a68','#c4634a')];nail=hexc('#5a3a2a')
    for n in('Hands','Feet'):
        o=hi[n];c=getcol(o);isn=np.abs(c[:,:3]-nail).sum(1)<.004;v=unmix(c[:,:3],od,[C['dark'],C['palm'],C['blush']]);v[isn]=C['nail'];setcol(o,np.c_[v,c[:,3]]);put(o,s.warp(slim(co(o)) if n=='Hands' else co(o)))
    # ---- eyes: true balls again, so they can turn
    J=s.joints();e=np.array(J['EYE']);er=J['ER'];L=lo['L_Eyes'];kb=L.data.shape_keys;L.shape_key_clear() if kb else None;q=co(L);out=np.zeros_like(q)
    for k in(1,-1):on=q[:,0]*k>0;out[on]=(q[on]-E0*[k,1,1])*er/ER+e*[k,1,1]
    put(L,out);L.shape_key_add(name='Basis');[L.shape_key_add(name=k,from_mix=False) for k in KEYS];L.data.uv_layers.new(name='UVMap');v0=[];nk=20
    r=(q-np.where(q[:,:1]>0,E0,E0*[-1,1,1]));t=np.arctan2(np.hypot(r[:,0],r[:,2]),-r[:,1]);a=np.arctan2(r[:,2],r[:,0]);uv=np.c_[.5+t/1.9*.5*np.cos(a),.5+t/1.9*.5*np.sin(a)];lv=np.array([l.vertex_index for l in L.data.loops]);L.data.uv_layers.active.data.foreach_set('uv',uv[lv].ravel());L['keep_uv']=1
    eyes(e,er,C,U)
    # ---- hair of the head: Dhira's side coat, ruff and brows with new colours; his crown only if asked for
    head_hair(s,hi['Hair'],lo['L_Hair'],lo['L_FaceFur'],C,F,FU,settle,hero)
    body(s,hi['Body'],C,P,FU,U,hero,J)
    if not hero:
        for n,k in(('L_Hands',.42),('L_Feet',.42),('L_Ears',.40)):mod(lo[n],'DECIMATE',ratio=k)
        act(lo['L_Scalp']);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.decimate(ratio=.45);bpy.ops.object.mode_set(mode='OBJECT')
    for n,src,ray,uv,k in(('L_Body',['H_Body','H_Fur'],(.028*U,.062*U),.85,{}),('L_Hands',['H_Hands'],None,1.35,{}),('L_Feet',['H_Feet'],None,1.1,{}),('L_Scalp',['H_Head','H_Hair','H_Velvet']+(['H_Top'] if 'H_Top' in D.objects else []),(.02,.045),.75,{}),('L_Ears',['H_Head'],None,1.1,{}),('L_Face',['H_Head','H_Velvet'],(.006,.016),2.3,dict(front=True)),('L_Eyes',['H_Eyes'],(.003,.008),1.4,{})):tag(D.objects[n],src,ray,uv,**k)
    for n in('L_Face','L_Mouth'):
        if D.objects[n].get('swatches'):D.objects[n]['swatches']=json.dumps([[*hexc('#5a201c'),.6],[*hexc('#6a2622'),.6],[*hexc('#e2d3b4'),.35],[*hexc('#b0564e'),.5],[*(C['lip']*.8),.55]])
    if work:
        json.dump(J,open(work+'/joints.json','w'));q=join([dup(s.body,'clay_'),dup(D.objects['H_Head'],'clay_h',500)],'clay_');voxel(q,.0095*s.g,soften=3);clay(work,q,J);D.objects.remove(q,do_unlink=True)
    return J
def eyes(e,er,C,U):
    n,m=56,40;V=[];K=[];F=[];S=[]
    for k in(1,-1):
        b=len(V)*0+sum(len(v) for v in V);u=np.arange(n)/n*2*np.pi;t=np.arange(m+1)/m*np.pi;T,A=np.meshgrid(t,u,indexing='ij');T,A=T.ravel(),A.ravel();r=er*(1+.044*np.exp(-((T/.55)**4)));V.append(e*[k,1,1]+np.c_[np.sin(T)*np.cos(A)*r,-np.cos(T)*r,np.sin(T)*np.sin(A)*r])
        IR,PU=.57,.26;q=np.clip((T-PU)/(IR-PU),0,1);c=mix(np.broadcast_to(C['iris_in'],(len(T),3)),C['iris'],ss(0,.75,q)*(.80+.14*np.sin(A*23)+.08*np.sin(A*41+2)));c=mix(c,np.minimum(C['iris']*1.7+.03,1),.55*ss(0,-1,np.sin(A))*ss(.1,.5,q));c=mix(c,C['line'],ss(.78,1,q)*.9);w=mix(np.broadcast_to(C['white'],(len(T),3)),hexc('#cfa58c'),ss(.7,1.35,T));c=np.where((T<IR)[:,None],c,w);c=np.where((T<PU)[:,None],hexc('#0b0604'),c);K.append(np.c_[c,np.zeros(len(c))])
        i=np.arange(n);j=(i+1)%n;F+=[(np.stack([r*n+i,r*n+j,(r+1)*n+j,(r+1)*n+i],1)+b).ravel() for r in range(m)];S+=[4]*(n*m)
    o=raw('H_Eyes',np.concatenate(V),np.concatenate(F),S,np.concatenate(K));o.data.materials.append(material('Eye',U));f=normals(o);v=co(o);c=np.where(v[:,:1]>0,e,e*[-1,1,1])
    if ((v-c)*f).sum()<0:o.data.flip_normals()
# ---- hair of the head
SIZES={182:(12,14),102:(10,9),58:(8,6),38:(6,5),44:(6,6)};TAGOF={182:'crown',58:'brow',102:'ruff',38:'ear',44:'coat'}
def head_hair(s,H,L,FFur,C,F,FU,settle,hero):
    p=co(H);c=getcol(H);lab,cnt=pieces(H);first=np.full(len(cnt),-1);o_=np.arange(len(p))[::-1];first[lab[o_]]=o_;R0=np.array([p[a:a+SIZES[int(k)][0]].mean(0) for a,k in zip(first,cnt)]);rnd=np.random.default_rng(4);j=rnd.uniform(-1,1,len(cnt));ax=np.abs(R0[:,0]);zl=R0[:,2]-HZ;y=R0[:,1];full=lambda q:np.broadcast_to(q,(len(cnt),3)).copy();back=ss(-.02,.09,y);top=ss(.06,.12,zl)
    base=mix(full(C['coat']),C['dark'],.45*back);base=mix(base,C['crown'],.75*top);m=bare(R0);rim=ss(.05,.004,m);base=mix(base,C['ruff'],.75*rim*ss(.035,-.05,zl));isr=cnt==102;base=np.where(isr[:,None],mix(full(C['ruff']),C['light'],np.clip(.35+.3*j,0,1)),base);base=np.where((cnt==58)[:,None],C['brow'],base);base=np.where((cnt==38)[:,None]&(m>.02)[:,None],mix(full(C['ruff']),C['coat'],[.35]),base)
    base=mix(base,np.where((j>0)[:,None],C['light'],C['dark']*.7),np.abs(j)*.22*(cnt!=58));tip=mix(base,C['light'],.34*(cnt!=58));t=np.zeros(len(p));rid=np.zeros(len(p))
    for k in np.unique(cnt):
        ns,sg=SIZES[int(k)];tt=np.r_[np.repeat(np.arange(sg+1)/sg,ns),0,1];ii=np.nonzero(cnt==k)[0]
        for i in ii:t[first[i]:first[i]+k]=tt
    col=base[lab]*(1-ss(.1,1,t))[:,None]+tip[lab]*ss(.1,1,t)[:,None];col*=(1-.34*(1-ss(0,.4,t)))[:,None];setcol(H,np.c_[col,c[:,3]])
    if F['brows']!=1 and F['brows']>0: # thicker or thinner brows
        for i in np.nonzero(cnt==58)[0]:a=first[i];q=p[a:a+58];p[a:a+58]=R0[i]+(q-R0[i])*(.55+.45*F['brows'])
    mv=settle(R0)-R0;W1=s.warp(p+mv[lab],'head');put(H,W1);kill=np.zeros(len(cnt),bool)
    if not F['crown']:kill|=cnt==182
    if not F['brows']:kill|=cnt==58
    s.scalp_roots=None
    if kill.any():cut(H,kill[lab])
    if F['top'] and not F['crown']:top_hair(s,C,F,FU,hero)
    # light strips of the same locks: put in place, drop those without a lock, recolour
    for o in(L,FFur):
        d=json.loads(o['locks']);kd=d['kind'];q=co(o)
        if o is L:q=s.warp(q,'head')
        rt0=np.array([co(o)[a:a+3].mean(0) if o is L else (0,0,0) for a,r,t_ in kd]);keep=[];col=[]
        tg=[t_ for a,r,t_ in kd];K_=len(kd);u=rnd.random(K_);jj=rnd.uniform(-1,1,K_)
        P0=dhira_roots(o.name)
        for i,(a,r,t_) in enumerate(kd):
            if t_=='crown' and not F['crown'] or t_=='brow' and not F['brows'] or (t_ not in('brow','crown') and u[i]>((.62 if t_=='coat' else .85) if hero else .28)):keep.append(False);col.append([0]*6);continue
            z=P0[i];b=1.*ss(-.02,.09,z[1]);tp=ss(.06,.12,z[2]-HZ);v=C['coat']+(C['dark']-C['coat'])*.45*b;v=v+(C['crown']-v)*.75*tp;mm=float(bare(z[None])[0]);v=v+(C['ruff']-v)*.75*ss(.05,.004,mm)*ss(.035,-.05,z[2]-HZ)
            if t_=='ruff':v=C['ruff']+(C['light']-C['ruff'])*np.clip(.35+.3*jj[i],0,1)
            if t_=='ear':v=C['ruff']*.65+C['coat']*.35
            if t_=='brow':v=C['brow']
            else:v=v+((C['light'] if jj[i]>0 else C['dark']*.7)-v)*abs(jj[i])*.22
            keep.append(True);tq=v if t_=='brow' else v+(C['light']-v)*.34;col.append([*(v*.80),*tq])
        if o is L:put(o,q)
        if not all(keep):
            kl=np.zeros(len(o.data.vertices),bool);nk=[];at=0;nc=[]
            for (a,r,t_),k,cc in zip(kd,keep,col):
                n=r*3+1
                if k:nk.append((at,r,t_));at+=n;nc.append(cc)
                else:kl[a:a+n]=True
            if nk:cut(o,kl)
            kd,col=nk,nc
        if not kd:D.objects.remove(o,do_unlink=True);continue
        d['kind']=kd;d['col']=np.asarray(col).round(5).tolist();o['locks']=json.dumps(d);assert len(o.data.vertices)==sum(r*3+1 for a,r,t in kd)
def velvet(s,o,p,C,F): # short fine fur that fades into the bare face, only on the detailed head
    q,nn,(T,w)=roots(o,60000,11,lambda v:(p[:,1]<-.012)&(p[:,2]>HZ-.150)&(p[:,2]<HZ+.085)&(np.abs(p[:,0])<.121));k=(p[T]*w[...,None]).sum(1);col=(getcol(o)[:,:3][T]*w[...,None]).sum(1);ax=np.abs(k[:,0]);zl=k[:,2]-HZ;m=bare(k)+F['fur_line'];r=np.random.default_rng(12);ok=(m<.014)&(m>-.034)&(r.random(len(q))<ss(-.036,-.004,m)+.03)&(lidopen(ax,k[:,2])>.010)&(np.hypot(ax,(zl+.080)*1.15)>.056)&(np.hypot(ax,(zl-.0)*.45)>.024)
    q,nn,k,col,ax,zl,m=[v[ok] for v in(q,nn,k,col,ax,zl,m)];i=thin(q,.0031*s.kh);q,nn,k,col,ax,zl,m=[v[i] for v in(q,nn,k,col,ax,zl,m)];n=len(q);sg=np.where(k[:,0]<0,-1.,1.);up=ss(.02,.05,zl);d=np.c_[sg*(.65+.3*ss(.03,.08,ax)),np.full(n,.45),-.75+1.5*up];d=nrm(d-nn*(d*nn).sum(1)[:,None]);d=nrm(d+np.cross(d,nn)*r.uniform(-.35,.35,n)[:,None]);u=ss(-.034,.0,m)
    l=(.0075+.0100*u)*s.kh*r.uniform(.8,1.25,n);fc=np.broadcast_to(C['coat'],(n,3))*1.;fc=mix(fc,C['ruff'],.75*ss(.035,-.05,zl));fc=mix(fc,C['light'],r.uniform(0,.3,n));c=mix(col,fc,.25+.75*u);A=q-nn*.0006;f=Fur('Velvet',13);f.add(A,A+d*(l*.5)[:,None]+nn*(l*.16)[:,None],A+d*l[:,None]+nn*(l*.05)[:,None],nn,(.0009+.0006*u)*s.kh,.0009*s.kh,c*.85,mix(c,C['light'],.25*u),'v',side=r.uniform(-.1,.1,n),seg=4);f.make(light=False,U=s.H/1.45)
def top_hair(s,C,F,FU,hero):
    U=s.kh/1.0;hd=D.objects['H_Head'];q,nn,_=roots(hd,9000,6,lambda p:p[:,2]>s.PV[2]+s.HD[2]+.150*s.kh if not s.sth else p[:,2]>s.pv2[2]+.15*s.kh);c0=(s.pv2 if s.sth else s.PV+s.HD)+np.array([0,-.008,(HZ+.03-PIV[2])])*s.kh;d=(q-c0)/s.kh;el=np.arctan2(d[:,2],-d[:,1]);bk=ss(.9,2.6,el) # 0 over the brow, 1 at the back
    ok=(d[:,2]>.045)&(np.abs(d[:,0])<.115)&(d[:,2]-.55*np.maximum(0,-d[:,1]-.02)>.026);q,nn,d,bk=q[ok],nn[ok],d[ok],bk[ok];k=thin(q,.0088*U);q,nn,d,bk=q[k],nn[k],d[k],bk[k];n=len(q);r=np.random.default_rng(9);x=d[:,0]/.12
    sw=np.c_[x*(.35+.9*(1-F['top_back']))+r.uniform(-.16,.16,n),np.full(n,1.*F['top_back']+.15),.15-.95*bk-.35*x*x-.4*(1-F['top_back'])*np.abs(x)];sw=nrm(sw-nn*(sw*nn).sum(1)[:,None]);l=F['top']*(1-.45*x*x)*(1-.25*bk)*r.uniform(.7,1.25,n);lf=F['top_lift']*(1-.55*bk)*(1-.4*x*x)*r.uniform(.7,1.3,n);A=q-nn*.003*U;j=r.uniform(-1,1,n);c=mix(np.broadcast_to(C['crown'],(n,3)),np.where((j>0)[:,None],C['light'],C['dark']*.7),np.abs(j)*.25)
    f=Fur('Top',6);f.add(A,A+nn*(l*lf*1.1)[:,None]+sw*(l*.5)[:,None],A+nn*(l*lf*.6)[:,None]+sw*l[:,None],nn,r.uniform(.0034,.0058,n)*U,.0030*U,c,mix(c,C['light'],[.32]*n),'top',side=r.uniform(-.13,.13,n),seg=9,ns=8);f.make(.42 if hero else .26,1.45 if hero else 1.8,(0,.34,.68) if hero else (0,.5),U=s.H/1.45)
_roots={}
def dhira_roots(n): # roots of the base strips, before any warp
    if n not in _roots:o=bring(ART+'/kit/base/vanara_light.blend',[n]);o=list(o.values())[0];p=co(o);_roots[n]=np.array([p[a:a+3].mean(0) for a,r,t in json.loads(o['locks'])['kind']]);D.objects.remove(o,do_unlink=True)
    return _roots[n]
def slim(p): # the top of the hand slips under the fur of the forearm
    m=np.where(p[:,:1]<0,-1,1)*np.array([1.,0,0])+[0,1,1];q=p*m;t=(q-WR)@nrm(WR-EL);ax=WR+t[:,None]*nrm(WR-EL);return (ax+(q-ax)*(1-.30*ss(-.012,-.050,t))[:,None])*m
# ---- body skin, neck, body fur
def relax(o,share,rounds): # smooth a zone: share(points) 0..1
    n=len(o.data.vertices);e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);p=co(o);w=np.clip(share(p),0,1);k=np.nonzero(w>.01)[0];on=np.zeros(n,bool);on[k]=1;e=e[on[e].any(1)];cnt=np.bincount(e.ravel(),minlength=n)
    for _ in range(rounds):
        a=np.stack([np.bincount(e[:,0],p[e[:,1],i],n)+np.bincount(e[:,1],p[e[:,0],i],n) for i in range(3)],1);p[k]+=(a[k]/np.maximum(cnt[k],1)[:,None]-p[k])*(w[k]*.7)[:,None]
    put(o,p)
def body(s,H,C,P,FU,U,hero,J):
    relax(H,lambda p:np.maximum(np.exp(-((p[:,2]-.745)/.042)**2),.9*np.exp(-((p[:,2]-.315)/.030)**2))*(p[:,1]<.105)*(np.abs(p[:,0])<.2),220)
    p=co(H);x=np.abs(p[:,0]);y,z=p[:,1],p[:,2];am=s.armmask(np.c_[x,p[:,1:]]);ti,tm=s.tailmask(p);tt=ti/400;t2=np.clip((EL[2]-z)/(EL[2]-WR[2]),0,1.2)
    def tone(p,x,am,tm,tt,t2):
        y,z=p[:,1],p[:,2];n=len(p);c=np.broadcast_to(C['coat'],(n,3)).copy();c=mix(c,C['dark'],ss(-.01,.08,y)*.55*(1-am));fr=ss(.02,-.05,y)*ss(.098,.040,x+.030*noise(p[:,0]*19,y*19+3,z*13)+.10*np.maximum(0,z-.93))*ss(.52,.70,z)*(1-am)*(1-tm);c=mix(c,C['belly'],.88*fr);c0=EL+(WR-EL)*np.clip(t2,0,1)[:,None];inn=ss(.0,.03,(c0[:,0]-x)*.75+(c0[:,2]-z)*.4)*am;c=mix(c,C['belly'],.30*inn);c=mix(c,C['dark'],.45*am*ss(.55,1.05,t2)+.35*ss(.30,.16,z)*(am<.5));c=mix(c,C['dark'],tm*.30*tt);c=mix(c,C['tip'],tm*ss(.82,.95,tt));return c,fr
    c,fr=tone(p,x,am,tm,tt,t2);old=getcol(H);lum=np.clip(old[:,:3].sum(1)/np.maximum(old[:,:3].sum(1).mean(),1e-6),.5,1.3);setcol(H,np.c_[c*(.80+.22*(lum-.7))[:,None],old[:,3]]);W1=s.warp(p);put(H,W1)
    # smooth skin over body and neck: the base for fur, clothes and the light body
    a,b=[np.array(v) for v in J['neck']];nk=np.linspace(0,1,9);rad=.052*s.kh*(.62+.62*P['neck']);R=[(a+(b-a)*t+[0,.006*s.g*(1-t),0],rad*(1.42-.52*ss(0,.55,t)+.04*t)) for t in nk];N=lathe('neck',R,28);S_=dup(H,'skin',400);q=join([S_,N],'skin');voxel(q,.0085*s.g if hero else .010*s.g,soften=9,factor=.55);s.body=q;q.name=q.data.name='skin_'+s.name
    L=dup(q,'L_Body');inflate(L,.004*s.g);quad(L,2500 if hero else 950)
    # keep the detailed skin outside the smooth one everywhere, and close the neck there too
    hn=lathe('H_Neck',R,64);mod(hn,'SUBSURF',levels=2);paint(hn,lambda p,n:np.broadcast_to(C['coat']*.45,(len(p),3)));hn.data.materials.append(material('Fur',U));join([H,hn],'H_Body')
    # fur coat, rooted on the smooth skin; every place knows where it was on Dhira
    sp=.0098*U*FU['size']/FU['density']**.5;q,nn,_=roots(s.body,int(75000/FU['size']**2*FU['density']),3);from mathutils.kdtree import KDTree
    hp=co(H)[:len(p)];st=2;kd=KDTree(len(hp[::st]));[kd.insert(v,i) for i,v in enumerate(hp[::st])];kd.balance();near=np.array([kd.find(v)[1:] for v in q]);idx=near[:,0].astype(int)*st;o=p[idx].copy();dist=near[:,1]
    neck=(q[:,2]>s.SH1[2]+.02*s.g)&(np.hypot(q[:,0],q[:,1]-a[1])<rad*1.7) if not s.sth else (dist>.02*s.g);x=np.abs(o[:,0]);am=s.armmask(np.c_[x,o[:,1:]]);ti,tm=s.tailmask(o);tt=ti/400;t2=(EL[2]-o[:,2])/(EL[2]-WR[2]);z=o[:,2]
    ok=~((am>.5)&(t2>.93))&(z>.105);inhead=(q[:,2]>J['neck'][1][2]-.02*s.g)&(np.abs(q[:,0])<.2)&(q[:,1]<J['neck'][1][1]+.17*s.g)&(tm<.5);ok&=~inhead
    if FU['skip'] is not None:ok&=~np.asarray(FU['skip'](q),bool)
    i=np.nonzero(ok)[0];i=i[thin(q[i],np.where(tm[i]>.5,sp*.85,sp))];q,nn,o,x,am,tm,tt,t2,neck=[v[i] for v in(q,nn,o,x,am,tm,tt,t2,neck)];y,z=o[:,1],o[:,2];sg=np.where(o[:,0]<0,-1.,1.);r=np.random.default_rng(8);n=len(q)
    c,fr=tone(o,x,am,tm,tt,t2);d=np.c_[sg*(.35-.25*fr),np.full(n,.10),-np.ones(n)];d=np.where((am>.5)[:,None],np.where((z>EL[2])[:,None],s.DU,s.DF)*np.c_[sg,np.ones(n),np.ones(n)]+[0,.12,0],d);d=np.where((tm>.4)[:,None],s.f1[np.clip((tt*400).astype(int),0,400),2],d);d=np.where((z<.45)[:,None],np.array([0,.10,-1.]),d)
    ruff=fr*ss(.89,.95,z)*ss(1.02,.98,z);ln=.040+.014*ruff-.012*(fr>.6)*(ruff<.3)+.012*tm*tt;ln=np.where(z<.17,ln*.62,ln);ln=np.where((am>.5)&(t2>.75),ln*.7,ln);ln=np.where(neck,.050,ln)*U*.95*FU['length']*FU['size']**.5*r.uniform(.8,1.25,n);w=(.0033+.0010*ruff)*U*FU['size']*r.uniform(.8,1.25,n);lift=np.where(tm>.5,.17,.13+.07*ruff)*r.uniform(.7,1.35,n);lift=np.where((fr>.6)&(ruff<.3),lift*.6,lift)
    d=nrm(d-nn*(d*nn).sum(1)[:,None]);d=nrm(d+np.cross(d,nn)*r.uniform(-.3,.3,n)[:,None]);A=q-nn*.0015*U;B=A+d*(ln*.5)[:,None]+nn*(ln*lift*1.25+.002)[:,None];E=A+d*ln[:,None]+nn*(ln*lift*.75)[:,None];j=r.uniform(-1,1,n);c=mix(c,np.where((j>0)[:,None],C['light'],C['dark']*.7),np.abs(j)*.20);c1=mix(c,mix(np.broadcast_to(C['light'],(n,3)),C['belly'],.7*fr),.36*(1-tm*ss(.8,.95,tt)))
    tagv=np.where(tm>.5,'tail',np.where(am>.5,'arm',np.where(neck,'neck',np.where(z<.45,'shin',np.where(ruff>.35,'chest','torso')))));f=Fur('Fur',5);f.add(q-nn*.0015*U,B,E,nn,w,w*.6,c,c1,list(tagv),side=r.uniform(-.12,.12,n),seg=6)
    # end of the tail, shoulders and forearms: longer
    T=s.t1;FR=s.f1;m=170 if hero else 110;h=r.random(m);iu=(400*(.90+.10*h)).astype(int);an=np.arange(m)*2.39996;out=FR[iu,0]*np.cos(an)[:,None]+FR[iu,1]*np.sin(an)[:,None];rt=T[iu]+out*(.013*s.tg*(1.15-.8*h))[:,None];l=r.uniform(.075,.115,m)*U*FU['length'];dv=FR[iu,2];fl=(.32-.24*h);tc=mix(np.broadcast_to(C['coat'],(m,3)),C['tip'],.55+.45*h);f.add(rt,rt+dv*(l*.45)[:,None]+out*(l*fl*1.35)[:,None],rt+dv*l[:,None]+out*(l*fl*.5)[:,None],out,r.uniform(.0038,.0062,m)*U,.0036*U,tc*.8,mix(tc,C['light'],[.2]*m),'tip',side=r.uniform(-.13,.13,m),seg=9,ns=8)
    A_=FU['amount']*(1 if hero else .36);kp=dict(tail=.17*A_,arm=.17*A_,neck=.32*A_,shin=.16*A_,chest=.36*A_,torso=.11*A_,tip=.45*(1 if hero else .4));kp.update({k:kp[k]*v for k,v in (FU.get('keep') or {}).items()});hi,li=f.make(kp,dict(tail=2.6,arm=2.6,neck=2.3,shin=2.6,chest=2.2,torso=2.7,tip=1.8),{'':(0,.5),'tip':(0,.34,.68),'chest':(0,.5)},U=U);log('body fur',n,'locks')
# ---------------------------------------------------------------- after the clothes are on
def cover(cloths,reach=.07,skin=True,fur=('Fur','Hair','Top')):
    """clothes that lie on the body (names of H_ parts, not capes and loose ends): takes away the fur below them and the hidden skin of L_Body"""
    V=[];F=[];n=0
    for c in cloths:o=c if hasattr(c,'data') else D.objects[c];V+=[v.co.copy() for v in o.data.vertices];F+=[tuple(i+n for i in p.vertices) for p in o.data.polygons];n=len(V)
    t=BVHTree.FromPolygons(V,F);sk=last.body;bt=tree(sk);hit=lambda p,d,l:t.ray_cast(Vector(p),Vector(d),l)[0] is not None
    def hidden(root,tip):
        h=bt.find_nearest(Vector(root));d=h[1];r=Vector(root)-d*.012
        if hit(r,d,reach):return True
        e=Vector(tip)-r;return hit(r,e.normalized(),e.length*1.05)
    for f in fur:
        H,L=D.objects.get('H_'+f),D.objects.get('L_'+f)
        if H:
            p=co(H);lab,cnt=pieces(H);m=len(cnt);first=np.full(m,len(p));np.minimum.at(first,lab,np.arange(len(p)));z=first+cnt-1;ns=6;root=np.array([p[a:a+6].mean(0) for a in first]);kill=np.array([hidden(root[i],p[z[i]]) for i in range(m)]);
            if kill.any() and not kill.all():cut(H,kill[lab])
            log('cover',H.name,int(kill.sum()),'of',m,'locks gone')
        if L:
            d=json.loads(L['locks']);p=co(L);kl=np.zeros(len(p),bool);kd=[];cl=[];at=0
            for (a,r,tg),c in zip(d['kind'],d['col']):
                m=r*3+1
                if hidden(p[a:a+3].mean(0),p[a+m-1]):kl[a:a+m]=True
                else:kd.append((at,r,tg));cl.append(c);at+=m
            if not kd:D.objects.remove(L,do_unlink=True);continue
            cut(L,kl);L['locks']=json.dumps(dict(col=cl,kind=kd));log('cover',L.name,'locks left',len(kd),'of',len(d['kind']))
    if skin: # a point is hidden when cloth lies over it and over everything 2.5 cm around it
        o=D.objects['L_Body'];p=co(o);nn=normals(o);in_=np.array([hit(a-b*.012,b,reach) for a,b in zip(p,nn)]);b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table()
        for _ in range(2):in_=np.array([in_[v.index] and all(in_[e.other_vert(v).index] for e in v.link_edges) for v in b.verts])
        bmesh.ops.delete(b,geom=[f for f in b.faces if all(in_[v.index] for v in f.verts)],context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS');b.to_mesh(o.data);b.free();log('cover L_Body triangles left',tris(o))
# ---------------------------------------------------------------- the finished skin for sculpt.mjs
def clay(work,o,J,cell=.011):
    p=co(o);t=tree(o);lo=p.min(0)-.09;hi=p.max(0)+.09;hi[1]=min(hi[1],.32*J['height']/1.8);n=np.ceil((hi-lo)/cell).astype(int)+1;g=np.full(n[::-1],.09,np.float32);cells=np.unique(np.round((p-lo)/(cell*4)).astype(int),axis=0);todo=set()
    for c in cells:
        for a in range(-2,3):
            for b in range(-2,3):
                for d in range(-2,3):todo.add((c[0]+a,c[1]+b,c[2]+d))
    done=np.zeros(n[::-1],bool)
    for c in todo:
        i0=np.maximum(np.array(c)*4-2,0);i1=np.minimum(i0+4,n)
        for k in range(i0[2],i1[2]):
            for j in range(i0[1],i1[1]):
                for i in range(i0[0],i1[0]):
                    if done[k,j,i]:continue
                    v=Vector(lo+np.array([i,j,k])*cell);h=t.find_nearest(v,.1)
                    if h[0]:done[k,j,i]=True;dl=(v-h[0]);g[k,j,i]=dl.length*(1 if dl.dot(h[1])>0 else -1)
    # places far from the skin: inside or outside by the nearest known neighbour along x
    e=np.ones_like(done);e[1:-1,1:-1,1:-1]=False;done|=e # the outer shell is open air (np.roll below wraps round the edges)
    for _ in range(60):
        m=~done
        if not m.any():break
        a=g.copy();ch=0
        for ax in(0,1,2):
            for sh in(1,-1):r=np.roll(done,sh,ax)&m&~done;v=np.roll(a,sh,ax);w=r&(np.abs(v)>0);g[w]=np.sign(v[w])*.09;done|=w;m=~done;ch+=w.sum()
        if not ch:break
    g.astype(np.float32).tofile(work+'/clay.bin');open(work+'/clay.mjs','w').write("""// written by vanara.py: the bare body as clay, and its joints
import fs from 'fs';const g=new Float32Array(fs.readFileSync(new URL('./clay.bin',import.meta.url)).buffer.slice(0)),n=%s,lo=%s,h=%r;
export const J=%s;
export const body=(x,y,z)=>{let a=(x-lo[0])/h,b=(y-lo[1])/h,c=(z-lo[2])/h,out=0;const cl=(v,m)=>{if(v<0){out+=v*v;return 0;}if(v>m-1.001){out+=(v-m+1.001)**2;return m-1.001;}return v;};a=cl(a,n[0]);b=cl(b,n[1]);c=cl(c,n[2]);const i=Math.floor(a),j=Math.floor(b),k=Math.floor(c),u=a-i,v=b-j,w=c-k,q=(i,j,k)=>g[i+n[0]*(j+n[1]*k)];
  const L=(p,q,t)=>p+(q-p)*t,d=L(L(L(q(i,j,k),q(i+1,j,k),u),L(q(i,j+1,k),q(i+1,j+1,k),u),v),L(L(q(i,j,k+1),q(i+1,j,k+1),u),L(q(i,j+1,k+1),q(i+1,j+1,k+1),u),v),w);return out?d+Math.sqrt(out)*h:d;};
"""%(n.tolist(),lo.tolist(),cell,json.dumps(J)));log('clay',n.tolist(),'points looked up',int(done.sum()))
# ---------------------------------------------------------------- stage 3
def joints(work):
    """the joints that vanara() worked out, for Rig()"""
    return {k:v for k,v in json.load(open(work+'/joints.json')).items() if k not in('height','ks','neck')}
def parts(which):return [n for n in dict(FACE=FACE,BODY=BODY)[which] if n in D.objects]
def weights(r,body_o='L_Body'):
    """skin weights of every part vanara() made. Call after r.create()"""
    import skeleton as sk
    G=lambda n:D.objects.get(n);J=r.J;o=G(body_o);r.skin(o);n,M=sk.getw(o);p=co(o);w={k:M[:,i] for i,k in enumerate(n)};t=[np.array(q) for q in J['tail']];tb=['Tail%d'%(i+1) for i in range(len(t)-1)];g=J['HP'][2]/.655
    tw,u=sk.along(p,t,tb,.35);dT=np.min([sk.seg(p,t[i],t[i+1])[0] for i in range(1,len(t)-1)],0);y0=t[0][1];k=ss(y0+.022*g,y0+.065*g,p[:,1])*(dT<.055*g);w={a:b*(1-k) for a,b in w.items()}
    for a,b in tw.items():w[a]=b*k
    lg=(p[:,2]<J['HP'][2]*.80)*(k<.5);wr=np.array(J['WR']);lg=lg*(np.abs(p[:,0])<wr[0]*.72)
    for a,b in r.legrule(p).items():w[a]=np.where(lg>0,b,w.get(a,np.zeros(len(p))))
    for a in list(w):
        if a not in('Hips','LeftUpperLeg','RightUpperLeg','LeftLowerLeg','RightLowerLeg'):w[a]=np.where(lg>0,0,w[a])
    sk.setw(o,w);r.locks(G('L_Fur'),o)
    if G('L_Top'):r.locks(G('L_Top'),o,lambda q,t:'Head')
    for q in FACE+BODY: # Dhira's crown bone and the like: whatever this skeleton does not have goes to the head
        o=G(q);gone=[v.name for v in o.vertex_groups if v.name not in r.ar.bones] if o else []
        if o and not gone:
            n,M=sk.getw(o) # reduced meshes can pick up too many bones on one point
            if (M>0).sum(1).max()>4:sk.setw(o,{k:M[:,i] for i,k in enumerate(n)})
        if gone:n,M=sk.getw(o);w={k:M[:,i] for i,k in enumerate(n) if k not in gone};w['Head']=w.get('Head',np.zeros(len(M)))+sum(M[:,n.index(k)] for k in gone);sk.setw(o,w)
vanara.last=None
sys.modules[__name__].__class__=type('M',(type(sys),),{'__call__':staticmethod(vanara)}) # so that both `from vanara import *` and `import vanara` read naturally
