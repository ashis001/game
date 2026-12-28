import {cavity,V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,spline,mesh,push,grad,Bag,sdPoly,join,warp,paint,hand,frame,mirrorX} from './kit.mjs';
import {loft,limb} from './body.mjs';
import {k,P,W,mx,TAU,gs,clay,at,tab,C,H} from './man_base.mjs';
import {neckG} from './man_head.mjs';
const {abs,sin,cos,exp,hypot,min,max,sqrt,PI}=Math;
const mir2=m=>{const o=mirrorX(m),n=m.c.length;o.c=new Float32Array(n*2);o.c.set(m.c);o.c.set(m.c,n);return o;};
const poly=p=>(x,r)=>sdPoly(p,x,r);
const seg=(ax,ar,bx,br)=>(x,r)=>{const dx=bx-ax,dr=br-ar,t=clamp(((x-ax)*dx+(r-ar)*dr)/(dx*dx+dr*dr));return hypot(x-ax-dx*t,r-ar-dr*t);};
const polyline=p=>{const S=p.slice(1).map((q,i)=>seg(...p[i],...q));return(x,r)=>min(...S.map(f=>f(x,r)));};
const polyL=(...L)=>{const S=L.map(polyline);return(x,r)=>min(...S.map(f=>f(x,r)));};
// ---------------- ARMS: middle line of a sleeve and distance along it
export const ARM=[[72,755,280],[80,756,292],[88,756,307],[99,756,325],[111.5,754,346],[124,751,364],[137,748.5,381.5],[151,745,399],[165.6,742.5,416],[174.5,741,428]];
const armS=spline(ARM),armN=90,armT=[...Array(armN+1).keys()].map(i=>armS(i/armN)),armR=tab([[0,25],[.12,26],[.3,24.6],[.45,22.4],[.56,23],[.75,21.8],[.9,20.2],[1,20]]);
export const armAt=(x,s,r)=>{let b=1e9,bi=0,bt=0;for(let i=0;i<armN;i++){const a=armT[i],c=armT[i+1],d=V.sub(c,a),p=V.sub([x,s,r],a),t=clamp(V.dot(p,d)/V.dot(d,d)),q=V.len(V.sub(p,V.mul(d,t)));if(q<b){b=q;bi=i;bt=t;}}const v=(bi+bt)/armN,c=V.mix(armT[bi],armT[bi+1],bt),d=V.norm(V.sub(armT[bi+1],armT[bi]));return{d:b,v,q:V.sub([x,s,r],c),dir:d};};
const Aout=d=>V.norm([-d[2],0,d[0]]); // across the arm, in the plane of the front view (points up and outwards)
const sleeveD=(x,s,r,o)=>{const{d,v,q,dir}=o,u=Aout(dir),a=V.dot(q,u)*(u[0]<0?-1:1),b=q[1];let R=armR(v);const e=hypot(a,b*.93,V.dot(q,dir))-R;let f=0;
 // folds: pulled from the elbow bend and from the armpit
 const el=gs(v-.5,.17),an=Math.atan2(b,a);
 f+=1.0*el*sin(v*62+an*1.5+1.4*sin(an*2))*sstep(-1,.7,cos(an-2.7)+.25);f+=.75*gs(v-.2,.13)*sin(v*46-an*2.1)*sstep(-.6,.8,-cos(an));f+=.4*gs(v-.8,.17)*sin(v*40+an*1.6+1);f+=.8*noise(x*.05,s*.05,r*.05);
 return e-f*.9;};
// ---------------- JACKET
const body=loft([[222,0,24,716,757,2],[230,0,32,708,764,2],[238,0,46,703,771,2],[247,0,69,699,777,2.1],[256,0,86,696,781,2.2],[268,0,87,690,786,2.3],[284,0,84,685,789,2.4],[300,0,81,680,790,2.4],[320,0,78,676,790,2.4],[340,0,75.6,673,789,2.4],[372,0,73,670.5,787,2.4],[396,0,74.5,669.5,784,2.4],[416,0,78,668,783,2.4],[440,0,82,667,786,2.4],[465,0,86,667,789.5,2.4],[498,0,88.5,668,791,2.4]]);
const edge=tab([[222,25.5],[379,26],[400,27.6],[433,31.2],[448,34],[471,39.5],[482,44],[489,50],[493,58],[495.5,70]]); // front edge
const lapel=poly([[25,248],[43.4,261],[55.6,266.4],[55.8,283],[49.6,313],[38.5,348],[26.4,380],[24,380]]),collarP=poly([[22,222],[27,226.5],[36.5,236],[52.6,255.6],[43.6,261],[25,248]]),gorge=seg(24,248,43.6,261.4);
const hem=(x,s)=>{const f=sstep(735,715,s);return lerp(lerp(492,479.5,sstep(0,84,x)**1.4),lerp(496,479.5,sstep(56,86,x)),f);};
const seamA=(x,s,r)=>x-tab([[250,92],[262,88.5],[285,82],[310,77.5],[336,75.5]])(r);  // arm hole
const pocket=poly([[55.5,416.5],[78.5,412.5],[80,427.5],[78,429.5],[57.5,433.5],[55.8,432]]),chest=poly([[49,309.6],[73.5,304.4],[74.3,310.6],[50,316.6]]);
const outer=(x0,s,r,o)=>{const x=abs(x0),fr=sstep(740,725,s),bk=sstep(738,752,s);let d=body(x,s,r);
 if(abs(d)<9){let f=0;
  f+=1.5*gs(r-(372-.32*(x-20)),7)*sstep(18,40,x)*sstep(84,60,x)*fr*0+.9*sin((r+.55*x)*.21+1)*gs(r-378,26)*sstep(22,50,x)*fr;             // pull at the waist button
  f+=1.7*sin((r-.75*x)*.16+.6)*gs(r-398,26)*bk*sstep(80,30,x)+1.2*sin((r+.9*x)*.13)*gs(r-318,24)*bk*sstep(6,26,x)*sstep(76,54,x);             // back folds
  f+=1.3*sin((x-.42*r)*.42)*gs(r-330,24)*sstep(46,72,x);                                                                                          // under the arm
  f+=1.1*noise(x0*.035,s*.035,r*.03);d-=f*.75;
  d+=.75*gs(x-59+.03*(r-345),.8)*sstep(338,350,r)*sstep(417,408,r)*fr;                                                                            // dart
  d+=1.1*gs(x0,.85)*bk*sstep(240,246,r);                                                                                                           // middle seam of the back
  d+=.8*gs(x-lerp(72,55,sstep(300,372,r))-(r>372?(r-372)*.05:0),.8)*bk*sstep(285,300,r);                                                         // side seams of the back
  d-=1.6*gs(r-260,9)*gs(x-84,14);}                                                                                                                    // shoulder pad
 return d;};
const jacketShell=(x0,s,r)=>{const x=abs(x0),o=armAt(x,s,r),b=outer(x0,s,r,o),fr=s<740;let sl=smax(sleeveD(x,s,r,o),o.v>.96?V.dot(V.sub([x,s,r],armT[armN]),V.norm(V.sub(armT[armN],armT[armN-3]))):-99,1.2);
 let d=smin(b,sl,lerp(9,3.5,sstep(262,300,r)));if(abs(seamA(x,s,r))<5&&r<338)d+=1.0*gs(seamA(x,s,r),1.0)*sstep(252,258,r)*sstep(340,330,r);
 // hollow: body and sleeve ends
 d=smax(d,-smax(b+2.6,262-r,1),1);d=smax(d,-(max(hypot(o.q[0],o.q[1],o.q[2])-armR(o.v)+2.6,.93-o.v)),.8);
 let hole=max(x-edge(r)+(r>400?0:0),s-735);d=smax(d,-hole,1.4);                       // open front
 d=smax(d,r-hem(x,s),1.6);d=smax(d,-max(max(abs(x0-.6)-lerp(.5,3.6,sstep(446,494,r)),446-r),750-s),.8);  // hem and vent
 if(fr){const dl=smax(b-2.6,max(lapel(x,r),edge(r)-x-.3),1.1);let lp=smax(dl,-(b+1),.5);lp+=.9*gs(gorge(x,r),.8);const dc=smax(b-3.2,max(collarP(x,r),s-741),1.1);d=smin(d,min(lp,smax(dc,-(b+1),.5)),.35);
  if(x0>0){d=smin(d,smax(b-.9,chest(x0,r),.7),.3);d+=.5*gs(seg(41,275,49,272)(x0,r),.6);}                                                                                    // breast pocket, button hole of the lapel
  }
 if(r>405&&r<438&&s<745&&x>50)d=smin(d,smax(b-2.1+.6*gs(pocket(x,r)+1.8,.6),pocket(x,r),1.1),.3);
 if(r<250&&s>710){const cb=lerp(243,239,sstep(6,34,x)),t=(r-(222.6+.006*x*x))/(cb-222.6);d=smin(d,smax(smax(b-3.2,smax(max(r-cb,x-39),720-s,3),1.6),-(b+.8),.5),.4);}
 return d;};
const topJ=tab([[706,234],[722,231],[735,226.5],[756,221.6]]);
export const jacketG=(x,s,r)=>{const top=lerp(236,221.6,sstep(708,748,s));return smax(smax(jacketShell(x,s,r),topJ(s)-r,1),-smax(max(collarForm(x,s,r)+.4,r-262),-99,1),.8);};
const collarForm=loft([[205,0,25.4,707.5,756],[222,0,26.2,706.5,757],[232,0,27.8,704,759],[242,0,31,701,763],[254,0,38,696,768],[268,0,50,690.5,772],[282,0,62,687,776]]);
const JF=polyL([[124,357],[133,352],[144,356]],[[110,338],[122,333],[131,333]],[[112,314],[124,308],[131,307]],[[95,303],[106,300],[114,303]],[[130,366],[140,364],[150,369]]),JB=polyL([[107,305],[119,310],[126,314]],[[100,334],[112,340],[122,335]],[[131,368],[134,357],[135,349]],[[46,385],[33,397],[12,403],[0,404]],[[60,398],[44,412],[26,420],[8,430]],[[18,316],[28,328],[38,336]]);
const suitCol=(x0,s,r)=>{const x=abs(x0),n=noise(x0*.07,s*.07,r*.07),w=.5+.5*sin((x0*.6+r)*5)*sin((s*.7-r)*5);let c=mx(C.suit,C.suitL,.18+.3*n+.08*w);const o=armAt(x,s,r),b=body(x,s,r);
 if(s<742&&r<384&&r>222&&b>.9&&(lapel(x,r)<1||collarP(x,r)<1))c=mx(c,C.suitL,.35);
 if(s<742){c=mx(c,C.suitD,.7*gs(lapel(x,r)-.6,.7)*sstep(258,264,r)*(b>-3?1:0)+.8*gs(gorge(x,r),.7));if(x>50&&r>400&&r<440)c=mx(c,C.suitD,.8*gs(pocket(x,r)-.3,.8));if(x0>0)c=mx(c,C.suitD,.8*gs(chest(x0,r)-.2,.7)+.8*gs(seg(41,275,49,272)(x0,r),.6));
  if(x0>0)c=mx(c,C.suitD,.95*gs(seg(33,384.4,39,384)(x0,r),.8)+.95*gs(seg(37,422.4,43.5,422)(x0,r),.8));c=mx(c,C.suitD,.6*gs(x-59+.03*(r-345),.8)*sstep(338,350,r)*sstep(417,408,r));}
 if(s>745)c=mx(c,C.suitD,.75*gs(x0,.8)*sstep(240,246,r)+.55*gs(x-lerp(72,55,sstep(300,372,r))-(r>372?(r-372)*.05:0),.8)*sstep(285,300,r));
 if(r<338&&r>252&&x>60)c=mx(c,C.suitD,.75*gs(seamA(x,s,r),.9));c=mx(c,C.suitD,.35*gs(r-hem(x,s),1.6)*(o.d>30?1:0));
 if(b<-1.8&&x<84&&o.v<.05||(o.v>.9&&o.d<armR(o.v)-1.8))c=mx(c,H('#1b1a20'),.75);else c=mx(c,C.suitD,.8*sstep(.86,.45,cavity(W(jacketG),P(x0,s,r),.012)));const JS=s<740?JF:JB;c=mx(c,C.suitD,.8*gs(JS(x,r),1.8));return c;};
// ---------------- SHIRT
const shirtB=(x,s,r)=>{const x1=abs(x);let d=body(x1,s,r)+6;const cf=collarForm(x1,s,r)+2.2;d=r<250?cf:r<282?lerp(cf,d,sstep(250,282,r)):d;return d;};
const vee=tab([[205,60],[226,25],[238,17],[250,10.8],[262,7],[273.5,0],[278,-6]]);
export const shirtG=(x0,s,r)=>{const x=abs(x0);let d=shirtB(x0,s,r);if(abs(d)<5&&s<735){let f=1.3*sin((r-.8*x)*.2+.7)*gs(r-325,40)*sstep(4,16,x)+1.5*sin((r-.55*x)*.24)*gs(r-408,22)*sstep(4,14,x)+.8*noise(x0*.07,s*.05,r*.06);d-=.7*f;
  d-=.9*sstep(5.4,4.6,abs(x0-.6))*sstep(270,276,r)+0;d+=.4*gs(abs(x0-.6)-3.6,.35)*sstep(270,276,r);}
 d=smax(d,-max(x-vee(r),s-730),.8);d=smax(d,lerp(243,222,clamp((s-704)/49))-r,1)+2*sstep(424,435,r);return smax(d,r-438,1);};
const leaf=poly([[30,205],[25,227],[17.6,238],[10.6,250],[26.8,267.5],[36,250],[40,205]]);
export const collarG=(x0,s,r)=>{const x=abs(x0),b=collarForm(x,s,r),w=sstep(716,732,s),top=lerp(240,218.6,clamp((s-704)/49)),t=abs(b-.4)-1.0;
 const d=smax(lerp(leaf(x,r),r-lerp(252,236,sstep(728,752,s)),w),(top-r)*.9,1.2);
 return smax(t,d,.8)+.45*gs(leaf(x,r)+2,.4)*(b>.6?1:0)*(1-w);};
const shirtCol=(x0,s,r)=>{const n=noise(x0*.06,s*.06,r*.05);let c=mx(C.shirt,C.shirtD,.12+.28*max(0,-n));const x=abs(x0);if(s<733){c=mx(c,C.shirtD,.5*gs(abs(x0-.6)-3.9,.45)*sstep(270,276,r)+.4*sstep(-.3,1,sin((r-.8*x)*.2+3.8))*gs(r-325,40)*sstep(4,16,x)+.45*sstep(-.3,1,sin((r-.55*x)*.24+3.1))*gs(r-408,22)*sstep(4,14,x));c=mx(c,C.shirtD,.55*sstep(18,25,x)*sstep(262,280,r));}return c;};
// ---------------- TROUSERS
const pelvis=loft([[424,0,68,676,780,2.4],[446,0,71,677,781,2.4],[468,0,74,680,778,2.4],[490,0,75.5,684,772,2.4],[507,0,75.3,688.5,768.5,2.4],[512,0,69,692,765,2.2]]);
const lf=loft([[484,37.5,37,687,771,2.3],[513,39,36.8,691,768,2.3],[545,41,35,699,768,2.2],[577,43,32.6,708.5,768.5,2.15],[610,44,28.4,718.5,770.5,2.1],[650,45,24.6,729,776.5,2.1],[690,46,22.4,733,778,2.1],[712,46,21.8,733,777.5,2.1],[728,46,22,732,777.5,2.1]]);
const lean=(r,sg)=>sg>0?0:-20*sstep(490,650,r); // his right leg stands a little further forward, as in the side view
const legF=(x0,s0,r)=>{const sg=x0<0?-1:1,x=abs(x0),s=s0-lean(r,sg);let d=lf(x,s,r);if(abs(d)<8){const a=Math.atan2(s-740,x-44);let f=0;
  f+=2.5*sin((r-1.1*x)*.17)*gs(r-528,20)*sstep(735,705,s)*sstep(70,30,x);f+=2.3*sin((r+.8*x)*.2+1)*gs(r-528,22)*sstep(740,765,s)*sstep(72,20,x);
  f+=1.8*sin(r*.24+(s-740)*.12+sg)*gs(r-600,26)*sstep(740,765,s);f+=1.4*sin(r*.26-(s-740)*.1+sg*2)*gs(r-694,20)+1.2*sin(r*.3+a*2)*gs(r-716,9);f+=1.1*noise(x0*.05,s*.05,r*.03);d-=.72*f;
  d-=1.0*gs(x-45.5,1.7)*sstep(724,712,s-(r-600)*.12)*sstep(500,540,r)*1+.8*gs(x-46,1.8)*sstep(764,770,s)*sstep(560,600,r);d+=.7*gs(s-742-(r-600)*.05,.6)*(x>44?1:.7);}return d;};
export const trouG=(x0,s,r)=>{const x=abs(x0);let p=pelvis(x,s,r),l=legF(x0,s,r);if(abs(p)<8){p-=1.0*sin((r-.7*x)*.19+.5)*gs(r-496,16)*sstep(8,22,x)*.8;p+=.7*gs(polyline([[8,446],[8.6,486],[6,496],[0,500]])(x0,r),.55)*(s<720?1:0)+.8*gs(x0,.6)*(r>446?1:0);}
 let d=smin(p,l,9);d=smax(d,r-lerp(717.5,724,sstep(728,772,s-lean(r,x0<0?-1:1))),1.4);const sg=x0<0?-1:1;d=smax(d,-max(l+2.6,700-r),.8);return smax(d,437-r,1);};
const FS=polyL([[-39,512],[-22,504],[-8,499.5]],[[-37,541],[-22,530],[-7,518]],[[-34,467],[-24,473],[-14,476]],[[40,510],[23,505],[9,501]],[[31,535],[19,523],[7,512]],[[34,466],[24,472],[15,475]],[[-20,524],[-12,515],[-5,510]]),BS=polyL([[-55,515],[-35,514],[-14,508.5]],[[-31,537],[-19,526],[-6,515]],[[55,514],[36,512],[14,507]],[[30,538],[17,525],[6,515]],[[-38,612],[-52,607],[-64,600]],[[38,612],[52,607],[64,600]],[[33,668],[46,674],[58,672]],[[-33,668],[-46,674],[-58,672]]);
const trouCol=(x0,s,r)=>{const x=abs(x0),n=noise(x0*.06,s*.06,r*.04),w=sin((x0*.6+r)*5)*sin((s*.7-r)*5);let c=mx(C.tr,C.trL,.15+.3*n+.05*w);if(s<720)c=mx(c,C.trD,.8*gs(polyline([[8,446],[8.6,486],[6,496],[0,500]])(x0,r),.6)*(r<503?1:0));c=mx(c,C.trD,.5*gs(s-lean(r,x0<0?-1:1)-742-(r-600)*.05,.7)*sstep(490,520,r));const st=s<735?FS:BS;c=mx(c,C.trD,.9*gs(st(x0,r),1.7));const e=(s<735?abs(x-47)*1.0:abs(x-42));c=mx(c,C.trD,.45*gs(e,.55)*sstep(515,530,r)*(s<735&&x>40||s>735?1:0));c=mx(c,C.trD,.75*sstep(.86,.45,cavity(W(trouG),P(x0,s,r),.012)));c=mx(c,C.trD,.4*sstep(720,727,r));return c;};
// ---------------- SHOES, in their own frame: x across, s length, r height, for ground 760
const shoe=loft([[686.5,0,5,748,757,2.2],[689.5,0,10.5,745,757.4,2.3],[695,0,15,742,757.6,2.4],[704,0,17.6,739,757.4,2.4],[714,0,18,733.5,756.8,2.3],[722,-.4,17,727,756,2.2],[731,-.8,15.4,719,755,2.1],[741,-.8,14.4,713,754.6,2.1],[756,-.4,14.2,711,754.8,2.1],[768,0,13.2,713,755,2.1],[775,0,11,720,754,2.1],[777.8,0,7,730,752,2]]);
const shoeL=(x,s,r)=>shoe(x,r,s);                                    // loft runs along the length of the shoe
const plan=loft([[686,0,6,-1,1,2],[690,0,12,-1,1,2],[697,0,17.4,-1,1,2],[708,0,19.8,-1,1,2],[718,0,19.2,-1,1,2],[732,0,16.2,-1,1,2],[748,0,15.2,-1,1,2],[766,0,15.4,-1,1,2],[775,0,12.6,-1,1,2],[779,0,7,-1,1,2]]);
const pl=(x,s)=>{const w=tab([[684.8,0],[686,6],[688.5,11.5],[692,15.2],[697,18],[706,20],[718,19.4],[732,16.4],[748,15.4],[766,15.4],[773,13.4],[777,9.6],[779.6,0]])(s);return max(abs(x)-w,685.4-s,s-779);};
const vamp=polyline([[716,731],[719,741],[724,746],[733,747.5],[744,746],[752,749],[759,755]]);
const shoeF=(x,s,r)=>{let d=shoeL(x,s,r);if(abs(d)<5){d+=.55*gs(vamp(s,r),.6)*(abs(x)>7?1:0)-.45*sstep(0,1,s-(702+.02*x*x))*0;d+=.5*gs(s-(703.5+.012*x*x),.6);d-=.6*exp(-((abs(x)/5.4)**6))*sstep(714,718,s)*sstep(737,733,s);d-=.5*sin(s*.8+x*.2)*gs(s-712,5)*.6;}
 const arch=2.4*gs(s-746,9),so=smax(smax(pl(x,s)-.6,r-759.8+arch*1.4,.8),753.6+(s<750?1.6*sstep(730,700,s):0)-r,.8),heel=smax(smax(pl(x,s)-.4,749.6-r,.6),max(r-760,752.5-s),.6);let q=smin(d,so,.3);q=min(q,heel);q+=.35*gs(r-756.6,.4)*(pl(x,s)>-3?1:0);return smax(q,-max(shoeL(x,s,r)+2.6,718-r,730-s),.6);};
const TO=sg=>(x0,s,r)=>{const a=.13*sg,x=x0-sg*46,y=s-lean(720,sg)-755,c=cos(a),n=sin(a);return[(x*c+y*n)*sg,755-x*n+y*c,r];}; // turn the toes outwards
const FROM=sg=>(x,s,r)=>{const a=.13*sg,X=x*sg,Y=s-755,c=cos(a),n=sin(a);return[X*c-Y*n+sg*46,X*n+Y*c+755+lean(720,sg),r];};
export const shoeG=sg=>(x0,s,r)=>shoeF(...TO(sg)(x0,s,r));
const shoeCol=(x,s,r)=>{const n=noise(x*.1,s*.1,r*.1);let c=mx(C.shoe,C.shoeL,.22+.3*n+.35*gs(s-694,7)*sstep(752,742,r));c=mx(c,C.shoeD,.8*gs(vamp(s,r),.6)*(abs(x)>7?1:0)+.7*gs(s-(703.5+.012*x*x),.6));if(r>753.4&&pl(x,s)>-3||r>756)c=mx(C.shoeD,C.shoe,.35);return c;};
// ---------------- HANDS
const HO=[186.5,738,436.5],HX=V.norm([.405,-.10,.90]),HY=V.norm(V.sub([.87,-.12,-.47],V.mul(HX,V.dot([.87,-.12,-.47],HX)))),HZ0=V.cross(HX,HY),HZ=HZ0[1]<0?HZ0:V.mul(HZ0,-1),HS=15.2;
const hd=hand({curl:[[.1,.14,.12],[.14,.18,.14],[.2,.22,.18],[.26,.26,.2]],spread:.175,thick:.97,lens:.88,wrist:[-1.5,-.12,-.02],thumb:[[.2,.72,.3],[.7,1.4,.48],[1.15,1.85,.5],[1.62,2.14,.46]]});
export const handW=(m)=>warp(m,(x,y,z)=>P(...at(HO,[HX,x*HS],[HY,y*HS*1.07],[HZ,z*HS])));
const handCol=(x,y,z)=>{const n=noise(x*2,y*2,z*2);let c=mx(C.skin,C.skinL,.25+.25*n);const pal=sstep(-.05,.3,z);c=mx(c,H('#c98f6c'),.45*pal);
 const cr=(p)=>exp(-((polyline(p)(x,y)/.055)**2));if(z>.1&&x<2)c=mx(c,C.skinD,.6*max(cr([[.25,.05],[.7,.28],[1.15,.62],[1.35,.98]]),cr([[.75,-.95],[1.05,-.5],[1.12,.05],[1.28,.6]]),cr([[1.3,-.95],[1.45,-.45],[1.6,.1],[1.72,.45]])));
 c=mx(c,C.blush,.3*sstep(3.2,4,x)+.2*gs(x-1.8,.3));hd.tips.forEach(t=>{const d=V.sub([x,y,z],t.p);if(V.len(d)<.4&&V.dot(d,t.n)>.12&&V.dot(d,t.d)>-.22)c=mx(c,H('#dcb096'),.8);});return c;};
const hf=(x,y,z)=>{let d=hd.f(x,y,z);const cr=p=>exp(-((polyline(p)(x,y)/.05)**2));if(abs(d)<.3&&z>.1&&x<2)d+=.022*max(cr([[.25,.05],[.7,.28],[1.15,.62],[1.35,.98]]),cr([[.75,-.95],[1.05,-.5],[1.12,.05],[1.28,.6]]),cr([[1.3,-.95],[1.45,-.45],[1.6,.1],[1.72,.45]]));return d;};
const button=(b,p,n,r,col)=>{const u=V.norm(V.cross(n,[0,0,1])),w=V.cross(n,u);b.grid(28,12,(a,v)=>{const pr=[[.03,.5],[.5,.5],[.62,.62],[.86,.9],[1,.55],[1,-.4],[.03,-.4]],q=v*6,i=min(5,Math.floor(q)),t=q-i,R=lerp(pr[i][0],pr[i+1][0],t)*r,h=lerp(pr[i][1],pr[i+1][1],t)*r*.42;return V.add(p,V.add(V.mul(u,cos(a*TAU)*R),V.add(V.mul(w,sin(a*TAU)*R),V.mul(n,h))));},(a,v,q)=>{const d=V.sub(q,p),x=V.dot(d,u)/r,y=V.dot(d,w)/r;return hypot(abs(x)-.22,abs(y)-.22)<.13&&V.dot(d,n)>0?mx(col,[0,0,0],.8):col;},{closeU:true,capV:true});};
const hit=(g,o,d)=>{let t=0;for(let i=0;i<300;i++){const v=g(...at(o,[d,t]));if(v<.02)break;t+=max(v*.6,.02);if(t>300)break;}return at(o,[d,t]);};
const put=(b,g,o,d,r,col)=>{const p=hit(g,o,d),n=grad(W(g),...P(...p),.0012);button(b,V.add(P(...p),V.mul(n,.0002)),n,r*k,col);};
export function suit(M,Q){
 M.part('Shirt','Cloth',()=>clay(shirtG,[-90,662,214],[90,796,450],1.05*Q,shirtCol,true));
 M.part('ShirtCollar','Cloth',()=>clay(collarG,[-44,684,212],[44,770,272],.42*Q,(x,s,r)=>mx(C.shirt,C.shirtD,.08+.55*gs(leaf(abs(x),r)+2,.45)*(1-sstep(716,732,s))+(collarForm(abs(x),s,r)<-.2?.3:0)),true));
 M.part('Cuffs','Cloth',()=>mir2(clay((x,s,r)=>{const o=armAt(x,s,r),e=armT[armN],d=V.norm(V.sub(e,armT[armN-3])),h=V.dot(V.sub([x,s,r],e),d),q=V.sub(V.sub([x,s,r],e),V.mul(d,h)),R=hypot(...q);return smax(smax(abs(R-16.6)-1.3,h-4.6,1),-h-12,.6);},[150,716,400],[202,766,452],.6*Q,()=>mx(C.shirt,C.shirtD,.12))));
 M.part('Jacket','Cloth',()=>clay(jacketG,[-206,656,214],[206,800,502],.86*Q,suitCol,true));
 M.part('Trousers','Cloth',()=>clay(trouG,[-86,664,428],[86,790,730],.95*Q,trouCol,true));
 M.part('Belt','Leather',()=>clay((x0,s,r)=>{const d=pelvis(abs(x0),s,r);let q=smax(abs(d-1.4)-1.3,abs(r-440)-7.2,.9);q+=.3*gs(abs(r-440)-5.6,.4);for(const h of[19,26,33])q+=.8*exp(-(((x0-h+44)/1)**2+((r-440)/1)**2))*(s<700?1:0);return q;},[-86,666,430],[86,790,450],.62*Q,(x0,s,r)=>{let c=mx(C.belt,C.beltD,.25+.3*noise(x0*.1,s*.1,r*.3));c=mx(c,C.beltD,.6*gs(abs(r-440)-5.6,.6));c=mx(c,H('#6a5146'),.25*gs(r-437,2));return c;},true));
 M.part('BeltLoops','Cloth',()=>clay((x0,s,r)=>{const d=pelvis(abs(x0),s,r),u=min(abs(abs(x0)-40),abs(x0-18.5),s>740?abs(x0):99);return smax(smax(abs(d-3)-1.1,u-2.4,.8),abs(r-440)-8.6,.8);},[-86,664,428],[86,792,452],.75*Q,(x,s,r)=>x>16&&x<21&&s<700?C.belt:C.tr,true));
 M.part('Buckle','Metal',()=>{const b=new Bag(),f=(x,r)=>hit((a,c,e)=>pelvis(abs(a),c,e)-2.7,[x,600,r],[0,1,0]),fr=[[-11.5,432.5],[8,432.5],[8,447.5],[-11.5,447.5]];const path=t=>{const q=((t%1)+1)%1*4,i=Math.floor(q),a=fr[i],c=fr[(i+1)%4],e=sstep(0,1,q-i),x=lerp(a[0],c[0],q-i),r=lerp(a[1],c[1],q-i),p=f(x,r);return P(x,p[1]-1,r);};b.tube(path,()=>1.35*k,12,120,()=>C.steel,{loop:true,up:[0,1,0],flat:.8});b.tube(t=>{const x=lerp(-11,6.6,t),p=f(x,440);return P(x,p[1]-1.3-.8*sin(t*PI),440);},()=>.85*k,10,24,()=>C.steel);return b.out();});
 M.part('Buttons','Shell',()=>{const b=new Bag();for(const r of[283,312,347,379,412])put(b,shirtG,[.6,600,r],[0,1,0],2.0,H('#d9d5d2'));for(const[x,r]of[[-33.4,384.6],[-38,423]])put(b,jacketG,[x,600,r],[0,1,0],2.9,H('#19181c'));
  for(const sg of[-1,1])for(let i=0;i<4;i++){const v=.845+.036*i,c=armS(v),d=V.norm(V.sub(armS(v+.01),armS(v-.01))),u=Aout(d),w=V.norm(V.add(V.mul(u,u[0]<0?-.75:.75),[0,.66,0]));const o=at(c,[w,40]);put(b,(x,s,r)=>jacketG(sg*x,s,r),o,V.mul(w,-1),1.8,H('#151418'));if(sg<0){const n0=b.p.length;}}
  return b.out();});
 M.part('Shoes','Leather',()=>join([-1,1].map(sg=>{const m=clay(shoeF,[-24,680,706],[24,784,763],.62*Q,shoeCol,true);return warp(m,(X,Y,Z)=>P(...FROM(sg)(X/k,733+Y/k,760-Z/k)));})));
 M.part('Laces','Cloth',()=>{const b=new Bag();for(const sg of[-1,1]){const T=(x,s,h)=>{const p=hit(shoeF,[x,s-14,s<728?700:695],V.norm([0,14,s<728?732-700+2:34]));return P(...FROM(sg)(p[0],p[1]-h*.6,p[2]-h));};for(let i=0;i<5;i++){const s=718+i*3.6;for(const f of[-1,1])b.tube(t=>T(lerp(-5,5,t),s+f*1.5*(t-.5)*2,.35+(f>0?.5:0)+.5*sin(t*PI)),()=>.75*k,8,14,()=>H('#1d1613'));}
  for(const f of[-1,1])b.tube(t=>{const a=t*PI;return T(f*(1+6*sin(a)*(.6+.4*t)),733-3.4*(1-cos(a))*.8+1,1.6);},()=>.7*k,8,26,()=>H('#1d1613'));}return b.out();});
 M.part('Socks','Cloth',()=>clay((x0,s,r)=>{const sg=x0<0?-1:1;return smax(hypot(abs(x0)-46,(s-lean(720,sg)-755)*.86)-13.5,abs(r-722)-14,2);},[-66,710,704],[66,780,740],1.1*Q,()=>H('#1c1b20')));
 M.part('Hands','Skin',()=>{const m=handW(paint(mesh(hf,[-2.45,-2.1,-1.6],[4.9,3.3,1.9],.05*Q,true),handCol));return mir2(m);});
}
