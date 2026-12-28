import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,spline,mesh,push,grad,Bag,sdPoly,scatter,join,warp,paint} from './kit.mjs';
import {loft} from './body.mjs';import {F,front} from './man_face.mjs';
import {k,P,W,mx,TAU,gs,clay,at,tab,C,H} from './man_base.mjs';
const {abs,sin,cos,exp,hypot,min,max,sqrt,PI}=Math;
// ---------------- FACE
export const EY=[15.3,700.4,182.8],EB=[13.2,705.6,182.8],ER=10,eu=ax=>{const d=ax-EY[0];return d<0?d/7:d/8.1;},TILT=-.015;
const D={skull:ell([0,731,170],[33.5,38.6,38.5]),face:ell([0,712.5,186],[27.6,25,36]),fore:ell([0,708,166],[23.6,20.5,20]),jaw:ell([0,713,206],[26,23,22]),chin:ell([0,699,225],[12.2,10,10]),corner:ell([19.8,722,206],[8,10,10]),jl:ell([13.1,706,215.8],[10.9,11,11.2]),
 brow:ell([9,691,175],[10,5.4,4.4]),brow2:ell([18,697,175],[7.5,4.6,4]),fill:ell([14,704.5,204],[7,8.5,9]),fill2:ell([18.6,713,201],[7.4,10,10]),cheek:ell([17,699,192.5],[8.5,7.2,7]),muz:ell([0,695,208],[13,9,9]),bridge:cone([0,690.2,179.6],[0,683.6,194.6],2.8,3.5),tip:ell([0,683,197.4],[4.7,4.5,3.8]),ala:ell([4.7,688.4,197.5],[1.7,4.2,2.2]),nos:ell([3.2,687,201.9],[1.3,1.6,.45]),
 zyg:ell([24.4,718,190],[5.6,14,10]),lid:sph(EB,ER+1.05),ball:sph(EB,ER+.2)};
export const neckG=loft([[190,0,22,719,754],[212,0,23,715,753.5],[226,0,24,712,754],[238,0,25,713,756],[250,0,30,704,762],[262,0,38,699,765,2.3],[276,0,44,698,764,2.3],[292,0,38,702,760,2.3]]);
export const open=(ax,r)=>{const u=eu(ax),v=EY[2]-r+TILT*(ax-EY[0]),q=1-u*u;if(q<=0)return hypot(max(0,abs(u)-1)*7.4,v*.8)+.05;return max(v-2.2*q**.65,-2.6*q**.8-v);}; // <0 = eye opening
const lipT=ax=>208-.0075*ax*ax,lipB=ax=>213.7-6.2*(min(ax,14)/11.9)**2.4;                          // upper and lower edge of the smile
export const SMILE=process.env.SMILE==='1',lipM=ax=>211.1-.0075*ax*ax+.3*gs(ax,2.2);    // calm: the closed line of the lips
export const mouth=(ax,r)=>!SMILE?max(abs(r-lipM(ax)-1.2)-3.4,ax-13.4):max(lipT(ax)-r,r-lipB(ax),ax-11.7);
const earO=[[731.6,182],[734,180.1],[736.8,178.2],[739.5,177.5],[742,178.5],[744,181.3],[745,185],[744.8,189],[743.3,193],[740.8,196.5],[738.2,199.6],[735.6,201.7],[733,202.3],[731,201.8],[729.6,200.6],[728,198],[727.4,190],[728.8,185]],earN=[[735.4,182.6],[738,180.5],[740.6,180.3],[742.4,183],[742.5,186.6],[741,191],[738.6,194.6],[735.2,196.5],[732.2,195.6],[733,193],[734.3,190.6],[733.4,188.2],[734.5,185.4]];
const earX=(s,r)=>30.3+max(0,s-729)*lerp(.16,.68,sstep(204,188,r))-.9*sstep(192,203,r)-.035*max(0,s-740)**2; // outer face of the plate
const ear2=(s,r)=>sdPoly(earO,s,r)-.25,inr=(s,r)=>sdPoly(earN,s,r)-.1;
const earRel=(x,s,r)=>{const q=inr(s,r),w=sstep(.6,-1.5,q),bo=w*exp(-(((s-735.8)/2.4)**2+((r-192)/3.4)**2)),l=clamp(((s-735)*5+(r-187.3)*1.4)/27),fold=w*gs(hypot(s-735-5*l,r-187.3-1.4*l),1.35),up=w*exp(-(((s-739)/2)**2+((r-184.8)/2)**2));return[1.5*w+1.2*bo-.75*fold-.55*up-.3*gs(q-1,.7),w*sstep(-1.6,-.2,q),bo];};
const ear=(x,s,r)=>{const p=ear2(s,r);if(p>7)return p*.8;const X=earX(s,r);return smax(p,max(x-X,X-4.8-x)*.85,1.5);};
const earAll=(x,s,r)=>ear(x,s,r);
// the volumes give the outline of the front view; in front of their middle they run straight on, and the traced surface F cuts them
const ex=(d,c)=>(x,s,r)=>d(x,max(s,c),r),V0=[[ex(D.face,712.5),12],[ex(D.fore,708),9],[ex(D.jaw,713),9],[ex(D.corner,722),8],[ex(D.jl,706),6],[ex(D.muz,695),8],[ex(D.chin,699),9]],sk=D.skull;
export const HR=r=>r;
// underside of chin and jaw in the side view: rises from the chin to the ear
const under=tab([[684,230.2],[690,232.1],[695,233],[699,232.5],[704,230.6],[708,228.4],[712,225.6],[717,221.8],[725,214.2],[729,208.8],[736,203],[760,200]]);
const back=tab([[150,776],[166,771],[173,768.6],[180,765],[186,761.6],[194,756.6],[201,752.6],[208,751.4],[260,752]]);
export const headG=(x0,s,r_)=>{const r=s<733&&r_>198?lerp(HR(r_),r_,sstep(716,733,s)):r_;const x=abs(x0);let d=sk(x,s,r);for(const[f,q]of V0)d=smin(d,f(x,s,r),q);
 d=smin(d,D.zyg(x,s,r),9);
 if(r<200&&r>140&&s<745)d=smax(d,(x-24.4-.55*max(0,s-709)-6.6*sstep(168,188,r)*sstep(214,196,r)-3*sstep(196,212,r)-9*sstep(183,206,r))*.86,10);
 if(s<745&&r>128)d=smax(d,front(x,s,r),lerp(8,2.4,sstep(170,182,r)));
 if(s<700&&r>188&&r<207){d=smin(d,D.ala(x,s,r),6);d=smax(d,-D.nos(x,s,r),1.1);}
 if(r>198&&s<745)d=smax(d,(r-under(s))*.78,3);
 if(s>740&&r>160)d=smax(d,(s-back(r))*.82,4);
 const nk=neckG(x,s,r);d=smin(d,nk,3.2);
 if(s<714&&r>192&&r<228){d+=(SMILE?.55:.22)*sstep(706,699,s)*exp(-((abs(x-lerp(8,17,clamp((r-197)/10)))/1.7)**2))*sstep(195,199,r)*sstep(210,205,r);                                                   // fold beside the smile
  if(!SMILE){const m=lipM(x),w=sstep(12.5,8,x);d-=.34*w*gs(r-m+1.7,1.3)*(1-.2*gs(x,1.1))+.52*sstep(11.5,3,x)*gs(r-m-2.4,1.8);d+=.55*sstep(15,10,x)*gs(r-m,.6)+.4*gs(r-m-5.8,1.3)*sstep(10,4,x);d+=.3*exp(-(((x-15.2)/1.5)**2+((r-210)/1.3)**2));d-=.45*gs(x-2,.9)*sstep(199.5,201,r)*sstep(204,202.5,r);}else{
 const up=lipT(x)-1.5-r,lo=r-lipB(x)-1.6,w=sstep(14,10.5,x);d-=1.15*w*gs(up,1.5)+.4*w*gs(lo,1.4);d+=.8*gs(r-218.6,1.7)*sstep(11,5,x);d+=.7*exp(-(((x-14.6)/1.7)**2+((r-207)/2.2)**2));
  d-=.5*gs(x-2.1,1)*sstep(200,202,r)*sstep(206,204,r)*0;}}
 if(s<713){const b=browP(x,r)+4*sstep(709.5,713,s);d-=.5*sstep(.4,-1.2,b);const mu=mousP(x,r);d-=.16*sstep(.6,-1.2,mu);}{const f=fadeD(x0,s,r);d-=lerp(3.6,.5,sstep(166,196,r))*sstep(146,154,r)*sstep(1.5,-3.5,f)*sstep(18,25,x+max(0,s-712));}d=smin(d,D.lid(x,s,r),2);if(s<708){d=smax(d,-open(x,r),.7);}if(s<712)d=max(d,-max(D.ball(x,s,r),(open(x,r)-.15)*.8));
 if(SMILE&&s<703)d=smax(d,-max(mouth(x,r),s-701),.7);
 let e=ear(x,s,r);if(e<4&&x>24)e=(e+earRel(x,s,r)[0]*sstep(earX(s,r)-3,earX(s,r)-1.6,x))*.8;return smin(d,e,lerp(1.2,3,sstep(735,729,s)));};
export const headM=W(headG);
const poly=p=>(x,r)=>sdPoly(p,x,r);
const browQ=poly([[4.9,176.4],[5.4,174.8],[7.5,174.1],[13,173.4],[17,172.5],[20.5,172],[23,172.8],[25.2,174.6],[27.2,177.4],[24.6,176.2],[22,175.2],[19,175.2],[14.5,176.3],[10,178],[7,178.3],[5.4,177.8]]),browP=(x,r)=>browQ(x,r+.7*sstep(15,6,x)+.2)-.1+.35*sstep(20,27,x),mousP=!SMILE?(x,r)=>mousQ(x,r):mousQ,mousQ=!SMILE?poly([[-5,203.9],[-2,203.5],[2,203.5],[5,203.8],[10,204.5],[14,205.2],[16.2,206.3],[17.3,208],[17.2,209.2],[16.4,209.8],[15.2,208.9],[13,208.1],[10,207.7],[5,207.5],[-5,207.5]]):poly([[-1,203],[3.5,201.6],[9,202.2],[13.6,203.2],[16.4,205.2],[17.6,207.4],[16.9,209.2],[15.4,208.8],[13.4,206.5],[7,205.7],[-1,206]]),soulP=!SMILE?poly([[-4,216.6],[4,216.4],[7.6,216.3],[5.6,218.3],[2.6,219.9],[0,220.8],[-4,219]]):poly([[-1,217],[4,216.7],[6,217.8],[4,219.8],[2,221.8],[-1,222]]);
const chinP=poly([[-6,226],[-3,222.6],[-.8,221.4],[.8,221.4],[3,222.6],[6,226]]);
const xin=tab([[185,30.4],[196,28.4],[202,26.2],[206,24.4],[209,23],[212,21.2],[215,19.4],[218,17],[220.6,14.6],[222.6,12],[224,9],[224.9,5],[225.3,0]]),sin_=tab([[180,723],[195,722.5],[200,717],[205,711.5],[208,708.8],[211,706.6],[215,705.4],[218,704],[221.2,701],[223.2,692],[225.2,682]]);
export const beardD=(x0,s,r)=>{const x=abs(x0);let j=max(.68*(xin(r)-x)+.32*(sin_(r)-s)*.8,s-lerp(728.4,722,clamp((r-208)/14)),178-r,.8*(r-lerp(242,217,clamp((s-694)/32))));if(s<703)j=min(j,chinP(x,r));return j;};

const hairP=poly([[676,152.5],[697,153.5],[712,158],[714,166],[719,170.5],[722,176],[722.5,200],[728.2,200],[728,186],[731,181.6],[736.6,177.4],[739.6,176.6],[742.8,177.6],[745.3,181.5],[746,188],[744,196],[746,204],[752,213],[775,214],[800,90],[660,90]]);
export const fadeD=(x0,s,r)=>{const x=abs(x0);const tmp=99;return min(smax(hairP(s,r),s<705?r-154:-99,1),tmp);};
const headCol=(x0,s,r_)=>{const r=s<733&&r_>198?lerp(HR(r_),r_,sstep(716,733,s)):r_;const x=abs(x0),n=noise(x0*.12,s*.12,r*.12),front=sstep(716,704,s);let c=mx(C.skin,C.skinL,.35*gs(x,16)*gs(r-163,9)*front+.12*n);
 c=mx(c,C.blush,.42*exp(-(((x-19)/7)**2+((r-193)/5)**2))*front+.34*exp(-((x/5.5)**2+((r-196.5)/4)**2))*front);c=mx(c,C.skinD,.55*exp(-(((x-5.4)/2.4)**2+((r-180.5)/4)**2))*front+.12*exp(-(((x-15)/8)**2+((r-179.8)/2)**2))*front);
 c=mx(c,C.skinD,.5*gs(r-199.6,.9)*sstep(692.5,691,s)*sstep(682.5,685,s)*sstep(9.5,8,x)+.4*gs(hypot((s-688.6)/4,(r-196.8)/3)-1,.16)*sstep(689,691,s)*sstep(5,7,x)*sstep(11,9,x));c=mx(c,C.skinD,.5*sstep(224,236,r)*sstep(704,712,s)+.3*gs(x-7.4,1.2)*gs(r-199,3)*front+.25*gs(x-4.6,1.4)*gs(r-188,7)*front);
 if(!SMILE&&s<707&&r>199&&r<218){const m=lipM(x);c=mx(c,H('#b07a64'),.55*sstep(13,7,x)*sstep(m-3.4,m-2.6,r)*sstep(m+.3,m-.2,r));c=mx(c,H('#c98d75'),.55*sstep(11.5,4,x)*sstep(m-.1,m+.5,r)*sstep(m+5.2,m+2.4,r));c=mx(c,H('#7a4833'),.95*sstep(14.6,11,x)*gs(r-m,.6));}else if(s<704&&r>199&&r<220){const w=sstep(14,12.4,x);c=mx(c,C.lip,.95*w*min(1,gs(lipT(x)-1.3-r,1.5)+.6*gs(r-lipB(x)-1,1.2)));if(mouth(x,r)<-.2&&s>690)c=H('#2a1110');}
 c=mx(c,H('#5a3222'),.93*sstep(2,.7,D.nos(x,s,r)));
 if(s<712){const o=open(x,r);if(o<6){c=mx(c,H('#40281c'),.88*(r<EY[2]+.5?sstep(3.1,.9,o):0)*sstep(26,22.5,x));c=mx(c,H('#6f4331'),.75*exp(-(((x-7.4)/2.9)**2+((r-180.6)/3)**2)));c=mx(c,H('#8a5a42'),.55*(r>EY[2]?gs(o-1.2,1.5):0));c=mx(c,C.skinL,.35*gs(r-177.6,1)*gs(x-17,6));}}
 if(s<709){const o=open(x,r);if(o<4&&r<EY[2])c=mx(c,C.skinD,.75*gs(o-2.5,.5)*sstep(9,6,abs(x-EY[0])));if(o<2.4){c=mx(c,C.ink,(r<EY[2]?.8:.12)*sstep(r<EY[2]?1.35:.7,.35,o));c=mx(c,C.skinD,.5*sstep(2.4,1.3,o));}}
 if(ear(x,s,r)<1.2&&x>27&&s>728){c=mx(c,C.blush,.22);const g=earRel(x,s,r);c=mx(c,C.skinD,min(1,.75*g[1]+.8*g[2]));c=mx(c,H('#6b3d28'),.6*g[1]*g[1]);}
 if(x>24&&s>729.5&&s<744&&r>194&&r<205)c=mx(c,C.skinD,.75*gs(ear2(s,r)-.9,.8)*sstep(.4,1.4,ear(x,s,r)+.6));
 if(s<713)c=mx(c,H('#1d0d08'),.97*sstep(.75,-.55,browP(x,r)+3*sstep(706.5,709.5,s)+.4*noise(x0*.9,s*.9,r*1.3)));if(s<709){c=mx(c,H('#5b3520'),.4*sstep(.8,-.5,mousP(x,r)+.4*noise(x0*.8,s,r*.8)));c=mx(c,H('#4b2a1b'),.85*sstep(1.2,-1.4,soulP(x,r)+.5*noise(x0,s,r)));}const b=beardD(x0,s,r)+6*sstep(1,.1,earAll(x,s,r));c=mx(c,H('#241d1a'),.985*sstep(1.6,-1.2,b+.9*noise(x0*.7,s*.7,r*.7)));if(s<709){c=mx(c,H('#41220f'),.97*sstep(.35,-.6,mousP(x,r)+.35*noise(x0*.8,s,r*.8))*(1-.45*gs(x,1.1)*sstep(205,203.6,r))*(1-.4*sstep(209,211,r)));c=mx(c,H('#3d1d0e'),.93*sstep(.9,-.9,soulP(x,r)+.35*noise(x0*.8,s,r*.8)));}const f=fadeD(x0,s,r)+6*sstep(.7,0,earAll(x,s,r));c=mx(c,H('#232021'),.985*sstep(1.2,-1.6,f+.8*noise(x0*.6,s*.6,r*.6)));return c;};
// ---------------- HAIR
const low=tab([[676,150],[690,152.5],[700,154.5],[714,160],[735,164],[752,172],[772,185]]);
export const hairG=(x0,s,r)=>{const x=abs(x0);let d=smin(ell([0,727,155.5],[33.2,40,26])(x,s,r),ell([0,742,164],[32.4,28.5,22])(x,s,r),9);d=smin(d,ell([0,700,145.5],[25,14.5,12.5])(x,s,r),7);d+=1.1*noise(x0*.09,s*.09,r*.09);return smax(d,r-low(s)+.8*sin(s*.5+x0*.3),3);};
const hairM=W(hairG);
const strandCol=(R,tone)=>(u,v)=>{const g=.6*sin(u*TAU*7+R+sin(v*5+R))+.4*sin(u*TAU*13+R*2);let c=mx(C.hair,C.hairD,.5*(1-sstep(0,.3,v))+.4*sstep(.1,-1,g)+tone);c=mx(c,C.hairL,.5*gs(v-.48,.2)*sstep(-.1,1,g)*(1-tone));return mx(c,C.hairD,.5*sstep(.8,1,v));};
function curl(b,pts,n,w,th,R,tone=0){if(w>3.5){const m=pts.length;for(const j of[-1,1,0]){const q=pts.map((p,i)=>{const d=V.norm(V.sub(pts[min(m-1,i+1)],pts[max(0,i-1)])),sd=V.norm(V.cross(d,n)),t=i/(m-1),o=j*w*k*.46*sin(PI*clamp(.02+t*.96));return V.add(p,V.add(V.mul(sd,o),V.mul(n,-abs(j)*w*k*.16+.05*k*j)));});strand(b,q,n,w*(j?.56:.64),th*1.25,R+j*2.1,tone+j*.05);}return;}strand(b,pts,n,w,th,R,tone);}
function strand(b,pts,n,w,th,R,tone=0){const f=spline(pts),e=v=>w*k*(v<.3?lerp(.1,1,sstep(0,.27,v)):max(.03,(1-((v-.3)/.7)**1.5)**.85));b.tube(f,e,18,30,strandCol(R,tone),{up:n,flat:th,mod:(u,v)=>1+.06*sin(u*TAU*7+R+sin(v*5+R))+.03*sin(u*TAU*13+R*2),strand:true});}
function locks(b){const guide=[];
 // the waves of the sheet, traced: front view [x, r], side view [s, r], then laid on the volume of the hair
 const cast=(o,d)=>{let t=0;for(let i=0;i<200;i++){const v=hairG(...at(o,[d,t]));if(v<.03)break;t+=max(.03,v*.7);if(t>90)return null;}return at(o,[d,t]);};
 const lay=(q,o,d,w,th,li,i)=>{w*=.86;const hits=q.map(c=>cast(o(c),d)),Ls=hits.map((p,j)=>p?V.dot(V.sub(p,o(q[j])),d):null),near=j=>{for(let e=0;e<q.length;e++)for(const m of[j-e,j+e])if(Ls[m]!=null)return Ls[m];return d[1]?66:d[2]?70:50;};let D=q.map((c,j)=>near(j));{const lo=Math.min(...D);D=D.map(v=>min(v,lo+20));for(let n=0;n<2;n++)D=D.map((v,j)=>(D[max(0,j-1)]+2*v+D[min(D.length-1,j+1)])/4);D=D.map((v,j)=>min(v,Ls[j]??99)+.0);}let L=null;const pts=[];q.forEach((c,j)=>{let p=at(o(c),[d,D[j]]);L=V.dot(V.sub(p,o(c)),d);const n=V.norm([p[0],(p[1]-728),(p[2]-156)]);pts.push(P(...at(p,[n,li*sin(PI*(.12+.8*j/(q.length-1)))-.4])));});const m=V.norm(V.sub(pts[pts.length>>1],P(0,728,156)));pts.forEach((p,j)=>{const a=pts[max(0,j-1)],c=pts[min(pts.length-1,j+1)],d=V.norm(V.sub(c,a));guide.push([p,d]);if(j<pts.length-1)guide.push([V.mul(V.add(p,pts[j+1]),.5),d]);});curl(b,pts,m,w,th,i*1.7,.03*(i%5)-.05);};
 const F=[[[[-26,131],[-31,137],[-32.5,144],[-30,151],[-25,155.5]],5],[[[-20,131],[-24,137],[-25.5,144],[-22.5,150.5],[-18,155]],5],[[[-14,133],[-18,138],[-19.5,145],[-17,151.5],[-12,154.5]],4.8],[[[-8,134.5],[-12.5,138],[-14.5,144],[-13,150],[-8,154]],4.6],
  [[[-1,156],[0,150.5],[5,147.5],[10,150],[13,156]],3.6],[[[-5,154],[-3.5,147.5],[2,143.3],[8,143.4],[13,147.5],[15.6,154],[18,159]],4.6,.7],[[[-9.5,152],[-8.5,144.5],[-3,138.6],[5,137],[12,140],[16,146.5],[18.5,153.5],[23,159],[29,160.5],[34,157],[37,150]],5.4,1.1],
  [[[-22,134],[-23.5,128.6],[-19,124],[-11.5,122.8]],3.6,.6],[[[-20,132],[-13,127.6],[-5,126],[2,126.4],[7,124.6]],4.6,.4],[[[-18,138],[-10,132.4],[0,130],[10,130.6],[19,133.4],[26,135.6]],5,.3],[[[-6,136.6],[2,134.4],[10,136.4],[18,139.6],[26,138.6],[31,134]],5,.5],
  [[[13,139.6],[19,143.4],[26,146.8],[33,147.4],[38,143],[38.4,139]],4.6,.4],[[[16,143],[19.5,150],[26,153.6],[32,151.8],[37,147]],4.8,.5],[[[29,137],[34,141],[37,147],[37,153]],4.4]];
 F.forEach(([q,w,l],i)=>lay(q,c=>[c[0],655,c[1]],[0,1,0],w,.62,2.6+(l||0)*1.8,i));
 const Sd=[[[[690,157],[688,149.5],[691,143.6],[697,142.8],[700.4,147.4],[701.6,155],[705.5,161],[711,162],[715,158.6]],4.2,1],[[[701,142.6],[704,149],[710,153.6],[718,153],[723,147.5]],5,1],[[[704,152],[709,157],[717,156.4],[722,152]],4.2,1],
  [[[687,151],[686.4,145],[690,139.8],[698,139],[705,143.4],[712,148],[719,147.4],[723,141]],5.4],[[[690,134],[697,130.4],[705,131.6],[712,129],[720,130]],4.8],[[[692,137.6],[700,135.6],[707,133.8],[715,134.8],[722,131.6]],4.6],[[[703,138],[709,141.6],[716,142.6],[721,138.6]],4.2],
  [[[726,130],[731,125.6],[738,125],[743,129]],4.4],[[[724,134.6],[731,133],[738,137],[745,141.4],[754,140.6],[761,144.4],[766,146.4]],5],[[[722,139.6],[730,138.6],[736,143],[744,148],[752,153],[758,160],[762,168]],5],[[[744,130],[752,132],[759,138],[764,145]],4.8],
  [[[724,146],[732,146],[740,149],[746,154],[751,161],[757,169]],5],[[[724,153],[733,152.4],[740,155],[745,161],[751,167]],4.6],[[[719,159],[728,158],[736,161],[743,166]],4.2],[[[752,146],[760,150],[766,157],[769,166]],5],[[[716,163],[725,162],[733,165]],3.4]];
 const Bk=[[[[18,147],[13,140],[6,137.6],[-1,141],[-4,148],[-2,154]],5.2,1],[[[8,134],[-4,133.6],[-12,138],[-15,145],[-13,152],[-8,157]],5.2,.6],[[[-2,129.6],[-14,132],[-21,139],[-23,147],[-19.5,155],[-16,162],[-10,168]],5.2],[[[-22,136],[-29,142],[-31,150],[-30,158],[-25,165]],5],[[[12,148],[7,155],[0,161],[-5,168],[-4,175],[1,182]],5.2,.6],[[[2,155],[-6,158],[-12,165],[-12,173],[-8,181]],5],
  [[[18,151],[13,160],[7,169],[4,177],[3,185]],5,.3],[[[23,152],[22,161],[15,170],[10,178],[6,185]],5],[[[28,151],[30,160],[26,170],[20,178],[14,183]],5],[[[33,153],[35,162],[32,172],[26,180]],4.6],[[[-30,165],[-26,172],[-19,180],[-15,184]],4.6],[[[-20,164],[-18,172],[-12,180],[-8,184]],4.6],[[[20,145],[21,137],[17,131],[10,128]],4.6]];
 Bk.forEach(([q,w,l],i)=>lay(q,c=>[-c[0],820,min(c[1],181+.01*c[1])],[0,-1,0],w,.55,1.8+(l||0)*1.4,i+70));
 for(const g of[-1,1])Sd.forEach(([q,w,o],i)=>(o&&g<0)||lay(q,c=>[g*62,c[0],c[1]],[-g,0,0],w,.62,3+(i<4?.8:0),i+20+g));
 const Tp=[[[-14,708],[-8,718],[-10,730],[-4,741]],[[0,706],[5,716],[2,728],[8,738]],[[14,710],[18,721],[14,733],[19,744]],[[-22,718],[-20,730],[-24,742],[-19,752]],[[-6,728],[-2,740],[-6,752],[1,762]],[[8,730],[12,742],[8,753],[13,761]],[[24,722],[27,734],[23,746],[26,754]],[[-14,738],[-12,750],[-16,758],[-10,766]],[[0,744],[4,755],[0,764],[5,770]],[[-30,728],[-29,740],[-31,750]],[[18,744],[20,755],[16,763]],[[-20,712],[-15,724],[-18,735]],[[10,717],[8,728],[12,737]]];
 Tp.forEach((q,i)=>lay(q,c=>[c[0],c[1],60],[0,0,1],5.2,.5,1.5,i+50));
 // locks between the traced ones: each follows the direction of the traced locks near it
 const R=rng(11),rr=(a,c)=>a+(c-a)*R(),pick=[];let tries=0;
 const flow=p=>{let o=[0,0,0],W=0;for(const[g,d]of guide){const e=V.sub(g,p),q=(e[0]*e[0]+e[1]*e[1]+e[2]*e[2])/(k*k*20);if(q<9){const w=exp(-q);o=V.add(o,V.mul(d,w));W+=w;}}return W>1e-4?o:null;};
 while(pick.length<400&&tries++<9000){const a=R()*TAU,h=rr(-.55,1),q=sqrt(max(0,1-h*h)),d=[q*cos(a),q*sin(a),-h];let p=at([0,729,154],[d,60]);for(let t=0;t<60;t+=.6){p=at([0,729,154],[d,60-t]);if(hairG(...p)<.3)break;}
  if(p[1]<694||p[2]>low(p[1])-1||pick.some(o=>V.len(V.sub(o,p))<4.1))continue;pick.push(p);}
 for(const p0 of pick){let p=P(...p0);const L=rr(16,26),st=12,w=rr(2.8,4.2),lift=rr(.3,1.2),pts=[];let v=null;
  for(let i=0;i<=st;i++){const t=i/st,n=grad(hairM,...p,.004);let q=flow(p)||v||P(0,745,790);q=V.norm(q);if(v)q=V.norm(V.add(V.mul(v,.45),q));q=V.norm(V.sub(q,V.mul(n,V.dot(q,n))));pts.push(V.add(p,V.mul(n,(lift*sin(PI*min(1,t*1.1+.08))-1.5)*k)));const np=V.add(p,V.mul(q,L/st*k)),z=760-np[2]/k,s=733+np[1]/k;if(z>low(s)+2&&i>5)break;p=push(hairM,np,0);v=q;}
  if(pts.length<8)continue;curl(b,pts,grad(hairM,...pts[4],.004),w,.5,R()*9,rr(-.1,.2));}
 // the curls that make the outline on the sheet
 const hero=[[[[-13,688,152],[-9,682.5,145],[-1,680.4,139.8],[6,680.6,140.5],[11,682,146],[13.6,684.5,153],[16.4,687.5,159],[19.5,690.5,162.4],[23.4,694.5,162.4]],3.6],[[[-22,693,152],[-20,687.5,146],[-14,683.5,141.5],[-7,681.5,142],[-2,681.5,147]],4.6],[[[2,722,129],[5,722,124.4],[8.5,722,121.6],[8,722,118.8],[4.6,722,118.4]],3.2],[[[15,704,140],[23,710,138.4],[29,717,135],[31.4,725,130],[28.6,729,125.4]],3.4],[[[32,712,147],[37,716,145.6],[41,722,142],[41.4,728,137.4],[38.6,732,134.4]],3.6],[[[32,727,148],[38,731,149],[42,736,153],[41.8,741,158],[39.8,744,161]],3.6],
  [[[-32,726,147],[-38,730,148],[-41,735,152],[-41.4,740,158],[-39.8,743,161]],3.6],[[[-30,710,149],[-36,714,148],[-39,720,143],[-38,726,137],[-34,730,133.4]],3.4],[[[-34,720,145],[-38,719,149],[-41.5,718,148.4]],2],
  [[[-24,706,136],[-22,704,130],[-15,703,125.6],[-7,704,125.8],[-1,706,129.6]],3.4],[[[-14,700,134],[-8,697,129.5],[0,697,128],[8,699,130],[13,702,134]],4],
  [[[4,760,140],[6,767,143],[6,771,142],[5,770,137.6]],3],[[[-6,762,158],[-7,770,162],[-7,774,162],[-6.5,776,158.6]],2.8],[[[2,742,126],[3,752,125],[3,759,131],[3,761,137]],3.4],[[[-3,724,128],[-4,734,123.4],[-4,742,124],[-3,746,129]],3.2]];
 hero.forEach(([q0,w],i)=>{const q=q0.map(p=>[Math.sign(p[0])*(abs(p[0])-3*sstep(26,34,abs(p[0]))),p[1]+3.4*sstep(704,694,p[1]),p[2]]);const m=q[q.length>>1],n=V.norm(V.sub(m,[0,728,152]));curl(b,q.map(p=>P(...p)),V.norm([n[0],n[1],-n[2]]),w,.7,i*1.7,.02*(i%4));});}
const ray=(x,r)=>{let s=676;for(let i=0;i<200;i++){const d=headG(x,s,r);if(d<.05||s>712)break;s+=max(d*.6,.03);}return min(s,EB[1]-sqrt(max(0,(ER+.95)**2-(x-EB[0])**2-(r-EB[2])**2))+.2);};
const shortHair=(b)=>{const m=mesh((x,s,r)=>headG(x,s,r)-.4,[-44,674,100],[44,780,246],1.5,true),R=rng(5),pts=[];for(let i=0;i<m.p.length;i+=3){const q=[m.p[i],m.p[i+1],m.p[i+2]];pts.push(...P(...q));}
 const inv=p=>{const s=733+p[1]/k,r=760-p[2]/k;return[p[0]/k,s,s<733&&r>198?lerp(HR(r),r,sstep(716,733,s)):r];};
 scatter(b,headM,pts.concat(pts,pts),.00125,p=>{const[x,s,r]=inv(p),d=beardD(x,s,r);if(d>-.1||earAll(abs(x),s,r)<2.2||(s<706&&r>214.4&&r<(SMILE?223.6:224.6)&&abs(x)<8)||mouth(abs(x),r)<.5&&s<702)return null;const mus=s<706&&r<212,c0=R();return{dir:mus?[Math.sign(x)*1,.5,-.3-.03*abs(x)]:[Math.sign(x)*.12,-.35,-1],len:(s<706&&r>214&&r<224?.85:mus?.75:1)*lerp(.004,.0092,sstep(0,-6,d)),w:mus?.0004:.0006,lift:mus?.02:s<706?.06:.16,thick:.7,col:(v,g)=>mx(mx(C.beard,C.beardD,.5*c0+.4*(1-v)+(s<706?.35:0)),H('#5a463a'),(s<706?.1:.2)*g*v)};},R,{seg:4,ns:5});
 scatter(b,headM,pts.concat(pts,pts,pts),.00105,p=>{const[x,s,r]=inv(p),d=fadeD(x,s,r);if(d>-.2||r<low(s)-6||earAll(abs(x),s,r)<1.2)return null;const c0=R();return{dir:[0,.35,-1],len:lerp(.003,.0085,sstep(212,172,r)),w:.0006,lift:.03,thick:.6,col:(v,g)=>mx(mx(C.hair,C.hairD,.5*c0),C.hairL,.22*g*v)};},R,{seg:3,ns:5});
 scatter(b,headM,pts.concat(pts,pts,pts,pts,pts,pts,pts),.0007,p=>{const[x,s,r]=inv(p),a=abs(x);if(s>708||r<200||r>223)return null;const m=mousP(a,r),q=soulP(a,r);if(min(m,q)>-.05||m<q&&(r>206.4&&m>-.4||r>210))return null;const mu=m<q,c0=R();return{dir:mu?[Math.sign(x),.5,-.12-.035*a]:[x*.05,0,-1],len:mu?.0036:.0026,w:mu?.0005:.0004,lift:.04,thick:.5,col:(v,g)=>mx(H(mu?'#4d2b19':'#472514'),H('#6b4129'),.25*g*v+.15*c0)};},R,{seg:3,ns:5});
 // eyebrows
 scatter(b,headM,pts.concat(pts,pts,pts,pts,pts,pts,pts),.0008,p=>{const[x,s,r]=inv(p),a=abs(x);if(s>707.5||a>25||r<168||r>181||browP(a,r)>-.2)return null;const t=clamp((a-6)/20);return{dir:[Math.sign(x),.25,lerp(.25,-.3,t)],len:lerp(.0055,.0035,t),w:.0006,lift:.02,thick:.7,col:(v,g)=>mx(H('#1a0c07'),H('#38201a'),.3*g)};},R,{seg:4,ns:5});};
export function head(M,Q){
 M.part('Head','Skin',()=>clay(headG,[-46,672,118],[46,776,284],.62*Q,headCol,true));
 M.part('Eyes','Eye',()=>{const b=new Bag();for(const sg of[-1,1])b.grid(72,48,(u,v)=>{const th=v*PI*.55,a=u*TAU,q=ER;return P(sg*EB[0]+sin(th)*cos(a)*q,EB[1]-cos(th)*q,EY[2]+.1+sin(th)*sin(a)*q);},(u,v,p)=>{const x=p[0]/k-sg*EY[0],r=760-p[2]/k-EY[2]-.1,d=hypot(x,r),a=Math.atan2(r,x);let c=mx(H('#b7a294'),H('#6e4c3c'),.95*sstep(4.1,6.9,abs(x)));c=mx(c,H('#4c3c36'),.9*sstep(.4,-1.9,r));const ir=mx(H('#523826'),H('#26160e'),.45*sstep(1.2,3.6,d)+.3*(.5+.5*sin(a*17)));if(d<3.6)c=mx(H('#1a0f0a'),ir,sstep(3.55,2.9,d));if(d<1.35)c=H('#060404');if(hypot(x+1,r+.7)<.34)c=[1,1,1];return c;},{closeU:true});return b.out();});
 M.part('Lashes','Hair',()=>{const b=new Bag();for(const sg of[-1,1]){const line=(up,e0,e1)=>t=>{const x=lerp(e0,min(e1,23.9),t),u=eu(x),q=max(0,1-u*u),v=(up?2.2*q**.65:-2.6*q**.8)-TILT*(x-EY[0]),r=EY[2]-v;const h=ray(x,min(r,max(r,EY[2]-4)));return P(sg*x,h-.35,r-(up?.25:-.15));};
  b.tube(line(1,8,23.9),t=>k*(.36+.86*sin(PI*min(1,t*.95+.05))**.7*(t>.85?1-(t-.85)*4:1)),10,40,()=>H('#2c1810'),{up:[0,-1,0],flat:.6});b.tube(line(0,9.8,21.4),t=>k*(.08+.16*sin(PI*t)),8,30,()=>H('#7a4c36'),{up:[0,-1,0]});}return b.out();});
 if(SMILE)M.part('Teeth','Shell',()=>clay((x,s,r)=>{const f=689.4+.05*x*x,c=[3.6,7,10,12.6],a=abs(x);let g=.35*gs(a,.35);for(const q of c)g+=.35*gs(a-q,.35);return smax(smax(abs(s-f-1.2)-1.2+g*.45,r-217,.8),max(204-r,a-13.6),.6);},[-16,684,202],[16,703,219],.3*Q,(x,s,r)=>mx(H('#f4f0ea'),H('#a88f86'),.6*sstep(8,13,abs(x))+.3*sstep(208.6,207,r))));
 M.part('Beard','Hair',()=>{const b=new Bag();shortHair(b);return b.out();});
 M.part('HairCap','Hair',()=>clay(hairG,[-46,676,112],[46,782,192],1*Q,(x,s,r)=>mx(C.hairD,C.hair,.35+.4*noise(x*.3,s*.3,r*.3))));
 M.part('Curls','Hair',()=>{const b=new Bag();locks(b);return b.out();});
}
