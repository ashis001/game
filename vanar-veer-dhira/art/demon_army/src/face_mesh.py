# face_mesh.py: eyes, lids, gums, teeth and tongue as one small mesh. Its colours are palette numbers in the UV map (u = number / 16); the game holds the palettes (life.gd).
PUPIL,IRIS,RING,WHITE,LID,GUM,TOOTH,TONGUE,DEEP=range(9);fv,ff,fu,fw=[],[],[],[]
def add(v,f,c,bone):
    n=len(fv);fv.extend([tuple(map(float,q)) for q in v]);ff.extend([tuple(int(i)+n for i in q) for q in f]);fu.extend(c if isinstance(c,list) else [c]*len(f));fw.extend(bone if isinstance(bone,list) else [bone]*len(v))
def ball(c,r,d,bone,rings,col,seg_=16,cut=None,flat=1.):
    """rings: angles from the looking direction d; col: palette number between two rings"""
    d=unit(d);s_=unit(np.cross(d,(0,0,1)));u_=np.cross(s_,d);v=[c+d*r*math.cos(a)+(s_*math.cos(b_)*flat+u_*math.sin(b_))*r*math.sin(a) for a in rings for b_ in np.arange(seg_)*2*math.pi/seg_];f,cc=[],[]
    for i in range(len(rings)-1):
        for j in range(seg_):q=(i*seg_+j,(i+1)*seg_+j,(i+1)*seg_+(j+1)%seg_,i*seg_+(j+1)%seg_);f.append(q);cc.append(col[i])
    add(v,f,cc,bone)
def lid(c,r,d,bone,lo,hi,n=7,seg_=12):
    """part of a shell round the eye that turns about the line from corner to corner; lo..hi: angle over the looking direction"""
    d=unit(d);s_=unit(np.cross(d,(0,0,1)));u_=np.cross(s_,d);v=[c+r*(s_*math.cos(a)+(d*math.cos(e)+u_*math.sin(e))*math.sin(a)) for e in np.linspace(lo,hi,n) for a in np.linspace(.02,math.pi-.02,seg_)];f=[(i*seg_+j,i*seg_+j+1,(i+1)*seg_+j+1,(i+1)*seg_+j) for i in range(n-1) for j in range(seg_-1)];add(v,f,LID,bone);e=lo if abs(lo)<abs(hi) else hi # a thick edge
    a_=np.linspace(.02,math.pi-.02,seg_);o_=lambda q,ee:c+r*q*(s_[None]*np.cos(a_)[:,None]+(d*math.cos(ee)+u_*math.sin(ee))[None]*np.sin(a_)[:,None]);add([*o_(1,e),*o_(.93,e)],[(j,j+1,seg_+j+1,seg_+j) for j in range(seg_-1)]+[(j,seg_+j,seg_+j+1,j+1) for j in range(seg_-1)],LID,bone)
import math
SLIT=NAME in('LizardWarrior','Hellhound','Gargoyle')
for a,x_ in SIDES:
    c,d=EYES[a];c=F(c);r_=fc['eye'][3]*k;ball(c,r_,d,a+'Eye',[.001,.10,.24,.42,.56,.72,1.1,1.6,2.2,3.13],[PUPIL,PUPIL if not SLIT else IRIS,IRIS,IRIS,RING,WHITE,WHITE,WHITE,WHITE])
    if SLIT:dd=unit(d);s_=unit(np.cross(dd,(0,0,1)));u_=np.cross(s_,dd);A_=np.linspace(0,2*math.pi,13)[:-1];pt=lambda q:[c+r_*1.012*unit(dd+s_*.11*q*math.cos(b_)+u_*.50*q*math.sin(b_)) for b_ in A_];add([c+dd*r_*1.02,*pt(1)],[(0,1+j,1+(j+1)%12) for j in range(12)],PUPIL,a+'Eye')
    lid(c,r_*1.09,d,a+'Lid',fc['lid'][0],2.6);lid(c,r_*1.07,d,'Head',-2.6,-.42)
if LIP:
    Q=LOOP;m0=np.array([cx,fc['corner'],0.]);m0=F([cx,fc['corner'],float(fc['line'](0.,fc['corner']))]);an_=np.arctan2(Q[:,0]-m0[0],-(Q[:,1]-m0[1]));N_=33;G=np.linspace(an_.min(),an_.max(),N_);rad=np.linalg.norm((Q-m0)[:,:2],axis=1);ring=[]
    for g in G: # one clean curve along the lips, a little inside them
        w_=np.exp(-((an_-g)/.07)**2)+1e-9;R_=float((w_*rad).sum()/w_.sum());h_=float((w_*Q[:,2]).sum()/w_.sum());ring.append(np.array([m0[0]+math.sin(g)*R_,m0[1]-math.cos(g)*R_,h_]))
    ring=np.array(ring);size=float(rad.max());chin_=F(np.add(fc['chin'],(cx,0,0)));dn=max(.25*(m0[2]-chin_[2]),.10*size);up_=.28*size
    def dome(sg,h_,bone,back_=.0):
        L_=[(.965,0,GUM),(.90,.25,GUM),(.74,.75,DEEP),(.45,1.,DEEP),(.02,1.,DEEP)];v=[];f=[];cc=[];n=N_
        for q,z_,_ in L_:v+=[np.array([m0[0]+(p_[0]-m0[0])*q,m0[1]+(p_[1]-m0[1])*q+back_,p_[2]+sg*h_*z_]) for p_ in ring]
        for i in range(len(L_)-1):
            for j in range(n-1):q=(i*n+j,i*n+j+1,(i+1)*n+j+1,(i+1)*n+j);f+=[q if sg<0 else q[::-1]];cc+=[L_[i+1][2]]
        add(v,f,cc,bone)
    dome(1,up_*.55,'Head');dome(-1,dn,'Jaw')
    A0,A1=ring[0],ring[-1];n=9;top=[A0+(A1-A0)*i/(n-1)+np.array([0,.004,up_*.5*math.sin(math.pi*i/(n-1))]) for i in range(n)];bot=[A0+(A1-A0)*i/(n-1)+np.array([0,.004,-dn*math.sin(math.pi*i/(n-1))]) for i in range(n)];q=[(j,j+1,n+j+1,n+j) for j in range(n-1)];add(top+bot,q,DEEP,['Head']*n+['Jaw']*n) # back of the throat
    nt,tw,tl=fc['teeth'];tw*=k;tl*=k
    def tooth(p_,h_,r_,bone,lean):
        v=[p_+np.array([math.cos(b_)*r_,math.sin(b_)*r_,-.12*h_]) for b_ in np.arange(6)*math.pi/3]+[p_+np.array([0,0,h_])+lean*abs(h_)*.12];add(v,[(j,(j+1)%6,6) if h_>0 else ((j+1)%6,j,6) for j in range(6)],TOOTH,bone)
    for i in range(nt):
        for up,bone,off in((1,'Jaw',.0),(-1,'Head',.5)):
            u=(i+.5+off)/nt
            if u>=.97:continue
            j=u*(N_-1);p_=ring[int(j)]*(1-j%1)+ring[min(int(j)+1,N_-1)]*(j%1);q=m0+(p_-m0)*np.array([.90,.90,1] if up<0 or SLIT else [.79,.79,1]);q[2]=p_[2]-up*tl*.18;fr=abs(u-.5)*2;big=1.55 if abs(fr-.45)<.6/nt else 1.;h_=tl*(1-.45*fr)*big;tooth(q,up*h_,tw*(.75 if big==1. else .95),bone,unit(m0-p_))
    v=[];f=[];n=8 # tongue
    for i in range(7):
        t_=i/6;w_=.42*abs(ring[:,0]-m0[0]).max()*(1-.55*t_**2)
        for j in range(n):b_=2*math.pi*j/n;v.append(m0+np.array([math.cos(b_)*w_,-size*.78*t_,-dn*.45+math.sin(b_)*size*.05*(1-.4*t_)+size*.05*math.sin(t_*math.pi)]))
    for i in range(6):
        for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    f.append(tuple(range(6*n,7*n)));add(v,f,TONGUE,'Jaw')
me=D.meshes.new(NAME+'_Face');me.from_pydata(fv,[],ff);me.update();uv=me.uv_layers.new(name='UVMap')
for p_ in me.polygons:
    p_.use_smooth=fu[p_.index]!=TOOTH
    for l_ in p_.loop_indices:uv.data[l_].uv=((fu[p_.index]+.5)/16,.5)
fo=D.objects.new(NAME+'_Features',me);C.scene.collection.objects.link(fo)
for bn in sorted(set(fw)):fo.vertex_groups.new(name=bn).add([i for i,q in enumerate(fw) if q==bn],1.,'REPLACE')
fm=D.materials.new('K_'+NAME+'_face');me.materials.append(fm);fo.parent=r.arm;q=fo.modifiers.new('Skeleton','ARMATURE');q.object=r.arm;log('face triangles',sum(len(f)-2 for f in ff))

try: # the colour of the skin round the eyes, for the lids (life.gd)
    im_=D.images.load(H+'/../../../game/assets/characters/skins/'+(NAME if NAME!='Hellhound' else 'Hellhound_fur')+'.png');px=np.array(im_.pixels[:]).reshape(im_.size[1],im_.size[0],4);uv_=o.data.uv_layers.active.data;pick=[]
    for l_ in o.data.loops:
        v_=np.array(o.data.vertices[l_.vertex_index].co)
        for a in EYES:
            e_=np.linalg.norm(v_-F(EYES[a][0]))/(fc['eye'][3]*k)
            if 1.1<e_<2.6:q=uv_[l_.index].uv;pick.append(px[int(q[1]%1*(im_.size[1]-1)),int(q[0]%1*(im_.size[0]-1)),:3])
    c_=np.median(pick,0);log('lid colour',len(pick),'#'+''.join('%02x'%int(255*v) for v in c_))
except Exception as x_:log('lid colour failed',x_)
