// Cozy Alien Forager, from ../reference/sheet.png. Every number is a pixel of the sheet:
// x from the middle of the front view (his left is +), y from the middle of the side view (front is -), r = row of the sheet from the top. K turns pixels into metres.
import {V,clamp,lerp,sstep,smin,smax,noise,spline,cone,mesh,grad,push,Bag,hex,sdPoly,lathe,strapOn,Model,paint,join} from './kit.mjs';
import {limb} from './body.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1),K=.0025,G=533.5;
const part=(n,mat,fn)=>M.part(n,mat,()=>{const m=fn();for(let i=0;i<m.p.length;i++)m.p[i]*=K;return m;});
// the sheet paints the places that turn away nearly as bright as the ones that face us: lift them a little
const lit=(f,box,h,col,cap=1.17,e=3)=>clay(f,box,h,(x,y,r)=>{const d=f(x,y,r),gx=f(x+e,y,r)-f(x-e,y,r),gy=f(x,y+e,r)-f(x,y-e,r),gr=f(x,y,r+e)-f(x,y,r-e),l=Math.hypot(gx,gy,gr)||1,F=Math.max(Math.abs(gx),Math.abs(gy))/l,g=clamp(1/(.42+.62*F-.1*gr/l),1,cap),c=col(x,y,r);return[0,1,2].map(k=>Math.min(1,c[k]*g));});
const abs=Math.abs,hyp=Math.hypot,PI=Math.PI;
// clay in pixels: f(x,y,r), box x0,x1,y0,y1,r0,r1, grid h, colour col(x,y,r)
const Z=f=>(x,y,z)=>f(x,y,G-z);
const clay=(f,[x0,x1,y0,y1,r0,r1],h,col)=>paint(mesh(Z(f),[x0,y0,G-r1],[x1,y1,G-r0],h*Q),(x,y,z)=>col(x,y,G-z)),liftd=(...a)=>(lit(...a));
const at=(x,y,r)=>[x,y,G-r];
const C=Object.fromEntries(Object.entries({mint:'#b9dfcf',mintHi:'#cdebdc',lilac:'#c7b7d6',blue:'#9db0be',pink:'#e3bfd3',purple:'#a184ab',ink:'#4b4354',blush:'#ecbcae',pale:'#f1eaf4',
 honey:'#e6b368',honeyD:'#c08a45',cream:'#eed9b4',creamD:'#c5a478',brown:'#b27c4f',brownD:'#7c4a28',brownL:'#c89a6b',line:'#6b3d1e',patch:'#d0a274',turn:'#cfa981',turnD:'#a97e58',
 tan:'#e9c791',tanD:'#c0925f',tanL:'#f4dcae',strap:'#cba06b',boot:'#8f6548',toe:'#ad8667',sole:'#916248',wire:'#ecdcc3',star:'#fff0b4',starE:'#d9ae62',starC:'#fffbe0'}).map(([k,v])=>[k,hex(v)]));
const mix=(a,b,t)=>t<=0?a:t>=1?b:[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t],mul=(a,s)=>[a[0]*s,a[1]*s,a[2]*s];
const near=(d,w)=>1-sstep(w*.45,w*1.25,abs(d));                                   // 1 on a line of half width w
const dash=(s,p=5)=>{const t=((s/p)%1+1)%1;return sstep(.12,.22,t)*(1-sstep(.68,.78,t));};
// distance to an open line of points
const pl=pts=>(x,r)=>{let d=1e9;for(let i=1;i<pts.length;i++){const a=pts[i-1],b=pts[i],ex=b[0]-a[0],ey=b[1]-a[1],t=clamp(((x-a[0])*ex+(r-a[1])*ey)/(ex*ex+ey*ey));d=Math.min(d,(x-a[0]-ex*t)**2+(r-a[1]-ey*t)**2);}return Math.sqrt(d);};
const smoothLine=(p,n=24)=>{const s=spline(p);return [...Array(n+1).keys()].map(i=>s(i/n));};
const closed=(p,n=4)=>{const o=[],N=p.length;for(let i=0;i<N;i++){const[a,b,c,d]=[-1,0,1,2].map(k=>p[(i+k+N)%N]);for(let j=0;j<n;j++){const u=j/n;o.push([0,1].map(k=>.5*(2*b[k]+(c[k]-a[k])*u+(2*a[k]-5*b[k]+4*c[k]-d[k])*u*u+(3*b[k]-a[k]-3*c[k]+d[k])*u*u*u)));}}return o;};
const starPoly=(c,R,deg,inner=.52)=>[...Array(10).keys()].map(i=>{const a=(deg+i*36)*PI/180,q=i%2?R*inner:R;return[c[0]+Math.cos(a)*q,c[1]+Math.sin(a)*q];});
// a body from rows [row, middle x, half width, front y, back y]. Points between the rows follow a smooth curve; nf, nb: 2 = round, less = pointed, more = boxy, for front and back
function rows(T,nf=2,nb=2,soft=1.4){const S=.25,r0=T[0][0],r1=T.at(-1)[0],N=Math.round((r1-r0)/S);let A=[];const tan=(i,k)=>{const a=T[Math.max(0,i-1)],b=T[Math.min(T.length-1,i+1)];return(b[k]-a[k])/(b[0]-a[0]);};
  for(let j=0;j<=N;j++){const r=r0+j*S;let i=0;while(i<T.length-2&&T[i+1][0]<r)i++;const a=T[i],b=T[i+1],h=b[0]-a[0],u=clamp((r-a[0])/h);A.push([1,2,3,4].map(k=>{const m=tan(i,k)*h,n=tan(i+1,k)*h;return(2*u**3-3*u*u+1)*a[k]+(u**3-2*u*u+u)*m+(3*u*u-2*u**3)*b[k]+(u**3-u*u)*n;}));}
  const g=Math.round(soft/S*2),B=A.map((_,j)=>{const o=[0,0,0,0];let w=0,q=Math.min(g,j,N-j);for(let d=-q;d<=q;d++){const e=Math.exp(-((d*S/soft)**2)/2);w+=e;for(let k=0;k<4;k++)o[k]+=A[j+d][k]*e;}return o.map(v=>v/w);});
  const F=B.map((b,j)=>{const p=B[Math.max(0,j-2)],q=B[Math.min(N,j+2)],s=Math.max(abs(q[1]-p[1]),abs(q[3]-q[2]-p[3]+p[2])/2)/((Math.min(N,j+2)-Math.max(0,j-2))*S);return[...b,1/Math.sqrt(1+s*s)];});
  const get=r=>{const t=clamp((r-r0)/S,0,N-.001),i=t|0,u=t-i,a=F[i],b=F[i+1];return[0,1,2,3,4].map(k=>a[k]+(b[k]-a[k])*u);};
  const f=(x,y,r)=>{const t=clamp((r-r0)/S,0,N-.001),i=t|0,u=t-i,a=F[i],b=F[i+1],cx=a[0]+(b[0]-a[0])*u,w=Math.max(.5,a[1]+(b[1]-a[1])*u),p=a[2]+(b[2]-a[2])*u,q=a[3]+(b[3]-a[3])*u,d=Math.max(.5,(q-p)/2),ex=abs(x-cx)/w,ey=(y-(p+q)/2)/d,n=ey<0?nf:nb;
    const k=n===2?Math.sqrt(ex*ex+ey*ey):Math.pow(Math.pow(ex,n)+Math.pow(abs(ey),n),1/n);let e=(k-1)*Math.min(w,d)*(a[4]+(b[4]-a[4])*u);const h=r<r0?r0-r:r>r1?r-r1:0;return h>0?hyp(Math.max(e,0),h):Math.max(e,-Math.min(r-r0,r1-r)-.01);};
  f.get=get;return f;}

// ================= head
const skull=rows([[173.8,0,5,-5,7],[176,0,21,-16,22],[180,0,33,-27,34],[185,0,42.5,-37,43],[190,0,49,-44,49.5],[195,0,54,-50,54],[200,0,58,-54,57.5],[205,0,61.5,-57.5,60.5],[210,0,64,-60.5,63],[216,0,66.5,-63.5,65.5],[223,0,69,-65.8,67],[230,0,70.5,-67,68],[238,0,71,-67.3,68],[246,0,70.5,-67.3,67.2],[254,0,69.3,-68,65.3],[262,0,67.5,-69,62.3],[268,0,66,-68.8,58.5],[274,0,63.5,-66.5,53],[280,0,59.5,-62.8,46],[285,0,55,-58.5,38.5],[290,0,48,-51.5,29],[294.5,0,37,-40,17],[298.6,0,13,-17,5]],1.9,2);
const eyeP=closed([[37,229.3],[42,229.8],[46,231.7],[50,235.2],[53,239.8],[54.6,245],[54.4,250],[52.8,255],[50,259],[46,262],[41,263.7],[36,264.1],[31,263.5],[26,262],[22,259.3],[20.4,256],[20.1,251],[20.8,246],[22.4,241],[25,236.5],[28.5,232.6],[32.5,230.1]],2);
const eyeD=(x,r)=>{const a=abs(x);return a<10||a>66||r<218||r>276?9:sdPoly(eyeP,a,r);};
const mouthR=x=>278.1-5.7*Math.pow(abs(x)/12.9,2.1);
const mouthD=(x,r)=>{const a=Math.min(abs(x),12.9),s=2*5.7*2.1/2/12.9*Math.pow(a/12.9,1.1);return abs(x)>12.9?hyp(abs(x)-12.9,r-mouthR(12.9)):abs(r-mouthR(x))/Math.sqrt(1+s*s);};
const nos=pl([[4.6,262],[5.4,261.3]]);
const socket=(x,y,r)=>{ // how much the skin is moved out (+) or in (-) round the eye, front only
  if(y>-8)return 0;const e=eyeD(x,r);if(e>=9)return 0;const a=abs(x),up=sstep(247,236,r)*sstep(54,42,a);let h=-(5.6-3.4*sstep(22,50,a))*sstep(3.5,-1.5,e);h+=.6*up*Math.exp(-(((e-3.4)/1.9)**2))-.6*up*Math.exp(-(((e-7.2)/1.5)**2));return h;};
const face=(x,y,r)=>{let d=skull(x,y,r);if(y<0&&abs(d)<14){d-=socket(x,y,r);if(r>255&&r<284&&abs(x)<22){const m=mouthD(x,r);d+=1.5*Math.exp(-((m/1.1)**2))-.2*Math.exp(-(((m-3)/1.8)**2))*sstep(18,8,abs(x));d+=.8*Math.exp(-((hyp(abs(x)-13,r-272.3)/1.4)**2));d+=1.4*Math.exp(-((nos(abs(x),r)/1.1)**2));}
  d-=1.4*Math.exp(-((x/9)**2)-(((r-259)/6)**2));}return d;};
// ears: a leaf in a plane that runs out and back at 45 degrees, as front and side view show together
const earP=closed([[56,246],[66,240.5],[70.5,236],[78,231.2],[88,225.8],[98,222.2],[104.5,221.6],[107.8,223.6],[108.6,227.5],[107,233],[103.3,239.8],[99.8,246],[98.6,251],[96.6,255.4],[92,259],[87,262],[84,266],[79.5,269.7],[74,271.2],[68.5,270.2],[62,266],[56,260]],3);
const hollowTop=smoothLine([[70.5,257],[73.5,250.5],[79.5,242.5],[87.5,235.6],[95,231],[102.5,228.3]]),hollowP=[...hollowTop,...smoothLine([[105,229.5],[104.5,233.5],[100.5,240.5],[97.3,246.5],[96,252],[91,256.5],[85.5,259.8],[80,263],[75,262.5],[71,260]])],hollowL=pl(hollowTop);
const swirlL=pl(smoothLine([[74,250.8],[77.8,248.8],[81.6,250.6],[82.6,254.4],[80.8,258.6],[77.5,260.8],[73.5,261.6]]));
const earUV=(x,y)=>{const a=abs(x)-66,b=y-4;return[66+(a+b)/2,(a-b)*.7071];};
const ear=(x,y,r)=>{const a=abs(x);if(a<46||r<208||r>284||y<-24||y>66)return 12;const[u,v]=earUV(x,y),s=sdPoly(earP,u,r),T=lerp(4.2,2.5,sstep(66,104,u)),hs=u>68?sdPoly(hollowP,u,r):9,sw=hyp((u-77)/1,(r-255)/1)-5.4;
  const bow=2.2*Math.sin(clamp((u-66)/42)*PI)-1.5*sstep(236,262,r);let q=v-bow,top=T;top-=2.9*sstep(.6,-3.6,hs);top+=1.1*sstep(1.2,-2,sw);top+=.9*Math.exp(-(((s+2.4)/1.7)**2));return smax(s*1.05,Math.max(q-top,-q-T),2.6);};
const feelL=limb([[31.5,-19,199,9],[34,-23.5,187,6.4],[38.3,-29.5,174,5.2],[43.5,-35,163,4.7],[51.5,-44,154.7,4.3],[62,-56.5,151.3,4.05],[70,-67.5,153.4,3.95],[76.2,-76.5,158.6,3.75],[80.5,-83,166,3.5]]),feel=(x,y,r)=>r>214?12:feelL(abs(x),y,r);
const neck=cone([0,4,290],[0,4,304],30,30);
const head=(x,y,r)=>{let d=face(x,y,r);const e=ear(x,y,r);if(e<9)d=smin(d,e,4);const f=feel(x,y,r);if(f<9)d=smin(d,f,5.5);if(r>280)d=Math.min(d,neck(x,y,r));return d;};
const spots=[[-11.5,190.6,8,4.8,-.25,-1],[10.5,191,3.2,2.1,-.2,-1],[-15.5,203,3.3,2.7,-.4,-1],[-2.3,201.2,2.5,1.8,.3,-1],[29,196.6,11.5,7.6,.55,1],[10.5,198.4,4.6,3.4,.5,1],[44.5,212.4,2.8,2.6,0,1],[23.7,212.8,3.4,2.9,.4,1]];
const headCol=(x,y,r)=>{const a=abs(x);if(r>296&&a<31&&neck(x,y,r)<face(x,y,r)+1)return hex('#5b4035');
  const fe=feel(x,y,r),fc=face(x,y,r),e=ear(x,y,r);let c;
  let li=sstep(26,-10,r-188-.62*Math.max(y,0)-10*sstep(0,-60,y)*sstep(30,0,a)),back=y>18?Math.exp(-(((x+6)/38)**2)-(((r-226)/36)**2))*sstep(18,46,y):0;li=Math.max(li,.22*sstep(56,71,a)*sstep(40,0,y)*sstep(276,230,r));li*=1-.95*back;
  let bl=Math.max(lerp(.35,.4,sstep(-20,20,y))*sstep(268,295,r),.4*sstep(-12,48,y)*sstep(228,266,r))*(1-back*.8);bl=Math.max(bl,.6*sstep(20,60,y)*sstep(40,62,a)*sstep(205,240,r));
  c=mix(mix(C.mint,C.lilac,li*.92),mix(C.blue,hex('#adb4d6'),.6),bl);c=mix(c,hex('#c4c0e2'),.6*sstep(284,296,r)*sstep(30,0,y));c=mix(c,C.lilac,.22*Math.exp(-((x/16)**2)-(((r-250)/11)**2))*(y<0));
  if(y>8)c=mix(c,hex('#c3bfe2'),.72*sstep(.6,1,hyp(x/70,(r-224)/64))*sstep(8,30,y));
  if(y<0){const b=Math.exp(-((((a-51.5)/14)**2)+(((r-268.5)/8.8)**2))*1.0);c=mix(c,C.blush,.88*b*sstep(-16,-36,y));const ey=eyeD(x,r);if(ey<9){const up=sstep(247,236,r)*sstep(54,42,a);c=mix(c,C.mintHi,.6*up*near(ey-3.2,2.4));c=mix(c,hex('#93b4ac'),.5*up*near(ey-7,1.5));c=mix(c,hex('#5d6a70'),.55*sstep(1.6,-.2,ey));}
    if(r>255&&r<284&&a<20){c=mix(c,hex('#3f4350'),.95*near(mouthD(x,r),1.05));c=mix(c,hex('#3f4a55'),.9*near(nos(a,r),.75));}
    for(const[sx,sr,q]of[[-51,266.8,1.6],[-47.5,268.6,1.2],[50,266.8,1.9]])c=mix(c,C.pale,.8*sstep(q*1.3,q*.5,hyp(x-sx,(r-sr)*1.3)));}
  for(const[sx,sr,rx,rr,t,s]of spots)if(s*y>0){const u=x-sx,v=r-sr,p=hyp((u*Math.cos(t)-v*Math.sin(t))/rx,(u*Math.sin(t)+v*Math.cos(t))/rr);c=mix(c,C.pale,.82*sstep(1.15,.8,p));}
  if(y>0&&r<215&&r>178&&a>8){const n=noise(x*.16+9,y*.16,r*.16);c=mix(c,mul(C.lilac,.86),.35*sstep(.22,.34,n)*li);}
  if(e<fc&&e<9){const[u,v]=earUV(x,y),hs=u>68?sdPoly(hollowP,u,r):9,front=v>1.2*Math.sin(clamp((u-66)/42)*PI)-1.2,tip=sstep(74,100,u);let d=mix(mix(C.mint,C.blue,.28),mix(C.lilac,C.pink,.45),front?tip*.75:.15+.85*sstep(70,92,u)*sstep(268,244,r));
    if(front){d=mix(d,C.blue,.35*sstep(258,268,r)*sstep(88,74,u));d=mix(d,C.pink,.92*sstep(.5,-2.5,hs));const hl=hollowL(u,r);d=mix(d,C.purple,.75*sstep(9,1,hl)*sstep(.5,-1.5,hs)*sstep(104,92,u));d=mix(d,mix(C.blue,C.mint,.35),.95*sstep(.8,-.8,hyp(u-77,r-255)-5.4));d=mix(d,mix(C.blue,C.mint,.35),.6*sstep(84,72,u)*sstep(-1,-3,hs));d=mix(d,C.ink,.8*near(hl,1)*sstep(105,99,u));d=mix(d,mul(C.blue,.55),.75*near(swirlL(u,r),.75));}
    c=mix(d,c,sstep(-2.5,2,e-fc));}
  const J=abs(e-fc);if(e<4&&fc<4&&y<14)c=mix(c,mul(C.blue,.55),.5*sstep(2.2,.3,J)*sstep(238,250,r));
  if(fe<fc&&fe<9){let d=mix(mix(C.mint,C.lilac,sstep(180,154,r)*.95),hex('#ecc6b2'),sstep(74,81,a)*sstep(150,160,r));d=mix(d,mul(C.blue,.9),.3*sstep(36,39,a-(196-r)*.35)*sstep(166,182,r));c=mix(d,c,sstep(-3,3,fe-fc));}
  if(r>184&&r<201&&y<0){const l=Math.min(pl([[38.8,184],[39,191],[38.4,197.5]])(a,r),pl([[29,184],[27,188.5],[24.6,192]])(a,r));c=mix(c,C.ink,.42*near(l,1));}
  return c;};
part('Head','Skin',()=>(lit(head,[-116,116,-96,74,142,340],.72,headCol)));
// eyes: their own shining shell in the socket
const eyeF=(x,y,r)=>{if(y>-6)return 9;const e=eyeD(x,r),h=skull(x,y,r)+(5.6-3.4*sstep(22,50,abs(x)));const dome=4.3*clamp(1-((abs(x)-37.4)/19)**2-((r-247)/19)**2);return smax(smax(h-1.3-dome,-(h+5),.5),e-.5,1.2);};
part('Eyes','Eye',()=>clay(eyeF,[-60,60,-76,-6,224,270],.42,(x,y,r)=>{const s=x<0?-1:1,a=abs(x),e=eyeD(x,r),u=x-s*37.4;let c=mix(hex('#38262f'),hex('#4d333c'),sstep(236,250,r));c=mix(c,hex('#9a6240'),.95*sstep(249,261,r+.22*(a-37)));c=mix(c,hex('#d08e5a'),.35*sstep(255,261,r)*sstep(34,46,a));
  const arc=sstep(236,244,r)*sstep(262.5,257,r)*sstep(39,49,a+(r-250)*.45);c=mix(c,hex('#5a3220'),.8*near(e+4.6,.8)*arc);c=mix(c,hex('#f7dfa8'),.8*near(e+2.7,.95)*arc);c=mix(c,hex('#1d161c'),sstep(-1.9,-1.1,e));
  const H=(dx,dr,rx,rr,t)=>{const p=u-dx,q=r-dr;return hyp((p*Math.cos(t)-q*Math.sin(t))/rx,(p*Math.sin(t)+q*Math.cos(t))/rr);};
  c=mix(c,[1,1,1],sstep(1.12,.88,H(-5.8,240.2,4.7,3.3,.62)));c=mix(c,[1,1,1],sstep(1.2,.8,H(4.1,241.8,1.7,1.25,0)));c=mix(c,hex('#ffe3c4'),.9*sstep(1.3,.7,H(6.4,254,1.15,1.15,0)));return c;}));

const colTop=c=>292.4+7*c+.6*c*c,colBot=c=>309.6+5.2*c+12.4*c*c;
const colP=(x,y)=>{const X=x/48.6,Y=-(y-1.4)/42.2,q=hyp(X,Y);return[q,Math.atan2(X,Y),q?Y/q:1];};
// ================= sweater
const chest=rows([[309,0,38,-31,36],[314,0,45,-35.5,41],[325,0,47.5,-38,42.5],[335,0,48.5,-41,43.8],[345,0,49.5,-43.5,45],[355,0,51.5,-47,47],[365,0,55,-50,49],[380,0,60.5,-52.5,51],[400,0,65,-51.5,51]],2.1,2.1);
const T=(a,r)=>(a-40)*.757+(r-335)*.653,PP=(a,r)=>(a-40)*.653-(r-335)*.757;            // along the arm, across the arm
const arm=limb([[38,8,335,26],[60,10,351,27.6],[80,12.5,368,29.3],[94,13.5,380,29.8],[104,13.5,388,27]]);
const psi=(a,y,r)=>Math.atan2(y-12.5,PP(a,r));
const YS=starPoly([76.9,343.9],10.6,17),CS=starPoly([104,364.6],9.3,13),SS=starPoly([84.5,389.4],8.6,15),STARS=[[YS,76.9,343.9],[CS,104,364.6],[SS,84.5,389.4]];
const OS=starPoly([0,0],8.8,180);const starD=(a0,y,r0)=>{const t=T(a0,r0),p0=PP(a0,r0),R=hyp(p0,(y-12.5)*1.1),th=Math.asin(clamp(p0/(R||1),-1,1)),g=abs(th)<.87?Math.sin(th):Math.sign(th)*(.764+(abs(th)-.87)*.645),p=R*g,sy=R*(PI/2-abs(Math.atan2(p0,(y-12.5)*1.1)-0))*0+R*Math.atan2((y-12.5)*1.1,p0),so=p0>0&&hyp(sy,t-31.5)<13?sdPoly(OS,(t-31.5),sy):9,a=40+t*.757+p*.653,r=335+t*.653-p*.757;let b=so,k=0;STARS.forEach(([p,cx,cr],i)=>{if(hyp(a-cx,r-cr)<14){const d=sdPoly(p,a,r);if(d<b){b=d;k=i;}}});return[b,k];};
const sleeve0=(a,y,r)=>arm(a,12.5+(y-12.5)*1.1,r)/1.05;
const sleeve=(a,y,r)=>{let d=sleeve0(a,y,r);if(abs(d)>8)return smax(d,T(a,r)-88,9);const t=T(a,r),p=psi(a,y,r);d+=.9*Math.exp(-(((t-16.5)/2)**2))+.9*Math.exp(-(((t-47)/2)**2));d-=.95*Math.sin(p*8+t*.05)*sstep(66,86,t);d-=.2*Math.cos(p*36)*(1-sstep(80,87,t));d-=.8*Math.sin(p*3+1)*sstep(20,34,t)*sstep(60,40,t);const[s]=starD(a,y,r);d-=.95*sstep(.5,-.5,s);return smax(d,t-88,9);};
const sweater=(x,y,r)=>{const a=abs(x);let c=chest(x,y,r);if(r>318&&abs(c)<3)c-=.25*Math.cos(x*2*PI/4.7);const s=a>18?sleeve(a,y,r):20;return smin(c,s,3.2);};
const knitCol=(x,y,r)=>{const a=abs(x),c0=chest(x,y,r),s0=a>18?sleeve0(a,y,r):20;let c;
  if(s0<c0-.3){const t=T(a,r),p=psi(a,y,r),cr=sstep(16,17,t)*sstep(47.5,46.5,t);c=mix(C.honey,C.cream,cr);const g=.5-.5*Math.cos(p*36);c=mix(c,cr>.5?C.creamD:C.honeyD,.36*sstep(.62,.98,g));c=mix(c,cr>.5?C.creamD:C.honeyD,.22*sstep(.1,.45,noise(x*.09,y*.09,r*.09)));
    for(const t0 of[16.5,47]){const k=t-t0;c=mix(c,C.line,.62*near(k,.65));c=mix(c,C.line,.6*(abs(k)<2.6)*sstep(.55,.8,Math.cos(p*30)));}
    const[s,k]=starD(a,y,r);if(s<3){c=mix(c,k===0?hex('#f0bd6c'):k===1?hex('#f3e0b6'):hex('#ecca9f'),sstep(.4,-.4,s));c=mix(c,C.line,.72*near(s,.75));}
    c=mix(c,C.honeyD,.45*sstep(74,87,t)+.35*sstep(372,398,r));}
  else{c=mix(C.cream,C.creamD,.5*sstep(.5,.95,.5-.5*Math.cos(x*2*PI/4.7))*(y<0||a>30));if(y>0&&a<=30){const w=8.6,u=((x/w+.5)%1+1)%1-.5,v=(((r-abs(u)*w*1.15)/7.2)%1+1)%1;c=mix(C.cream,C.creamD,.8*near((v-.5)*7.2,.85));c=mix(c,C.creamD,.5*near((.5-abs(u))*w,.6));}
    const[,,cc]=colP(x,y),un=r-colBot(cc);c=mix(c,mix(C.creamD,C.line,.35),.75*sstep(5,.5,un));}
  if(abs(s0-c0)<3&&s0<6&&r>316)c=mix(c,C.line,.6*sstep(2,.2,abs(s0-c0)));return c;};
part('Sweater','Cloth',()=>(lit(sweater,[-126,126,-60,58,294,414],.8,knitCol)));
const cuff=(x,y,r)=>{const a=abs(x),t=T(a,r),p=PP(a,r),q=y-9.5,g=Math.atan2(q,p);return smax(hyp(p*1.0,q)-(18.4+1.3*Math.sin(clamp((t-85)/17)*PI))-.36*Math.cos(g*22),abs(t-93.2)-8.4,4);};
const cuffCol=(x,y,r)=>{const a=abs(x),g=Math.atan2(y-9.5,PP(a,r)),t=T(a,r);let c=mix(C.honey,C.honeyD,.8*sstep(.72,.98,.5-.5*Math.cos(g*22)));return mix(c,C.line,.5*sstep(87.5,85.5,t)+.4*sstep(99.5,101.5,t));};
part('Cuffs','Cloth',()=>(lit(cuff,[-136,136,-15,34,368,418],.6,cuffCol)));

// ================= hands
const palmF=(a,y,r)=>{const u=(a-123.5)*.66+(r-404.5)*.75,w=(a-123.5)*.75-(r-404.5)*.66,k=hyp(u/12.5,w/8.2,(y-7)/13.8);return(k-1)*8.2;};
const H=[cone([106,9.5,391],[119,8,402],10,9.6),cone([127.5,-2.2,409],[137.3,-4,421.4],5.3,5.1),cone([130.5,7,408],[141,7.2,418.6],5.4,5.2),cone([129,15.3,407],[139,17,416.6],4.8,4.6),cone([114.5,0,403],[115.6,-7.5,413],5.6,5.2),cone([115.6,-7.5,413],[116.2,-9.6,420.3],5.2,4.7)];
const handF=(x,y,r)=>{const a=abs(x);let d=smin(palmF(a,y,r),H[0](a,y,r),6),g=Math.min(H[1](a,y,r),H[2](a,y,r),H[3](a,y,r));g=smin(smin(H[1](a,y,r),H[2](a,y,r),.6),H[3](a,y,r),.6);d=smin(d,g,3.2);return smin(d,smin(H[4](a,y,r),H[5](a,y,r),1),3);};
part('Hands','Skin',()=>(lit(handF,[-152,152,-22,30,376,434],.55,(x,y,r)=>{const a=abs(x),u=(a-123.5)*.66+(r-404.5)*.75;let c=mix(C.mint,C.lilac,.78*sstep(0,19,u));c=mix(c,C.lilac,.55*sstep(411,420,r)*sstep(124,118,a));c=mix(c,C.blue,.5*sstep(16,24,y)+.35*sstep(405,398,r)*0);const g=[1,2,3].map(i=>H[i](a,y,r)).sort((p,q)=>p-q);c=mix(c,C.ink,.75*sstep(1.6,.2,g[1]-g[0])*sstep(4,9,u));return mix(c,C.purple,.4*sstep(2,-6,(a-123.5)*.75-(r-404.5)*.66)*(y>0));})));

// ================= overalls
const trunk=rows([[338,0,47,-43.5,45],[345,0,50,-46.5,47.5],[352,0,52.5,-49,49],[361,0,56,-51,50.5],[370,0,59.5,-52.6,51.8],[380,0,63,-53.6,53],[390,0,66,-54,53.6],[400,0,68,-54.2,54],[410,0,69.3,-53.2,53.6],[420,0,70.2,-51.3,52.8],[430,0,70.2,-48.8,51.3],[439,0,68,-45,48],[446,0,64.5,-40,43],[451.5,0,54,-31,34],[455,0,38,-19,23]],2.1,2.15);
const legT=[[436,34,30,-36,44],[446,34.7,33.3,-32.5,44],[456,34.8,33,-28.5,41],[465,34.5,31.6,-26,38.5],[475,34.2,30,-23.5,37],[484,34,28.6,-21.3,36.3],[494,33.8,27,-17,33]];
const SH=r=>-13*sstep(436,466,r);                                                        // his right leg stands forward
const legL=rows(legT),legR=rows(legT.map(q=>[q[0],q[1],q[2],q[3]+SH(q[0]),q[4]+SH(q[0])]));
const bibF=closed([[-20,343],[0,343.2],[20,343],[36,343.3],[39,346.5],[41,353],[45,362.5],[49.5,371.5],[55.5,380],[63,386],[78,389],[80,430],[80,470],[0,472],[-20,472]],3),bibB=closed([[-20,349],[0,349.2],[20,349],[37,349],[40.3,352],[42.3,360],[46,370],[52,380],[61,386],[78,389],[80,430],[80,470],[0,472],[-20,472]],3);
const mask=(x,y,r)=>{if(r>395)return -9;const t=sstep(-14,14,y),a=abs(x);return t<=0?sdPoly(bibF,a,r):t>=1?sdPoly(bibB,a,r):lerp(sdPoly(bibF,a,r),sdPoly(bibB,a,r),t);};
const pocketP=closed([[-26.6,359.2],[-13,359],[0,359],[13,359],[26.6,359.2],[27,368],[27,378],[25,385.5],[18,391],[8,393.2],[0,393.6],[-8,393.2],[-18,391],[-25,385.5],[-27,378],[-27,368]],2);
const patchP=closed([[29.5,460],[31.5,457.6],[41,458.2],[51,457.5],[53,460],[52.4,469],[53,478],[50.6,480.4],[41,479.8],[32,480.6],[29.8,478],[30.3,469]],2);
const hipL=pl(smoothLine([[44.2,402.5],[46.7,410],[51.5,418.3],[58.5,424.3],[67,427.3]])),hipL2=pl(smoothLine([[40,404.5],[42,412],[47.5,422],[55.5,428.8],[65,432]])),flyL=pl(smoothLine([[8.5,409],[8.6,423],[6.2,430.5],[0,436.5]])),seatF=pl(smoothLine([[-28,443],[-17,449],[0,452],[17,449.4],[28,444]])),seatB=pl(smoothLine([[-27,453.5],[-12,456.5],[0,457.5],[12,456.8],[27,454.5]])),kneeB=pl([[18.5,473],[27,475.5],[37,475.8]]),kneeB2=pl([[21,476.8],[31,478.4]]);
const legOf=r=>sstep(408,474,r);
const ribs=(x,y,r)=>{const L=legOf(r),cx=(x<0?-34.4:34.4)*L,cy=lerp(0,x<0?-5:8,L),nx=(x-cx)/lerp(69,31,L),ny=(y-cy)/lerp(53,31,L),k=abs(nx)-abs(ny),w=sstep(.02,.12,abs(k));const g=r>446?lerp(1,33/legL.get(Math.min(r,490))[1],sstep(446,462,r)):1,x0=x<0?-34.4:34.4,y0=x<0?-5:8;return[k>0?y0+(y-y0)*g:x0+(x-x0)*g,w];};
// everything that lies on the overalls: [height, darkness of a line, 0 cloth 1 pocket 2 patch]
const pat=(x,y,r)=>{const a=abs(x);let h=0,d=0,k=0;const F=y<0;const[s,w]=ribs(x,y,r),m=mask(x,y,r);let rb=.5+.5*Math.cos(s*2*PI/4.45);
  const wt=sstep(-14,14,y),w1=lerp(400-6*(x/68)**2,396-2.5*(x/68)**2,wt),w2=w1+lerp(8,8.8,wt);const st=(c,s,o=.55)=>{d=Math.max(d,o*near(c,.55)*dash(s));};
  if(r>386&&r<414){const q=Math.min(abs(r-w1),abs(r-w2));d=Math.max(d,.85*near(q,.75));h-=.7*Math.exp(-((q/.9)**2));if(r>w1&&r<w2)h+=.6;}
  if(r<w1-1){if(m>-6){st(m+3.4,r+x*.6);h+=.35*sstep(-3,-2.4,m);d=Math.max(d,.5*sstep(-1.4,-.2,m));}}
  if(F&&r>354&&r<398&&a<32){const p=sdPoly(pocketP,x,r);if(p<3){k=sstep(.3,-.3,p);h+=1.5*k;d=Math.max(d,.85*near(p-.2,.8));d*=p<-1?0:1;st(p+3.6,abs(p+3.6)<1.5?(abs(x)>22?r:x):0);}}
  if(r>w2&&r<436&&a>36){const q=hipL(a,r);d=Math.max(d,.85*near(q,.85));h-=.9*Math.exp(-((q/1)**2));const q2=hipL2(a,r);d=Math.max(d,.4*near(q2,.6)*dash(r,4));}
  if(F&&r>w2&&r<457&&a<12){d=Math.max(d,.75*near(x+1.2,.75)*sstep(456,452,r),.6*near(flyL(x,r),.7));h-=.6*Math.exp(-(((x+1.2)/.9)**2));}
  if(r>434&&r<462){const q=F?seatF(x,r):seatB(x,r);d=Math.max(d,(F?.12:.75)*near(q,F?1.7:1));h-=(F?.2:.7)*Math.exp(-((q/2.2)**2))-.35*Math.exp(-(((q-4)/2.5)**2));}
  if(!F&&r>468&&r<482){const q=Math.min(kneeB(a,r),kneeB2(a,r));d=Math.max(d,.65*near(q,.8));h-=.8*Math.exp(-((q/1.4)**2));}
  const front=y<(x<0?-6:7);
  if(front&&r>452&&r<486&&a>25&&a<58){const p=sdPoly(patchP,a,r);if(p<4){const q=sstep(.4,-.4,p);k=Math.max(k,2*q);h+=1.4*q;if(p<-1)d=0;d=Math.max(d,.85*near(p,.75));const side=Math.min(abs(a-41.3)-9,0)<abs(r-469)-11?a:r;d=Math.max(d,.7*(abs(p)<2.6)*sstep(.5,.75,Math.cos((side+1.2)*2*PI/6.6)));}}
  if(!F||y>7)if(r>459&&a>50){const q=y-(x<0?0:13);d=Math.max(d,.6*near(q,.6));}
  const plain=k>=1.5?0:w*(1-.75*d)*(k>0?.55:1);h+=.27*(rb-.5)*2*plain*sstep(-1,-3,m)*sstep(484,479,r);return[h,d,k,(1-rb)*plain];};
const over0=(x,y,r)=>{let d=trunk(x,y,r);if(r>428)d=smin(d,Math.min(legL(x,y,r),legR(-x,y,r)),9);return d;};
const overalls=(x,y,r)=>{let d=over0(x,y,r);if(abs(d)<5)d-=pat(x,y,r)[0];return smax(d,mask(x,y,r),1.4);};
const overCol=(x,y,r)=>{const[h,d,k,g]=pat(x,y,r);let c=C.brown;c=mix(c,C.brownD,.22*sstep(.35,.95,g));c=mix(c,C.brownL,.18*sstep(0,.5,noise(x*.05,y*.05,r*.05)));if(k>0)c=mix(c,k>1?C.patch:C.brownL,Math.min(1,k)*(k>1?1:.45));
  c=mix(c,C.brownD,.35*sstep(446,458,r)*sstep(16,2,abs(x)));c=mix(c,C.brownD,.25*sstep(476,486,r));c=mix(c,C.brownD,.4*sstep(-50,-20,-abs(x))*sstep(404,410,r)*sstep(3,1,hipL(abs(x),r)));return mix(c,C.line,d);};
part('Overalls','Cloth',()=>(lit(overalls,[-76,76,-60,60,338,498],.75,overCol)));
// turn-ups
const upT=[[480.6,34,28,-19,35.5],[483.5,34,30.4,-20.5,38],[487,34,30.2,-20.3,37.6],[490.5,34,28.3,-18.6,36],[494.5,34,28.8,-18.6,36.8],[498,34,28,-17.8,35.8],[501,33.8,25.8,-15.6,33.5],[503.2,33.6,21,-11,29]];
const upL=rows(upT,2,2,.9),upR=rows(upT.map(q=>[q[0],q[1],q[2],q[3]-13,q[4]-13]),2,2,.9);
const upShift=(x,y,r)=>r-1.6*clamp(((y-(x<0?-4:9))/28)**2)+.5*Math.sin(x*.21+y*.13);
const turnup=(x,y,r)=>{const q=upShift(x,y,r);let d=Math.min(upL(x,y,q),upR(-x,y,q));return d-.25*noise(x*.07,y*.07,r*.16);};
part('TurnUps','Cloth',()=>(lit(turnup,[-68,68,-38,44,476,508],.65,(x,y,r)=>{const q=upShift(x,y,r);let c=mix(C.turn,C.turnD,.55*sstep(2.6,0,abs(q-490.8)+1.5*noise(x*.08,y*.08,3)));c=mix(c,C.turnD,.4*sstep(.05,.4,noise(x*.06,y*.06,r*.2)));c=mix(c,C.line,.75*sstep(483,481.3,q)+.6*sstep(500.6,502.4,q));const s=x<0?1:14;if(abs(x)>40)c=mix(c,C.line,.55*Math.max(near(y-s,.6),near(y-s-4,.6))*sstep(486,488,r));return c;})));

// ================= boots. b(x>0,y) of his left one; the right one is the mirror, 13 pixels further forward
const shaft=rows([[494,32.5,18,-9.5,27.5],[504,32.5,18.3,-10,28],[514,32.5,18.6,-10.3,28.6],[524,32.6,19,-10.5,29.5],[530,32.6,19,-10.5,29.5]]);
const HD=[.34,-.94],along=(a,y)=>(a-41)*HD[0]+(y+8)*HD[1],across=(a,y)=>-(a-41)*HD[1]+(y+8)*HD[0];
const toe=(a,y,r)=>{const u=along(a,y)/20.3,v=across(a,y)/18,w=(r-523)/13.4;return(hyp(u,v,w)-1)*13.4;};
const capD=(a,y,r)=>along(a,y)-(.5-.62*(r-510));
const boot0=(a,y,r)=>smin(shaft(a,y,r),toe(a,y,r),6);
const LB=(x,y)=>[abs(x),x<0?y+13:y];
const wrink=(a,q,r)=>q>4?Math.min(abs(r-513-.16*(a-32)-.05*(q-20)),abs(r-517.5+.1*(a-32)))+3*sstep(9,16,abs(a-40)):9;
const bootUp=(x,y,r)=>{const[a,q]=LB(x,y);let d=boot0(a,q,r);if(abs(d)<4){d+=.55*Math.exp(-((wrink(a,q,r)/1.2)**2));d+=.8*Math.exp(-((capD(a,q,r)/1)**2))*sstep(6,2,abs(toe(a,q,r)));d-=.5*sstep(0,1.5,capD(a,q,r));if(r<512)d+=.8*Math.exp(-(((r-506.8-.5*Math.sin(a*.3))/1.3)**2))*(q<6);}return smax(d,r-529.5,1);};
const bootCol=(x,y,r)=>{const[a,q]=LB(x,y),k=capD(a,q,r),on=toe(a,q,r)<shaft(a,q,r)+3;let c=mix(C.boot,mix(C.boot,C.toe,.5),sstep(500,518,r)*sstep(12,-6,q-2*0));c=mix(c,mix(C.toe,C.boot,sstep(-9,1,q)),sstep(-.3,.5,k)*(on?1:0));c=mix(c,hex('#caa283'),.5*Math.exp(-((hyp(a-46,(r-515)*1.2)/6)**2))*sstep(0,2,k));c=mix(c,C.line,.85*near(k,.8)*(on?1:0));c=mix(c,C.line,.55*near(r-506.8,1)*(q<2)*sstep(50,44,a)*sstep(24,28,a));c=mix(c,C.line,.5*sstep(503.5,501,r));c=mix(c,C.line,.45*near(wrink(a,q,r),1));return mix(c,C.line,.7*sstep(526.2,528.4,r+.0*q));};
part('Boots','Leather',()=>(lit(bootUp,[-66,66,-46,34,492,532],.62,bootCol)));
const foot2=(a,y)=>{const h=hyp((a-32.6)/19.4,(y-10)/20.3)-1,t=hyp(along(a,y)/21.4,across(a,y)/19)-1;return smin(h*19.4,t*19,5);};
const sole=(x,y,r)=>{const[a,q]=LB(x,y);return smax(foot2(a,q)-.5*Math.sin(clamp((r-526)/7)*PI),abs(r-529.9)-3.6+.9*Math.exp(-(((q-8)/1.6)**2))*sstep(530,533,r),1.6);};
part('Soles','Leather',()=>clay(sole,[-68,68,-48,38,522,536],.6,(x,y,r)=>mix(C.sole,C.line,.8*near(r-526.6,.9))));
part('Laces','Leather',()=>{const b=new Bag(),f=Z(bootUp);for(const s of[1,-1])for(const r of[505.6,509.6]){const o=s<0?-13:0,q=[-100,-78,-56,-32].map((t,i)=>push(f,at(s*(32.5+19*Math.cos(t*PI/180)),9+19*Math.sin(t*PI/180)+o,r+[1.2,0,.2,1.6][i]),.5)),c=spline(q);b.tube(c,v=>1.05*Math.sqrt(Math.sin(PI*clamp(v,.05,.95))),10,24,()=>mix(C.toe,C.line,.25));}return b.out();});

// ================= collar
const collar=(x,y,r)=>{const[q,p,c]=colP(x,y),t=colTop(c),b=colBot(c),h=b-t,dr=(q-1)*45,rz=h*.31,rib=abs(((p*10/PI+.5)%1+1)%1-.5)*PI/10*45,g=.35*Math.cos(p*20)-1.1*Math.exp(-(((7.07-rib)/1.1)**2)),W=6.2;const roll=(z,o)=>{const u=(dr-o+W-g)/W,v=(r-z)/rz,k=hyp(u,v);return(k-1)*Math.min(W,rz);};
  let d=smin(roll(t+h*.29,-1),roll(t+h*.71,.6),3.4);d=Math.min(d,smax(abs(dr+10)-3.5,abs(r-(t+b)/2)-h*.36,3));return d;};
part('Collar','Cloth',()=>(lit(collar,[-56,56,-50,52,280,334],.66,(x,y,r)=>{const[q,p,c]=colP(x,y),t=colTop(c),b=colBot(c),u=(r-t)/(b-t),wob=.035*Math.sin(r*.45+Math.round(p*20/2/PI)*2),k=near(7.07-abs((((p+wob*.35)*10/PI+.5)%1+1)%1-.5)*PI/10*45,.75);let k2=hex('#f0c27a');k2=mix(k2,C.honeyD,.85*k);k2=mix(k2,C.honeyD,.42*Math.exp(-(((u-.51)/.09)**2)));k2=mix(k2,C.honeyD,.35*sstep(.1,-.4,c));if((q-1)*45<-7.5)k2=mix(k2,C.brownD,.75);k2=mix(k2,C.line,.55*sstep(.93,1.0,u));return k2;})));

// ================= straps, wire loops, buttons
const under=(x,y,r)=>Math.min(sweater(x,y,r),overalls(x,y,r)),underS=(x,y,r)=>smin(smin(chest(x,y,r),sleeve0(abs(x),y,r),lerp(13,6,sstep(316,340,r))),r>341?smax(over0(x,y,r),mask(x,y,r),1.4):20,3);
const strapCol=(base,edge,st)=>(u,v)=>{let c=base;c=mix(c,[1,.9,.7],st?0:.22*Math.exp(-(((u-.45)/.16)**2)));c=mix(c,edge,.85*sstep(st?.15:.22,st?.05:.08,Math.min(u,1-u)));if(st)c=mix(c,edge,.55*near((Math.min(u,1-u)-.24)*13,.5)*dash(v*90,5));return c;};
const ZS=Z(underS);
part('Straps','Cloth',()=>{const b=new Bag();for(const s of[1,-1]){const P=[[38.6,-46,340],[39.2,-42,330],[40,-36,319],[40.8,-25,311.5],[40.8,-8,307],[41,12,306],[40.4,28,309],[39.6,39,317],[37.6,44,328],[35.6,46.5,340],[34.6,47.5,348]].map(([x,y,r])=>at(s*x,y,r)),c=spline(P);strapOn(b,ZS,c,13.4,1.8,10,110,strapCol(mix(C.brown,C.brownD,.12),C.line,1),{off:.7});}return b.out();});
const strapPath=spline([[41,-49,409.5],[36,-51.5,403.5],[30,-53,397],[20,-54.5,387],[8,-55,375],[-5,-54,362.5],[-17,-50,348.5],[-27,-45,335],[-35,-39,323],[-39.5,-28,313],[-41.5,-10,306],[-42,8,303.5],[-41.5,24,305],[-40.5,36,313],[-37,45,326],[-26,49,344],[-12,52,363],[4,54,378],[20,54,391],[34,52,401.5],[45,49,410]].map(q=>at(...q)));
const ZB=Z((x,y,r)=>{let d=smin(smin(chest(x,y,r)-(y<0?1.8:0)*sstep(310,342,r)*sstep(358,343,r),trunk(x,y,r),2.5),sleeve0(abs(x),y,r),12)-.2;d-=1.8*sstep(-4,-34,x)*sstep(362,344,r);if(r>350&&r<400&&y<0)d-=.9*sstep(4,-6,sdPoly(pocketP,x,r));return d;});
part('BagStrap','Leather',()=>{const b=new Bag();strapOn(b,ZB,strapPath,8.8,2.4,10,220,strapCol(C.strap,C.line,0),{off:.9});return b.out();});
part('Loops','Paint',()=>{const b=new Bag(),f=Z(underS);for(const s of[1,-1]){const c=push(f,at(s*38.6,-44,338.8),2),n=grad(f,...c,4),X=V.norm(V.cross([0,0,1],n)),Y=V.cross(n,X),q=closed([[-9.6,3.2],[-9.9,-1.6],[-7.6,-4.6],[0,-4.9],[7.6,-4.6],[9.9,-1.6],[9.6,3.2],[7,4.6],[0,4.4],[-7,4.6]],4).map(([x,r])=>V.add(c,V.add(V.mul(X,x),V.mul(Y,r-.1*s*x))));q.push(q[0],q[1]);b.tube(spline(q),()=>1.35,10,140,(u)=>mix(C.wire,C.line,.75*sstep(.62,.92,.5-.5*Math.sin(u*2*PI))));}return b.out();});
const stud=(b,f,x,y,r,R,off,cols)=>{const p=push(f,at(x,y,r),off),n=grad(f,...p,.5);lathe(b,[[0,-1.5],[R*.98,-1.4],[R*1.05,-.2],[R*.98,.9],[R*.8,1.35],[R*.72,1.0],[R*.66,1.5],[R*.42,2.3],[0,2.5]],p,(u,v,q)=>{const d=V.len(V.sub(q,V.add(p,V.mul(n,V.dot(V.sub(q,p),n)))))/R;return d<.62?cols[0]:mix(cols[2],cols[1],sstep(.72,.86,d));},{axis:n,nu:40,nv:44});};
part('Buttons','Leather',()=>{const b=new Bag(),f=Z(underS);for(const s of[1,-1])stud(b,f,s*34.6,-46,346.9,6.2,.6,[hex('#c08c5d'),hex('#a87549'),C.line]);return b.out();});

// ================= bag: one crescent that wraps his left hip
const bagS=rows([[389,0,24,-24,24],[391,0,30,-31,31],[395,0,34.5,-37.5,37.5],[402,0,38.3,-42,42],[410,0,40.8,-45,45],[418,0,42.4,-46.4,46.4],[427,0,43.8,-47.2,47.2],[435,0,43.4,-46.8,46.8],[441,0,40.5,-44,44],[446,0,34,-38,38],[449.5,0,25.5,-29.5,29.5],[452,0,13,-16,16]],2.8,2.8);
const BX=48,BY=4,UX=(x,y)=>Math.atan2((y-BY)/47,(x-BX)/44)*46;                              // way round the bag, 0 = straight out to his left, - = front
const faceP=closed([[-72,392],[-71.5,410],[-69.5,424],[-65,436],[-56,443.4],[-36,447.3],[0,448.2],[30,447],[48,442.8],[57,436],[62,424],[63.5,410],[65,392],[30,380],[-30,380]],3);
const flapP=closed([[-90,392],[-83,394.5],[-76,399.5],[-70,405.5],[-65,414],[-58,421.5],[-46,426],[-30,427.6],[0,428.6],[28,427.4],[44,424],[54,417],[60,408],[66,401],[74,398.5],[82,394],[90,391],[80,372],[0,370],[-80,372]],3);
const bagTop=(x,r)=>3*sstep(62,44,x)*sstep(404,392,r);
const bagO=closed([[33.4,402],[36,397.6],[45,396.4],[55,396.3],[63,394.6],[70,390.6],[77,388.4],[83.5,392.4],[88,402],[90,414],[92,428],[90,438],[82.5,447],[72,451.8],[60,450.8],[47.5,445.6],[39.5,436.5],[34.6,424],[32.8,413]],3);
const bagSide=closed([[-43,398],[-30,393],[0,391],[30,388],[50,391],[54.5,402],[55,418],[52,432],[44,443],[31,450],[12,453.5],[-8,453],[-24,449],[-36,441.5],[-43,430],[-45.5,415]],3); // seen from the side: a satchel with a round bottom
const bag0=(x,y,r)=>smax(smax(bagS(x-BX,y-BY,r),sdPoly(bagO,x,r)+.8,4),sdPoly(bagSide,y,r)+.8,5);
const bagPat=(x,y,r)=>{const u=UX(x,y),q=r-bagTop(x,r);return[u,sdPoly(faceP,u,r),sdPoly(flapP,u,q)];};
const bagF=(x,y,r)=>{let d=bag0(x,y,r);if(abs(d)<7){const[u,f,p]=bagPat(x,y,r);d-=2.7*sstep(1,-1.2,p);d-=.5*sstep(1,-1,f);d+=.9*Math.exp(-((f/1)**2))*(p>1)+.45*Math.exp(-(((p+3.8)/.9)**2))*(r>394);d+=.5*noise(x*.06,y*.06,r*.06);}return smax(d,sdPoly(bagO,x,r),1.5);};
part('Bag','Leather',()=>(lit(bagF,[24,102,-52,60,380,458],.66,(x,y,r)=>{const[u,f,p]=bagPat(x,y,r);let c=mix(C.tanD,C.tan,sstep(.8,-.8,f));if(p<1.5)c=mix(c,mix(C.tan,C.tanL,.45),sstep(.9,-.9,p));else c=mix(c,C.tanD,.65*sstep(7,1,p)*(f<0));c=mix(c,C.line,.85*near(p-.8,1));if(p>1)c=mix(c,C.line,.5*near(f,.8));
  const s=abs(u)>48?r*1.1:u;if(r>395)c=mix(c,C.line,.72*near(p+3.8,.7)*dash(s,5.2));if(p>2)c=mix(c,C.line,.72*near(f+4,.7)*dash(s,5.2));return mix(c,C.tanD,.25*sstep(.05,.45,noise(x*.05+4,y*.05,r*.05)));})));
part('BagStuds','Leather',()=>{const b=new Bag(),f=Z(bagF);stud(b,f,73.5,-38,414.8,4.6,.1,[C.tan,mix(C.tan,C.tanD,.4),C.line]);stud(b,f,74.5,41,415.5,4.6,.1,[C.tan,mix(C.tan,C.tanD,.4),C.line]);
  for(const[x,y,r,s]of[[40.6,-46,412.4,-1],[49,50,412.4,1]]){const fu=Z((a,b2,c)=>Math.min(bagF(a,b2,c),underS(a,b2,c))),o=push(fu,at(x,y,r),.4),n=V.norm(V.add(grad(fu,...o,2),[0,s*1.5,0]));const X=V.norm(V.cross([0,0,1],n)),Y=V.cross(n,X);const e=closed([[-5.4,7],[0,7.6],[5.4,7],[5.8,0],[4.4,-5.4],[0,-7.6],[-4.4,-5.4],[-5.8,0]],3);
    b.grid(e.length,14,(u,v)=>{const q=e[Math.round(u*e.length)%e.length],k=v<.35?v/.35:v<.65?1:(1-v)/.35,z=v<.35?-1.4:v<.65?lerp(-1.4,1.4,(v-.35)/.3):1.4+.5*(1-k*k);return V.add(o,V.add(V.add(V.mul(X,q[0]*Math.max(k,.001)),V.mul(Y,q[1]*Math.max(k,.001))),V.mul(n,z)));},(u,v)=>mix(mix(C.tanD,C.tan,.25),C.line,v>.3&&v<.72?.8:0),{closeU:true,capV:true});}
  return b.out();});

// ================= tail
const tailF=limb([[-3,34,427,15],[-8,47,429.5,19.6],[-17,58,433,17],[-24.5,70,437.8,12.4],[-31,80,442,9.6],[-37,87,444.2,6.2],[-42.5,91.5,443.8,3.4]]);
part('Tail','Skin',()=>(lit(tailF,[-52,20,14,100,406,458],.62,(x,y,r)=>{const u=-x;let c=mix(hex('#c5d6d6'),C.lilac,.75*sstep(-4,14,(u-8)*.5-(r-430)*.75));c=mix(c,C.blue,.55*sstep(436,450,r));c=mix(c,C.mint,.5*Math.exp(-((hyp(u-1,r-424)/9)**2)));for(const[a,b,p,q]of[[16.5,424,4.6,4],[24,434.5,2.3,3.4],[7,431,1.6,1.6]])c=mix(c,C.pale,.9*sstep(1.15,.75,hyp((u-a)/p,(r-b)/q)));return mix(c,hex('#c8f0d4'),.8*Math.exp(-((hyp(u-32,(r-440.5)*1.2)/4)**2)));})));

// ================= glowing stars: a full round star that shows five points from the front and from the side
const SF=starPoly([0,0],12.6,-103,.56);
const starUV=(a,y)=>[((a-84.3)-(y+87))/2*1.06,((a-84.3)+(y+87))*.7071];                          // u as the front and the side see it, v = through the star
const starF=(x,y,r)=>{const[u,v]=starUV(abs(x),y),o=hyp(u*1.41,v,r-177.4);if(o>25)return o-19;const s=sdPoly(SF,u,r-177.4)-1.4,q=clamp(-s/7);return smax(s,abs(v)-3-7*Math.sqrt(q+.002),1.6)*.9;};
part('Stars','Glow',()=>clay(starF,[-104,104,-108,-66,160,195],.5,(x,y,r)=>{const a=abs(x),uv=starUV(a,y),s=sdPoly(SF,uv[0],r-177.4),o=hyp(uv[0],r-177.4);let c=mix(C.star,C.starC,.9*sstep(8,2,o));const e=Math.max(-9,s);c=mix(c,hex('#ffe08f'),.55*sstep(-3,-.5,e));return mix(c,C.starE,.9*sstep(-.1,1.1,e));}));

const cu=(label,x,y,r,size,turn=0,high)=>({label,at:at(x,y,r).map(v=>v*K),size:size*K,turn,...(high===undefined?{}:{high})});
const crop={image:'../work/sheet_clean.png',k:K,ground:G};
M.done({closeups:[cu('face',0,-60,240,150),cu('face34',10,-40,240,170,35),cu('face_side',0,0,238,170,270),cu('hand_front',122,5,405,70),cu('hand_side',122,5,405,80,270),cu('bag_front',62,-20,415,90,20),cu('bag_side',70,4,415,120,270),cu('bib',0,-50,360,110),cu('collar_back',0,40,325,120,180),cu('whole_front',0,0,335,372),cu('whole_left',0,0,335,372,270),cu('whole_back',0,0,335,372,180),cu('boots',0,0,505,130,25),cu('laces',40,-5,508,50,250),cu('back34',0,0,400,280,145),cu('front34',0,0,360,330,-35),cu('tail',0,60,430,110,215)],
  match:[{...crop,crop:[185,138,310,402],cx:339.5,turn:0},{...crop,crop:[572,138,212,402],cx:682,turn:270},{...crop,crop:[860,138,310,402],cx:1015.5,turn:180}]});
