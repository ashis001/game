t=open('toby.mjs').read()
def r(a,b):
    global t
    assert a in t,a[:70]
    t=t.replace(a,b,1)
r("skin:hex('#F3B892'),skinL:hex('#F9CBAA')","skin:hex('#F0AB80'),skinL:hex('#F6BD96')")
r("hair:hex('#7A4A2E'),hairL:hex('#A66C43')","hair:hex('#6E432A'),hairL:hex('#965F3B')")
# eyes: a little further out and forward, so the side view shows them like the sheet
r("EC=[.0455,-.1035,1.4055],ER=.0415,EX=.0563,EHW=.0272","EC=[.0480,-.1055,1.4055],ER=.0415,EX=.0577,EHW=.0288"); r("ER+.0058)","ER+.0046)")
r("M.part('Eyes','Eye'","M.part('Eyes','Eye2'"); t=t.replace("s*.0535","s*.0545")
r("[[.0295,1.4775],[.047,1.4865],[.069,1.483],[.0905,1.4635]]","[[.0295,1.4715],[.047,1.4805],[.069,1.4775],[.0905,1.459]]")
# hood box
r("[.34,.22,1.235]","[.34,.235,1.275]"); r("hoodBag(x,y,z),.055)","hoodBag(x,y,z),.045)")
# fringe up
r("[[185,272],[205,300],[270,308],[350,288]]","[[185,262],[205,288],[270,294],[350,274]]"); r("[[470,288],[530,304],[610,312],[690,292]]","[[470,270],[530,286],[610,296],[690,280]]"); r("[[290,185],[305,250],[375,294],[480,280]]","[[290,175],[305,238],[375,280],[480,266]]")
r("[1.455,0,.171,-.145,.184],[1.485,0,.176,-.158,.184]","[1.455,0,.171,-.138,.184],[1.485,0,.176,-.150,.184]")
# side: nothing that runs over the middle line
for s in ["[[[150,185],[215,110],[310,75],[400,95]],32],","[[[390,125],[430,112],[460,92],[470,65]],19,{tip:1}],","[[[490,140],[530,125],[545,95],[522,62]],20,{tip:1}],","[[[165,205],[138,165],[150,125],[192,104]],17,{tip:1}],","[[[150,235],[118,262],[112,300],[140,330]],24],","[[[135,330],[108,365],[112,410],[140,440]],26],"]: r(s,"")
i=t.index(" // back: rows"); j=t.index(" return b.out();});",i)
t=t[:i]+r''' // sides of the hair seen from the front
 const S=(X,Y)=>{const x=(X-392)*K,z=1.695-Y*K;let y=-.24;for(let i=0;i<300&&y<.1;i++){const d=hairSdf(x,y,z);if(d<4e-4)break;y+=Math.max(4e-4,d*.6);}return y<.09?[x,y,z]:push(hairV,[x,-.02,z],.004);};
 for(const[p,w,o]of[[[[690,330],[700,385],[672,430],[640,462]],27],[[[672,395],[668,450],[645,500],[618,556]],20,{tip:1}],[[[625,350],[652,380],[650,425],[628,462]],19],[[[96,330],[88,385],[115,430],[150,462]],27],[[[112,395],[118,450],[140,500],[168,556]],20,{tip:1}],[[[160,350],[134,380],[136,425],[160,462]],19]])lock(b,p.map(([X,Y])=>S(X,Y)),w*K,o);
 // back: loose S curls, every one with its own turn, size and direction, so no rows can be read
 const at=(x,z)=>from(1,1)(x,Math.max(1.262,z)),B=[];for(let k=0;k<900&&B.length<34;k++){const z=rr(1.375,1.612),W=hairV.T(z)[1]*.80,x=rr(-W,W);if(B.every(q=>Math.hypot(q[0]-x,q[1]-z)>.043))B.push([x,z]);}
 for(const[x,z]of B){const a=rr(-.9,.9)+(R()<.5?0:Math.PI),L=rr(.036,.050),t=R()<.5?1:-1,dx=Math.cos(a)*L,dz=Math.sin(a)*L-.006,nx=-dz*.55*t,nz=dx*.55*t;lock(b,[at(x-dx,z-dz),at(x-dx*.4+nx*.8,z-dz*.4+nz*.8),at(x+dx*.35+nx,z+dz*.35+nz),at(x+dx,z+dz)],rr(.021,.029),{tone:rr(-.05,.16),tip:R()<.22?1:0});}
 [[1.362,5,.024],[1.322,4,.023]].forEach(([z,n,w],r)=>{for(let i=0;i<n;i++){const W=hairV.T(z)[1]*.74,x=lerp(-W,W,i/(n-1))+rr(-.006,.006),q=z+rr(-.008,.008),s=rr(-.010,.010);lock(b,[at(x*1.04-s,q+.032),at(x+s,q+.006),at(x*.93+s,q-.022),at(x*.84-s,q-.05)],w,{tone:rr(-.02,.12)});}});
 // crown, seen from above: a loose whirl
 const T=from(2,1);for(let i=0;i<13;i++){const a=i*2.4+.4,d=.020+.092*Math.sqrt(i/13),cx=Math.cos(a)*d*1.02,cy=-.018+Math.sin(a)*d*1.05,h=a+1.35+rr(-.4,.4),L=rr(.036,.046),ux=Math.cos(h)*L,uy=Math.sin(h)*L;lock(b,[T(cx-ux,cy-uy),T(cx-ux*.35-uy*.4,cy-uy*.35+ux*.4),T(cx+ux*.4-uy*.45,cy+uy*.4+ux*.45),T(cx+ux,cy+uy)],rr(.024,.030),{tone:rr(.0,.16)});}
 // a few tips that break the outline, as drawn
 lock(b,[T(.028,-.085),T(.052,-.075),T(.080,-.060),T(.108,-.055)],.012,{tip:1});lock(b,[T(-.045,-.07),T(-.066,-.055),T(-.080,-.03),T(-.076,-.002)],.012,{tip:1});
'''+t[j:]
# trousers: fuller folds
r("d+=.0052*Math.exp","d+=.0085*Math.exp"); r("d-=.0032*Math.exp(-(((z-.268)","d-=.0045*Math.exp(-(((z-.268)"); r("d+=.0030*Math.exp(-(((z-(.405","d+=.0052*Math.exp(-(((z-(.405")
# shoes
r("-.020*s**3*sstep(.03,-.02,y)-.008*s*s","-.017*s**4*sstep(.03,-.02,y)-.004*s*s"); t=t.replace("k*.040,Y","k*.046,Y").replace("[-.040,Y[3]]","[-.045,Y[3]]").replace("[.040,Y[3]]","[.045,Y[3]]").replace("k*.021,lerp","k*.024,lerp")
r("[.072,.155],[.086,.160]","[.072,.162],[.086,.168]")
r("{label:'hands'","{label:'left side',at:[0,0,.85],size:.95,turn:-90,high:.02},{label:'hands'")
open('toby.mjs','w').write(t)
l=open('load.js').read()
l=l.replace("Fleece:{r:.95,sheen:.45,sss:.03,mix:[.07,60],bump:[.32,1.3,330]}","Fleece:{r:.97,sheen:.35,sss:.02,mix:[.16,300],bump:[.75,2.6,260]},Eye2:{r:.32}").replace("st=.16;","st=.28;")
open('load.js','w').write(l)
