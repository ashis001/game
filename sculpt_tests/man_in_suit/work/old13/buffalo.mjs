// buffalo.mjs: demon buffalo head from the character sheet. Metres, faces -Y. f = forward (-y), X = |x|. The drawing shows it turned 50 degrees.
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,spline,mesh,grad,push,Bag,hex,lathe,scatter,sheet,cavity,brush,Model,settle} from './kit.mjs';
const [,,OUT,q]=process.argv,Q=+(q||1),M=new Model(OUT),TAU=Math.PI*2,mx=(a,b,t)=>V.mix(a,b,clamp(t)),G=(x,s)=>Math.exp(-((x/s)**2)),P=(X,f,z)=>[X,-f,z];
const C={hide:hex('#4a403a'),dark:hex('#1d1815'),deep:hex('#0d0a09'),light:hex('#7b6d61'),warm:hex('#5c4438'),nose:hex('#2a2422'),pink:hex('#7a5449'),hornL:hex('#c4b08c'),hornM:hex('#86725a'),hornD:hex('#120e0b'),gold:hex('#b08a48'),goldD:hex('#4d3717'),fur:hex('#2e2723'),furT:hex('#83756a')};
// ---------------- eye frame
const EYE=P(.116,.166,.512),EN=V.norm([.80,-.59,.06]),ET=V.norm(V.cross([0,0,1],EN)),EU=V.cross(EN,ET); // ET points to the nose side after the flip below
const T0=V.dot(ET,[0,-1,0])>0?ET:V.mul(ET,-1),TL=.42,EA=V.add(V.mul(T0,Math.cos(TL)),V.mul(EU,-Math.sin(TL))),EB=V.add(V.mul(EU,Math.cos(TL)),V.mul(T0,Math.sin(TL)));
const eyeL=(X,y,z)=>{const p=[X-EYE[0],y-EYE[1],z-EYE[2]];return[V.dot(p,EA),V.dot(p,EB),V.dot(p,EN)];};
const ax=(d,up=[0,0,1])=>{const a=V.norm(d),c=V.norm(V.cross(up,a));return[a,c,V.cross(a,c)];};
// ---------------- clay
const S=[ // shape, blend
 [ell(P(0,.05,.675),[.125,.13,.092]),0],[ell(P(0,.13,.61),[.125,.125,.13]),.08],[cone(P(0,.10,.575),P(0,.292,.305),.108,.076),.09],
 [ell(P(.045,.330,.288),[.058,.072,.066]),.05],[ell(P(.02,.352,.262),[.062,.052,.052]),.04],
 [ell(P(.022,.285,.180),[.052,.075,.036]),.03],[cone(P(.035,.24,.20),P(.075,.05,.32),.042,.092),.06],
 [ell(P(.085,.055,.42),[.068,.105,.125]),.06],[ell(P(.10,-.01,.55),[.075,.09,.11]),.08]];
const brow=cone(P(.062,.250,.508),P(.146,.182,.572),.029,.040),browT=cone(P(.142,.170,.575),P(.155,.095,.560),.034,.022),lidBall=sph(EYE,.041),ball=sph(EYE,.0342),cheek=cone(P(.108,.165,.450),P(.080,.285,.345),.026,.018),wing=cone(P(.040,.378,.330),P(.078,.345,.326),.017,.017),wing2=cone(P(.078,.345,.326),P(.092,.318,.292),.017,.012),nos=frameEll(P(.066,.376,.298),ax([.70,-.62,.30]),[.032,.026,.019]),nos2=cone(P(.080,.350,.290),P(.094,.322,.276),.010,.004);
const nA=cone(P(0,-.02,.57),P(0,-.385,.545),.165,.215),nB=cone(P(0,-.08,.42),P(0,-.265,.255),.18,.165),K=1/.84;
const neck=(x,y,z)=>smin(nA(x*K,y,z),nB(x*K,y,z),.18)*.92;
const zm=f=>.206+.010*Math.sin(clamp((f-.20)/.19)*Math.PI)+.004*sstep(.245,.20,f);
const face=(x,y,z)=>{const X=Math.abs(x),f=-y;let d=9;for(const[s,k]of S)d=smin(d,s(X,y,z),k);
  d=smin(d,brow(X,y,z),.020);d=smin(d,browT(X,y,z),.03);d=smin(d,cheek(X,y,z),.05);d=smin(d,wing(X,y,z),.018);d=smin(d,wing2(X,y,z),.014);
  const[a,b,c]=eyeL(X,y,z),r=Math.hypot(a,b,c);if(r<.13){d=smax(d,-ell([.028,.0,.034],[.026,.022,.022])(a,b,c),.03);d=smin(d,lidBall(X,y,z),.012);const w=.036,h=b>0?.0098:.0155,o=smax(Math.abs(b+.001)-h*(1-(a/w)**2),-c+.004,.003);d=smax(d,-o,.005);d=smax(d,-ball(X,y,z)+.0,.001);}
  if(Math.abs(d)<.03){ // folds and wrinkles, laid on top
    if(c>-.03&&r<.13){const an=Math.atan2(b,a),low=sstep(.35,-.5,b/Math.max(r,1e-4)),rr=r+.004*noise(X*60,y*60,z*60);d-=.0085*low*(G(rr-.052,.0055)+.9*G(rr-.069,.0065)+.8*G(rr-.088,.008))*sstep(.125,.095,r);d-=.004*sstep(.2,.8,b/Math.max(r,1e-4))*(G(rr-.047,.004)+.7*G(rr-.058,.004));}
    const wf=sstep(.05,.0,Math.abs(f-.27)-.03)*sstep(.10,.02,X);d-=.0019*wf*Math.sin((z-.55*f+.18*X)*190+2.2*noise(x*22,y*22,z*22))*sstep(.40,.45,z)*sstep(.56,.50,z); // bridge
    d-=.0052*sstep(.55,.60,z)*sstep(.72,.66,z)*sstep(.11,.05,X)*sstep(.1,.16,f)*Math.sin((X*1.1+z*.35)*150+3*noise(x*16,y*16,z*16)); // frown
    d-=.0042*sstep(.20,.24,f)*sstep(.35,.31,f)*sstep(.24,.27,z)*sstep(.42,.36,z)*sstep(.045,.07,X)*Math.sin((f*.8+z*1.0)*170+2.5*noise(x*20,y*20,z*20)); // side of the snout
    d-=.0032*noise(x*28,y*28,z*28)+.0015*noise(x*75,y*75,z*75);
    d+=.009*G(z-zm(f),.0055)*sstep(.196,.222,f);d-=.0035*G(z-zm(f)+.014,.008)*sstep(.21,.25,f);
    d+=.004*G(X,.004)*sstep(.36,.38,f)*sstep(.30,.27,z);}
  if(f>.27){d=smax(d,-nos(X,y,z),.007);d=smax(d,-nos2(X,y,z),.005);}
  return d;};
const all=(x,y,z)=>smin(face(x,y,z),neck(x,y,z)+.014*noise(x*9,y*9,z*9),.07);
const FL=[-.20,-.43,.10],FH=[.20,.075,.80];
const hideCol=(x,y,z)=>{const X=Math.abs(x),f=-y,p=[x,y,z],n=grad(all,x,y,z,.004);let c=mx(C.hide,C.light,.30*noise(x*11,y*11,z*11)+.18+.22*clamp(n[2]));c=mx(c,C.dark,.75*(1-cavity(all,p,.016)));c=mx(c,C.dark,.35*(1-cavity(all,p,.05)));c=mx(c,C.dark,.55*sstep(.1,-.8,n[2]));
  const nz=sstep(.325,.365,f+.12*(.30-z))*sstep(.20,.215,z);c=mx(c,C.nose,.8*nz);c=mx(c,C.light,.35*nz*clamp(n[2]));c=mx(c,C.warm,.5*sstep(.235,.20,z)*sstep(.2,.26,f));
  if(nos(X,y,z)<.006||nos2(X,y,z)<.003)c=mx(c,C.deep,.9);c=mx(c,C.deep,.85*G(z-zm(f),.006)*sstep(.20,.23,f));
  const[a,b,e]=eyeL(X,y,z),r=Math.hypot(a,b);if(e>-.01){c=mx(c,C.deep,.75*sstep(.052,.034,Math.hypot(a*.85,b*1.25)));c=mx(c,hex('#7c2410'),.38*sstep(.050,.024,Math.hypot(a*.8,b*1.3)));}
  return mx(c,C.dark,.6*sstep(.02,-.06,f));};
const biggest=m=>{const n=m.p.length/3,r=new Int32Array(n).map((_,i)=>i),f=i=>{while(r[i]!==i)i=r[i]=r[r[i]];return i;};for(let i=0;i<m.f.length;i+=4)for(let k=1;k<4;k++)r[f(m.f[i])]=f(m.f[i+k]);const c=new Map();for(let i=0;i<n;i++)c.set(f(i),(c.get(f(i))||0)+1);const b=[...c].sort((x,y)=>y[1]-x[1])[0][0],q=[];for(let i=0;i<m.f.length;i+=4)if(f(m.f[i])===b)q.push(m.f[i],m.f[i+1],m.f[i+2],m.f[i+3]);return{...m,f:new Int32Array(q)};}; // drops crumbs of clay
M.part('Head','Hide',()=>biggest(mesh(all,FL,FH,.0013*Q,1)),hideCol);
M.part('Neck','Hide',()=>mesh((x,y,z)=>all(x,y,z)+.002,[-.27,-.10,-.04],[.27,.76,.90],.0045*Q,1),()=>C.deep);
// ---------------- eyes: burning coals
M.part('Eyes','Glow',()=>{const b=new Bag();for(const s of[-1,1])b.grid(72,40,(u,v)=>{const t=v*Math.PI,a=u*TAU*s,r=.0338;const l=[Math.sin(t)*Math.cos(a)*r,Math.sin(t)*Math.sin(a)*r,Math.cos(t)*r],w=V.add(EYE,V.add(V.add(V.mul(EA,l[0]),V.mul(EB,l[1])),V.mul(EN,l[2])));return[w[0]*s,w[1],w[2]];},(u,v)=>{const r=v*Math.PI*.0338*1.25,n=.0016*noise(Math.cos(u*TAU)*5,Math.sin(u*TAU)*5,v*30);let c=mx([.95,.55,.10],[.85,.20,.006],sstep(.002,.0075,r+n));c=mx(c,[.42,.030,.001],sstep(.0065,.013,r+n));c=mx(c,[.05,.003,.001],sstep(.0125,.020,r+n));return mx(c,[.004,.001,.001],sstep(.021,.030,r));},{closeU:true});return b.out();});
// ---------------- horns: flattened, deep growth rings at the root, smooth and dark at the tip
const HP=[P(.05,.045,.672),P(.16,0,.675),P(.28,-.026,.652),P(.395,-.065,.672),P(.472,-.115,.752),P(.482,-.131,.868),P(.41,-.127,.972),P(.262,-.089,1.052)],hs=spline(HP),HR=spline([.080,.086,.078,.073,.060,.047,.030,.001].map(v=>[v])),hr=v=>Math.max(.0008,HR(v)[0])/1.34;
const RG=[];{const r=rng(11);let v=.12;while(v<.62){RG.push([v,.004+.006*r(),(.35+1.0*r()*r()+.2)*sstep(.66,.35,v)]);v+=.016+.030*r()*(r()+.4)+.03*sstep(.35,.6,v);}}
const ringH=(v,a)=>{const w=v+.005*Math.sin(a*2+1)+.007*noise(Math.cos(a)*2,Math.sin(a)*2,v*14);let h=0;for(const[r,s,k]of RG)h+=k*(G(w-r-.004,s*1.3)-.9*G(w-r+.004,s*.7));return h;};
M.part('Horns','Leather',()=>{const b=new Bag();for(const s of[-1,1])b.tube(t=>{const p=hs(t);return[p[0]*s,p[1],p[2]];},hr,128,Math.round(760/Q),(u,v,p)=>{const a=u*TAU,h=ringH(v,a),up=Math.sin(a);let c=mx(C.hornL,C.hornM,sstep(.18,.52,v)+.35*noise(u*16,v*24,3));c=mx(c,C.hornD,sstep(.40,.80,v)*.95);c=mx(c,C.hornD,.88*sstep(.55,-.35,up+.35*noise(u*20,v*30,7))*sstep(.8,.5,v));c=mx(c,C.hornD,.75*clamp(-h));c=mx(c,C.hornL,.30*clamp(h));c=mx(c,C.hornD,.45*sstep(.1,.5,noise(u*70,v*7,9)));return mx(c,C.hornM,.22*sstep(.45,.95,up)*sstep(.5,.7,v)*sstep(.9,.75,v));},{up:[0,0,1],flat:1.34,mod:(u,v)=>{const a=u*TAU;return 1+.060*ringH(v,a)+.020*noise(Math.cos(a)*3,Math.sin(a)*3,v*16)+.012*noise(Math.cos(a)*14,Math.sin(a)*14,v*5)*sstep(1,.7,v)+.05*Math.max(0,Math.cos(a*2))*sstep(.8,.4,v);}});return b.out();});
// ---------------- ears: hanging cups, the right one torn
const eR=P(.150,-.005,.530),eT=P(.385,-.122,.462),eM=P(.275,-.045,.515),eq=t=>V.add(V.add(V.mul(eR,(1-t)**2),V.mul(eM,2*t*(1-t))),V.mul(eT,t*t)),eW=V.norm([.10,-.12,.98]),eN=V.norm([.10,-.93,-.34]);
const ear=(torn,inn)=>(s,v)=>{const k=2*s-1,w=.066*Math.pow(Math.sin(Math.PI*Math.pow(clamp(v*.985+.012),.62)),.8)+.012*(1-v);let W=w*(k<0?1.0:.95);if(torn&&k<0)W*=1-.62*G(v-.62,.030)-.30*G(v-.80,.022)+.10*G(v-.55,.03);W*=1+.03*noise(v*14,k*3,torn?5:9);const cup=.052*Math.pow(1-v,.55)*(1-k*k)*(v<.05?1:1),c=eq(v);return V.add(c,V.add(V.mul(eW,k*W*(inn?.88:1)),V.mul(eN,-cup+(inn?.0052+.004*(1-k*k):0))));};
const flip=(s,p)=>s<0?[-p[0],p[1],p[2]]:p;
M.part('Ears','Hide',()=>{const b=new Bag();for(const s of[-1,1]){sheet(b,(u,v)=>flip(s,ear(s<0,0)(u,v)),.008,60,160,(u,v)=>mx(C.hide,C.dark,.3+.6*noise(u*6,v*9,2)));sheet(b,(u,v)=>flip(s,ear(s<0,1)(u,v*.95+.01)),.003,60,160,(u,v)=>{const e=Math.min(u,1-u)*2;let c=mx(C.dark,C.pink,sstep(-.1,.75,e)*sstep(1.05,.6,v)*sstep(.0,.22,v));return mx(c,C.dark,.5*Math.max(0,Math.sin(u*TAU*3+v*3))*sstep(.7,.2,v)+.25*noise(u*9,v*20,4));});}return b.out();});
// ---------------- nose ring
M.part('Ring','Metal',()=>{const b=new Bag(),c=P(0,.402,.248),an=-.16,x=[Math.cos(an),Math.sin(an),0],z=V.norm([.0,.42,1]),R=.058;b.tube(t=>{const a=t*TAU;return V.add(c,V.add(V.mul(x,Math.cos(a)*R),V.mul(z,Math.sin(a)*R)));},v=>.0088,40,260,(u,v,p)=>mx(C.gold,C.goldD,.35+.8*noise(p[0]*70,p[1]*70,p[2]*70)),{up:V.cross(x,z),loop:true,mod:(u,v)=>1+.05*noise(u*5,v*40,2)});return b.out(true);});
// ---------------- fur
const far=(p,s)=>{let m=9;for(let i=0;i<=14;i++){const t=i/28,c=hs(t);m=Math.min(m,V.len(V.sub([Math.abs(p[0]),p[1],p[2]],c))-hr(t)*1.2);}return m>s;};
const tone=(k,l=0)=>v=>mx(mx(C.deep,C.fur,sstep(0,.35,v)),C.furT,(sstep(.35,1,v)*.55+l)*k);
M.part('FurNeck','Hair',()=>{const b=new Bag(),R=rng(3),m=mesh(all,[-.27,-.09,-.04],[.27,.76,.90],.0040,1);scatter(b,all,m.p,.0092*Math.sqrt(Q),p=>{const f=-p[1],X=Math.abs(p[0]);if(f>.075||!far(p,.0))return null;if(f>-.02&&p[2]>.47&&X>.12)return null;const top=sstep(.10,.02,X)*sstep(.55,.68,p[2]),l=.074+.05*noise(p[0]*8,p[1]*8,p[2]*8)+.03*sstep(.3,.08,p[2]);return{dir:[p[0]*.8,.42+.5*top-.55*sstep(.45,.15,p[2]),-1+1.25*top],len:l,w:.0040+.0024*R(),lift:.16+.35*top,thick:.5,col:tone(.55+.5*R()+.9*noise(p[0]*14,p[1]*14,p[2]*14),.04+.25*Math.max(0,noise(p[0]*9+4,p[1]*9,p[2]*9)))};},R,{seg:7,ns:6,jitter:.45});return b.out();});
M.part('FurFace','Hair',()=>{const b=new Bag(),R=rng(7),m=mesh(all,[-.2,-.34,.1],[.2,.075,.80],.0024,1);scatter(b,all,m.p,.0036*Math.sqrt(Q),p=>{const f=-p[1],X=Math.abs(p[0]),z=p[2],[a,e,c]=eyeL(X,p[1],z);if(f>.335||(c>-.03&&Math.hypot(a,e*1.15)<.050+.050*R())||!far(p,.002))return null;if(z<.235&&f>.17)return null;const crest=sstep(.64,.74,z),jaw=sstep(.44,.28,z)*sstep(.17,.09,f),bridge=sstep(.13,.25,f);if(R()<.45*sstep(.10,.17,f)*sstep(.40,.46,z)||R()<.95*sstep(.17,.29,f+.05*sstep(.02,.09,X)*sstep(.42,.32,z)))return null;const l=lerp(lerp(.021,.034,crest),.045,jaw)*(1-.62*bridge)*(c>-.03?lerp(.5,1,sstep(.06,.13,Math.hypot(a,e))):1);return{dir:[p[0]*1.6*(1-.4*crest)+.3*Math.sign(p[0])*jaw,.75-.5*crest+.2*jaw,.45*(1-jaw)+.7*crest-1.1*jaw],len:l,w:lerp(lerp(.0020,.0012,bridge),.0036,Math.max(crest,jaw)),lift:.10+.05*crest+.10*jaw,thick:.35,col:tone(.7+.6*R(),.10*(1-crest))};},R,{seg:6,ns:6,jitter:.35,sink:-.0006});return b.out();});
M.part('Locks','Hair',()=>{const b=new Bag(),R=rng(21),r=(a,c)=>a+(c-a)*R(),lock=(p,d,l,w,k=1)=>{const o=push(all,p,-.004),n=grad(all,...o,.006),e=V.norm(d);b.lock(o,V.add(o,V.add(V.mul(e,l*.5),V.mul(n,l*.16))),V.add(o,V.add(V.mul(e,l),[0,0,-l*.06])),n,w,w*.5,tone(k,.04),{seg:12,ns:8,side:r(-.2,.2)});};
  for(let i=0;i<230;i++){const f=r(-.46,.06),x=r(-.055,.055)*(1+f*-.6);lock([x,-f,.86],[x*4+r(-.35,.35),.75+r(-.3,.3),.75+r(-.35,.35)],r(.05,.10)*(f<-.3?1.35:1),r(.0035,.007),r(.6,1.2));} // crest
  for(let i=0;i<190;i++){const t=R(),s=R()<.5?-1:1;lock([s*r(.0,.10),-lerp(.20,-.10,t),lerp(.12,.10,t)],[s*r(-.1,.3),r(-.1,.4),-1],r(.045,.10)*lerp(.75,1.25,t),r(.0035,.006),r(.5,1));} // beard
  for(let i=0;i<420;i++){const a=r(0,TAU),q=Math.sqrt(R()),ca=Math.cos(a),sa=Math.sin(a);lock([ca*.15*q,.255+sa*.15*q,lerp(.06,.16,q*R())],[-ca*.30*q,-sa*.30*q-.12,-1],r(.05,.15)*lerp(1.15,.7,q),r(.004,.008),r(.5,1.1));} // fringe under the neck
  for(let i=0;i<150;i++){const s=R()<.5?-1:1,t=R();lock([s*.17,-lerp(.10,-.03,t),lerp(.25,.48,t)],[s*.35,.55,-1],r(.045,.085),r(.0035,.006),r(.7,1.3));} // jaw ruff
  for(let i=0;i<70;i++){const s=R()<.5?-1:1,a=r(-1.2,1.2);lock([s*(.125+.01*R()),-.03-.05*Math.sin(a),.675+.07*a],[s*1,.15,.1*a+r(-.2,.2)],r(.025,.05),r(.0022,.004),r(.8,1.4));} // over the horn roots
  return b.out();});
M.part('Whiskers','Hair',()=>{const b=new Bag(),R=rng(31),r=(a,c)=>a+(c-a)*R();for(let i=0;i<120;i++){const s=R()<.5?-1:1,lip=i%4===0,p=push(all,lip?[s*.09,-r(.26,.35),r(.225,.26)]:[s*r(0,.06),-r(.22,.36),.12],-.001),n=grad(all,...p,.004),d=V.norm(V.add(n,[r(-.4,.4),r(-.4,.2),-.5])),l=r(.02,lip?.05:.045);b.tube(t=>V.add(p,V.add(V.mul(d,l*t),[0,0,-l*.35*t*t])),v=>.0007*(1-.85*v),5,8,()=>C.furT);}
  for(const s of[-1,1])for(let i=0;i<7;i++){const p=push(all,[s*r(.13,.17),-r(.17,.21),r(.58,.60)],0),d=V.norm([s*r(.7,1),r(-.6,-.2),r(.1,.4)]),l=r(.02,.05);b.tube(t=>V.add(p,V.add(V.mul(d,l*t),[0,0,-l*.3*t*t])),v=>.0007*(1-.85*v),5,8,()=>C.deep);}
  for(const s of[-1,1])for(let i=0;i<260;i++){const v=.02+.9*R(),k=R()<.5?r(0,.12):r(.80,1),o=flip(s,ear(s<0,0)(k,v)),d=V.norm(flip(s,V.add(V.mul(eW,k<.5?-.5:.5),[.7,-.35+r(-.3,.3),r(-.35,.1)]))),l=r(.012,.03);b.lock(o,V.add(o,V.mul(d,l*.5)),V.add(o,V.add(V.mul(d,l),[0,0,-l*.2])),[0,-1,0],.0016,.0008,tone(1),{seg:5,ns:6});}
  return b.out();});
const hs2=(pts,op,r,st)=>[-1,1].map(s=>brush(op,pts.map(([X,f,z])=>push(all,[s*X,-f,z],0)),r,st));
M.done({strokes:()=>({Head:[ // by hand: veins on cheek and snout, scowl lines, lip corner
 ...hs2([[.13,.17,.44],[.11,.22,.40],[.10,.26,.365],[.09,.29,.345]],'ridge',.0075,.0042),...hs2([[.11,.22,.40],[.12,.20,.36],[.115,.21,.325]],'ridge',.006,.0034),...hs2([[.14,.10,.47],[.145,.09,.42],[.135,.11,.37],[.125,.13,.33]],'ridge',.008,.0040),
 ...hs2([[.050,.250,.500],[.047,.235,.535],[.052,.215,.565]],'crease',.012,.006),...hs2([[.028,.255,.505],[.022,.24,.545],[.026,.215,.585]],'crease',.010,.0045),...hs2([[.090,.215,.535],[.115,.190,.565],[.140,.150,.600]],'crease',.010,.0045),
 ...hs2([[.075,.215,.225],[.082,.200,.205],[.080,.195,.185]],'crease',.010,.005),...hs2([[.085,.250,.33],[.090,.235,.285],[.086,.222,.245]],'crease',.012,.005),...hs2([[.095,.30,.345],[.105,.275,.31],[.098,.275,.27]],'crease',.010,.0045)]}),
 closeups:[{label:'face',at:[-.05,-.27,.42],size:.42,turn:50,high:.02},{label:'eye',at:[-.12,-.19,.51],size:.17,turn:50,high:.02},{label:'nose',at:[-.03,-.36,.27],size:.2,turn:50,high:.02},{label:'horn',at:[-.25,.02,.72],size:.42,turn:40,high:.05},{label:'ear',at:[-.26,.05,.5],size:.24,turn:50,high:0},{label:'behind',at:[0,.2,.55],size:.7,turn:215}],
 match:[{image:'../reference/sheet.png',crop:[40,18,229,281],k:.004,cx:175,ground:295,turn:50}],backdrop:[.17,.155,.13]});
