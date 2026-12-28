import numpy as np,sys
from collections import Counter
m=sys.argv[1];p=np.fromfile(m+'/Hands.p','<f4').reshape(-1,3);s=np.fromfile(m+'/Hands.s','<i4');f=np.fromfile(m+'/Hands.f','<i4')
A=np.array([.122,.022,1.058]);D=np.array([.72,0,-.69]);D/=np.linalg.norm(D)
for side in(1,-1):
    q=p*[side,1,1];o=[]
    for c0 in(2.1,2.2,2.3,2.4,2.5):
        keep=((q-A)@D>.381+c0*.0385)&(q[:,0]>0);par=list(range(len(p)))
        def F(a):
            while par[a]!=a:par[a]=par[par[a]];a=par[a]
            return a
        i=0
        for n in s:
            k=[v for v in f[i:i+n] if keep[v]];i+=n
            for v in k[1:]:par[F(v)]=F(k[0])
        o.append((c0,sum(x>30 for x in Counter(F(v) for v in np.where(keep)[0]).values())))
    print('left ' if side>0 else 'right',o,'(knuckle 1.8, first joint about 2.55, 4 = all fingers apart)')
h=p[p[:,0]>0];g=p[p[:,0]<0]*[-1,1,1];print('left and right differ by',round(1000*max(np.abs(np.sort(h[:,k])-np.sort(g[:,k])).max() for k in range(3)),4),'mm')
