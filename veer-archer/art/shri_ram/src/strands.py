# strands.py: flat cards with see-through strands for hair and feather, one small sheet of their own (alpha). Light on triangles, soft at the edges.
import numpy as np
COLS=7;FX=.70 # hair columns fill the left part of the sheet, the feather the right part
def stroke(A,x,y,w,c):
    """soft line on the picture A (h x w x 4), y down; w: width along it, c: colours along it"""
    h,W,_=A.shape;n=int(np.hypot(np.diff(x),np.diff(y)).sum()*1.6)+2;t=np.linspace(0,1,n);k=np.linspace(0,1,len(x));X,Y,R=(np.interp(t,k,q) for q in(x,y,w));C=np.c_[tuple(np.interp(t,np.linspace(0,1,len(c)),c[:,j]) for j in range(3))];m=int(np.ceil(R.max()/2))+1
    for i in range(-m,m+1):
        for j in range(-m,m+1):
            u=np.round(X).astype(int)+i;v=np.round(Y).astype(int)+j;on=(np.hypot(u-X,v-Y)<=np.maximum(R/2,.55))&(u>=0)&(u<W)&(v>=0)&(v<h);A[v[on],u[on],:3]=C[on];A[v[on],u[on],3]=1
def sheet(path,feather,tone,size=1024,XM=.45,VM=1.3):
    """draws the sheet. feather: list of (x, v, width, colours), see crown.py"""
    import bpy
    S=size*2;A=np.zeros((S,S,4));rng=np.random.default_rng(8);cw=S*FX/COLS
    for k in range(COLS):
        m=(k+.5)*cw;n=[95,95,80,80,64,46,22][k]
        for i in range(n):
            t=np.linspace(0,1,40);o=rng.uniform(-1,1);L=rng.uniform(.70,.985) if i>n*.3 else rng.uniform(.55,.85);sp=(.42+.03*k)*cw*(1-.60*np.clip((t*L-.45)/.55,0,1)**1.3);x=m+o*sp+2.5*np.sin(t*7+o*9+i)*(.3+t)+rng.normal(0,.05)*cw*t**3;x=np.clip(x,m-.48*cw,m+.48*cw);g=np.clip((rng.uniform(0,.35) if i<n*.35 else rng.uniform(.35,1.05))+.15*np.sin(t*9+i),0,1.05);stroke(A,x,t*L*S*.995,(3.6+4.4*rng.uniform())*np.clip(1-t**4,.15,1),tone(g))
    x0,x1=S*(FX+.005),S*.995;xm=(x0+x1)/2
    for x,v,w,c in feather:stroke(A,xm+x/XM*(x1-x0)/2,np.clip(v/VM,0,.999)*S,np.broadcast_to(w,np.shape(x))/(2*XM)*(x1-x0),np.asarray(c))
    a=A[:,:,3:];B=np.concatenate([A[:,:,:3]*a,a],2);B=B.reshape(size,2,size,2,4).mean((1,3));al=B[:,:,3:];c=B[:,:,:3]/np.maximum(al,1e-6);f=int(size*FX);mean=[np.average(c[:,q].reshape(-1,3),0,al[:,q].reshape(-1)) for q in(slice(0,f),slice(f,size))];bg=np.zeros_like(c);bg[:,:f]=mean[0];bg[:,f:]=mean[1];c=np.where(al>.02,c,bg)
    srgb=np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055);im=bpy.data.images.new('Strands',size,size,alpha=True);im.alpha_mode='CHANNEL_PACKED';im.pixels.foreach_set(np.concatenate([srgb,al],2)[::-1].astype(np.float32).ravel());im.filepath_raw=path;im.file_format='PNG';im.save()
def material(path,name):
    import bpy
    m=bpy.data.materials.new(name);m.use_nodes=True;t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');i=t.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(path);i.image.name=name+'_strands';t.links.new(i.outputs[0],b.inputs['Base Color']);g=t.nodes.new('ShaderNodeMath');g.operation='GREATER_THAN';g.inputs[1].default_value=.42;t.links.new(i.outputs[1],g.inputs[0]);t.links.new(g.outputs[0],b.inputs['Alpha']);b.inputs['Roughness'].default_value=.52;m.use_backface_culling=False;return m
def cards(name,locks,axis,rows=15,turns=(0,55,-55)):
    """ribbons along the locks: [(points, width, number, phase)]; axis: (x, y) of the middle of the head. Same waves as hair.bundle"""
    import bpy
    from human import unit
    from dress import line
    V=[];F=[];UV=[];N=[];rng=np.random.default_rng(6)
    for P,w,i,ph in locks:
        t=np.linspace(0,1,rows);g=line(np.array(P))(t);d=unit(np.gradient(g,axis=0));L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(g,axis=0),axis=1))];s=unit(np.cross(d,[0,1,0.]));u=np.cross(s,d);T=np.clip((t-.08)/.47,0,1);A=.0088*T*T*(3-2*T);q=L/.086*2*np.pi+ph;g=g+s*(A*np.sin(q))[:,None]+u*(.7*A*np.cos(q))[:,None];out=unit(np.c_[g[:,0]-axis[0],g[:,1]-axis[1],0*t]);sd=unit(np.cross(d,out));ref=unit(out+np.array([0,-1.3,0])*np.clip((axis[1]+.055-g[:,1])/.03,0,1)[:,None]) # hair beside the face is lit from the front
        for k,a in enumerate(turns):
            c=[int(rng.integers(0,4)),int(rng.integers(2,6)),int(rng.integers(4,7))][k];a=np.radians(a+rng.uniform(-12,12));e=sd*np.cos(a)+out*np.sin(a);W=w*(1.75+.25*k)*(.15+.85*np.clip(t*6,0,1));o=len(V);off=out*(.0015*(k==0)+.001)
            for r in range(rows):
                for x in(-1,1):V.append(g[r]+off[r]+e[r]*x*W[r]);UV.append(((c+.5+.49*x)*FX/COLS,1-t[r]*.995));N.append(unit(ref[r]+e[r]*x*.40+[0,0,.25]))
            m_=(rows//2);a_,b_,c_=(np.array(V[o+2*m_+j]) for j in(0,1,2));flip=np.dot(np.cross(b_-a_,c_-a_),ref[m_])<0;f=[(o+2*r,o+2*r+1,o+2*r+3,o+2*r+2) for r in range(rows-1)];F+=[q[::-1] for q in f] if flip else f
    m=bpy.data.meshes.new(name);m.from_pydata([tuple(v) for v in V],[],F);b=bpy.data.objects.new(name,m);bpy.context.scene.collection.objects.link(b);l=m.uv_layers.new(name='UVMap').data
    for q in m.loops:l[q.index].uv=UV[q.vertex_index]
    for p in m.polygons:p.use_smooth=True
    m.normals_split_custom_set_from_vertices([tuple(n) for n in N]);return b
def heal(names):
    """places of the baked sheet that no ray reached (pure black in the colour sheet) take the look of their surroundings"""
    import bpy
    n=bpy.data.images[names[1]];h,w=n.size[1],n.size[0];get=lambda i:(lambda a:(i.pixels.foreach_get(a),a.reshape(h,w,4))[1])(np.empty(h*w*4,np.float32));I=[get(bpy.data.images[k]) for k in names];miss=I[0][:,:,:3].max(2)<.004;deep=(I[1][:,:,2]<.30)&(I[2][:,:,0]<.02);bad0=miss|deep;bad=bad0.copy()
    for _ in range(3):bad=bad|np.roll(bad,1,0)|np.roll(bad,-1,0)|np.roll(bad,1,1)|np.roll(bad,-1,1)
    for A in I:
        lv=[(A*(~bad)[:,:,None],(~bad).astype(np.float32))]
        while lv[-1][0].shape[0]>8:a,c=lv[-1];s=a.shape[0]//2;lv.append((a.reshape(s,2,s,2,4).sum((1,3)),c.reshape(s,2,s,2).sum((1,3))))
        f=lv[-1][0]/np.maximum(lv[-1][1],1e-6)[:,:,None]
        for a,c in lv[-2::-1]:f=np.repeat(np.repeat(f,2,0),2,1);k=c>0;f[k]=(a/np.maximum(c,1e-6)[:,:,None])[k]
        if A is I[0]:bad_=bad&(miss|(f[:,:,:3].mean(2)>.30)) # deep pixels are only wrong where bright skin lies round them, not between strands of hair
        A[bad_]=f[bad_]
    for k,A in zip(names,I):i=bpy.data.images[k];A[:,:,3]=1;i.pixels.foreach_set(A.astype(np.float32).ravel());i.update();i.filepath_raw=i.filepath_raw.replace('.png','_healed.png') if '_healed' not in i.filepath_raw else i.filepath_raw;i.save()
    print('P healed',int(bad0.sum()),'of',h*w,flush=True)
