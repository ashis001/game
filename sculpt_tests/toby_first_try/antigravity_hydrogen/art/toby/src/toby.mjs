// toby.mjs: Toby (age 23), Pixar-style cartoon boy from toby_sheet.png.
// Metres, Z up, facing -Y, viewer's left is -X (Toby's right).
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,frameBox,spline,mesh,grad,push,Bag,hex,sdPoly,Model,paint,warp,frame,axes,hand,join,cavity} from './kit.mjs';
import {body,lengths} from './body.mjs';

const [,,OUT,q]=process.argv,Q=+(q||1);
const M=new Model(OUT),TAU=Math.PI*2,mx=(a,b,t)=>V.mix(a,b,clamp(t)),abs=Math.abs,sin=Math.sin,cos=Math.cos;
const mir=f=>(x,y,z)=>f(abs(x),y,z);

// Calibrated palette from colours.py + sheet swatches
const C={
  skin:hex('#efb28d'),skinD:hex('#cf8762'),blush:hex('#e5785d'),lip:hex('#df987d'),mouth:hex('#2a0d0c'),tongue:hex('#c45854'),teeth:hex('#faf7f0'),
  hair:hex('#7d4e34'),hairD:hex('#4c2c1b'),hairL:hex('#a6704c'),
  iris:hex('#5c3119'),irisL:hex('#8c5328'),pupil:hex('#0c0705'),sclera:hex('#fbf9f6'),lash:hex('#24140d'),
  hoodie:hex('#b4e168'),hoodieD:hex('#84b23c'),hoodieL:hex('#cef09a'),
  white:hex('#f2f2f2'),whiteD:hex('#cececa'),grey:hex('#dcdcd8'),greyD:hex('#b8b8b2')
};

// ================= JOINTS (measured from fig1 + fig3) =================
const SH_R=[-0.138,0.012,1.115], EL_R=[-0.244,-0.028,0.875], WR_R=[-0.232,-0.112,0.992];
const SH_L=[ 0.138,0.012,1.115], EL_L=[ 0.236, 0.015,0.872], WR_L=[ 0.230,-0.020,0.735];
const HP_R=[-0.094,0.000,0.610], KN_R=[-0.118,-0.006,0.380], AN_R=[-0.120,0.003,0.180];
const HP_L=[ 0.094,0.000,0.610], KN_L=[ 0.118,-0.006,0.380], AN_L=[ 0.120,0.003,0.180];

// ================= HEAD, FACE & NECK =================
const EYE=[0.048,-0.125,1.452], ER=0.036;
const headShapes={
  skull:ell([0,-0.012,1.490],[0.120,0.136,0.132]),
  face:ell([0,-0.056,1.454],[0.114,0.106,0.122]),
  cheek:ell([0.060,-0.090,1.392],[0.060,0.058,0.050]),
  jaw:ell([0,-0.060,1.352],[0.100,0.092,0.054]),
  chin:ell([0,-0.112,1.308],[0.052,0.046,0.025]),
  bridge:cone([0,-0.155,1.456],[0,-0.172,1.426],0.010,0.011),
  noseTip:ell([0,-0.177,1.421],[0.017,0.016,0.013]),
  noseWing:ell([0.012,-0.171,1.415],[0.0085,0.0085,0.0075]),
  lid:sph(EYE,ER+0.0062),
  ball:sph(EYE,ER+0.0005),
};

// Ears: tucked cleanly at x=±0.145 with genuine concave inner concha bowl
const earN=V.norm([0.62,-0.78,0.04]), earU=V.norm([0.04,0.08,1.0]), earS=V.cross(earU,earN);
const earC=[0.145,0.020,1.399];
const earOuter=frameEll(earC,[earS,earU,earN],[0.030,0.043,0.015]);
const earInner=frameEll(V.add(earC,V.mul(earN,0.006)),[earS,earU,earN],[0.018,0.028,0.012]);
const earLobe=frameEll([0.141,0.018,1.366],[earS,earU,earN],[0.015,0.016,0.012]);
const earRoot=cone([0.100,0.010,1.398],[0.140,0.018,1.398],0.025,0.021);

const smileMidZ=x=>1.345+6.2*x*x;
const mouthPocket=(x,y,z)=>{
  const u=x/0.044, v=(z-smileMidZ(x))/0.0115;
  return Math.max((Math.hypot(u,v)-1.0)*0.0115, y+0.120, -y-0.175);
};
const lipTop=(x,y,z)=>{
  const u=clamp(x/0.045,0,1), zc=1.356+4.2*x*x;
  const dy=y+0.155-0.3*x*x;
  return Math.hypot(Math.max(0,x-0.043), dy, z-zc)-0.0044*(1-0.35*u);
};
const lipBot=(x,y,z)=>{
  const u=clamp(x/0.043,0,1), zc=1.331+6.2*x*x;
  const dy=y+0.152-0.3*x*x;
  return Math.hypot(Math.max(0,x-0.041), dy, z-zc)-0.0052*(1-0.35*u);
};

const eyeOpen=(x,y,z)=>{
  const u=x-EYE[0], v=z-EYE[2];
  const rx=0.0305, q=1-(u/rx)**2;
  if(q<0)return Math.hypot(Math.max(0,abs(u)-rx), Math.max(0,abs(v)-0.003))+0.001;
  const up=0.0265*Math.pow(q,0.60);
  const lo=0.0242*Math.pow(q,0.65);
  return Math.max(v-up, -lo-v);
};

const neckCone=cone([0,-0.022,1.10],[0,-0.032,1.33],0.042,0.037);
const chestBase=ell([0,-0.015,1.08],[0.105,0.068,0.060]);

const headSdf=mir((x,y,z)=>{
  const s=headShapes;
  let d=smin(s.skull(x,y,z),s.face(x,y,z),0.065);
  d=smin(d,s.cheek(x,y,z),0.040);
  d=smin(d,s.jaw(x,y,z),0.042);
  d=smin(d,s.chin(x,y,z),0.028);
  d=smin(d,s.bridge(x,y,z),0.024);
  d=smin(d,s.noseTip(x,y,z),0.016);
  d=smin(d,s.noseWing(x,y,z),0.010);
  d=smax(d,-ell([0.008,-0.175,1.409],[0.0040,0.0055,0.0032])(x,y,z),0.003);
  d=smax(d,-mouthPocket(x,y,z),0.0038);
  d=smin(d,lipTop(x,y,z),0.0045);
  d=smin(d,lipBot(x,y,z),0.0055);
  d+=0.0028*Math.exp(-(((x-0.045)**2+(z-1.358)**2+(y+0.148)**2)/0.00016));
  d=smax(d,-ell([EYE[0],-0.155,EYE[2]],[0.028,0.020,0.025])(x,y,z),0.014);
  d=smin(d,s.lid(x,y,z),0.010);
  if(y<EYE[1]+0.006)d=smax(d,-eyeOpen(x,y,z),0.0020);
  d=Math.max(d,-s.ball(x,y,z));
  let e=smin(earRoot(x,y,z),smax(earOuter(x,y,z),-earInner(x,y,z),0.0045),0.010);
  e=smin(e,earLobe(x,y,z),0.006);
  d=smin(d,e,0.012);
  d=smin(d,neckCone(x,y,z),0.022);
  d=smin(d,chestBase(x,y,z),0.025);
  return d;
});

const skinCol=(x0,y,z)=>{
  const x=abs(x0);
  let c=mx(C.skin,C.skinD,0.08+0.05*noise(x0*18,y*18,z*18));
  if(z>1.26){
    const cheekD=Math.hypot((x-0.060)/0.040,(z-1.392)/0.030,(y+0.145)/0.045);
    c=mx(c,C.blush,0.52*sstep(1.1,0.2,cheekD));
    const noseD=Math.hypot(x/0.022,(z-1.421)/0.016,(y+0.177)/0.020);
    c=mx(c,C.blush,0.42*sstep(1.1,0.2,noseD));
    const earD=earInner(x,y,z);
    if(earD<0.010&&x>0.13)c=mx(c,C.blush,0.45*sstep(0.010,0.001,earD));
    // No orange lip-ring; keep natural skin on lower lip and dark crease strictly inside pocket
    const mc=mouthPocket(x,y,z);
    if(mc<0.0005&&y<-0.12&&y>-0.149)c=mx(C.mouth,c,sstep(-0.002,0.001,mc));
    const eo=eyeOpen(x,y,z);
    if(y<-0.12&&eo<0.0042&&z>EYE[2]+0.002)c=mx(c,C.lash,0.85*sstep(0.0042,0.001,eo));
  }
  return c;
};

M.part('Head','Skin',()=>mesh(headSdf,[-0.22,-0.22,0.98],[0.22,0.16,1.65],0.0020*Q),skinCol);

// ================= EYES, BROWS, TEETH, TONGUE =================
M.part('Eyes','Eye',()=>{
  const bag=new Bag();
  for(const s of[-1,1]){
    const c=[EYE[0]*s,EYE[1],EYE[2]];
    bag.grid(48,36,(u,v)=>{
      const t=0.02+v*(Math.PI-0.04), a=u*TAU;
      const r=ER*(1+0.022*Math.exp(-((t/0.55)**4)));
      return[c[0]+sin(t)*cos(a)*r, c[1]-cos(t)*r, c[2]+sin(t)*sin(a)*r];
    },(u,v)=>{
      const t=v*Math.PI, a=u*TAU;
      const PU=0.27, IR=0.56;
      if(t<PU)return C.pupil;
      if(t<IR){
        const k=(t-PU)/(IR-PU);
        let col=mx(C.iris,C.irisL,0.6*sstep(0.15,0.75,k)*(0.8+0.2*sin(a*20)));
        return mx(col,C.pupil,0.55*sstep(0.84,1.0,k));
      }
      return mx(C.sclera,hex('#e4dcd6'),sstep(0.65,1.3,t));
    },{closeU:true,capV:true});
  }
  return bag.out();
});

M.part('Brows','Fur',()=>{
  const bag=new Bag();
  for(const s of[-1,1]){
    const p=spline([[0.020*s,-0.154,1.495],[0.046*s,-0.151,1.503],[0.070*s,-0.139,1.500],[0.088*s,-0.122,1.488]]);
    bag.tube(p,v=>0.0175*lerp(1.0,0.65,v*v)*(v<0.14?lerp(0.6,1.0,v/0.14):1)*(v>0.82?lerp(1.0,0.35,(v-0.82)/0.18):1),14,28,(u,v)=>mx(C.hairD,C.hair,0.18+0.35*sin(v*Math.PI)+0.10*noise(u*6,v*12,1)),{flat:0.55});
  }
  return bag.out();
});

M.part('Teeth','Shell',()=>{
  const bag=new Bag();
  const arc=u=>{const a=(u-0.5)*1.08;return[sin(a)*0.044,-0.110-cos(a)*0.046];};
  bag.grid(28,8,(u,v)=>{
    const[x,y]=arc(u), z=lerp(1.348,1.358,v)+0.0025*(u-0.5)**2*4;
    return[x,y,z];
  },()=>C.teeth);
  const tg=ell([0,-0.135,1.334],[0.022,0.016,0.006]);
  const tm=paint(mesh(tg,[-0.03,-0.155,1.32],[0.03,-0.11,1.348],0.002*Q),()=>C.tongue);
  return join([bag.out(),tm]);
});
M.part('MouthBack','Clay',()=>{
  const mb=ell([0,-0.132,1.344],[0.038,0.016,0.012]);
  return mesh(mb,[-0.05,-0.155,1.32],[0.05,-0.11,1.365],0.0022*Q);
},()=>C.mouth);

// ================= CURLY BROWN HAIR (Smooth Volumetric Cloud + Lush Flowing S-Curls) =================
const hairBlobs=(()=>{
  const out=[];
  for(const[x,y,z,rx,ry,rz]of[
    // Wide lush temples & pompadour wave matching fig1 (x=±0.175 at z=1.54..1.58) & fig3_side
    [-0.05,-0.120,1.615,0.058,0.064,0.052], [ 0.00,-0.132,1.635,0.064,0.068,0.055], [ 0.05,-0.120,1.615,0.058,0.064,0.052],
    [-0.126,-0.055,1.572,0.062,0.062,0.058], [ 0.126,-0.055,1.572,0.062,0.062,0.058],
    [-0.132,-0.015,1.535,0.054,0.058,0.052], [ 0.132,-0.015,1.535,0.054,0.058,0.052],
    [-0.05,-0.035,1.665,0.068,0.066,0.050], [ 0.04,-0.035,1.665,0.068,0.066,0.050],
    [-0.10, 0.025,1.622,0.066,0.065,0.052], [ 0.10, 0.025,1.622,0.066,0.065,0.052],
    [ 0.00, 0.045,1.648,0.074,0.068,0.052], [ 0.00, 0.092,1.568,0.090,0.065,0.068],
    [-0.10, 0.064,1.535,0.060,0.056,0.058], [ 0.10, 0.064,1.535,0.060,0.056,0.058],
    [-0.07, 0.082,1.455,0.054,0.046,0.056], [ 0.07, 0.082,1.455,0.054,0.046,0.056],
    [ 0.00, 0.084,1.445,0.078,0.048,0.060],
    [-0.05, 0.066,1.360,0.048,0.040,0.046], [ 0.05, 0.066,1.360,0.048,0.040,0.046],
    [ 0.00, 0.068,1.345,0.062,0.040,0.044],
    // Short compact sideburns in front of ears
    [-0.115,-0.015,1.480,0.028,0.032,0.050], [ 0.115,-0.015,1.480,0.028,0.032,0.050],
    [-0.118, 0.002,1.430,0.020,0.024,0.032], [ 0.118, 0.002,1.430,0.020,0.024,0.032],
  ])out.push(ell([x,y,z],[rx,ry,rz]));
  return out;
})();

const hairMassSdf=(x,y,z)=>{
  const hlZ=lerp(1.532,1.285,sstep(-0.11,0.09,y))+(abs(x)>0.095&&y<-0.01?-0.08*sstep(0.095,0.125,abs(x))*sstep(-0.08,0.02,y):0);
  const base=smin(headShapes.skull(abs(x),y,z),headShapes.face(abs(x),y,z),0.065);
  let d=smax(base-0.016, hlZ-z, 0.014);
  for(const b of hairBlobs)d=smin(d,b(x,y,z),0.028);
  if(abs(d)<0.03){
    const w1=sin(x*46+y*34+noise(x*14,y*14,z*14)*3.5);
    const w2=sin(z*42-x*28+noise(x*18+3,y*18,z*18)*3.0);
    d+=0.0032*w1*w2;
  }
  const earCut=frameEll([0.145,0.020,1.399],[earS,earU,earN],[0.036,0.047,0.026]);
  d=smax(d,-earCut(abs(x),y,z),0.010);
  return d;
};

M.part('HairMass','Fur',()=>mesh(hairMassSdf,[-0.24,-0.25,1.24],[0.24,0.24,1.76],0.0032*Q),(x,y,z)=>{
  const cv=cavity(hairMassSdf,[x,y,z],0.016);
  let c=mx(C.hairD,C.hair,0.28+0.72*sstep(0.25,0.95,cv));
  return mx(c,C.hairL,0.26*sstep(0.75,1.0,cv)+0.10*noise(x*24,y*24,z*24));
});

M.part('HairCurls','Fur',()=>{
  const bag=new Bag(), R=rng(99), rr=(a,b)=>a+(b-a)*R();
  const curlCol=(k)=>(u,v,p)=>{
    const gr=0.5+0.5*sin(u*TAU*4);
    let c=mx(C.hairD,C.hair,0.32+0.64*gr);
    return mx(c,C.hairL,0.32*sstep(0.45,1.0,gr)*sstep(0.15,0.9,v)+0.10*noise(p[0]*28+k,p[1]*28,p[2]*28));
  };
  const lock=(pts,r0,r1,k,flat=0.68,nv=26)=>{
    const c=spline(pts);
    bag.tube(c,v=>lerp(r0,r1,v)*Math.pow(clamp(sin(clamp(v,0.02,0.98)*Math.PI),0.38,1),0.35),16,nv,curlCol(k),{flat,mod:(u,v)=>1+0.12*sin(u*TAU*4+k)+0.04*sin(v*10)});
  };
  // Pompadour, side-temple waves & front fringe curls (including front-center curls filling forehead dome)
  const frontCurls=[
    [[-0.045,-0.095,1.56],[-0.078,-0.162,1.602],[-0.045,-0.182,1.652],[0.015,-0.145,1.685]],
    [[ 0.010,-0.090,1.56],[-0.015,-0.172,1.615],[ 0.015,-0.185,1.672],[0.070,-0.132,1.685]],
    [[ 0.055,-0.095,1.55],[ 0.048,-0.162,1.600],[ 0.088,-0.150,1.648],[0.114,-0.090,1.645]],
    [[-0.092,-0.085,1.54],[-0.122,-0.130,1.576],[-0.110,-0.125,1.632],[-0.062,-0.095,1.672]],
    [[-0.020,-0.040,1.60],[-0.048,-0.105,1.662],[-0.010,-0.125,1.708],[0.046,-0.085,1.702]],
    [[ 0.035,-0.035,1.59],[ 0.018,-0.095,1.658],[ 0.062,-0.102,1.696],[0.102,-0.050,1.672]],
    [[-0.075,-0.040,1.58],[-0.110,-0.082,1.632],[-0.085,-0.082,1.685],[-0.030,-0.050,1.702]],
    [[ 0.078,-0.060,1.54],[ 0.110,-0.100,1.585],[ 0.124,-0.065,1.628],[0.092,-0.020,1.652]],
    // Front-center S-curls right above fringe so zero smooth flat patch shows in face closeup
    [[-0.035,-0.145,1.565],[-0.010,-0.172,1.592],[0.028,-0.168,1.625],[0.055,-0.135,1.640]],
    [[ 0.040,-0.145,1.562],[ 0.010,-0.170,1.588],[-0.032,-0.168,1.618],[-0.065,-0.135,1.632]],
    [[-0.085,-0.120,1.560],[-0.055,-0.162,1.582],[-0.025,-0.176,1.610],[0.012,-0.160,1.625]],
    [[ 0.085,-0.115,1.560],[ 0.055,-0.158,1.582],[ 0.025,-0.172,1.608],[-0.015,-0.155,1.622]],
    // Wide side-temple curls filling fig1 silhouette at z=1.50..1.58
    [[-0.135,-0.045,1.56],[-0.162,-0.030,1.535],[-0.155, 0.010,1.500],[-0.128, 0.035,1.475]],
    [[ 0.135,-0.045,1.56],[ 0.162,-0.030,1.535],[ 0.155, 0.010,1.500],[ 0.128, 0.035,1.475]],
    [[ 0.005,-0.132,1.558],[-0.035,-0.158,1.550],[-0.078,-0.145,1.560],[-0.105,-0.108,1.548]],
    [[-0.005,-0.132,1.558],[ 0.042,-0.156,1.550],[ 0.082,-0.135,1.558],[ 0.108,-0.092,1.542]],
  ];
  frontCurls.forEach((pts,i)=>lock(pts,0.028,0.018,i*1.7,0.66,26));

  for(let r=0;r<4;r++){
    const z0=lerp(1.65,1.43,r/3), n=12+r*2;
    for(let i=0;i<n;i++){
      const a=lerp(-2.35,2.35,(i+0.5*(r%2))/n)+rr(-0.05,0.05);
      if(abs(a)>2.05&&z0<1.62)continue;
      const dx=sin(a), dy=cos(a), sw=rr(-0.028,0.028);
      const pts=[[dx*0.102,dy*0.112,z0+0.025],[dx*0.122+sw*0.4,dy*0.128,z0],[dx*0.120+sw,dy*0.126,z0-0.042],[dx*0.096+sw*1.1,dy*0.104,z0-0.082]].map(p=>push(hairMassSdf,p,-0.005));
      lock(pts,0.025,0.018,r*16+i,0.72,22);
    }
  }
  for(let i=0;i<9;i++){
    const a=lerp(-1.50,1.50,i/8), dx=sin(a), dy=cos(a), sw=0.014*sin(i*1.9);
    const p0=push(hairMassSdf,[dx*0.095,0.01+dy*0.108,1.430],-0.004);
    const p1=push(hairMassSdf,[dx*0.108+sw,0.01+dy*0.118,1.380],-0.004);
    const p2=push(hairMassSdf,[dx*0.092+sw*0.5,0.01+dy*0.102,1.318],-0.014);
    lock([p0,p1,p2],0.024,0.012,50+i,0.72,22);
  }
  return bag.out();
});

// ================= WHITE CREW-NECK T-SHIRT (sits inside green hoodie V-collar) =================
M.part('Shirt','Cloth',()=>{
  const sh=(x,y,z)=>{
    const body=smax(cone([0,-0.020,1.06],[0,-0.028,1.182],0.060,0.052)(x,y,z), 1.07-z, 0.008);
    const inner=cone([0,-0.022,1.06],[0,-0.030,1.22],0.048,0.037)(x,y,z);
    const rim=Math.hypot(Math.hypot(x,(y+0.028))-0.045, z-1.181)-0.010;
    return smin(Math.max(body,-inner),rim,0.006);
  };
  return mesh(sh,[-0.11,-0.12,1.02],[0.11,0.08,1.26],0.0018*Q);
},(x,y,z)=>mx(C.whiteD,C.white,0.78+0.18*sstep(1.15,1.185,z)));

// ================= UNIFIED LIME-GREEN HOODIE + FOLDED HOOD + POCKET =================
const hoodieRows=[
  [0.625, 0, 0.170, -0.106, 0.108, 2.35],
  [0.675, 0, 0.174, -0.112, 0.112, 2.35],
  [0.720, 0, 0.176, -0.118, 0.116, 2.35],
  [0.835, 0, 0.174, -0.116, 0.118, 2.35],
  [0.980, 0, 0.168, -0.112, 0.116, 2.40],
  [1.085, 0, 0.160, -0.104, 0.114, 2.35],
  [1.165, 0, 0.128, -0.078, 0.096, 2.20],
  [1.200, 0, 0.072, -0.058, 0.068, 2.10],
];
const hb=body({
  torso:hoodieRows,
  limbs:{
    armR:[
      [...SH_R,0.072,'SH'],
      [lerp(SH_R[0],EL_R[0],.5),lerp(SH_R[1],EL_R[1],.5),lerp(SH_R[2],EL_R[2],.5),0.074],
      [...EL_R,0.075,'EL'],
      [lerp(EL_R[0],WR_R[0],.42),lerp(EL_R[1],WR_R[1],.42),lerp(EL_R[2],WR_R[2],.42),0.072],
      [lerp(EL_R[0],WR_R[0],.74),lerp(EL_R[1],WR_R[1],.74),lerp(EL_R[2],WR_R[2],.74),0.062],
      [lerp(EL_R[0],WR_R[0],.81),lerp(EL_R[1],WR_R[1],.81),lerp(EL_R[2],WR_R[2],.81),0.022,'WR']
    ],
    armL:[
      [...SH_L,0.072,'SH'],
      [lerp(SH_L[0],EL_L[0],.5),lerp(SH_L[1],EL_L[1],.5),lerp(SH_L[2],EL_L[2],.5),0.074],
      [...EL_L,0.073,'EL'],
      [lerp(EL_L[0],WR_L[0],.42),lerp(EL_L[1],WR_L[1],.42),lerp(EL_L[2],WR_L[2],.42),0.070],
      [lerp(EL_L[0],WR_L[0],.74),lerp(EL_L[1],WR_L[1],.74),lerp(EL_L[2],WR_L[2],.74),0.060],
      [lerp(EL_L[0],WR_L[0],.81),lerp(EL_L[1],WR_L[1],.81),lerp(EL_L[2],WR_L[2],.81),0.022,'WR']
    ]
  },
  blend:0.55
});

const pocketBox=(x0,y,z)=>{
  const x=abs(x0), zc=(z-0.682)/0.155;
  const hw=lerp(0.120,0.084,clamp(zc));
  return Math.max(x-hw, 0.680-z, z-0.840, y+0.095, -y-0.140);
};
const pocketEntry=(x0,y,z)=>{
  const x=abs(x0);
  const dLine=abs((x-0.104)*0.88 + (z-0.755)*0.45);
  return Math.max(dLine-0.007, z-0.812, 0.698-z, y+0.120, -y-0.148);
};

const uR=V.norm(V.sub(WR_R,EL_R)), cR=V.mix(EL_R,WR_R,0.85);
const uL=V.norm(V.sub(WR_L,EL_L)), cL=V.mix(EL_L,WR_L,0.85);
const localWristCut=(x,y,z,c,u)=>{
  const d=Math.hypot(x-c[0],y-c[1],z-c[2]);
  if(d>0.058)return -1;
  return V.dot(V.sub([x,y,z],c),u);
};

const hoodDrapeSdf=(x0,y,z)=>{
  const x=abs(x0);
  // Crisp folded front V-collar framing Shirt + compact upper-back hood matching fig3_side
  const frontRim=cone([0.116,0.008,1.196],[0,-0.098,1.152],0.028,0.023)(x,y,z);
  const sideRoll=ell([0.106,-0.002,1.186],[0.040,0.048,0.028])(x,y,z);
  const backHood=cone([0,0.082,1.190],[0,0.096,1.075],0.105,0.090)(x,y,z);
  const hoodTip=ell([0,0.108,1.185],[0.110,0.056,0.042])(x,y,z);
  const collarCut=cone([0,-0.010,1.155],[0,-0.020,1.29],0.056,0.048)(x,y,z);
  let d=smin(frontRim,sideRoll,0.015);
  d=smin(d,backHood,0.022);
  d=smin(d,hoodTip,0.022);
  d=smax(d,-collarCut,0.007);
  if(y>0.06&&z>1.06)d+=0.0028*Math.exp(-((x/0.007)**2)) + 0.0024*sin(x*26+z*18);
  return d;
};

const hoodieSdf=(x,y,z)=>{
  let d=hb.f(x,y,z);
  d=smax(d,-cone([0,-0.022,1.10],[0,-0.035,1.25],0.068,0.056)(x,y,z),0.005);
  d=smin(d,hoodDrapeSdf(x,y,z),0.016);
  if(z<0.685){
    const rib=0.0012*sin(Math.atan2(y,x)*36)*sstep(0.628,0.642,z);
    d+=0.005*sstep(0.680,0.665,z) - rib*sstep(0.675,0.660,z);
  }
  const pk=pocketBox(x,y,z);
  d=smin(d,pk,0.008);
  d=smax(d,-pocketEntry(x,y,z),0.005);
  if(abs(d)<0.025){
    const chestF=0.0032*sin(x*26+z*14)*sstep(0.68,0.85,z)*sstep(1.15,1.0,z);
    const backF=y>0.04?0.0040*sin(x*20-z*12)*sstep(0.68,0.9,z):0;
    d+=chestF+backF;
    const eR=Math.hypot(x-EL_R[0],y-EL_R[1],z-EL_R[2]);
    if(eR<0.10&&y<-0.01)d+=0.0035*sin((z-EL_R[2])*75)*sstep(0.10,0.03,eR);
  }
  return smax(d,0.626-z,0.004);
};

const hoodieCol=(x0,y,z)=>{
  const x=abs(x0);
  const cv=cavity(hoodieSdf,[x0,y,z],0.018);
  let c=mx(C.hoodieD,C.hoodie,0.38+0.62*sstep(0.25,0.95,cv));
  c=mx(c,C.hoodieL,0.12*noise(x0*45,y*45,z*45));
  const pk=pocketBox(x0,y,z);
  if(y<-0.09&&abs(pk)<0.006&&z>0.682&&z<0.842)c=mx(c,C.hoodieD,0.38*sstep(0.006,0.001,abs(pk)));
  c=mx(c,C.hoodieD,0.45*Math.exp(-(((z-0.674)/0.0035)**2)));
  return c;
};

M.part('Hoodie','Cloth',()=>mesh(hoodieSdf,[-0.42,-0.28,0.58],[0.42,0.30,1.36],0.0038*Q),hoodieCol);

// ================= GREY WRIST CUFFS & DRAWSTRINGS =================
M.part('Cuffs','Cloth',()=>{
  const bag=new Bag();
  const cuff=(c0,c1,r)=>{
    const sp=spline([c0,V.mix(c0,c1,0.5),c1]);
    bag.tube(sp,v=>r*(v<0.06?lerp(0.85,1,v/0.06):v>0.94?lerp(1,0.85,(v-0.94)/0.06):1),48,20,(u,v)=>mx(C.greyD,C.grey,0.58+0.32*sin(u*TAU*18)),{mod:(u,v)=>1+0.035*sin(u*TAU*18)});
  };
  cuff(V.mix(EL_R,WR_R,0.82),V.mix(EL_R,WR_R,1.02),0.038);
  cuff(V.mix(EL_L,WR_L,0.82),V.mix(EL_L,WR_L,1.02),0.038);
  return bag.out();
});

M.part('Drawstrings','Cloth',()=>{
  const bag=new Bag();
  for(const s of[-1,1]){
    const p=spline([[0.048*s,-0.095,1.158],[0.049*s,-0.115,1.100],[0.049*s,-0.119,1.020],[0.048*s,-0.120,0.955]]);
    bag.tube(p,v=>0.0046*(v>0.94?lerp(1.0,0.4,(v-0.94)/0.06):1),12,24,(u,v)=>mx(C.whiteD,C.white,0.7+0.25*sstep(0.9,0.2,v)));
  }
  return bag.out();
});

// ================= HANDS =================
const fR=V.norm([-0.68,-0.36,0.63]), zR=V.norm([0.22,-0.78,0.58]), yR=V.cross(zR,fR);
const hR=hand({curl:[[0.08,0.12,0.10],[0.06,0.10,0.08],[0.08,0.12,0.10],[0.12,0.16,0.14]],spread:0.14,thick:1.25,wrist:0.85});
const fL=V.norm([0.05,-0.08,-1.0]), zL=V.norm([-0.96,-0.25,0.06]), yL=V.cross(zL,fL);
const hL=hand({curl:[[0.18,0.34,0.28],[0.22,0.38,0.32],[0.28,0.44,0.36],[0.34,0.48,0.40]],spread:0.08,thick:1.25,wrist:0.85});

M.part('Hands','Skin',()=>{
  const HS=0.0355;
  const trimR=(x,y,z)=>smax(hR.f(x,y,z),-x-0.35,0.25);
  const trimL=(x,y,z)=>smax(hL.f(x,y,z),-x-0.35,0.25);
  const mR=warp(paint(mesh(trimR,[-0.6,hR.lo[1],hR.lo[2]],hR.hi,0.045*Q),()=>C.skin),frame(WR_R,fR,yR,zR,HS));
  const mL=warp(paint(mesh(trimL,[-0.6,hL.lo[1],hL.lo[2]],hL.hi,0.045*Q),()=>C.skin),frame(WR_L,fL,yL,zL,HS));
  return join([mR,mL]);
});

// ================= OFF-WHITE JOGGERS & ANKLES =================
const joggerLeg=(HP,KN,AN)=>(x,y,z)=>{
  const th=cone(HP,KN,0.085,0.077)(x,y,z);
  const calf=cone(KN,[AN[0],AN[1],0.232],0.077,0.079)(x,y,z);
  const gather=ell([AN[0],AN[1],0.275],[0.084,0.086,0.048])(x,y,z);
  const cuff=cone([AN[0],AN[1],0.228],[AN[0],AN[1],0.178],0.055,0.052)(x,y,z);
  let d=smin(th,calf,0.026);
  d=smin(d,gather,0.024);
  d=smin(d,cuff,0.004);
  if(abs(d)<0.02){
    if(z>0.22&&z<0.40)d+=0.0026*sin(z*85+Math.atan2(y,x-AN[0])*2);
    const outX=abs(x-AN[0])-0.070;
    if(abs(y-AN[1])<0.015&&outX>0&&z>0.23)d-=0.0018*Math.exp(-(((y-AN[1])/0.006)**2));
  }
  if(z<0.228&&z>0.178)d-=0.0015*sin(Math.atan2(y-AN[1],x-AN[0])*24);
  return smax(d, 0.176-z, 0.004);
};

const joggersSdf=(x,y,z)=>{
  const seat=ell([0,0.005,0.615],[0.162,0.098,0.088])(x,y,z);
  const d=smin(seat,Math.min(joggerLeg(HP_R,KN_R,AN_R)(x,y,z),joggerLeg(HP_L,KN_L,AN_L)(x,y,z)),0.032);
  return smax(d,z-0.665,0.008);
};
M.part('Joggers','Cloth',()=>mesh(joggersSdf,[-0.25,-0.16,0.16],[0.25,0.16,0.69],0.0036*Q),(x,y,z)=>{
  const cv=cavity(joggersSdf,[x,y,z],0.022);
  let c=mx(C.whiteD,C.white,0.45+0.55*sstep(0.3,0.95,cv));
  if(z<0.232)c=mx(c,C.greyD,0.25*Math.exp(-(((z-0.228)/0.0035)**2)));
  return c;
});

M.part('Ankles','Skin',()=>{
  const ank=(x,y,z)=>{
    const r=smax(smax(cone([AN_R[0],AN_R[1],0.08],[AN_R[0],AN_R[1],0.22],0.042,0.036)(x,y,z),0.075-z,0.006),z-0.22,0.006);
    const l=smax(smax(cone([AN_L[0],AN_L[1],0.08],[AN_L[0],AN_L[1],0.22],0.042,0.036)(x,y,z),0.075-z,0.006),z-0.22,0.006);
    return Math.min(r,l);
  };
  return mesh(ank,[-0.19,-0.09,0.05],[0.19,0.09,0.26],0.0028*Q);
},()=>C.skin);

// ================= GREEN & WHITE LOW-TOP SNEAKERS (Exact Panels + Push-Placed X-Laces) =================
const shoeLocal=(x,y,z)=>{
  const xyR=Math.hypot(x/0.077,(y+0.052)/0.168)-1.0;
  // Crisp flat 3.8 cm sole
  const sole=smax(Math.max(xyR*0.077, -z, z-0.038),-z,0.003);
  const toeDome=ell([0,-0.078,0.052],[0.073,0.142,0.038])(x,y,z);
  const instep=cone([0,-0.105,0.052],[0,0.012,0.098],0.060,0.058)(x,y,z);
  // Heel collar with natural dip on sides under ankle bone
  const collar=cone([0,0.025,0.060],[0,0.028,0.132],0.065,0.053)(x,y,z);
  const sideDip=ell([0,-0.008,0.138],[0.076,0.042,0.026])(x,y,z);
  const tongue=cone([0,-0.082,0.072],[0,-0.006,0.126],0.028,0.030)(x,y,z);
  const ankleCut=cone([0,0.022,0.065],[0,0.024,0.175],0.039,0.039)(x,y,z);
  let up=smin(toeDome,instep,0.014);
  up=smin(up,smax(collar,-sideDip,0.008),0.014);
  up=smin(up,tongue,0.006);
  up=smax(up,-ankleCut,0.005);
  let d=smin(sole,up,0.004);
  d+=0.0008*Math.exp(-(((z-0.038)/0.0028)**2));
  const tc=Math.hypot(x/0.050,(y+0.130)/0.058)-1.0;
  if(z>0.044&&z<0.085)d+=0.0010*Math.exp(-((tc/0.08)**2));
  return smax(d,-z,0.003);
};
const shoeCol=(x,y,z)=>{
  if(z<0.038)return mx(C.whiteD,C.white,0.88);
  // White padded ankle collar ONLY behind y > -0.015 (so eyestay & tongue tip stay lime green!)
  if(z>0.106&&y>-0.010)return C.white;
  // White rounded toe-box vamp separated by a clean 1.8 cm green leather bridge from tongue/laces!
  const vampD=Math.hypot(x/0.046,(y+0.145)/0.048);
  if(vampD<1.0&&z>0.046)return C.white;
  // White tongue center under laces
  if(abs(x)<0.026&&y>-0.078&&y<-0.022&&z>0.088)return C.white;
  // Crisp diagonal white side stripe
  const stripeD=abs((y+0.018)*0.86 + (z-0.072)*0.50);
  if(abs(x)>0.046&&stripeD<0.016&&z>0.039&&z<0.112)return C.white;
  return C.hoodie;
};

const shoeAng=8*Math.PI/180;
const putShoe=(m,an,s)=>warp(m,frame([an[0],an[1],0],[cos(shoeAng),s*sin(shoeAng),0],[-s*sin(shoeAng),cos(shoeAng),0],[0,0,1],1));

M.part('Shoes','Cloth',()=>{
  const base=paint(mesh(shoeLocal,[-0.10,-0.24,-0.01],[0.10,0.14,0.19],0.0023*Q),shoeCol);
  return join([putShoe(base,AN_R,1), putShoe(base,AN_L,-1)]);
});

M.part('Laces','Cloth',()=>{
  const b=new Bag();
  // Vertical -Z raycast onto shoeLocal so laces ALWAYS sit directly on top of the sloped tongue!
  const onShoe=(lx,ly,off)=>{
    let z=0.18;
    for(let i=0;i<60;i++){const d=shoeLocal(lx,ly,z);if(d<0.0004)break;z-=Math.max(d*0.8,0.001);}
    return [lx,ly,z+off];
  };
  const addShoeLaces=(an,s)=>{
    const ca=cos(shoeAng), sa=s*sin(shoeAng);
    const W=([lx,ly,lz])=>[an[0]+lx*ca-ly*sa, an[1]+lx*sa+ly*ca, lz];
    const segs=[
      [[-0.026,-0.088],[0.026,-0.088]],
      [[-0.027,-0.086],[0.026,-0.058]],
      [[ 0.027,-0.086],[-0.026,-0.058]],
      [[-0.026,-0.056],[0.026,-0.030]],
      [[ 0.026,-0.056],[-0.026,-0.030]],
      [[-0.025,-0.028],[0.025,-0.010]],
      [[ 0.025,-0.028],[-0.025,-0.010]],
    ];
    for(const[a,c]of segs){
      const p0=onShoe(a[0],a[1],0.003), p1=onShoe(c[0],c[1],0.003);
      const mid=onShoe((a[0]+c[0])/2,(a[1]+c[1])/2,0.006);
      b.tube(spline([W(p0),W(mid),W(p1)]),()=>0.0048,10,12,()=>C.white);
    }
  };
  addShoeLaces(AN_R,1);
  addShoeLaces(AN_L,-1);
  return b.out();
});

M.done({
  closeups:[
    {label:'face',at:[0,-0.12,1.44],size:0.42},
    {label:'face_side',at:[0,-0.02,1.46],size:0.44,turn:90},
    {label:'hand_r',at:WR_R,size:0.22},
    {label:'hand_l',at:WR_L,size:0.22},
    {label:'shoes',at:[0,-0.05,0.09],size:0.44},
    {label:'back_hood',at:[0,0.06,1.16],size:0.48,turn:180}
  ],
  match:[
    {image:'sheet_clean.png',crop:[50,130,250,580],k:0.00308,cx:173.5,ground:701,turn:0},
    {image:'sheet_clean.png',crop:[500,130,170,580],k:0.00308,cx:583.0,ground:701,turn:90}
  ],
  backdrop:[0.95,0.92,0.85]
});
