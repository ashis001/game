# Hanuman ji, stage 1: body from vanara.py, ornaments and cloths from model.mjs, hair grown here
import sys,os,subprocess,numpy as np;from parts import *;from vanara import *;import vanara as VM
W=sys.argv[sys.argv.index('--')+1];HERE=os.path.dirname(os.path.abspath(__file__));clean()
J=vanara('Hanuman',1.95,proportions=dict(heads=7.15,muscle=.82,broad=1.15,chest=1.16,waist=1.0,hips=0.96,depth=1.05,neck=1.0,arm=1.02,leg=1.05,tail=dict(girth=1.05,path=[(0,.11,1.01),(0,.26,.955),(.02,.44,.97),(.07,.58,1.10),(.13,.64,1.32),(.19,.62,1.56),(.25,.55,1.78),(.31,.50,1.97),(.37,.55,2.11),(.41,.66,2.15),(.42,.74,2.07)]),shoulder=.768),
 face=dict(muzzle=0.026,muzzle_w=.93,muzzle_h=0.98,nose=1.02,nose_w=0.98,brow=0.009,brow_low=0.001,jaw=1.04,chin=.007,chin_out=.010,cheek=.95,hollow=.12,length=1.11,forehead=0.95,slope=0.008,width=.955,eye=0.80,eye_gap=0.98,eye_in=0.004,eye_tilt=2,ear=0.74,ear_up=0.0,wrinkles=0.12,rest=dict(Blink=.22,Smile=-.14,Sad=0.08),fur_line=0.0,brows=1.3,top=0.06,top_lift=0.15),
 fur=dict(coat='#cc7a30',dark='#a2551d',light='#edb05c',belly='#f0cb8c',crown='#7a3a16',ruff='#e2a04a',brow='#5e2c12',face='#dc9a62',muzzle='#f0cfa0',blush='#c8694a',lip='#a4553f',iris='#8e4f1c',iris_in='#2c1406',palm='#c98a64',tip='#f0c070',length=.86,size=.80,density=1.5,amount=.33,keep=dict(arm=1.5,chest=1.5,shin=1.2,tail=1.2)),work=W)
H=1.95;s=vanara.last;C=s.C;r=np.random.default_rng(21);hd=D.objects['H_Head'];bt=tree(s.body);PV=s.PV
r_=subprocess.run(['/opt/homebrew/bin/node',HERE+'/model.mjs',W+'/sculpt',W+'/clay.mjs'],capture_output=True,text=True);print('P',(r_.stdout+r_.stderr)[-700:]);assert r_.returncode==0,'sculpt failed'
load_sculpt(W+'/sculpt')
# gaps between the short locks keep the colour of the fur, or they show as dark dashes
def lift(n,to,k,where=None):
    o=D.objects[n];K=getcol(o);p=co(o);dk=ss(1.0,.55,K[:,:3].sum(1)/to.sum())*k*(1 if where is None else where(p));K[:,:3]+=(to-K[:,:3])*dk[:,None];setcol(o,K)
nb=lambda p:1-ss(.115,.075,np.hypot(p[:,0]-0,p[:,1]+.0))*0
lift('H_Body',C['coat']*.92,.85,lambda p:np.where(p[:,2]>.30,1.,0.)*nb(p));lift('H_Fur',C['coat']*.95,.55)
zc=lambda p:ss(1.93,1.88,p[:,2])*ss(.05,.0,p[:,1]);lift('H_Hair',C['ruff']*.92,.75,lambda p:zc(p)*(VM.bare((p-PV)/s.kh+[0,.026,1.115])>-.004));lift('H_Velvet',C['coat']*.95,.6)
lift('H_Head',C['ruff']*.85,.8,lambda p:zc(p)*ss(.002,.012,VM.bare((p-PV)/s.kh+[0,.026,1.115]))*(np.abs(p[:,0])<.105))
for n in('Crown','Collar','Mala','MalaCaps','Thread','Armlets','Girdle','Sash','Gems','MaceHaft','MaceHead'): # rings and wraps can come out wound inwards, and would bake black
    m=D.objects['H_'+n].data;b=bmesh.new();b.from_mesh(m);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(m);b.free()
for mt in D.materials:
    if mt.name=='K_Silk':next(q for q in mt.node_tree.nodes if q.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=.62
# ---- the short fur of face and jaw stays short, so the neck shows
for n in('Hair',):
    o=D.objects['H_'+n];p=co(o);lab,cnt=pieces(o);a=np.full(len(cnt),len(p));np.minimum.at(a,lab,np.arange(len(p)));rt=np.array([p[k:k+5].mean(0) for k in a]);low=ss(1.90,1.78,rt[:,2])[:,None];tp=p[a+cnt-1];dr=nrm(tp-rt)[lab];q=p-rt[lab];put(o,p-dr*((q*dr).sum(1)[:,None]*.36*low[lab]))
for n in('Hair','FaceFur'):
    o=D.objects['L_'+n];kd=json.loads(o['locks'])['kind']
    def cut_(p):
        for a,k,t in kd:
            if t!='brow':q=p[a:a+3].mean(0);u=p[a:a+k*3+1]-q;d=u[-1]/(np.linalg.norm(u[-1])+1e-9);p[a:a+k*3+1]-=np.outer(u@d,d)*.36*float(ss(1.90,1.78,q[2]))
        return p
    if o.data.shape_keys:
        for kb in o.data.shape_keys.key_blocks:p=np.empty(len(kb.data)*3);kb.data.foreach_get('co',p);kb.data.foreach_set('co',cut_(p.reshape(-1,3)).ravel())
        p=np.empty(len(o.data.vertices)*3);o.data.shape_keys.key_blocks[0].data.foreach_get('co',p);o.data.vertices.foreach_set('co',p)
    else:put(o,cut_(co(o)))
# ---- hair of the head: swept back, falling to the neck behind the shoulders
def clear(p,gap):
    out=p.copy()
    for i,v in enumerate(p):
        h=bt.find_nearest(Vector(v));d=(Vector(v)-h[0]).dot(h[1])
        if d<gap:out[i]=np.array(h[0]+h[1]*gap)
    return out
def grow(f,n,sp,where,rule,seed):
    q,nn,_=roots(hd,n,seed,space=None);d=(q-PV)/s.kh+[0,.026,1.115];k=where(d);q,nn,d=q[k],nn[k],d[k];k=thin(q,sp);q,nn,d=q[k],nn[k],d[k];m=len(q);dr,ln,lift,w,c,tag=rule(d,nn,m);dr=nrm(dr-nn*(dr*nn).sum(1)[:,None]*.75);dr=nrm(dr+np.cross(dr,nn)*r.uniform(-.22,.22,m)[:,None]);ln=ln*r.uniform(.78,1.25,m);A=q-nn*.004;g=np.clip((1.62-A[:,2])/.12,0,1)
    B=A+dr*(ln*.45)[:,None]+nn*(ln*lift)[:,None];E=A+dr*(ln*.92)[:,None]+nn*(ln*lift*.6)[:,None]+np.array([0,0,-1.])*(ln*.28)[:,None];B=clear(B,.020);E=clear(E,.014);j=r.uniform(-1,1,m);c=mix(c,np.where((j>0)[:,None],C['light'],C['dark']),np.abs(j)*.34);f.add(A,B,E,nn,w*r.uniform(.8,1.25,m),w*.62,c*.80,mix(c,C['light'],[.22]*m),tag,side=r.uniform(-.16,.16,m),seg=11,ns=10)
f=Fur('Mane',3);isear=lambda d:(np.abs(d[:,0])>.118)&(np.linalg.norm(np.c_[np.abs(d[:,0]),d[:,1:]]-VM.EAR,axis=1)<.050)
zl=lambda d:d[:,2]-VM.HZ
def r1(d,nn,m):
    x=d[:,0];y=d[:,1];z=zl(d);bk=ss(-.02,.09,y);dr=np.c_[x/.13*(.30-.20*bk),.85-.45*bk,-.55-.45*bk];c=np.broadcast_to(C['crown'],(m,3));return dr,.110+.060*bk,.13+0*bk,.0084+.002*bk,c,'mane'
grow(f,16000,.0148,lambda d:(d[:,1]>.018)&(zl(d)<.105)&(zl(d)>-.070)&~isear(d)&(d[:,1]>.02+.10*np.maximum(0,zl(d))),r1,31)
f.make(dict(mane=.95),dict(mane=2.0),(0,.34,.68),U=H/1.45);log('mane',sum(len(q[0]) for q in f.L))
# ---- locks that stand off the outline: shoulder caps, outer arms, calves, middle of the chest. Few, short and soft
e=Fur('Edge',9);q,nn,_=roots(s.body,22000,41);x=np.abs(q[:,0]);z=q[:,2];SH_,EL_,WR_=[np.array(J[k]) for k in('SH','EL','WR')];m_=q*np.where(q[:,:1]<0,-1,1)*[1,0,0]+q*[0,1,1]
def near_seg(a,b):t=np.clip(((m_-a)@(b-a))/((b-a)@(b-a)),0,1);return t,np.linalg.norm(m_-a-t[:,None]*(b-a),axis=1)
t1,d1=near_seg(SH_,EL_);t2,d2=near_seg(EL_,WR_);out=np.abs(nn[:,0])>.45;arm=((d1<.12)&(t1>.02)&(t1<.98)&(x>SH_[0]-.01)|(d2<.09)&(t2>.02)&(t2<.52)&(x>EL_[0]-.03))&(out|(nn[:,1]>.4))
calf=(z<J['KN'][2]-.05)&(z>.20)&((nn[:,1]>.2)|out)&(x<.3);ch=(x<.070)&(z>1.30)&(z<1.47)&(nn[:,1]<-.5);on=np.nonzero(arm|calf|ch)[0];on=on[thin(q[on],np.where(ch[on],.017,.026))]
q,nn=q[on],nn[on];A_,ch=arm[on],ch[on];sg=np.sign(q[:,:1]);n=len(q);ax=np.where((t2[on]>.02)[:,None]&(d2[on]<d1[on])[:,None],nrm(WR_-EL_),nrm(EL_-SH_))*np.c_[sg,np.ones(n),np.ones(n)];dv=np.where(A_[:,None],ax+[0,.10,-.15],np.array([0,.05,-1.]));dv=nrm(dv-nn*(dv*nn).sum(1)[:,None]);ln=np.where(ch,.046,np.where(A_,.044,.036))*r.uniform(.8,1.2,n)
c=mix(np.broadcast_to(C['coat'],(n,3)),C['belly'],np.where(ch,.75,0.));c=mix(c,C['light'],r.uniform(0,.35,n));e.add(q-nn*.003,q+dv*(ln*.5)[:,None]+nn*(ln*.24)[:,None],q+dv*ln[:,None]+nn*(ln*.13)[:,None],nn,.0062*r.uniform(.8,1.2,n),.0036,c*.92,mix(c,C['light'],[.35]*n),'edge',side=r.uniform(-.15,.15,n),seg=8,ns=8);e.make(.999,1.25,(0,.5),U=H/1.45);log('edge locks',n)
# ---- a vermilion mark on the forehead
p=co(hd);d=(p-PV)/s.kh+[0,.026,1.115];hz=d[:,2]-VM.HZ;K=getcol(hd);w=.0062*np.clip((hz-.012)/.030,0,1)**.5*np.clip((.072-hz)/.02,0,1)**.5;ax_=np.abs(d[:,0]);fr=(d[:,1]<-.05)&(hz>.010)&(hz<.074);K[:,:3]=mix(K[:,:3],hexc('#e8c98a'),fr*ss(w+.0030,w+.0018,ax_)*.8);K[:,:3]=mix(K[:,:3],hexc('#b8260f'),fr*ss(w+.0008,w-.0006,ax_));setcol(hd,K)
# ---- the skin under the upper cloth sinks a little, so a turning shoulder blade cannot come through
o=D.objects['L_Body'];st=tree(D.objects['H_Stole']);p=co(o);nn_=normals(o);k=np.array([st.ray_cast(Vector(a-b*.01),Vector(b),.075)[0] is not None for a,b in zip(p,nn_)]);log('under the cloth',int(k.sum()));p[k]-=nn_[k]*.020;put(o,p)
# ---- game versions
L=lambda n:D.objects['L_'+n]
def solid(n,vox,count,soft=1):o=dup(D.objects['H_'+n],'L_'+n);voxel(o,vox,soft);fewer(o,count);return o
solid('Crown',.0030,2500);solid('Collar',.0032,1300);solid('Armlets',.0030,2400);solid('Girdle',.0036,1500);solid('Sash',.0045,420)
o=D.objects['L_Armlets'];lab,cnt=pieces(o);cut(o,(cnt<20)[lab]);e0,e1=J['ear'];Z_=e0[2]-.043*J['ks']['head']-.016-.0205-.006;dr=[] # crumbs away; the ear drops are rebuilt as small whole stones
for k in(1,-1):dr.append(lathe('dr%d'%k,[((k*(e0[0]+(e1[0]-e0[0])*.62),e0[1]+(e1[1]-e0[1])*.55-.015,Z_+z),r_) for z,r_ in((.0085,.0008),(.005,.0045),(-.001,.0058),(-.007,.0040),(-.0125,.0006))],8))
join([o]+dr,'L_Armlets')
def twin(n,new):
    o=D.objects['H_'+n+'Low'];o.name=o.data.name=new;o.data.materials.clear()
    for a in list(o.data.color_attributes):o.data.color_attributes.remove(a)
    b=bmesh.new();b.from_mesh(o.data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free();return o
for n in('Pleats','Mala','Thread','Stole'):twin(n,'L_'+n)
quad(voxel(dup(D.objects['H_Dhoti'],'L_Dhoti'),.0062,4),1500)
o=join([dup(D.objects['H_'+n],'m_'+n) for n in('MaceHaft','MaceGrip','MaceHead')],'L_Gada');voxel(o,.0036,1);fewer(o,1700)
for n,src,ray,uv,g in(('Crown',['H_Crown','H_Gems'],(.009,.020),1.45,1),('Collar',['H_Collar','H_Gems'],(.008,.018),1.25,1),('Mala',['H_Mala','H_MalaCaps'],(.010,.022),1.0,1),('Thread',['H_Thread'],(.005,.012),.9,1),('Armlets',['H_Armlets','H_Gems'],(.006,.016),1.0,1),('Girdle',['H_Girdle','H_Gems'],(.007,.018),1.1,1),('Sash',['H_Sash'],(.007,.018),1,1.25),('Pleats',['H_Pleats'],(.007,.018),1.05,1.25),('Dhoti',['H_Dhoti'],(.012,.030),1.0,1.25),('Stole',['H_Stole'],(.016,.034),1.1,1.3),('Gada',['H_MaceHaft','H_MaceGrip','H_MaceHead'],(.006,.016),.95,1)):tag(L(n),src,ray,uv,g)
for n in('H_MaceHaft','H_MaceGrip','H_MaceHead'):D.objects[n]['no_shadow']=1
VM.cover(['H_Dhoti','H_Collar','H_Girdle','H_Sash','H_Armlets'],fur=('Fur','Edge'));VM.cover(['H_Stole','H_Thread','H_Mala'],skin=False,fur=('Fur','Edge'),reach=.045);VM.cover(['H_Crown'],skin=False,fur=('Hair','Top','Mane'))
o=L('Body');p=co(o);bad=(p[:,2]>J['AN'][2]+.29)&(p[:,2]<J['spine'][1][2]-.03)&~((p[:,1]>.09)&(np.abs(p[:,0])<.11));b=bmesh.new();b.from_mesh(o.data);bmesh.ops.delete(b,geom=[f for f in b.faces if all(bad[v.index] for v in f.verts)],context='FACES');b.to_mesh(o.data);b.free() # nothing of the legs is seen inside the dhoti
D.objects.remove(s.body,do_unlink=True);save(W+'/1_parts.blend')
