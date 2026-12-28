"""Makes only the skin of Veer lighter, inside Veer_game.glb: python3 tools/brighten_skin.py <original.glb> <out.glb> [gain 1.18]. Always start from art/veer/Veer_game.glb, or it adds up."""
import sys,json,struct,io,numpy as np
from PIL import Image,ImageFilter
src,out=sys.argv[1:3];gain=float(sys.argv[3]) if len(sys.argv)>3 else 1.18
d=open(src,'rb').read();n=struct.unpack('<I',d[12:16])[0];j=json.loads(d[20:20+n]);b=d[28+n:]
views=j['bufferViews'];k=next(i for i,m in enumerate(j['images']) if 'basecolor' in m.get('name','').lower());vi=j['images'][k]['bufferView']
def part(v): o=v.get('byteOffset',0);return b[o:o+v['byteLength']]
im=Image.open(io.BytesIO(part(views[vi])));mode=im.mode;a=np.asarray(im.convert('RGB')).astype(float)/255
mx=a.max(2);mn=a.min(2);s=(mx-mn)/np.maximum(mx,1e-3);r,g,bl=a[...,0],a[...,1],a[...,2];hue=60*(g-bl)/np.maximum(mx-mn,1e-3)
st=lambda x,p,q:np.clip((x-p)/(q-p),0,1)
m=(r>=g)*(g>=bl)*st(mx,.22,.38)*st(s,.22,.32)*(1-st(s,.60,.68))*st(hue,4,10)*(1-st(hue,31,36))
m=np.asarray(Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.GaussianBlur(1.2))).astype(float)/255
grey=a.mean(2,keepdims=True);c=np.clip((grey+(a-grey)*.93)*gain+.012,0,1);q=a+(c-a)*m[...,None]
o=io.BytesIO();Image.fromarray((q*255+.5).astype('uint8')).convert(mode).save(o,'PNG',optimize=True);new=o.getvalue()
body=b''
for i,v in enumerate(views):
    p=new if i==vi else part(v);body+=b'\0'*(-len(body)%4);v['byteOffset']=len(body);v['byteLength']=len(p);body+=p
body+=b'\0'*(-len(body)%4);j['buffers'][0]['byteLength']=len(body);t=json.dumps(j,separators=(',',':')).encode();t+=b' '*(-len(t)%4)
open(out,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(t)+len(body))+struct.pack('<I4s',len(t),b'JSON')+t+struct.pack('<I4s',len(body),b'BIN\0')+body)
print('skin pixels %.1f%%'%(100*(m>.5).mean()),'mean before',(a[m>.5].mean(0)*255).round(),'after',(q[m>.5].mean(0)*255).round())
