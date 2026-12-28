t=open('toby.mjs').read()
def r(a,b):
    global t
    assert a in t,a[:70]
    t=t.replace(a,b,1)
r("w=lerp(.055,.080,","w=lerp(.074,.082,"); r("[.0,.142],[.025,.124],[.05,.134]","[.0,.150],[.025,.138],[.05,.143]"); r("[.0475,.056,.088]","[.0455,.054,.080]")
r("k>0?.0085:.0035","k>0?.0065:.0015")
r("Y=[-.034,-.060,-.084,-.106]","Y=[-.032,-.060,-.086,-.108]")
r("B.length<34","B.length<44"); r(">.043))B",">.037))B")
r("const hoodIn=(x,y,z)=>Math.max(ell([0,.030,1.215],[.098,.094,.085])","const hoodIn=(x,y,z)=>Math.max(ell([0,.026,1.222],[.092,.088,.090])")
r("{label:'left side',at:[0,0,.85],size:.95,turn:-90,high:.02}","{label:'left side',at:[0,0,.84],size:1.62,turn:-90,high:.02},{label:'hood',at:[0,.10,1.15],size:.42,turn:200,high:.45}")
open('toby.mjs','w').write(t)
