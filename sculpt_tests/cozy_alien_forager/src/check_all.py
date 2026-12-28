# check_all.py: checks EVERY piece of a model, down to one rivet. Any subject, any style. Needs Python with numpy, not Blender.
# python3 check_all.py model.glb [--max TRIANGLES] [--person] [--flies name,name]     --person: upright human shape   --flies: materials that may hang free   --free: it does not stand on the ground
# It prints numbers for faults a computer can see, then the LOOK list: every kind of piece with a camera for its close-up. The look decides, not the numbers.
import sys,json,struct,numpy as np
A=sys.argv[1:];opt=lambda k,d:A[A.index(k)+1] if k in A else d
D=open(A[0],'rb').read();MAXT=int(opt('--max',0));FLY=[x for x in opt('--flies','').lower().split(',') if x]
n=struct.unpack('<I',D[12:16])[0];J=json.loads(D[20:20+n]);B=D[28+n:]
def acc(i):
    a=J['accessors'][i];v=J['bufferViews'][a['bufferView']];t={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']];k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
    o=v.get('byteOffset',0)+a.get('byteOffset',0);w=np.dtype(t).itemsize*k;st=v.get('byteStride') or w;r=np.frombuffer(B,'u1',st*(a['count']-1)+w,o)
    return (np.frombuffer(r.tobytes(),t) if st==w else np.lib.stride_tricks.as_strided(r,(a['count'],w),(st,1)).copy().view(t)).reshape(a['count'],k)
def local(o):
    if 'matrix' in o:return np.array(o['matrix'],float).reshape(4,4).T
    x,y,z,w=o.get('rotation',(0,0,0,1));m=np.eye(4);m[:3,:3]=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])*np.array(o.get('scale',(1,1,1)));m[:3,3]=o.get('translation',(0,0,0));return m
P=[];T=[];MT=[];names=[];plain=set();two=set();off=0
def walk(i,m):
    global off
    o=J['nodes'][i];m=m@local(o)
    if 'mesh' in o:
        q=np.eye(4) if 'skin' in o else m
        for p in J['meshes'][o['mesh']]['primitives']:
            if p.get('mode',4)!=4:continue
            v=acc(p['attributes']['POSITION']).astype(float);P.append(v@q[:3,:3].T+q[:3,3]);ix=acc(p['indices']).astype(np.int64).ravel() if 'indices' in p else np.arange(len(v));T.append(ix[:len(ix)//3*3].reshape(-1,3)+off);off+=len(v)
            mm=J.get('materials',[{}])[p['material']] if 'material' in p else {};nm=o.get('name','part')+'/'+mm.get('name','no material');pb=mm.get('pbrMetallicRoughness',{})
            if nm not in names:names.append(nm)
            if mm.get('doubleSided'):two.add(nm)
            MT.append(np.full(len(T[-1]),names.index(nm)))
            if not('COLOR_0' in p['attributes'] or 'baseColorTexture' in pb or 'baseColorFactor' in pb or any(mm.get('emissiveFactor',[0]))):plain.add(nm)
    for c in o.get('children',[]):walk(c,m)
for r in J['scenes'][J.get('scene',0)]['nodes']:walk(r,np.eye(4))
P=np.concatenate(P);T=np.concatenate(T);MT=np.concatenate(MT);bad=[]
def say(ok,name,text,cure=''):
    print(('ok     ' if ok else 'FAULT  ')+name+': '+text+('' if ok else '\n       cure: '+cure))
    if not ok:bad.append(name)
lo=P.min(0);hi=P.max(0);S=(hi-lo).max()
_,W=np.unique(np.round((P-lo)/S*2e5).astype(np.int64),axis=0,return_inverse=True);W=W.ravel();N=W.max()+1;Q=np.zeros((N,3));Q[W]=P;F=W[T]
g=(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2]);dead=int((~g).sum());F=F[g];M=MT[g]
L=np.arange(N) # pieces: every point takes the smallest number it can reach
while True:
    a=L[F].min(1);K=L.copy()
    for k in range(3):np.minimum.at(K,L[F[:,k]],a)
    while not np.array_equal(K,K[K]):K=K[K]
    if np.array_equal(K,L):break
    L=K
_,I=np.unique(L[F[:,0]],return_inverse=True);I=I.ravel();n=I.max()+1;tri=Q[F]
E=np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]),1);ek,ei,ec=np.unique(E[:,0]*N+E[:,1],return_index=True,return_counts=True);EI=np.tile(I,3)
nopen=np.bincount(EI[ei[ec==1]],minlength=n);cnt=np.bincount(I,minlength=n);l=np.full((n,3),1e9);h=-l;
for k in range(3):np.minimum.at(l,I,tri[:,k]);np.maximum.at(h,I,tri[:,k])
mid=(l+h)/2;dim=h-l;vol=np.bincount(I,(np.einsum('ij,ij->i',tri[:,0]-mid[I],np.cross(tri[:,1]-mid[I],tri[:,2]-mid[I])))/6,minlength=n);mat=np.zeros(n,int);mat[I]=M
nm=lambda i:names[mat[i]];at=lambda i:'(%.3f, %.3f, %.3f)'%(mid[i][0],-mid[i][2],mid[i][1]) # shown in Blender axes
some=lambda ix:'; '.join('%s at %s, %.1f mm'%(nm(i),at(i),dim[i].max()*1000) for i in ix[:4])+(' ...' if len(ix)>4 else '')
print('%d triangles, %d separate pieces, %.3f x %.3f x %.3f m, skeleton %s, %d movements'%(len(T),n,*(hi-lo),'yes' if J.get('skins') else 'no',len(J.get('animations',[]))))
if MAXT:say(len(T)<=MAXT,'TRIANGLES','%d of %d'%(len(T),MAXT),'save on hidden faces, undersides and round things seen small; never on the face or the joints')
'--free' in A or say(abs(lo[1])<.02*S,'GROUND','lowest point at %.3f, y up'%lo[1],'a .glb is Y up, front towards +Z, standing on 0. Export with export_yup, or write every point (x,y,z) as (x,z,-y)')
say(dead<=len(T)*.002,'DEAD TRIANGLES','%d without area'%dead,'merge points that lie on each other')
inv=[i for i in range(n) if not nopen[i] and vol[i]<-1e-4*max(dim[i].prod(),1e-15)];say(not inv,'INSIDE OUT','%d pieces %s'%(len(inv),some(inv)),'recalculate the normals outward, or swap two corners of each triangle')
key=np.round(np.concatenate([mid/S*2e4,dim/S*2e4,cnt[:,None]],1)).astype(np.int64);_,di,dc=np.unique(key,axis=0,return_index=True,return_counts=True);dup=[i for i,c in zip(di,dc) if c>1];say(not dup,'TWICE','%d pieces lie in the same place %s'%(len(dup),some(dup)),'delete the copy; two equal faces flicker')
say(not plain,'NO COLOUR',', '.join(sorted(plain)) or 'every part has a colour','give it a material colour, point colours or a painted sheet')
# floating: points on every triangle, in small cells; a piece must share or neighbour a cell with another piece
c=S/250;ar=np.linalg.norm(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]),axis=1)/2;k=np.clip(np.ceil(ar/(c*c)*3),1,4000).astype(int);R=np.repeat(np.arange(len(F)),k);rs=np.random.RandomState(1);u=rs.rand(len(R));v=np.sqrt(rs.rand(len(R)));pt=tri[R,0]*(1-v)[:,None]+tri[R,1]*(v*(1-u))[:,None]+tri[R,2]*(u*v)[:,None]
pt=np.concatenate([pt,tri.reshape(-1,3)]);pi=np.concatenate([I[R],np.repeat(I,3)]);ce=((pt-lo)/c).astype(np.int64)+2;X=300;code=lambda q:(q[:,0]*X+q[:,1])*X+q[:,2]
# which side of each piece can be seen from outside, from 26 directions
fr=np.zeros(n);be=np.zeros(n);nr=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]);sm=pt[:len(R)];sc=S/150
for d in [np.array(q,float) for q in np.ndindex(3,3,3) if q!=(1,1,1)]:
    d=(d-1)/np.linalg.norm(d-1);u=np.cross(d,[1,0,0] if abs(d[1])>.9 else [0,1,0]);u/=np.linalg.norm(u);v=np.cross(d,u);X2=((sm@u)/sc).round().astype(np.int64);Y2=((sm@v)/sc).round().astype(np.int64);co=(X2-X2.min())*4096+Y2-Y2.min();dp=sm@d;order=np.lexsort((-dp,co));_,first=np.unique(co[order],return_index=True);w=R[order[first]];s=nr[w]@d;fr+=np.bincount(I[w],s>0,n);be+=np.bincount(I[w],s<=0,n)
wrong=[i for i in np.argsort(-be) if be[i]>12 and be[i]>1.5*fr[i] and nm(i) not in two and (nopen[i] or vol[i]<=0) and i not in inv];say(not wrong,'BACK TO FRONT','%d pieces show only their back %s'%(len(wrong),some(wrong)),'a game engine shows a hole there. Swap two corners of each triangle, or export with web.mjs, which turns them')
u=np.unique(np.stack([code(ce),pi],1),axis=0);U=u[:,0];V=u[:,1];par=np.arange(n)
def root(a):
    while par[a]!=a:par[a]=par[par[a]];a=par[a]
    return a
first=np.unique(U,return_index=True);rep=dict(zip(first[0].tolist(),V[first[1]].tolist()))
same=np.searchsorted(first[0],U);A1=np.stack([V,V[first[1]][same]],1);pairs=[A1[A1[:,0]!=A1[:,1]]]
cu=first[0];cv=V[first[1]]
for dx in(-1,0,1):
    for dy in(-1,0,1):
        for dz in(-1,0,1):
            s=(dx*X+dy)*X+dz
            if s<=0:continue
            j=np.searchsorted(cu,cu+s);j[j==len(cu)]=0;m=cu[j]==cu+s;pairs.append(np.stack([cv[m],cv[j[m]]],1))
pairs=np.unique(np.concatenate(pairs),axis=0)
for a,b in pairs:
    a,b=root(a),root(b)
    if a!=b:par[a]=b
grp=np.array([root(i) for i in range(n)]);gc=np.bincount(grp,cnt,minlength=n);main=gc.argmax();fl=[i for i in range(n) if grp[i]!=main and not any(x in nm(i).lower() for x in FLY)]
say(not fl,'FLOATING','%d pieces touch nothing (gap over %.1f mm) %s'%(len(fl),c*1000,some(fl)),'push the root into its neighbour, or name the material in --flies if it really hangs free')
hol=[i for i in range(n) if 0<nopen[i]<=max(12,.02*cnt[i]*1.5) and cnt[i]>60 and nopen[i]>=3];print('note   OPEN EDGES: %d pieces with a small hole %s. Close it, or cover it, or check it is a hem'%(len(hol),some(hol)))
if '--person' in A:
    q0=lo[1];Hh=P[:,1].max()-lo[1]
    if abs(lo[1])>=.02*S and hi[2]-lo[2]>hi[1]-lo[1]:l,h,vv=np.stack([l[:,0],l[:,2],-h[:,1]],1),np.stack([h[:,0],h[:,2],-l[:,1]],1),0;q0=lo[2];Hh=hi[2]-lo[2]
    if abs(lo[1])>=.02*S and abs(hi[1])<.02*S and hi[1]-lo[1]>hi[2]-lo[2]:l,h=np.stack([l[:,0],-h[:,1],-h[:,2]],1),np.stack([h[:,0],-l[:,1],-l[:,2]],1);q0=0
    if '--height' in A:Hh=float(opt('--height',0))
    o=np.array([(lo[0]+hi[0])/2 if '--height' not in A else 0,q0,0]);l=(l-o)/Hh;h=(h-o)/Hh;m=(l+h)/2;d=h-l;solid=(nopen==0)&(vol/Hh**3>6e-7)
    for s,w in((1,'left'),(-1,'right')):
        fa=h[:,0] if s>0 else -l[:,0];ne=l[:,0] if s>0 else -h[:,0]
        ok=((fa>.15)&(ne<.02)&(h[:,1]>.72)&(l[:,1]<.8)).any();say(ok,'SHOULDER '+w,'arm or sleeve and chest are '+('one surface' if ok else 'separate pieces'),'make chest and sleeve one surface (table of joints)')
        k=int((solid&(s*m[:,0]>.2)&(m[:,1]>.3)&(m[:,1]<.9)&(d.max(1)<.066)&(d.max(1)>.03)).sum());say(k<3,'HAND '+w,'%d loose finger-sized pieces'%k,'make fingers, palm and forearm one surface (table of joints)')
    k=(solid&(m[:,1]>.87)&(m[:,1]<.97)&(abs(m[:,0])<.012)&(d[:,1]>.022)&(d[:,1]<.06)&(d[:,0]<.035)).any();say(not k,'NOSE','a separate piece stuck on the face' if k else 'part of the face','pull it out of the surface of the head')
print('\nLOOK at each line close up, front and side. It is done when every line has been seen without a fault.')
sz=np.maximum(dim.max(1),1e-9);sk=np.stack([mat,np.round(np.log(sz/S)/np.log(1.6)).astype(int)],1);_,inv2,c2=np.unique(sk,axis=0,return_inverse=True,return_counts=True);inv2=inv2.ravel()
rows=sorted(range(len(c2)),key=lambda k:-sz[inv2==k].max())
for k in rows:
    ix=np.where(inv2==k)[0];i=ix[np.argsort(sz[ix])[len(ix)//2]];p=mid[i];print("%5d x %-28s %8.1f mm  {label:'%s', at:[%.3f,%.3f,%.3f], size:%.3f, turn:%d}"%(len(ix),nm(i)[-28:],sz[i]*1000,nm(i).split('/')[-1],p[0],-p[2],p[1],max(sz[i]*2.2,S*.02),0 if p[2]>=(lo[2]+hi[2])/2 else 180))
print('\nRESULT '+('no fault in the numbers. Now the pictures.' if not bad else '%d faults: %s'%(len(bad),', '.join(bad))));sys.exit(bool(bad))
