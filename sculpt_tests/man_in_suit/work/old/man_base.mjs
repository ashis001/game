// Shared: everything is written in SHEET PIXELS [x, s, r]. x = right of the middle of the front view (column 344.5), s = column of the side view (smaller = further forward), r = pixel row (760 = ground)
import {V,clamp,lerp,sstep,smin,smax,noise,rng,hex,warp,paint,mesh,push,grad} from './kit.mjs';
export const k=.0028,CX=344.5,G=760,S0=733;
export const P=(x,s,r)=>[x*k,(s-S0)*k,(G-r)*k];
export const W=g=>(x,y,z)=>g(x/k,S0+y/k,G-z/k)*k;
export const mx=(a,b,t)=>V.mix(a,b,clamp(t)),H=hex,TAU=Math.PI*2,gs=(d,w)=>Math.exp(-((d/w)**2));
export const clay=(g,lo,hi,h,col,quiet)=>warp(paint(mesh(g,lo,hi,h,quiet),col),P);
export const at=(o,...a)=>a.reduce((q,[v,t])=>V.add(q,V.mul(v,t)),o);
// table: value that changes with a coordinate, smooth between the rows
export const tab=T=>v=>{if(v<=T[0][0])return T[0][1];for(let i=1;i<T.length;i++)if(v<=T[i][0]){const t=(v-T[i-1][0])/(T[i][0]-T[i-1][0]);return lerp(T[i-1][1],T[i][1],t);}return T.at(-1)[1];};
export const C={skin:H('#bd8660'),skinL:H('#cc9872'),skinD:H('#8e5a3f'),blush:H('#b06a4c'),lip:H('#774637'),ink:H('#1c1512'),hair:H('#2a2522'),hairL:H('#5b534d'),hairD:H('#120f0e'),beard:H('#2b211c'),beardD:H('#171110'),
 suit:H('#3b3b40'),suitL:H('#4b4b52'),suitD:H('#232328'),shirt:H('#f1efec'),shirtD:H('#b9b7bb'),belt:H('#41312b'),beltD:H('#241a17'),steel:H('#b8b6b2'),shoe:H('#352c28'),shoeL:H('#6b5d54'),shoeD:H('#17110f'),tr:H('#37373b'),trL:H('#46464b'),trD:H('#202024')};
