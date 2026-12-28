# check_rig.py original.glb rigged.glb : own reader, plays every movement on every point and measures
import json,struct,sys,numpy as np
def load(p):
    d=open(p,'rb').read();n=struct.unpack('<I',d[12:16])[0];J=json.loads(d[20:20+n]);b=d[28+n:]
    def acc(i):
        a=J['accessors'][i];v=J['bufferViews'][a['bufferView']];c={'SCALAR':1,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']];return np.frombuffer(b,{5126:'<f4',5125:'<u4',5121:'u1'}[a['componentType']],a['count']*c,v['byteOffset']).reshape(-1,c)
    return J,acc
J0,a0=load(sys.argv[1]);J,acc=load(sys.argv[2]);nod=J['nodes'];jn=J['skins'][0]['joints'];ib=acc(J['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1);par={c:i for i,o in enumerate(nod) for c in o.get('children',[])}
def mat(t,q):
    x,y,z,w=np.array(q)/np.linalg.norm(q);M=np.eye(4);M[:3,:3]=[[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]];M[:3,3]=t;return M
def pal(over):
    W={}
    for i in jn:M=mat(over.get((i,'translation'),nod[i]['translation']),over.get((i,'rotation'),nod[i]['rotation']));W[i]=W[par[i]]@M if i in par else M
    return np.array([W[i]@ib[k] for k,i in enumerate(jn)])
G={o['name']:J['meshes'][o['mesh']]['primitives'][0]['attributes'] for o in nod if 'mesh' in o}
def skin(P,at):
    p=acc(at['POSITION']);j=acc(at['JOINTS_0']);w=acc(at['WEIGHTS_0']);h=np.c_[p,np.ones(len(p))];return np.einsum('vk,vkij,vj->vi',w,P[j],h)[:,:3]
P=pal({});print('rest pose moved by at most %.4f mm'%(1000*max(np.abs(skin(P,a)-acc(a['POSITION'])).max() for a in G.values())))
print('weights add to 1 within %.1e'%max(np.abs(acc(a['WEIGHTS_0']).sum(1)-1).max() for a in G.values()),'| points without a bone:',sum((acc(a['WEIGHTS_0']).max(1)<=0).sum() for a in G.values()))
for a in J['animations']:
    S=a['samplers'];T=acc(S[0]['input']).ravel();ch=[((c['target']['node'],c['target']['path']),acc(S[c['sampler']]['output'])) for c in a['channels']];lo=9;sl=[]
    prev=None
    for f in range(len(T)):
        P=pal({k:v[f] for k,v in ch});cur={s:skin(P,G[s]) for s in('ShoeLeft','ShoeRight')};lo=min(lo,min(c[:,1].min() for c in cur.values()))
        if prev is not None:
            low=min(((c[:,1]+prev[s][:,1]).min(),s) for s,c in cur.items())[1];k=(cur[low][:,1]<.0012)&(prev[low][:,1]<.0012)
            if k.sum()>5:sl.append((cur[low][k,2]-prev[low][k,2]).mean()/(T[f]-T[f-1]))
        prev=cur
    sl=np.array(sl);print(*([np.round(sl,2)] if '-v' in sys.argv else []));print(a['name'],'lowest sole %.1f mm'%(lo*1000),'| planted foot speed %.3f m/s, spread %.3f'%(sl.mean(),sl.std()))
