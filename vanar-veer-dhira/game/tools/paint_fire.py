"""assets/fx: flame.png (one tongue of fire), crack.png (split ground, shape only), crack_glow.png (its light, black outside)"""
import numpy as np,math,os;from PIL import Image,ImageDraw,ImageFilter
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','fx');os.makedirs(O,exist_ok=True);r=np.random.default_rng(11)
def cloud(n,s):
    return sum(np.asarray(Image.fromarray(r.uniform(-1,1,(s*2**i,s*2**i)).astype('f4')).resize((n,n),Image.BICUBIC))*.5**i for i in range(3))/1.4
N=192;y,x=np.mgrid[0:N,0:N];u=(x-N/2)/(N/2);v=y/N;ss=lambda a,b,t:(lambda k:k*k*(3-2*k))(np.clip((t-a)/(b-a),0,1));c=cloud(N,5);w=.62*v**.65*(1-ss(.8,1,v)*.55)+.01
e=1-np.abs(u+cloud(N,4)[:,90:91]*.4*(1-v))/w;a=ss(0,.6,e+c*.45)*(1-ss(.86,1,v))*ss(0,.2,v);a[:, :3]=a[:,-3:]=0
Image.fromarray(np.dstack([np.full((N,N,3),255,'u1'),(a*255).astype('u1')])).save(O+'/flame.png')
M=1024;im=Image.new('L',(M,M));d=ImageDraw.Draw(im);todo=[(M/2,M/2,i*math.tau/9+r.uniform(-.25,.25),r.uniform(280,470),18) for i in range(9)]
while todo:
    px,py,g,left,fat=todo.pop();full=left
    while left>0:
        g+=r.uniform(-.38,.38);qx,qy=px+math.cos(g)*11,py+math.sin(g)*11;t=max(1.5,fat*(left/full)**.8*r.uniform(.7,1.2));d.line((px,py,qx,qy),fill=255,width=int(t));d.ellipse((qx-t/2,qy-t/2,qx+t/2,qy+t/2),fill=255);px,py=qx,qy;left-=11
        if r.random()<.06 and fat>5:todo.append((px,py,g+r.choice([-.8,.8]),left*.6,fat*.55))
im=im.resize((512,512),Image.LANCZOS);k=np.asarray(im).astype(float)/255;soft=np.asarray(im.filter(ImageFilter.GaussianBlur(7))).astype(float)/255;yy,xx=np.mgrid[0:512,0:512];edge=1-ss(.75,1,np.hypot(xx-256,yy-256)/256)
burn=np.clip(k+soft*1.1,0,1)*edge;Image.fromarray(np.dstack([np.full((512,512,3),14,'u1'),(burn*255).astype('u1')])).save(O+'/crack.png')
g=(k[...,None]*np.array([1,.55,.14])+soft[...,None]*np.array([.55,.09,.01])*.8)*edge[...,None];Image.fromarray((np.clip(g,0,1)*255).astype('u1')).save(O+'/crack_glow.png')
