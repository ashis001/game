t=open('toby.mjs').read()
def r(a,b):
    global t
    assert a in t,a[:80]
    t=t.replace(a,b,1)
r("{tone=0,tip=0,h=.86,lift=.003}={}){","{tone=0,tip=0,h=.95,lift=.004,flick=0}={}){")
r("(tip?w*1.1*v*v*v:0)","(tip?(flick||w*1.4)*v*v*v:0)")
r("Math.pow(Math.sin(Math.PI*lerp(.075,.935,v)),.62)","Math.pow(Math.sin(Math.PI*lerp(.06,.955,v)),.74)")
# uneven heights, so the outline is made of curls
r("lock(b,p.map(([X,Y])=>from(1,-1)((X-392)*K,1.695-Y*K)),w*K,o);","lock(b,p.map(([X,Y])=>from(1,-1)((X-392)*K,1.695-Y*K)),w*K,{lift:.004+rr(0,.007),...o});")
r("lock(b,q,w*K,o);}","lock(b,q,w*K,{lift:.003+rr(0,.010),...o});}")
r("{tone:rr(-.05,.16),tip:R()<.22&&z>1.47?1:0}","{tone:rr(-.05,.16),lift:.003+rr(0,.011),tip:R()<.30&&z>1.45?1:0,flick:rr(.012,.022)}")
r("rr(.024,.030),{tone:rr(.0,.16)}","rr(.022,.029),{tone:rr(.0,.16),lift:.002+rr(0,.009)}")
r(" return b.out();});\n\n// ================= T-SHIRT",r''' // small loose curls between and over the big ones: they make it fluffy
 const inHair=p=>hairSdf(...p)<.006&&!(p[1]<-.085&&p[2]<1.560)&&!(Math.abs(p[0])>.10&&p[1]<-.005&&p[2]<1.50)&&p[2]>1.335&&!(Math.abs(p[0])>.115&&p[2]<1.41),W=[];
 for(let k=0;k<6000&&W.length<120;k++){const a=rr(0,2*Math.PI),e=rr(-.55,1.5),d=[Math.cos(a)*Math.cos(e),Math.sin(a)*Math.cos(e),Math.sin(e)];let p=[0,.01,1.47],s=.34;for(let i=0;i<120;i++){const q=V.add([0,.01,1.47],V.mul(d,s)),D=hairV(...q);if(D<5e-4){p=q;break;}s-=Math.max(5e-4,D*.6);}
  if(s<.05||!inHair(p)||W.some(q=>V.len(V.sub(q,p))<.0255))continue;W.push(p);}
 for(const p of W){const n=grad(hairV,...p,.02),down=V.norm(V.sub([rr(-.8,.8),rr(-.8,.8),-1],V.mul(n,V.dot([0,0,-1],n)))),g=V.norm(V.sub(down,V.mul(n,V.dot(down,n)))),s=V.mul(V.cross(n,g),R()<.5?1:-1),L=rr(.026,.040),at3=(a,c)=>push(hairV,V.add(p,V.add(V.mul(g,a*L),V.mul(s,c*L))),0),P=[at3(-.95,-.15),at3(-.35,.32),at3(.35,.28),at3(.85,-.35)];
  if(P.some(q=>!inHair(q)&&q[2]<1.56))continue;lock(b,P,rr(.0085,.0135),{tone:rr(.02,.22),lift:rr(.010,.017),tip:1,flick:rr(.004,.020)});}
 // the hooks that break the outline on the sheet: point on the hair, way it grows, size
 const hook=(p0,dir,L,w)=>{const p=push(hairV,p0,0),n=grad(hairV,...p,.02),g=V.norm(V.sub(dir,V.mul(n,V.dot(dir,n)))),P=(a,c)=>V.add(p,V.add(V.mul(g,a*L),V.mul(n,c*L))),c=spline([P(-.55,-.10),P(.0,.30),P(.55,.52),P(.95,.42),P(1.12,.12)]);b.tube(c,v=>w*Math.max(.03,Math.pow(Math.sin(Math.PI*lerp(.16,1,v)),.7)),18,22,(u,v)=>lockCol(.1)(v,clamp(Math.sin(u*2*Math.PI)*.6+.45),0),{up:n,flat:.75,strand:true});};
 [[[-.150,-.03,1.585],[-.25,0,1],.046,.013],[[-.172,-.02,1.50],[-.1,-.1,1],.040,.011],[[-.166,.01,1.455],[0,-.2,-1],.036,.010],[[.110,-.05,1.632],[1,-.1,.1],.046,.013],[[.172,-.02,1.52],[.1,-.2,1],.040,.011],[[.166,.01,1.46],[0,-.2,-1],.036,.010],[[-.03,-.07,1.655],[.7,-.6,.2],.044,.013],[[.03,-.02,1.66],[-.6,-.7,.2],.040,.012],[[.0,.15,1.585],[.2,.3,1],.046,.013],[[-.06,.165,1.53],[-.2,.1,1],.042,.012],[[.07,.175,1.49],[.3,.1,-1],.040,.012],[[-.05,.180,1.44],[-.3,0,-1],.038,.011],[[.02,.08,1.65],[.4,1,.1],.044,.013],[[-.08,.06,1.64],[-1,.4,.1],.042,.012],[[.09,.07,1.63],[.8,.6,.1],.042,.012]].forEach(a=>hook(...a));
 return b.out();});

// ================= T-SHIRT''')
open('toby.mjs','w').write(t)
l=open('load.js').read()
a="a.outputs['Alpha'],105)";assert a in l
l=l.replace(a,"a.outputs['Alpha'],190)").replace("hgt,.055),.98)","hgt,.035),.98)").replace("Hair2:{r:.60,sss:.04,sheen:.12","Hair2:{r:.66,sss:.05,sheen:.25")
open('load.js','w').write(l)
