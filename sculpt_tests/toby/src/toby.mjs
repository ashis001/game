// toby.mjs, version 2: Toby (age 23), Pixar-style, every slice measured from toby_sheet.png (figure 1 = front, figure 3 = side).
// Metres, Z up, front faces -Y. Front view: x=(px-173.5)*.003, side view: y=(588-px)*.003, z=(700-py)*.003.
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,spline,mesh,grad,push,Bag,hex,Model,paint,warp,frame,hand,sdPoly,both,join} from './kit.mjs';
const OUT=process.argv[2],Q=+(process.argv[3]||1),M=new Model(OUT),mx=(a,b,t)=>V.mix(a,b,clamp(t));
const C={lime:hex('#A9D65C'),limeL:hex('#BFE67A'),limeD:hex('#7FAE3C'),limeDD:hex('#5F8A2A'),pants:hex('#E9E7E2'),pantsD:hex('#BEBAB2'),cuff:hex('#DCDAD5'),cuffD:hex('#B5B2AB'),
 white:hex('#F3F2EE'),whiteD:hex('#C9C7C1'),hair:hex('#6E432B'),hairL:hex('#9F6843'),hairD:hex('#321B10'),brow:hex('#603B26'),
 skin:hex('#F0AB80'),skinL:hex('#F6BD96'),skinD:hex('#D98F69'),blush:hex('#EE8260'),ear:hex('#E87F5D'),mouth:hex('#4A1512'),tongue:hex('#C9544E'),teeth:hex('#FBF8F1'),
 iris:hex('#5A3520'),irisL:hex('#8A5A34'),pupil:hex('#080504'),sclera:hex('#FBFAF7')};
// ---- a solid from measured slices: rows [z, centre x, half width, front y, back y]
function table(rows){rows=[...rows].sort((a,b)=>a[0]-b[0]);const n=rows.length,c=rows[0].length-1,m=rows.map((r,i)=>{const o=[];for(let k=1;k<=c;k++){const s=j=>(rows[j+1][k]-rows[j][k])/(rows[j+1][0]-rows[j][0]);if(i===0)o.push(s(0));else if(i===n-1)o.push(s(n-2));else{const a=s(i-1),b=s(i);o.push(a*b<=0?0:2*a*b/(a+b));}}return o;});
 return z=>{if(z<=rows[0][0])return[...rows[0].slice(1),...m[0]];if(z>=rows[n-1][0])return[...rows[n-1].slice(1),...m[n-1]];let i=0;while(z>rows[i+1][0])i++;const h=rows[i+1][0]-rows[i][0],t=(z-rows[i][0])/h,o=[],g=[];for(let k=0;k<c;k++){const a=rows[i][k+1],b=rows[i+1][k+1],p=m[i][k]*h,q=m[i+1][k]*h;o.push(a*(2*t**3-3*t*t+1)+p*(t**3-2*t*t+t)+b*(3*t*t-2*t**3)+q*(t**3-t*t));g.push((a*(6*t*t-6*t)+p*(3*t*t-4*t+1)+b*(6*t-6*t*t)+q*(3*t*t-2*t))/h);}return[...o,...g];};}
function solid(rows,{n=2,k=.01}={}){const T=table(rows),zs=rows.map(r=>r[0]),lo=Math.min(...zs),hi=Math.max(...zs);const f=(x,y,z)=>{const[cx,w,F,B,,gw,gf,gb]=T(z),ry=(B-F)/2,cy=(F+B)/2,W=Math.max(w,.004),R=Math.max(ry,.004);const a=Math.abs((x-cx)/W),b=Math.abs((y-cy)/R),rho=(a**n+b**n)**(1/n),s=Math.min(3.5,Math.max(Math.abs(gw),Math.abs(gf),Math.abs(gb)));const d=(rho-1)*Math.min(W,R)*(rho>1?1:.95)/Math.sqrt(1+s*s);return smax(smax(d,z-hi,k),lo-z,k);};f.T=T;f.front=(x,z)=>{const[cx,w,F,B]=T(z);const t=clamp(1-Math.abs((x-cx)/w)**n);return(F+B)/2-(B-F)/2*t**(1/n);};return f;}

// ================= HEAD =================
const skull=solid([[1.229,0,.012,-.118,-.092],[1.235,0,.040,-.131,-.062],[1.248,0,.067,-.141,-.022],[1.272,0,.096,-.148,.040],[1.302,0,.117,-.151,.085],[1.332,0,.1235,-.152,.108],[1.365,0,.128,-.152,.120],[1.405,0,.1295,-.150,.126],[1.45,0,.1275,-.147,.126],[1.50,0,.122,-.140,.120],[1.55,0,.108,-.118,.105],[1.59,0,.078,-.08,.07],[1.615,0,.02,-.02,.01]],{n:2.12,k:.006});
const EC=[.0480,-.1055,1.4055],ER=.0415,EX=.0577,EHW=.0288,EHH=.0305;
const noseB=ell([0,-.1605,1.3475],[.0225,.0255,.0208]),noseR=cone([0,-.137,1.402],[0,-.152,1.362],.0105,.0145),neck=cone([0,-.001,1.30],[0,.008,1.10],.0385,.0415);
const eS=V.norm([.64,.77,.05]),eN=V.norm([.77,-.64,.02]),eU=V.norm(V.cross(eS,eN)).map((v,i,a)=>a[2]<0?-v:v),EAR=[.1530,.047,1.3485];
const earO=frameEll(EAR,[eS,eU,eN],[.0365,.0405,.0145]),earR=ell([.127,.031,1.348],[.026,.022,.028]),earH=frameEll(V.add(EAR,V.add(V.mul(eN,.0155),V.mul(eS,-.001))),[eS,eU,eN],[.0245,.0285,.0135]),earT=frameEll(V.add(EAR,V.add(V.mul(eN,.004),V.add(V.mul(eS,-.021),V.mul(eU,-.004)))),[eS,eU,eN],[.008,.011,.008]);
const eyeHole=(x,y,z)=>{const u=(x-EX)/EHW,v=(z-1.4055)/EHH,r=Math.hypot(u,v);return(r-1)*Math.min(EHW,EHH);};
const FEAR=process.env.FACE==='fear';
const MW=FEAR?.030:.0475,mTop=FEAR?x=>1.3065-5.5*x*x:x=>1.3105+3.4*x*x,mBot=FEAR?x=>1.2925-.5*x*x+.4*Math.sin(x*260)*.001:x=>1.2885+13*x*x; // the two curves of the open smile
const mouthHole=(x,y,z)=>{const s=skull.front(x,z);return Math.max(Math.max(z-mTop(x),mBot(x)-z)*.93,(x-MW)*.8,y-(s+.034));};
const face=(x0,y,z)=>{const x=Math.abs(x0);let d=skull(x,y,z);
 d=smin(d,noseR(x,y,z),.026);d=smin(d,noseB(x,y,z),.011);d=smin(d,neck(x0,y,z),.014);
 if(z<1.37&&y<-.08){ // round cheeks that the smile pushes up, soft lips
  if(!FEAR)d-=.0055*Math.exp(-(((x-.066)/.026)**2+((z-1.335)/.021)**2));
  d-=.0022*Math.exp(-(((x)/.040)**2+((z-1.2815)/.0065)**2));d+=.0010*Math.exp(-(((x)/.03)**2+((z-1.271)/.007)**2));
  d+=.0024*Math.exp(-(((x-(FEAR?.036:.0515))/.0055)**2+((z-(FEAR?1.2965:1.3185))/.007)**2));}
 return d;};
const headSdf=(x0,y,z)=>{const x=Math.abs(x0);let d=face(x0,y,z);
 if(y<-.06&&z>1.35){d=smin(d,sph(EC,ER+.0046)(x,y,z),.007);const e=eyeHole(x,y,z);d=smax(d,-Math.max(e,y+.075),.0032);d=smax(d,-sph(EC,ER+.0006)(x,y,z),.001);}
 if(y<-.07&&z<1.34&&z>1.265)d=smax(d,-mouthHole(x,y,z),.0035);
 if(x>.095&&y>-.03&&y<.12){let e=smax(smin(earO(x,y,z),earR(x,y,z),.012),-earH(x,y,z),.006);e=smin(e,earT(x,y,z),.007);d=smin(d,e,.007);}
 return d;};
const headCol=(x0,y,z)=>{const x=Math.abs(x0);let c=C.skin;c=mx(c,C.skinL,.35*sstep(1.40,1.47,z));
 c=mx(c,C.blush,.50*Math.exp(-(((x-.079)/.027)**2+((z-1.345)/.021)**2))*sstep(-.03,-.08,y));
 c=mx(c,C.blush,.42*sstep(.010,-.003,noseB(x,y,z))*sstep(1.375,1.35,z));
 c=mx(c,C.skinD,.30*sstep(1.250,1.225,z)*sstep(-.12,-.06,y));
 if(x>.105&&y>0){c=mx(c,C.ear,.30);c=mx(c,C.ear,.75*sstep(.004,-.002,earH(x,y,z)));}
 if(y<-.07&&z>1.35){const e=eyeHole(x,y,z);c=mx(c,hex('#6B3A25'),.75*sstep(.0024,.0002,e)*(z>1.4055?1:.35));}
 if(y<-.07&&z<1.34&&z>1.265){const e=mouthHole(x,y,z);c=mx(c,hex('#C4614B'),.55*sstep(.0040,.0008,e));c=mx(c,C.mouth,sstep(.0008,-.0012,e));}
 return c;};
M.part('Head','Skin',()=>mesh(headSdf,[-.20,-.20,1.085],[.20,.15,1.63],.0018*Q,true),headCol);

M.part('Eyes','Eye2',()=>{const b=new Bag();for(const s of[1,-1]){const o=[EC[0]*s,EC[1],EC[2]],g=V.norm(V.sub([s*.0545,-.1445,1.4035],o)),a=V.norm(V.cross(g,[0,0,1])),u=V.cross(a,g);
 const A=FEAR?.40:.485,P=FEAR?.17:.30;b.grid(72,64,(uu,v)=>{const t=v<.25?v/.25*P:v<.5?lerp(P,A,(v-.25)/.25):lerp(A,2.2,(v-.5)/.5),w=uu*2*Math.PI,r=ER+.0007*Math.exp(-((t/.42)**4));return V.add(o,V.add(V.mul(g,Math.cos(t)*r),V.add(V.mul(a,Math.sin(t)*Math.cos(w)*r),V.mul(u,Math.sin(t)*Math.sin(w)*r))));},(uu,v)=>{if(v<=.25)return C.pupil;if(v<.5){const k=(v-.25)/.25;return mx(mx(C.iris,C.irisL,.8*sstep(-.1,-.9,Math.sin(uu*2*Math.PI))*Math.sin(k*Math.PI)),C.pupil,.8*sstep(.72,.98,k)+.5*sstep(.2,0,k));}return C.sclera;},{closeU:true,capV:true});}return b.out();});
M.part('Catchlights','Glow',()=>{const b=new Bag();for(const s of[1,-1]){const o=[EC[0]*s,EC[1],EC[2]];for(const[dx,dz,r]of[[.0075,.0085,.0040],[-.006,-.0085,.0018]]){const g=V.norm(V.sub([s*.0545+dx,-.1435,1.4035+dz],o)),p=V.add(o,V.mul(g,ER+.0009)),a=V.norm(V.cross(g,[0,0,1])),u=V.cross(a,g);b.grid(18,5,(uu,v)=>{const w=uu*2*Math.PI,t=v*1.45+.02;return V.add(p,V.add(V.mul(g,Math.cos(t)*r*.16),V.add(V.mul(a,Math.sin(t)*Math.cos(w)*r),V.mul(u,Math.sin(t)*Math.sin(w)*r*1.1))));},()=>[1,1,1],{closeU:true,capV:true});}}return b.out();});
M.part('Teeth','Shell',()=>mesh((x,y,z)=>{const s=skull.front(x,1.305),yy=y-(s+.0085);const d=Math.max(Math.abs(yy)-.0035,z-(mTop(x)+.004),mTop(x)-.0088-z,Math.abs(x)-.043);return smax(d,-.02,.002);},[-.05,-.16,1.293],[.05,-.10,1.33],.0011*Q,true),()=>C.teeth);
M.part('Tongue','Skin',()=>mesh(ell([0,-.120,1.2875],[.026,.022,.0085]),[-.03,-.146,1.276],[.03,-.095,1.299],.0014*Q,true),()=>C.tongue);
M.part('Eyebrows','Brow',()=>{const b=new Bag();for(const s of[1,-1]){const p=spline((FEAR?[[.0240,1.4885],[.043,1.4850],[.066,1.4745],[.0885,1.4555]]:[[.0295,1.4715],[.047,1.4805],[.069,1.4775],[.0905,1.459]]).map(([x,z])=>[s*x,z]));const at=t=>{const[x,z]=p(t);return[x,skull.front(Math.abs(x),z)-.0022,z];};
 b.grid(24,36,(u,v)=>{const c=at(v),d=V.norm(V.sub(at(Math.min(1,v+.01)),at(Math.max(0,v-.01)))),n=grad(skull,...c,.004),sd=V.cross(d,n),a=u*2*Math.PI,k=Math.sqrt(clamp(1-((v-.42)/(v<.42?.425:.585))**4))*lerp(1,.66,sstep(.35,1,v))+.02;return V.add(c,V.add(V.mul(sd,Math.cos(a)*.0098*k),V.mul(n,Math.sin(a)*.0066*k)));},(u,v)=>mx(C.brow,C.hair,.35*Math.max(0,Math.sin(u*2*Math.PI))),{closeU:true,capV:true});}return b.out();});

// ================= HAIR: one soft volume from the silhouettes, then every drawn lock laid on it =================
const hairV=solid([[1.258,0,.050,.030,.055],[1.275,0,.066,.0,.078],[1.30,0,.084,-.03,.106],[1.33,0,.106,-.06,.134],[1.355,0,.128,-.10,.150],[1.38,0,.145,-.13,.162],[1.407,0,.157,-.14,.172],[1.455,0,.171,-.138,.184],[1.485,0,.176,-.150,.184],[1.515,0,.176,-.172,.178],[1.55,0,.167,-.180,.158],[1.585,0,.148,-.172,.130],[1.617,0,.120,-.150,.096],[1.642,0,.084,-.112,.060],[1.656,0,.03,-.04,.02]],{n:2.1,k:.008});
const hairLine=table([[1.34,.012],[1.362,-.002],[1.395,-.018],[1.43,-.034],[1.462,-.048],[1.488,-.072],[1.510,-.092],[1.527,-.108],[1.534,-.20]]); // side view: the edge of the hair beside the face
const hairSdf=(x0,y,z)=>{const x=Math.abs(x0);let d=hairV(x,y,z);if(z<1.536)d=smax(d,(hairLine(z)[0]-y)*.8,.012);
 const e=ell([.150,.040,1.345],[.046,.052,.050])(x,y,z);d=smax(d,-e,.010);d=smax(d,-(Math.max(y-.028,z-1.352)),.008);return d;};
const lockCol=(tone=0)=>(v,top,g)=>{top=clamp(top*1.25-.2);let c=mx(C.hairD,C.hair,.05+.95*Math.pow(top,.8));c=mx(c,C.hairL,(.62+tone)*top*top*sstep(.02,.35,v)*sstep(1.02,.55,v));return mx(c,C.hairD,.55*g);};
M.part('HairCap','Hair2',()=>mesh((x,y,z)=>hairSdf(x,y,z)-.001,[-.21,-.21,1.24],[.21,.21,1.68],.0032*Q,true),(x,y,z)=>mx(C.hairD,C.hair,.62+.25*noise(x*40,y*40,z*26)+.25*sstep(1.40,1.28,z)));
const from=(ax,sg)=>(a,z)=>{ // walk from outside to the hair, straight along the view of the drawing
 let t=.34;const P=()=>ax===0?[sg*t,a,z]:ax===1?[a,sg*t,z]:[a,z,1.40+t+.02];for(let i=0;i<220&&t>-.02;i++){const d=hairV(...P());if(d<4e-4)return P();t-=Math.max(4e-4,d*.7);}
 t=0;let p=P();if(hairV(...p)>.012)p=push(hairV,p,.012);return p;};
function lock(b,pts,w,{tone=0,tip=0,h=.95,lift=.004,flick=0,thin=0}={}){w*=tip?1.1:1.28;const c=spline(pts),nn=pts.map(p=>grad(hairV,...p,.02)),ns=30,sg=22;const N=t=>{const s=clamp(t)*(pts.length-1),i=Math.min(pts.length-2,Math.floor(s));return V.norm(V.mix(nn[i],nn[i+1],s-i));};
 return b.grid(ns,sg,(u,v)=>{const m=c(v),d=V.norm(V.sub(c(Math.min(1,v+.02)),c(Math.max(0,v-.02))));let o=N(v);o=V.norm(V.sub(o,V.mul(d,V.dot(o,d))));const s=V.cross(d,o),a=u*2*Math.PI;
  const k=thin?Math.pow(Math.sin(Math.PI*lerp(.03,.985,v)),.85):tip?Math.min(sstep(-.35,.35,v)*1.05,Math.pow(clamp(1-v),.62)*1.35,1)*(v>.995?.04:1)+.01:Math.pow(Math.sin(Math.PI*lerp(.06,.955,v)),.74);
  const top=Math.sin(a)>0,gr=top?1-.085*Math.pow(Math.abs(Math.cos(a*3.5+.5*Math.sin(v*3))),7):1;const q=V.add(m,V.mul(o,(thin?lift*sstep(-.1,.45,v):lift)-w*.16+(tip?(flick||w*1.4)*v*v*v:0)));return V.add(q,V.add(V.mul(s,Math.cos(a)*w*k*gr),V.mul(o,Math.sin(a)*w*h*(top?1:.8)*Math.sqrt(k)*Math.sqrt(k)*gr)));},
  (u,v)=>{const a=u*2*Math.PI;return lockCol(tone)(v,clamp(Math.sin(a)*.7+.35),Math.sin(a)>0?Math.pow(Math.abs(Math.cos(a*3.5+.5*Math.sin(v*3))),7):0);},{closeU:true,capV:true,strand:true});}
// [points in the enlarged crop of figure 1 (5 pixels = 1 sheet pixel, crop starts at 95,135)], half width in the same pixels, options
const FRONT=[[[[395,112],[425,90],[470,98],[505,132]],32],[[[205,202],[235,172],[272,184],[292,226]],30],
 [[[345,95],[375,62],[435,55],[500,92]],34],[[[250,150],[245,105],[285,72],[325,98]],27],[[[195,190],[225,150],[290,150],[330,190]],34],
 [[[500,95],[540,82],[585,92],[604,122]],19,{tip:1}],[[[480,120],[545,118],[605,160],[640,215]],40],[[[470,190],[540,165],[600,195],[660,262]],40],
 [[[640,180],[690,215],[714,270],[700,335]],28],[[[150,205],[108,235],[80,285],[82,335]],22],[[[152,205],[134,170],[152,132],[188,112]],17,{tip:1}],
 [[[172,205],[180,245],[230,275],[300,275]],34],[[[185,262],[205,288],[270,294],[350,274]],36,{tone:.1}],
 [[[470,270],[530,286],[610,296],[690,280]],34],[[[485,262],[550,245],[620,262],[700,292]],36],
 [[[290,175],[305,238],[375,280],[480,266]],43,{tone:.22}],[[[362,105],[385,170],[455,216],[545,196]],45,{tone:.28}],
 [[[70,335],[62,300],[72,268],[102,250]],13,{tip:1}],[[[700,330],[722,290],[718,258],[690,228]],13,{tip:1}]];
// the same for figure 3 (crop starts at 515,135)
const SIDE=[[[[392,172],[425,138],[465,138],[502,168]],29],[[[235,330],[262,300],[300,300],[322,330]],24],
 [[[480,235],[515,290],[560,325],[610,312]],33,{tone:.1}],[[[480,175],[530,190],[580,215],[610,262]],30],[[[360,180],[385,225],[435,228],[475,182]],27,{tone:.2}],[[[472,185],[474,240],[445,290],[395,312]],26],
 [[[345,305],[385,338],[440,338],[485,300]],24,{tone:.1}],[[[355,195],[345,250],[312,295],[272,312]],34,{tone:.15}],[[[262,185],[240,240],[205,290],[160,325]],37,{tone:.1}],[[[235,175],[280,122],[330,148],[312,212]],26],
 [[[195,375],[235,405],[290,395],[345,365]],23],
 [[[120,345],[165,368],[225,352],[275,318]],26],
 [[[105,390],[85,450],[105,510],[150,555]],29],[[[165,395],[145,450],[165,500],[205,520]],24],[[[150,480],[165,560],[215,640],[285,705]],30],[[[225,455],[225,545],[250,630],[295,712]],28],
 [[[365,385],[405,430],[405,490],[368,566]],25,{tip:1}],[[[290,415],[335,440],[355,480],[350,530]],24],[[[250,420],[285,455],[275,500],[235,535]],24],[[[395,330],[430,350],[430,385],[385,425]],24]];
M.part('Hair','Hair2',()=>{const b=new Bag(),K=.0006,R=rng(7),rr=(a,c)=>a+(c-a)*R();
 for(const[p,w,o]of FRONT)lock(b,p.map(([X,Y])=>from(1,-1)((X-392)*K,1.695-Y*K)),w*K,{lift:.004+rr(0,.007),...o});
 for(const s of[-1,1])for(const[p,w,o]of SIDE){const q=p.map(([X,Y])=>from(0,s)((365-X+(s>0?rr(-8,8):0))*K,1.695-(Y+(s>0?rr(-8,8):0))*K));lock(b,q,w*K,{lift:.003+rr(0,.010),...o});}
 // sides of the hair seen from the front
 const S=(X,Y)=>{const x=(X-392)*K,z=1.695-Y*K;let y=-.24;for(let i=0;i<300&&y<.1;i++){const d=hairSdf(x,y,z);if(d<4e-4)break;y+=Math.max(4e-4,d*.6);}return y<.09?[x,y,z]:push(hairV,[x,-.02,z],.004);};
 for(const[p,w,o]of[[[[690,330],[700,385],[672,430],[640,462]],27],[[[672,395],[668,450],[645,500],[618,556]],20,{tip:1}],[[[625,350],[652,380],[650,425],[628,462]],19],[[[96,330],[88,385],[115,430],[150,462]],27],[[[112,395],[118,450],[140,500],[168,556]],20,{tip:1}],[[[160,350],[134,380],[136,425],[160,462]],19]])lock(b,p.map(([X,Y])=>S(X,Y)),w*K,o);
 // back: loose S curls, every one with its own turn, size and direction, so no rows can be read
 const at=(x,z)=>from(1,1)(x,Math.max(1.262,z)),B=[];for(let k=0;k<900&&B.length<44;k++){const z=rr(1.375,1.612),W=hairV.T(z)[1]*(z<1.45?.62:.80),x=rr(-W,W);if(B.every(q=>Math.hypot(q[0]-x,q[1]-z)>.037))B.push([x,z]);}
 for(const[x,z]of B){const a=rr(-.9,.9)+(R()<.5?0:Math.PI),L=rr(.036,.050),t=R()<.5?1:-1,dx=Math.cos(a)*L,dz=Math.sin(a)*L-.006,nx=-dz*.55*t,nz=dx*.55*t;const Pq=[at(x-dx,z-dz),at(x-dx*.4+nx*.8,z-dz*.4+nz*.8),at(x+dx*.35+nx,z+dz*.35+nz),at(x+dx,z+dz)];if(V.len(V.sub(Pq[0],Pq[1]))+V.len(V.sub(Pq[1],Pq[2]))+V.len(V.sub(Pq[2],Pq[3]))>.150)continue;lock(b,Pq,rr(.021,.029),{tone:rr(-.05,.16),lift:.003+rr(0,.011),tip:R()<.30&&z>1.45?1:0,flick:rr(.012,.022)});}
 [[1.362,5,.024],[1.322,4,.023]].forEach(([z,n,w],r)=>{for(let i=0;i<n;i++){const W=hairV.T(z)[1]*.74,x=lerp(-W,W,i/(n-1))+rr(-.006,.006),q=z+rr(-.008,.008),s=rr(-.010,.010);lock(b,[at(x*1.04-s,q+.032),at(x+s,q+.006),at(x*.93+s,q-.022),at(x*.84-s,q-.05)],w,{tone:rr(-.02,.12)});}});
 // crown, seen from above: a loose whirl
 const T=from(2,1);for(let i=0;i<13;i++){const a=i*2.4+.4,d=.020+.092*Math.sqrt(i/13),cx=Math.cos(a)*d*1.02,cy=-.018+Math.sin(a)*d*1.05,h=a+1.35+rr(-.4,.4),L=rr(.036,.046),ux=Math.cos(h)*L,uy=Math.sin(h)*L;lock(b,[T(cx-ux,cy-uy),T(cx-ux*.35-uy*.4,cy-uy*.35+ux*.4),T(cx+ux*.4-uy*.45,cy+uy*.4+ux*.45),T(cx+ux,cy+uy)],rr(.022,.029),{tone:rr(.0,.16),lift:.002+rr(0,.009)});}
 // a few tips that break the outline, as drawn
 lock(b,[T(.028,-.085),T(.052,-.075),T(.080,-.060),T(.108,-.055)],.012,{tip:1});lock(b,[T(-.045,-.07),T(-.066,-.055),T(-.080,-.03),T(-.076,-.002)],.012,{tip:1});
 // small loose curls between and over the big ones: they make it fluffy
 const inHair=p=>hairSdf(...p)<.006&&!(p[1]<-.085&&p[2]<1.560)&&!(Math.abs(p[0])>.10&&p[1]<-.005&&p[2]<1.50)&&p[2]>1.335&&!(Math.abs(p[0])>.115&&p[2]<1.41),W=[];
 for(let k=0;k<6000&&W.length<62;k++){const a=rr(0,2*Math.PI),e=rr(-.55,1.5),d=[Math.cos(a)*Math.cos(e),Math.sin(a)*Math.cos(e),Math.sin(e)];let p=[0,.01,1.47],s=.34;for(let i=0;i<120;i++){const q=V.add([0,.01,1.47],V.mul(d,s)),D=hairV(...q);if(D<5e-4){p=q;break;}s-=Math.max(5e-4,D*.6);}
  if(s<.05||!inHair(p)||W.some(q=>V.len(V.sub(q,p))<.036))continue;W.push(p);}
 for(const p of W){const n=grad(hairV,...p,.02),down=V.norm(V.sub([rr(-.8,.8),rr(-.8,.8),-1],V.mul(n,V.dot([0,0,-1],n)))),g=V.norm(V.sub(down,V.mul(n,V.dot(down,n)))),s=V.mul(V.cross(n,g),R()<.5?1:-1),L=rr(.040,.054),at3=(a,c)=>push(hairV,V.add(p,V.add(V.mul(g,a*L),V.mul(s,c*L))),0),P=[at3(-.95,-.35),at3(-.42,.30),at3(.30,.38),at3(.80,-.10),at3(.72,-.50)];
  if(P.some(q=>!inHair(q)&&q[2]<1.56))continue;lock(b,P,rr(.0105,.0155),{tone:rr(.0,.12),lift:rr(.011,.017),tip:1,thin:1,flick:rr(.004,.016)});}
 // the hooks that break the outline on the sheet: point on the hair, way it grows, size
 const hook=(p0,dir,L,w,up=0)=>{L*=1.02;w*=1.18;const bendy=(R()<.5?-1:1)*rr(.35,.6);const p=push(hairV,p0,0),n=grad(hairV,...p,.02),g=V.norm(V.sub(dir,V.mul(n,V.dot(dir,n)))),P=(a,c)=>V.add(p,V.add(V.add(V.mul(g,a*L),V.mul(V.cross(n,g),bendy*L*a*a)),V.mul(n,c*L*.8+up))),c=spline([P(-1.0,-.12),P(-.5,.20),P(.0,.46),P(.45,.58),P(.82,.52),P(1.02,.30)]);b.tube(c,v=>w*1.12*Math.max(.02,Math.pow(sstep(-.12,.30,v),.6)*Math.pow(1-v,.62)*1.22),18,28,(u,v)=>lockCol(.05)(v,clamp(Math.sin(u*2*Math.PI)*.4+.7),0),{up:n,flat:.75,strand:true});};
 [[[-.150,-.03,1.585],[-.25,0,1],.046,.013],[[-.172,-.02,1.50],[-.1,-.1,1],.040,.011],[[-.166,.01,1.455],[0,-.2,-1],.036,.010],[[.110,-.05,1.632],[1,-.1,.1],.046,.013],[[.172,-.02,1.52],[.1,-.2,1],.040,.011],[[.166,.01,1.46],[0,-.2,-1],.036,.010],[[-.03,-.07,1.655],[.7,-.6,.2],.044,.013],[[.03,-.02,1.66],[-.6,-.7,.2],.040,.012],[[.0,.15,1.585],[.2,.3,1],.046,.013],[[-.06,.165,1.53],[-.2,.1,1],.042,.012],[[.07,.175,1.49],[.3,.1,-1],.040,.012],[[-.05,.180,1.44],[-.3,0,-1],.038,.011],[[.02,.08,1.65],[.4,1,.1],.044,.013],[[-.08,.06,1.64],[-1,.4,.1],.042,.012],[[.09,.07,1.63],[.8,.6,.1],.042,.012]].forEach(a=>hook(...a));
 // big loose curls round the edge, seen from the front as a soft bumpy outline
 [[-.165,.035,1.425,1,-.5,.013],[-.172,.012,1.478,.9,.6,.015],[-.174,-.040,1.545,-.8,.9,.017],[-.152,-.045,1.590,.9,.5,.017],[-.118,-.055,1.628,-.3,.6,.018],[-.060,-.06,1.655,.6,.1,.019],[.0,-.065,1.66,-.7,.1,.018],[.055,-.055,1.655,.5,.2,.020],[.112,-.05,1.632,.8,-.4,.019],[.152,-.045,1.592,.9,.5,.017],[.174,-.035,1.550,-.8,.9,.018],[.172,.016,1.484,.9,.6,.015],[.165,.030,1.430,1,-.5,.013],
  [-.12,.09,1.60,.6,.8,.018],[.12,.09,1.60,.6,.8,.018],[-.06,.13,1.61,-.5,1,.018],[.05,.135,1.605,.5,1,.018],[0,.165,1.55,.3,1,.018]].forEach(([x,y,z,a,c,w])=>hook([x,y,z],Math.abs(x)>.13?[0,a,c]:[a*(Math.abs(x)<.1?1:1),.25,c],.040,w,.007));
 return b.out();});

// ================= T-SHIRT, HOODIE =================
M.part('InnerTee','Fleece',()=>mesh((x,y,z)=>smax(cone([0,.002,1.06],[0,.004,1.172],.086,.0545)(x,y*1.08,z),z-1.176,.008),[-.10,-.10,1.05],[.10,.10,1.185],.0026*Q,true),(x,y,z)=>mx(C.white,C.whiteD,.5*Math.exp(-(((z-1.163)/.0022)**2))));
const torso=solid([[.640,0,.172,-.128,.134],[.650,0,.184,-.139,.144],[.668,0,.1945,-.149,.153],[.70,0,.1955,-.158,.160],[.74,0,.190,-.160,.163],[.80,0,.174,-.150,.157],[.86,0,.160,-.142,.150],[.92,0,.150,-.136,.144],[1.0,0,.146,-.124,.134],[1.05,0,.146,-.112,.124],[1.09,0,.134,-.096,.110],[1.12,0,.108,-.078,.092],[1.145,0,.07,-.05,.06]],{n:2.35,k:.010});
const limb=(P,sy=1)=>{const n=P.length;return(x,y,z)=>{let d=9;for(let i=0;i<n-1;i++)d=smin(d,LC(P[i],P[i+1])(x,y,z),.06);return d;};};const lc=new Map(),LC=(a,b)=>{const k=a.join()+b.join();if(!lc.has(k))lc.set(k,cone(a.slice(0,3),b.slice(0,3),a[3],b[3]));return lc.get(k);};
const REST=process.env.POSE==='rest',BEND=process.env.BEND==='1';
export const AS=[.122,.022,1.058],AD=V.norm([.72,0,-.69]),on1=t=>V.add(AS,V.mul(AD,t));
const slL=REST?limb([[...on1(0),.056],[...on1(.09),.0575],[...on1(.18),.062],[...on1(.262),.071],[...on1(.292),.0725]]):limb([[.128,.022,1.060,.056],[.168,.034,.985,.058],[.198,.040,.915,.062],[.225,.032,.835,.071],[.236,.024,.797,.0725]]);
const WL=[.245,.006,.702],slLcut=REST?(x,y,z)=>smax(slL(x,y,z),V.dot(V.sub([x,y,z],AS),AD)-.325,.020):(x,y,z)=>smax(slL(x,y,z),.729-z-.10*(y-.02),.020);
const slR=REST?(x,y,z)=>slL(-x,y,z):limb([[-.128,.022,1.060,.056],[-.176,.030,.985,.060],[-.214,.016,.905,.072],[-.226,-.030,.866,.080]]);
const cuffA=V.norm([-.55,-.42,.70]),CR=[-.206,-.092,.935];const slRcut=REST?(x,y,z)=>slLcut(-x,y,z):(x,y,z)=>smax(slR(x,y,z),V.dot(V.sub([x,y,z],CR),cuffA)+.026,.022);
// hood: a thick rolled collar that opens in a V, and the bag that hangs on the back
const hoodP=[[0,-.112,1.098,.026],[.046,-.098,1.119,.030],[.092,-.062,1.147,.034],[.130,-.006,1.170,.037],[.132,.062,1.180,.039],[.092,.122,1.182,.039],[0,.146,1.182,.040]];
const hoodRoll=limb(hoodP),hoodBag=solid([[.996,0,.035,.120,.160],[1.010,0,.070,.085,.182],[1.04,0,.100,.05,.196],[1.08,0,.126,.03,.202],[1.12,0,.146,.02,.2035],[1.16,0,.154,.03,.200],[1.19,0,.142,.05,.188],[1.214,0,.105,.08,.165]],{n:2.2,k:.012});
const hoodIn=(x,y,z)=>Math.max(ell([0,.026,1.222],[.092,.088,.090])(x,y,z),-(y+.2));
const hood=(x0,y,z)=>{const x=Math.abs(x0);let d=smin(hoodRoll(x,y,z),hoodBag(x,y,z),.045);d=smax(d,-hoodIn(x,y,z),.012);d-=.0016*Math.sin(z*48+x*14)*sstep(.10,.18,y);return d;};
const neckV=(x,y,z)=>Math.max(Math.abs(x)-(.004+.92*Math.max(0,z-1.0915)),y+.02,1.088-z)*.75;
// pocket and hem, drawn as outlines on the front
const PK=both([[0,.8275],[.106,.8275],[.158,.712],[.170,.664],[0,.660]]);
const pk=(x,z)=>sdPoly(PK,x,z);
const body=(x,y,z)=>{let d=torso(x,y,z);d-=.0022*noise(x*9,y*9,z*7);if(y<-.03&&z<.86&&z>.63){const e=pk(x,z);d-=.0075*sstep(.0025,-.0045,e);d+=.0016*Math.exp(-(((e+.011)/.0016)**2));}
 const kk=lerp(.014,.050,sstep(.93,1.05,z));d=smin(d,slLcut(x,y,z),kk);d=smin(d,slRcut(x,y,z),kk);d=smax(d,-neckV(x,y,z),.007);return d;};
const hoodie=(x,y,z)=>smin(body(x,y,z),smax(hood(x,y,z),-neckV(x,y,z),.007),.006);
M.part('Hoodie','Fleece',()=>hoodCol(mesh(hoodie,[REST?-.43:-.34,-.20,.630],[REST?.43:.34,.235,1.275],.0034*Q,true)));
function hoodCol(m){return warpEach(paint(m,(x,y,z)=>{let c=mx(C.lime,C.limeL,.18+.25*noise(x*20,y*20,z*20));
 if(y<-.03&&z<.86&&z>.65){const e=pk(x,z);c=mx(c,C.limeD,.55*Math.exp(-(((e+.011)/.0024)**2))+.5*sstep(.0065,.002,Math.abs(e-.0025)));}
 const h=hood(x,y,z),t=body(x,y,z);c=mx(c,C.limeD,.55*sstep(.010,.0,Math.abs(h-t))*sstep(.02,.0,Math.max(h,t)));c=mx(c,C.limeD,.5*sstep(.012,0,hoodIn(Math.abs(x),y,z))*sstep(1.13,1.17,z));
 const sl=Math.min(slLcut(x,y,z),slRcut(x,y,z)),to=torso(x,y,z);return mx(c,C.limeD,.45*sstep(.010,0,Math.abs(sl-to))*sstep(.02,0,Math.max(sl,to)));}),armTest);}
const solidHem=(()=>{const f=solid([[.58,0,.171,-.127,.133],[.605,0,.1765,-.132,.138],[.635,0,.1785,-.134,.140],[.69,0,.176,-.132,.137]],{n:2.35});return f;})();
M.part('HoodieHem','Fleece',()=>mesh((x,y,z)=>{const a=Math.atan2(y*1.35,x);return smax(smax(solidHem(x,y,z)+.0011*Math.cos(a*100),z-.668,.004),.596-z,.008);},[-.20,-.155,.588],[.20,.16,.676],.0026*Q,true),(x,y,z)=>mx(C.limeD,C.lime,.62+.30*Math.cos(Math.atan2(y*1.35,x)*100)));
const cloth=(x,z)=>{let y=-.25;for(let i=0;i<200;i++){const d=hoodie(x,y,z);if(d<3e-4)break;y+=Math.max(3e-4,d*.7);}return y;};
M.part('Drawstrings','Cloth',()=>{const b=new Bag();for(const X of[-.0535,.0465]){const zs=[1.106,1.085,1.05,1.0,.95,.9015].map((z,i)=>[X+.001*i*(X<0?-.5:.5),cloth(X,z)-(i===0?-.004:.0035),z]);const p=spline(zs);b.tube(p,v=>v>.94?.0062:v>.925?.0048:.0055,16,60,(u,v)=>v>.93?C.whiteD:C.white,{up:[1,0,0]});}return b.out();});
const cuffTube=(b,c,a,h,r0,r1,ry,up)=>b.tube(t=>V.add(c,V.mul(a,lerp(-h,h,t))),v=>lerp(r0,r1,v)*(1-.10*Math.pow(Math.abs(v*2-1),8)),180,18,(u,v)=>mx(C.cuffD,C.cuff,.72+.28*Math.cos(u*2*Math.PI*30)),{up,flat:ry,mod:u=>1+.012*Math.cos(u*2*Math.PI*30)});
M.part('WristCuffs','Fleece',()=>{const b=new Bag();if(REST){for(const s of[1,-1]){const c=on1(.347);cuffTube(b,[s*c[0],c[1],c[2]],[s*AD[0],0,AD[2]],.028,.0415,.0395,1.08,[0,1,0]);}return warpEach(b.out(),armTest);}cuffTube(b,V.add(WL,[0,0,.004]),V.norm([.06,-.03,-1]),.028,.0415,.0395,1.12,[0,1,0]);cuffTube(b,CR,cuffA,.030,.0475,.0455,1,[0,0,1]);return b.out();});

// ---- soft: rub the clay smooth; and the bending test (BEND=1 with POSE=rest): the right arm and fingers are bent the way a skeleton would
function soft(m,it){const n=m.p.length/3,p=Float32Array.from(m.p);for(let k=0;k<it;k++){const s=new Float32Array(n*3),c=new Uint8Array(n);for(let i=0;i<m.f.length;i+=4)for(let e=0;e<4;e++){const a=m.f[i+e],b=m.f[i+(e+1)%4];if(a===b)continue;for(let q=0;q<3;q++)s[a*3+q]+=p[b*3+q];c[a]++;}for(let i=0;i<n;i++)if(c[i])for(let q=0;q<3;q++)p[i*3+q]+=.5*(s[i*3+q]/c[i]-p[i*3+q]);}return{...m,p};}
function warpEach(m,fn){const p=new Float32Array(m.p.length);for(let i=0;i<p.length;i+=3)p.set(fn(m.p[i],m.p[i+1],m.p[i+2]),i);return{...m,p};}
function rot(p,o,ax,a){const v=V.sub(p,o),c=Math.cos(a),s=Math.sin(a);return V.add(o,V.add(V.add(V.mul(v,c),V.mul(V.cross(ax,v),s)),V.mul(ax,V.dot(ax,v)*(1-c))));}
function curlTest(x,y,z){let p=[x,y,z];if(x<1.5||y>1.02+.30*(x-1.75))return p;const B=[.74,.25,-.25,-.72],S=[1.5,.5,-.5,-1.5].map(k=>k*.27);let f=0,d=9;B.forEach((b,i)=>{const e=Math.abs(y-b-S[i]*Math.max(0,x-1.75));if(e<d){d=e;f=i;}});
 const A=[.05,1.25,1.25,1.25][f],L=.74*[1,1.1,1.02,.83][f];for(const[k,g]of[[2,.56],[1,.74],[0,0]]){const xj=1.80+(k===0?0:k===1?1.02*L:1.76*L);p=rot(p,[xj,0,.0],[0,-1,0],A*sstep(xj-.16,xj+.16,x));}return p;}
function armTest(x,y,z){if(!BEND||x>0)return[x,y,z];let p=[-x,y,z];const v=V.sub(p,AS),t=V.dot(v,AD),rad=V.len(V.sub(v,V.mul(AD,t))),m=sstep(.135,.095,rad)*sstep(-.02,.05,t);if(t<.0)return[x,y,z];
 p=rot(p,on1(.195),V.norm([.15,-.9,.35]),1.45*m*sstep(.135,.255,t));p=rot(p,AS,[0,-1,0],.35*m*sstep(.0,.12,t));return[-p[0],p[1],p[2]];}

// ================= HANDS =================
M.part('Hands','Skin',()=>{const col=(x,y,z)=>mx(mx(C.skin,C.blush,.30*sstep(2.4,4.2,x)),C.skinL,.25*sstep(.1,.5,z));
 const F={spread:.27,thick:1.0,lens:.76,wrist:1.1},SC=.0385;
 const r=hand({curl:[[.06,.12,.10],[.04,.10,.10],[.07,.14,.12],[.12,.18,.14]],thumb:[[.3,.72,.25],[.95,1.32,.42],[1.5,1.74,.52],[1.9,2.08,.55]],...F});
 const l=hand({curl:[[.30,.38,.28],[.34,.42,.30],[.38,.46,.34],[.42,.52,.38]],thumb:[[.3,.72,.35],[.9,1.18,.62],[1.42,1.36,.90],[1.82,1.34,1.12]],...F});
 const q=hand({curl:[.05,.09,.07],thumb:[[.3,.72,.28],[.92,1.28,.46],[1.44,1.68,.58],[1.84,1.98,.62]],...F});
 const mk=h=>paint(soft(mesh(h.f,h.lo,h.hi,.042*Q,true),Math.round(14/Q/Q)),col);
 if(REST){const PN=V.norm([-AD[2]*-1,0,-AD[0]]),T=[0,-1,0],h=mk(q),hb=BEND?warpEach(h,curlTest):h,o=on1(.381);return warpEach(join([1,-1].map(s=>warp(s<0?hb:h,frame([s*o[0],o[1],o[2]],[s*AD[0],0,AD[2]],T,[s*PN[0],0,PN[2]],SC)))),armTest);}
 const X=V.norm([-.82,-.22,.53]),P0=V.norm([.22,-.80,.36]),Zp=V.norm(V.sub(P0,V.mul(X,V.dot(P0,X)))),Y=V.cross(X,Zp).map((v,i,a)=>a[2]<0?-v:v);
 const DL=V.norm([.03,-.10,-1]),PL=V.norm(V.sub([-.92,.34,0],V.mul(DL,V.dot([-.92,.34,0],DL)))),TL=V.cross(PL,DL).map((v,i,a)=>a[1]>0?-v:v);
 return join([warp(mk(r),frame(V.add(CR,V.mul(cuffA,.034)),X,Y,Zp,SC)),warp(mk(l),frame([.246,.004,.670],DL,TL,PL,SC))]);});

// ================= JOGGERS =================
const leg=solid([[.236,.103,.048,-.012,.090],[.244,.103,.060,-.028,.102],[.262,.104,.076,-.044,.116],[.288,.105,.085,-.052,.121],[.324,.1055,.089,-.057,.121],[.36,.103,.084,-.064,.113],[.396,.100,.0805,-.076,.104],[.48,.096,.082,-.090,.103],[.56,.091,.083,-.099,.106],[.61,.086,.077,-.096,.102]],{n:2.1,k:.012}),hips=solid([[.565,0,.150,-.095,.105],[.60,0,.160,-.102,.108],[.65,0,.156,-.100,.106]],{n:2.4,k:.03});
M.part('Joggers','Fleece',()=>mesh((x0,y,z)=>{const x=Math.abs(x0);let d=smin(leg(x,y,z),hips(x0,y,z),.022);const s=x0<0?1:-1;
 // the folds of the drawing: two soft rolls above the cuff, a dent behind the knee
 const a=Math.atan2(y-.034,x-.103);d+=.0085*Math.exp(-(((z-(.296+.012*Math.sin(a*2+s)))/.0095)**2))*(.55+.45*Math.sin(a*3+s*1.3));d-=.0045*Math.exp(-(((z-.268)/.012)**2));d+=.0052*Math.exp(-(((z-(.405+.01*Math.sin(a+s)))/.016)**2))*(.5+.5*Math.sin(a*2+2+s));d-=.0016*noise(x0*13,y*13,z*10);
 d+=.0012*Math.exp(-(((y-.036)/.0016)**2))*sstep(.10,.12,x)*sstep(.62,.58,z);return d;},[-.21,-.125,.225],[.21,.14,.665],.0036*Q,true),(x0,y,z)=>{const x=Math.abs(x0);return mx(mx(C.pants,C.pantsD,.35*Math.exp(-(((y-.036)/.0026)**2))*sstep(.10,.12,x)),C.pantsD,.35*sstep(.02,0,x)*sstep(.62,.56,z));});
M.part('AnkleCuffs','Fleece',()=>{const b=new Bag();for(const s of[1,-1])cuffTube(b,[s*.103,.038,.2145],[0,0,-1],.0255,.0515,.0495,1.10,[0,1,0]);return b.out();});
M.part('Ankles','Skin',()=>{const b=new Bag();for(const s of[1,-1])b.tube(t=>[s*.103,.040,lerp(.215,.095,t)],()=>.0385,40,10,()=>C.skin,{up:[0,1,0]});return b.out();});

// ================= SNEAKERS: footprint + top line, then the leather panels =================
const FPs=spline([[0,.086],[.034,.081],[.057,.056],[.064,.012],[.066,-.040],[.074,-.090],[.083,-.135],[.079,-.176],[.054,-.207],[.029,-.2185],[0,-.222]]),FP=both([...Array(61).keys()].map(i=>i===60?[0,-.222]:i===0?[0,.086]:FPs(i/60)));const fp=(x,y)=>sdPoly(FP,x,y);
const topL=table([[-.222,.070],[-.200,.087],[-.17,.100],[-.13,.114],[-.09,.137],[-.062,.153],[-.030,.160],[.0,.150],[.025,.138],[.05,.143],[.072,.162],[.086,.168]]);
const upper0=(x,y,z)=>{const f=fp(x,y),h=topL(y)[0],w=lerp(.074,.082,sstep(-.03,-.12,y)),s=Math.abs(x)/w;const top=h-.017*s**4*sstep(.03,-.02,y)-.004*s*s;return smax(smax(f+.006+.17*Math.max(0,z-.050)*sstep(.10,-.06,y)+.12*Math.max(0,z-.05),(z-top)*.85,.020),.030-z,.004);};
const hole=(x,y,z)=>ell([0,.016,.170],[.0405,.052,.080])(x,y,z);
const toeP=both([...Array(25).keys()].map(i=>{const a=i/24*Math.PI;return[.0605*Math.sin(a)**.85*(1-.10*Math.cos(a)),-.153+.040*Math.cos(a)];})),toe=(x,y)=>sdPoly(toeP,x,y);
const strP=[[-.062,.104],[-.026,.112],[.012,.040],[-.034,.040]],str=(y,z)=>sdPoly(strP,y,z);
const collar=(y,z)=>topL(y)[0]-z;const panels=(x,y,z)=>{ // distance to the nearest seam
 const e=[];if(z>.06)e.push(Math.abs(toe(x,y)));if(Math.abs(x)>.040)e.push(Math.abs(str(y,z)));if(y>-.012)e.push(Math.abs(collar(y,z)-.030)*.9);if(Math.abs(x)>.02&&y>.02&&collar(y,z)>.030)e.push(Math.abs(y-.026-.85*(z-.05)));return Math.min(9,...e);};
const upper=(x,y,z)=>{let d=smax(upper0(x,y,z),-hole(x,y,z),.012);if(y>-.02)d-=.0035*sstep(.034,.020,collar(y,z));if(Math.abs(d)<.02)d+=.0014*Math.exp(-((panels(x,y,z)/.0016)**2));return d;};
function shoe(s){const an=s*.13,ca=Math.cos(an),sa=Math.sin(an),W=(x,y,z)=>[s*.106+x*ca-y*sa,.038+x*sa+y*ca,z],q=.0017*Q;
 const sole=paint(mesh((x,y,z)=>smax(smax(fp(x,y)-.003+.0016*Math.exp(-(((z-.036)/.0022)**2)),z-.0445,.006),-z,.005),[-.096,-.235,-.006],[.096,.100,.052],q,true),(x,y,z)=>mx(C.white,C.whiteD,.6*Math.exp(-(((z-.036)/.0026)**2))+.15));
 const up=paint(mesh(upper,[-.092,-.232,.024],[.092,.098,.176],q,true),(x,y,z)=>{let c=C.lime;if(z>.06&&toe(x,y)<0)c=C.white;if(Math.abs(x)>.040&&str(y,z)<0)c=C.white;if(y>-.012&&collar(y,z)<.030)c=mx(C.white,C.whiteD,.25);if(hole(x,y,z)<.004)c=C.whiteD;return mx(c,C.limeDD,.62*Math.exp(-((panels(x,y,z)/.0019)**2)));});
 const tng=paint(mesh((x,y,z)=>{const t=(z-.13);return smax(Math.abs(y+.050-.22*t)-.0075,((Math.abs(x)/.037)**3+(Math.max(0,z-.12)/.070)**3)**(1/3)*.034-.034,.006);},[-.05,-.085,.09],[.05,.02,.195],q,true),()=>C.lime);
 const b=new Bag(),on=(x,y,o)=>{let z=.24;for(let i=0;i<200;i++){const d=upper0(x,y,z);if(d<3e-4)break;z-=Math.max(3e-4,d*.7);}return[x,y,z+o];};
 const lace=(p,o)=>b.tube(spline(p.map(([x,y,l])=>on(x,y,(l||0)+o))),()=>.0082,14,30,(u)=>mx(C.white,C.whiteD,.2+.2*Math.cos(u*4*Math.PI)),{up:[0,0,1],flat:.42});
 const Y=[-.032,-.060,-.086,-.108];for(let i=0;i<3;i++)for(const k of[1,-1])lace([[k*.046,Y[i]],[k*.024,lerp(Y[i],Y[i+1],.28),.002],[0,(Y[i]+Y[i+1])/2,k>0?.0065:.0015],[-k*.024,lerp(Y[i],Y[i+1],.72),.002],[-k*.046,Y[i+1]]],.0025);
 lace([[-.045,Y[3]],[-.02,Y[3]-.002,.001],[.02,Y[3]-.002,.001],[.045,Y[3]]],.003);
 return join([sole,up,tng,b.out()].map(m=>warp(m,W)));}
M.part('ShoeRight','Paint',()=>shoe(-1));M.part('ShoeLeft','Paint',()=>shoe(1));

M.done({backdrop:[.80,.74,.62],closeups:[{label:'face',at:[0,-.04,1.44],size:.36,turn:0,high:.03},{label:'face_3q',at:[0,-.02,1.44],size:.38,turn:35,high:.04},{label:'face_side',at:[0,0,1.44],size:.38,turn:90,high:.02},{label:'hair_back',at:[0,.02,1.45],size:.38,turn:180,high:.12},{label:'left side',at:[0,0,.84],size:1.62,turn:-90,high:.02},{label:'hood',at:[0,.10,1.15],size:.42,turn:200,high:.45},{label:'hands',at:[-.24,-.12,.98],size:.24,turn:0,high:.05},{label:'shoes',at:[0,-.05,.10],size:.34,turn:28,high:.25},...(BEND?[['bend hand',[-.39,0,1.13],0],['bend hand 2',[-.39,0,1.13],-40],['bend elbow',[-.30,.0,1.03],0]]:REST?[['hand R',[-.44,.0,.745],0],['hand R top',[-.44,.0,.745],50],['hand R back',[-.44,.0,.745],180],['hand L',[.44,.0,.745],0]]:[['hand R side',[-.27,-.13,.995],60],['hand R back',[-.27,-.13,.995],200],['hand L',[.246,0,.61],0],['hand L side',[.246,0,.61],-70]]).map(([label,at,turn])=>({label,at,size:.22,turn,high:.1}))],
 match:[{image:'../toby_sheet.png',crop:[55,125,240,585],k:.003,cx:173.5,ground:700,turn:0},{image:'../toby_sheet.png',crop:[505,125,175,585],k:.003,cx:588,ground:700,turn:90}]});
