# own.py: what stays of the orc: waist mail, belt, hip plates, loincloth and thighs, repainted, made lean and fitted to the donor's joints
import os;from parts import *;from adopt import *;from human import mix
HEREF=os.path.dirname(os.path.abspath(__file__))
def tint(c,col,ref,lo=.25,hi=2.4,pw=1.):return hexc(col)*(np.clip(lum(c)/ref,lo,hi)**pw)[:,None]
def rule(p,n,c,o):
    x,y,z=p.T;ax=np.abs(x);L=Model.like;gr=L(c,'green')*(z<.97);br=L(c,'brown');o=o.copy()
    c1=mix(c,tint(c,'#241d24',.10,.4,1.8),np.maximum(gr,(z<.70)*(ax>.12)*1.)) # thighs -> dark trousers
    fold=.5+.5*np.sin(z*95+7*np.sin(ax*17)+9*y);tr=np.maximum(gr,(z<.70)*(ax>.12));c1=c1*(1-.35*tr*fold)[:,None];o[:,1]=np.where(tr>.5,.9,o[:,1]);o[:,2]=np.where(tr>.5,0,o[:,2])
    cloth=((y<-.115)|(y>.165))&(z<.925)&(ax<.135)&(gr<.5)
    r=tint(c,'#6d1512',.030,.45,1.7,.7);zig=np.abs(((x*13)%1)-.5)*.05;b1=np.abs(z-(.50+zig))<.008;b2=np.abs(z-(.555))<.005;b3=np.abs(z-.475)<.004;edge=ax>.098;r=np.where((b1|b2|b3)[:,None],tint(c,'#b0802c',.030,.6,1.5,.6),r);r=mix(r,hexc('#2c0a0b'),.55*ss(.47,.36,z)+.0*edge);c1=np.where(cloth[:,None],r,c1);o[cloth,1]=.82;o[cloth,2]=0
    hip=(ax>.175)&(z>.66)&(z<.955)&(gr<.5)&~cloth&(lum(c)>.004);m=tint(c,'#6f4a26',.060,.22,1.35,.8);m=mix(m,hexc('#2f5a4c'),.40*ss(.5,.9,.5+.5*np.sin(x*60+z*40)*np.sin(y*70)));c1=np.where(hip[:,None],m,c1);o[hip,2]=.95;o[hip,1]=np.clip(.42+.4*(lum(c[hip])<.02),0,1)
    belt=(z>.955)&(z<1.11);c1=np.where(belt[:,None],mix(c1,tint(c,'#4a2a18',.05,.4,2),br),c1);bk=belt&(y<-.17)&(ax<.10);c1=np.where(bk[:,None],tint(c,'#9a7034',.05,.3,2),c1);o[bk,2]=.95;o[bk,1]=.35
    return c1,o
def own(J,triangles=2300,test=None):
    m=Model(HEREF+'/adopt.json');m.recolour(rule);m.whole((0,0,1.135),(0,0,-1))
    for x in(1,-1):m.slice((.225*x,.06,.505),(0,0,1),.17)
    for x in(1,-1):m.slice((.262*x,.06,1.08),(1,0,0),.17)
    m.slice((0,-.224,.99),(0,1,0),.19)
    m.slice((0,-.224,.99),(0,1,0),.19).keep((0,.21,1.0));p=co(m.o);log("own box",p.min(0).round(3),p.max(0).round(3))
    cloth=lambda p:((p[:,1]<-.12)|(p[:,1]>.17))&(p[:,2]<.90)&(np.abs(p[:,0])<.14)
    m.repose(J,thick=dict(Hips=(.62,.64),Spine=(.60,.60),Chest=(.60,.60),UpperChest=(.60,.60),UpperLeg=(.76,.78)),stiff=[(cloth,'Hips'),(lambda p:p[:,2]>.92,'Spine'),(lambda p:ss(.70,.80,p[:,2])*(np.abs(p[:,0])>.2),'Hips')])
    return m
