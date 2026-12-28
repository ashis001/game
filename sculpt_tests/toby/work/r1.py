t=open('toby.mjs').read()
def r(a,b):
    global t
    assert a in t,a[:80]
    t=t.replace(a,b,1)
# --- arms: POSE=rest gives two mirrored arms, straight, 45 degrees out, for the skeleton
i=t.index("const slL=limb("); j=t.index("// hood: a thick rolled collar")
old=t[i:j]
old=old.replace("const cuffA=V.norm([-.34,-.56,.76])","const cuffA=V.norm([-.55,-.42,.70])").replace("const slLcut","const slLcut")
new='''const REST=process.env.POSE==='rest',BEND=process.env.BEND==='1';
export const AS=[.122,.022,1.058],AD=V.norm([.72,0,-.69]),on1=t=>V.add(AS,V.mul(AD,t));
'''+old
for n in("slL=limb","WL=[","slLcut=","slR=limb","cuffA=","CR=[","slRcut="): assert n in new,n
new=new.replace("const slL=limb(","const slL=REST?limb([[...on1(0),.056],[...on1(.09),.0575],[...on1(.18),.062],[...on1(.262),.071],[...on1(.292),.0725]]):limb(")
new=new.replace("slLcut=(x,y,z)=>smax(","slLcut=REST?(x,y,z)=>smax(slL(x,y,z),V.dot(V.sub([x,y,z],AS),AD)-.325,.020):(x,y,z)=>smax(")
new=new.replace("const slR=limb(","const slR=REST?(x,y,z)=>slL(-x,y,z):limb(").replace("const slRcut=","const slRcut=REST?(x,y,z)=>slLcut(-x,y,z):")
t=t[:i]+new+t[j:]
r("mesh(hoodie,[-.34,-.20,.630],[.34,","mesh(hoodie,[REST?-.43:-.34,-.20,.630],[REST?.43:.34,")
r("const b=new Bag();cuffTube(b,V.add(WL","const b=new Bag();if(REST){for(const s of[1,-1]){const c=on1(.347);cuffTube(b,[s*c[0],c[1],c[2]],[s*AD[0],0,AD[2]],.028,.0415,.0395,1.08,[0,1,0]);}return b.out();}cuffTube(b,V.add(WL")
# --- hands: five digits that do not touch beyond the knuckles
i=t.index(" const r=hand({"); j=t.index("// ================= JOGGERS")
t=t[:i]+''' const F={spread:.17,thick:.93,lens:.80,wrist:1.1},SC=.0385;
 const r=hand({curl:[[.06,.12,.10],[.04,.10,.10],[.07,.14,.12],[.12,.18,.14]],thumb:[[.3,.72,.25],[.95,1.32,.42],[1.5,1.74,.52],[1.9,2.08,.55]],...F});
 const l=hand({curl:[[.30,.38,.28],[.34,.42,.30],[.38,.46,.34],[.42,.52,.38]],thumb:[[.3,.72,.35],[.9,1.18,.62],[1.42,1.36,.90],[1.82,1.34,1.12]],...F});
 const q=hand({curl:[.05,.09,.07],thumb:[[.3,.72,.28],[.92,1.28,.46],[1.44,1.68,.58],[1.84,1.98,.62]],...F});
 const mk=h=>paint(mesh(h.f,h.lo,h.hi,.042*Q,true),col);
 if(REST){const PN=V.norm([-AD[2]*-1,0,-AD[0]]),T=[0,-1,0],h=mk(q),o=on1(.381);return join([1,-1].map(s=>warp(h,frame([s*o[0],o[1],o[2]],[s*AD[0],0,AD[2]],T,[s*PN[0],0,PN[2]],SC))));}
 const X=V.norm([-.82,-.22,.53]),P0=V.norm([.22,-.80,.36]),Zp=V.norm(V.sub(P0,V.mul(X,V.dot(P0,X)))),Y=V.cross(X,Zp).map((v,i,a)=>a[2]<0?-v:v);
 const DL=V.norm([.03,-.10,-1]),PL=V.norm(V.sub([-.92,.34,0],V.mul(DL,V.dot([-.92,.34,0],DL)))),TL=V.cross(PL,DL).map((v,i,a)=>a[1]>0?-v:v);
 return join([warp(mk(r),frame(V.add(CR,V.mul(cuffA,.034)),X,Y,Zp,SC)),warp(mk(l),frame([.246,.004,.670],DL,TL,PL,SC))]);});

'''+t[j:]
i=t.index("closeups:[");j=t.index("],\n match",i)
t=t[:j]+",...(REST?[['hand R',[-.44,.0,.745],0],['hand R top',[-.44,.0,.745],50],['hand R back',[-.44,.0,.745],180],['hand L',[.44,.0,.745],0]]:[['hand R side',[-.27,-.13,.995],60],['hand R back',[-.27,-.13,.995],200],['hand L',[.246,0,.61],0],['hand L side',[.246,0,.61],-70]]).map(([label,at,turn])=>({label,at,size:.22,turn,high:.1}))"+t[j:]
open('toby.mjs','w').write(t)
