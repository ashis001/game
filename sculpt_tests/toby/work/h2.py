import re
t=open('toby.mjs').read()
def r(a,b):
    global t
    assert a in t,a[:80]
    t=t.replace(a,b,1)
t=re.sub(r"hair:hex\('#\w+'\),hairL:hex\('#\w+'\),hairD:hex\('#\w+'\)","hair:hex('#6F462E'),hairL:hex('#A5734B'),hairD:hex('#321B10')",t)
r("const lockCol=(tone=0)=>(v,top,g)=>{","const lockCol=(tone=0)=>(v,top,g)=>{top=clamp(top*1.25-.2);")
r("lift=.004,flick=0}={}){","lift=.004,flick=0,thin=0}={}){")
r("const k=tip?","const k=thin?Math.pow(Math.sin(Math.PI*lerp(.03,.985,v)),.85):tip?")
r("V.mul(o,lift-w*.16+","V.mul(o,(thin?lift*sstep(-.1,.45,v):lift)-w*.16+")
# back curls: none stretched over the side
i=t.index(" for(const[x,z]of B){"); j=t.index("\n",i); s=t[i:j]
s=s.replace("lock(b,[at(x-dx,z-dz),at(x-dx*.4+nx*.8,z-dz*.4+nz*.8),at(x+dx*.35+nx,z+dz*.35+nz),at(x+dx,z+dz)],","const Pq=[at(x-dx,z-dz),at(x-dx*.4+nx*.8,z-dz*.4+nz*.8),at(x+dx*.35+nx,z+dz*.35+nz),at(x+dx,z+dz)];if(V.len(V.sub(Pq[0],Pq[1]))+V.len(V.sub(Pq[1],Pq[2]))+V.len(V.sub(Pq[2],Pq[3]))>.150)continue;lock(b,Pq,")
assert 'Pq' in s; t=t[:i]+s+t[j:]
r("W.length<120","W.length<62"); r("<.0255))continue","<.036))continue"); r("L=rr(.026,.040)","L=rr(.040,.054)")
r("P=[at3(-.95,-.15),at3(-.35,.32),at3(.35,.28),at3(.85,-.35)]","P=[at3(-.95,-.35),at3(-.42,.30),at3(.30,.38),at3(.80,-.10),at3(.72,-.50)]")
r("rr(.0085,.0135),{tone:rr(.02,.22),lift:rr(.010,.017),tip:1,flick:rr(.004,.020)}","rr(.0105,.0155),{tone:rr(.0,.12),lift:rr(.011,.017),tip:1,thin:1,flick:rr(.004,.016)}")
r("P(-.55,-.10),P(.0,.30),P(.55,.52),P(.95,.42),P(1.12,.12)","P(-.75,.02),P(-.15,.42),P(.40,.78),P(.86,.80),P(1.10,.52),P(1.00,.26)")
r("w*Math.max(.03,Math.pow(Math.sin(Math.PI*lerp(.16,1,v)),.7)),18,22","w*1.15*Math.max(.03,Math.pow(Math.sin(Math.PI*lerp(.12,1,v)),.75)),18,28")
open('toby.mjs','w').write(t)
