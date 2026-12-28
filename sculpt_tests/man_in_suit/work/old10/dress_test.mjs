import {mesh,smin,hex,Model,Bag,V,lathe,ell} from './kit.mjs';import {figure,body} from './body.mjs';import {muscles,foot,mantle,collar,cape,gems} from './dress.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1),g=figure({height:2.0,heads:7.9,shoulders:2.75,chest:[1.85,1.2],waist:[1.35,.98],hips:[1.5,1.05],belly:.02,neck:[.68,.28],armLength:2.7,upperArm:.62,forearm:.52,wrist:.3,thigh:.98,knee:.6,calf:.66,ankle:.36,crotch:.485,stoop:.05,stance:1.15,armAngle:24});
const b=body(g),bare=muscles(b,{chest:1,belly:.9,back:1,arms:1,legs:1}),L=foot({ankle:b.J['legL.AN'],length:.3,r:.045}),R=foot({ankle:b.J['legR.AN'],length:.3,r:.045}),skin=hex('#6d5560'),gold=hex('#c79a4e'),dark=hex('#2a2224');
M.part('Body','Hide',()=>mesh((x,y,z)=>smin(z<.35?smin(bare(x,y,z),Math.min(L.f(x,y,z),R.f(x,y,z)),.02):bare(x,y,z),9,.01),[b.box[0][0],-.4,-.012],[b.box[1][0],.4,2.02],.0065*Q),()=>skin);
const neck=[0,0,b.J['armL.SH'][2]+.1],K=mantle(bare,{neck,reach:.34});
M.part('Collar','Metal',()=>{const B=new Bag();collar(B,K,{from:.02,to:u=>.13+.035*Math.cos(u*4*Math.PI)+.008*Math.cos(u*24*2*Math.PI),col:(u,s)=>s<.12||s>.86?gold:dark});collar(B,K,{from:.012,to:.055,lift:.018,col:()=>gold});return B.out(true);});
M.part('Gems','Gem',()=>{const B=new Bag();for(const p of gems(K,24,.09,.02))lathe(B,[[.001,-.004],[.011,0],[.008,.006],[.001,.008]],p.at,()=>hex('#a30d16'),{axis:p.out,nu:12,nv:8});return B.out();});
M.part('Cape','Cloth',()=>{const B=new Bag();cape(B,b.f,K,{s:.2,open:.27,hem:.1,start:.06,col:(u,v)=>v>.95||u<.03||u>.97?gold:hex('#7a1420')});return B.out();});
M.done({closeups:[{label:'feet',at:[0,-.1,.1],size:.6,turn:20},{label:'chest',at:[0,-.1,1.4],size:.8,turn:25},{label:'back',at:[0,.1,1.3],size:.9,turn:180}]});
