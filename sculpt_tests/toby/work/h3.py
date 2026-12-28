t=open('toby.mjs').read()
def r(a,b):
    global t
    assert a in t,a[:80]
    t=t.replace(a,b,1)
r("hair:hex('#6F462E'),hairL:hex('#A5734B')","hair:hex('#6E402A'),hairL:hex('#9A6040')")
r("P(-.75,.02),P(-.15,.42),P(.40,.78),P(.86,.80),P(1.10,.52),P(1.00,.26)","P(-1.0,-.12),P(-.45,.16),P(.05,.36),P(.52,.56),P(.90,.74),P(1.08,.98)")
r("w*1.15*Math.max(.03,Math.pow(Math.sin(Math.PI*lerp(.12,1,v)),.75))","w*1.12*Math.max(.02,Math.pow(sstep(-.12,.30,v),.6)*Math.pow(1-v,.62)*1.22)")
r("const hook=(p0,dir,L,w)=>{","const hook=(p0,dir,L,w)=>{const bendy=rr(-.35,.35);")
r("V.add(V.mul(g,a*L),V.mul(n,c*L))),c=spline","V.add(V.add(V.mul(g,a*L),V.mul(V.cross(n,g),bendy*L*a*a)),V.mul(n,c*L*.8))),c=spline")
open('toby.mjs','w').write(t)
