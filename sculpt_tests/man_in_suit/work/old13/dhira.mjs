// dhira.mjs: a young monkey scout invented from words (path 1). Run ./web.sh dhira.mjs dhira 1.5  or  ./make.sh dhira.mjs dhira draft.  Study how it is built. The numbers are this one person's
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,frameBox,spline,mesh,grad,push,Bag,hex,sdPoly,Model} from './kit.mjs';
const OUT=process.argv[2],Q=+(process.argv[3]||1);if(process.env.SHARD)process.exit(0);const M=new Model(OUT); // built in one go
const C={fur:hex('#a4622c'),dark:hex('#643516'),deep:hex('#4a2812'),gold:hex('#cf8b42'),cream:hex('#ecd0a0'),skin:hex('#d9986a'),blush:hex('#c4634a'),palm:hex('#c98a68'),lip:hex('#b8644c'),nail:hex('#5a3a2a'),
  red:hex('#c22c12'),redD:hex('#8f1f12'),ivory:hex('#e9d8b4'),ivoryD:hex('#cdb88d'),maroon:hex('#7d1f2b'),brass:hex('#c9973a'),teal:hex('#17616a'),tealD:hex('#0d3f47'),leather:hex('#5b351d'),leatherL:hex('#8a5a33'),bamboo:hex('#b98d47'),bambooD:hex('#6f4c20'),shell:hex('#f4e9d6'),pink:hex('#e2a58f')};
const mx=(a,b,t)=>V.mix(a,b,clamp(t));
// 'true' at the end of mesh(): the clay is open there on purpose. The scarf hides the neck, the wrist bands the hands, the wraps the ankles. The staff stands beside him, so check_all.py calls it FLOATING
const emit=(name,m,mat,col)=>M.add(name,m,mat,col);
const mir=f=>(x,y,z)=>f(Math.abs(x),y,z);
// ================= HEAD =================
const HZ=1.25,EYE=[.052,-.089,HZ+.012],ER=.0405;
const maskPts=[[0,.05],[.022,.069],[.052,.078],[.084,.064],[.104,.034],[.104,0],[.094,-.036],[.084,-.066],[.064,-.104],[.032,-.128],[0,-.133]];
const maskPoly=(()=>{const s=spline(maskPts),r=[];for(let i=0;i<=60;i++)r.push(s(i/60));return[...r,...r.slice(1,-1).reverse().map(p=>[-p[0],p[1]])];})();
export const faceMask=(x,y,z)=>y>.0?.05:sdPoly(maskPoly,x,z-HZ)+Math.max(0,y+.03)*.8; // <0 inside bare face
const h=(x,y,z)=>[x,y,HZ+z];
const shapes={skull:ell(h(0,.018,.032),[.134,.134,.12]),face:ell(h(0,-.042,-.028),[.115,.09,.105]),cheek:ell(h(.07,-.07,-.05),[.045,.044,.037]),muz:ell(h(0,-.108,-.077),[.063,.056,.041]),bridge:cone(h(0,-.108,.024),h(0,-.142,-.034),.0095,.0135),tip:ell(h(0,-.157,-.0415),[.025,.0125,.0115]),ala:ell(h(.0195,-.152,-.0445),[.0105,.0095,.008]),nos:ell(h(.0115,-.1652,-.0486),[.0062,.008,.0036]),
  chin:ell(h(0,-.104,-.117),[.036,.034,.021]),jaw:ell(h(0,-.03,-.085),[.09,.076,.05]),brow:cone(h(.0,-.122,.047),h(.088,-.086,.058),.0115,.0135),lid:sph(EYE,ER+.0046),ball:sph(EYE,ER+.0006)};
const mouthZ=x=>HZ-.0835+7.2*x*x-420*Math.pow(x,4), MW=.049;
const earN=V.norm([.6,-.78,.08]),earU=V.norm(V.sub([.12,.1,1],V.mul(earN,V.dot([.12,.1,1],earN)))),earS=V.cross(earU,earN),earC=h(.158,.012,.012);if(earS[0]<0)earS.forEach((v,i)=>earS[i]=-v);
const ear=frameEll(earC,[earS,earU,earN],[.05,.057,.0125]),earIn=frameEll(V.add(earC,V.add(V.mul(earN,.0125),V.mul(earS,.004))),[earS,earU,earN],[.036,.043,.0125]),earLobe=frameEll(V.add(earC,V.add(V.mul(earN,.006),V.mul(earS,-.016))),[earS,earU,earN],[.012,.02,.007]);
const lidOpen=(x,y,z)=>{const u=x-EYE[0],v=z-EYE[2]-u*.16,q=1-(u/(u>0?.0352:.0342))**2;if(q<0)return Math.hypot(Math.max(0,Math.abs(u)-.0335),Math.max(0,Math.abs(v)-.004))+.0015;const up=.0205*Math.pow(q,.6)*(1+u*3.2);return Math.max(v-up,-.0175*Math.pow(q,.8)-v);};
const headBase=mir((x,y,z)=>{const s=shapes;let d=smin(s.skull(x,y,z),s.face(x,y,z),.05);d=smin(d,s.jaw(x,y,z),.035);d=smin(d,s.cheek(x,y,z),.03);d=smin(d,s.muz(x,y,z),.028);d=smin(d,s.chin(x,y,z),.022);d=smin(d,s.brow(x,y,z),.024);d=smin(d,s.bridge(x,y,z),.03);
  d=smin(d,cone([0,.02,HZ-.09],[0,.025,1.0],.052,.05)(x,y,z),.03);return d;});
const headCoat=(x,y,z)=>headBase(x,y,z)-.0055*sstep(-.002,.009,faceMask(Math.abs(x),y,z));
const headSdf=(x0,y,z)=>{const x=Math.abs(x0),s=shapes;let d=headBase(x0,y,z);const m=faceMask(x,y,z);
  d-=.0055*sstep(-.002,.009,m); // fur rises around the bare face
  d=smin(d,s.tip(x,y,z),.014);d=smin(d,s.ala(x,y,z),.007);d=smax(d,-s.nos(x,y,z),.004);if(y<-.09&&z<HZ-.05&&z>HZ-.115){const e=1-sstep(MW*.72,MW*1.12,x),dz=z-mouthZ(x);d+=.0068*e*Math.exp(-((dz/.0024)**2))-.0034*e*(Math.exp(-(((dz-.0075)/.0055)**2))+1.15*Math.exp(-(((dz+.0085)/.006)**2)));d+=.0016*Math.exp(-((x/.0032)**2))*sstep(-.052,-.056,z-HZ)*sstep(.004,.009,dz);d+=.0042*Math.exp(-(((x-MW*.98)**2+(z-mouthZ(MW*.98))**2)/.000028));}
  d=smin(d,s.lid(x,y,z),.011);
  if(y<EYE[1]+.004)d=smax(d,-lidOpen(x,y,z),.0035);d=Math.max(d,-s.ball(x,y,z));
  let e=smax(ear(x,y,z),-earIn(x,y,z),.006);e=smin(e,earLobe(x,y,z),.008);d=smin(d,e,.012);
  if(m>.004&&Math.abs(d)<.02&&z>1.1){const a=Math.atan2(z-HZ+.02,x),r=Math.hypot(x,z-HZ+.02)+Math.max(0,y+.06)*.9;const n=noise(a*24+3,r*11,y*5)+.5*noise(a*50,r*22,y*9+9);const eI=ear(x,y,z)<.004?0:1;d-=eI*sstep(.004,.02,m)*.003*(1-Math.abs(n)*2);}
  return d;};
const headCol=(x0,y,z)=>{const x=Math.abs(x0),m=faceMask(x,y,z),zl=z-HZ;let f=mx(C.fur,C.dark,sstep(-.01,.12,y)*.75+sstep(.08,.16,zl)*.4);const a=Math.atan2(zl+.02,x);f=mx(f,C.gold,clamp(noise(a*16+3,(Math.hypot(x,zl)+y)*17,2)*.25));f=mx(f,C.dark,.6*sstep(.006,.02,m));f=mx(f,C.cream,sstep(.03,.0,m)*sstep(.03,-.06,zl)*.75);f=mx(f,C.deep,sstep(.012,.002,m)*sstep(.04,.07,zl)*.45);
  let s=mx(C.skin,C.blush,.6*Math.exp(-((x-.078)**2+(zl+.043)**2)/.0005));s=mx(s,C.cream,.62*sstep(.074,.05,Math.hypot(x,(zl+.088)*1.25))*sstep(-.03,-.055,zl));s=mx(s,mx(C.blush,C.lip,.35),(.75*sstep(.026,.012,Math.hypot(x*.85,(zl+.0425)*1.45))));
  if(shapes.nos(x,y,z)<.0028)s=mx(s,hex('#5a2418'),.8*sstep(.0028,.0002,shapes.nos(x,y,z)));const dz=z-mouthZ(x),me=1-sstep(MW*.8,MW*1.05,x);if(y<-.09){s=mx(s,C.lip,.6*me*sstep(.0135,.006,Math.abs(dz+.0005)));s=mx(s,hex('#5a2018'),.85*me*Math.exp(-((dz/.0022)**2)));}
  const lo=lidOpen(x,y,z);if(y<-.05&&lo<.0075){const up=z>EYE[2]+(x-EYE[0])*.16;s=mx(s,up?hex('#2a140a'):C.dark,(up?.95:.4)*sstep(.041,.036,Math.abs(x-EYE[0]))*sstep(-.036,-.024,x-EYE[0])*sstep(up?.0062:.004,.002,lo));}
  s=mx(s,C.blush,.3*Math.exp(-(((Math.hypot(x-EYE[0],z-EYE[2])-.043)/.007)**2)));let c=mx(s,f,sstep(-.004,.004,m));
  const ed=ear(x,y,z);if(ed<.003&&x>.118){const inn=earIn(x,y,z)<.004;c=inn?mx(C.skin,C.blush,.45):mx(C.fur,C.dark,.35);}return c;};
let t0=Date.now();const log=(...a)=>console.log(...a,((Date.now()-t0)/1000).toFixed(1)+'s');
emit('Head',mesh(headSdf,[-.225,-.185,1.06],[.225,.175,1.43],.0019*Q,true),'Skin',headCol);log('head');
// ================= BODY =================
const SH=[.142,.008,.985],EL=[.292,.026,.79],WR=[.424,-.012,.602],HP=[.066,.004,.655],KN=[.092,-.02,.375],AN=[.106,.022,.095];
const tailC=spline([[0,.06,.70],[0,.15,.665],[0.01,.27,.60],[.03,.40,.60],[.06,.50,.70],[.075,.50,.86],[.05,.42,.985],[.0,.34,1.0],[-.03,.315,.93]]),tailR=t=>lerp(.031,.017,Math.pow(t,.7));
const tailSeg=[];for(let i=0;i<28;i++)tailSeg.push([cone(tailC(i/28),tailC((i+1)/28),tailR(i/28),tailR((i+1)/28)),tailC((i+.5)/28)]);
const tailSdf=(x,y,z)=>{if(y<.03)return .2;let d=.5;for(const[s,c]of tailSeg){if((x-c[0])**2+(y-c[1])**2+(z-c[2])**2<.012)d=smin(d,s(x,y,z),.004);else d=Math.min(d,Math.max(.03,Math.hypot(x-c[0],y-c[1],z-c[2])-.06));}return d;};
const B={rib:ell([0,.004,.925],[.118,.086,.125]),pec:ell([.05,-.05,.965],[.06,.036,.045]),waist:cone([0,.004,.84],[0,.006,.745],.081,.088),pel:ell([0,.008,.69],[.105,.088,.075]),clav:cone([0,.012,1.035],[.135,.01,1.0],.03,.036),trap:cone([0,.03,1.08],[.1,.02,1.0],.035,.03),lat:ell([.075,.035,.9],[.045,.05,.085]),
  del:ell([.146,.008,.976],[.04,.04,.044]),ua:cone(SH,EL,.031,.025),bi:ell(V.add(V.mix(SH,EL,.52),[0,-.012,0]),[.028,.0265,.05]),fa:cone(EL,WR,.0265,.021),fam:ell(V.add(V.mix(EL,WR,.27),[.004,0,.002]),[.0295,.0295,.045]),
  th:cone(HP,KN,.066,.043),glu:ell([.055,.05,.665],[.055,.05,.06]),kn:ell([.093,-.028,.378],[.04,.038,.042]),sh:cone(KN,AN,.041,.027),calf:ell([.1,.026,.285],[.036,.038,.07]),abd:ell([0,-.058,.82],[.055,.026,.075])};
const legAx=t=>{const p=t<.55?V.mix([.062,.004,.66],[.1,-.022,.38],t/.55):V.mix([.1,-.022,.38],[.1,.012,.262],(t-.55)/.45);return p;};
const dh={hip:ell([0,.008,.695],[.122,.106,.085]),up:cone([.06,.008,.665],[.102,-.012,.47],.082,.083),lo:cone([.102,-.012,.47],[.103,-.004,.345],.083,.064),cuff:cone([.104,-.004,.34],[.102,.008,.3],.058,.05)};
const dhOut=(x,y,z)=>smin(smin(smin(dh.up(x,y,z),dh.lo(x,y,z),.03),dh.cuff(x,y,z),.02),dh.hip(x,y,z),.045);
const bodySdf0=(x0,y,z)=>{const x=Math.abs(x0);let d=1;if(z>.55){d=B.rib(x,y,z);d=smin(d,B.waist(x,y,z),.05);d=smin(d,B.pel(x,y,z),.05);d=smin(d,B.lat(x,y,z),.04);d=smin(d,B.clav(x,y,z),.035);d=smin(d,B.trap(x,y,z),.03);d=smin(d,B.pec(x,y,z),.022);d=smin(d,B.abd(x,y,z),.03);d=smin(d,B.del(x,y,z),.03);}
  if(x>.1){d=smin(d,B.ua(x,y,z),.03);d=smin(d,B.bi(x,y,z),.02);d=smin(d,B.fa(x,y,z),.018);d=smin(d,B.fam(x,y,z),.02);}
  if(z<.8){d=smin(d,B.th(x,y,z),.03);d=smin(d,B.glu(x,y,z),.035);d=smin(d,B.kn(x,y,z),.02);d=smin(d,B.sh(x,y,z),.02);d=smin(d,B.calf(x,y,z),.025);}
  if(z<.745&&z>.3&&x<.24)d=smax(d,dhOut(x,y,z)+.012*sstep(.3,.325,z),.004);
  return smin(d,tailSdf(x0,y,z),.03);};
const strands=(p,o,dir,f=1)=>{const q=V.sub(p,o),a=V.dot(q,dir),r=V.sub(q,V.mul(dir,a));const w=.35*noise(q[0]*22,q[1]*22,q[2]*22);const n=noise(r[0]*78*f+dir[0]*a*15+w,r[1]*78*f+dir[1]*a*15+w,r[2]*78*f+dir[2]*a*15+5)+.45*noise(r[0]*160*f+dir[0]*a*30,r[1]*160*f+dir[1]*a*30+3,r[2]*160*f+dir[2]*a*30);return 1-Math.abs(n)*2;};
const DU=V.norm(V.sub(EL,SH)),DF=V.norm(V.sub(WR,EL)),DS=V.norm(V.sub(AN,KN));
const furD=(x0,y,z)=>{const x=Math.abs(x0),p=[x,y,z];if(tailSdf(x0,y,z)<.03&&y>.1){let b=0,bd=9;for(let i=0;i<tailSeg.length;i++){const c=tailSeg[i][1],e=(x0-c[0])**2+(y-c[1])**2+(z-c[2])**2;if(e<bd){bd=e;b=i;}}return strands([x0,y,z],[0,0,0],V.norm(V.sub(tailC((b+1)/28),tailC(b/28))),1)*1.1;}
  const wa=sstep(.13,.19,x)*(z>.5?1:0);if(wa>0){const k=sstep(EL[2]+.03,EL[2]-.03,z);const a=lerp(strands(p,SH,DU),strands(p,EL,DF),k);return wa<1?lerp(strands(p,[0,0,0],[0,0,-1]),a,wa):a;}return strands(p,[0,0,0],z<.4?DS:[0,0,-1]);};
const bodySdf=(x,y,z)=>{const d=bodySdf0(x,y,z);return Math.abs(d)<.02?d-.0018*furD(x,y,z):d;};
const bodyCol=(x0,y,z)=>{const x=Math.abs(x0);const f=furD(x0,y,z);let c=mx(C.fur,C.dark,sstep(.0,.09,y)*.8);c=mx(c,C.dark,.55);c=mx(c,C.deep,clamp(-f*.5));const front=sstep(.02,-.05,y)*sstep(.105,.055,x)*sstep(.6,.7,z);c=mx(c,C.cream,front*(.85+.15*f));
  if(x>.15&&z>.5){const c0=V.mix(EL,WR,clamp((EL[2]-z)/(EL[2]-WR[2])));c=mx(c,C.cream,.2*sstep(.004,.03,(c0[0]-x)*.75+(c0[2]-z)*.4));c=mx(c,C.dark,.55*sstep(.7,.6,z));}
  if(y>.12){const t=clamp((y-.12)/.3);c=mx(c,C.dark,t*.35);}return c;};
emit('Body',mesh(bodySdf,[-.49,-.155,.05],[.49,.56,1.13],.0036*Q),'Fur',bodyCol);log('body');
// ================= HANDS =================
const aF=V.norm(V.sub(WR,EL)),pN=V.norm(V.sub([-.8,-.05,-.57],V.mul(aF,V.dot([-.8,-.05,-.57],aF)))),aS=(()=>{const s=V.cross(aF,pN);return s[1]>0?V.mul(s,-1):s;})();
const L=(f,s,n)=>V.add(WR,V.add(V.mul(aF,f),V.add(V.mul(aS,s),V.mul(pN,n))));
const fing=[[.074,.031,.058,.3],[.08,.0105,.067,.07],[.077,-.0105,.063,-.1],[.068,-.030,.049,-.32]].map(([f,s,l,sp],i)=>{const r=i===3?.0088:.0098,a=L(f,s,0),dir=(c)=>V.norm(V.add(V.add(V.mul(aF,Math.cos(c)),V.mul(pN,Math.sin(c))),V.mul(aS,sp*.75)));const b=V.add(a,V.mul(dir(.12),l*.42)),c=V.add(b,V.mul(dir(.38),l*.33)),e=V.add(c,V.mul(dir(.62),l*.25));return{b,c,e,r,dn:dir(.62),s:[cone(L(f-.03,s*.8,-.001),a,r,r+.0008),cone(a,b,r+.0006,r),sph(b,r+.0009),cone(b,c,r,r*.95),sph(c,r*1.03),cone(c,e,r*.95,r*.88)]};});
const T0=L(.022,.026,.006),T1=L(.052,.056,.016),T2=L(.077,.07,.021),T3=L(.094,.076,.022),thumb=[cone(T0,T1,.0155,.0125),cone(T1,T2,.0122,.0112),sph(T2,.0116),cone(T2,T3,.0112,.0095)];
const palm=frameBox(L(.046,0,.001),[aF,aS,pN],[.034,.038,.0125],.0115),then=frameEll(L(.036,.026,.011),[aF,aS,pN],[.03,.018,.014]),hypo=frameEll(L(.04,-.024,.009),[aF,aS,pN],[.032,.016,.012]),wrist=cone(L(-.07,0,0),L(.018,0,0),.0245,.0215);
const nailE=[...fing.map(f=>[f.e,f.dn,f.r]),[T3,V.norm(V.sub(T3,T2)),.0098]].map(([e,d,r],i)=>{const back=i===4?V.norm(V.add(V.mul(pN,-.55),V.mul(aS,.7))):V.norm(V.sub(V.mul(pN,-1),V.mul(d,V.dot(V.mul(pN,-1),d))));const n=V.norm(V.sub(back,V.mul(d,V.dot(back,d))));return frameEll(V.add(e,V.add(V.mul(n,r*.62),V.mul(d,r*.42))),[d,V.cross(d,n),n],[r*.85,r*.62,r*.34]);});
const handR=(x,y,z)=>{let d=smin(palm(x,y,z),wrist(x,y,z),.02);d=smin(d,then(x,y,z),.012);d=smin(d,hypo(x,y,z),.012);let fd=1;for(const f of fing){let e=1;for(const s of f.s)e=smin(e,s(x,y,z),.0035);fd=Math.min(fd,e);}d=smin(d,fd,.0055);let t=1;for(const s of thumb)t=smin(t,s(x,y,z),.005);d=smin(d,t,.011);for(const n of nailE)d=smin(d,n(x,y,z),.0012);return d;};
const handCol=(x0,y,z)=>{const x=Math.abs(x0),q=V.sub([x,y,z],WR),n=V.dot(q,pN),f=V.dot(q,aF);for(const k of nailE)if(k(x,y,z)<.0009)return C.nail;let c=mx(C.dark,C.palm,sstep(-.004,.006,n));c=mx(c,C.palm,.35*sstep(.07,.12,f));c=mx(c,C.blush,.25*sstep(.004,.014,n));return mx(C.dark,c,sstep(.0,.03,f));};
{const lo=[.36,-.12,.42],hi=[.55,.08,.68],m=mesh(handR,lo,hi,.0018*Q,true);const o=m.p.length/3,p=new Float32Array(o*6);p.set(m.p);for(let i=0;i<o;i++){p[(o+i)*3]=-m.p[i*3];p[(o+i)*3+1]=m.p[i*3+1];p[(o+i)*3+2]=m.p[i*3+2];}const f=new Int32Array(m.f.length*2);f.set(m.f);for(let i=0;i<m.f.length;i+=4){f[m.f.length+i]=m.f[i]+o;f[m.f.length+i+1]=m.f[i+3]+o;f[m.f.length+i+2]=m.f[i+2]+o;f[m.f.length+i+3]=m.f[i+1]+o;}emit('Hands',{p,f},'Skin',handCol);}log('hands');
// ================= FEET =================
const fA=.17,Fd=[Math.sin(fA),-Math.cos(fA),0],Fs=[Math.cos(fA),Math.sin(fA),0],Fp=(f,s,z)=>[AN[0]+Fd[0]*f+Fs[0]*s,AN[1]+Fd[1]*f+Fs[1]*s,z];
const toes=[[.118,.019,.05,.0112,.1],[.115,.0385,.044,.0102,.24],[.104,.0555,.036,.0095,.4]].concat([[.118,-.002,.052,.0118,-.03]]).map(([f,s,l,r,a])=>{const d=[Math.cos(a),Math.sin(a)],p=k=>Fp(f+d[0]*l*k,s+d[1]*l*k,0);const q=(k,z)=>{const v=p(k);v[2]=z;return v;};return{e:q(1,r*.95),r,s:[cone(q(-.5,.02),q(.45,.0185),r+.001,r+.0005),sph(q(.45,.0185),r+.001),cone(q(.45,.0185),q(1,r*.95),r,r*.92)]};});
const big={r:.0145,e:Fp(.137,-.05,.0135),s:[cone(Fp(.05,-.022,.024),Fp(.1,-.043,.021),.017,.0145),sph(Fp(.1,-.043,.021),.0152),cone(Fp(.1,-.043,.021),Fp(.137,-.05,.0135),.0143,.0128)]};
const footB=[cone([AN[0],AN[1],.17],[AN[0],AN[1]-.004,.075],.0265,.029),ell(Fp(-.032,0,.031),[.031,.036,.031]),cone(Fp(-.01,0,.045),Fp(.065,.006,.034),.034,.03),frameEll(Fp(.085,.014,.024),[Fd,Fs,[0,0,1]],[.046,.044,.0235])];
const footR=(x,y,z)=>{let d=1;for(const s of footB)d=smin(d,s(x,y,z),.026);let t=1;for(const o of toes){let e=1;for(const s of o.s)e=smin(e,s(x,y,z),.004);t=Math.min(t,e);}d=smin(d,t,.007);let b=1;for(const s of big.s)b=smin(b,s(x,y,z),.006);d=smin(d,b,.012);return smax(d,.0025-z,.006);};
const toeN=[...toes,big].map(o=>ell([o.e[0]+Fd[0]*o.r*.4,o.e[1]+Fd[1]*o.r*.4,o.e[2]+o.r*.62],[o.r*.62,o.r*.75,o.r*.34]));
const footS=(x,y,z)=>{let d=footR(x,y,z);for(const n of toeN)d=smin(d,n(x,y,z),.0012);return d;};
const footCol=(x0,y,z)=>{const x=Math.abs(x0);for(const n of toeN)if(n(x,y,z)<.0009)return C.nail;const f=(x-AN[0])*Fd[0]+(y-AN[1])*Fd[1];let c=mx(C.dark,C.palm,sstep(.06,.12,f)*.6);return mx(C.palm,c,sstep(.004,.014,z));};
{const m=mesh(footS,[.015,-.2,-.006],[.22,.105,.165],.0021*Q,true);const o=m.p.length/3,p=new Float32Array(o*6);p.set(m.p);for(let i=0;i<o;i++){p[(o+i)*3]=-m.p[i*3];p[(o+i)*3+1]=m.p[i*3+1];p[(o+i)*3+2]=m.p[i*3+2];}const f=new Int32Array(m.f.length*2);f.set(m.f);for(let i=0;i<m.f.length;i+=4){f[m.f.length+i]=m.f[i]+o;f[m.f.length+i+1]=m.f[i+3]+o;f[m.f.length+i+2]=m.f[i+2]+o;f[m.f.length+i+3]=m.f[i+1]+o;}emit('Feet',{p,f},'Skin',footCol);}log('feet');
// ================= EYES =================
{const b=new Bag();for(const s of[1,-1]){const c=[EYE[0]*s,EYE[1],EYE[2]];b.grid(56,40,(u,v)=>{const t=.02+v*(Math.PI-.04),a=u*2*Math.PI;let r=ER;r+=.0018*Math.exp(-((t/.55)**4));return[c[0]+Math.sin(t)*Math.cos(a)*r,c[1]-Math.cos(t)*r,c[2]+Math.sin(t)*Math.sin(a)*r];},(u,v)=>{const t=v*Math.PI,a=u*2*Math.PI;const IR=.63,PU=.31;if(t<PU)return hex('#0b0604');if(t<IR){const k=(t-PU)/(IR-PU);let c=mx(hex('#7a3a0a'),hex('#f0a51e'),sstep(0,.75,k)*(.8+.2*Math.sin(a*23)));c=mx(c,hex('#ffd060'),.6*sstep(.0,-1,Math.sin(a))*sstep(.1,.5,k));return mx(c,hex('#3a1705'),sstep(.8,1,k));}return mx(hex('#f4ece0'),hex('#d9b9a4'),sstep(.7,1.35,t));},{closeU:true,capV:true});}emit('Eyes',b.out(),'Eye');}
// ================= FUR LOCKS =================
const R=rng(77),rr=(a,b)=>a+(b-a)*R();
const furTone=(base,k=1)=>{const j=rr(-1,1);const b=mx(base,j>0?C.gold:C.deep,Math.abs(j)*.16*k);return(v,ridge)=>mx(mx(b,C.deep,.28*k*(1-sstep(0,.4,v))+.12*k*(1-ridge)*(1-v)),C.gold,k*(.34*sstep(.35,1,v)+.1*ridge));};
const HC=h(0,.018,.03),hair=new Bag(),tuft=new Bag();
// scatter locks evenly over a surface. keep(p) -> null or {dir,len,w,tone,lift}
function scatter(bag,sdf,pts,space,keep,{sink=-.0035,seg=7,eps=.004}={}){const cell=new Map(),key=(a,b,c)=>a+','+b+','+c,n=pts.length/3;let made=0;for(let t=0;t<n*1.2;t++){const i=Math.floor(R()*n)*3,p=[pts[i],pts[i+1],pts[i+2]];const o=keep(p);if(!o)continue;const sp=space*(o.sp||1),g=p.map(v=>Math.floor(v/space));let ok=true;for(let a=-1;a<2&&ok;a++)for(let b=-1;b<2&&ok;b++)for(let c=-1;c<2&&ok;c++)for(const q of cell.get(key(g[0]+a,g[1]+b,g[2]+c))||[])if((q[0]-p[0])**2+(q[1]-p[1])**2+(q[2]-p[2])**2<sp*sp){ok=false;break;}if(!ok)continue;const k=key(...g);cell.has(k)?cell.get(k).push(p):cell.set(k,[p]);
    const nn=grad(sdf,...p,eps);let d=V.norm(V.sub(o.dir,V.mul(nn,V.dot(o.dir,nn))));const s=V.cross(d,nn),j=rr(-.3,.3);d=V.norm(V.add(d,V.mul(s,j)));const l=o.len*rr(.8,1.25),a=V.add(p,V.mul(nn,sink)),li=(o.lift??.16)*rr(.7,1.35);bag.lock(a,V.add(a,V.add(V.mul(d,l*.5),V.mul(nn,l*li*1.25+.002))),V.add(a,V.add(V.mul(d,l),V.mul(nn,l*li*.75))),nn,o.w*rr(.8,1.25),o.w*.6,furTone(o.tone),{seg:6,side:rr(-.12,.12),ns:6});made++;}return made;}
const surf=(sdf,lo,hi,hh)=>mesh(sdf,lo,hi,hh,true).p;
// head coat: swept away from the face, down the sides, over the back
const headPts=surf(headCoat,[-.21,-.17,1.08],[.21,.175,1.42],.0035);
let nl=scatter(hair,headCoat,headPts,.0076,p=>{const x=Math.abs(p[0]),m=faceMask(x,p[1],p[2]),zl=p[2]-HZ;if(m<.0025||zl<-.145||(m<.012&&zl>.03&&x<.034))return null;if(ear(x,p[1],p[2])<.006)return null;const s=Math.sign(p[0])||1,top=sstep(.06,.12,zl),back=sstep(-.02,.09,p[1]);
  const dir=[s*clamp(x/.035)*lerp(.55,.12,back),lerp(.75,.35,back),lerp(-.55,-.95,back)+top*.75];const rim=sstep(.03,.008,m);let tone=mx(C.fur,C.dark,.55*back+.2*top);tone=mx(tone,C.cream,.7*rim*sstep(.035,-.05,zl));return{dir,len:lerp(.036,.058,back)*(1-.25*rim),w:lerp(.0028,.0037,back),tone,lift:lerp(.2,.24,back),sp:lerp(.85,1,back)};},{sink:-.002});
function headLock(az,el,len,lift,sweep,w,tone,{th=.55,bend=.5,curl=0,side=0,seg=14}={}){const d=[Math.sin(az)*Math.cos(el),-Math.cos(az)*Math.cos(el),Math.sin(el)];let a=push(headCoat,V.add(HC,V.mul(d,.12)),-.006);const n=grad(headCoat,...a);const s=V.norm(V.sub(sweep,V.mul(n,V.dot(sweep,n))));hair.lock(a,V.add(a,V.add(V.mul(n,len*lift),V.mul(s,len*bend))),V.add(a,V.add(V.mul(n,len*(lift*.5+curl)),V.mul(s,len))),n,w,w*th,furTone(tone),{seg,side,ns:12});}
// crown: windswept, back and to one side
for(let r=0;r<16;r++){const f=r/15,el0=lerp(.66,2.35,f),cnt=Math.round(24+7*Math.sin(f*Math.PI)),spread=lerp(1.2,1.5,Math.sin(f*Math.PI)),len=lerp(.095,.07,f)+.05*Math.sin(Math.min(1,f*1.5)*Math.PI),lift=lerp(.62,.24,Math.pow(f,.7));
  for(let i=0;i<cnt;i++){const u=(i+.5+rr(-.35,.35))/cnt*2-1,az=u*spread,back=el0>Math.PI/2,e2=back?Math.PI-el0:el0,a2=back?Math.PI-az:az,cen=1-.5*u*u;
    headLock(a2,e2+rr(-.07,.07)-.12*u*u,len*cen*rr(.75,1.25),lift*rr(.7,1.25)*(1-.45*u*u),[u*.45+rr(-.2,.2)+.2,1,lerp(.1,-.9,f)-.3*u*u],rr(.0045,.0085),mx(C.fur,C.dark,.12+.38*f),{side:rr(-.13,.13)});}}
for(const[az,len,s,w]of[[-.02,.088,[.8,-.3,-.45],.0125],[.1,.08,[.85,-.25,-.4],.011],[.22,.07,[.9,-.2,-.35],.0105],[-.14,.066,[-.5,-.35,-.5],.0105],[-.26,.058,[-.75,-.2,-.4],.0095],[.36,.056,[.85,0,-.4],.009],[.05,.05,[.7,-.35,-.5],.0075]])headLock(az,.68,len,.42,s,w,mx(C.fur,C.gold,.2),{bend:.6,curl:-.22,side:rr(-.1,.1)});
for(const s of[1,-1]){ // cheek ruff in layers
  for(let r=0;r<4;r++)for(let i=0;i<30;i++){const t=(i+rr(-.45,.45))/29,z=lerp(.03,-.128,t),x=lerp(.118,.05,Math.pow(clamp(t),1.6));let a=push(headCoat,[x*s,-.034+r*.013,HZ+z],-.004);const n=grad(headCoat,...a),len=lerp(.04,.066,Math.sin(clamp(t)*2.8))*rr(.85,1.2),dir=V.norm([s*lerp(.75,.12,t),.42-r*.1,lerp(-.3,-1,t)]);hair.lock(a,V.add(a,V.add(V.mul(dir,len*.5),V.mul(n,len*.2))),V.add(a,V.add(V.mul(dir,len),V.mul(n,len*.03))),n,rr(.0026,.0046),.0026,furTone(mx(C.gold,C.cream,.75-r*.2),.6),{seg:9,side:rr(-.1,.1)});}
  for(let i=0;i<9;i++){const t=i/8;let a=push(headSdf,[s*lerp(.02,.09,t),-.13,HZ+lerp(.044,.0565,Math.sin(t*2.35))],-.0015);const n=grad(headCoat,...a),len=lerp(.02,.026,t),dir=V.norm([s*.95,.12,lerp(.5,-.2,t)]);hair.lock(a,V.add(a,V.add(V.mul(dir,len*.5),V.mul(n,.004))),V.add(a,V.add(V.mul(dir,len),V.mul(n,.001))),n,.0058,.004,()=>mx(C.deep,C.dark,.15),{seg:6,ns:8});}
  for(let i=0;i<18;i++){const t=(i+rr(-.4,.4))/17,a=V.add(earC,V.add(V.mul(earS,lerp(-.03,-.014,Math.sin(t*3))),V.add(V.mul(earU,lerp(-.03,.032,t)),V.mul(earN,.003)))),f=v=>[v[0]*s,v[1],v[2]],dir=V.norm(V.add(V.mul(earN,.45),V.add(V.mul(earS,.8),V.mul(earU,lerp(-.2,.5,t)))));hair.lock(f(a),f(V.add(a,V.mul(dir,.017))),f(V.add(a,V.add(V.mul(dir,rr(.026,.04)),V.mul(earU,-.006)))),f(earN),.0023,.0016,furTone(mx(C.cream,C.gold,.2),.3),{seg:6,ns:6});}
  // rim fur around the ear
  for(let i=0;i<46;i++){const q=lerp(-.9,3.6,i/45)+rr(-.04,.04),e=V.add(V.mul(earS,Math.cos(q)),V.mul(earU,Math.sin(q))),a=V.add(earC,V.add(V.mul(earS,Math.cos(q)*.046),V.add(V.mul(earU,Math.sin(q)*.053),V.mul(earN,-.004)))),f=v=>[v[0]*s,v[1],v[2]],l=rr(.017,.028),dir=V.norm(V.add(V.mul(e,.8),V.add(V.mul(earN,-.45),[.0,.45,-.35])));hair.lock(f(a),f(V.add(a,V.mul(dir,l*.5))),f(V.add(a,V.add(V.mul(dir,l),[0,.003,-.002]))),f(earN),.003,.002,furTone(mx(C.fur,C.dark,.3)),{seg:5,ns:6});}}
emit('Hair',hair.out(),'Fur');log('hair '+nl);
// body coat: only where skin shows between the clothes
const bodyPts=surf(bodySdf0,[-.49,-.155,.05],[.49,.56,1.13],.004),tDir=(x,y,z)=>{let b=0,bd=9;for(let i=0;i<tailSeg.length;i++){const c=tailSeg[i][1],e=(x-c[0])**2+(y-c[1])**2+(z-c[2])**2;if(e<bd){bd=e;b=i;}}return[V.norm(V.sub(tailC((b+1)/28),tailC(b/28))),b/28];};
nl=scatter(tuft,bodySdf0,bodyPts,.0083,p=>{const x=Math.abs(p[0]),y=p[1],z=p[2],s=Math.sign(p[0])||1;
  if(y>.115&&tailSdf(p[0],y,z)<.012){const[d,t]=tDir(p[0],y,z);return{dir:d,len:lerp(.04,.056,t),w:.0033,tone:mx(C.fur,C.dark,.3+.3*t),lift:.17,sp:.85};}
  if(x>.16&&z>.5){const t=(EL[2]-z)/(EL[2]-WR[2]);if(t>.66)return null;const c0=V.mix(EL,WR,clamp(t));const inn=sstep(.0,.03,(c0[0]-x)*.75+(c0[2]-z)*.4);const d=z>EL[2]?DU:DF;return{dir:[d[0]*s,d[1]+.12,d[2]],len:.042,w:.0033,tone:mx(mx(C.fur,C.dark,.2+.4*clamp(t)),C.cream,.22*inn),lift:.17};}
  if(z>1.05||(z<.765&&z>.292)||z<.185)return null;
  if(z<.3)return{dir:[0,.12,-1],len:.042,w:.0034,tone:mx(C.fur,C.dark,.35),lift:.14};
  const front=sstep(.02,-.05,y)*sstep(.11,.06,x);const ruff=front*sstep(.88,.94,z);
  return{dir:[s*(ruff>.4?x*1.5:lerp(.35,.1,front)),0,-1],len:lerp(.036,.056,ruff)*(front>.6&&ruff<.3?.62:1),w:lerp(.0033,.0044,ruff),tone:mx(mx(C.fur,C.dark,.55*sstep(.0,.08,y)),C.cream,.88*front),lift:lerp(.1,.2,ruff)*(front>.6&&ruff<.3?.6:1)};},{sink:-.0015});
// shoulder tufts and forearm cuffs, a little longer
for(const s of[1,-1]){for(let i=0;i<60;i++){const a=rr(-1.2,3.6),e=rr(.1,1);let p=push(bodySdf0,V.add([SH[0]*s,SH[1],SH[2]],[s*(.03+.02*e)*Math.max(.1,Math.cos(a*.4)),.045*Math.sin(a),.03*(1-e)]),-.004);const n=grad(bodySdf0,...p,.004),d=V.norm([s*.55,rr(-.2,.35),-.85]),l=rr(.045,.065);tuft.lock(p,V.add(p,V.add(V.mul(d,l*.5),V.mul(n,l*.2))),V.add(p,V.add(V.mul(d,l),V.mul(n,l*.08))),n,rr(.0035,.0055),.003,furTone(mx(C.fur,C.dark,.25)),{seg:9,side:rr(-.1,.1)});}
  for(let i=0;i<54;i++){const a=(i+rr(-.4,.4))/54*2*Math.PI,q=V.norm(V.cross(DF,[0,1,0])),u=V.cross(DF,q),c=V.mix(EL,WR,.44+rr(0,.08)),o=V.add(V.mul(q,Math.cos(a)),V.mul(u,Math.sin(a))),p=V.add(c,V.mul(o,.022)),l=rr(.038,.055),f=v=>[v[0]*s,v[1],v[2]];tuft.lock(f(p),f(V.add(p,V.add(V.mul(DF,l*.5),V.mul(o,l*.3)))),f(V.add(p,V.add(V.mul(DF,l),V.mul(o,l*.26)))),f(o),rr(.0032,.0048),.0028,furTone(mx(C.fur,C.dark,.45)),{seg:8,side:rr(-.08,.08)});}}
{let up=[1,0,0];const e=tailC(1),d=V.norm(V.sub(tailC(1),tailC(.98)));up=V.norm(V.sub([1,0,0],V.mul(d,d[0])));const s=V.cross(d,up);for(let r=0;r<9;r++)for(let i=0;i<22;i++){const a=(i+r*.4+rr(-.3,.3))/22*2*Math.PI,o=V.add(V.mul(up,Math.cos(a)),V.mul(s,Math.sin(a))),p=V.add(e,V.add(V.mul(o,.013-r*.0015),V.mul(d,-.075+r*.0112))),l=rr(.07,.115),fl=.3-r*.028;tuft.lock(p,V.add(p,V.add(V.mul(d,l*.45),V.mul(o,l*fl*1.35))),V.add(p,V.add(V.mul(d,l),V.mul(o,l*fl*.55))),o,rr(.0038,.0064),.0036,furTone(mx(mx(C.fur,C.dark,.4),C.cream,clamp(r/5)),lerp(1,.5,r/6)),{seg:11,side:rr(-.13,.13)});}}
emit('Tufts',tuft.out(),'Fur');log('tufts '+nl);
// ================= CLOTHES =================
const twoPi=2*Math.PI,scarf=new Bag();
const loop=(cx,cy,cz,rx,ry,tilt,rW,seed,flat)=>scarf.tube(t=>{const a=t*twoPi+1.12;const x=cx+rx*Math.cos(a),y=cy+ry*Math.sin(a);return[x,y,cz+tilt*(y-cy)+.006*Math.sin(a*2+seed)+.004*Math.sin(a*5+seed)];},v=>rW*(1+.1*Math.sin(v*twoPi*2+seed)+.05*Math.sin(v*twoPi*5+seed*2)),56,150,(u,v)=>{const g=Math.sin(u*twoPi*5+2.2*Math.sin(v*twoPi*2+seed)+seed);return mx(mx(C.red,C.redD,.5*sstep(.1,-1,g)),hex('#e8622e'),.35*sstep(.5,1,g));},{up:[0,0,1],loop:true,flat,mod:(u,v)=>1+.085*Math.sin(u*twoPi*5+2.2*Math.sin(v*twoPi*2+seed)+seed)+.04*Math.sin(u*twoPi*11+3*Math.sin(v*twoPi*3+seed))});
loop(0,.008,1.056,.098,.093,.3,.037,1,1.02);loop(0,.004,1.098,.082,.082,.2,.031,3.4,.95);
// knot and tails at the back left
const knotP=[.055,.105,1.075];scarf.tube(t=>V.add(knotP,[.028*Math.cos(t*Math.PI),.016+.012*Math.sin(t*Math.PI),.03*(t-.5)*2]),v=>.021*(1+.15*Math.sin(v*9)),24,18,(u,v)=>mx(C.red,C.redD,.4*Math.abs(Math.sin(u*twoPi*4))),{mod:(u)=>1+.1*Math.sin(u*twoPi*5)});
const ribbon=(bag,path,wid,wdir,th,nu,nv,col,wave)=>{const e=1e-3;for(const side of[0]){bag.grid(nu*2,nv,(u,v)=>{const k=u*2,top=k<=1,s=top?k:2-k;const c=path(v),d=V.norm(V.sub(path(Math.min(1,v+e)),path(Math.max(0,v-e))));let w=wdir(v);w=V.norm(V.sub(w,V.mul(d,V.dot(w,d))));const n=V.cross(d,w);const off=wave(s,v),W=wid(v,s);const edge=Math.min(1,Math.min(s,1-s)*nu*.9);return V.add(c,V.add(V.mul(w,(s-.5)*W),V.mul(n,off+(top?1:-1)*th*.5*(.35+.65*edge))));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:true});}};
for(const[k,len,dx,sd]of[[0,.5,.09,0],[1,.38,.2,2.1]]){const pth=spline([[.05+.01*k,.118,1.075],[.06+dx*.35,.165,1.03],[.055+dx*.8,.205,.93-.02*k],[.05+dx*1.1,.19+.03*k,1.075-len*.68],[.045+dx*1.35,.235+.03*k,1.075-len]]);
  ribbon(scarf,pth,(v,s)=>lerp(.04,.115-.015*k,sstep(0,.45,v)),()=>[1,.25,0],.0055,20,64,(s,v)=>{let c=mx(C.red,C.redD,.55*sstep(.2,-1,Math.sin(s*twoPi*2.5+sd+v*2)));if(v>.86&&v<.9)c=C.brass;if(v>.915&&v<.93)c=C.brass;return c;},(s,v)=>.011*sstep(0,.3,v)*Math.sin(s*twoPi*2.1+sd+v*2.4)+.012*v*Math.sin(v*7+s*2+sd));}
emit('Scarf',scarf.out(true),'Cloth');log('scarf');
// Dhoti: loose, gathered under the knee
const dhSdf=(x0,y,z)=>{const x=Math.abs(x0);let l=smin(dh.up(x,y,z),dh.lo(x,y,z),.03);l=smin(l,dh.cuff(x,y,z),.02);let d=smin(l,dh.hip(x,y,z),.045);
  if(Math.abs(d)<.03){const t=clamp((.76-z)/.46),c=legAx(t),a=Math.atan2(y-c[1],x-c[0]);const side=x0<0?1.7:0;
    const drape=Math.sin(a*7+side+(z-.5)*16*Math.cos(a)+1.6*noise(x*7+side,y*7,z*6)),fine=Math.sin(a*17+side*2+(z-.4)*30*Math.sin(a+.6));const g=sstep(.42,.33,z);
    d-=(.0068*(1-Math.sqrt(drape*drape+.02))*1.35-.004)*sstep(.755,.66,z)*(1-g*.35)+.0016*fine*(.4+g);}
  d=Math.max(d,z-.757);d=smax(d,.293-z,.004);
  const inner=Math.min(cone([.1,.004,.40],[.102,.008,.25],.052,.043)(x,y,z));return smax(d,-Math.max(inner,z-.345),.004);};
emit('Dhoti',mesh(dhSdf,[-.225,-.145,.28],[.225,.155,.77],.0027*Q),'Cloth',(x0,y,z)=>{const x=Math.abs(x0);let c=mx(C.ivory,C.ivoryD,.4*clamp(.5+noise(x0*14,y*14,z*9)));if(z<.318)c=C.maroon;if(z>.319&&z<.3245)c=C.brass;return c;});log('dhoti');
// Front pleats and back tuck, sash, knot
const cloth2=new Bag();
{const pth=spline([[0,-.078,.752],[0,-.099,.712],[0,-.1185,.655],[0,-.121,.55],[0,-.114,.44],[0,-.106,.365]]);ribbon(cloth2,pth,v=>lerp(.062,.128,v),()=>[1,0,0],.005,40,60,(s,v)=>{let c=mx(C.ivory,C.ivoryD,.55*sstep(.2,-1,Math.sin(s*twoPi*5)));if(v>.885)c=C.maroon;if(v>.862&&v<.885)c=C.brass;if(v>.955&&v<.968)c=C.brass;return c;},(s,v)=>lerp(.004,.0085,v)*Math.sin(s*twoPi*5)-.014*Math.pow(Math.abs(s-.5)*2,2)*0+.006*v*Math.sin(s*5+v*4)-.012*Math.cos((s-.5)*Math.PI)*-1);}
{const pth=spline([[0,.1,.742],[.004,.128,.68],[.0,.13,.6],[0,.125,.53]]);ribbon(cloth2,pth,v=>lerp(.05,.085,v),()=>[-1,0,0],.005,24,30,(s,v)=>v>.88?C.maroon:mx(C.ivory,C.ivoryD,.5*sstep(.2,-1,Math.sin(s*twoPi*4))),(s,v)=>lerp(.004,.007,v)*Math.sin(s*twoPi*4));}
emit('Pleats',cloth2.out(),'Cloth');
const sash=new Bag();const sashLoop=(cz,rx,ry,til,r,sd)=>sash.tube(t=>{const a=t*twoPi+Math.PI/2;return[rx*Math.cos(a),.006+ry*Math.sin(a),cz+til*rx*Math.cos(a)+.003*Math.sin(3*a+sd)];},v=>r*(1+.05*Math.sin(v*twoPi*4+sd)),40,130,(u,v)=>{const g=Math.sin(u*twoPi*5+1.5*Math.sin(v*twoPi*3+sd));return mx(C.teal,C.tealD,.55*sstep(.2,-1,g));},{up:[0,0,1],loop:true,flat:1.75,mod:(u,v)=>1+.08*Math.sin(u*twoPi*5+1.5*Math.sin(v*twoPi*3+sd))});
sashLoop(.742,.102,.099,.06,.0165,.5);sashLoop(.752,.1045,.1015,-.12,.0125,2);
{const k=[.088,-.07,.742];sash.tube(t=>V.add(k,[.02*Math.cos(t*Math.PI),-.012-.012*Math.sin(t*Math.PI),.022*(t-.5)*2]),v=>.017,24,14,(u)=>mx(C.teal,C.tealD,.5*Math.abs(Math.sin(u*twoPi*3))),{mod:u=>1+.1*Math.sin(u*twoPi*4)});
 for(const[dx,l,sd]of[[.03,.17,0],[.062,.13,1.8]]){const p=spline([[k[0],k[1]-.02,k[2]],[k[0]+dx*.5,k[1]-.045,k[2]-l*.35],[k[0]+dx,k[1]-.045,k[2]-l*.7],[k[0]+dx*1.15,k[1]-.05,k[2]-l]]);ribbon(sash,p,v=>lerp(.026,.05,v),()=>[.8,.6,0],.0045,14,34,(s,v)=>v>.88?C.brass:mx(C.teal,C.tealD,.5*sstep(.2,-1,Math.sin(s*twoPi*2+sd))),(s,v)=>.005*Math.sin(s*twoPi*2+sd+v*2));}}
emit('Sash',sash.out(true),'Cloth');log('sash');
// Wrist bands, ankle wraps
const lea=new Bag(),wrap=new Bag();for(const s of[1,-1]){const a=V.mix(EL,WR,.62),b=V.add(WR,V.mul(aF,.012)),m=p=>[p[0]*s,p[1],p[2]];
  const prof=v=>{const e=Math.min(v,1-v);return lerp(.0355,.0305,v)+.0035*sstep(.11,.05,e)-.03*sstep(.012,0,e)*.18;};
  lea.tube(t=>m(V.mix(a,b,t)),prof,44,40,(u,v)=>{const e=Math.min(v,1-v);let c=mx(C.leather,C.leatherL,.35+.5*noise(u*20,v*9,s));if(e<.1)c=C.leatherL;if(e>.13&&e<.155&&Math.sin(u*twoPi*26)>0)c=C.cream;return c;},{up:[0,1,0]});
  for(let i=0;i<3;i++){const t=.3+i*.2,c=V.mix(a,b,t),o=V.norm(V.sub([.7,-.75,.35],V.mul(aF,V.dot([.7,-.75,.35],aF))));const p=V.add(c,V.mul(o,prof(t)-.0015));lea.tube(k=>m(V.add(p,V.mul(o,k*.0065))),v=>.0075*Math.sqrt(1-v*v*.9),16,6,()=>C.brass,{up:[0,1,0]});}
  // wrapped cloth on the ankle
  const n=5;for(let i=0;i<n;i++){const z=.105+i*.0165;wrap.tube(t=>{const q=t*twoPi;return[s*(AN[0]-.001*i+(.0305+.0012*i)*Math.cos(q)),AN[1]-.0065*(i*.22)+(.0315+.0012*i)*Math.sin(q),z+(i%2?1:-1)*.0045*Math.sin(q+i)];},v=>.0052,14,54,(u,v)=>mx(C.maroon,hex('#4c1018'),.35*(i%2)+.3*Math.abs(Math.sin(u*twoPi))),{flat:2.05});}}
emit('Leather',lea.out(),'Leather');emit('Wraps',wrap.out(),'Cloth');
// Conch on its cord
const con=new Bag(),CO=[.0,-.117,.85],cA=V.norm([.9,-.05,-.42]),cN=V.norm(V.sub([0,-1,.1],V.mul(cA,V.dot([0,-1,.1],cA)))),cS=V.cross(cA,cN),Lc=.13;
const cprof=spline([[.001],[.0085],[.0165],[.0265],[.0295],[.025],[.018],[.0115],[.0075],[.0045]]);
con.grid(64,110,(u,v)=>{const a=u*twoPi,tw=v*twoPi*5.2;let r=cprof(v)[0]*1.2;const sp=(((a-tw)/twoPi)%1+1)%1;const amt=sstep(.62,.3,v);r*=1+.17*amt*(Math.pow(1-sp,2)-.35)+.05*amt*Math.max(0,Math.sin(a*8))*(sp<.25?1:0);const dn=Math.cos(a-.6);if(v>.36&&dn>.55)r*=1-.42*sstep(.55,.95,dn)*sstep(.36,.46,v)*sstep(1,.85,v);if(v>.36&&dn>.2&&dn<.62)r*=1+.16*Math.sin((dn-.2)/.42*Math.PI)*sstep(.36,.5,v);const x=(v-.45)*Lc;return V.add(CO,V.add(V.mul(cA,x),V.add(V.mul(cN,Math.cos(a)*r),V.mul(cS,Math.sin(a)*r))));},(u,v)=>{const a=u*twoPi,dn=Math.cos(a-.6),sp=(((a-v*twoPi*5.2)/twoPi)%1+1)%1;let c=mx(C.shell,hex('#d9b48c'),.55*Math.pow(1-sp,3)*sstep(.62,.3,v)+.25*Math.max(0,noise(u*9,v*14,1)));if(v>.36&&dn>.55)c=mx(c,C.pink,sstep(.55,.85,dn));return c;},{closeU:true,capV:true});
emit('Conch',con.out(),'Shell');
const cord=new Bag();for(const s of[1,-1]){const p=spline([[s*.075,-.06,1.03],[s*.07,-.1,.985],[s*.05,-.12,.94],[s*.036,-.12,.89],[s*.026,-.122,.866+s*-.01]]);cord.tube(t=>{const q=p(t);return t<.8?push(bodySdf0,q,.016):q;},()=>.0036,10,60,(u,v)=>mx(C.leatherL,C.leather,.5+.5*Math.sin(v*150+u*twoPi)),{mod:(u,v)=>1+.14*Math.sin(v*150+u*twoPi)});}
for(const t of[.30,.62]){const c=V.add(CO,V.mul(cA,(t-.45)*Lc)),r=cprof(t)[0]*1.2+.0028;cord.tube(k=>{const a=k*twoPi;return V.add(c,V.add(V.mul(cN,Math.cos(a)*r),V.mul(cS,Math.sin(a)*r)));},()=>.0032,10,40,()=>C.brass,{up:cA,flat:1.6});}
emit('Cord',cord.out(),'Leather');
// Staff
const st=new Bag(),SX=.60,SY=-.05;const nodes=[.18,.42,.66,.9,1.14,1.38];st.tube(t=>[SX+.004*Math.sin(t*5),SY,.0+t*1.62],v=>{const z=v*1.62;let r=.0138;for(const n of nodes)r+=.0032*Math.exp(-(((z-n)/.006)**2));if(z<.05||z>1.57)r=.0172-.004*sstep(1.6,1.62,z);return r;},24,240,(u,v)=>{const z=v*1.62;if(z<.05||z>1.57)return C.brass;let c=mx(C.bamboo,C.bambooD,.35+.4*noise(u*14,z*5,2));for(const n of nodes)c=mx(c,C.bambooD,Math.exp(-(((z-n)/.012)**2)));return c;});
for(let i=0;i<13;i++){const z=.70+i*.0125;st.tube(t=>{const a=t*twoPi;return[SX+.0155*Math.cos(a)+.002,SY+.0155*Math.sin(a),z+.0035*Math.sin(a+i)];},()=>.0036,8,30,()=>mx(C.maroon,C.redD,i%2*.4),{flat:1.9});}
emit('Staff',st.out(),'Wood');log('props');
// ================= SCULPT STROKES for Baku's brushes (points sit on the surface) =================
const on=(f,p)=>push(f,p,0),H=(x,y,z)=>on(headSdf,[x,y,HZ+z]),st2=(op,pts,radius,strength,x={})=>({op,...(Array.isArray(pts[0])?{curve:pts}:{at:pts}),radius,strength,...((radius>.0115&&op!=='crease')||op==='inflate'&&radius>.0085?{topology_aware:false}:{}),...x});
const arc=(r,a0,a1,n,kz=1)=>[...Array(n).keys()].map(i=>{const a=lerp(a0,a1,i/(n-1));return H(EYE[0]+Math.cos(a)*r,-.14,EYE[2]-HZ+Math.sin(a)*r*kz+Math.cos(a)*r*.13);});
const m={mirror:'x'};const HeadS=[st2('inflate',H(.071,-.12,-.044),.034,.0042,m),st2('deflate',H(.098,-.06,.022),.03,.0016,m),
 st2('crease',[H(.034,-.15,-.043),H(.047,-.145,-.056),H(.057,-.135,-.074),H(.057,-.13,-.09)],.0095,.0019,m),
 st2('crease',arc(.036,2.7,.45,9,.86),.0065,.0019,m),st2('crease',arc(.0375,3.5,5.8,8,.8),.0065,.0011,m),
 st2('ridge',[H(.014,-.14,.046),H(.045,-.13,.058),H(.078,-.11,.055)],.015,.0021,m),
 st2('crease',[H(-.02,-.14,-.104),H(0,-.15,-.1015),H(.02,-.14,-.104)],.009,.0017),st2('inflate',H(0,-.14,-.12),.021,.0024),
 st2('crease',[H(.027,-.16,-.034),H(.0335,-.15,-.042),H(.0315,-.15,-.052)],.0055,.0012,m),st2('inflate',H(0,-.17,-.041),.012,.0014),
 st2('deflate',H(0,-.14,.018),.013,.0014),st2('inflate',H(.02,-.155,-.072),.018,.0016,m)];
{const e=(a,b)=>V.add(earC,V.add(V.mul(earS,a),V.add(V.mul(earU,b),V.mul(earN,.004))));HeadS.push(st2('ridge',[[-.014,-.022],[.004,-.012],[.012,.006],[.004,.024]].map(q=>on(headSdf,e(...q))),.009,.0026,m));}
const hn=(f,s,n)=>on(handR,L(f,s,n)),HandS=[];
for(const s of[.03,.0105,-.0105,-.029])HandS.push(st2('ridge',[hn(.012,s*.5,-.03),hn(.045,s*.85,-.03),hn(.072,s,-.03)],.0065,.0011,m),st2('inflate',hn(.078,s,-.03),.008,.0011,m));
HandS.push(st2('crease',[hn(.068,.036,.03),hn(.058,.012,.03),hn(.05,-.012,.03),hn(.052,-.034,.03)],.0055,.0013,m),st2('crease',[hn(.06,.036,.03),hn(.044,.016,.03),hn(.024,.004,.03),hn(.008,.004,.03)],.0055,.0014,m),st2('crease',[hn(.066,-.036,.03),hn(.062,-.012,.03),hn(.07,.01,.03)],.0045,.001,m),st2('inflate',hn(.036,.028,.03),.018,.0016,m));
for(const f of fing)for(const c of[f.b,f.c]){const u=V.mul(V.norm(V.cross(f.dn,pN)),.007);HandS.push(st2('crease',[on(handR,V.add(V.add(c,V.mul(pN,.012)),u)),on(handR,V.add(V.add(c,V.mul(pN,.012)),V.mul(u,-1)))],.0036,.0007,m));}
const F2=(f,s,z)=>on(footS,Fp(f,s,z)),FootS=[];for(const[f,s]of[[.1,.018],[.098,.036],[.09,.052],[.1,0]])FootS.push(st2('ridge',[F2(.04,s*.5,.08),F2(.075,s*.8,.07),F2(f,s,.06)],.0075,.0011,m));FootS.push(st2('inflate',on(footS,[AN[0]+.04,AN[1]-.004,.075]),.016,.0036,m),st2('inflate',on(footS,[AN[0]-.04,AN[1]-.008,.08]),.016,.0036,m));
const DhS=[];for(let i=0;i<14;i++){const a=i/14*twoPi+.2,c=Math.cos(a),s=Math.sin(a);if(s<-.75)continue;const p=(z,k)=>on(dhSdf,[c*.14*k,.006+s*.13*k,z]);DhS.push(st2(i%2?'crease':'ridge',[p(.738,.9),p(.7,1),p(.655+.02*(i%3),1.05)],.015,.0032));}
M.done({strokes:{Head:HeadS,Hands:HandS,Feet:FootS,Dhoti:DhS},closeups:[{label:'face',at:[0,-.05,1.25],size:.5,turn:-28},{label:'face side',at:[0,-.05,1.25],size:.5,turn:85},{label:'eyes',at:[0,-.12,1.255],size:.24},
  {label:'conch and sash',at:[0,-.1,.82],size:.42,turn:20},{label:'hand',at:[-.45,-.03,.56],size:.26},{label:'hand outside',at:[-.45,-.03,.56],size:.26,turn:80},{label:'feet',at:[0,-.08,.1],size:.42,turn:20},{label:'tail and back',at:[0,.2,.8],size:.8,turn:180}]});
