// Gilu the palm squirrel, sculpted 3.8 times life size, facing -Y, left side +X. The floor lies at z = FL0 while sculpting. node model.mjs <outdir> [quality 1=full 1.6=draft]
// Writes the clay and fur parts for parts.load_sculpt, and joints.json with every number the light mesh and the skeleton need.
import fs from 'fs';
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,spline,mesh,grad,push,Bag,hex,scatter,Model,mirrorX,hand,frame,warp,paint,strapOn,cavity,join} from '../../kit/sculpt.mjs';
const OUT=process.argv[2],Q=+(process.argv[3]||1),M=new Model(OUT);
const C={fur:hex('#97744f'),warm:hex('#a87a4e'),dark:hex('#4a3426'),deep:hex('#2c1d15'),tip:hex('#c9ab82'),cream:hex('#f3e0ba'),creamD:hex('#d9bd8c'),white:hex('#fbf1d8'),rust:hex('#b9743f'),skin:hex('#a2715e'),paw:hex('#b98374'),pink:hex('#d58a7c'),nose:hex('#a8564c'),noseD:hex('#5a2620'),lid:hex('#2a1812'),claw:hex('#3a2820'),red:hex('#c4200f'),redD:hex('#7d1210'),seed:hex('#5a2310'),seedL:hex('#a5521f'),gold:hex('#d9a441')};
const mx=(a,b,t)=>V.mix(a,b,clamp(t)),mir=f=>(x,y,z)=>f(Math.abs(x),y,z);
// ================= JOINTS =================
const FL0=.28,SH=[.120,.000,.892],EL=[.212,.048,.755],WR=[.264,-.056,.645],HP=[.105,.06,.580],KN=[.205,-.085,.480],AN=[.172,.080,.346];
const spine=[[0,.062,.565],[0,.062,.645],[0,.048,.745],[0,.032,.840],[0,.020,.935],[0,.016,1.020],[0,.0,1.35]];
const EYE=[.108,-.090,1.142],ER=.067,eN=V.norm([.50,-.86,.05]),eW=V.norm(V.sub([0,0,1],V.mul(eN,eN[2]))),eU=V.cross(eN,eW).map((v,i,a)=>a[0]<0?-v:v);
const PC=[0,-.045,1.125],MW=.056; // PC: middle of the head, every point of the face can be seen from there
const mouthZ=x=>1.0555+3.6*x*x+.0045*Math.exp(-((x/.010)**2));
const tailP=[[0,.165,.535],[0,.285,.480],[0,.415,.490],[0,.525,.590],[0,.575,.740],[0,.570,.900],[0,.550,1.060],[0,.570,1.220],[0,.650,1.340],[0,.770,1.365]];
const tailC=spline(tailP),tailR=t=>.056+.112*sstep(0,.42,t)-.056*sstep(.8,1,t);
const pale=c=>c[0]>.55?.55:1; // pale fur keeps soft shadows
// ================= HEAD =================
const HS={skull:ell([0,.020,1.184],[.192,.180,.172]),cheek:ell([.098,-.036,1.084],[.114,.112,.092]),muz:ell([0,-.120,1.078],[.082,.092,.060]),pad:ell([.032,-.176,1.071],[.038,.040,.031]),bridge:cone([0,-.085,1.190],[0,-.180,1.110],.062,.032),chin:ell([0,-.115,1.032],[.056,.074,.033]),brow:ell([.088,-.092,1.226],[.060,.046,.028]),lid:sph(EYE,ER+.0062),neck:cone([0,.02,.96],[0,.02,1.08],.10,.13)};
export const headBase=mir((x,y,z)=>{const s=HS;let d=smin(s.skull(x,y,z),s.cheek(x,y,z),.07);d=smin(d,s.muz(x,y,z),.055);d=smin(d,s.bridge(x,y,z),.05);d=smin(d,s.chin(x,y,z),.035);d=smin(d,s.pad(x,y,z),.024);d=smin(d,s.brow(x,y,z),.035);d=smin(d,s.neck(x,y,z),.05);return smin(d,s.lid(x,y,z),.026);});
const eyeLocal=(x,y,z)=>{const d=[Math.abs(x)-EYE[0],y-EYE[1],z-EYE[2]],a=V.dot(d,eN),u=V.dot(d,eU),w=V.dot(d,eW);return{l:Math.atan2(u,a),f:Math.atan2(w,Math.hypot(a,u)),r:Math.hypot(...d),a};};
const L0=.90,FU=.77,FL=.79,TILT=.13; // eye opening in angles seen from the middle of the eyeball
const rimP=[...Array(72).keys()].map(i=>{const a=i/72*2*Math.PI,l=L0*Math.cos(a),f=Math.sin(a)*(Math.sin(a)>0?FU:FL)+TILT*l,r=ER+.004;return V.add(EYE,V.add(V.mul(eN,Math.cos(f)*Math.cos(l)*r),V.add(V.mul(eU,Math.cos(f)*Math.sin(l)*r),V.mul(eW,Math.sin(f)*r))));});
const lidOpen=(x,y,z)=>{x=Math.abs(x);const e=eyeLocal(x,y,z);if(e.r>.17)return .1;let d=9;for(let i=0;i<72;i++){const a=rimP[i],b=rimP[(i+1)%72],w=[x-a[0],y-a[1],z-a[2]],g=V.sub(b,a),t=clamp(V.dot(w,g)/V.dot(g,g));d=Math.min(d,(w[0]-g[0]*t)**2+(w[1]-g[1]*t)**2+(w[2]-g[2]*t)**2);}d=Math.sqrt(d);const f=e.f-TILT*e.l;return e.a>0&&Math.hypot(e.l/L0,f/(f>0?FU:FL))<1?-d:d;}; // <0 inside the opening, metres from its rim
const nose=ell([0,-.2115,1.103],[.0245,.0165,.0155]),nos=ell([.0122,-.2255,1.0985],[.0062,.0075,.0040]);
const nDist=(x,y,z)=>Math.hypot(x*.9,y+.221,(z-1.10)*1.15); // distance from the nose
const headSdf=(x0,y,z)=>{const x=Math.abs(x0);let d=headBase(x0,y,z);
  if(Math.abs(d)<.03){const lo=lidOpen(x,y,z),away=sstep(.03,.10,nDist(x,y,z))*sstep(.012,.035,lo);const a=Math.atan2(z-1.10,x),r=Math.hypot(x,y+.216,z-1.10);d-=.0022*away*(1-2*Math.abs(noise(a*19+4,r*7,y*6)+.5*noise(a*41,r*16+7,y*11)));}
  d=smin(d,nose(x,y,z),.007);d=smax(d,-nos(x,y,z),.004);
  if(y<-.12&&z<1.12&&z>1.0){const e=1-sstep(MW*.78,MW*1.12,x),dz=z-mouthZ(x);d+=.0085*e*Math.exp(-((dz/.0028)**2))-.0026*e*Math.exp(-(((dz-.009)/.007)**2))-.0030*e*Math.exp(-(((dz+.010)/.007)**2));d+=.0040*Math.exp(-((x/.0030)**2))*sstep(1.094,1.088,z)*sstep(.002,.007,dz)*sstep(-.13,-.18,y);d+=.0045*Math.exp(-(((x-MW)**2+(z-mouthZ(MW))**2)/.00007));}
  const lo=lidOpen(x,y,z);d-=.0030*Math.exp(-(((lo-.006)/.006)**2)); // soft lid edge
  d=smax(d,-Math.max(lo,-.05),.0035);return Math.max(d,-(Math.hypot(x-EYE[0],y-EYE[1],z-EYE[2])-(ER+.0008)));};
const furHead=(x0,y,z)=>{const x=Math.abs(x0),n=nDist(x,y,z),top=sstep(1.13,1.24,z),lo=lidOpen(x,y,z);let c=mx(C.warm,C.fur,sstep(.10,.26,n));c=mx(c,C.dark,.42*top*sstep(.12,.05,x)+.25*sstep(.0,.15,y)*sstep(1.05,1.2,z));
  c=mx(c,C.rust,.55*Math.exp(-(((x-.125)/.05)**2+((z-1.075)/.032)**2))*sstep(.05,-.05,y)); // warm cheeks
  c=mx(c,C.cream,.95*sstep(1.062,1.028,z-.10*sstep(.05,.16,x)*sstep(-.02,.08,y)+.012*sstep(.06,.0,x))*sstep(.14,.02,y)); // pale chin and throat
  c=mx(c,C.cream,.85*sstep(.055,.02,Math.hypot(x-.033,(z-1.075)*1.0,(y+.176)*.6))); // whisker pads
  c=mx(c,C.cream,.90*sstep(.025,.012,lo)*(1-.45*sstep(1.150,1.20,z))); // pale ring round the eye
  c=mx(c,C.dark,.55*Math.exp(-(((lo-.034)/.009)**2))*sstep(1.12,1.19,z));return c;};
const headCol=(x0,y,z)=>{const x=Math.abs(x0);let c=furHead(x0,y,z);const lo=lidOpen(x,y,z),dz=z-mouthZ(x);{const e=eyeLocal(x,y,z),up=sstep(-.1,.4,e.f),cor=Math.exp(-(((e.f-TILT*e.l*1.6)/.085)**2))*(sstep(.032,.006,lo));c=mx(c,C.lid,.95*Math.max(sstep(.0088+.0035*up,.0040+.0030*up,lo),cor*sstep(.6,.85,Math.abs(e.l))));}
  const nn=nose(x,y,z);if(nn<.004)c=mx(c,mx(C.nose,C.pink,.5*sstep(1.10,1.114,z)),sstep(.004,.0005,nn));if(nos(x,y,z)<.0026)c=mx(c,C.noseD,sstep(.0026,.0004,nos(x,y,z)));
  if(y<-.14){const e=1-sstep(MW*.85,MW*1.08,x);c=mx(c,C.noseD,.85*e*Math.exp(-((dz/.0030)**2)));c=mx(c,C.nose,.45*Math.exp(-((x/.0034)**2))*sstep(1.094,1.086,z)*sstep(0,.004,dz)*sstep(-.15,-.19,y));}
  if(y<-.13&&dz>.006)for(let r=0;r<3;r++)for(let i=0;i<4;i++){const wx=.018+.0125*i+.003*r,wz=1.0735+.0085*r-.0012*i;const k=(x-wx)**2+(z-wz)**2;if(k<.00003)c=mx(c,C.dark,.75*Math.exp(-k/.0000045));} // whisker dots
  return c;};
M.part('Head','Fur',()=>mesh(headSdf,[-.25,-.255,.845],[.25,.235,1.39],.0021*Q),headCol);
// ================= EARS =================
const earN=V.norm([.42,-.88,.12]),earU=V.norm(V.sub([.42,.06,1],V.mul(earN,V.dot([.42,.06,1],earN)))),earS=V.cross(earU,earN),earC=[.146,.022,1.332];
const eP=(s,u,n)=>V.add(earC,V.add(V.mul(earS,s),V.add(V.mul(earU,u),V.mul(earN,n))));
const earOut=frameEll(eP(0,0,0),[earS,earU,earN],[.056,.066,.021]),earTip=cone(eP(0,.02,-.002),eP(0,.083,-.004),.040,.012),earIn=frameEll(eP(0,-.002,.019),[earS,earU,earN],[.040,.054,.020]),earInT=cone(eP(0,.02,.017),eP(0,.066,.013),.027,.006);
const earBase=(x,y,z)=>smin(earOut(x,y,z),earTip(x,y,z),.03);
const earSdf=(x,y,z)=>{let d=smin(earBase(x,y,z),cone(eP(0,-.05,-.004),eP(0,-.085,-.01),.036,.040)(x,y,z),.03);d=smax(d,-smin(earIn(x,y,z),earInT(x,y,z),.02),.008);return d-.0010*(1-2*Math.abs(noise(x*90,y*90,z*40)));};
M.part('Ears','Fur',()=>mirrorX(mesh(earSdf,[.02,-.075,1.20],[.262,.115,1.475],.0019*Q)),(x0,y,z)=>{const x=Math.abs(x0),i=Math.min(earIn(x,y,z),earInT(x,y,z)),q=V.sub([x,y,z],earC),n=V.dot(q,earN),u=V.dot(q,earU);let c=mx(C.fur,C.dark,.25+.5*sstep(.02,.09,u));if(n>-.012)c=mx(c,mx(C.pink,C.paw,.3+.4*sstep(-.05,.04,u)),sstep(.0055,.001,i));return c;});
// ================= EYES =================
M.part('Eyes','Eye',()=>{const b=new Bag();for(const s of[1,-1]){const N=[eN[0]*s,eN[1],eN[2]],U=[eU[0]*s,eU[1],eU[2]],c=[EYE[0]*s,EYE[1],EYE[2]];
  b.grid(72,56,(u,v)=>{const t=v*Math.PI,a=u*2*Math.PI,r=ER;return V.add(c,V.add(V.mul(N,Math.cos(t)*r),V.add(V.mul(U,Math.sin(t)*Math.cos(a)*r*s),V.mul(eW,Math.sin(t)*Math.sin(a)*r))));},(u,v)=>{ // near black, a warm brown glow low down, two soft light spots
    const t=v*Math.PI,a=u*2*Math.PI,px=Math.sin(t)*Math.cos(a),pz=Math.sin(t)*Math.sin(a);let k=hex('#0a0504');const glow=sstep(.36,.60,Math.hypot(px,pz))*sstep(.98,.72,Math.hypot(px,pz));k=mx(k,hex('#5a260c'),glow*(.10+.75*sstep(-.05,-.65,pz)));k=mx(k,hex('#a4581c'),.40*glow*sstep(-.38,-.66,pz)*(.7+.3*Math.sin(a*26)));
    k=mx(k,[.93,.96,1],sstep(.155,.125,Math.hypot((px+.26)*1.0,(pz-.36)*.92)));k=mx(k,[.75,.82,.9],.85*sstep(.070,.050,Math.hypot(px-.27,pz+.22)));return k;},{closeU:true});}return b.out(true);});
// ================= BODY =================
const B={pel:ell([0,.068,.562],[.186,.168,.150]),bel:ell([0,.000,.700],[.180,.174,.172]),chest:ell([0,.002,.868],[.143,.136,.142]),neck:cone([0,.012,.95],[0,.012,1.03],.116,.118),sho:ell([.108,.000,.890],[.058,.062,.066]),ua:cone(SH,EL,.047,.036),bi:ell(V.add(V.mix(SH,EL,.45),[.004,.0,-.002]),[.042,.043,.060]),fa:cone(EL,WR,.036,.0235),fam:ell(V.mix(EL,WR,.3),[.036,.039,.046]),
  th:cone([.118,.05,.565],[.190,-.055,.490],.116,.080),hau:ell([.162,.004,.508],[.098,.156,.122]),kn:ell([.200,-.074,.478],[.058,.058,.060]),shin:cone(KN,AN,.056,.036),calf:ell([.186,.02,.405],[.046,.060,.055]),rump:ell([0,.155,.530],[.10,.080,.085])};
export const bodyBase=mir((x,y,z)=>{const b=B;let d=smin(b.pel(x,y,z),b.bel(x,y,z),.09);d=smin(d,b.chest(x,y,z),.09);d=smin(d,b.neck(x,y,z),.06);d=smin(d,b.rump(x,y,z),.05);d=smin(d,b.sho(x,y,z),.045);if(x>.05){d=smin(d,b.ua(x,y,z),.035);d=smin(d,b.bi(x,y,z),.02);d=smin(d,b.fa(x,y,z),.022);d=smin(d,b.fam(x,y,z),.02);}
  if(z<.78){let l=smin(b.th(x,y,z),b.hau(x,y,z),.05);l=smin(l,b.kn(x,y,z),.04);l=smin(l,b.shin(x,y,z),.03);l=smin(l,b.calf(x,y,z),.03);d=smin(d,l,.038);}return d;});
const DU=V.norm(V.sub(EL,SH)),DF=V.norm(V.sub(WR,EL)),DS=V.norm(V.sub(AN,KN)),DT=V.norm(V.sub(KN,HP));
const axY=z=>lerp(.066,.018,sstep(.56,.92,z)),angB=(x,y,z)=>Math.atan2(Math.abs(x),y-axY(z)); // 0 = middle of the back, pi = middle of the belly
const onArm=(x,y,z)=>Math.min(B.ua(x,y,z),B.fa(x,y,z))<.02&&x>.13&&z>.60,onLeg=(x,y,z)=>z<.665&&Math.min(B.th(x,y,z),B.kn(x,y,z),B.shin(x,y,z),B.hau(x,y,z))<.022&&x>.07;
const stripe=(x0,y,z)=>{const x=Math.abs(x0),a=angB(x,y,z);if(onArm(x,y,z))return[0,0];const l=sstep(.405,.49,z)*sstep(1.07,.99,z),w=(c,h)=>sstep(h,h*.62,Math.abs(a-c));return[l*sstep(1.18,.98,a),l*Math.max(w(0,.155),w(.64,.150))];}; // [dark band, cream stripe]
const bodyFur=(x0,y,z)=>{const x=Math.abs(x0),a=angB(x,y,z),arm=onArm(x,y,z),leg=onLeg(x,y,z);let c=mx(C.fur,C.warm,.35*sstep(1.1,1.9,a));
  if(arm){const m=z>EL[2]?V.mix(SH,EL,clamp((SH[2]-z)/(SH[2]-EL[2]))):V.mix(EL,WR,clamp((EL[2]-z)/(EL[2]-WR[2])));c=mx(C.fur,C.warm,.3);return mx(c,C.cream,.75*sstep(.008,.034,(m[0]-x)*.8+(m[2]-z)*.35+(m[1]-y)*.1));}
  if(leg){c=mx(C.fur,C.warm,.25+.3*sstep(.48,.36,z));c=mx(c,C.dark,.18*sstep(.05,.14,y));return mx(c,C.cream,.9*sstep(.115,.075,x)*sstep(.06,-.03,y));}
  const[dk,st]=stripe(x0,y,z);c=mx(c,C.dark,.88*dk);c=mx(c,C.cream,st);return mx(c,C.cream,sstep(1.86,2.18,a+.10*noise(x0*14,y*14,z*9))*sstep(.38,.45,z));};
const strands=(p,o,dir)=>{const q=V.sub(p,o),a=V.dot(q,dir),r=V.sub(q,V.mul(dir,a));const n=noise(r[0]*62+dir[0]*a*12,r[1]*62+dir[1]*a*12,r[2]*62+dir[2]*a*12+5)+.45*noise(r[0]*130+dir[0]*a*24,r[1]*130+dir[1]*a*24+3,r[2]*130+dir[2]*a*24);return 1-Math.abs(n)*2;};
const furLine=(x0,y,z)=>{const x=Math.abs(x0),p=[x,y,z];return onArm(x,y,z)?strands(p,z>EL[2]?SH:EL,z>EL[2]?DU:DF):strands(p,[0,0,0],[0,0,-1]);};
M.part('Body','Fur',()=>mesh((x,y,z)=>{const d=bodyBase(x,y,z);return Math.abs(d)<.025?d-.0028*furLine(x,y,z):d;},[-.345,-.215,.295],[.345,.29,1.17],.0040*Q),(x,y,z)=>{const c=bodyFur(x,y,z),k=pale(c)<1?.30:1;return mx(c,k<1?C.warm:C.dark,k*(.22+clamp(-furLine(x,y,z)*.4)));});
// ================= HANDS: four fingers and a thumb =================
const HSZ=.0325,aF=V.norm(V.sub(WR,EL)),pN0=[-.93,.12,-.30],pN=V.norm(V.sub(pN0,V.mul(aF,V.dot(pN0,aF)))),aS=(()=>{const s=V.cross(aF,pN);return s[1]>0?V.mul(s,-1):s;})(); // fingers, out of the palm, thumb side
const hO=V.add(WR,V.mul(aF,.012)),toW=frame(hO,aF,aS,pN,HSZ),curl=[[.10,.26,.24],[.08,.24,.22],[.10,.26,.24],[.14,.30,.26]],spread=.17,lens=1.10,thick=.80,H=hand({curl,spread,thumb:[[.28,.72,.28],[.92,1.30,.46],[1.48,1.58,.66],[1.90,1.66,.80]],thick,lens,wrist:1.7});
const fingers=[[1.75,.74,1.0],[1.86,.25,1.1],[1.78,-.25,1.02],[1.58,-.72,.83]].map(([a,b,l],i)=>{let p=[a,b,0],an=0,r=[[.35,b*.6,0],p];[1.02,.74,.56].forEach((k,j)=>{an+=curl[i][j];p=V.add(p,V.mul(V.norm([Math.cos(an),spread*(1.5-i)*(j?.6:1),Math.sin(an)]),k*l*lens));r.push(p);});return r.map(q=>toW(...q));});
const thumb=[[.28,.72,.28],[.92,1.30,.46],[1.48,1.58,.66],[1.90,1.66,.80]].map(q=>toW(...q));
M.part('Hands','Skin',()=>{const claws=H.tips.map(t=>cone(V.add(t.p,V.mul(t.n,t.r*.35)),V.add(V.add(t.p,V.mul(t.d,.66)),V.mul(t.n,-.10)),t.r*.66,.03));const f=(x,y,z)=>{let d=H.f(x,y,z)-.018;for(const c of claws)d=smin(d,c(x,y,z),.03);return d;};
  const m=paint(mesh(f,H.lo,[5.3,2.6,3.3],.055*Q),(x,y,z)=>{for(const c of claws)if(c(x,y,z)<.03)return C.claw;const back=sstep(.12,-.22,z),up=sstep(2.4,.6,x);let c=mx(C.skin,C.paw,.7*sstep(.1,.4,z)+.2*sstep(2.2,3.6,x));c=mx(c,mx(mx(C.creamD,C.warm,.55),C.fur,.35),back*(.35+.62*up));return mx(c,C.noseD,.35*(1-cavity(f,[x,y,z],.25)));});
  return join([warp(m,toW),warp(m,(x,y,z)=>{const q=toW(x,y,z);return[-q[0],q[1],q[2]];})]);});
// ================= FEET =================
const fA=.13,Fd=[Math.sin(fA),-Math.cos(fA),0],Fs=[Math.cos(fA),Math.sin(fA),0],Fp=(f,s,z)=>[AN[0]+Fd[0]*f+Fs[0]*s,AN[1]+Fd[1]*f+Fs[1]*s,z];
const toes=[[.140,-.034,.060,.0108,-.30],[.166,-.0195,.084,.0112,-.13],[.173,.000,.092,.0114,.0],[.166,.0195,.084,.0110,.14],[.141,.036,.062,.0104,.32]].map(([f,s,l,r,a])=>{const d=[Math.cos(a),Math.sin(a)],q=(k,z)=>{const v=Fp(f+d[0]*l*k,s+d[1]*l*k,0);v[2]=FL0+z;return v;};return{e:q(1,r*1.0),c:q(1.40,r*.40),r,s:[cone(q(-.8,.026),q(0,.0245),r*.95,r*1.02),cone(q(0,.0245),q(.5,.0215),r*1.02,r),cone(q(.5,.0215),q(1,r*1.0),r,r*.95)]};});
const footB=[cone(V.mix(AN,KN,.45),[AN[0],AN[1]-.002,FL0+.066],.030,.033),ell(Fp(-.020,0,FL0+.032),[.033,.038,.032]),cone(Fp(-.005,0,FL0+.042),Fp(.095,.0,FL0+.036),.037,.033),frameEll(Fp(.133,.0,FL0+.026),[Fd,Fs,[0,0,1]],[.056,.046,.0255])],clawF=toes.map(t=>cone(t.e,t.c,t.r*.62,.0012));
const footS=(x,y,z)=>{let d=1;for(const s of footB)d=smin(d,s(x,y,z),.028);let t=1;for(const o of toes){let e=1;for(const s of o.s)e=smin(e,s(x,y,z),.004);t=smin(t,e,.002);}d=smin(d,t,.009);for(const c of clawF)d=smin(d,c(x,y,z),.002);return smax(d,FL0+.002-z,.006);};
M.part('Feet','Skin',()=>mirrorX(mesh(footS,[.075,-.27,FL0-.008],[.285,.155,.47],.0022*Q)),(x0,y,z)=>{const x=Math.abs(x0);for(const c of clawF)if(c(x,y,z)<.0012)return C.claw;const f=(x-AN[0])*Fd[0]+(y-AN[1])*Fd[1];let c=mx(mx(C.warm,C.creamD,.35),mx(C.skin,C.creamD,.10),sstep(.12,.18,f));c=mx(C.paw,c,sstep(FL0+.006,FL0+.018,z));return mx(c,C.noseD,.4*(1-cavity(footS,[x,y,z],.008)));});
// ================= RED THREAD AND SEED =================
const furTop=(x,y,z)=>bodyBase(x,y,z)-.013,knot=(()=>push(furTop,[0,-.17,.876],.004))();
const threadPath=t=>{const a=t*2*Math.PI,x=.118*Math.sin(a),y=.012-.125*Math.cos(a),dip=Math.pow(.5+.5*Math.cos(a),3);return push(furTop,[x,y,.978-.036*Math.cos(a)-.062*dip],.004);};
const thP=[...Array(72).keys()].map(i=>threadPath(i/72));const thC=t=>{const s=((t%1)+1)%1*72,i=Math.floor(s),u=s-i,q=k=>thP[((k%72)+72)%72],[a,b,c,d]=[q(i-1),q(i),q(i+1),q(i+2)];return b.map((_,j)=>.5*((2*b[j])+(-a[j]+c[j])*u+(2*a[j]-5*b[j]+4*c[j]-d[j])*u*u+(-a[j]+3*b[j]-3*c[j]+d[j])*u*u*u));};
const kn=thC(0),seedC=V.add(kn,[0,-.012,-.050]);
const thD=(x,y,z)=>{let d=9;for(const q of thP)d=Math.min(d,(q[0]-x)**2+(q[1]-y)**2+(q[2]-z)**2);return Math.sqrt(d);};
// ================= FUR =================
const R=rng(77),rr=(a,b)=>a+(b-a)*R(),tone=(base,k=1)=>{const j=rr(-1,1),b=mx(base,j>0?C.tip:C.deep,Math.abs(j)*.13*k);return(v,ridge)=>mx(mx(b,C.deep,k*(.30*(1-sstep(0,.45,v))+.10*(1-ridge)*(1-v))),C.white,k*(.20*sstep(.4,1,v)+.06*ridge));};
M.part('HeadFur','Fur',()=>{const b=new Bag(),pts=mesh(headBase,[-.25,-.255,.845],[.25,.235,1.39],.0040).p;
  const n=scatter(b,headBase,pts,.0070,p=>{const x=Math.abs(p[0]),[,y,z]=p,s=Math.sign(p[0])||1,nd=nDist(x,y,z),lo=lidOpen(x,y,z);if(lo<.0105||nd<.060||z<.975)return null;if(y<-.10&&Math.abs(z-mouthZ(x))<.012&&x<MW*1.25)return null;if(y<-.13&&z<mouthZ(x)&&nd<.095)return null;if(earSdf(x,y,z)<.002)return null;
    const f=V.norm(V.sub(p,[0,-.246,1.105])),low=sstep(1.12,1.02,z),back=sstep(-.02,.12,y);let dir=V.add(f,[0,.25,-.35*back-.55*low*sstep(-.12,0,y)]);
    if(lo<.05){const e=V.norm([(x-EYE[0])*s,y-EYE[1],z-EYE[2]]),k=sstep(.05,.012,lo);dir=V.add(V.mul(dir,1-.75*k),V.mul(e,1.0*k));}
    const ruff=low*sstep(-.16,-.05,y)*sstep(.05,.12,x),len=lerp(.015,.040,sstep(.07,.27,nd))*(1-.45*sstep(.05,.015,lo))*(1+.75*ruff),c=furHead(p[0],y,z);
    return{dir,len,w:lerp(.0018,.0033,sstep(.07,.27,nd))*(1+.25*ruff),col:tone(c,pale(c)),lift:.13+.10*ruff,sp:lerp(.62,1,sstep(.07,.22,nd))};},R,{sink:-.0018});
  // a small tuft standing up on the crown
  for(let i=0;i<46;i++){const a=rr(0,2*Math.PI),k=Math.sqrt(R())*.040;let p=push(headBase,[Math.cos(a)*k*.8,-.035+Math.sin(a)*k*1.3,1.36],-.003);const nn=grad(headBase,...p,.004),l=rr(.050,.085),d=V.norm([rr(-.35,.35)+p[0]*5,.62,.62]);b.lock(p,V.add(p,V.add(V.mul(nn,l*.45),V.mul(d,l*.25))),V.add(p,V.mul(d,l)),nn,rr(.0040,.0062),.0032,tone(mx(C.fur,C.dark,rr(.1,.55))),{seg:8,ns:8,side:rr(-.12,.12)});}
  // ear tufts and the fur round the ear edge
  for(const s of[1,-1]){const f=v=>[v[0]*s,v[1],v[2]];for(let i=0;i<34;i++){const q=rr(-1,1),p=eP(q*.020,.060+.026*(1-q*q)+rr(-.008,.004),rr(-.008,.004)),l=rr(.060,.105)*(1-.45*q*q),d=V.norm(V.add(V.mul(earU,1),V.add(V.mul(earS,q*.42),[.10,.22,0])));b.lock(f(p),f(V.add(p,V.mul(d,l*.5))),f(V.add(p,V.add(V.mul(d,l),[.012,.012,-.004]))),f(earN),rr(.0042,.0060),.0032,tone(mx(C.dark,C.deep,rr(0,.7)),.7),{seg:8,ns:8,side:rr(-.08,.08)});}
    for(let i=0;i<58;i++){const q=lerp(-.95,4.1,i/57)+rr(-.04,.04),ed=[Math.cos(q)*.051,Math.sin(q)>0?Math.sin(q)*.078*(1-.25*Math.abs(Math.cos(q))):Math.sin(q)*.058],p=eP(ed[0]*(Math.sin(q)>.3?.82:1),ed[1],-.003),o=V.norm(V.add(V.mul(earS,Math.cos(q)),V.mul(earU,Math.sin(q)+.55))),l=rr(.022,.036),d=V.norm(V.add(o,V.mul(earN,-.5)));b.lock(f(p),f(V.add(p,V.mul(d,l*.5))),f(V.add(p,V.add(V.mul(d,l),[0,.004,0]))),f(earN),.0034,.0026,tone(mx(C.fur,C.dark,.5)),{seg:6,ns:6});}
    for(let i=0;i<30;i++){const t=i/29,p=eP(lerp(-.036,-.018,Math.sin(t*3))+rr(-.003,.003),lerp(-.050,.040,t),.010),l=rr(.030,.048),d=V.norm(V.add(V.mul(earS,.75),V.add(V.mul(earU,lerp(.25,.75,t)),V.mul(earN,.35))));b.lock(f(p),f(V.add(p,V.mul(d,l*.55))),f(V.add(p,V.add(V.mul(d,l),V.mul(earN,-.006)))),f(earN),.0034,.0024,tone(C.cream,.5),{seg:6,ns:6});}}
  console.log('head locks',n);return b.out();});
const footBody=(x,y,z)=>{let d=1;for(const s of footB)d=smin(d,s(x,y,z),.028);return d;},footF=(x,y)=>(x-AN[0])*Fd[0]+(y-AN[1])*Fd[1];
M.part('FeetFur','Fur',()=>{const b=new Bag(),pts=mesh(footBody,[.075,-.27,FL0-.01],[.285,.155,.47],.004).p,n=scatter(b,footBody,pts,.0068,p=>{const[x,y,z]=p,f=footF(x,y);if(z<FL0+.016||z>.405||f>.150)return null;const k=sstep(.02,.15,f),c=mx(mx(C.fur,C.warm,.4),C.creamD,.30+.45*k);return{dir:f<.0?[0,.15,-1]:[Fd[0],Fd[1],-.25],len:lerp(.028,.020,k),w:lerp(.0028,.0022,k),col:tone(c,.8),lift:.12};},R,{sink:-.0015});
  const m=b.out(),q=mirrorX(m);q.c=new Float32Array(m.c.length*2);q.c.set(m.c);q.c.set(m.c,m.c.length);return q;});
M.part('BodyFur','Fur',()=>{const b=new Bag(),pts=mesh(bodyBase,[-.345,-.215,.295],[.345,.29,1.17],.0055).p;
  const n=scatter(b,bodyBase,pts,.0086,p=>{const x=Math.abs(p[0]),[,y,z]=p,s=Math.sign(p[0])||1;if(z>1.06||z<FL0+.050)return null;if(z>.80&&thD(p[0],y,z)<.026&&z>thP[0][2]-.01){let q=9,w=0;for(const t of thP){const e=(t[0]-p[0])**2+(t[1]-y)**2+(t[2]-z)**2;if(e<q){q=e;w=t[2];}}if(z>w-.004)return null;}const c=bodyFur(p[0],y,z),col=tone(c,pale(c));
    if(onArm(x,y,z)){const d=z>EL[2]?DU:DF,t=clamp((EL[2]-z)/(EL[2]-WR[2]));if(z<WR[2]+.004)return null;return{dir:[d[0]*s,d[1]+.10,d[2]-.15],len:lerp(.042,.028,t),w:lerp(.0038,.0028,t),col,lift:.15,sp:lerp(.95,.72,t)};}
    if(onLeg(x,y,z)){if(z<.425)return{dir:[DS[0]*s,DS[1]*.6,DS[2]],len:.030,w:.0030,col,lift:.13,sp:.75};return{dir:[.25*s,.55,-.75],len:.046,w:.0036,col,lift:.14};}
    const a=angB(x,y,z),front=sstep(1.8,2.3,a),ruff=front*sstep(.82,.93,z);
    return{dir:[s*(front>.4?lerp(.10,.45,ruff)*Math.min(1,x/.04):.10*Math.min(1,x/.03)),front>.4?0:.12,-1],len:lerp(.046,.050,front)*(1+.45*ruff),w:lerp(.0033,.0042,ruff),col,lift:lerp(.12,.20,ruff),sp:lerp(.92,.78,front)};},R,{sink:-.0022});
  console.log('body locks',n);return b.out();});
// ================= TAIL =================
const tailSeg=[];for(let i=0;i<30;i++)tailSeg.push([cone(tailC(i/30),tailC((i+1)/30),tailR(i/30)*.56,tailR((i+1)/30)*.56),tailC((i+.5)/30)]);
const tNear=(x,y,z)=>{let b=0,bd=9;for(let i=0;i<30;i++){const c=tailSeg[i][1],e=(x-c[0])**2+(y-c[1])**2+(z-c[2])**2;if(e<bd){bd=e;b=i;}}return b;},tDir=t=>V.norm(V.sub(tailC(Math.min(1,t+.02)),tailC(Math.max(0,t-.02))));
export const tailBase=(x,y,z)=>{let d=.6;for(const[s,c]of tailSeg)if((x-c[0])**2+(y-c[1])**2+(z-c[2])**2<.05)d=smin(d,s(x,y,z),.01);else d=Math.min(d,Math.max(.05,Math.hypot(x-c[0],y-c[1],z-c[2])-.13));return d;};
const tailTone=(t,k)=>{const band=.5+.5*Math.sin(t*2*Math.PI*5),root=mx(mx(C.fur,C.dark,.30+.25*k),C.rust,.30),mid=mx(mx(C.dark,C.fur,.22+.22*k),C.deep,.42*band),end=mx(mx(C.tip,C.creamD,k),C.cream,.35+.4*k);return(v,ridge)=>{let c=mx(root,mid,sstep(.20,.50,v));c=mx(c,end,.88*sstep(.46-.16*sstep(.8,1,t),.92-.2*sstep(.8,1,t),v));return mx(c,C.deep,.14*(1-ridge)*(1-v));};};
M.part('TailCore','Fur',()=>mesh((x,y,z)=>{const d=tailBase(x,y,z);if(Math.abs(d)>.03)return d;const i=tNear(x,y,z);return d-.0045*strands([x,y,z],tailC(i/30),tDir(i/30));},[-.14,.06,.36],[.14,.90,1.52],.0050*Q),(x,y,z)=>mx(C.dark,C.warm,.62+.25*noise(x*20,y*20,z*20)));
M.part('TailFur','Fur',()=>{const b=new Bag(),N=880,ax=t=>{const d=tDir(t),u=V.norm(V.sub([1,0,0],V.mul(d,d[0])));return[d,u,V.cross(d,u)];};
  const clump=(root,o,dir,d,l,w,t,m)=>{const tip=V.add(root,V.add(V.mul(dir,l),V.mul(d,l*.16))),sd=V.norm(V.cross(dir,o)),k=rr(0,1);for(let j=0;j<m;j++){const a=j*2.399963,e=Math.sqrt((j+.3)/m),q=V.add(root,V.add(V.mul(sd,Math.cos(a)*e*w),V.mul(d,Math.sin(a)*e*w))),l2=rr(.80,1.06),end=V.add(V.mix(root,tip,l2),V.add(V.mul(sd,Math.cos(a)*e*w*.42),V.mul(o,Math.sin(a)*e*w*.35))),mid=V.add(V.mix(q,end,.5),V.add(V.mul(o,l*.085),V.mul(sd,Math.cos(a)*w*.30)));b.lock(q,mid,end,o,rr(.0040,.0064),.0036,tailTone(t,clamp(k+rr(-.12,.12))),{seg:8,ns:6,side:rr(-.05,.05)});}};
  for(let i=0;i<N;i++){const t=.012+.978*Math.pow((i+.5)/N,.94),a=i*2.399963,c=tailC(t),[d,u,s]=ax(t),o=V.add(V.mul(u,Math.cos(a)),V.mul(s,Math.sin(a))),rad=tailR(t),l=(rad*lerp(.95,1.45,t)+.030)*rr(.82,1.14),fl=lerp(.36,.60,sstep(.05,.5,t))*rr(.85,1.12);clump(V.add(c,V.mul(o,rad*.48)),o,V.norm(V.add(d,V.mul(o,fl/.62))),d,l,.0165+.05*rad,t,8);}
  {const e=tailC(1),[d,u,s]=ax(1);for(let i=0;i<64;i++){const a=i*2.399963,o=V.add(V.mul(u,Math.cos(a)),V.mul(s,Math.sin(a))),k=Math.sqrt((i+.5)/64);clump(V.add(e,V.add(V.mul(o,.050*k),V.mul(d,-.03+.03*(1-k)))),o,V.norm(V.add(d,V.mul(o,.75*k))),d,rr(.11,.17),.020,1,8);}}
  return b.out();});
M.part('Thread','Cloth',()=>{const b=new Bag();for(const h of[0,Math.PI])b.tube(t=>{const c=thC(t),d=V.norm(V.sub(thC(t+.004),thC(t-.004))),u=V.norm(V.cross(d,[0,0,1])),w=V.cross(u,d),a=t*2*Math.PI*46+h;return V.add(c,V.add(V.mul(u,Math.cos(a)*.0040),V.mul(w,Math.sin(a)*.0040)));},()=>.0052,8,560,()=>mx(C.red,C.redD,.15),{loop:true});
  for(const[p,r]of[[kn,.0125],[V.add(kn,[0,-.006,-.016]),.0095]])b.grid(24,14,(u,v)=>{const t=v*Math.PI,a=u*2*Math.PI,k=r*(1+.10*Math.sin(a*3+t*5));return V.add(p,[Math.sin(t)*Math.cos(a)*k,Math.sin(t)*Math.sin(a)*k,Math.cos(t)*k]);},(u,v)=>mx(C.red,C.redD,.4+.4*Math.sin(u*2*Math.PI*3+v*15)),{closeU:true,capV:false});
  for(const s of[1,-1])b.tube(t=>V.add(kn,[s*(.010+.030*t),-.008-.010*Math.sin(t*3),-.004-.044*t*t-.012*t]),v=>.0052*(1+.3*sstep(.8,1,v)),8,20,(u,v)=>mx(C.red,C.redD,.2+.5*sstep(.8,1,v)));return b.out();});
M.part('Seed','Shell',()=>{const b=new Bag();b.grid(64,48,(u,v)=>{const t=v*Math.PI,a=u*2*Math.PI,q=Math.sin(t);return V.add(seedC,[q*Math.cos(a)*.0265,q*Math.sin(a)*.0185,Math.cos(t)*.0335*(1-.10*Math.cos(t))]);},(u,v)=>{const a=u*2*Math.PI,f=Math.sin(a);let c=mx(C.seed,C.seedL,.5+.5*Math.sin(a*2+v*4));c=mx(c,C.seedL,.6*sstep(.35,.0,Math.abs(v-.5)));c=mx(c,C.cream,.9*sstep(.055,.035,Math.abs(Math.hypot(Math.cos(a)*Math.sin(v*Math.PI)*.9,(v-.56)*1.9)-.50))*sstep(-.1,-.5,f));return c;},{closeU:true});
  b.grid(40,16,(u,v)=>{const t=v*1.15,a=u*2*Math.PI,q=Math.sin(t),k=1.13+.05*Math.sin(a*8);return V.add(seedC,[q*Math.cos(a)*.0265*k,q*Math.sin(a)*.0185*k,Math.cos(t)*.0335*1.05+.0005]);},(u,v)=>mx(C.gold,C.seed,.35*(.5+.5*Math.sin(u*2*Math.PI*8))),{closeU:true});return b.out(true);});
if(!process.env.SHARD)fs.writeFileSync(OUT+'/joints.json',JSON.stringify({floor:FL0,spine,CL:[.030,.012,.862],SH,EL,WR,HP,KN,AN,ball:Fp(.152,0,FL0+.026),toeEnd:Fp(.243,0,FL0+.014),aF,aS,pN,fingers,thumb,EYE,ER,eN,eU,eW,L0,FU,FL,TILT,PC,MW,mouth:[1.0555,3.6,.0045,.010],nose:[0,-.2115,1.103],ear:[eP(0,-.055,-.006),eP(0,.085,-.004)],earC,earN,earU,earS,tail:tailP,tailR:[...Array(41).keys()].map(i=>tailR(i/40)),tailC:[...Array(41).keys()].map(i=>tailC(i/40)),thread:thP,knot:kn,seed:seedC,Fd,Fs},null,0));
M.done();
