# python3 -I tools/slim.py <in.glb> <out.glb> <moves to keep...>: leaves out unused moves and the pictures' unused bytes
import json,struct,sys
b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); d=b[28+n:]
j['animations']=[a for a in j['animations'] if a['name'] in sys.argv[3:]]
used=set()
for a in j['animations']:
    for s in a['samplers']: used|={s['input'],s['output']}
for m in j['meshes']:
    for p in m['primitives']:
        used|=set(p['attributes'].values()); used.add(p['indices'])
        for t in p.get('targets',[]): used|=set(t.values())
for s in j.get('skins',[]): used.add(s['inverseBindMatrices'])
L=sorted(used); A={o:i for i,o in enumerate(L)}
for a in j['animations']:
    for s in a['samplers']: s['input']=A[s['input']]; s['output']=A[s['output']]
for m in j['meshes']:
    for p in m['primitives']:
        p['attributes']={k:A[v] for k,v in p['attributes'].items()}; p['indices']=A[p['indices']]
        if 'targets' in p: p['targets']=[{k:A[v] for k,v in t.items()} for t in p['targets']]
for s in j.get('skins',[]): s['inverseBindMatrices']=A[s['inverseBindMatrices']]
j['accessors']=[j['accessors'][i] for i in L]
V=set()
for a in j['accessors']:
    if 'bufferView' in a: V.add(a['bufferView'])
    if 'sparse' in a: V|={a['sparse']['indices']['bufferView'],a['sparse']['values']['bufferView']}
for i in j.get('images',[]): V.add(i['bufferView'])
V=sorted(V); W={o:i for i,o in enumerate(V)}; out=b''; bv=[]
for i in V:
    v=dict(j['bufferViews'][i]); x=d[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]; out+=b'\0'*(-len(out)%4); v['byteOffset']=len(out); out+=x; bv.append(v)
for a in j['accessors']:
    if 'bufferView' in a: a['bufferView']=W[a['bufferView']]
    if 'sparse' in a: 
        for k in('indices','values'): a['sparse'][k]['bufferView']=W[a['sparse'][k]['bufferView']]
for i in j.get('images',[]): i['bufferView']=W[i['bufferView']]
out+=b'\0'*(-len(out)%4); j['bufferViews']=bv; j['buffers']=[{'byteLength':len(out)}]; t=json.dumps(j,separators=(',',':')).encode(); t+=b' '*(-len(t)%4)
open(sys.argv[2],'wb').write(struct.pack('<4sII',b'glTF',2,28+len(t)+len(out))+struct.pack('<I4s',len(t),b'JSON')+t+struct.pack('<I4s',len(out),b'BIN\0')+out)
