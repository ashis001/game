// Clay maths for Dhira: signed-distance shapes, a surface mesher, noise, tubes and fur locks. Metres, Z up, facing -Y.
export const V = {
  add:(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]], sub:(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]], mul:(a,s)=>[a[0]*s,a[1]*s,a[2]*s],
  dot:(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2], cross:(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],
  len:a=>Math.hypot(a[0],a[1],a[2]), norm:a=>{const l=Math.hypot(a[0],a[1],a[2])||1;return [a[0]/l,a[1]/l,a[2]/l];}, mix:(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t] };
export const clamp=(x,a=0,b=1)=>x<a?a:x>b?b:x, lerp=(a,b,t)=>a+(b-a)*t, sstep=(a,b,x)=>{const t=clamp((x-a)/(b-a));return t*t*(3-2*t);};
export const smin=(a,b,k)=>{ if(k<=0) return Math.min(a,b); const h=Math.max(k-Math.abs(a-b),0)/k; return Math.min(a,b)-h*h*k*.25; };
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
export function mesh(sdf,lo,hi,h){
  const n=[0,1,2].map(i=>Math.ceil((hi[i]-lo[i])/h)+1),[nx,ny,nz]=n,B=8,g=new Float32Array(nx*ny*nz);const id=(i,j,k)=>i+nx*(j+ny*k);
  for(let k=0;k<nz;k+=B)for(let j=0;j<ny;j+=B)for(let i=0;i<nx;i+=B){const c=sdf(lo[0]+(i+B/2)*h,lo[1]+(j+B/2)*h,lo[2]+(k+B/2)*h),far=Math.abs(c)>B*h*1.25;
    for(let z=k;z<Math.min(k+B,nz);z++)for(let y=j;y<Math.min(j+B,ny);y++)for(let x=i;x<Math.min(i+B,nx);x++)g[id(x,y,z)]=far?c:sdf(lo[0]+x*h,lo[1]+y*h,lo[2]+z*h);}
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
    if(closeU&&capV){let vol=0;const T=i=>[this.p[i*3],this.p[i*3+1],this.p[i*3+2]];for(let i=f0;i<this.f.length;i+=4){const[q,r,s,u]=this.f.slice(i,i+4).map(T);vol+=V.dot(q,V.cross(r,s))+V.dot(q,V.cross(s,u));}if(vol<0)for(let i=f0;i<this.f.length;i+=4){const x=this.f[i],y=this.f[i+1],z=this.f[i+2],w2=this.f[i+3];if(z===w2){this.f[i]=y;this.f[i+1]=x;}else{this.f[i+1]=w2;this.f[i+3]=y;}}}
    return this;}
  tube(curve,rad,nu,nv,col,{up=[0,0,1],flat=1,mod=null,loop=false}={}){const e=1e-3;let u0=null;const fr=[];for(let j=0;j<=nv;j++){const t=j/nv,c=curve(t),d=V.norm(V.sub(curve(Math.min(1,t+e)),curve(Math.max(0,t-e))));let b=loop?up:(u0||up);b=V.norm(V.sub(b,V.mul(d,V.dot(b,d))));u0=b;fr.push([c,b,V.cross(d,b)]);}
    return this.grid(nu,nv,(u,v)=>{const[c,b,s]=fr[Math.round(v*nv)],a=u*2*Math.PI;let r=rad(v);if(mod)r*=mod(u,v);return V.add(c,V.add(V.mul(s,Math.cos(a)*r),V.mul(b,Math.sin(a)*r*flat)));},col,{closeU:true,capV:!loop});}
  // A fur or hair lock: flat clump with strand grooves, sunk root, long pointed tip. a=root, b=bend, c=tip, n=outward, side=S-curve
  lock(a,b,c,n,w,th,col,{seg=9,side=0,ns=10}={}){const q=t=>V.add(V.add(V.mul(a,(1-t)*(1-t)),V.mul(b,2*t*(1-t))),V.mul(c,t*t));const sd=V.norm(V.cross(V.sub(c,a),n)),L=V.len(V.sub(c,a));const sq=t=>V.add(q(t),V.mul(sd,side*L*Math.sin(t*Math.PI*1.5)*t));
    const sec=[...Array(ns).keys()].map(i=>{const x=i/ns*2*Math.PI-Math.PI/2,up=Math.sin(x)>0;const g=up?1+.3*Math.cos(Math.cos(x)*Math.PI*2.6):1;return[Math.cos(x),Math.sin(x)*(up?.78*g:.5)];});
    return this.grid(ns,seg,(u,v)=>{const i=Math.round(u*ns)%ns,m=sq(v),d=V.norm(V.sub(sq(Math.min(1,v+.02)),sq(Math.max(0,v-.02))));let o=V.norm(V.sub(n,V.mul(d,V.dot(n,d))));const s=V.cross(d,o),k=v<.25?lerp(.7,1,sstep(0,.25,v)):Math.max(.015,1-Math.pow((v-.25)/.75,1.55));return V.add(m,V.add(V.mul(s,sec[i][0]*w*k),V.mul(o,sec[i][1]*th*Math.sqrt(k))));},(u,v,p)=>col(v,Math.max(0,Math.sin(u*2*Math.PI-Math.PI/2))),{closeU:true,capV:true,strand:true});}
  out(weld=false){if(weld){const m=new Map(),re=[],P=[],Cc=[];for(let i=0;i<this.p.length/3;i++){const k=[0,1,2].map(j=>Math.round(this.p[i*3+j]*2e5)).join();if(!m.has(k)){m.set(k,P.length/3);P.push(...this.p.slice(i*3,i*3+3));Cc.push(...this.c.slice(i*4,i*4+4));}re.push(m.get(k));}this.p=P;this.c=Cc;this.f=this.f.map(i=>re[i]);}
    return{p:new Float32Array(this.p),f:new Int32Array(this.f),c:new Float32Array(this.c),s:4};}}
export const hex=h=>[1,3,5].map(i=>{const c=parseInt(h.slice(i,i+2),16)/255;return c<=.04045?c/12.92:((c+.055)/1.055)**2.4;});
export function sdPoly(poly,x,y){let d=1e9,s=1;for(let i=0,j=poly.length-1;i<poly.length;j=i++){const[ax,ay]=poly[i],[bx,by]=poly[j];const ex=bx-ax,ey=by-ay,wx=x-ax,wy=y-ay,t=clamp((wx*ex+wy*ey)/(ex*ex+ey*ey));d=Math.min(d,(wx-ex*t)**2+(wy-ey*t)**2);const c1=y>=ay,c2=y<by,c3=ex*wy>ey*wx;if((c1&&c2&&c3)||(!c1&&!c2&&!c3))s=-s;}return s*Math.sqrt(d);}
