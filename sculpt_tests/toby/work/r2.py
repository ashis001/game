t=open('toby.mjs').read()
def r(a,b):
    global t
    assert a in t,a[:80]
    t=t.replace(a,b,1)
r("spread:.17,thick:.93,lens:.80","spread:.225,thick:1.12,lens:.74")
r("const mk=h=>paint(mesh(h.f,h.lo,h.hi,.042*Q,true),col);","const mk=h=>paint(soft(mesh(h.f,h.lo,h.hi,.042*Q,true),Math.round(14/Q/Q)),col);")
r("const h=mk(q)" if "const h=mk(q)" in t else "h=mk(q),","h=mk(q),hb=BEND?warpEach(h,curlTest):h,")
r("warp(h,frame([s*o[0]","warp(s<0?hb:h,frame([s*o[0]")
r("[s*PN[0],0,PN[2]],SC))));}","[s*PN[0],0,PN[2]],SC)))).map?0:0;}") if False else None
r("// ================= HANDS","""// ---- soft: rub the clay smooth; and the bending test (BEND=1 with POSE=rest): the right arm and fingers are bent the way a skeleton would
function soft(m,it){const n=m.p.length/3,p=Float32Array.from(m.p);for(let k=0;k<it;k++){const s=new Float32Array(n*3),c=new Uint8Array(n);for(let i=0;i<m.f.length;i+=4)for(let e=0;e<4;e++){const a=m.f[i+e],b=m.f[i+(e+1)%4];if(a===b)continue;for(let q=0;q<3;q++)s[a*3+q]+=p[b*3+q];c[a]++;}for(let i=0;i<n;i++)if(c[i])for(let q=0;q<3;q++)p[i*3+q]+=.5*(s[i*3+q]/c[i]-p[i*3+q]);}return{...m,p};}
function warpEach(m,fn){const p=new Float32Array(m.p.length);for(let i=0;i<p.length;i+=3)p.set(fn(m.p[i],m.p[i+1],m.p[i+2]),i);return{...m,p};}
function rot(p,o,ax,a){const v=V.sub(p,o),c=Math.cos(a),s=Math.sin(a);return V.add(o,V.add(V.add(V.mul(v,c),V.mul(V.cross(ax,v),s)),V.mul(ax,V.dot(ax,v)*(1-c))));}
function curlTest(x,y,z){let p=[x,y,z];if(x<1.5||y>1.02+.30*(x-1.75))return p;const B=[.74,.25,-.25,-.72],S=[1.5,.5,-.5,-1.5].map(k=>k*.225);let f=0,d=9;B.forEach((b,i)=>{const e=Math.abs(y-b-S[i]*Math.max(0,x-1.75));if(e<d){d=e;f=i;}});
 const A=[.05,1.25,1.25,1.25][f],L=.74*[1,1.1,1.02,.83][f];for(const[k,g]of[[2,.56],[1,.74],[0,0]]){const xj=1.80+(k===0?0:k===1?1.02*L:1.76*L);p=rot(p,[xj,0,.0],[0,-1,0],A*sstep(xj-.16,xj+.16,x));}return p;}
function armTest(x,y,z){if(!BEND||x>0)return[x,y,z];let p=[-x,y,z];const v=V.sub(p,AS),t=V.dot(v,AD),rad=V.len(V.sub(v,V.mul(AD,t))),m=sstep(.135,.095,rad)*sstep(-.02,.05,t);if(t<.0)return[x,y,z];
 p=rot(p,on1(.195),V.norm([.15,-.9,.35]),1.45*m*sstep(.135,.255,t));p=rot(p,AS,[0,-1,0],.35*m*sstep(.0,.12,t));return[-p[0],p[1],p[2]];}

// ================= HANDS""")
r("M.part('Hoodie','Fleece',()=>mesh(","M.part('Hoodie','Fleece',()=>hoodCol(mesh(")
i=t.index("M.part('Hoodie','Fleece'");j=t.index("\nconst solidHem",i);s=t[i:j]
k=s.index(",true),(x,y,z)=>{");s=s[:k]+",true)));\nfunction hoodCol(m){return warpEach(paint(m,(x,y,z)=>{"+s[k+len(",true),(x,y,z)=>{"):]
assert s.rstrip().endswith("});"),s[-60:]
s=s.rstrip()[:-3]+"}),armTest);}"
t=t[:i]+s+t[j:]
r(".028,.0415,.0395,1.08,[0,1,0]);}return b.out();}",".028,.0415,.0395,1.08,[0,1,0]);}return warpEach(b.out(),armTest);}")
i=t.index(" if(REST){const PN");j=t.index("\n",i);l=t[i:j].replace("return join(","return warpEach(join(");l=l[:-2]+",armTest);}";t=t[:i]+l+t[j:]
open('toby.mjs','w').write(t)
