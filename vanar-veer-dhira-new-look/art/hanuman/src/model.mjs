// Hanuman ji's ornaments and cloths, shaped on his own body. node model.mjs <out folder> <clay.mjs written by vanara.py>
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,spline,mesh,grad,push,Bag,hex,sdPoly,lathe,ribbon,paint,warp,frame,axes,join,plate as plate0,sheet,cavity,settle,Model,both,mirrorX} from '../../kit/sculpt.mjs';
const OUT=process.argv[2],{J,body}=await import(process.argv[3]),M=new Model(OUT),TAU=2*Math.PI,{sin,cos,PI,abs,hypot,max,min,atan2,sqrt}=Math;
const mx=(a,b,t)=>V.mix(a,b,clamp(t)),C={gold:hex('#c79a4e'),goldD:hex('#4a2f12'),goldL:hex('#e6c57c'),ruby:hex('#a30d16'),rubyD:hex('#4a0408'),crim:hex('#c94a12'),crimD:hex('#74200a'),crimL:hex('#e8762c'),blue:hex('#a5141a'),blueD:hex('#4e070d'),blueL:hex('#cc3a30'),thread:hex('#dcaa48'),threadD:hex('#96691f'),bronze:hex('#c9983f'),bronzeD:hex('#4a2f12'),wood:hex('#4b2a16'),pearl:hex('#e9dcc2')};
const G=(k=1,l=0)=>mx(mx(C.goldD,C.gold,k),C.goldL,l); // k: 0 in grooves, 1 open; l: worn bright edges
const gold=()=>C.gold,noX=(p)=>p;
const plate=(p,o)=>plate0(p,{top:.008,...o});
// ---- places on the body
const noTail=(x,y,z)=>max(body(x,y,z),y>.155?(y-.155)*3-.02:-9);
const HC=[0,J.spine[6][1]-.012,0]; // axis of the head
const skullR=(a,z)=>{let r=.24;for(let i=0;i<40;i++){const d=body(HC[0]+cos(a)*r,HC[1]+sin(a)*r,z);if(d<.0008)break;r-=d*.8;}return r;};
// walk over the skin from the neck outwards: gives the lie of collar and cape
const NC=[0,J.neck[0][1]+.004,J.neck[0][2]+.045],DS=.006,NW=64,NA=180;
// starts just under the chin in front (it hangs 2 cm above the chest) and higher at the nape
const walk=(off,front=.35)=>{const T=[];for(let i=0;i<NA;i++){const a=i/NA*TAU,o=[cos(a),sin(a),0];let p=[NC[0]+o[0]*.13,NC[1]+o[1]*.13,NC[2]+.010-.012*sstep(.25,-.5,o[1])+.022*sstep(.1,.9,o[1])];for(let k=0;k<30;k++){const d=body(...p)-off;if(abs(d)<4e-4)break;const n=grad(body,...p,.01);p=V.add(p,V.mul(n,-d*.8));}const row=[p];let dir=[o[0],o[1],-.45];for(let k=1;k<=NW;k++){const n=grad(body,...p,.014);let t=V.sub(dir,V.mul(n,V.dot(dir,n)));t=V.norm(t);p=push(body,V.add(p,V.mul(t,DS)),off);dir=V.norm([o[0],o[1],-.45-.02*k*(sin(a)<0?front:.2)]);row.push(p);}T.push(row);}
  for(let r=0;r<6;r++)for(let k=0;k<=NW;k++){const q=T.map(x=>x[k]);for(let i=0;i<NA;i++)T[i][k]=V.mul(V.add(V.add(q[(i+1)%NA],q[(i+NA-1)%NA]),V.mul(q[i],2)),.25);}
  return(a,s)=>{const u=((a/TAU)%1+1)%1*NA,i=Math.floor(u)%NA,f=u-Math.floor(u),v=clamp(s/DS,0,NW-.001),k=Math.floor(v),g=v-k,A=T[i],B=T[(i+1)%NA];return V.mix(V.mix(A[k],A[k+1],g),V.mix(B[k],B[k+1],g),f);};};
// ---- relief helpers: height and brightness of common ornaments
const bead=(x,p)=>{const u=((x/p)%1+1)%1-.5;return sqrt(max(0,1-(u*2.15)**2));}; // row of beads
const petal=(u,v)=>{const w=.5*Math.pow(max(0,sin(PI*min(1,v*.86+.14))),.75)*(1-.25*v),e=w-abs(u-.5);return[e,abs(u-.5)];}; // one lotus petal in a unit cell, tip at v=1. e>0 inside
function surfaceRing(bag,at,nu,nv,s0,s1,h,col,th=.004){ // ornament lying on skin: at(a,s) place, h(a,s,t) raise, t 0..1 across
  const E=1.5e-3,P=(u,t)=>{const a=u*TAU,lo=s0(a),hi=s1(a);return at(a,lo+(hi-lo)*t);};
  const row=[],n=(u,t)=>{const a=V.sub(P(u+E,t),P(u-E,t)),b=V.sub(P(u,min(1,t+.02)),P(u,max(0,t-.02)));return V.norm(V.cross(a,b));};
  return bag.grid(nu,nv*2,(u,v)=>{const k=v*2,top=k<=1,t=top?k:2-k,p=P(u,t),N=n(u,t),out=V.dot(N,V.sub(p,[0,NC[1],p[2]-.12]))<0?V.mul(N,-1):N;return V.add(p,V.mul(out,top?th+h(u*TAU,t):0));},(u,v)=>col(u*TAU,v*2<=1?v*2:2-v*2),{closeU:true});}
const gems=new Bag(),orn=new Bag();
const gem=(c,n,up,rx,ry,h=.5,b=gems,col=C.ruby)=>{const[X,Y,Z]=axes(n,up);b.grid(22,12,(u,v)=>{const a=u*TAU,t=v*PI/2,sq=1/Math.pow(Math.pow(abs(cos(a)),2.4)+Math.pow(abs(sin(a)),2.4),1/2.4);return V.add(c,V.add(V.add(V.mul(X,cos(a)*sq*rx*cos(t*.98)),V.mul(Y,sin(a)*sq*ry*cos(t*.98))),V.mul(Z,sin(t)*min(rx,ry)*h)));},(u,v)=>mx(col,V.add(V.mul(col,1.6),[.03,.01,.01]),sstep(.2,1,v)*.7),{closeU:true});}; // cushion-cut stone
const setting=(b,c,n,up,rx,ry,w=.0028)=>{const[X,Y,Z]=axes(n,up);b.tube(t=>{const a=t*TAU,sq=1/Math.pow(Math.pow(abs(cos(a)),2.4)+Math.pow(abs(sin(a)),2.4),1/2.4);return V.add(c,V.add(V.mul(X,cos(a)*sq*(rx+w*.5)),V.mul(Y,sin(a)*sq*(ry+w*.5))));},()=>w,10,64,(u,v)=>G(.75,.5*bead(v*46,1)),{loop:true,mod:(u,v)=>1+.25*bead(v*46,1)});}; // beaded rim round a stone
const ball=(b,c,r,col=G(1,.3))=>b.grid(12,8,(u,v)=>V.add(c,[sin(v*PI)*cos(u*TAU)*r,sin(v*PI)*sin(u*TAU)*r,cos(v*PI)*r]),()=>col,{closeU:true});
// ================= CROWN =================
const TZ=J.EYE[2],BZ=TZ+.074,lean=.20; // band height at the front, the back sits lower
const bz=a=>BZ-.030*sstep(-.6,1,sin(a)),crownR=(()=>{const T=[];for(let i=0;i<96;i++){const q=i/96*TAU,w=a=>skullR(a,bz(a)+.012);T.push(min(w(q),w(PI-q))+.0125);};const S=T.map((v,i)=>{let s=0;for(let k=-9;k<=9;k++)s+=T[(i+k+96)%96];return s/19;});const mxr=S.map((v,i)=>max(v,T[i]*.5+v*.5));return a=>{const u=((a/TAU)%1+1)%1*96,i=Math.floor(u);return lerp(mxr[i%96],mxr[(i+1)%96],u-i);};})();
const onCrown=(a,y,out)=>{const r=crownR(a)+out+.10*y*(1-.0)*.35;return[HC[0]+cos(a)*r,HC[1]+sin(a)*r,bz(a)+y];}; // y: height above the band's foot
const wrapCrown=(a0,y0,tilt=0)=>(x,y,z)=>onCrown(a0+x/(crownR(a0)+.004),y0+y,z+tilt*y);
// mukut: a carved band, three narrowing tiers of upright lotus petals and a small kalash on top; one great leaf in front, two at the sides
const RP=spline([[0,1,0],[.036,1.0,0],[.050,1.0,0],[.090,.93,0],[.130,.785,0],[.168,.575,0],[.198,.375,0],[.222,.20,0],[.236,.11,0]]),RT=[];for(let i=0;i<=200;i++){const q=RP(i/200);RT.push([q[0],q[1]]);}
const rp=y=>{let i=0;while(i<199&&RT[i+1][0]<y)i++;const[a,b]=[RT[i],RT[i+1]];return lerp(a[1],b[1],clamp((y-a[0])/(b[0]-a[0]+1e-9)));},round=(a,y)=>lerp(crownR(a),.118,sstep(.05,.16,y)),MS=J.ks.head;
const onM=(a,y,out)=>{const r=round(a,y)*rp(y)+out;return[HC[0]+cos(a)*r,HC[1]+sin(a)*r+.018*sstep(.03,.22,y),bz(a)*(1-sstep(.02,.2,y))+BZ*sstep(.02,.2,y)+y*1.02];};
const wrapM=(a0,y0,tilt=0)=>(x,y,z)=>{const yy=y0+y,r=round(a0,max(0,yy))*rp(yy);return onM(a0+x/max(r,.06),yy,z+tilt*max(0,y));};
const RIMS=[.004,.034,.092,.146,.188],tier=(a,y)=>{ // height of the relief and how bright it is
  for(const[i,q]of RIMS.entries()){const w=i<2?.0046:.0042,d=abs(y-q)/w;if(d<1){const b=bead(a*.115*(i<2?1:rp(q)),i<2?.0078:.0070);return[.0030+.0042*b*sqrt(1-d*d),.35+.65*b,.5*b];}}
  const T=[[.0086,.0294,46],[.039,.0875,22],[.097,.1415,18],[.151,.1835,14],[.193,.232,9]];for(const[lo,hi,n]of T)if(y>lo&&y<hi){const k=(y-lo)/(hi-lo),u=((a/TAU*n)%1+1)%1,[e,m]=petal(u,k),[e2]=petal((u+.5)%1,k*1.03);if(e>0){const v=Math.exp(-((m/.035)**2))*sstep(.95,.7,k),in2=e>.10&&e<.15?1:0;return[.0010+.0044*sstep(0,.16,e)-.0016*v-.0012*in2,.60+.40*sstep(0,.2,e)-.30*in2,.4*sstep(.12,.3,e)];}return e2>0?[.0004+.0016*sstep(0,.2,e2),.45+.3*sstep(0,.2,e2),0]:[-.0012,.30,0];}
  return[0,.4,0];};
M.part('Crown','Gold',()=>{const b=new Bag(),ms=[];
  b.grid(1100,300,(u,v)=>{const a=u*TAU,k=v<=.84?v/.84:(1-v)/.16,y=k*.236;return onM(a,y,v<=.84?.0045+tier(a,y)[0]:-.004);},(u,v)=>{const a=u*TAU,k=v<=.84?v/.84:(1-v)/.16,t=tier(a,k*.236);return G(t[1],t[2]);},{closeU:true});
  {const c=onM(0,.232,0),o=[HC[0],HC[1]+.018,c[2]];lathe(b,[[.020,-.004],[.024,.001],[.019,.006],[.012,.010],[.019,.018],[.023,.026],[.019,.034],[.010,.040],[.014,.045],[.008,.052],[.0035,.062],[.0008,.078]],o,(u,v)=>G(.6+.4*abs(cos(u*TAU*5)),.4*v),{nu:64,nv:100,mod:(u,v)=>1+.07*abs(cos(u*TAU*5))*sstep(.28,.36,v)*sstep(.62,.5,v)});}
  const leaf=(w,h)=>both([[0,h],[w*.07,h*.93],[w*.22,h*.80],[w*.42,h*.62],[w*.50,h*.42],[w*.46,h*.22],[w*.30,h*.06],[w*.10,-.004],[0,-.008]]);
  for(const[a,w,h,g]of[[-PI/2,.084,.150,.0098],[-PI/2-.74,.056,.084,.0066],[-PI/2+.74,.056,.084,.0066],[-PI/2-1.42,.046,.066,.0054],[-PI/2+1.42,.046,.066,.0054]]){const pl=leaf(w,h),cy=h*.38,f=wrapM(a,.012,.06),put=(x,y,z)=>f(x,y,z+.0075);
    ms.push(warp(paint(plate(pl,{th:.0040,rim:.0040,rimH:.0030,dome:.0030,domeW:w*.35,round:.0016,h:.0008,relief:(x,y,e)=>{const r=hypot(x,(y-cy)*.9),q=atan2(y-cy,x);if(e<.0055)return 0;if(r<w*.17)return -.0010;if(r<w*.30){const[pe]=petal(((q/TAU*10)%1+1)%1,(r-w*.17)/(w*.13));return pe>0?.0026*sstep(0,.2,pe):-.0008;}return .0022*max(0,cos(q*16+r*70))*sstep(.0055,.009,e);}}),(x,y,z)=>{const e=-sdPoly(pl,x,y);return e<.0048?G(.85,.6):G(.5+.5*sstep(.0034,.0070,z),.45*sstep(.0065,.0105,z));}),put));
    const c=put(0,cy,.0062),n=V.norm(V.sub(put(0,cy,.03),put(0,cy,0)));gem(c,n,[0,0,1],g,g*1.15,.85);setting(b,c,n,[0,0,1],g*1.02,g*1.17,.0019);if(w>.05){const c2=put(0,h*.78,.0058);gem(c2,n,[0,0,1],g*.36,g*.62,.8,gems,C.pearl);}}
  ms.push(b.out(true));return join(ms.map(m=>m.c?m:paint(m,gold)));});
// ================= COLLAR =================
const lieC=walk(.0125),front=a=>Math.pow(max(0,-sin(a)),2.2),back=a=>sstep(.1,.9,sin(a)),colOut=a=>.050+.026*front(a)-.010*back(a);
const ROWS=[.0,.10,.27,.36,.70,.80,1.0]; // rope | stones | beads | lotus | beads | drops
const arcL=a=>{const p=lieC(a,.07);return p;};
M.part('Collar','Gold',()=>{const b=new Bag(),RAD=.155; // mean radius, for even ornament
  const hgt=(a,t)=>{const s=a*RAD;if(t<ROWS[1])return .0052*sqrt(max(0,1-((t-.05)/.052)**2))*(1+.22*sin(s/.0042*TAU/2+t*40));if(t<ROWS[2]){const k=(t-.10)/.17,u=((s/.0265)%1+1)%1-.5,q=hypot(u*2.0,(k-.5)*1.45);return .0014+(q<.72?.0002:.0022*(1-abs(k-.5)))+.0016*Math.exp(-(((q-.80)/.08)**2));}if(t<ROWS[3])return .0044*bead(s,.0086)*sqrt(max(0,1-((t-.315)/.045)**2));if(t<ROWS[4]){const k=(t-.36)/.34,[e,m]=petal(((s/.0245)%1+1)%1,k),[e2]=petal(((s/.0245+.5)%1+1)%1,k*1.02+.02);return e>0?.0016+.0036*sstep(0,.20,e)-.0014*Math.exp(-((m/.03)**2)):e2>0?.0008+.0014*sstep(0,.2,e2):-.0004;}if(t<ROWS[5])return .0040*bead(s,.0076)*sqrt(max(0,1-((t-.75)/.05)**2));{const k=(t-.8)/.2,u=((s/.0245)%1+1)%1-.5,e=.46*sqrt(max(0,1-(k*.98)**2.2))-abs(u);return e>0?.0012+.0024*sstep(0,.18,e):-.0036;}};
  const col=(a,t)=>{const h=hgt(a,t);return G(.16+.84*sstep(.0002,.0036,h),.45*sstep(.003,.0055,h));};
  surfaceRing(b,lieC,1100,64,()=>.0,colOut,hgt,col,.0042);
  // stones: red in the ring, one great sun-stone at the breast
  const place=(a,t,o)=>{const lo=0,hi=colOut(a),p=lieC(a,lo+(hi-lo)*t),e=.02,q=lieC(a+e,lo+(hi-lo)*t),w=lieC(a,lo+(hi-lo)*min(1,t+.05));let n=V.norm(V.cross(V.sub(q,p),V.sub(w,p)));if(V.dot(n,V.sub(p,[0,NC[1],p[2]-.12]))<0)n=V.mul(n,-1);return[V.add(p,V.mul(n,o)),n,V.norm(V.sub(p,w))];};
  const n=Math.round(TAU*RAD/.0265);for(let i=0;i<n;i++){const a=(i+.5)/n*TAU,[c,N,U]=place(a,.185,.0058);gem(c,N,U,.0072,.0050+.0014*front(a),.75,gems,i%2?C.ruby:hex('#7d0a12'));}
  const m=Math.round(TAU*RAD/.0245);for(let i=0;i<m;i++){const a=(i+.5)/m*TAU,f=front(a);const[c,N,U]=place(a,.985,.0055);if(sin(a)>.55)continue;const L=.010+.012*f;b.tube(t=>V.add(c,V.add(V.mul(U,-t*L),V.mul(N,.001))),v=>.0010+.0036*sin(PI*Math.pow(v,1.6))**1,10,14,(u,v)=>G(.8,.5*sin(PI*v)));}
  // breast piece
  {const a=-PI/2,[c0,N,U]=place(a,.93,.008),[X,Y,Z]=axes(N,U),c=V.add(c0,V.mul(Y,-.012)),fr=frame(c,X,Y,Z),ry=[];for(let i=0;i<36;i++){const q=PI/2-i/36*TAU,r=i%2?.034:.027;ry.push([cos(q)*r,sin(q)*r]);}
    b.p.length;const d=warp(paint(plate(ry,{th:.0058,rim:.0014,rimH:.0005,h:.0008,dome:.002,domeW:.015,relief:(x,y,e)=>{const r=hypot(x,y),q=atan2(y,x);if(r>.0225)return .0022*max(0,cos(q*18+PI/2*0))*sstep(0,.004,e);const[pe]=petal(((q/TAU*12)%1+1)%1,(r-.0105)/.0115);return r<.0105?0:pe>0?.0026*sstep(0,.2,pe):-.0008;}}),(x,y,z)=>G(.2+.8*sstep(.0055,.0098,z),.5*sstep(.0085,.0115,z))),fr);
    gem(fr(0,0,.0082),N,U,.0098,.0098,.85);setting(b,fr(0,0,.0085),N,U,.0100,.0100,.0021);
    for(let i=-2;i<=2;i++){const o=[i*.0135,-.031-.007*(2-abs(i)),.001];const L=.018+.009*(2-abs(i));b.tube(t=>fr(o[0],o[1]-t*L*.45,o[2]),()=>.0010,6,6,()=>G(.6));gem(fr(o[0],o[1]-L*.72,.003),N,U,.0046,.0068,.9);setting(b,fr(o[0],o[1]-L*.72,.002),N,U,.0047,.0070,.0013);}
    const cb=b.out(true);return join([cb,d]);}});
// long garland of rudraksha beads with gold caps, and the sacred thread from his left shoulder to the right hip
const MALA=(()=>{const T=[];for(let i=0;i<=240;i++){const a=-PI/2+i/240*TAU;T.push(lieC(a,.046+.240*Math.pow(max(0,-sin(a)),2.6)+.010*(1-back(a))));}for(let r=0;r<10;r++)for(let i=0;i<240;i++){const q=V.mul(V.add(V.add(T[(i+239)%240],T[(i+1)%240]),V.mul(T[i],2)),.25);T[i]=q;}T[240]=T[0];const L=[0];for(let i=1;i<=240;i++)L.push(L[i-1]+V.len(V.sub(T[i],T[i-1])));return{len:L[240],at:s=>{s=((s%L[240])+L[240])%L[240];let i=0;while(i<239&&L[i+1]<s)i++;return V.mix(T[i],T[i+1],(s-L[i])/(L[i+1]-L[i]+1e-9));}};})(),NB=Math.round(MALA.len/.0225),PB=MALA.len/NB;
M.part('Mala','Wood',()=>{const b=new Bag();for(let i=0;i<NB;i++){const s=(i+.0)*PB,c=MALA.at(s),d=V.norm(V.sub(MALA.at(s+.004),MALA.at(s-.004)));if(i%6===0&&i!==0)continue;const r=i===0?.0135:.0106;b.tube(t=>V.add(c,V.mul(d,(t-.5)*r*1.9)),t=>r*sqrt(max(.02,1-((t-.5)*1.96)**2)),36,22,(u,v)=>{const w=noise(u*17+i,v*11,i*3.1);return mx(hex('#6a2c14'),hex('#2c0e06'),sstep(.1,-.25,w)+.5*sstep(.12,.02,abs(((u*5)%1+1)%1-.5)));},{mod:(u,v)=>1+.09*noise(u*17+i,v*11,i*3.1)-.07*sstep(.12,.02,abs(((u*5)%1+1)%1-.5))});}return b.out(true);});
M.part('MalaCaps','Gold',()=>{const b=new Bag();for(let i=0;i<NB;i++){const s=i*PB;if(i%6===0&&i!==0){ball(b,MALA.at(s),.0104,G(.9,.45));}else for(const k of[-1,1])if((i+k)%6===0)ball(b,MALA.at(s+k*PB*.46),.0052,G(.9,.4));}const c=MALA.at(0),q=V.add(c,[0,-.004,-.026]);ball(b,V.add(c,[0,-.002,-.014]),.0058,G(.9,.4));lathe(b,[[.001,.012],[.010,.010],[.014,.002],[.012,-.010],[.006,-.022],[.0008,-.032]],q,(u,v)=>G(.6+.4*abs(cos(u*TAU*4)),.4),{nu:40,nv:40,mod:(u,v)=>1+.10*abs(cos(u*TAU*4))});return b.out(true);});
const mlow=()=>{const q=new Bag();q.tube(t=>MALA.at(t*MALA.len),t=>.0085,5,Math.round(NB*1.5),()=>C.gold,{loop:true});q.tube(t=>V.add(MALA.at(0),[0,-.004,-.006-.05*t]),t=>.0135*sin(PI*clamp(.15+.85*t)),6,4,()=>C.gold);return q.out(true);};M.part('MalaLow','Gold',mlow);
const JAN=(()=>{const hi=[.112*J.ks.body,.012,J.SH[2]+.075],lo=[-.128*J.ks.body,.012,J.spine[1][2]+.030],c=V.mix(hi,lo,.5),A=V.sub(hi,c),T=[];for(let i=0;i<200;i++){const q=i/200*TAU;let p=V.add(c,V.add(V.mul(A,1.0*cos(q)),[0,-.21*sin(q),0]));T.push(push(body,p,.0165));}for(let r=0;r<14;r++){const o=T.map(v=>v);for(let i=0;i<200;i++){const q=V.mul(V.add(o[(i+199)%200],o[(i+1)%200]),.5);T[i]=body(...q)>.0155?q:push(body,q,.0155);}}T.push(T[0]);return t=>{const u=((t%1)+1)%1*200,i=Math.floor(u);return V.mix(T[i],T[i+1],u-i);};})();
M.part('Thread','Cloth',()=>{const b=new Bag();for(let k=0;k<3;k++)b.tube(t=>{const p=JAN(t),n=grad(body,...p,.01),d=V.norm(V.sub(JAN(t+.003),JAN(t-.003))),x=V.cross(d,n),q=t*TAU*46+k*TAU/3;return V.add(p,V.add(V.mul(n,.0021*cos(q)),V.mul(x,.0026*sin(q))));},()=>.0021,8,1100,(u,v)=>mx(hex('#f3e6c4'),hex('#c9a86a'),.5-.5*cos(u*TAU)),{loop:true});return b.out(true);});
M.part('ThreadLow','Cloth',()=>{const q=new Bag();q.tube(t=>JAN(t),()=>.0050,4,64,()=>C.gold,{loop:true});return q.out(true);});
// ================= ARM RINGS, BRACERS, ANKLETS, EAR RINGS =================
const limb=(A,B,t)=>V.mix(A,B,t),limbR=(c,ax,X,Y,a)=>{const d=V.add(V.mul(X,cos(a)),V.mul(Y,sin(a)));let r=.13;for(let i=0;i<40;i++){const p=V.add(c,V.mul(d,r)),q=body(...p);if(q<.0008)break;r-=q*.8;}return r;};
function cuff(b,A,B,t0,len,off,out,h,col,nu=520,nv=44,flare=0){ // ring of width len round the limb A-B at t0. h(s,k) raise, k 0..1 along the limb
  const ax=V.norm(V.sub(B,A)),X=V.norm(V.sub(out,V.mul(ax,V.dot(out,ax)))),Y=V.cross(ax,X),L=V.len(V.sub(B,A)),T=[];for(let k=0;k<=8;k++){const c=V.add(limb(A,B,t0),V.mul(ax,(k/8-.5)*len)),r=[];for(let i=0;i<48;i++)r.push(limbR(c,ax,X,Y,i/48*TAU));T.push(r.map((v,i)=>{let s=0;for(let q=-5;q<=5;q++)s+=r[(i+q+48)%48];return max(s/11,v*.6+s/11*.4);}));}
  const R=(a,k)=>{const u=((a/TAU)%1+1)%1*48,i=Math.floor(u)%48,f=u-Math.floor(u),v=clamp(k)*7.999,j=Math.floor(v),g=v-j;return lerp(lerp(T[j][i],T[j][(i+1)%48],f),lerp(T[j+1][i],T[j+1][(i+1)%48],f),g)+off+flare*Math.pow(abs(k-.5)*2,2);};
  const at=(a,k,o)=>V.add(V.add(limb(A,B,t0),V.mul(ax,(k-.5)*len)),V.mul(V.add(V.mul(X,cos(a)),V.mul(Y,sin(a))),R(a,k)+o)),RM=R(0,.5);
  b.grid(nu,nv,(u,v)=>{const a=u*TAU,k=v<=.85?v/.85:1-(v-.85)/.15,inn=v>.85&&v<1;return at(a,k,inn?-.003:h(a*RM,k,a));},(u,v)=>{const k=v<=.85?v/.85:1-(v-.85)/.15;return col(u*TAU*RM,k,u*TAU);},{closeU:true});return{at,ax,X,Y,RM};}
const rimBeads=(s,k,w,p)=>{const r=max(1-abs(k-w*.6)/w,1-abs(k-1+w*.6)/w);return r>0?.0034*bead(s,p)*min(1,r*1.8):-1;};
M.part('Armlets','Gold',()=>{const b=new Bag(),ms=[],SH=J.SH,EL=J.EL,out=V.norm([.8,-.55,.55]);
  const h=(s,k)=>{const r=rimBeads(s,k,.13,.0070);if(r>=0)return .003+r;const[e]=petal(((s/.0155)%1+1)%1,(k-.24)/.52);return .003+(e>0?.0022*sstep(0,.2,e):-.0006);},col=(s,k)=>{const q=h(s,k)-.003;return G(.2+.8*sstep(0,.0024,q),.45*sstep(.0018,.0032,q));};
  const g=cuff(b,SH,EL,.50,.040,.0085,out,h,col);
  // sun shield on the outside of the arm, with a lotus tip pointing up
  const pl=both([[0,.058],[.006,.047],[.017,.038],[.026,.026],[.030,.010],[.028,-.006],[.020,-.020],[.009,-.030],[0,-.040]]),wr=(x,y,z)=>{const a=x/g.RM;return V.add(g.at(a,clamp(.5-y/.040*.0+.0,0,1),z+.0065+.10*max(0,abs(y)-.012)),V.mul(g.ax,-y));};
  ms.push(warp(paint(plate(pl,{th:.0036,rim:.0034,rimH:.0024,h:.0008,relief:(x,y,e)=>{const r=hypot(x,y),q=atan2(y,x);if(r<.0215&&r>.009){const[pe]=petal(((q/TAU*12)%1+1)%1,(r-.009)/.0125);return pe>0?.0028*sstep(0,.2,pe):-.0006;}return r<.009?.0004:.0010*max(0,cos(x*900)*cos(y*900))*sstep(.004,.007,e);}}),(x,y,z)=>G(.22+.78*sstep(.0032,.0064,z),.5*sstep(.0055,.008,z))),wr));
  {const c=wr(0,0,.0052),n=V.norm(V.sub(wr(0,0,.03),wr(0,0,0)));gem(c,n,V.mul(g.ax,-1),.0082,.0082,.85);setting(b,c,n,V.mul(g.ax,-1),.0084,.0084,.0018);for(const[x,y]of[[0,.042],[0,-.029]]){const c2=wr(x,y,.0046);gem(c2,n,V.mul(g.ax,-1),.0038,.0052,.8);}}
  // bracers: long gold cuffs with a ridge of suns
  const A=J.EL,B=J.WR;const hb=(s,k)=>{const r=rimBeads(s,k,.06,.0064);if(r>=0)return .0030+r;for(const q of[.235,.765])if(abs(k-q)<.022)return .0030+.0026*sqrt(max(0,1-((k-q)/.022)**2));if(k<.21||k>.79){const kk=k<.21?(.21-k)/.09:(k-.79)/.09,[e]=petal(((s/.0140)%1+1)%1,1-kk);return .003+(e>0?.0018*sstep(0,.2,e):-.0006);}const u=((s/.0370)%1+1)%1-.5,w=(k-.5)*2.30,r2=hypot(u*2,w*.95),q=atan2(w,u*2);return .0024+(r2<.86?(r2<.30?.0030*sqrt(1-(r2/.3)**2):.0024*max(0,cos(q*10))*sstep(.3,.42,r2)*sstep(.86,.7,r2)):0)+.0024*Math.exp(-(((r2-.90)/.05)**2))+(r2>.98?.0012*max(0,noise(s*420,k*26,2)):0);};
  const cb=(s,k)=>{const q=hb(s,k)-.0024;return G(.14+.86*sstep(0,.0026,q),.5*sstep(.0018,.0036,q));};
  cuff(b,A,B,.775,.105,.0075,out,hb,cb,560,110,.004);
  // anklets: a twisted ring with small bells
  const an=[J.AN[0],J.AN[1]+.004,J.AN[2]+.034],up=[J.AN[0]-.001,J.AN[1]-.004,J.AN[2]+.12];
  const g2=cuff(b,up,an,.92,.024,.006,[1,0,0],(s,k)=>.0052*sqrt(max(0,1-((k-.5)*1.9)**2))*(1+.22*sin(s/.0050*TAU/2+k*7))+.0012,(s,k)=>G(.35+.65*(.5+.5*sin(s/.0050*TAU/2+k*7)),.4),420,30);for(let i=0;i<14;i++)ball(b,g2.at((i+.5)/14*TAU,1.25,.003),.0052,G(.9,.35));
  // ear rings: thick hoops with a stone
  {const e0=J.ear[0],e1=J.ear[1],c=[lerp(e0[0],e1[0],.62),lerp(e0[1],e1[1],.55)-.012,e0[2]-.043*J.ks.head*1.0-.016],R=.0205;b.tube(t=>[c[0]+cos(t*TAU)*R*.55,c[1]+cos(t*TAU)*R*.75,c[2]+sin(t*TAU)*R],()=>.0030,12,64,(u,v)=>G(.8,.5*bead(v,1/18)),{loop:true,mod:(u,v)=>1+.22*bead(v,1/18)});const q=[c[0],c[1]-.003,c[2]-R-.006];gem(q,[.3,-.95,0],[0,0,1],.0050,.0068,1);setting(b,q,[.3,-.95,0],[0,0,1],.0052,.0070,.0014);ball(b,[q[0],q[1],q[2]-.0098],.0026);}
  ms.push(b.out(true));const one=join(ms.map(m=>m.c?m:paint(m,gold)));const two=mirrorX(one),c=new Float32Array(one.c.length*2);c.set(one.c);c.set(one.c,one.c.length);two.c=c;return two;});
// ================= DHOTI =================
const HZ=J.HP[2],KZ=J.KN[2],AZ=J.AN[2],WZ=J.spine[1][2]+.012,HEM=AZ+.165,legX=z=>z>KZ?lerp(J.KN[0],J.HP[0],(z-KZ)/(HZ-KZ)):lerp(J.AN[0],J.KN[0],(z-AZ)/(KZ-AZ)),legY=z=>z>KZ?lerp(J.KN[1],J.HP[1],(z-KZ)/(HZ-KZ)):lerp(J.AN[1],J.KN[1],(z-AZ)/(KZ-AZ));
const legsC=[0,1].map(()=>0),dhLeg=(x,y,z)=>{const L=[[HZ-.02,.108,.118],[lerp(KZ,HZ,.45),.110,.112],[KZ,.098,.098],[HEM+.06,.088,.090],[HEM-.02,.086,.090]];let i=0;while(i<3&&z<L[i+1][0])i++;const t=clamp((z-L[i][0])/(L[i+1][0]-L[i][0])),u=t*t*(3-2*t),rx=lerp(L[i][1],L[i+1][1],u),ry=lerp(L[i][2],L[i+1][2],u),cx=legX(z)+.004,cy=legY(z)+.004;return(hypot((x-cx)/rx,(y-cy)/ry)-1)*min(rx,ry);};
const skirtHip=(x,y,z)=>{const t=clamp((z-(HZ-.10))/(WZ-HZ+.10)),rx=lerp(.225,.170,t),ry=lerp(.165,.150,t);return(hypot(x/rx,(y-.012)/ry)-1)*min(rx,ry);};
const dhBase=(x0,y,z)=>{const x=abs(x0);let d=smin(dhLeg(x,y,z),max(skirtHip(x,y,z),HZ-.10-z),.055);return smin(d,noTail(x0,y,z)-.013,.02);};
const dhFold=(x0,y,z)=>{const x=abs(x0),s=x0<0?1.9:0,cx=legX(z),a=atan2(y-legY(z),x-cx*.8),dn=clamp((WZ-z)/(WZ-HEM));
  // swags: cloth pulled from the middle of the waist round to the outside of the leg
  const k=a*4.6+s*.7+(z-HZ)*(17+4*cos(a))*(.55+.45*cos(a-.6))+1.5*noise(x0*6+s,y*6,z*5),sw=1-abs(sin(k)),fine=sin(a*19+s*2+(z-KZ)*24*sin(a+.6)+2*noise(x0*9,y*9,z*8));return .0125*(sw*sw-.33)*sstep(WZ,WZ-.10,z)*(1-.35*dn)+.0020*fine*(.35+dn);};
const dhSdf=(x0,y,z)=>{let d=dhBase(x0,y,z);if(abs(d)<.04)d-=dhFold(x0,y,z);d=max(d,z-WZ);d=smax(d,HEM+.012*sin(atan2(y,abs(x0)-legX(HEM))*3+1)-z,.004);if(z<HEM+.13){const x=abs(x0);d=smax(d,-max(dhLeg(x,y,z)+.0105-dhFold(x0,y,z)*.8,z-HEM-.11),.003);}return d;};
const hemAt=(x0,y,z)=>z-(HEM+.012*sin(atan2(y,abs(x0)-legX(HEM))*3+1));
const border=(s,k)=>{ // woven gold edge: k 0 at the hem, 1 at its top; s along the hem in metres. -> [gold share, red share]
  if(k<.08||k>.92||(k>.17&&k<.23)||(k>.77&&k<.83))return 1;if(k<.17||k>.83)return 0;const u=((s/.030)%1+1)%1-.5,w=(k-.5)/.27,r=hypot(u*2.1,w),q=atan2(w,u*2.1);if(r<.24)return 1;if(r<.95&&r>.34&&cos(q*8)>.15)return 1;return abs(abs(u)-.5)<.035?1:0;};
const crimson=(x,y,z,f)=>mx(mx(C.crim,C.crimD,sstep(.004,-.006,f)*.75),C.crimL,sstep(.003,.009,f)*.45);
M.part('Dhoti','Silk',()=>mesh(dhSdf,[-.31,-.24,HEM-.04],[.31,.25,WZ+.02],.0029),(x,y,z)=>{const f=dhFold(x,y,z),h=hemAt(x,y,z),a=atan2(y-legY(z),abs(x)-legX(z));let c=crimson(x,y,z,f);if(h<.050){const g=border(a*.088,h/.050);c=mx(mx(C.crimD,C.crim,.4),mx(C.threadD,C.thread,.55+.45*sstep(-.004,.006,f)),g);}else{const u=a*.095/.034,v=(z+.0)/.034,i=Math.round(u+.5*(Math.round(v)%2)),q=hypot(u+.5*(Math.round(v)%2)-i,v-Math.round(v));if(q<.13)c=mx(c,C.thread,.85);}return c;});
// loose cloth keeps a light twin made from the same path, since reducing thin cloth tears it
const LOW={},rib=(key,nu2,nv2,wave2,b,path,wid,dir,th,nu,nv,col,wave)=>{(LOW[key]??=[]).push(q=>ribbon(q,path,wid,dir,th,nu2,nv2,()=>C.gold,wave2||wave));return ribbon(b,path,wid,dir,th,nu,nv,col,wave);},low=(name,mat)=>M.part(name+'Low',mat,()=>{const q=new Bag();for(const f of LOW[name])f(q);return q.out(true);});
// front pleats: a fan of folded silk with a broad gold end
M.part('Pleats','Silk',()=>{const b=new Bag(),fy=z=>{let y=-.26;for(let i=0;i<60;i++){const d=dhBase(0.001,y,z)-.004;if(d<.001)break;y+=d*.7;}return y;},zs=[WZ+.004,WZ-.05,HZ-.02,HZ-.12,lerp(HZ,KZ,.62),KZ,KZ-.10,HEM-.005];let yl=0;const pts=zs.map((z,i)=>{let y=i<3?fy(z)-.010:min(yl+.010,fy(z)-.012);if(i>=3)y=max(min(y,yl+.012),-.215);yl=y;return[0,y,z];}),pth=spline(pts);
  rib('Pleats',12,13,(s,v)=>.010*v*sin(s*4+v*3)+.020*Math.cos((s-.5)*PI)*(1-v*.4),b,pth,v=>lerp(.095,.205,Math.pow(v,.8)),()=>[1,0,0],.0055,90,130,(s,v)=>{const f=sin(s*TAU*6.5),L=v*.62;let c=mx(mx(C.crim,C.crimD,sstep(.25,-1,f)*.8),C.crimL,sstep(.4,1,f)*.4);const k=(v-.86)/.125;if(k>0&&k<1){const g=border(s*.20,k);c=mx(mx(C.crimD,C.crim,.5),mx(C.threadD,C.thread,.6+.4*f),g);}if(s<.028||s>.972)c=C.thread;return c;},(s,v)=>lerp(.0045,.0115,v)*sin(s*TAU*6.5)*(1+.15*sin(v*9))+.010*v*sin(s*4+v*3)-.020*Math.cos((s-.5)*PI)*-1*(1-v*.4));
  // the cloth end tucked at the back, under the tail
  const by=z=>{let y=.32;for(let i=0;i<60;i++){const d=dhBase(0.001,y,z)-.004;if(d<.001)break;y-=d*.7;}return y;},bp=spline([HZ-.075,HZ-.14,HZ-.24,KZ+.06].map((z,i)=>[0,max(by(z)+.012,.12+.004*i),z]));
  rib('Pleats',5,6,()=>0,b,bp,v=>lerp(.07,.135,v),()=>[-1,0,0],.005,48,60,(s,v)=>{const f=sin(s*TAU*4.5),k=(v-.80)/.18;let c=mx(C.crim,C.crimD,sstep(.2,-1,f)*.7);if(k>0&&k<1)c=mx(C.crimD,C.thread,border(s*.13,k));return c;},(s,v)=>lerp(.003,.008,v)*sin(s*TAU*4.5));return b.out(true);});
low('Pleats','Silk');
// ================= SASH AND GIRDLE =================
const waistR=(a,z)=>{let r=.30;const o=[cos(a),sin(a)];for(let i=0;i<50;i++){const d=min(body(o[0]*r,.014+o[1]*r,z),dhSdf(o[0]*r,.014+o[1]*r,z));if(d<.001)break;r-=d*.75;}return r;},WR=(()=>{const T=[];for(let i=0;i<72;i++)T.push(max(waistR(i/72*TAU,WZ-.004),waistR(i/72*TAU,WZ-.03),waistR(i/72*TAU,WZ+.02)));const S=T.map((v,i)=>{let s=0;for(let k=-7;k<=7;k++)s+=T[(i+k+72)%72];return max(s/15,v*.5+s/30);});return a=>{const u=((a/TAU)%1+1)%1*72,i=Math.floor(u);return lerp(S[i%72],S[(i+1)%72],u-i);};})();
const ring=(z,r,off,tilt,ph)=>t=>{const a=t*TAU+PI/2,R=WR(a)+off;return[cos(a)*R,.014+sin(a)*R,z+tilt*cos(a)*R+.003*sin(3*a+ph)];};
M.part('Sash','Silk',()=>{const b=new Bag(),fold=(u,v,q)=>sin(u*TAU*6+1.6*sin(v*TAU*3+q)+q),col=q=>(u,v)=>{const f=fold(u,v,q);return mx(mx(mx(C.crim,C.crimD,sstep(.2,-1,f)*.75),C.crimL,sstep(.4,1,f)*.4),C.thread,.85*sstep(.93,.99,abs(sin(u*TAU*2+v*TAU*2+q))));},mod=q=>(u,v)=>1+.085*fold(u,v,q)+.03*sin(u*TAU*13+3*sin(v*TAU*4+q));
  b.tube(ring(WZ+.004,0,.004,.05,.5),v=>.0150*(1+.06*sin(v*TAU*4)),64,220,col(.4),{up:[0,0,1],loop:true,flat:1.6,mod:mod(.4)});return b.out(true);});
M.part('Girdle','Gold',()=>{const b=new Bag(),ms=[],R=.175,z0=WZ-.030,at=(a,y,o)=>{const r=WR(a)+.006+o;return[cos(a)*r,.014+sin(a)*r,z0+y+.05*cos(a)*r*.4];};
  // linked plates between two ropes
  b.grid(900,44,(u,v)=>{const a=u*TAU,k=v<=.85?v/.85:1-(v-.85)/.15,inn=v>.85&&v<1,s=a*R;let h=.002;const r=max(1-abs(k-.09)/.10,1-abs(k-.91)/.10);if(r>0)h+=.0040*sqrt(min(1,r))*(1+.25*sin(s/.0048*PI+k*30));else{const q=((s/.0275)%1+1)%1-.5,e=hypot(q*2,(k-.5)*2.4);h+=abs(q)>.465?-.002:.0014+(e<.8?.0022*max(0,cos(atan2(k-.5,q)*8))*sstep(.25,.4,e)*sstep(.8,.66,e):0)+.0022*Math.exp(-(((e-.86)/.06)**2))+(e<.24?.0026:0);}return at(a,(k-.5)*.030,inn?-.004:h);},(u,v)=>{const a=u*TAU,k=v<=.85?v/.85:1-(v-.85)/.15,s=a*R,r=max(1-abs(k-.09)/.10,1-abs(k-.91)/.10);if(r>0)return G(.5+.5*sin(s/.0048*PI+k*30)*.5+.2,.4);const q=((s/.0275)%1+1)%1-.5,e=hypot(q*2,(k-.5)*2.4);if(abs(q)>.465)return G(.05);return G(e<.8&&e>.24?.25+.75*max(0,cos(atan2(k-.5,q)*8)):.9,.35);},{closeU:true});
  // buckle: the sun again, with a lotus below
  const g=(x,y,z)=>at(-PI/2+x/R,y,z+.012),ry=[];for(let i=0;i<56;i++){const q=PI/2-i/56*TAU,r=.036+.012*Math.pow(abs(cos(q*4+PI/2*0)),.7);ry.push([cos(q)*r,sin(q)*r]);}
  ms.push(warp(paint(plate(ry,{th:.0060,rim:.0012,rimH:.0005,h:.0009,dome:.003,domeW:.02,relief:(x,y,e)=>{const r=hypot(x,y),q=atan2(y,x);if(r>.030)return .0024*max(0,cos(q*28))*sstep(0,.004,e);const[pe]=petal(((q/TAU*14)%1+1)%1,(r-.0135)/.0145);return r<.0135?0:(pe>0?.0030*sstep(0,.2,pe):-.0010)+.0028*Math.exp(-(((r-.0295)/.0014)**2));}}),(x,y,z)=>G(.18+.82*sstep(.006,.0110,z),.5*sstep(.010,.0135,z))),(x,y,z)=>g(x,y,z)));
  const n=[0,-1,0];gem(g(0,0,.0095),n,[0,0,1],.0125,.0125,.8);setting(b,g(0,0,.0095),n,[0,0,1],.0128,.0128,.0025);
  // bead chains that hang in arcs over the front and the hips
  for(const[a0,a1,d]of[[-PI/2+.27,-PI/2+1.02,.052],[-PI/2-.27,-PI/2-1.02,.052],[-PI/2-1.02,-PI/2-1.75,.044],[-PI/2+.27,-PI/2+1.02,.030],[-PI/2-.27,-PI/2-1.02,.030]]){const N=Math.round(abs(a1-a0)*R*1.25/.0082);for(let i=0;i<=N;i++){const t=i/N,a=lerp(a0,a1,t),y=-.016-d*4*t*(1-t);let p=at(a,y,.008);for(let k=0;k<5;k++){const q=dhSdf(...p)-.006;if(q<0)p=V.add(p,[-q*cos(a),-q*sin(a),0]);}ball(b,p,i%5===2?.0050:.0036,i%5===2?G(1,.5):G(.85,.3));if(i%5===2)gem([p[0],p[1],p[2]-.0098],[cos(a),sin(a),0],[0,0,1],.0032,.0046,1);}}
  ms.push(b.out(true));return join(ms.map(m=>m.c?m:paint(m,gold)));});
// ================= UPPER CLOTH ================= over the left shoulder: tucked into the girdle in front, falling free behind to the knee
const ST=(()=>{const NS=24,NV=150,ZC=J.SH[2]-.055,YM=.015,SB=J.ks.body,LOW_=KZ+.03,T=[],all=(x,y,z)=>z<WZ+.03?min(noTail(x,y,z),dhSdf(x,y,z)-.004):body(x,y,z);
  const F0=WZ-.030,lf=ZC-F0,arc=.30,lb=ZC-LOW_,L=lf+arc+lb;
  for(let j=0;j<=NV;j++){const d=j/NV*L,row=[];for(let i=0;i<=NS;i++){const s=i/NS-.5;let o,dir,x,w,R0=.30;
      const k=d/L,cx=(j=>{const a=sstep(0,lf,d),b=sstep(lf+arc,L,d);return lerp(lerp(.100,.158,a),.150,b);})()*SB;w=lerp(lerp(.085,.118,sstep(0,lf,d)),.185,sstep(lf+arc*.7,L,d))*SB;x=cx+s*w;
      if(d<lf){o=[x,YM,F0+d];dir=[0,-1,0];}else if(d<lf+arc){const q=(d-lf)/arc*PI;o=[x,YM,ZC];dir=[0,-cos(q),sin(q)];R0=lerp(.30,.185,sin(q));}else{o=[x,YM,ZC-(d-lf-arc)];dir=[0,1,0];}
      let r=R0;for(let n=0;n<70;n++){const e=all(...V.add(o,V.mul(dir,r)))-.013;if(e<4e-4)break;r-=max(e*.7,4e-4);if(r<.02)break;}row.push(V.add(o,V.mul(dir,r)));}T.push(row);}
  for(let r=0;r<9;r++){const o=T.map(q=>q.slice());for(let j=1;j<NV;j++)for(let i=0;i<=NS;i++){const l=o[j][max(0,i-1)],m=o[j][min(NS,i+1)];T[j][i]=V.add(V.mul(o[j][i],.4),V.add(V.mul(V.add(o[j-1][i],o[j+1][i]),.2),V.mul(V.add(l,m),.1)));}}
  // behind, cloth hangs from the widest place of the back and of the seat
  const J1=Math.round((lf+arc)/L*NV);for(let i=0;i<=NS;i++){let y=T[J1][i][1];for(let j=J1;j<=NV;j++){y=max(T[j][i][1],y-.0006);T[j][i][1]=y;}}
  return{L,lf,arc,at:(s,v)=>{const a=clamp(s)*NS,b=clamp(v)*NV,i=min(NS-1,Math.floor(a)),j=min(NV-1,Math.floor(b));return V.mix(V.mix(T[j][i],T[j][i+1],a-i),V.mix(T[j+1][i],T[j+1][i+1],a-i),b-j);}};})();
const stole=k=>(s,v)=>{const p=ST.at(s,v),e=.012,a=V.sub(ST.at(s+e,v),ST.at(s-e,v)),b=V.sub(ST.at(s,min(1,v+e)),ST.at(s,max(0,v-e)));let n=V.norm(V.cross(a,b));const o=[p[0]-.12,p[1]-.015,p[2]-(J.SH[2]-.06)];if(V.dot(n,v*ST.L<ST.lf?[0,-1,0]:v*ST.L>ST.lf+ST.arc?[0,1,0]:[0,o[1],.06])<0)n=V.mul(n,-1);const free=sstep(.45,.95,v),f=sin(s*TAU*3.5+.7*sin(v*7)+.6);return V.add(p,V.mul(n,k*(lerp(.0062,.0140,free)*f+.0022*sin(s*TAU*8+v*5))+.0040+.006*free));};
M.part('Stole','Cloth',()=>{const b=new Bag();sheet(b,stole(1),.0050,130,420,(s,v)=>{const f=sin(s*TAU*3.5+.7*sin(v*7)+.6);let c=mx(mx(C.blue,C.blueD,.65*sstep(.1,-1,f)),C.blueL,.38*sstep(.4,1,f));const W=.17,ex=min(s,1-s)*W,ey=(1-v)*ST.L;if(ey<.075)return mx(mx(C.blueD,C.blue,.5),mx(C.threadD,C.thread,.7+.3*f),border(s*W,ey/.075));if(ex<.016)return mx(C.blueD,mx(C.threadD,C.thread,.75+.25*f),ex<.004||ex>.012?1:.15+.85*sstep(.2,-.2,cos(v*ST.L/.012*TAU)));const g=.050,A=(s-.5)*W/g,B=v*ST.L/g,o=.5*(Math.round(B)%2),X=A+o-Math.round(A+o),Y=B-Math.round(B),r=hypot(X,Y),q=atan2(Y,X);if(r<.06||(r>.10&&r<.20&&cos(q*6)>-.1))c=mx(C.threadD,C.thread,.85);return c;});return b.out();});
M.part('StoleLow','Cloth',()=>{const b=new Bag();sheet(b,stole(.5),.0050,9,34,()=>C.gold);return b.out();});
// ================= MACE ================= stands upright at x=-1, grip centre at z=0, head up
const MO=[-1.0,0,0];
M.part('MaceHaft','Gold',()=>{const b=new Bag();lathe(b,[[.0145,-.335],[.0160,-.32],[.0165,-.20],[.0160,-.09],[.0160,.09],[.0165,.20],[.0175,.42]],MO,(u,v)=>{const q=abs(sin(u*TAU*3+v*30));return G(.35+.65*sstep(.12,.4,q),.35*sstep(.6,1,q));},{nu:96,nv:420,mod:(u,v)=>1+.07*sstep(.12,.4,abs(sin(u*TAU*3+v*30)))});return b.out(true);});
M.part('MaceGrip','Leather',()=>{const b=new Bag();b.tube(t=>[MO[0]+cos(t*TAU*17)*.0185,sin(t*TAU*17)*.0185,-.095+.19*t],()=>.0062,12,1100,(u,v)=>mx(hex('#8e1a18'),hex('#3c0808'),.5+.5*sin(u*TAU)),{flat:.7});return b.out();});
M.part('MaceHead','Gold',()=>{const b=new Bag(),br=(k,l=0)=>mx(mx(C.bronzeD,C.bronze,k),C.goldL,l),HB=.395; // bottom of the head
  // melon of eight swelling lobes, each with a raised spine and a carved flame
  const lob=(u,v)=>{const q=((u*12)%1+1)%1-.5,w=1-Math.pow(abs(q)*2,2.2),mid=sstep(0,.12,v)*sstep(1,.88,v);return{q,w,mid};};
  lathe(b,[[.030,0],[.060,.006],[.096,.032],[.113,.078],[.108,.126],[.082,.162],[.046,.180],[.030,.184]],[MO[0],0,HB],(u,v)=>{const{q,w,mid}=lob(u,v),sp=Math.exp(-((q/.045)**2)),fl=mid*sstep(.10,.13,abs(q))*sstep(.36,.31,abs(q)),c=abs(sin(v*PI*7+abs(q)*9));return br(.10+.90*sstep(.10,.55,w)*(1-fl*.55*sstep(.45,.1,c)),.55*sp*mid+.35*sstep(.75,1,w)*mid);},{nu:512,nv:220,mod:(u,v)=>{const{q,w,mid}=lob(u,v),sp=Math.exp(-((q/.045)**2)),fl=mid*sstep(.10,.13,abs(q))*sstep(.36,.31,abs(q)),c=abs(sin(v*PI*7+abs(q)*9));return .80+.20*w+.045*sp*mid-.030*fl*sstep(.45,.1,c);}});
  // collars below and above, beaded, and a tall finial
  lathe(b,[[.018,-.085],[.024,-.082],[.027,-.074],[.022,-.066],[.021,-.040],[.028,-.034],[.034,-.026],[.028,-.018],[.030,-.008],[.050,.004],[.036,.014]],[MO[0],0,HB],(u,v)=>br(.55+.45*abs(sin(v*PI*6)),.4*abs(sin(v*PI*6))),{nu:96,nv:120});
  lathe(b,[[.030,.174],[.046,.180],[.050,.187],[.040,.194],[.024,.200],[.030,.208],[.034,.218],[.026,.232],[.012,.252],[.0010,.276]],[MO[0],0,HB],(u,v)=>br(.6+.4*abs(cos(u*TAU*4)),.45*sstep(.3,.9,v)),{nu:96,nv:120,mod:(u,v)=>1+.09*abs(cos(u*TAU*4))*sstep(.45,.6,v)});
  for(let i=0;i<24;i++){const a=i/24*TAU;ball(b,[MO[0]+cos(a)*.0335,sin(a)*.0335,HB-.026],.0042,br(.95,.4));ball(b,[MO[0]+cos(a)*.0495,sin(a)*.0495,HB+.187],.0048,br(.95,.4));}
  for(let i=0;i<12;i++){const a=(i+.5)/12*TAU;ball(b,[MO[0]+cos(a)*.0955,sin(a)*.0955,HB+.080],.0090,G(.95,.5));}
  // pommel and the rings that hold the grip
  lathe(b,[[.0010,-.405],[.014,-.398],[.024,-.384],[.027,-.368],[.020,-.352],[.016,-.346],[.022,-.340],[.023,-.332],[.018,-.324]],MO,(u,v)=>br(.6+.4*abs(cos(u*TAU*5)),.4*v),{nu:80,nv:90,mod:(u,v)=>1+.07*abs(cos(u*TAU*5))*sstep(.6,.4,v)});
  for(const z of[-.108,.108])lathe(b,[[.0165,-.012],[.0225,-.009],[.0205,-.004],[.0245,0],[.0205,.004],[.0225,.009],[.0165,.012]],[MO[0],0,z],(u,v)=>br(.5+.5*abs(sin(v*PI*4)),.4),{nu:64,nv:60});return b.out(true);});
M.part('Gems','Gem',()=>gems.out(true));
M.done({});
