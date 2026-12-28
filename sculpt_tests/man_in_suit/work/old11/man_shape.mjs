// The build of the man: all parts are first sculpted in sheet pixels, then this turns them into a tall, slim body.
// SHEET=1 switches it off (needed to measure against the sheet, whose body is shorter and wider).
import {V,lerp,sstep,clamp} from './kit.mjs';import {k,tab,at} from './man_base.mjs';import {armAt,armT,armN,armR,body} from './man_arm.mjs';
export const RAW=process.env.SHEET==='1';
const soft=T=>v=>{let i=1;if(v<=T[0][0])return T[0][1];for(;i<T.length;i++)if(v<=T[i][0])return lerp(T[i-1][1],T[i][1],sstep(T[i-1][0],T[i][0],v));return T.at(-1)[1];};
const fz=RAW?()=>1:soft([[235,1],[241,.77],[257,.79],[276,1.04],[470,1.12],[520,1.28],[680,1.28],[712,1],[760,1]]);
const Z=[0];for(let r=0;r<820;r++)Z.push(Z[r]+fz(r+.5));const zr=r=>{const a=clamp(r,0,818),i=Math.floor(a);return Z[i]+(Z[i+1]-Z[i])*(a-i);};
export const GR=zr(760),SCALE=RAW?1:1.84/((GR-118)*k);
const sx=RAW?()=>1:soft([[236,1],[264,.985],[300,.95],[345,.895],[390,.875],[440,.885],[490,.90],[560,.88],[640,.88],[712,.93],[760,.93]]);
const sy=RAW?()=>1:soft([[236,1],[262,.93],[300,.86],[350,.83],[420,.82],[490,.85],[560,.88],[640,.9],[712,.95],[760,.95]]),cy=soft([[240,735],[300,734],[420,732],[500,732],[580,738],[640,750],[700,755],[760,750]]);
const B=(x,s,r)=>[x*sx(r),cy(r)+(s-cy(r))*sy(r),zr(r)];
const i0=Math.round(armN*.13),A0=armT[i0],B0=B(...A0),AL=RAW?1:1.1,AR=RAW?1:.86;
export const armTo=p=>V.add(B0,V.mul(V.sub(p,A0),AL));
export const shape=(x0,s,r)=>{const b=B(x0,s,r);if(RAW||r<240||r>470||Math.abs(x0)<70)return b;const x=Math.abs(x0),o=armAt(x,s,r),R=armR(o.v),w=sstep(.1,.36,o.v)*sstep(R+10,R+5,o.d);if(w<=0)return b;
 const c=V.sub([x,s,r],o.q),q=V.add(armTo(c),V.mul(o.q,lerp(.93,AR,sstep(.2,.8,o.v))));q[0]*=Math.sign(x0);return V.mix(b,q,w);};
export const toW=q=>[q[0]*k*SCALE,(q[1]-733)*k*SCALE,(GR-q[2])*k*SCALE];
// joints of the finished man, and a pose test: POSE=-45 lowers the arms by 45 degrees, POSE=40 lifts them
export const SHO=B(77,746,272),POSE=+(process.env.POSE||0)*Math.PI/180;
export const turn=(q,w)=>{if(!POSE||w<=0)return q;const sg=q[0]<0?-1:1,x=Math.abs(q[0])-SHO[0],y=q[2]-SHO[2],a=-POSE*w,c=Math.cos(a),n=Math.sin(a);return[sg*(SHO[0]+x*c-y*n),q[1],SHO[2]+x*n+y*c];};
// how much a point follows the upper arm: 0 on the chest, 1 on the sleeve
export const armW=(x0,s,r)=>{const x=Math.abs(x0);if(x<58||r<236||r>470)return 0;const o=armAt(x,s,r),R=armR(o.v),d=V.sub([x,s,r],[77,746,272]),h=V.dot(d,[.62,0,.78]);const side=sstep(2.5,-2.5,o.d-R-body(x,s,r)+.5);return sstep(-15,20,h)*lerp(1,side,sstep(284,300,r))*sstep(R+14,R+8,o.d)*sstep(58,80,x);};
export const T=(x,s,r)=>toW(turn(shape(x,s,r),POSE?armW(x,s,r):0));                       // sheet pixels -> finished man
const fromP=p=>[p[0]/k,733+p[1]/k,760-p[2]/k];
export const wrap=M=>{const f=M.part.bind(M);M.part=(n,m,g,...a)=>f(n,m,()=>{const o=g();if(o.placed){if(POSE)for(let i=0;i<o.p.length;i+=3){const K=k*SCALE,q=toW(turn([o.p[i]/K,733+o.p[i+1]/K,GR-o.p[i+2]/K],1));o.p.set(q,i);}return o;}for(let i=0;i<o.p.length;i+=3){const q=T(...fromP([o.p[i],o.p[i+1],o.p[i+2]]));o.p[i]=q[0];o.p[i+1]=q[1];o.p[i+2]=q[2];}return o;},...a);return M;};
