// lamp.mjs: temple oil lamp with a marigold garland on a carved stone. Small example that uses every kind of building block
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,cone,mesh,push,Bag,hex,lathe,scatter,brush,Model} from './kit.mjs';
const [,,OUT,q]=process.argv,Q=+(q||1),M=new Model(OUT),R=rng(5),rr=(a,b)=>a+(b-a)*R(),mx=(a,b,t)=>V.mix(a,b,clamp(t)),TAU=Math.PI*2;
const C={brass:hex('#c8923a'),dark:hex('#6b4316'),stone:hex('#8d8578'),moss:hex('#5f6b3c'),deep:hex('#4b453d'),org:hex('#f08a12'),yel:hex('#ffc02a'),red:hex('#b8420a'),leaf:hex('#4c7a2c'),oil:hex('#8a5a10')};
// 1. stone: clay carved with petals, chipped by noise
const stone=(x,y,z)=>{const r=Math.hypot(x,y),a=Math.atan2(y,x),p=Math.abs(Math.sin(a*6));let d=Math.max(r-(.105+.012*p*sstep(.055,.02,Math.abs(z-.03))),Math.abs(z-.03)-.03);d=smax(d,r+z-.158,.008);d=smin(d,Math.max(r-.078,Math.abs(z-.066)-.012),.006);
  if(Math.abs(d)<.012)d+=.0028*(1-sstep(0,.16,Math.abs(p-.12)))*(z<.052?1:0)+.0022*noise(x*42,y*42,z*42)+.0035*sstep(.35,.6,noise(x*22+7,y*22,z*22));return d;};
M.part('Stone','Stone',()=>mesh(stone,[-.135,-.135,-.012],[.135,.135,.094],.0016*Q),(x,y,z)=>{let c=mx(C.stone,C.deep,.5+.7*noise(x*30,y*30,z*30));c=mx(c,C.deep,.7*(1-sstep(0,.2,Math.abs(Math.sin(Math.atan2(y,x)*6))))*(z<.05?1:0));return mx(c,C.moss,.75*sstep(.1,.45,noise(x*18,y*18+4,z*26))*sstep(.05,.0,z));});
// 2. brass lamp: lathe for the stem, clay for the bowl with five spouts, beads round the rim
const br=new Bag(),bc=(x,y,z)=>mx(C.brass,C.dark,.35+.6*noise(x*36,y*36,z*36));
lathe(br,[[.052,.074],[.054,.082],[.034,.09],[.014,.1],[.02,.112],[.011,.124],[.012,.15],[.022,.158],[.011,.166],[.013,.186],[.026,.196]],[0,0,0],(u,v,p)=>bc(...p),{nu:72,nv:200,mod:(u,v)=>1+(v<.2?.03*Math.cos(u*TAU*12):0)});
const spout=[...Array(5).keys()].map(i=>{const a=-Math.PI/2+i/5*TAU;return[Math.cos(a),Math.sin(a)];}),Z=.215;
const bowl=(x,y,z)=>{let o=ell([0,0,Z],[.066,.066,.03])(x,y,z),i=ell([0,0,Z+.006],[.06,.06,.028])(x,y,z);for(const[c,s]of spout){o=smin(o,cone([c*.045,s*.045,Z-.002],[c*.088,s*.088,Z+.007],.02,.0085)(x,y,z),.016);i=smin(i,cone([c*.045,s*.045,Z+.006],[c*.094,s*.094,Z+.014],.0155,.0055)(x,y,z),.014);}return smax(smax(o,-i,.0025),z-Z-.0085,.002);};
M.part('Bowl','Metal',()=>mesh(bowl,[-.115,-.115,.175],[.115,.115,.235],.0013*Q),bc);
for(let k=0;k<60;k++){const a=k/60*TAU,g=Math.min(...spout.map(([c,s])=>Math.hypot(c-Math.cos(a),s-Math.sin(a))));if(g>.36)br.tube(t=>[Math.cos(a)*(.0655+.0052*t),Math.sin(a)*(.0655+.0052*t),Z+.004],v=>.0033*Math.sqrt(Math.max(.02,1-(2*v-1)**2)),10,8,(u,v,p)=>bc(...p));}
M.add('Brass',br.out(),'Metal');
const oil=new Bag();oil.grid(48,8,(u,v)=>[Math.cos(u*TAU)*.052*v,Math.sin(u*TAU)*.052*v,Z-.004],()=>C.oil,{closeU:true});M.add('Oil',oil.out(),'Gem');
// 3. flames: soft teardrops that glow
const fl=new Bag(),wick=new Bag();for(const[c,s]of spout){const b=[c*.088,s*.088,Z+.0095],sw=rr(-.004,.004);wick.tube(t=>V.add(b,[c*(t-1)*.024,s*(t-1)*.024,-.004+t*.006]),()=>.0022,8,8,()=>C.deep);fl.tube(t=>V.add(b,[sw*t*t,0,.003+.034*t]),v=>.0078*Math.sin(Math.PI*Math.pow(v,.62))+.0002,20,24,(u,v)=>mx(hex('#fff0b0'),hex('#ff8a1c'),sstep(.25,.95,v)));}
M.add('Flames',fl.out(),'Glow').add('Wicks',wick.out(),'Cloth');
// 4. garland: marigolds from scattered petals, leaves between them
const gar=new Bag(),lf=new Bag();for(let k=0;k<17;k++){const a=k/17*TAU+.1,c=[Math.cos(a)*.121,Math.sin(a)*.121,.0165+.004*Math.sin(k*2.4)],r=rr(.0135,.0165),up=V.norm([Math.cos(a)*.75,Math.sin(a)*.75,.75]),ball=ell(c,[r*.78,r*.78,r*.78]),tone=k%3?C.org:C.yel;
  scatter(gar,ball,mesh(ball,c.map(v=>v-.02),c.map(v=>v+.02),.0016,1).p,.0029,p=>{const n=V.norm(V.sub(p,c)),f=V.dot(n,up);if(p[2]<.003)return null;const j=rr(-.2,.35);return{dir:V.add(V.mul(up,-1),V.mul(n,.01)),len:lerp(.0095,.006,clamp(f)),w:.0024,lift:lerp(.5,1.1,clamp(f)),thick:.3,col:(v)=>mx(mx(C.red,tone,sstep(0,.5,v)),C.yel,j+.4*sstep(.7,1,v))};},R,{sink:-.001,seg:5});
  gar.tube(t=>V.add(c,V.mul(up,(t-.5)*r*1.5)),v=>r*.8*Math.sqrt(Math.max(.01,1-(2*v-1)**2)),16,10,()=>mx(C.red,tone,.35));
  for(const s of[-1,1]){const b=V.add(c,[Math.cos(a+s*1.2)*.008,Math.sin(a+s*1.2)*.008,-.004]),t=V.add(b,[Math.cos(a+s*.5)*.026,Math.sin(a+s*.5)*.026,-.006]);lf.lock(b,V.add(V.mix(b,t,.5),[0,0,.007]),t,[0,0,1],.0062,.0012,v=>mx(C.leaf,C.moss,.5*v),{seg:9,ns:10});}}
M.add('Garland',gar.out(),'Leaf').add('Leaves',lf.out(),'Leaf');
// 5. hand-sculpt pass: chips and wear a formula would not give
const on=(x,y,z)=>push(stone,[x,y,z]),cut=(a,z,d,s)=>brush('crease',[on(Math.cos(a)*.11,Math.sin(a)*.11,z),on(Math.cos(a+.12)*.108,Math.sin(a+.12)*.108,z+d)],.006,s);
M.done({strokes:{Stone:[cut(-1.9,.02,.022,.0022),cut(-.7,.045,-.02,.0018),cut(1.4,.03,.02,.002),brush('deflate',on(-.09,-.06,.06),.02,.004),brush('flatten',on(.1,-.03,.058),.016,.6)]},
  closeups:[{label:'flame',at:[0,-.07,.225],size:.1,high:.35},{label:'garland',at:[0,-.12,.03],size:.1,high:.3},{label:'stem',at:[0,0,.14],size:.15}],backdrop:[.05,.075,.12]});
