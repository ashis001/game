# Sugriva, stage 1: body from vanara.py, royal gear from model.mjs, mane and beard grown here
import sys,os,subprocess,numpy as np;from parts import *;from vanara import *;import vanara as VM
W=sys.argv[sys.argv.index('--')+1];HERE=os.path.dirname(os.path.abspath(__file__));clean()
J=vanara('Sugriva',1.82,proportions=dict(heads=6.35,muscle=1.15,broad=1.08,chest=1.06,waist=1.06,belly=.25,neck=1.15,hand=1.08,tail=dict(length=1.05,girth=1.1)),
 face=dict(muzzle=.031,muzzle_w=1.16,muzzle_h=1.08,nose=1.22,nose_w=1.22,brow=.015,brow_low=.008,jaw=1.16,chin=.007,chin_out=.006,cheek=1.05,length=1.08,forehead=.86,width=1.02,eye=.73,eye_gap=.98,eye_in=.006,eye_tilt=3,ear=.78,ear_up=-.004,wrinkles=1.0,rest=dict(Blink=.17,Smile=.12,Sad=.22,Angry=.18),fur_line=.007,brows=1.5,top=.05,top_lift=.2),
 fur=dict(coat='#8d6032',dark='#54300f',light='#cfa05c',belly='#e3c38a',crown='#8a5420',ruff='#c69a58',brow='#6a3f16',face='#ae7a56',muzzle='#e6cfa8',blush='#a5604a',lip='#8c4a38',iris='#cf8a1c',iris_in='#5e2e08',palm='#a06c50',tip='#e0b25e',amount=.72),work=W)
H=1.82;s=vanara.last;C=s.C;r=np.random.default_rng(21);hd=D.objects['H_Head'];bt=tree(s.body);PV=s.PV
r_=subprocess.run(['/opt/homebrew/bin/node',HERE+'/model.mjs',W+'/sculpt',W+'/clay.mjs'],capture_output=True,text=True);print('P',(r_.stdout+r_.stderr)[-700:]);assert r_.returncode==0,'sculpt failed'
load_sculpt(W+'/sculpt')
for n in('Crown','Collar','Armlets','Girdle','Clasps','Sash','Ends','Fringe','Gems'): # rings and wraps can come out wound inwards, and would bake black
    m=D.objects['H_'+n].data;b=bmesh.new();b.from_mesh(m);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(m);b.free()
for mt in D.materials:
    if mt.name=='K_Silk':next(q for q in mt.node_tree.nodes if q.bl_idname=='ShaderNodeBsdfPrincipled').inputs['Roughness'].default_value=.62
# ---- mane: big locks from behind the face, over cheeks, neck and shoulders; beard below the jaw
def clear(p,gap):
    out=p.copy()
    for i,v in enumerate(p):
        h=bt.find_nearest(Vector(v));d=(Vector(v)-h[0]).dot(h[1])
        if d<gap:out[i]=np.array(h[0]+h[1]*gap)
    return out
def grow(f,n,sp,where,rule,seed):
    q,nn,_=roots(hd,n,seed,space=None);d=(q-PV)/s.kh+[0,.026,1.115];k=where(d);q,nn,d=q[k],nn[k],d[k];k=thin(q,sp);q,nn,d=q[k],nn[k],d[k];m=len(q);dr,ln,lift,w,c,tag=rule(d,nn,m);dr=nrm(dr-nn*(dr*nn).sum(1)[:,None]*.75);dr=nrm(dr+np.cross(dr,nn)*r.uniform(-.22,.22,m)[:,None]);ln=ln*r.uniform(.78,1.25,m);A=q-nn*.004;g=np.clip((1.62-A[:,2])/.12,0,1)
    B=A+dr*(ln*.45)[:,None]+nn*(ln*lift)[:,None];E=A+dr*(ln*.92)[:,None]+nn*(ln*lift*.6)[:,None]+np.array([0,0,-1.])*(ln*.28)[:,None];B=clear(B,.030);E=clear(E,.026);j=r.uniform(-1,1,m);c=mix(c,np.where((j>0)[:,None],C['light'],C['dark']),np.abs(j)*.34);f.add(A,B,E,nn,w*r.uniform(.8,1.25,m),w*.62,c*.78,mix(c,C['light'],[.42]*m),tag,side=r.uniform(-.16,.16,m),seg=11,ns=10)
f=Fur('Mane',3);isear=lambda d:(np.abs(d[:,0])>.118)&(np.linalg.norm(np.c_[np.abs(d[:,0]),d[:,1:]]-VM.EAR,axis=1)<.050)
zl=lambda d:d[:,2]-VM.HZ
def r1(d,nn,m): # sides and back
    x=d[:,0];y=d[:,1];z=zl(d);bk=ss(-.02,.10,y);sg=np.sign(x);dr=np.c_[x/.13*(.95-.45*bk),.62+.15*bk,-.42-.5*bk+.35*ss(-.02,.05,z)*(1-bk)];c=mix(np.broadcast_to(C['coat'],(m,3)),C['dark'],.50*bk);c=mix(c,C['ruff'],.62*(1-bk));return dr,.128+.058*bk,.27-.05*bk,.0098+.003*bk,c,'mane'
grow(f,16000,.0150,lambda d:(d[:,1]>-.034)&(zl(d)<.062-.030*ss(.06,.10,np.abs(d[:,0]))*(d[:,1]<.03))&(zl(d)>-.125)&~isear(d)&(d[:,1]>-.05+.35*np.maximum(0,zl(d))),r1,31)
def r2(d,nn,m): # whiskers in front of the ears, sweeping out and down
    x=d[:,0];z=zl(d);sg=np.sign(x);t=ss(.02,-.11,z);dr=np.c_[sg*(.85-.45*t),.40-.25*t,-.55-.5*t];c=mix(np.broadcast_to(C['ruff'],(m,3)),C['belly'],.35*t);return dr,.086+.024*t,.20+0*t,.0074+0*t,c,'whisker'
grow(f,24000,.0112,lambda d:(d[:,1]<-.012)&(VM.bare(d)>.010-.016*ss(-.02,-.09,zl(d)))&(VM.bare(d)<.045)&(zl(d)<.012)&(np.abs(d[:,0])>.045),r2,32)
def r3(d,nn,m): # beard
    x=d[:,0];c=mix(np.broadcast_to(C['ruff'],(m,3)),C['belly'],.55+0*x);return np.c_[x*3,-.10+0*x,-1+0*x],.070-.45*np.abs(x),.14+0*x,.0062+0*x,c,'beard'
grow(f,30000,.0092,lambda d:(d[:,1]<-.03)&(zl(d)<-.118)&(np.abs(d[:,0])<.058)&(d[:,1]>-.142),r3,33)
f.make(dict(mane=.62,whisker=.60,beard=.60),dict(mane=1.45,whisker=1.6,beard=1.6),(0,.34,.68),U=H/1.45);log('mane',sum(len(q[0]) for q in f.L))
# ---- game versions
L=lambda n:D.objects['L_'+n]
def solid(n,vox,count,soft=1):o=dup(D.objects['H_'+n],'L_'+n);voxel(o,vox,soft);fewer(o,count);return o
solid('Crown',.0026,2350);solid('Collar',.0034,2200);solid('Armlets',.0030,2400);solid('Girdle',.0036,1300);solid('Clasps',.0028,360);solid('Sash',.0045,950)
def twin(n,new):
    o=D.objects['H_'+n+'Low'];o.name=o.data.name=new;o.data.materials.clear()
    for a in list(o.data.color_attributes):o.data.color_attributes.remove(a)
    return o
twin('Pleats','L_Pleats');o=dup(D.objects['H_Fringe'],'L_Fringe');fewer(o,420);join([L('Sash'),twin('Ends','L_Ends'),o],'L_Sash')
quad(voxel(dup(D.objects['H_Dhoti'],'L_Dhoti'),.0062,4),1500)
hc=D.objects['H_Cape'];p=co(hc);nu,nv=300,140;cs=[*range(0,150,11),*range(150,300,11)];rw=[*range(0,140,10),140];V=[p[j*nu+i] for j in rw for i in cs];k=len(cs);mesh('L_Cape',V,[(a*k+i,a*k+(i+1)%k,(a+1)*k+(i+1)%k,(a+1)*k+i) for a in range(len(rw)-1) for i in range(k)])
b=bmesh.new();b.from_mesh(L('Cape').data);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(L('Cape').data);b.free()
o=join([dup(D.objects['H_'+n],'m_'+n) for n in('MaceHaft','MaceGrip','MaceHead')],'L_Mace');voxel(o,.0034,1);fewer(o,1500)
for n,src,ray,uv,g in(('Crown',['H_Crown','H_Gems'],(.007,.018),1.35,1),('Collar',['H_Collar','H_Gems'],(.008,.020),1.35,1),('Armlets',['H_Armlets','H_Gems'],(.006,.016),1.0,1),('Girdle',['H_Girdle','H_Gems'],(.007,.018),1.1,1),('Clasps',['H_Clasps','H_Gems'],(.006,.016),1.1,1),('Sash',['H_Sash','H_Ends','H_Fringe'],(.007,.018),1,1.35),('Pleats',['H_Pleats'],(.007,.018),1.05,1.25),('Dhoti',['H_Dhoti'],(.012,.030),1.0,1.25),('Cape',['H_Cape'],(.012,.028),1.05,1.35),('Mace',['H_MaceHaft','H_MaceGrip','H_MaceHead'],(.006,.016),.95,1)):tag(L(n),src,ray,uv,g)
for n in('H_MaceHaft','H_MaceGrip','H_MaceHead'):D.objects[n]['no_shadow']=1
VM.cover(['H_Dhoti','H_Collar','H_Girdle','H_Sash','H_Clasps','H_Armlets'],fur=('Fur',));VM.cover(['H_Crown'],skin=False,fur=('Hair','Top','Mane'))
D.objects.remove(s.body,do_unlink=True);save(W+'/1_parts.blend')
