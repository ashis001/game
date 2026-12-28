# donor.py: the skin the orc could not give: face, arms, five-fingered clawed hands, shins and feet, from kit/human.py, reshaped into a rakshasa
from parts import *;from human import *
SK=dict(skin='#43525f',warm='#574a6b',light='#6f828f',deep='#1f2a3c',lips='#39344c',lip_strength=.8,nails='#17161c',aureola='#38465c',blush=.7,iris='#ff7a10',white='#b98f2e',iris_size=.70,kajal=.9,lash='#0c0e16',lashes=0,teeth='#eadcb4',material='Hide',fold=1.3)
G=lambda n,c,r,a:np.asarray(a,float)*np.exp(-(((np.c_[np.abs(n[:,0]),n[:,1:]]-np.array(c))/np.array(r))**2).sum(1))[:,None] # push both sides at c by a (x outward)
def morph(v,n):
    m=np.c_[np.abs(n[:,0]),n[:,1:]];sg=np.sign(n[:,0])[:,None]*[1,0,0]+[0,1,1];d=np.zeros_like(v);hd=ss(.585,.62,n[:,2])[:,None];fr=ss(-.04,-.09,n[:,1])[:,None]
    a=lambda c,r,p:G(n,c,r,p)
    f=a((.030,-.150,.752),(.026,.03,.011),(.003,-.021,-.004))+a((.012,-.155,.747),(.012,.03,.010),(0,-.013,-.008))+a((.050,-.130,.758),(.014,.03,.012),(.006,-.012,.010)) # brow ridge, low at the nose, rising outward
    f+=a((.054,-.115,.706),(.020,.04,.014),(.009,-.011,.005))+a((.052,-.100,.676),(.012,.05,.012),(-.002,.002,0)) # cheek bones, hollow cheeks
    f+=a((0,-.165,.715),(.015,.04,.016),(0,.013,0))+a((0,-.172,.692),(.018,.03,.011),(0,.011,.010))+a((.014,-.158,.689),(.010,.025,.009),(.010,-.007,.008))+a((0,-.160,.738),(.012,.03,.010),(0,-.006,0)) # snub bat-like snout: flat bridge, wide nostrils turned up
    f+=a((.012,-.150,.672),(.034,.06,.016),(0,-.010,0))+a((0,-.150,.650),(.030,.06,.014),(0,-.007,0)) # the jaw stands forward like a muzzle
    f+=a((0,-.145,.618),(.020,.05,.016),(0,-.016,-.010))+a((.045,-.09,.632),(.02,.05,.02),(-.006,0,0)) # pointed chin
    f+=a((.025,-.135,.662),(.018,.05,.014),(.0050,.0010,.0055)) # mouth corners out and up
    f+=a((0,-.11,.80),(.05,.06,.03),(0,.012,-.004)) # forehead leans back
    d+=f*hd*sg*fr
    e=np.clip((m[:,0]-.079)/.022,0,1.4)*ss(.665,.69,n[:,2])*(n[:,2]<.76)*(n[:,1]>-.045);up=ss(.695,.742,n[:,2]);d+=np.c_[e*(.012+.030*up),e*(.008+.040*up),e*(.004+.030*up)]*sg*1.9 # long ears swept back
    v=v+d;b=base();J=lambda k:v[b.Ji[k]].mean(0)
    for x,sx in(('l',1),('r',-1)): # thicker arms and shins, long claws on fingers and toes
        on=np.sign(n[:,0])==sx
        for p,q,k,r in(('shoulder','elbow',1.17,.085),('elbow','hand',1.17,.070),('knee','ankle',1.08,.085)):
            A,B=J(x+'-'+p),J(x+'-'+q);e=B-A;t=(v-A)@e/(e@e);o=v-A-np.clip(t,0,1)[:,None]*e;D_=np.linalg.norm(o,axis=1);w=on*(D_<r*1.5)*ss(-.12,.15,t)*ss(1.05,.85,t);v=v+o*((k-1)*w)[:,None]
        for i in range(1,6):
            A,B=J('%s-finger-%d-3'%(x,i)),J('%s-finger-%d-4'%(x,i));e=B-A;l=np.linalg.norm(e);u=e/l;t=(v-A)@u/l;o=v-A-(t*l)[:,None]*u;near=on&(np.linalg.norm(o,axis=1)<.0105)&(t>.1)&(t<1.9);k=ss(.55,1.15,t)*near;v=v+(u*l*.32)*(k**1.5)[:,None]-o*(k*.62)[:,None]
        for i in range(1,6):
            e_=[k for k in range(1,6) if '%s-toe-%d-%d'%(x,i,k) in b.Ji][-2:];A,B=J('%s-toe-%d-%d'%(x,i,e_[0])),J('%s-toe-%d-%d'%(x,i,e_[1]));e=B-A;l=np.linalg.norm(e);u=e/l;t=(v-A)@u/l;o=v-A-(t*l)[:,None]*u;near=on&(np.linalg.norm(o,axis=1)<(.020 if i==1 else .013))&(t>.1)&(t<2.2)&(n[:,2]<-.72);k=ss(.6,1.2,t)*near;v=v+(u*[1,1,0]*.013)*(k**1.5)[:,None]-o*(k*.55)[:,None]
    return v
def paint_(c,q,qn,p,n):
    m=np.c_[np.abs(q[:,0]),q[:,1:]];hd=q[:,2]>.6;g=lambda ce,r:np.exp(-(((m-np.array(ce))/np.array(r))**2).sum(1));w=.5+.5*np.sin(q[:,0]*70+3*np.sin(q[:,2]*31))*np.sin(q[:,2]*57+2*np.sin(q[:,1]*43));c=mix(c,hexc('#26323f'),.62*ss(.55,.9,w));sp=np.modf(np.abs(np.sin(np.floor(q/.013)@np.array([127.1,311.7,74.7]))*43758.5453))[0];ds=np.linalg.norm(q/.013-np.floor(q/.013)-.5,axis=1);c=mix(c,hexc('#1c2634'),.6*(sp>.62)*ss(.34,.20,ds)*np.maximum(ss(.38,.48,q[:,2])*(q[:,2]<.6)*ss(-.1,.5,qn[:,2]+.5*qn[:,1]),ss(.17,.21,np.abs(q[:,0]))*ss(-.2,.4,qn[:,1]+.4*qn[:,2])*(q[:,2]>0))) # mottled hide
    c=mix(c,hexc('#151c2a'),hd*np.clip(.75*g((.031,-.137,.733),(.022,.03,.010))+.5*g((0,-.15,.742),(.012,.03,.012))+.45*g((.047,-.115,.672),(.012,.04,.016)),0,.9)) # dark round the eyes, hollow cheeks
    c=mix(c,hexc('#5d4c70'),hd*np.clip(.6*g((.0,-.18,.692),(.014,.03,.010))+.7*ss(.085,.115,m[:,0])*(q[:,2]>.67),0,.7)) # violet nose and ear tips
    bb=base();cl=np.zeros(len(q))
    for i in range(1,6): # dark claws
        for x in 'lr':A,B=(bb.V[bb.Ji['%s-finger-%d-%d'%(x,i,k)]].mean(0) for k in(3,4));e=B-A;t=(q-A)@e/(e@e);o=q-A-t[:,None]*e;cl=np.maximum(cl,(np.linalg.norm(o,axis=1)<.012)*(t<2)*ss(.62,.74,t))
    c=mix(c,hexc('#15141a'),cl*.95);
    for i in range(1,6):
        for x in 'lr':
            e_=[k for k in range(1,6) if '%s-toe-%d-%d'%(x,i,k) in bb.Ji][-2:];A,B=(bb.V[bb.Ji['%s-toe-%d-%d'%(x,i,k)]].mean(0) for k in e_);e=B-A;t=(q-A)@e/(e@e);o=q-A-t[:,None]*e;c=mix(c,hexc('#15141a'),.95*(np.linalg.norm(o,axis=1)<(.022 if i==1 else .014))*(t<2.4)*ss(.70,.85,t)*(q[:,2]<-.72))
    back=ss(.1,.6,qn[:,1])*(~hd);return mix(c,hexc('#2b374b'),.5*back)
def relief(q,qn,p,n):
    m=np.c_[np.abs(q[:,0]),q[:,1:]];h=np.zeros(len(q));hd=(q[:,2]>.6)&(q[:,1]<-.05)
    for k,z in enumerate((.772,.783,.794)):h-=.0013*hd*np.exp(-((q[:,2]-z-.16*m[:,0]*(1-m[:,0]*12))/.0016)**2)*ss(.050,.03,m[:,0])
    for k in range(3):h-=.0011*hd*np.exp(-((q[:,2]-(.722-.007*k)-.35*m[:,0])/.0013)**2)*ss(.017,.010,m[:,0])*ss(.0,.004,m[:,0]) # snarl lines on the nose
    h-=.0007*hd*np.exp(-((m[:,0]-.0265-.55*(.690-q[:,2]))/.0022)**2)*ss(.694,.686,q[:,2])*ss(.652,.664,q[:,2]) # smile line
    # rough hide: warts and plates on brow, scalp, shoulders and the backs of the arms
    c=np.floor(q/.0085);r=np.modf(np.abs(np.sin(c@np.array([127.1,311.7,74.7]))*43758.5453))[0];r2=np.modf(r*917.3)[0];d=np.linalg.norm(q/.0085-c-(.3+.4*np.c_[r,r2,np.modf(r*331.7)[0]]),axis=1);wart=(r>.45)*np.sqrt(np.clip(1-(d/(.16+.18*r2))**2,0,1));where=np.maximum(ss(.745,.775,q[:,2])*.8,ss(.35,.50,q[:,2])*(q[:,2]<.62)*ss(-.2,.5,qn[:,2]+.6*qn[:,1]));where=np.maximum(where,.6*ss(.16,.2,m[:,0])*ss(-.1,.5,qn[:,1])*(q[:,2]>0));h+=.0016*wart*where
    return h
TG={'nose/nose-point-up':.8,'nose/nose-nostrils-width-incr':1.,'nose/nose-scale-vert-decr':.6,'nose/nose-width1-incr':.8,'nose/nose-width2-incr':.8,'nose/nose-width3-incr':.8,'nose/nose-hump-decr':.6,'chin/chin-prominent-incr':.8,'chin/chin-triangle':.8,'cheek/*-cheek-bones-incr':1.,'cheek/*-cheek-volume-decr':.5,'mouth/mouth-scale-horiz-incr':.7,'mouth/mouth-angles-up':1.,'mouth/mouth-laugh-lines-in':.15,'mouth/mouth-upperlip-volume-decr':1.,'mouth/mouth-lowerlip-volume-decr':1.,'mouth/mouth-upperlip-height-decr':.7,'mouth/mouth-lowerlip-height-decr':.6,'ears/*-ear-shape-pointed':1.,'ears/*-ear-scale-vert-incr':.7,'ears/*-ear-wing-incr':.6,'eyebrows/eyebrows-angle-up':.9,'forehead/forehead-temple-decr':.6,'head/head-triangular':.7,'neck/neck-scale-horiz-incr':1.,'neck/neck-scale-depth-incr':.7,'neck/neck-scale-vert-decr':.5}
def donor(hide=None,detail=.55,scalp=True):
    return human('Foot',sex=1,age=32,muscle=1.,weight=.38,ideal=.8,height_m=1.70,head=1.22,eyes=1.28,hands=1.34,feet=1.12,targets=TG,morph=morph,hide=hide,detail=detail,scalp=scalp,paint=paint_,relief=relief,brow=dict(line=((.010,.7455),(.021,.7500),(.032,.7565),(.042,.7605),(.0535,.7615)),width=(.0036,.0042,.0036,.0024,.0008),colour='#0b0e16'),**SK)

def slit_eyes(h):
    """goat-like upright pupils with a red rim"""
    E=np.array(h.J['EYE']);big=SK['iris_size'];o=h.H['Eyes']
    def f(p,n):
        s=np.where(p[:,0]>0,1,-1);d=unit(p-np.c_[E[0]*s,0*s+E[1],0*s+E[2]]);x,z=d[:,0]/big,d[:,2]/big;r=np.hypot(x,z);a=np.arctan2(z,x);fr=d[:,1]<0;fib=.5+.5*np.sin(a*38+3*np.sin(a*7));c=mix(hexc('#ffc53a'),hexc('#ff5a12'),ss(.35,1.,r+.12*fib));c=mix(c,hexc('#8a1c08'),ss(.90,1.,r));c=mix(c,hexc('#020102'),ss(.05,-.03,np.abs(x)-.17*np.sqrt(np.clip(1-(z/.80)**2,0,1)))*(np.abs(z)<.80));w=mix(hexc('#c79a34'),hexc('#7a3a1c'),ss(1.05,2.1,r));c=mix(c,w,ss(.98,1.05,r));c=np.where(fr[:,None],c,w)
        for X,Z,q in((-.34,.42,.15),(.28,-.36,.07)):c=mix(c,(1,1,1),.9*fr*(1-ss(q*.7,q*1.1,np.hypot(x-X,z-Z))))
        return c
    paint(o,f,'Eye',h.k)
