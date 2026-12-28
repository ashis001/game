# Builds the rocks, cliffs, trees and water plants of the new look and writes them as .glb files.
import numpy as np, json, struct
O='assets/vale/'
def glb(name,parts): # parts: name -> (verts, normals, uv, colour rgba, triangles)
    bins=b''; acc=[];views=[];prims=[];mats=[]
    def add(a,typ,ct,tgt,mm=False):
        nonlocal bins
        while len(bins)%4: bins+=b'\0'
        b=a.tobytes(); views.append({'buffer':0,'byteOffset':len(bins),'byteLength':len(b),'target':tgt}); bins+=b
        d={'bufferView':len(views)-1,'componentType':ct,'count':len(a),'type':typ}
        if mm: d['min']=a.min(0).tolist(); d['max']=a.max(0).tolist()
        acc.append(d); return len(acc)-1
    for k,(v,n,u,c,t) in parts.items():
        v,n,u,c=[np.asarray(q,np.float32) for q in (v,n,u,c)]; t=np.asarray(t,np.uint32).reshape(-1)
        prims.append({'attributes':{'POSITION':add(v,'VEC3',5126,34962,True),'NORMAL':add(n,'VEC3',5126,34962),'TEXCOORD_0':add(u,'VEC2',5126,34962),'COLOR_0':add(c,'VEC4',5126,34962)},'indices':add(t,'SCALAR',5125,34963),'material':len(mats)}); mats.append({'name':k})
    while len(bins)%4: bins+=b'\0'
    j=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0,'name':name}],'meshes':[{'name':name,'primitives':prims}],'materials':mats,'accessors':acc,'bufferViews':views,'buffers':[{'byteLength':len(bins)}]}).encode()
    j+=b' '*(-len(j)%4); open(O+name+'.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(bins))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(bins),0x004E4942)+bins)
    print(name,sum(len(np.asarray(p[4]).reshape(-1))//3 for p in parts.values()),'triangles')
def merge(l):
    o=[[],[],[],[],[]];k=0
    for v,n,u,c,t in l:
        for i,a in enumerate((v,n,u,c)): o[i].append(np.asarray(a,float))
        o[4].append(np.asarray(t).reshape(-1,3)+k); k+=len(v)
    return [np.concatenate(a) for a in o]
def ico(k):
    p=(1+5**.5)/2; v=[(-1,p,0),(1,p,0),(-1,-p,0),(1,-p,0),(0,-1,p),(0,1,p),(0,-1,-p),(0,1,-p),(p,0,-1),(p,0,1),(-p,0,-1),(-p,0,1)]; v=[np.array(a)/np.linalg.norm(a) for a in v]
    f=[(0,11,5),(0,5,1),(0,1,7),(0,7,10),(0,10,11),(1,5,9),(5,11,4),(11,10,2),(10,7,6),(7,1,8),(3,9,4),(3,4,2),(3,2,6),(3,6,8),(3,8,9),(4,9,5),(2,4,11),(6,2,10),(8,6,7),(9,8,1)]
    for _ in range(k):
        c={};g=[]
        def m(a,b):
            q=(min(a,b),max(a,b))
            if q not in c: w=v[a]+v[b]; v.append(w/np.linalg.norm(w)); c[q]=len(v)-1
            return c[q]
        for a,b,d in f: x,y,z=m(a,b),m(b,d),m(d,a); g+=[(a,x,z),(b,y,x),(d,z,y),(x,y,z)]
        f=g
    return np.array(v),np.array(f)
def normals(v,f):
    n=np.zeros_like(v); q=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
    for i in range(3): np.add.at(n,f[:,i],q)
    return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
def hull(r,scale,k=4,planes=13,soft=.055,upright=0.,flat=.75): # a chiselled stone: soft meeting of flat faces
    d,f=ico(k); N=r.normal(size=(planes,3)); N[:,1]*=1-upright; N/=np.linalg.norm(N,axis=1,keepdims=True); D=r.uniform(.74,1.0,planes)
    N=np.vstack([N,[[0,1,0],[0,-1,0]]]); D=np.append(D,[flat,.8]); c=np.maximum(d@N.T,1e-3); R=D/c; m=R.min(1,keepdims=True); w=np.exp(-(R-m)/soft); rad=(m[:,0]-soft*np.log(w.sum(1))*.6)
    s=np.sort(R,1); edge=np.exp(-(s[:,1]-s[:,0])/.05)
    for _ in range(3): q=r.normal(size=3)*2.6; rad+=.016*np.sin(d@q*2+r.random()*6)
    v=d*rad[:,None]*np.asarray(scale); n=normals(v,f); h=(v[:,1]-v[:,1].min())/np.ptp(v[:,1])
    col=np.stack([edge,np.clip(.42+.75*h,0,1),np.full(len(v),r.random()),np.ones(len(v))],1); return v,n,np.zeros((len(v),2)),col,f
def rock(name,seed,scale,sub=2):
    r=np.random.default_rng(seed); l=[hull(r,scale,planes=12)]
    for i in range(sub):
        a=r.random()*6.28; k=r.uniform(.32,.55); q=list(hull(r,np.array(scale)*k,k=3,planes=10)); q[0]=q[0]+np.array([np.cos(a)*scale[0]*.95,-scale[1]*(.82-k),np.sin(a)*scale[2]*.95]); l.append(q)
    m=merge(l); m[0][:,1]+=scale[1]*.45; glb(name,{'stone':m})
rock('rock0',1,(1.0,.78,.86)); rock('rock1',2,(.8,1.25,.75)); rock('rock2',5,(1.35,.62,.95),3); rock('rock3',8,(.95,.95,1.0),1)
def cliff(name,seed,w,h,cols): # a wall of standing stone columns, z+ is the front
    r=np.random.default_rng(seed); l=[]
    for row in range(2):
        for i in range(cols):
            x=(i+.5)/cols*w-w/2+r.normal(0,.2); s=w/cols*r.uniform(.62,.9); hh=h*(r.uniform(.62,1.0) if row==0 else r.uniform(.34,.6)); q=list(hull(r,(s,hh*.56,s*r.uniform(.8,1.1)),k=3,planes=16,upright=.86,soft=.04,flat=.86)); q[0]=q[0]+np.array([x+(row*.5*w/cols),hh*.46,(row*1.5-.2)+r.normal(0,.3)]); q[3][:,1]=np.clip(.35+.75*(q[0][:,1]/h),0,1); l.append(q)
    glb(name,{'stone':merge(l)})
cliff('cliff0',21,9,7.5,6); cliff('cliff1',22,7,5.5,5); cliff('cliff2',23,11,10.5,7)
# ------------------------------------------------ trees
def frame(y): x=np.cross(y,[.31,.1,.94]); x/=np.linalg.norm(x); return x,np.cross(x,y)
def tube(P,rad,sides,r,root=0.,fins=5,flex=1.):
    P=np.array(P,float); V=[];N=[];U=[];C=[];T=[];L=0;ph=r.random()*6
    for i in range(len(P)):
        y=P[min(i+1,len(P)-1)]-P[max(i-1,0)]; y/=np.linalg.norm(y); x,z=frame(y)
        if i: L+=np.linalg.norm(P[i]-P[i-1])
        for k in range(sides+1):
            a=2*np.pi*k/sides; d=x*np.cos(a)+z*np.sin(a); fin=max(np.cos(a*fins+ph),0)**2*root*np.exp(-L*1.1); V.append(P[i]+d*(rad[i]+fin)); N.append(d); U.append((k/sides*max(1,round(rad[0]*4)),L*.35)); C.append((.35+.65*np.clip(P[i][1]/2.5,0,1),0,.5,1))
    s=sides+1
    for i in range(len(P)-1):
        for k in range(sides): a=i*s+k; T+=[(a,a+1,a+s),(a+1,a+s+1,a+s)]
    return V,N,U,C,T
def curve(a,b,sag,r,n=5): # a bough that grows out and then up
    a,b=np.array(a,float),np.array(b,float); t=np.linspace(0,1,n)[:,None]; m=(a+b)/2+np.array([(b-a)[0]*.18,-sag,(b-a)[2]*.18])+r.normal(0,.08,3)*np.linalg.norm(b-a)*.4; return (1-t)**2*a+2*t*(1-t)*m+t*t*b
def puff(cen,R,n,size,crown,cr,r,flat=.72,low=.25): # one cloud of leaves: cards sitting on a flattened ball, lit like the ball
    V=[];N=[];U=[];C=[];T=[]; cen=np.array(cen,float); ga=np.pi*(3-5**.5); off=r.random()*6
    for i in range(n):
        y=1-(i+.5)/n*(2-low); q=np.sqrt(max(1-y*y,0)); a=i*ga+off; d=np.array([np.cos(a)*q,y,np.sin(a)*q]); d+=r.normal(0,.12,3); d/=np.linalg.norm(d); p=cen+d*np.array([R,R*flat,R])*r.uniform(.72,1.02)
        f=d+r.normal(0,.42,3); f/=np.linalg.norm(f); x,z=frame(f); w=r.random()*6.28; x,z=x*np.cos(w)+z*np.sin(w),z*np.cos(w)-x*np.sin(w); s=size*r.uniform(.8,1.25); x=x*s; z=z*s
        nn=d*.75+(p-np.array(crown))/cr*.55; nn[1]+=.12; nn/=np.linalg.norm(nn); hi=np.clip((p[1]-crown[1])/cr*.5+.5,0,1); ao=np.clip(.30+.45*hi+.34*(d[1]*.5+.5),0,1); rnd=r.random(); k=len(V)
        for sx,sz in((-1,-1),(1,-1),(-1,1),(1,1)): V.append(p+x*sx+z*sz); N.append(nn); U.append((sx*.5+.5,.5-sz*.5)); C.append((ao,rnd,1,1))
        T+=[(k,k+1,k+2),(k+1,k+3,k+2)]
    return V,N,U,C,T
def heart(cen,R,flat): # the dark inside, so no sky shines through
    d,f=ico(1); v=d*np.array([R,R*flat,R])*.72+np.array(cen); return v,d,np.full((len(v),2),.5),np.tile([.10,.5,0,1],(len(v),1)),f
def tree(name,seed,h,trunk,limbs,reach,ball,fork,cards,size,flat=.72,lean=.6,roots=.5,layers=1,drop=0):
    r=np.random.default_rng(seed); wood=[];lv=[]; lx=r.normal(0,lean,2); top=np.array([lx[0],h*fork,lx[1]]); P=[np.array([0,-.35,0]),np.array([0,.25,0]),top*.35+r.normal(0,.08,3)*[1,0,1],top*.7+r.normal(0,.12,3)*[1,0,1],top]
    wood.append(tube(P,[trunk*1.25,trunk*1.08,trunk*.86,trunk*.74,trunk*.62],11,r,root=trunk*roots)); balls=[]
    for k in range(limbs):
        a=k*2*np.pi/limbs+r.normal(0,.25); lay=k%layers if layers>1 else 0; e=np.array([np.cos(a)*reach*r.uniform(.75,1.1),0,np.sin(a)*reach*r.uniform(.75,1.1)])*(1-.25*lay)+[top[0],h*r.uniform(.70,.84)+lay*h*.10,top[2]]; b=P[3]*.4+top*.6 if k%2 else top
        c=curve(b-[0,.1,0],e,h*.035,r); wood.append(tube(c,np.linspace(trunk*.46,trunk*.13,5),7,r)); balls.append((e+[0,ball*.18,0],ball*r.uniform(.82,1.12)))
        if reach>1.8:
            s=c[2]+ (c[3]-c[2])*.4; e2=s+np.array([np.cos(a+.9),.55,np.sin(a+.9)])*reach*.42; wood.append(tube(curve(s,e2,.1,r,4),np.linspace(trunk*.2,trunk*.08,4),5,r)); balls.append((e2+[0,ball*.15,0],ball*r.uniform(.62,.8)))
    balls.append((np.array([top[0],h-ball*flat*.62,top[2]]),ball*1.12)); wood.append(tube([top-[0,.2,0],balls[-1][0]],[trunk*.5,trunk*.12],7,r)); cen=np.mean([b[0] for b in balls],0); cr=max(np.linalg.norm(b[0]-cen)+b[1] for b in balls)
    for p,R in balls: lv.append(heart(p,R,flat)); lv.append(puff(p,R,int(cards*(R/ball)**2),size,cen,cr,r,flat))
    for k in range(drop): # hanging roots of a banyan
        p,R=balls[r.integers(len(balls)-1)]; q=p+r.normal(0,R*.35,3)*[1,0,1]; q[1]-=R*.3; y1=-.2 if k%2==0 else q[1]*r.uniform(.35,.6); wood.append(tube([q,[q[0]+.05,(q[1]+y1)/2,q[2]],[q[0]+.02,y1,q[2]+.03]],[.035,.045,.05 if k%2==0 else .015],5,r))
    glb(name,{'bark':merge(wood),'leaf':merge(lv)})
tree('tree0',3,7.4,.34,5,2.3,1.75,.42,92,.62,roots=1.0)          # mango: full and round
tree('tree1',4,9.0,.30,6,2.6,1.55,.50,80,.60,lean=.9,layers=2)    # taller, two storeys of crown
tree('tree2',6,6.2,.24,4,1.7,1.45,.38,84,.55,lean=1.0)            # smaller, leaning
tree('tree3',7,9.6,.66,8,4.3,2.05,.36,96,.74,flat=.62,roots=1.3,drop=16) # banyan
tree('tree4',9,8.2,.24,6,3.4,1.35,.62,74,.52,flat=.42,lean=1.1)   # rain tree: flat umbrella crown
tree('tree5',11,5.0,.12,3,.9,1.05,.45,62,.45,lean=.7)             # young tree
def bush(name,seed,n,R,size,cards):
    r=np.random.default_rng(seed); l=[]; B=[(np.array([r.normal(0,R*.62),R*r.uniform(.42,.66),r.normal(0,R*.62)]),R*r.uniform(.55,.85)) for _ in range(n)]
    for p,q in B: l+= [heart(p,q,.8),puff(p,q,int(cards*(q/R)**2*1.6),size,(0,R*.4,0),R*1.7,r,.8,low=.7)]
    glb(name,{'leaf':merge(l)})
bush('bush0',31,4,.85,.36,60); bush('bush1',32,3,.65,.30,50); bush('bush2',33,6,1.05,.40,56)
# ------------------------------------------------ willow curtain is made of long cards hanging down
def willow(name,seed,h):
    r=np.random.default_rng(seed); wood=[];V=[];N=[];U=[];C=[];T=[]; top=np.array([.5,h*.55,.2]); wood.append(tube([[0,-.3,0],[0,.3,0],[.15,h*.25,.05],top],[.42,.36,.28,.22],10,r,root=.3)); cen=np.array([.5,h*.72,.2])
    for k in range(9):
        a=k*.7+r.normal(0,.2); e=top+np.array([np.cos(a)*2.5,h*.30,np.sin(a)*2.5])*r.uniform(.6,1); wood.append(tube(curve(top-[0,.2,0],e,-.3,r),np.linspace(.15,.04,5),6,r))
    lv=[heart(cen+[0,.2,0],2.2,.5),puff(cen+[0,.2,0],2.7,150,.55,cen,3.2,r,.5,low=.9)]
    for i in range(210):
        a=r.random()*6.283; q=3.0*np.sqrt(r.uniform(.35,1)); y=cen[1]+.55-(q/3.0)**2*.7; L=r.uniform(1.4,3.4)*(q/3); s=r.uniform(.24,.4); d=np.array([np.cos(a),0,np.sin(a)]); x=np.array([-d[2],0,d[0]])*s; p=cen*[1,0,1]+d*q+[0,y,0]; b=p+d*.25-[0,L,0]; k=len(V); rnd=r.random(); n=(d+[0,.25,0]); n/=np.linalg.norm(n)
        for m,(o,ao) in enumerate(((p,1.),((p+b)/2+d*.12,.8),(b,.55))):
            for sx in(-1,1): V.append(o+x*sx); N.append(n); U.append((sx*.5+.5,m*.5)); C.append((ao*.95,rnd,1,1))
        T+=[(k,k+1,k+2),(k+1,k+3,k+2),(k+2,k+3,k+4),(k+3,k+5,k+4)]
    glb(name,{'bark':merge(wood),'leaf':merge(lv),'strand':[V,N,U,C,T]})
willow('willow',41,6.0)
# ------------------------------------------------ small plants: colour in the vertices (r light, g kind: 0 leaf, 1 petal, .5 middle)
def tuft(name,seed,blades,lo,hi,w,rad,head=0):
    r=np.random.default_rng(seed); V=[];N=[];U=[];C=[];T=[]
    for i in range(blades):
        a=r.random()*6.28; p=np.array([r.normal(0,rad),0,r.normal(0,rad)]); h=r.uniform(lo,hi); s=np.array([np.cos(a),0,np.sin(a)])*w*r.uniform(.7,1.2); b=np.array([-np.sin(a),0,np.cos(a)])*h*r.uniform(.15,.5); k=len(V); g=r.random(); H=head and r.random()<head
        for t,q in((0,1),(.45,.9),(.8,.55),(1,0)):
            m=p+[0,h*(t-.12*t*t),0]+b*t*t
            for sx in((-1,1) if t<1 else (0,)): V.append(m+s*sx*q); N.append((0,1,0)); U.append((sx*.5+.5,t)); C.append((t,0,g,1))
        T+=[(k,k+1,k+2),(k+1,k+3,k+2),(k+2,k+3,k+4),(k+3,k+5,k+4),(k+4,k+5,k+6)]
        if H: # a brown seed head
            m=V[k+6]; j=len(V); ss=s/np.linalg.norm(s)*.022
            for y in(-.10,.16):
                for sx in(-1,1): V.append(m+ss*sx+[0,y,0]); N.append((0,1,0)); U.append((0,1)); C.append((1,.75,g,1))
            T+=[(j,j+1,j+2),(j+1,j+3,j+2)]
    glb(name,{'plant':(V,N,U,C,T)})
tuft('grass',51,13,.20,.52,.021,.17); tuft('grass_far',52,6,.26,.50,.045,.20); tuft('reeds',53,16,.8,1.7,.022,.20,head=.35)
def flowers(name,seed,stems,h,petals,pr,cup):
    r=np.random.default_rng(seed); V=[];N=[];U=[];C=[];T=[]
    for i in range(stems):
        p=np.array([r.normal(0,.20),0,r.normal(0,.20)]); hh=h*r.uniform(.6,1.15); top=p+[r.normal(0,.06),hh,r.normal(0,.06)]; k=len(V); g=r.random()
        for m,t in((p,0),(top,.8)):
            for sx in(-1,1): V.append(m+np.array([sx*.007,0,0])); N.append((0,1,0)); U.append((0,t)); C.append((t,0,g,1))
        T+=[(k,k+1,k+2),(k+1,k+3,k+2)]; tl=r.normal(0,.30,3); tl[1]=1; tl/=np.linalg.norm(tl); x,z=frame(tl)
        for q in range(petals):
            a=q*6.283/petals+g; d=x*np.cos(a)+z*np.sin(a); s=np.cross(tl,d)*pr*.36; k=len(V); 
            for m,l in((top,.65),(top+d*pr*.6+s+tl*cup*pr*.4,.9),(top+d*pr*.6-s+tl*cup*pr*.4,.9),(top+d*pr+tl*cup*pr*.5,1.)): V.append(m); N.append(tl); U.append((0,hh/h)); C.append((l,1,g,1))
            T+=[(k,k+1,k+2),(k+1,k+3,k+2)]
        k=len(V); V.append(top+tl*.012); N.append(tl); U.append((0,1)); C.append((1,.5,g,1))
        for q in range(5): a=q*6.283/5; V.append(top+(x*np.cos(a)+z*np.sin(a))*pr*.26+tl*.008); N.append(tl); U.append((0,1)); C.append((.9,.5,g,1))
        T+=[(k,k+1+q,k+1+(q+1)%5) for q in range(5)]
    glb(name,{'plant':(V,N,U,C,T)})
flowers('daisy',61,7,.40,7,.062,.25); flowers('bell',62,8,.55,5,.05,1.1)
def lotus(name,seed): # pads and blossoms lying on the water
    r=np.random.default_rng(seed); V=[];N=[];U=[];C=[];T=[]
    for i in range(8):
        a=r.random()*6.28; q=1.25*np.sqrt(r.random()); o=np.array([np.cos(a)*q,.012+i*.004,np.sin(a)*q]); R=r.uniform(.20,.40); cut=r.random()*6.28; k=len(V); g=r.random(); V.append(o); N.append((0,1,0)); U.append((0,0)); C.append((.55,0,g,1))
        for m in range(17): b=cut+.22+m/16*(6.283-.44); V.append(o+[np.cos(b)*R,.02+.012*np.sin(b*5),np.sin(b)*R]); N.append((0,1,0)); U.append((0,0)); C.append((.9,0,g,1))
        T+=[(k,k+2+m,k+1+m) for m in range(16)]
    for i in range(2):
        a=r.random()*6.28; o=np.array([np.cos(a)*.75,.05,np.sin(a)*.75])
        for ring,(cnt,R,up) in enumerate(((9,.20,.35),(8,.17,.95),(6,.11,1.7))):
            for q in range(cnt):
                b=q*6.283/cnt+ring*.4; d=np.array([np.cos(b),0,np.sin(b)]); s=np.array([-d[2],0,d[0]])*R*.33; k=len(V); m1=o+d*R*.55+[0,up*R*.45,0]; tip=o+d*R*(1. if ring<2 else .8)+[0,up*R*1.05,0]; n=(d*.4+[0,1,0]); n/=np.linalg.norm(n)
                for m,l in((o,.55),(m1+s,.85),(m1-s,.85),(tip,1.)): V.append(m); N.append(n); U.append((0,0)); C.append((l,1,r.random()*.3+ring*.2,1))
                T+=[(k,k+1,k+2),(k+1,k+3,k+2)]
        k=len(V); V.append(o+[0,.12,0]); N.append((0,1,0)); U.append((0,0)); C.append((1,.5,.5,1))
        for q in range(6): b=q*1.047; V.append(o+[np.cos(b)*.05,.10,np.sin(b)*.05]); N.append((0,1,0)); U.append((0,0)); C.append((.9,.5,.5,1))
        T+=[(k,k+1+(q+1)%6,k+1+q) for q in range(6)]
    glb(name,{'plant':(V,N,U,C,T)})
lotus('lotus',71)
def fern(name,seed):
    r=np.random.default_rng(seed); V=[];N=[];U=[];C=[];T=[]
    for i in range(9):
        a=i*.698+r.normal(0,.15); d=np.array([np.cos(a),0,np.sin(a)]); s=np.array([-d[2],0,d[0]]); L=r.uniform(.6,.95); g=r.random(); pt=lambda t:d*L*t*(1-.12*t)+np.array([0,L*(1.15*t-1.05*t*t),0])
        for m in range(1,13):
            t=m/13; p=pt(t); w=L*.30*np.sin(np.pi*min(t*1.02,1)**.7)*1.0
            for sx in(-1,1): k=len(V); e=p+s*sx*w+d*w*.35-[0,w*.22,0]; f=d*L*.034; [ (V.append(x),N.append((0,1,0)),U.append((0,t)),C.append((c,0,g,1))) for x,c in((p-f,.35+.4*t),(p+f,.4+.45*t),(e,.75+.25*t)) ]; T+=[(k,k+1,k+2)]
    glb(name,{'plant':(V,N,U,C,T)})
fern('fern',81)
def bloom(name): # one lotus flower to pick up: it gives health back
    V=[];N=[];U=[];C=[];T=[]
    for ring,(cnt,R,up) in enumerate(((8,.24,.30),(8,.22,.80),(7,.18,1.35),(5,.12,2.1))):
        for q in range(cnt):
            b=q*6.283/cnt+ring*.39; d=np.array([np.cos(b),0,np.sin(b)]); s=np.array([-d[2],0,d[0]])*R*.36; n=d*.35+[0,1,0]; n/=np.linalg.norm(n); k=len(V)
            for m,l in((np.zeros(3),.50),(d*R*.5+[0,up*R*.35,0]+s,.80),(d*R*.5+[0,up*R*.35,0]-s,.80),(d*R*.95+[0,up*R,0],1.)): V.append(m); N.append(n); U.append((0,0)); C.append((l,1,ring*.3,1))
            T+=[(k,k+1,k+2),(k+1,k+3,k+2)]
    k=len(V); V.append([0,.10,0]); N.append((0,1,0)); U.append((0,0)); C.append((1,.5,.5,1))
    for q in range(8): b=q*.7854; V.append([np.cos(b)*.055,.085,np.sin(b)*.055]); N.append((0,1,0)); U.append((0,0)); C.append((.9,.5,.5,1))
    T+=[(k,k+1+(q+1)%8,k+1+q) for q in range(8)]
    glb(name,{'plant':(V,N,U,C,T)})
bloom('lotus_bloom')
