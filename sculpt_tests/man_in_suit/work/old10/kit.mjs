// kit.mjs: clay shapes, surface mesher, tubes, ribbons, fur. Metres, Z up, the model faces -Y.
import fs from 'fs';
export const V = {
  add:(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]], sub:(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]], mul:(a,s)=>[a[0]*s,a[1]*s,a[2]*s],
  dot:(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2], cross:(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],
  len:a=>Math.hypot(a[0],a[1],a[2]), norm:a=>{const l=Math.hypot(a[0],a[1],a[2])||1;return [a[0]/l,a[1]/l,a[2]/l];}, mix:(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t] };
export const clamp=(x,a=0,b=1)=>x<a?a:x>b?b:x, lerp=(a,b,t)=>a+(b-a)*t, sstep=(a,b,x)=>{const t=clamp((x-a)/(b-a));return t*t*(3-2*t);};
export const smin=(a,b,k)=>{ if(!(k>0)&&k!==0&&!(k<0)) throw new Error('smin/smax needs a third number: how softly to blend'); if(k<=0) return Math.min(a,b); const h=Math.max(k-Math.abs(a-b),0)/k; return Math.min(a,b)-h*h*k*.25; };
export const smax=(a,b,k)=>-smin(-a,-b,k);
// ---- noise
const P=new Uint8Array(512); { let s=1337; const r=()=>(s=(s*16807)%2147483647)/2147483647; const p=[...Array(256).keys()]; for(let i=255;i>0;i--){const j=Math.floor(r()*(i+1));[p[i],p[j]]=[p[j],p[i]];} for(let i=0;i<512;i++)P[i]=p[i&255]; }
const G=(h,x,y,z)=>{h&=15;const u=h<8?x:y,v=h<4?y:(h===12||h===14)?x:z;return((h&1)?-u:u)+((h&2)?-v:v);};
export function noise(x,y,z){const X=Math.floor(x),Y=Math.floor(y),Z=Math.floor(z);x-=X;y-=Y;z-=Z;const f=t=>t*t*t*(t*(t*6-15)+10),u=f(x),v=f(y),w=f(z);const a=X&255,b=Y&255,c=Z&255;
  const A=P[a]+b,AA=P[A&511]+c,AB=P[(A+1)&511]+c,B=P[a+1]+b,BA=P[B&511]+c,BB=P[(B+1)&511]+c;
  return lerp(lerp(lerp(G(P[AA&511],x,y,z),G(P[BA&511],x-1,y,z),u),lerp(G(P[AB&511],x,y-1,z),G(P[BB&511],x-1,y-1,z),u),v),lerp(lerp(G(P[(AA+1)&511],x,y,z-1),G(P[(BA+1)&511],x-1,y,z-1),u),lerp(G(P[(AB+1)&511],x,y-1,z-1),G(P[(BB+1)&511],x-1,y-1,z-1),u),v),w);}
export function rng(seed){let s=seed%2147483647||1;return()=>(s=(s*16807)%2147483647)/2147483647;}
// ---- shapes: each returns a distance function
export const ell=(c,r)=>(x,y,z)=>{const a=(x-c[0])/r[0],b=(y-c[1])/r[1],d=(z-c[2])/r[2];const k0=Math.sqrt(a*a+b*b+d*d),e=a/r[0],f=b/r[1],g=d/r[2],k1=Math.sqrt(e*e+f*f+g*g);return k1<1e-9?-Math.min(r[0],r[1],r[2]):k0*(k0-1)/k1;};
export const sph=(c,r)=>(x,y,z)=>Math.sqrt((x-c[0])**2+(y-c[1])**2+(z-c[2])**2)-r;
export const cone=(a,b,r0,r1)=>{const d=V.sub(b,a),L=V.dot(d,d);return(x,y,z)=>{const px=x-a[0],py=y-a[1],pz=z-a[2];let t=(px*d[0]+py*d[1]+pz*d[2])/L;t=t<0?0:t>1?1:t;return Math.sqrt((px-d[0]*t)**2+(py-d[1]*t)**2+(pz-d[2]*t)**2)-(r0+(r1-r0)*t);};};
export const frameEll=(c,ax,r)=>{const e=ell([0,0,0],r);return(x,y,z)=>{const p=[x-c[0],y-c[1],z-c[2]];return e(V.dot(p,ax[0]),V.dot(p,ax[1]),V.dot(p,ax[2]));};};
export const frameBox=(c,ax,h,r)=>(x,y,z)=>{const p=[x-c[0],y-c[1],z-c[2]];const q=[0,1,2].map(i=>Math.abs(V.dot(p,ax[i]))-h[i]+r);return Math.hypot(Math.max(q[0],0),Math.max(q[1],0),Math.max(q[2],0))+Math.min(Math.max(q[0],q[1],q[2]),0)-r;};
export function spline(pts){ // Catmull-Rom through points -> f(t) 0..1
  const n=pts.length-1;return t=>{const s=clamp(t)*n,i=Math.min(Math.floor(s),n-1),u=s-i;const p=k=>pts[clamp(k,0,n)];const a=p(i-1),b=p(i),c=p(i+1),d=p(i+2);return b.map((_,j)=>.5*((2*b[j])+(-a[j]+c[j])*u+(2*a[j]-5*b[j]+4*c[j]-d[j])*u*u+(-a[j]+3*b[j]-3*c[j]+d[j])*u*u*u));};}
// ---- mesher: naive surface nets on a grid, skipping blocks far from the surface
let PART='';export function mesh(sdf,lo,hi,h,quiet){ // quiet: no warning when the clay runs out of the box on purpose
  const n=[0,1,2].map(i=>Math.ceil((hi[i]-lo[i])/h)+1),[nx,ny,nz]=n,B=8,g=new Float32Array(nx*ny*nz);const id=(i,j,k)=>i+nx*(j+ny*k);
  for(let k=0;k<nz;k+=B)for(let j=0;j<ny;j+=B)for(let i=0;i<nx;i+=B){const c=sdf(lo[0]+(i+B/2)*h,lo[1]+(j+B/2)*h,lo[2]+(k+B/2)*h),far=Math.abs(c)>B*h*1.25;
    for(let z=k;z<Math.min(k+B,nz);z++)for(let y=j;y<Math.min(j+B,ny);y++)for(let x=i;x<Math.min(i+B,nx);x++)g[id(x,y,z)]=far?c:sdf(lo[0]+x*h,lo[1]+y*h,lo[2]+z*h);}
  let hit='';for(let k=0;k<nz;k++)for(let j=0;j<ny;j++)for(let i=0;i<nx;i++)if((i<2||j<2||k<2||i>nx-3||j>ny-3||k>nz-3)&&g[id(i,j,k)]<0){hit=[i<2?'-x':i>nx-3?'+x':'',j<2?'-y':j>ny-3?'+y':'',k<2?'-z':k>nz-3?'+z':''].filter(Boolean).join();k=nz;j=ny;break;}
  if(hit&&!quiet)console.error('HOLE in '+PART+': clay reaches the '+hit+' side of its box, make the box bigger: '+JSON.stringify([lo,hi]));
  const vid=new Int32Array(nx*ny*nz).fill(-1),pos=[];
  for(let k=0;k<nz-1;k++)for(let j=0;j<ny-1;j++)for(let i=0;i<nx-1;i++){let sx=0,sy=0,sz=0,c=0,m=0;const v=[];for(let q=0;q<8;q++){const d=g[id(i+(q&1),j+((q>>1)&1),k+(q>>2))];v.push(d);if(d<0)m|=1<<q;}
    if(m===0||m===255)continue;for(let a=0;a<8;a++)for(let b=0;b<3;b++){const e=a|(1<<b);if(e===a)continue;if((v[a]<0)!==(v[e]<0)){const t=v[a]/(v[a]-v[e]);sx+=(a&1)+(b===0?t:0);sy+=((a>>1)&1)+(b===1?t:0);sz+=(a>>2)+(b===2?t:0);c++;}}
    vid[id(i,j,k)]=pos.length/3;pos.push(lo[0]+(i+sx/c)*h,lo[1]+(j+sy/c)*h,lo[2]+(k+sz/c)*h);}
  const f=[];const quad=(a,b,c,d,flip)=>flip?f.push(a,d,c,b):f.push(a,b,c,d);
  for(let k=1;k<nz-1;k++)for(let j=1;j<ny-1;j++)for(let i=1;i<nx-1;i++){const a=g[id(i,j,k)]<0;
    if(a!==(g[id(i+1,j,k)]<0))quad(vid[id(i,j-1,k-1)],vid[id(i,j,k-1)],vid[id(i,j,k)],vid[id(i,j-1,k)],!a);
    if(a!==(g[id(i,j+1,k)]<0))quad(vid[id(i-1,j,k-1)],vid[id(i-1,j,k)],vid[id(i,j,k)],vid[id(i,j,k-1)],!a);
    if(a!==(g[id(i,j,k+1)]<0))quad(vid[id(i-1,j-1,k)],vid[id(i,j-1,k)],vid[id(i,j,k)],vid[id(i-1,j,k)],!a);}
  return {p:new Float32Array(pos),f:new Int32Array(f),s:4};}
export function grad(sdf,x,y,z,e=.0012){return V.norm([sdf(x+e,y,z)-sdf(x-e,y,z),sdf(x,y+e,z)-sdf(x,y-e,z),sdf(x,y,z+e)-sdf(x,y,z-e)]);}
export function push(sdf,p,off=0){let q=[...p];for(let i=0;i<14;i++){const d=sdf(...q)-off;if(Math.abs(d)<2e-4)break;q=V.add(q,V.mul(grad(sdf,...q),-d*.9));}return q;}
// ---- growing meshes: many small pieces in one object
export class Bag{constructor(){this.p=[];this.f=[];this.c=[];}
  grid(nu,nv,fn,col,{closeU=false,capV=false,strand=false}={}){const o=this.p.length/3,f0=this.f.length;for(let j=0;j<=nv;j++)for(let i=0;i<(closeU?nu:nu+1);i++){const q=fn(i/nu,j/nv);this.p.push(...q);this.c.push(...col(i/nu,j/nv,q),strand?.05+.9*i/nu:0);}
    const w=closeU?nu:nu+1;for(let j=0;j<nv;j++)for(let i=0;i<nu;i++){const a=o+j*w+i,b=o+j*w+(i+1)%w;this.f.push(a,b,b+w,a+w);}
    if(capV)for(const j of[0,nv]){let m=[0,0,0];for(let i=0;i<w;i++)for(let k=0;k<3;k++)m[k]+=this.p[(o+j*w+i)*3+k]/w;const c=this.p.length/3;this.p.push(...m);this.c.push(...col(.5,j/nv,m),strand?.5:0);for(let i=0;i<nu;i+=1){const a=o+j*w+i,b=o+j*w+(i+1)%w;j?this.f.push(a,b,c,c):this.f.push(b,a,c,c);}}
    const ring=closeU&&!capV&&V.len(V.sub(this.p.slice(o*3,o*3+3),this.p.slice((o+nv*w)*3,(o+nv*w)*3+3)))<1e-6;if(closeU&&(capV||ring)){let vol=0;const T=i=>[this.p[i*3],this.p[i*3+1],this.p[i*3+2]];for(let i=f0;i<this.f.length;i+=4){const[q,r,s,u]=this.f.slice(i,i+4).map(T);vol+=V.dot(q,V.cross(r,s))+V.dot(q,V.cross(s,u));}if(vol<0)for(let i=f0;i<this.f.length;i+=4){const x=this.f[i],y=this.f[i+1],z=this.f[i+2],w2=this.f[i+3];if(z===w2){this.f[i]=y;this.f[i+1]=x;}else{this.f[i+1]=w2;this.f[i+3]=y;}}}
    return this;}
  tube(curve,rad,nu,nv,col,{up=[0,0,1],flat=1,mod=null,loop=false,strand=false}={}){const e=1e-3;let u0=null;const fr=[];for(let j=0;j<=nv;j++){const t=j/nv,c=curve(t),d=V.norm(V.sub(curve(Math.min(1,t+e)),curve(Math.max(0,t-e))));let b=loop?up:(u0||up);const off=w=>V.sub(w,V.mul(d,V.dot(w,d)));let w=off(b);if(V.len(w)<.02)w=off(u0||[0,1,0]);if(V.len(w)<.02)w=off([1,0,0]);b=V.norm(w);u0=b;fr.push([c,b,V.cross(d,b)]);}
    return this.grid(nu,nv,(u,v)=>{const[c,b,s]=fr[Math.round(v*nv)],a=u*2*Math.PI;let r=rad(v);if(mod)r*=mod(u,v);return V.add(c,V.add(V.mul(s,Math.cos(a)*r),V.mul(b,Math.sin(a)*r*flat)));},col,{closeU:true,capV:!loop,strand});}
  // A fur or hair lock: flat clump with strand grooves, sunk root, long pointed tip. a=root, b=bend, c=tip, n=outward, side=S-curve
  lock(a,b,c,n,w,th,col,{seg=9,side=0,ns=10}={}){const q=t=>V.add(V.add(V.mul(a,(1-t)*(1-t)),V.mul(b,2*t*(1-t))),V.mul(c,t*t));const sd=V.norm(V.cross(V.sub(c,a),n)),L=V.len(V.sub(c,a));const sq=t=>V.add(q(t),V.mul(sd,side*L*Math.sin(t*Math.PI*1.5)*t));
    const sec=[...Array(ns).keys()].map(i=>{const x=i/ns*2*Math.PI-Math.PI/2,up=Math.sin(x)>0;const g=up?1+.3*Math.cos(Math.cos(x)*Math.PI*2.6):1;return[Math.cos(x),Math.sin(x)*(up?.78*g:.5)];});
    return this.grid(ns,seg,(u,v)=>{const i=Math.round(u*ns)%ns,m=sq(v),d=V.norm(V.sub(sq(Math.min(1,v+.02)),sq(Math.max(0,v-.02))));let o=V.norm(V.sub(n,V.mul(d,V.dot(n,d))));const s=V.cross(d,o),k=v<.25?lerp(.7,1,sstep(0,.25,v)):Math.max(.015,1-Math.pow((v-.25)/.75,1.55));return V.add(m,V.add(V.mul(s,sec[i][0]*w*k),V.mul(o,sec[i][1]*th*Math.sqrt(k))));},(u,v,p)=>col(v,Math.max(0,Math.sin(u*2*Math.PI-Math.PI/2))),{closeU:true,capV:true,strand:true});}
  out(weld=false){if(weld){const m=new Map(),re=[],P=[],Cc=[];for(let i=0;i<this.p.length/3;i++){const k=[0,1,2].map(j=>Math.round(this.p[i*3+j]*2e5)).join();if(!m.has(k)){m.set(k,P.length/3);P.push(...this.p.slice(i*3,i*3+3));Cc.push(...this.c.slice(i*4,i*4+4));}re.push(m.get(k));}this.p=P;this.c=Cc;this.f=this.f.map(i=>re[i]);}
    return{p:new Float32Array(this.p),f:new Int32Array(this.f),c:new Float32Array(this.c),s:4};}}
export const hex=h=>[1,3,5].map(i=>{const c=parseInt(h.slice(i,i+2),16)/255;return c<=.04045?c/12.92:((c+.055)/1.055)**2.4;});
export function sdPoly(poly,x,y){let d=1e9,s=1;for(let i=0,j=poly.length-1;i<poly.length;j=i++){const[ax,ay]=poly[i],[bx,by]=poly[j];const ex=bx-ax,ey=by-ay,wx=x-ax,wy=y-ay,t=clamp((wx*ex+wy*ey)/(ex*ex+ey*ey));d=Math.min(d,(wx-ex*t)**2+(wy-ey*t)**2);const c1=y>=ay,c2=y<by,c3=ex*wy>ey*wx;if((c1&&c2&&c3)||(!c1&&!c2&&!c3))s=-s;}return s*Math.sqrt(d);}
// ---- mirrored copy of a mesh across x=0 (build one hand or foot, get two)
export function mirrorX(m){const o=m.p.length/3,p=new Float32Array(o*6),f=new Int32Array(m.f.length*2);p.set(m.p);f.set(m.f);for(let i=0;i<o;i++){p[(o+i)*3]=-m.p[i*3];p[(o+i)*3+1]=m.p[i*3+1];p[(o+i)*3+2]=m.p[i*3+2];}
  for(let i=0;i<m.f.length;i+=4){const[a,b,c,d]=m.f.slice(i,i+4);f.set([a+o,d+o,c+o,b+o],m.f.length+i);}return{p,f,s:4};}
// ---- lathe: profile [[radius,height],...] spun round an axis through c. For pots, lamps, wheels, posts
export function lathe(bag,prof,c,col,{axis=[0,0,1],nu=64,nv=90,mod=null}={}){const s=spline(prof),x=V.norm(Math.abs(axis[2])>.9?V.cross([0,1,0],axis):V.cross(axis,[0,0,1])),y=V.cross(axis,x);
  return bag.grid(nu,nv,(u,v)=>{const[r0,z]=s(v),r=Math.max(1e-5,r0)*(mod?mod(u,v):1),a=u*2*Math.PI;return V.add(c,V.add(V.mul(axis,z),V.add(V.mul(x,Math.cos(a)*r),V.mul(y,Math.sin(a)*r))));},col,{closeU:true,capV:true});}
// ---- ribbon: flat cloth with thickness along path(v). wid(v,s) width, wdir(v) width direction, wave(s,v) folds
export function ribbon(bag,path,wid,wdir,th,nu,nv,col,wave=()=>0){const e=1e-3;return bag.grid(nu*2,nv,(u,v)=>{const k=u*2,top=k<=1,s=top?k:2-k,c=path(v),d=V.norm(V.sub(path(Math.min(1,v+e)),path(Math.max(0,v-e))));let w=wdir(v);w=V.norm(V.sub(w,V.mul(d,V.dot(w,d))));const n=V.cross(d,w),edge=Math.min(1,Math.min(s,1-s)*nu*.9);
  return V.add(c,V.add(V.mul(w,(s-.5)*wid(v,s)),V.mul(n,wave(s,v)+(top?1:-1)*th*.5*(.35+.65*edge))));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:true});}
// ---- scatter locks evenly over clay. keep(p) returns null, or {dir,len,w,col(v,ridge),lift,sp}. For fur, feathers, leaves, petals, scales
export function scatter(bag,sdf,pts,space,keep,R,{sink=-.0015,seg=6,ns=6,eps=.004,jitter=.3}={}){const rr=(a,b)=>a+(b-a)*R(),cell=new Map(),n=pts.length/3;let made=0;
  for(let t=0;t<n*1.2;t++){const i=Math.floor(R()*n)*3,p=[pts[i],pts[i+1],pts[i+2]],o=keep(p);if(!o)continue;const sp=space*(o.sp||1),g=p.map(v=>Math.floor(v/space));let ok=true;
    for(let a=-1;a<2&&ok;a++)for(let b=-1;b<2&&ok;b++)for(let c=-1;c<2&&ok;c++)for(const q of cell.get([g[0]+a,g[1]+b,g[2]+c].join())||[])if((q[0]-p[0])**2+(q[1]-p[1])**2+(q[2]-p[2])**2<sp*sp){ok=false;break;}
    if(!ok)continue;const k=g.join();cell.has(k)?cell.get(k).push(p):cell.set(k,[p]);const nn=grad(sdf,...p,eps);let d=V.norm(V.sub(o.dir,V.mul(nn,V.dot(o.dir,nn))));d=V.norm(V.add(d,V.mul(V.cross(d,nn),rr(-jitter,jitter))));
    const l=o.len*rr(.8,1.25),a=V.add(p,V.mul(nn,sink)),li=(o.lift??.16)*rr(.7,1.35);bag.lock(a,V.add(a,V.add(V.mul(d,l*.5),V.mul(nn,l*li*1.25+.1*o.w))),V.add(a,V.add(V.mul(d,l),V.mul(nn,l*li*.75))),nn,o.w*rr(.8,1.25),o.w*(o.thick??.6),o.col,{seg,side:rr(-.12,.12),ns});made++;}return made;}
// ---- one brush stroke for Baku. pts: one point or a list. Wide soft brushes use straight-line distance, fine creases follow the surface
export const brush=(op,pts,radius,strength,x={})=>({op,...(Array.isArray(pts[0])?{curve:pts}:{at:pts}),radius,strength,...(op==='crease'||op==='pinch'?{}:{topology_aware:false}),...x});
// ---- collects parts, writes them for Baku. col(x,y,z) gives linear rgb; Bags already carry colours
export class Model{constructor(out){if(!out)throw new Error('give an output folder');this.out=out;this.parts=[];this.lo=[9e9,9e9,9e9];this.hi=[-9e9,-9e9,-9e9];fs.mkdirSync(out,{recursive:true});}
  // part: like add, but the shape is a function, so parts can be split over processes (SHARD=0/4) or kept from the last run (ONLY=Name,Name)
  part(name,mat,make,col){const k=this.k=(this.k??-1)+1,side=`${this.out}/${name}.json`,[i,n]=(process.env.SHARD||'0/1').split('/').map(Number),only=process.env.ONLY;
    if(process.env.SHARD){if(k%n!==i||(only&&!only.split(',').includes(name)&&fs.existsSync(side)))return this;const t=Date.now();this.inPart=1;PART=name;this.add(name,make(),mat,col);this.inPart=0;fs.writeFileSync(side,JSON.stringify({part:this.parts.at(-1),box:this.box}));console.log(name,((Date.now()-t)/1000).toFixed(1)+'s');return this;}
    if(process.env.MERGE){const s=JSON.parse(fs.readFileSync(side));this.parts.push(s.part);for(let k=0;k<3;k++){this.lo[k]=Math.min(this.lo[k],s.box[0][k]);this.hi[k]=Math.max(this.hi[k],s.box[1][k]);}return this;}
    return this.add(name,make(),mat,col);}
  add(name,m,mat,col){if(process.env.SHARD&&!this.inPart)return this;{let flat=0;const n=m.f.length/4,P=i=>[m.p[i*3],m.p[i*3+1],m.p[i*3+2]];for(let i=0;i<m.f.length;i+=4){const[a,b,c,d]=[P(m.f[i]),P(m.f[i+1]),P(m.f[i+2]),P(m.f[i+3])];if(V.len(V.cross(V.sub(c,a),V.sub(m.f[i+2]===m.f[i+3]?b:d,b)))<1e-10&&V.len(V.cross(V.sub(b,a),V.sub(c,a)))<1e-10)flat++;}if(flat/n>.03)console.error(`FLAT in ${name}: ${Math.round(flat/n*100)}% of it has no surface, a piece has collapsed`);}const b=[[9e9,9e9,9e9],[-9e9,-9e9,-9e9]];for(let i=0;i<m.p.length;i++){b[0][i%3]=Math.min(b[0][i%3],m.p[i]);b[1][i%3]=Math.max(b[1][i%3],m.p[i]);}this.box=b;const n=m.p.length/3;if(!n)throw new Error(name+' is empty');if(col){m.c=new Float32Array(n*4);for(let i=0;i<n;i++)m.c.set([...col(m.p[i*3],m.p[i*3+1],m.p[i*3+2]),0],i*4);}
    for(let i=0;i<n;i++)for(let k=0;k<3;k++){const v=m.p[i*3+k];if(!Number.isFinite(v))throw new Error(name+' has a broken point '+i);this.lo[k]=Math.min(this.lo[k],v);this.hi[k]=Math.max(this.hi[k],v);}
    const F=[],S=[];for(let i=0;i<m.f.length;i+=4){const[a,b,c,d]=m.f.slice(i,i+4);if(c===d){F.push(a,b,c);S.push(3);}else{F.push(a,b,c,d);S.push(4);}}
    const w=(k,a)=>fs.writeFileSync(`${this.out}/${name}.${k}`,Buffer.from(a.buffer,a.byteOffset,a.byteLength));w('p',m.p);w('f',new Int32Array(F));w('s',new Int32Array(S));w('c',m.c);this.parts.push({name,mat,verts:n,faces:S.length});return this;}
  done({strokes={},closeups=[],match=[],backdrop=[.085,.15,.145]}={}){if(process.env.SHARD)return;if(typeof strokes==='function')strokes=strokes();fs.writeFileSync(`${this.out}/parts.json`,JSON.stringify({parts:this.parts,lo:this.lo,hi:this.hi,strokes,closeups,match,backdrop}));console.log(this.parts.map(p=>`${p.name} ${p.verts}`).join(', '));console.log('size',this.hi.map((v,i)=>(v-this.lo[i]).toFixed(3)).join(' x '),'m');}}

// ---- build flat or at the origin, then colour it there and move it into place
export function paint(m,col){const n=m.p.length/3;m.c=new Float32Array(n*4);for(let i=0;i<n;i++)m.c.set([...col(m.p[i*3],m.p[i*3+1],m.p[i*3+2]),0],i*4);return m;}
export function warp(m,fn){const p=new Float32Array(m.p.length);for(let i=0;i<p.length;i+=3)p.set(fn(m.p[i],m.p[i+1],m.p[i+2]),i);const q=[m.p[0],m.p[1],m.p[2]],e=1e-4,o=fn(...q),j=[0,1,2].map(k=>V.sub(fn(...q.map((v,i)=>i===k?v+e:v)),o));let f=m.f;if(V.dot(j[0],V.cross(j[1],j[2]))<0){f=new Int32Array(m.f);for(let i=0;i<f.length;i+=4){const[a,b,c,d]=m.f.slice(i,i+4);c===d?f.set([b,a,c,c],i):f.set([a,d,c,b],i);}}return{p,f,c:m.c,s:4};}
export const frame=(o,X,Y,Z,s=1)=>(x,y,z)=>[0,1,2].map(i=>o[i]+(X[i]*x+Y[i]*y+Z[i]*z)*s); // local axes -> world
export const axes=(N,up=[0,0,1])=>{const Z=V.norm(N),Y=V.norm(V.sub(up,V.mul(Z,V.dot(up,Z))));return[V.cross(Y,Z),Y,Z];}; // [right, up, out] for a thing facing N
export const bend=(R,Ry=0)=>(x,y,z)=>[Math.sin(x/R)*(R+z),y,Math.cos(x/R)*(R+z)-R-(Ry?y*y/(2*Ry):0)]; // wrap round a limb of radius R
export const join=ms=>{let n=0,k=0;for(const m of ms){n+=m.p.length;k+=m.f.length;}const p=new Float32Array(n),c=new Float32Array(n/3*4),f=new Int32Array(k);let i=0,j=0;for(const m of ms){p.set(m.p,i);c.set(m.c,i/3*4);f.set(m.f.map(v=>v+i/3),j);i+=m.p.length;j+=m.f.length;}return{p,f,c,s:4};};
export const both=half=>[...half,...half.filter(p=>p[0]!==0).reverse().map(p=>[-p[0],p[1]])]; // right half of an outline, top to bottom -> whole outline
// ---- plate: armour, crowns, blades, badges. poly = flat outline (x right, y up), z is out. relief(x,y,e) adds height, e = distance in from the edge
export function plate(poly,{th=.02,rim=.02,rimH=.01,dome=0,domeW=.1,round=.004,edge=0,h=.006,relief=null,top=0}={}){const xs=poly.map(p=>p[0]),ys=poly.map(p=>p[1]),lo=[Math.min(...xs)-3*h,Math.min(...ys)-3*h],hi=[Math.max(...xs)+3*h,Math.max(...ys)+3*h];
  const f=(x,y,z)=>{const s=sdPoly(poly,x,y),e=-s;if(s>3*h)return s;const b=dome*sstep(0,domeW,e);let t=th;if(rimH)t+=rimH*(1-sstep(rim*.8,rim*1.05,e));if(edge)t=Math.min(t,.002+Math.max(0,e)*edge);if(relief)t+=relief(x,y,e);const lowSide=edge?-b-z-t:b-z;return smax(smax(s,z-b-t,round),lowSide,round*.5);};
  return mesh(f,[...lo,(edge?-th-rimH-top:0)-3*h],[...hi,th+rimH+dome+top+4*h],h);}
export const edgeOf=(poly,x,y)=>-sdPoly(poly,x,y);
// ---- sheet: thick cloth or skin from any surface(s,v) -> point. Torn hems: let the surface length depend on s
export function sheet(bag,surf,th,nu,nv,col){const e=2e-3;return bag.grid(nu*2,nv,(u,v)=>{const k=u*2,up=k<=1,s=up?k:2-k,c=surf(s,v),a=V.sub(surf(Math.min(1,s+e),v),surf(Math.max(0,s-e),v)),b=V.sub(surf(s,Math.min(1,v+e)),surf(s,Math.max(0,v-e))),n=V.norm(V.cross(a,b)),r=Math.min(1,Math.min(s,1-s)*nu*.9,(1-v)*nv*.7+.2);return V.add(c,V.mul(n,(up?1:-1)*th*.5*(.3+.7*r)));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:true});}
// ---- spike: claw, thorn, tusk, tooth. Curves from a to c by way of b
export const spike=(bag,a,b,c,r,col,{nu=14,nv=16,mod=null,blunt=.02,up=[.31,.77,.55],flat=1}={})=>{const q=t=>V.add(V.add(V.mul(a,(1-t)**2),V.mul(b,2*t*(1-t))),V.mul(c,t*t));return bag.tube(q,v=>r*Math.max(blunt,Math.pow(1-v,.72)),nu,nv,col,{mod,up,flat});};
// ---- flat-ended tooth, side by side with its neighbours. a = gum, c = biting edge
export const tooth=(bag,a,c,w,col,{flat=.62,up=[0,1,0]}={})=>bag.tube(t=>V.mix(a,c,t),v=>w*(.8+.24*Math.sin(Math.PI*Math.min(1,v*.75)))*(v>.86?Math.sqrt(Math.max(.05,1-((v-.86)/.14)**2*.85)):1),14,16,col,{up,flat});
// ---- hand, measured in half palm widths: x to the fingertips, y to the thumb side, z out of the palm. curl = bend of each finger joint
// ---- holding something: grip() turns the hand round a handle, hand({bar}) closes every finger joint until it touches it
// at = middle of the grip, along = handle direction on the thumb side, fingers = from wrist to knuckles, size = half palm width, r = handle radius, elbow = where the arm comes from
export function grip({at,along,fingers,elbow=null,right=true,size,r}){const T=V.norm(along),x=V.norm(fingers),y=V.norm(V.sub(T,V.mul(x,V.dot(T,x)))),z=right?V.cross(y,x):V.cross(x,y),zc=.4+r/size,lean=V.dot(T,x);if(Math.abs(lean)>.6)console.error('GRIP: fingers run along the handle, turn them more across it');const o=V.sub(at,V.add(V.mul(x,1.35*size),V.mul(z,zc*size))),e=elbow&&V.norm(V.sub(elbow,o));if(e&&V.dot(e,x)>-.55)console.error('GRIP: the wrist is bent more than a wrist can, move the elbow or turn the fingers');return{x,y,z,o,wrist:e?[V.dot(e,x)*1.3,V.dot(e,y)*1.3,V.dot(e,z)*1.3]:[-1.3,0,0],bar:{p:[1.35,0,zc],d:[lean,V.dot(T,y),0],r:r/size}};}
const toLine=(a,b,{p,d})=>{let m=9;for(let k=0;k<=12;k++){const q=V.sub(V.mix(a,b,k/12),p);m=Math.min(m,V.len(V.sub(q,V.mul(d,V.dot(q,d)))));}return m;};
export const THUMB={open:[[.3,.75,.3],[1.0,1.35,.55],[1.6,1.6,.85],[2.05,1.6,1.1]],fist:[[.3,.7,.35],[.72,1.24,1.1],[1.06,.86,1.84],[1.2,.12,1.95]],hilt:[[.3,.7,.35],[.72,1.28,1.0],[1.36,1.26,1.5],[1.9,1.0,1.56]]};
export function hand({curl=[.25,.45,.35],spread=.12,thumb='open',thick=1,lens=1,wrist=1.6,bar=null}={}){if(typeof thumb==='string')thumb=THUMB[thumb];const F=[[1.75,.74,.29,1.0],[1.86,.25,.3,1.1],[1.78,-.25,.29,1.02],[1.58,-.72,.255,.83]],cone3=[],tips=[],kn=[];
  F.forEach(([a,b,r,l],i)=>{r*=thick;const cv=Array.isArray(curl[0])?curl[i]:curl,sp=spread*(1.5-i);let p=[a,b,0],an=0;const seg=[cone([a-.9,b*.75,-.02],p,r,r*1.05)];kn.push(sph([a,b,-.1],r*1.12));[1.02,.74,.56].forEach((k,j)=>{if(bar){const lim=[1.7,1.85,1.25][j],a0=an;let w=0;for(;w<lim;w+=.02){const e=V.add(p,V.mul(V.norm([Math.cos(a0+w+.02),sp*(j?.6:1),Math.sin(a0+w+.02)]),k*l*lens));if(toLine(V.mix(p,e,.25),e,bar)<bar.r+r*(1-.06*j)*.94)break;}an+=w;}else an+=cv[j];const d=V.norm([Math.cos(an),sp*(j?.6:1),Math.sin(an)]),q=V.add(p,V.mul(d,k*l*lens));seg.push(cone(p,q,r*(1-.05*j),r*(.94-.06*j)),sph(q,r*(j<2?.97:.86)));if(j===2)tips.push({p:q,d,r:r*.86,n:V.norm([Math.sin(an),0,-Math.cos(an)])});p=q;});cone3.push(seg);});
  const T=thumb,tr=.33*thick,ts=[cone(T[0],T[1],tr*1.25,tr*1.02),sph(T[1],tr*1.06),cone(T[1],T[2],tr,tr*.95),sph(T[2],tr),cone(T[2],T[3],tr*.95,tr*.78)],td=V.norm(V.sub(T[3],T[2]));tips.push({p:T[3],d:td,r:tr*.8,n:V.norm(V.add(V.mul(V.norm(V.cross(td,[0,0,1])),-.6),[0,0,-.5]))});
  const palm=frameBox([.95,0,0],[[1,0,0],[0,1,0],[0,0,1]],[.95,1,.36],.32),pads=[frameEll([.62,.62,.32],[[1,0,0],[0,1,0],[0,0,1]],[.62,.4,.34]),frameEll([.72,-.6,.26],[[1,0,0],[0,1,0],[0,0,1]],[.66,.36,.28])],wr=cone(Array.isArray(wrist)?wrist:[-wrist,0,0],[.3,0,0],.64,.62);
  const f=(x,y,z)=>{let d=smin(palm(x,y,z),wr(x,y,z),.45);for(const p of pads)d=smin(d,p(x,y,z),.25);for(const k of kn)d=smin(d,k(x,y,z),.14);let g=9;for(const s of cone3){let q=9;for(const c of s)q=smin(q,c(x,y,z),.035);g=smin(g,q,.03);}d=smin(d,g,.12);let t=9;for(const c of ts)t=smin(t,c(x,y,z),.1);d=smin(d,t,lerp(.22,.035,sstep(.5,1.25,Math.hypot(x-T[0][0],y-T[0][1],z-T[0][2]))));if(z<.1&&x<2)for(const[a,b]of F)d-=.05*Math.exp(-(((y-b*(.6+.22*x))/.1)**2))*sstep(-.3,.6,x)*sstep(a+.1,a-.4,x)*sstep(.05,-.2,z);return d;};
  return{f,tips,lo:[-2.45,-2.1,-2.1],hi:[4.9,2.4,3.3]};}
// ---- 1 on open surface, towards 0 inside creases: use it to paint dirt and shadow into any clay
export const cavity=(sdf,p,d=.02)=>{const n=grad(sdf,...p,d*.25);return clamp(sdf(p[0]+n[0]*d,p[1]+n[1]*d,p[2]+n[2]*d)/d);};
export const settle=(sdf,p,off)=>sdf(...p)<off?push(sdf,p,off):p; // lift a point out of the clay, leave it alone when already clear
// ---- strap that hugs clay: belts, bands, wraps, necklaces. path(t) runs near the surface
export function strapOn(bag,sdf,path,wid,th,nu,nv,col,{off=.004,loop=false,wave=null}={}){const rows=[],T=t=>loop?(t%1+1)%1:clamp(t);for(let j=0;j<=nv;j++){const t=j/nv,p=push(sdf,path(T(t)),off),n=grad(sdf,...p,.01),d=V.norm(V.sub(path(T(t+.004)),path(T(t-.004))));rows.push([p,V.norm(V.cross(n,d)),n]);}
  return bag.grid(nu*2,nv,(u,v)=>{const k=u*2,top=k<=1,s=top?k:2-k,[p,w]=rows[Math.round(v*nv)],W=typeof wid==='function'?wid(v):wid,e=Math.min(1,Math.min(s,1-s)*nu*.8),q=push(sdf,V.add(p,V.mul(w,(s-.5)*W)),off),n=grad(sdf,...q,.01);return V.add(q,V.mul(n,(top?th*(.45+.55*e):0)+(wave?wave(s,v):0)));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:!loop});}
export const ringAt=(c,axis,r)=>{const a=V.norm(axis),x=V.norm(Math.abs(a[2])>.9?V.cross([0,1,0],a):V.cross(a,[0,0,1])),y=V.cross(a,x);return t=>V.add(c,V.add(V.mul(x,Math.cos(t*2*Math.PI)*r),V.mul(y,Math.sin(t*2*Math.PI)*r)));};
