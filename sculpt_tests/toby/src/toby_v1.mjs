// toby.mjs: Pixar-style cartoon boy, Toby (age 23), matched to toby_sheet.png (Path 2).
// Round 2: fixes bald hair cap, plump swirling curls, right sleeve/cuff/hand clearance,
// clean face/nose/eyelids/brows, anchored trapezoid pocket, clean V-neck tee, tight soles & raised laces.
// Units: metres, Z up, front faces -Y, picture's left is -X.
import {
  V, clamp, lerp, sstep, smin, smax, noise, rng,
  ell, sph, cone, frameEll, frameBox, spline, mesh, grad, push,
  Bag, hex, Model, paint, warp, frame, hand
} from './kit.mjs';

const OUT = process.argv[2], Q = +(process.argv[3] || 1);
const M = new Model(OUT);

// ================= PALETTE (tuned against colours.py & toby_sheet.png swatches) =================
const C = {
  lime:     hex('#B0E45E'),
  limeL:    hex('#C8EE82'),
  limeD:    hex('#88B540'),
  limeRib:  hex('#9CC854'),
  pocketD:  hex('#76A134'),
  pants:    hex('#ECECE9'),
  pantsL:   hex('#F6F6F4'),
  pantsD:   hex('#C4C7C0'),
  cuff:     hex('#D7DAD5'),
  cuffD:    hex('#AEB2AA'),
  tee:      hex('#F2F2EF'),
  teeD:     hex('#D3D5D0'),
  white:    hex('#F4F4F1'),
  sole:     hex('#EAEBE8'),
  soleD:    hex('#C2C4BF'),
  hair:     hex('#7F4E33'),
  hairM:    hex('#965F3E'),
  hairL:    hex('#BC804F'),
  hairD:    hex('#4E2C19'),
  hairDeep: hex('#351B0D'),
  brow:     hex('#6E4229'),
  skin:     hex('#F4BD95'),
  skinL:    hex('#FCCFB0'),
  skinD:    hex('#D5916B'),
  blush:    hex('#E87D5E'), // richer warm peach-coral blush per colours.py!
  earIn:    hex('#DF7F63'),
  lip:      hex('#D47460'),
  mouthIn:  hex('#4B1C1B'),
  tongue:   hex('#DF7472'),
  teeth:    hex('#F5F2EB'),
  iris:     hex('#5C351B'),
  irisL:    hex('#9E6633'),
  irisD:    hex('#2D170A'),
  pupil:    hex('#0A0705'),
  sclera:   hex('#F8F6F2'),
  grommet:  hex('#7C8078'),
};

const mx = (a, b, t) => V.mix(a, b, clamp(t));
const mir = f => (x, y, z) => f(Math.abs(x), y, z);

// ================= SHARED JOINTS (measured from front_meas & side_meas) =================
const k = 0.003, G = 700, cxF = 173.5, cxS = 588;
const fx = px => (px - cxF) * k;
const fy = px => (cxS - px) * k; // side view faces RIGHT (+x_sheet -> -Y model)
const fz = py => (G - py) * k;

// Head center (aligned carefully with Fig 3 side view!)
const HZ = fz(236); // 1.392 m
const HY = fy(591); // -0.009 m — crisp profile match to Fig 3!
const h = (x, y, z) => [x, HY + y, HZ + z];

// Eyes (front_meas: x=155 & 191, y=227; side_meas: x=622, y=227)
const EYE = [0.052, HY - 0.103, fz(227)]; // z = 1.419 — peeks cleanly in side profile!
const ER = 0.0365;

// Ears (front_meas: outer x=115..231, y=235..261; side_meas: x=570, y=248)
const EAR_C = [0.140, fy(570), fz(248)]; // cute visible cartoon ears!

// Arms (Right arm greeting pose from Fig 1; Left arm relaxed hanging from Fig 1 & Fig 3)
const SH_R = [fx(122), 0.012, fz(340)];    // (-0.1545, 0.012, 1.080)
const EL_R = [fx(88), -0.012, fz(414)];    // (-0.2565, -0.012, 0.858)
const WR_R = [fx(101), -0.088, fz(384)];   // (-0.2175, -0.088, 0.948)
const dR_arm = V.norm([-0.15, -0.78, 0.60]); // cuff/hand axis pointing up-forward!

const SH_L = [fx(224), 0.012, fz(340)];    // (+0.1515, 0.012, 1.080)
const EL_L = [fx(250), 0.008, fz(428)];    // (+0.2295, 0.008, 0.816)
const WR_L = [fx(254), 0.000, fz(468)];    // (+0.2415, 0.000, 0.696) — matches front_meas!

// Legs
const AN_X = 0.103, AN_Y = fy(576); // y = +0.036

// Helper: cubic Bezier
const bez3 = (p0, p1, p2, p3, t) => {
  const u = 1 - t;
  return [0, 1, 2].map(i =>
    u * u * u * p0[i] + 3 * u * u * t * p1[i] + 3 * u * t * t * p2[i] + t * t * t * p3[i]
  );
};

// Sculpted wavy Pixar curl ribbon with deep longitudinal strand grooves & tapered curved tips
function curlLock(bag, p0, p1, p2, p3, nOut, w, th, colFn, { seg = 14, ns = 16, twist = 0, rootTaper = 0.72, tipTaper = 0.20 } = {}) {
  const pts = [], tangs = [];
  for (let j = 0; j <= seg; j++) pts.push(bez3(p0, p1, p2, p3, j / seg));
  for (let j = 0; j <= seg; j++) {
    tangs.push(V.norm(V.sub(pts[Math.min(seg, j + 1)], pts[Math.max(0, j - 1)])));
  }
  let prevO = V.norm(nOut);
  const frames = [];
  for (let j = 0; j <= seg; j++) {
    const d = tangs[j];
    let o = V.sub(prevO, V.mul(d, V.dot(prevO, d)));
    if (V.len(o) < 0.05) o = V.sub([0, 0, 1], V.mul(d, d[2]));
    o = V.norm(o);
    const s = V.cross(d, o);
    prevO = o;
    frames.push([pts[j], s, o]);
  }
  // Ribbon-curl cross-section: flatter & wider with crisp sculpted strand grooves (Pixar hair locks!)
  const sec = [...Array(ns).keys()].map(i => {
    const a = (i / ns) * 2 * Math.PI - Math.PI / 2;
    const ca = Math.cos(a), sa = Math.sin(a);
    const top = sa > 0;
    const groove = top ? (1 + 0.26 * Math.cos(ca * Math.PI * 3.8)) : (1 + 0.06 * Math.cos(ca * Math.PI * 2));
    return [ca, sa * (top ? 0.88 * groove : 0.56 * groove)];
  });
  return bag.grid(ns, seg, (u, v) => {
    const i = Math.round(u * ns) % ns;
    const j = Math.round(v * seg);
    const [m, s0, o0] = frames[j];
    const ang = twist * v;
    const cs = Math.cos(ang), sn = Math.sin(ang);
    const s = V.add(V.mul(s0, cs), V.mul(o0, sn));
    const o = V.add(V.mul(o0, cs), V.mul(s0, -sn));
    // Graceful fuller middle tapering softly to a curved Pixar lock tip!
    const rootK = lerp(rootTaper, 1.0, sstep(0, 0.22, v));
    const tipK = v < 0.52 ? 1.0 : lerp(1.0, tipTaper, Math.pow((v - 0.52) / 0.48, 1.35));
    const env = Math.min(rootK, tipK);
    return V.add(m, V.add(V.mul(s, sec[i][0] * w * env), V.mul(o, sec[i][1] * th * env)));
  }, (u, v, p) => {
    const ridge = Math.max(0, Math.sin(u * 2 * Math.PI - Math.PI / 2));
    const gcol = Math.cos(Math.cos(u * 2 * Math.PI - Math.PI / 2) * Math.PI * 3.8);
    return colFn(v, ridge, gcol, p);
  }, { closeU: true, capV: true, strand: true });
}

// ================= HEAD & FACE SDF =================
const mouthZ = x => fz(267) + 4.2 * x * x; // happy bright smile, center z=1.299
const MW = 0.048;

const skullE   = ell(h(0, 0.022, 0.088), [0.134, 0.140, 0.128]);
const craniumE = ell(h(0, -0.022, 0.056), [0.128, 0.114, 0.114]);
const foreE    = ell(h(0, -0.068, 0.072), [0.102, 0.074, 0.066]);
const cheekE   = ell(h(0.064, -0.050, -0.018), [0.068, 0.060, 0.060]); // plump front cheeks without blocking side eye!
const jawE     = ell(h(0, -0.020, -0.068), [0.100, 0.095, 0.072]); // soft rounded oval jaw matching Fig 1!
const chinE    = ell(h(0, -0.072, -0.118), [0.056, 0.054, 0.044]);
const browE    = cone(h(0.012, -0.116, 0.056), h(0.076, -0.096, 0.059), 0.012, 0.013);
// Cute straight-bridged Pixar button nose (no droop!)
const noseBr   = cone(h(0, -0.122, 0.018), h(0, -0.144, -0.022), 0.013, 0.0155);
const noseTip  = ell(h(0, -0.151, -0.028), [0.020, 0.022, 0.018]);
const noseWing = ell(h(0.014, -0.140, -0.033), [0.0115, 0.011, 0.009]);
const nostril  = ell(h(0.0085, -0.148, -0.042), [0.0046, 0.0052, 0.0032]);
const neckC    = cone(h(0, 0.010, -0.118), h(0, 0.004, -0.250), 0.038, 0.041);

// Ears: tilted slightly back ~12°, plump cartoon rim & inner hollow
const earN = V.norm([0.82, -0.54, 0.14]);
const earU = V.norm(V.sub([0.05, 0.22, 1.0], V.mul(earN, V.dot([0.05, 0.22, 1.0], earN))));
const earS = V.cross(earU, earN);
if (earS[0] < 0) earS.forEach((v, i) => earS[i] = -v);
const earOuter = frameEll(EAR_C, [earS, earU, earN], [0.036, 0.047, 0.017]);
const earHole  = frameEll(V.add(EAR_C, V.add(V.mul(earN, 0.013), V.mul(earS, 0.005))), [earS, earU, earN], [0.020, 0.028, 0.015]);
const earLobe  = frameEll(V.add(EAR_C, V.add(V.mul(earN, 0.002), V.mul(earU, -0.031))), [earS, earU, earN], [0.016, 0.018, 0.012]);

// Eyes: large round-oval smooth Pixar opening (clean rim without grazing artifact!)
const eyeLidS = sph(EYE, ER + 0.0052);
const eyeSocket = sph([EYE[0], EYE[1] + 0.0025, EYE[2]], ER + 0.0012);
const lidOpen = (x, y, z) => {
  const u = x - EYE[0];
  const v = z - EYE[2] - u * 0.03;
  const rx = 0.0320, ryU = 0.0290, ryL = 0.0242; // friendly bright Pixar eye shape!
  const q = 1 - (u / rx) ** 2;
  if (q < 0) return Math.hypot(Math.abs(u) - rx, Math.abs(v)) + 0.001;
  const up = ryU * Math.pow(q, 0.56);
  const lo = -ryL * Math.pow(q, 0.60);
  return Math.max(v - up, lo - v);
};

// Open happy smile mouth cavity SDF
const mouthCavity = (x, y, z) => {
  const mz = mouthZ(x);
  const u = x / MW;
  if (u > 1.25) return 0.1;
  const q = Math.max(0, 1 - u * u);
  const openH = 0.0185 * Math.pow(q, 0.68);
  const top = mz + 0.0042 * Math.pow(q, 0.55);
  const bot = mz - openH;
  const dVert = Math.max(z - top, bot - z);
  const dLat = (Math.abs(x) - MW) * 0.85;
  const surfY = HY - 0.125 + 7.8 * x * x;
  const dDepth = (y - (surfY + 0.032));
  return Math.max(dVert, dLat, dDepth);
};

const headBase = mir((x, y, z) => {
  let d = smin(skullE(x, y, z), craniumE(x, y, z), 0.045);
  d = smin(d, foreE(x, y, z), 0.040);
  d = smin(d, jawE(x, y, z), 0.038);
  d = smin(d, cheekE(x, y, z), 0.038);
  d = smin(d, chinE(x, y, z), 0.030);
  d = smin(d, browE(x, y, z), 0.024);
  d = smin(d, noseBr(x, y, z), 0.024);
  d = smin(d, neckC(x, y, z), 0.016);
  return d;
});

const headSdf = (x0, y, z) => {
  const x = Math.abs(x0);
  let d = headBase(x0, y, z);
  // Cute button nose
  d = smin(d, noseTip(x, y, z), 0.012);
  d = smin(d, noseWing(x, y, z), 0.008);
  d = smax(d, -nostril(x, y, z), 0.003);
  // Smooth lid rim shell over eye sockets
  d = smin(d, eyeLidS(x, y, z), 0.014);
  // Clean smooth opening cut
  if (y < EYE[1] + 0.010) d = smax(d, -lidOpen(x, y, z), 0.0042);
  // Smooth room behind eyelids for eyeballs (slightly deeper -> zero grazing dots!)
  d = smax(d, -eyeSocket(x, y, z), 0.0025);
  // Open happy smile cavity & soft rounded lip rim
  if (y < HY - 0.080 && z > fz(282) && z < fz(255)) {
    const mz = mouthZ(x);
    const e = 1 - sstep(MW * 0.78, MW * 1.12, x);
    const lipUp = Math.exp(-(((z - (mz + 0.0078)) / 0.0048) ** 2));
    const lipLo = Math.exp(-(((z - (mz - 0.0220 * Math.pow(clamp(1 - (x / MW) ** 2), 0.68))) / 0.0056) ** 2));
    d -= 0.0024 * e * (lipUp + 1.15 * lipLo) * sstep(HY - 0.080, HY - 0.120, y);
    d += 0.0020 * Math.exp(-(((x - MW * 1.02) ** 2 + (z - mouthZ(MW * 1.02)) ** 2) / 0.00004));
    d = smax(d, -mouthCavity(x, y, z), 0.0028);
  }
  // Ears
  let er = smax(earOuter(x, y, z), -earHole(x, y, z), 0.006);
  er = smin(er, earLobe(x, y, z), 0.008);
  d = smin(d, er, 0.011);
  return d;
};

const headCol = (x0, y, z) => {
  const x = Math.abs(x0), zl = z - HZ;
  let c = C.skin;
  // Soft rosy Pixar cheek blush (boosted per colours.py!)
  const chkD = ((x - 0.064) ** 2) / 0.0018 + ((zl + 0.024) ** 2) / 0.0014;
  c = mx(c, C.blush, 0.72 * Math.exp(-chkD) * sstep(HY - 0.012, HY - 0.100, y));
  // Rosy button nose tip & wings
  const nD = noseTip(x, y, z);
  c = mx(c, C.blush, 0.56 * sstep(0.022, -0.002, nD));
  // Subtle forehead & chin softness
  c = mx(c, C.skinL, 0.25 * sstep(0.02, 0.09, zl) * sstep(0.08, 0.0, x) * sstep(HY - 0.04, HY - 0.12, y));
  c = mx(c, C.skinD, 0.36 * sstep(-0.10, -0.15, zl) * sstep(HY - 0.09, HY - 0.01, y));
  // Nostril tint
  if (nostril(x, y, z) < 0.003) c = mx(c, hex('#7E3C2D'), 0.65 * sstep(0.003, -0.001, nostril(x, y, z)));
  // Ear inner blush
  if (earHole(x, y, z) < 0.006 && x > 0.112) {
    c = mx(c, C.earIn, 0.68 * sstep(0.006, -0.004, earHole(x, y, z)));
  }
  // Upper lash line (crisp soft warm-brown Pixar liner!)
  if (y < EYE[1] + 0.002) {
    const lo = lidOpen(x, y, z);
    const up = z > EYE[2] - 0.002;
    const dx = Math.abs(x - EYE[0]);
    if (lo < 0.0052 && dx < 0.036) {
      c = mx(c, up ? hex('#2A150C') : hex('#9E6346'), (up ? 0.88 : 0.22) * sstep(0.0052, 0.0012, lo) * sstep(0.036, 0.028, dx));
    }
    c = mx(c, C.skinD, 0.18 * Math.exp(-(((Math.hypot(x - EYE[0], z - EYE[2] - 0.002) - 0.035) / 0.008) ** 2)));
  }
  // Lips & mouth interior
  if (y < HY - 0.080 && z > fz(284) && z < fz(254)) {
    const mz = mouthZ(x);
    const e = 1 - sstep(MW * 0.85, MW * 1.08, x);
    const mc = mouthCavity(x, y, z);
    if (mc < 0.0032) {
      c = mx(c, C.mouthIn, 0.96 * sstep(0.0032, -0.0015, mc));
    } else {
      const lipUp = Math.exp(-(((z - (mz + 0.0062)) / 0.0042) ** 2));
      const lipLo = Math.exp(-(((z - (mz - 0.0212 * Math.pow(clamp(1 - (x / MW) ** 2), 0.68))) / 0.0052) ** 2));
      c = mx(c, C.lip, 0.50 * e * clamp(lipUp + lipLo));
    }
  }
  return c;
};

M.part('Head', 'Skin', () => mesh(headSdf, [-0.185, HY - 0.195, 1.125], [0.185, HY + 0.175, 1.635], 0.0022 * Q, true), headCol);

// ================= EYES =================
M.part('Eyes', 'Eye', () => {
  const b = new Bag();
  for (const s of [1, -1]) {
    const c = [EYE[0] * s, EYE[1], EYE[2]];
    b.grid(56, 40, (u, v) => {
      const t = 0.02 + v * (Math.PI - 0.04), a = u * 2 * Math.PI;
      let r = ER;
      r += 0.0012 * Math.exp(-((t / 0.48) ** 4));
      return [c[0] + Math.sin(t) * Math.cos(a) * r, c[1] - Math.cos(t) * r, c[2] + Math.sin(t) * Math.sin(a) * r];
    }, (u, v) => {
      const t = v * Math.PI, a = u * 2 * Math.PI;
      const IR = 0.45, PU = 0.23; // bright wide-eyed Pixar ratio showing crisp white sclera!
      if (t < PU) return C.pupil;
      if (t < IR) {
        const kk = (t - PU) / (IR - PU);
        let col = mx(C.irisD, C.iris, sstep(0.0, 0.35, kk));
        col = mx(col, C.irisL, 0.55 * sstep(0.25, 0.78, kk) * (0.75 + 0.25 * Math.sin(a * 20)) * sstep(0.2, -0.9, Math.sin(a)));
        col = mx(col, C.irisD, sstep(0.84, 1.0, kk) * 0.85);
        return col;
      }
      return mx(C.sclera, hex('#E5DFD7'), sstep(0.80, 1.50, t));
    }, { closeU: true, capV: true });
  }
  return b.out();
});

// ================= TEETH & TONGUE =================
M.part('Teeth', 'Shell', () => {
  const b = new Bag();
  b.grid(28, 8, (u, v) => {
    const x = lerp(-MW * 0.86, MW * 0.86, u);
    const mz = mouthZ(Math.abs(x));
    const archY = HY - 0.125 + 7.8 * x * x + 0.0075;
    return [x, archY, lerp(mz - 0.0046, mz + 0.006, v)];
  }, (u, v) => mx(C.teeth, hex('#E2DDD4'), 0.30 * sstep(0.6, 1.0, v) + 0.12 * Math.abs(u * 2 - 1)));
  b.grid(28, 8, (u, v) => {
    const x = lerp(-MW * 0.86, MW * 0.86, u);
    const mz = mouthZ(Math.abs(x));
    const archY = HY - 0.125 + 7.8 * x * x + 0.015;
    return [x, archY, lerp(mz - 0.0046, mz + 0.006, v)];
  }, () => hex('#DDD7CE'));
  b.grid(28, 2, (u, v) => {
    const x = lerp(-MW * 0.86, MW * 0.86, u);
    const mz = mouthZ(Math.abs(x));
    const y0 = HY - 0.125 + 7.8 * x * x + 0.0075;
    return [x, lerp(y0, y0 + 0.0075, v), mz - 0.0046];
  }, () => C.teeth);
  return b.out();
});

M.part('Tongue', 'Skin', () => {
  const tong = ell(h(0, -0.102, -0.106), [0.031, 0.028, 0.0085]);
  return mesh(tong, [-0.042, HY - 0.138, fz(282)], [0.042, HY - 0.064, fz(264)], 0.002 * Q, true);
}, () => C.tongue);

// ================= EYEBROWS =================
M.part('Eyebrows', 'Hair', () => {
  const b = new Bag();
  for (const s of [1, -1]) {
    // Crisp thick rounded warm-brown eyebrows proudly above eyes!
    const p0 = [s * 0.022, HY - 0.122, fz(209)];
    const p1 = [s * 0.042, HY - 0.118, fz(203)];
    const p2 = [s * 0.068, HY - 0.104, fz(204)];
    const p3 = [s * 0.086, HY - 0.088, fz(211)];
    const q0 = push(headBase, p0, 0.0042);
    const q1 = push(headBase, p1, 0.0045);
    const q2 = push(headBase, p2, 0.0045);
    const q3 = push(headBase, p3, 0.0038);
    const nOut = V.norm([s * 0.30, -0.92, 0.22]);
    curlLock(b, q0, q1, q2, q3, nOut, 0.0115, 0.0080,
      (v, ridge) => mx(C.hairD, C.brow, 0.62 + 0.30 * ridge),
      { seg: 12, ns: 12, rootTaper: 0.78, tipTaper: 0.60 });
  }
  return b.out();
});

// ================= HAIR CAP & LUSH SCULPTED CURLS =================
// COMPLETE lush dome with ZERO bald patches! Only cuts front face (< hairline & forward), nape bottom, and ear pockets.
const hairCapSdf = (x0, y, z) => {
  const x = Math.abs(x0);
  const crown = ell(h(0, 0.018, 0.095), [0.152, 0.156, 0.132])(x, y, z);
  const back  = ell(h(0, 0.072, 0.032), [0.138, 0.120, 0.124])(x, y, z);
  const nape  = ell(h(0, 0.068, -0.048), [0.096, 0.082, 0.078])(x, y, z);
  let d = smin(crown, back, 0.045);
  d = smin(d, nape, 0.040);
  // Subtle fluffy sculpted undulation so cap itself feels like thick layered curls!
  d -= 0.006 * noise(x0 * 24, y * 24, z * 24);
  // Carve ONLY front face box (negative inside box -> -faceBox positive -> carved out; crown & back STAY 100% SOLID!)
  const faceBox = Math.max(y - (HY - 0.012), z - fz(192), x - 0.122);
  d = smax(d, -faceBox, 0.014);
  // Carve ear pockets cleanly so ears stay exposed
  const earCut = smin(earOuter(x, y, z), ell(EAR_C, [0.045, 0.048, 0.050])(x, y, z), 0.012);
  d = smax(d, -(earCut - 0.003), 0.009);
  // Clean nape hairline curving gently at back neck (tucked nicely under overlapping nape locks!)
  d = smax(d, fz(258) - z + 0.35 * (y - (HY + 0.055)), 0.014);
  return d;
};

M.part('HairCap', 'Hair', () => mesh(hairCapSdf, [-0.195, HY - 0.17, 1.29], [0.195, HY + 0.22, 1.66], 0.0036 * Q, true),
  (x, y, z) => {
    const n = noise(x * 36, y * 36, z * 36);
    return mx(C.hairD, C.hair, 0.32 + 0.35 * clamp(n + 0.4) + 0.25 * sstep(1.38, 1.58, z));
  });

M.part('Hair', 'Hair', () => {
  const b = new Bag();
  const R = rng(42);
  const rr = (a, b2) => a + (b2 - a) * R();
  const curlTone = (warmth = 0) => (v, ridge, gcol) => {
    let c = mx(C.hairD, C.hair, sstep(0.0, 0.28, v));
    c = mx(c, C.hairM, 0.50 * sstep(0.18, 0.72, v) + 0.25 * ridge);
    c = mx(c, C.hairL, (0.30 + 0.32 * warmth) * sstep(0.42, 0.94, v) * (0.65 + 0.35 * ridge));
    c = mx(c, C.hairDeep, 0.24 * clamp(-gcol) * (1 - 0.4 * v));
    return c;
  };

  // Helper: place plump dome-hugging curved wavy curl directly ON the hair cap!
  const placeDomeCurl = (az, el, len, w, th, sweep, domeLift, curlEnd, warmth = 0, twist = 0.4) => {
    const d = [Math.sin(az) * Math.cos(el), -Math.cos(az) * Math.cos(el), Math.sin(el)];
    const center = h(0, 0.018, 0.068);
    const seed = V.add(center, V.mul(d, 0.145));
    const root = push(hairCapSdf, seed, -0.008);
    const n = grad(hairCapSdf, ...root, 0.008);
    let sw = V.sub(sweep, V.mul(n, V.dot(sweep, n)));
    if (V.len(sw) < 0.05) sw = V.cross([0, 0, 1], n);
    sw = V.norm(sw);
    const p1 = V.add(root, V.add(V.mul(sw, len * 0.36), V.mul(n, domeLift)));
    const p2 = V.add(root, V.add(V.mul(sw, len * 0.74), V.mul(n, domeLift * 1.15 + curlEnd)));
    // Tip tucks back softly onto the hair mass so nothing looks spiky!
    const p3 = push(hairCapSdf, V.add(root, V.mul(sw, len * 1.05)), 0.008);
    curlLock(b, root, p1, p2, p3, n, w, th, curlTone(warmth), { seg: 12, ns: 14, twist, rootTaper: 0.78, tipTaper: 0.44 });
  };

  // 1. HERO FRONT CREST & SWEPT WAVES (directly echoing hair_detail.png & fig1_front!)
  const heroes = [
    // Plump S-curved front locks sweeping forward & left!
    [[0.04, -0.095, 1.54], [0.02, -0.142, 1.60], [-0.03, -0.148, 1.58], [-0.07, -0.118, 1.525], 0.032, 0.027, 0.90],
    [[-0.01, -0.095, 1.54], [-0.05, -0.144, 1.59], [-0.095, -0.132, 1.56], [-0.125, -0.092, 1.51], 0.030, 0.025, 0.80],
    [[0.085, -0.082, 1.535], [0.075, -0.132, 1.585], [0.03, -0.135, 1.575], [-0.01, -0.110, 1.525], 0.030, 0.025, 0.85],
    [[0.12, -0.065, 1.525], [0.125, -0.108, 1.56], [0.09, -0.112, 1.54], [0.055, -0.095, 1.51], 0.026, 0.022, 0.70],
    [[-0.075, -0.082, 1.525], [-0.115, -0.118, 1.555], [-0.145, -0.088, 1.515], [-0.145, -0.048, 1.475], 0.026, 0.022, 0.65],
    // Plump crown crest soaring gently to match top silhouette (z = 1.665!)
    [[0.02, -0.03, 1.59], [0.02, -0.085, 1.662], [-0.03, -0.112, 1.652], [-0.07, -0.09, 1.595], 0.036, 0.030, 0.95],
    [[0.07, -0.02, 1.585], [0.085, -0.075, 1.650], [0.04, -0.10, 1.648], [-0.01, -0.085, 1.595], 0.035, 0.029, 0.92],
    [[-0.05, -0.02, 1.585], [-0.075, -0.068, 1.646], [-0.115, -0.082, 1.618], [-0.135, -0.05, 1.555], 0.033, 0.028, 0.85],
    [[0.11, -0.03, 1.565], [0.138, -0.070, 1.615], [0.11, -0.085, 1.605], [0.07, -0.075, 1.555], 0.030, 0.025, 0.78],
    // Upper crown cushion waves filling front-to-back seamlessly!
    [[0.00, 0.04, 1.60], [0.01, -0.01, 1.662], [-0.03, -0.04, 1.658], [-0.06, -0.02, 1.605], 0.038, 0.031, 0.90],
    [[0.06, 0.04, 1.59], [0.075, -0.005, 1.652], [0.04, -0.03, 1.650], [0.00, -0.02, 1.60], 0.036, 0.030, 0.88],
    [[-0.06, 0.04, 1.59], [-0.085, -0.005, 1.646], [-0.115, -0.025, 1.622], [-0.125, 0.00, 1.565], 0.034, 0.028, 0.80],
    // Soft plump forehead bangs just above brow line
    [[0.01, -0.095, 1.525], [-0.03, -0.122, 1.538], [-0.075, -0.112, 1.522], [-0.10, -0.088, 1.500], 0.024, 0.020, 0.70],
    [[0.04, -0.092, 1.525], [0.078, -0.116, 1.538], [0.108, -0.100, 1.522], [0.122, -0.075, 1.500], 0.023, 0.019, 0.70],
  ];
  for (const [p0, p1, p2, p3, w, th, wm] of heroes) {
    const shift = p => [p[0], HY + p[1], p[2]];
    const nOut = V.norm(V.sub(shift(p1), h(0, 0.015, 0.06)));
    curlLock(b, shift(p0), shift(p1), shift(p2), shift(p3), nOut, w, th, curlTone(wm), { seg: 12, ns: 14, twist: rr(-0.35, 0.35), rootTaper: 0.82, tipTaper: 0.45 });
  }

  // 2. DENSE OVERLAPPING DOME CURLS (longer flowing Pixar wavy curls — no bean look!)
  const rings = [
    { el: 1.32, cnt: 12, len: 0.118, w: 0.032, th: 0.018, lift: 0.028, curl: 0.014, wm: 0.88 },
    { el: 1.04, cnt: 18, len: 0.116, w: 0.030, th: 0.017, lift: 0.026, curl: 0.012, wm: 0.72 },
    { el: 0.72, cnt: 24, len: 0.112, w: 0.028, th: 0.016, lift: 0.024, curl: 0.009, wm: 0.52 },
    { el: 0.40, cnt: 24, len: 0.106, w: 0.026, th: 0.015, lift: 0.022, curl: 0.007, wm: 0.35 },
    { el: 0.06, cnt: 22, len: 0.102, w: 0.024, th: 0.014, lift: 0.019, curl: 0.006, wm: 0.22 },
  ];
  rings.forEach((rg, ri) => {
    for (let i = 0; i < rg.cnt; i++) {
      const az = ((i + (ri % 2) * 0.5 + rr(-0.20, 0.20)) / rg.cnt) * 2 * Math.PI;
      if (rg.el < 0.74 && Math.abs(Math.sin(az)) < 0.62 && Math.cos(az) > 0.45) continue;
      if (rg.el < 0.28 && Math.abs(Math.sin(az)) > 0.74 && Math.cos(az) > -0.25 && Math.cos(az) < 0.36) continue;
      const sx = Math.sin(az), cy = Math.cos(az);
      const back = cy < 0.15;
      const sweep = back
        ? [sx * 0.38 + rr(-0.26, 0.26), 0.30 + rr(-0.14, 0.14), -0.84 + rr(-0.16, 0.14)]
        : [-0.30 + sx * 0.48 + rr(-0.22, 0.22), -0.62, 0.22 + rr(-0.20, 0.20)];
      placeDomeCurl(
        az, rg.el + rr(-0.06, 0.06),
        rg.len * rr(0.86, 1.18),
        rg.w * rr(0.86, 1.14),
        rg.th * rr(0.88, 1.12),
        sweep, rg.lift * rr(0.85, 1.25), rg.curl * rr(0.7, 1.25),
        clamp(rg.wm + rr(-0.15, 0.22)), rr(-0.85, 0.85)
      );
    }
  });

  // 3. SIDEBURNS & BEHIND-EAR SOFT TAPERED CURLS
  for (const s of [1, -1]) {
    curlLock(b,
      h(s * 0.125, -0.004, 0.042),
      h(s * 0.130, -0.006, 0.005),
      h(s * 0.126, 0.004, -0.022),
      h(s * 0.116, 0.018, -0.038),
      [s, -0.15, 0], 0.020, 0.012, curlTone(0.30), { seg: 10, ns: 14, rootTaper: 0.82, tipTaper: 0.24 }
    );
    for (let j = 0; j < 4; j++) {
      const t = j / 3;
      const z0 = lerp(0.025, -0.055, t);
      const p0 = h(s * lerp(0.128, 0.090, t), lerp(0.072, 0.090, t), z0);
      const p1 = V.add(p0, [s * 0.020, 0.024, -0.018]);
      const p2 = V.add(p0, [s * 0.016, 0.028, -0.038]);
      const p3 = V.add(p0, [s * 0.002, 0.018, -0.056]);
      curlLock(b, p0, p1, p2, p3, [s * 0.65, 0.72, -0.1], 0.023, 0.014, curlTone(0.24), { seg: 10, ns: 14, rootTaper: 0.82, tipTaper: 0.24 });
    }
  }

  // 4. NAPE LOWER ROW + MID-BACK BRIDGE ROW (completely covers lower back HairCap!)
  for (let i = 0; i < 14; i++) {
    const u = (i / 13) * 2 - 1;
    const x = u * 0.098;
    const y = 0.106 + (1 - u * u) * 0.026;
    const p0 = h(x, y - 0.014, 0.004 + (i % 2) * 0.010);
    const p1 = h(x * 1.06 + rr(-0.008, 0.008), y + 0.024, -0.028);
    const p2 = h(x * 0.98 + rr(-0.008, 0.008), y + 0.026, -0.058);
    const p3 = h(x * 0.90, y + 0.010, -0.082);
    curlLock(b, p0, p1, p2, p3, [u * 0.4, 0.9, -0.15], 0.026, 0.016, curlTone(0.24), { seg: 10, ns: 14, twist: rr(-0.5, 0.5), rootTaper: 0.84, tipTaper: 0.24 });
  }
  for (let i = 0; i < 15; i++) {
    const u = (i / 14) * 2 - 1;
    const x = u * 0.088;
    const y = 0.098 + (1 - u * u) * 0.022;
    const zOff = (i % 2) * 0.014 + rr(-0.006, 0.006);
    const p0 = h(x, y - 0.012, -0.018 + zOff);
    const p1 = h(x * 1.05 + rr(-0.01, 0.01), y + 0.022, -0.048 + zOff);
    const p2 = h(x * 0.96 + rr(-0.01, 0.01), y + 0.022, -0.078 + zOff);
    const p3 = h(x * 0.86, y + 0.004, -0.096);
    curlLock(b, p0, p1, p2, p3, [u * 0.4, 0.9, -0.2], 0.022, 0.013, curlTone(0.18), { seg: 10, ns: 14, twist: rr(-0.5, 0.5), rootTaper: 0.82, tipTaper: 0.22 });
  }
  return b.out();
});

// ================= INNER WHITE T-SHIRT COLLAR =================
M.part('InnerTee', 'Cloth', () => {
  const teeSdf = (x, y, z) => {
    const chest = ell([0, -0.006, 1.088], [0.082, 0.072, 0.078])(x, y, z);
    const rim = ell([0, 0.008, 1.158], [0.054, 0.056, 0.020])(x, y, z);
    let d = smin(chest, rim, 0.012);
    const hole = cone([0, 0.008, 1.12], [0, 0.004, 1.24], 0.040, 0.040)(x, y, z);
    d = smax(d, -hole, 0.005);
    return smax(d, 1.02 - z, 0.01);
  };
  return mesh(teeSdf, [-0.10, -0.095, 1.01], [0.10, 0.085, 1.185], 0.0028 * Q, true);
}, (x, y, z) => mx(C.teeD, C.tee, sstep(1.06, 1.14, z) * sstep(0.04, -0.06, y)));

// ================= OVERSIZED LIME HOODIE =================
// Clean V-neck carve shared by torso & hood so white inner tee NEVER has green poke-through!
const neckVCarve = (x, y, z) => {
  const w = 0.062 * sstep(1.068, 1.158, z) + 0.008;
  return Math.max(Math.abs(x) - w, (y + 0.026), 1.072 - z);
};

const hoodieTorso = (x, y, z) => {
  const s1 = ell([0, 0.012, 1.022], [0.156, 0.114, 0.118])(x, y, z);
  const s2 = ell([0, 0.010, 0.892], [0.172, 0.130, 0.134])(x, y, z);
  const s3 = ell([0, 0.006, 0.768], [0.184, 0.142, 0.125])(x, y, z);
  const s4 = ell([0, 0.006, 0.696], [0.182, 0.138, 0.056])(x, y, z);
  const sh = ell([0.144, 0.012, 1.074], [0.068, 0.074, 0.062])(Math.abs(x), y, z);
  let d = smin(s1, s2, 0.055);
  d = smin(d, s3, 0.055);
  d = smin(d, s4, 0.035);
  d = smin(d, sh, 0.045);
  if (Math.abs(d) < 0.035 && z > 0.675 && z < 1.05) {
    const a = Math.atan2(y, x);
    d -= 0.0028 * Math.sin(a * 6 + z * 9 + 1.2 * noise(x * 7, y * 7, z * 7)) * sstep(1.06, 0.82, z);
    d -= 0.0018 * noise(x * 16, y * 16, z * 16);
  }
  return d;
};

// Solidly anchored trapezoid kangaroo pocket (back buried inside belly -> ZERO floating!)
const pocketSdf = (x0, y, z) => {
  const x = Math.abs(x0);
  if (y > 0.01 || z < 0.65 || z > 0.855) return 0.2;
  const halfW = lerp(0.144, 0.096, clamp((z - 0.680) / (0.832 - 0.680)));
  const dx = x - halfW;
  const dz = Math.max(z - 0.832, 0.680 - z); // sits cleanly above waistband seam!
  const bellyY = -0.140 + 0.14 * x * x;
  const puff = 0.008 * Math.sin(clamp((z - 0.680) / 0.152) * Math.PI) * sstep(halfW, 0.02, x);
  const frontY = bellyY - 0.022 - puff;
  return smax(Math.max(dx, dz), Math.max(frontY - y, y + 0.02), 0.014);
};

// Hood draped smoothly round neck & upper back (matches Fig 3 profile!)
const hoodSdf = (x0, y, z) => {
  const x = Math.abs(x0);
  const colL = cone([0.090, 0.022, 1.158], [0.072, -0.068, 1.116], 0.035, 0.030)(x, y, z);
  const colV = cone([0.072, -0.068, 1.116], [0.004, -0.104, 1.072], 0.029, 0.027)(x, y, z);
  const hTop = ell([0, 0.108, 1.168], [0.126, 0.106, 0.056])(x, y, z);
  const hMid = ell([0, 0.152, 1.106], [0.132, 0.082, 0.076])(x, y, z);
  const hLow = ell([0, 0.145, 1.035], [0.106, 0.062, 0.058])(x, y, z);
  const hSide = ell([0.104, 0.068, 1.152], [0.044, 0.068, 0.048])(x, y, z);
  let d = smin(colL, colV, 0.022);
  d = smin(d, hSide, 0.032);
  d = smin(d, hTop, 0.038);
  d = smin(d, hMid, 0.038);
  d = smin(d, hLow, 0.035);
  const neckCut = cone([0, 0.006, 1.09], [0, 0.008, 1.28], 0.058, 0.062)(x, y, z);
  d = smax(d, -neckCut, 0.010);
  return d;
};

// Right sleeve: cleanly ends BEFORE the visible ribbed wrist cuff!
const sleeveR = (x, y, z) => {
  const s1 = cone(SH_R, [-0.218, -0.004, 0.960], 0.064, 0.066)(x, y, z);
  const s2 = cone([-0.218, -0.004, 0.960], EL_R, 0.066, 0.068)(x, y, z);
  const s3 = cone(EL_R, [-0.238, -0.046, 0.902], 0.068, 0.064)(x, y, z);
  const s4 = ell([-0.248, -0.018, 0.862], [0.068, 0.066, 0.066])(x, y, z); // clean puffy elbow drop!
  let d = smin(s1, s2, 0.038);
  d = smin(d, s3, 0.036);
  d = smin(d, s4, 0.038);
  // Crisp cuff cut plane 3.4 cm behind WR_R along dR_arm so cuff & hand are 100% unobstructed!
  const along = V.dot([x - WR_R[0], y - WR_R[1], z - WR_R[2]], dR_arm);
  d = smax(d, along + 0.032, 0.008);
  return d;
};

// Left sleeve: smooth continuous balloon sleeve!
const sleeveL = (x, y, z) => {
  const s1 = cone(SH_L, [0.198, 0.010, 0.960], 0.066, 0.068)(x, y, z);
  const s2 = cone([0.198, 0.010, 0.960], [0.236, 0.006, 0.790], 0.068, 0.072)(x, y, z);
  const s3 = cone([0.236, 0.006, 0.790], [0.230, 0.000, 0.742], 0.068, 0.048)(x, y, z);
  let d = smin(s1, s2, 0.058);
  d = smin(d, s3, 0.036);
  return d;
};

const hoodieFull = (x, y, z) => {
  let d = hoodieTorso(x, y, z);
  d = smin(d, hoodSdf(x, y, z), 0.016);
  d = smin(d, pocketSdf(x, y, z), 0.009);
  d = smin(d, sleeveR(x, y, z), 0.026);
  d = smin(d, sleeveL(x, y, z), 0.026);
  // Smooth hem overlap onto ribbed waistband (no harsh ridge!)
  d = smax(d, 0.672 - z, 0.012);
  // Carve inner V-neck cleanly out of BOTH torso and hood
  d = smax(d, -neckVCarve(x, y, z), 0.009);
  // Trim left cuff end cleanly
  if (x > 0.16 && z < 0.744) d = smax(d, 0.742 - z, 0.006);
  return d;
};

M.part('Hoodie', 'Cloth', () => mesh(hoodieFull, [-0.38, -0.24, 0.658], [0.38, 0.26, 1.250], 0.0042 * Q, true),
  (x0, y, z) => {
    const x = Math.abs(x0);
    const n = noise(x0 * 32, y * 32, z * 32);
    let c = mx(C.lime, C.limeL, 0.20 * clamp(n + 0.25) + 0.14 * sstep(0.95, 1.18, z));
    c = mx(c, C.limeD, 0.22 * sstep(1.10, 0.99, z) * sstep(0.08, 0.16, y));
    // Crisp slanted kangaroo pocket entry grooves
    const halfW = lerp(0.144, 0.096, clamp((z - 0.672) / 0.160));
    if (y < -0.10 && z > 0.672 && z < 0.838) {
      const distSide = Math.abs(x - halfW);
      const distTop = Math.abs(z - 0.832);
      if (distSide < 0.010) c = mx(c, C.pocketD, 0.78 * sstep(0.010, 0.001, distSide));
      if (distTop < 0.007 && x < halfW) c = mx(c, C.pocketD, 0.48 * sstep(0.007, 0.001, distTop));
    }
    c = mx(c, C.limeD, 0.14 * sstep(0.70, 0.672, z));
    return c;
  });

// ================= RIBBED LIME WAISTBAND HEM (snug overlap, subtle fleece match!) =================
M.part('HoodieRib', 'Cloth', () => {
  const ribSdf = (x, y, z) => {
    const base = ell([0, 0.006, 0.648], [0.172, 0.132, 0.044])(x, y, z);
    const a = Math.atan2(y - 0.006, x);
    let d = base - 0.0009 * Math.cos(a * 56);
    d = smax(d, 0.614 - z, 0.006);
    d = smax(d, z - 0.686, 0.006);
    return d;
  };
  return mesh(ribSdf, [-0.195, -0.145, 0.606], [0.195, 0.155, 0.694], 0.0034 * Q, true);
}, (x, y, z) => {
  const a = Math.atan2(y - 0.006, x);
  const rib = 0.5 + 0.5 * Math.cos(a * 56);
  return mx(hex('#A4CE5C'), C.lime, rib * 0.68 + 0.32 * sstep(0.61, 0.68, z));
});

// ================= DRAWSTRINGS & GROMMETS =================
M.part('Drawstrings', 'Cloth', () => {
  const b = new Bag();
  for (const s of [1, -1]) {
    const pth = spline([
      [s * 0.044, -0.072, 1.095],
      [s * 0.045, -0.110, 1.052],
      [s * 0.045, -0.125, 0.992],
      [s * 0.044, -0.128, 0.910],
    ]);
    b.tube(pth, v => 0.0060 * (v > 0.92 ? 1.05 : 1.0), 14, 28,
      (u, v) => v > 0.90 ? C.teeD : mx(C.white, C.teeD, 0.15 * v),
      { up: [0, 1, 0] });
  }
  return b.out();
});

M.part('Grommets', 'Metal', () => {
  const b = new Bag();
  for (const s of [1, -1]) {
    b.tube(t => [s * 0.044, -0.074 - t * 0.008, 1.096], () => 0.0095, 16, 4, () => C.grommet, { up: [0, 0, 1] });
  }
  return b.out();
});

// ================= RIBBED WRIST CUFFS =================
M.part('WristCuffs', 'Cloth', () => {
  const b = new Bag();
  // Right wrist cuff — cleanly visible between sleeve end and right hand!
  const cR0 = V.add(WR_R, V.mul(dR_arm, -0.048));
  const cR1 = V.add(WR_R, V.mul(dR_arm, 0.014));
  b.tube(t => V.mix(cR0, cR1, t), v => lerp(0.047, 0.042, v), 36, 16,
    (u, v) => mx(C.cuffD, C.cuff, 0.45 + 0.55 * (0.5 + 0.5 * Math.cos(u * 2 * Math.PI * 22))),
    { up: [0, 0, 1], mod: u => 1 + 0.032 * Math.cos(u * 2 * Math.PI * 22) });
  // Left wrist cuff (vertical hanging)
  b.tube(t => [WR_L[0], WR_L[1], lerp(0.746, 0.694, t)], v => lerp(0.045, 0.042, v), 36, 16,
    (u, v) => mx(C.cuffD, C.cuff, 0.45 + 0.55 * (0.5 + 0.5 * Math.cos(u * 2 * Math.PI * 22))),
    { up: [0, 1, 0], mod: u => 1 + 0.032 * Math.cos(u * 2 * Math.PI * 22) });
  return b.out();
});

// ================= HANDS =================
M.part('Hands', 'Skin', () => {
  // Right hand: open welcoming palm emerging CLEANLY outside right ribbed cuff (fingers close together like Fig 1!)
  const hR = hand({
    curl: [[0.14, 0.20, 0.14], [0.10, 0.15, 0.10], [0.12, 0.18, 0.12], [0.18, 0.22, 0.16]],
    spread: 0.045,
    thumb: [[0.3, 0.78, 0.22], [0.95, 1.38, 0.42], [1.55, 1.60, 0.62], [2.02, 1.64, 0.78]],
    thick: 1.24,
    lens: 0.98,
    wrist: 0.85,
  });
  let mR = paint(mesh(hR.f, hR.lo, hR.hi, 0.12 * Q, true), (x, y, z) => {
    let c = mx(C.skin, C.skinL, 0.35 * sstep(-0.2, 0.4, z));
    c = mx(c, C.blush, 0.26 * sstep(1.8, 3.6, x));
    return c;
  });
  const dirR = V.norm([-0.76, -0.22, 0.60]);
  const palmR = V.norm([0.30, -0.92, 0.24]);
  const thumbR = V.norm(V.cross(palmR, dirR));
  const pR = V.norm(V.cross(dirR, thumbR));
  const hROrigin = V.add(WR_R, V.mul(dR_arm, 0.012));
  mR = warp(mR, frame(hROrigin, dirR, thumbR, pR, 0.032));

  // Left hand: relaxed hanging beside hip, fuller palm matching front_meas & side_meas!
  const hL = hand({
    curl: [[0.20, 0.34, 0.24], [0.24, 0.38, 0.28], [0.30, 0.44, 0.32], [0.36, 0.50, 0.36]],
    spread: 0.06,
    thumb: [[0.3, 0.72, 0.30], [0.85, 1.15, 0.65], [1.35, 1.18, 0.98], [1.75, 1.05, 1.25]],
    thick: 1.26,
    lens: 1.00,
    wrist: 1.05,
  });
  let mL = paint(mesh(hL.f, hL.lo, hL.hi, 0.12 * Q, true), (x, y, z) => {
    let c = mx(C.skin, C.skinL, 0.28 * sstep(0.2, -0.3, z));
    c = mx(c, C.blush, 0.24 * sstep(1.9, 3.6, x));
    return c;
  });
  mL = warp(mL, frame(WR_L, [0.06, -0.06, -1], [-0.18, -0.98, 0.02], [-0.98, 0.18, -0.06], 0.037));

  const nR = mR.p.length / 3;
  const p = new Float32Array(mR.p.length + mL.p.length);
  const c = new Float32Array(mR.c.length + mL.c.length);
  const f = new Int32Array(mR.f.length + mL.f.length);
  p.set(mR.p); p.set(mL.p, mR.p.length);
  c.set(mR.c); c.set(mL.c, mR.c.length);
  f.set(mR.f); f.set(mL.f.map(i => i + nR), mR.f.length);
  return { p, f, c, s: 4 };
});

// ================= BAGGY OFF-WHITE JOGGER SWEATPANTS =================
const joggersSdf = (x0, y, z) => {
  const x = Math.abs(x0);
  const pelvis = ell([0, 0.010, 0.598], [0.162, 0.112, 0.064])(x, y, z);
  const thigh  = cone([0.095, 0.012, 0.590], [0.100, 0.018, 0.415], 0.083, 0.082)(x, y, z);
  const calf   = ell([0.103, 0.028, 0.340], [0.092, 0.096, 0.086])(x, y, z);
  const taper  = cone([0.102, 0.026, 0.335], [AN_X, AN_Y, 0.246], 0.082, 0.055)(x, y, z);
  let d = smin(pelvis, thigh, 0.032);
  d = smin(d, calf, 0.032);
  d = smin(d, taper, 0.022);
  if (Math.abs(d) < 0.035) {
    const a = Math.atan2(y - AN_Y, x - AN_X);
    const fold = Math.sin(a * 5 + (x0 < 0 ? 1.4 : 0) + z * 8) * sstep(0.60, 0.42, z);
    const gather = Math.sin((z - 0.25) * 95) * sstep(0.32, 0.255, z);
    d -= 0.0026 * fold + 0.0018 * gather;
  }
  d = smax(d, 0.248 - z, 0.005);
  d = smax(d, z - 0.628, 0.006);
  return d;
};

M.part('Joggers', 'Cloth', () => mesh(joggersSdf, [-0.215, -0.115, 0.240], [0.215, 0.160, 0.638], 0.0040 * Q, true),
  (x0, y, z) => {
    const x = Math.abs(x0);
    const a = Math.atan2(y - AN_Y, x - AN_X);
    const n = noise(x0 * 24, y * 24, z * 24);
    let c = mx(C.pantsD, C.pants, 0.72 + 0.18 * n + 0.10 * sstep(0.08, -0.06, y));
    c = mx(c, C.pantsD, 0.26 * sstep(0.06, 0.0, x) * sstep(0.60, 0.52, z));
    c = mx(c, C.pantsL, 0.22 * clamp(Math.sin(a * 5 + (x0 < 0 ? 1.4 : 0) + z * 8)));
    return c;
  });

// ================= RIBBED ANKLE CUFFS =================
M.part('AnkleCuffs', 'Cloth', () => {
  const b = new Bag();
  for (const s of [1, -1]) {
    b.tube(t => [s * AN_X, AN_Y, lerp(0.258, 0.200, t)], () => 0.048, 34, 16,
      (u, v) => mx(C.cuffD, C.cuff, 0.42 + 0.58 * (0.5 + 0.5 * Math.cos(u * 2 * Math.PI * 22))),
      { up: [0, 1, 0], mod: u => 1 + 0.035 * Math.cos(u * 2 * Math.PI * 22) });
  }
  return b.out();
});

// ================= ANKLES =================
M.part('Ankles', 'Skin', () => {
  const b = new Bag();
  for (const s of [1, -1]) {
    b.tube(t => [s * AN_X, AN_Y, lerp(0.212, 0.140, t)], () => 0.039, 26, 10,
      (u, v) => mx(C.skinD, C.skin, 0.55 + 0.45 * sstep(0.21, 0.16, lerp(0.212, 0.140, v))),
      { up: [0, 1, 0] });
  }
  return b.out();
});

// ================= CHUNKY LIME & WHITE SNEAKERS =================
function makeShoeMesh(isLeft) {
  const s = isLeft ? 1 : -1;
  const ang = s * 0.15;
  const ca = Math.cos(ang), sa = Math.sin(ang);
  const toWorld = (lx, ly, lz) => [
    s * AN_X + lx * ca - ly * sa,
    AN_Y + lx * sa + ly * ca,
    lz
  ];

  // 1. Tightly fitted chunky white rubber cupsole (z = 0.000 .. 0.048, smooth perimeter — zero side notch!)
  const soleSdf = (x, y, z) => {
    const heel = ell([0, 0.022, 0.024], [0.074, 0.072, 0.034])(x, y, z);
    const mid  = ell([0, -0.058, 0.024], [0.076, 0.108, 0.034])(x, y, z);
    const toe  = ell([0, -0.146, 0.024], [0.076, 0.082, 0.034])(x, y, z);
    let d = smin(heel, mid, 0.036);
    d = smin(d, toe, 0.036);
    // Subtle crisp cupsole stitch groove
    d += 0.0016 * Math.exp(-(((z - 0.026) / 0.0038) ** 2));
    d = smax(d, -z, 0.003);
    d = smax(d, z - 0.049, 0.0025);
    return d;
  };
  let mSole = paint(mesh(soleSdf, [-0.102, -0.248, -0.005], [0.102, 0.115, 0.058], 0.0024 * Q, true),
    (x, y, z) => {
      const groove = Math.exp(-(((z - 0.026) / 0.0038) ** 2));
      return mx(C.sole, C.soleD, 0.45 * groove + 0.28 * sstep(0.012, 0.0, z));
    });

  // 2. Chunky sculpted sneaker upper (z = 0.040 .. 0.172, wider Pixar proportions!)
  const upperSdf = (x, y, z) => {
    const heel = ell([0, 0.022, 0.105], [0.072, 0.070, 0.070])(x, y, z);
    const mid  = ell([0, -0.052, 0.092], [0.075, 0.094, 0.064])(x, y, z);
    const toe  = ell([0, -0.144, 0.064], [0.075, 0.080, 0.052])(x, y, z);
    const col  = ell([0, 0.015, 0.154], [0.068, 0.068, 0.024])(x, y, z);
    const tongue = ell([0, -0.060, 0.148], [0.040, 0.025, 0.036])(x, y, z);
    let d = smin(heel, mid, 0.030);
    d = smin(d, toe, 0.030);
    d = smin(d, col, 0.016);
    d = smin(d, tongue, 0.010);
    d = smax(d, 0.040 - z, 0.003);
    const ankleCut = cone([0, 0.005, 0.115], [0, 0.002, 0.24], 0.045, 0.047)(x, y, z);
    d = smax(d, -ankleCut, 0.007);
    return d;
  };
  let mUpper = paint(mesh(upperSdf, [-0.100, -0.242, 0.032], [0.100, 0.112, 0.200], 0.0024 * Q, true),
    (x, y, z) => {
      const ax = Math.abs(x);
      if (z > 0.128 && y > -0.038) return mx(C.white, C.pantsD, 0.16 * sstep(0.135, 0.172, z));
      if (y > 0.058 && z > 0.102 && z < 0.152 && ax < 0.030) return C.white;
      if (y < -0.092 && z > 0.072 && ax < 0.052) {
        const toeTop = sstep(0.072, 0.080, z) * sstep(-0.092, -0.104, y) * sstep(0.052, 0.044, ax);
        return mx(C.lime, C.white, toeTop);
      }
      const diag = (y + 0.032) + (z - 0.082) * 0.72;
      if (ax > 0.044 && Math.abs(diag) < 0.022 && z > 0.044 && z < 0.136) {
        return mx(C.lime, C.white, sstep(0.022, 0.017, Math.abs(diag)));
      }
      return mx(C.lime, C.limeD, 0.20 * sstep(0.060, 0.042, z));
    });

  // 3. Raised crisp white criss-cross flat shoelaces sitting proudly ON top of instep!
  const bLace = new Bag();
  for (let i = 0; i < 3; i++) {
    const y0 = -0.052 - i * 0.024;
    const y1 = y0 - 0.020;
    const z0 = lerp(0.164, 0.124, i / 2);
    const z1 = lerp(0.154, 0.114, i / 2);
    for (const kSide of [1, -1]) {
      const lift = kSide > 0 ? 0.004 : 0;
      const pth = spline([
        [kSide * 0.038, y0, z0],
        [0, (y0 + y1) * 0.5 - 0.008, (z0 + z1) * 0.5 + 0.015 + lift],
        [-kSide * 0.038, y1, z1],
      ]);
      bLace.tube(pth, () => 0.0074, 10, 14, () => C.white, { up: [0, 0, 1], flat: 0.45 });
    }
  }
  const mLace = bLace.out();

  const parts = [mSole, mUpper, mLace].map(m => warp(m, toWorld));
  let np = 0, nf = 0;
  for (const m of parts) { np += m.p.length; nf += m.f.length; }
  const p = new Float32Array(np), c = new Float32Array((np / 3) * 4), f = new Int32Array(nf);
  let ip = 0, ic = 0, iff = 0;
  for (const m of parts) {
    p.set(m.p, ip); c.set(m.c, ic);
    f.set(m.f.map(v => v + ip / 3), iff);
    ip += m.p.length; ic += m.c.length; iff += m.f.length;
  }
  return { p, f, c, s: 4 };
}

M.part('ShoeRight', 'Paint', () => makeShoeMesh(false));
M.part('ShoeLeft',  'Paint', () => makeShoeMesh(true));

// ================= CAMERAS, MATCH OVERLAYS & DONE =================
M.done({
  backdrop: [0.76, 0.75, 0.72], // balanced warm neutral studio cyclorama so cheek & white pants both pop cleanly!
  closeups: [
    { label: 'face',       at: [0, HY - 0.04, 1.43], size: 0.34, turn: 0,   high: 0.04 },
    { label: 'face_3q',    at: [0, HY - 0.02, 1.43], size: 0.38, turn: 38,  high: 0.05 },
    { label: 'hair_back',  at: [0, HY + 0.02, 1.47], size: 0.36, turn: 180, high: 0.14 },
    { label: 'hand_right', at: [-0.245, -0.115, 0.995], size: 0.20, turn: 0, high: 0.05 },
    { label: 'hand_left',  at: [0.235, -0.005, 0.620],  size: 0.18, turn: 0, high: 0.04 },
    { label: 'shoes',      at: [0, -0.02, 0.095],    size: 0.30, turn: 32,  high: 0.22 },
  ],
  match: [
    { image: '../toby_sheet.png', crop: [55, 125, 240, 585],  k: 0.003, cx: 173.5, ground: 700, turn: 0 },
    { image: '../toby_sheet.png', crop: [505, 125, 175, 585], k: 0.003, cx: 588,   ground: 700, turn: 90 },
  ],
});
