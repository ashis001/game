// Procedural low-poly medieval models: the royal army (blue and gold) against rebel raiders
// (red and leather). 1 world unit = 1 board cell. Everything faces +X.
import * as THREE from 'three';

const matCache = new Map();
export function mat(color, { rough = 0.75, metal = 0.0, emissive = 0x000000, emissiveIntensity = 1, transparent = false, opacity = 1 } = {}) {
  const key = [color, rough, metal, emissive, emissiveIntensity, transparent, opacity].join('|');
  if (!matCache.has(key)) {
    matCache.set(key, new THREE.MeshStandardMaterial({
      color, roughness: rough, metalness: metal, emissive, emissiveIntensity,
      flatShading: true, transparent, opacity,
    }));
  }
  return matCache.get(key);
}

const geoCache = new Map();
function geo(key, make) {
  if (!geoCache.has(key)) geoCache.set(key, make());
  return geoCache.get(key);
}
const box = (w, h, d) => geo(`box${w},${h},${d}`, () => new THREE.BoxGeometry(w, h, d));
const cyl = (rt, rb, h, s = 10) => geo(`cyl${rt},${rb},${h},${s}`, () => new THREE.CylinderGeometry(rt, rb, h, s));
const sph = (r, w = 10, h = 8) => geo(`sph${r},${w},${h}`, () => new THREE.SphereGeometry(r, w, h));
const cone = (r, h, s = 8) => geo(`cone${r},${h},${s}`, () => new THREE.ConeGeometry(r, h, s));
const torus = (r, t, rs = 6, ts = 14, arc = Math.PI * 2) => geo(`tor${r},${t},${rs},${ts},${arc}`, () => new THREE.TorusGeometry(r, t, rs, ts, arc));
const octa = (r) => geo(`oct${r}`, () => new THREE.OctahedronGeometry(r, 0));

export const PALETTE = {
  royal: 0x2f5fc4, royalDark: 0x1f3f86, gold: 0xe7b53c,
  rebel: 0xb33a2a, rebelDark: 0x7a2418, leather: 0x8a5a35, leatherDark: 0x5e3b20,
  skin: 0xf0c08f, steel: 0xaeb6c2, iron: 0x4b4f57, black: 0x24211e,
  wood: 0x9a6b3f, woodDark: 0x6b4627, stone: 0xbdb4a3, stoneDark: 0x8d8576, bronze: 0xb07a3a,
  cream: 0xeadfc4, red: 0xc0392b, ice: 0x8be9ff, arcane: 0xb46cff, hay: 0xd9b44a,
  // names older callers still use
  yellow: 0xe7b53c, concrete: 0xb8ab94, white: 0xf3f4f6,
};

function add(parent, geometry, material, x = 0, y = 0, z = 0, opts = {}) {
  const m = new THREE.Mesh(geometry, material);
  m.position.set(x, y, z);
  if (opts.rx) m.rotation.x = opts.rx;
  if (opts.ry) m.rotation.y = opts.ry;
  if (opts.rz) m.rotation.z = opts.rz;
  if (opts.s) m.scale.setScalar(opts.s);
  if (opts.sc) m.scale.set(...opts.sc);
  m.castShadow = opts.shadow !== false;
  m.receiveShadow = !!opts.receive;
  parent.add(m);
  return m;
}

// ---------- People ----------
// A chunky cartoon figure facing +X. Returns { group, legs: [l, r] }.
export function person({ tunic, trim = PALETTE.leatherDark, pants = 0x4a3a2a, skin = PALETTE.skin, hat = 'hood', hatColor = tunic, weapon = 'sword', robe = false }) {
  const g = new THREE.Group();
  const legL = new THREE.Group(); legL.position.set(0, 0.11, 0.04);
  const legR = new THREE.Group(); legR.position.set(0, 0.11, -0.04);
  const pm = mat(pants), boot = mat(PALETTE.leatherDark);
  for (const leg of [legL, legR]) {
    add(leg, box(0.05, 0.08, 0.05), pm, 0, -0.04, 0);
    add(leg, box(0.06, 0.035, 0.055), boot, 0.005, -0.09, 0);
  }
  g.add(legL, legR);
  const tm = mat(tunic);
  if (robe) add(g, cone(0.1, 0.2, 8), tm, 0, 0.16, 0);
  add(g, box(0.1, 0.12, 0.14), tm, 0, 0.19, 0);                        // torso
  add(g, box(0.105, 0.025, 0.145), mat(trim), 0, 0.14, 0);              // belt
  add(g, box(0.05, 0.1, 0.04), tm, 0.01, 0.19, 0.09);                   // arms
  add(g, box(0.05, 0.1, 0.04), tm, 0.01, 0.19, -0.09);
  add(g, sph(0.068, 10, 8), mat(skin, { rough: 0.6 }), 0.005, 0.31, 0); // big head
  add(g, box(0.012, 0.02, 0.02), mat(PALETTE.black), 0.067, 0.32, 0.025, { shadow: false });
  add(g, box(0.012, 0.02, 0.02), mat(PALETTE.black), 0.067, 0.32, -0.025, { shadow: false });
  const hm = mat(hatColor);
  const steel = mat(PALETTE.steel, { metal: 0.5, rough: 0.4 });
  if (hat === 'hood') {
    add(g, sph(0.075, 10, 6), hm, -0.008, 0.335, 0, { sc: [1, 0.85, 1] });
    add(g, cone(0.05, 0.08, 6), hm, -0.045, 0.4, 0, { rz: 0.6 });
  } else if (hat === 'helmet') {
    add(g, sph(0.074, 10, 6), steel, 0, 0.345, 0, { sc: [1, 0.75, 1] });
    add(g, box(0.02, 0.06, 0.016), steel, 0.07, 0.31, 0);
  } else if (hat === 'horned') {
    add(g, sph(0.074, 10, 6), mat(PALETTE.iron, { metal: 0.4 }), 0, 0.345, 0, { sc: [1, 0.75, 1] });
    add(g, cone(0.02, 0.09, 6), mat(PALETTE.cream), 0, 0.4, 0.07, { rx: 0.7 });
    add(g, cone(0.02, 0.09, 6), mat(PALETTE.cream), 0, 0.4, -0.07, { rx: -0.7 });
  } else if (hat === 'plume') {
    add(g, sph(0.074, 10, 6), mat(PALETTE.gold, { metal: 0.6, rough: 0.35 }), 0, 0.345, 0, { sc: [1, 0.8, 1] });
    add(g, box(0.1, 0.05, 0.02), mat(PALETTE.red), -0.02, 0.41, 0);
  } else if (hat === 'bandana') {
    add(g, cyl(0.072, 0.072, 0.035, 10), hm, 0, 0.35, 0);
  }
  const wood = mat(PALETTE.wood);
  if (weapon === 'sword') {
    add(g, box(0.018, 0.17, 0.018), steel, 0.06, 0.24, -0.11, { rz: -0.5 });
    add(g, box(0.02, 0.012, 0.06), mat(PALETTE.gold), 0.03, 0.18, -0.11);
  } else if (weapon === 'club') {
    add(g, cyl(0.03, 0.014, 0.2, 6), wood, 0.06, 0.24, -0.11, { rz: -0.6 });
  } else if (weapon === 'axe') {
    add(g, cyl(0.012, 0.012, 0.26, 6), wood, 0.05, 0.25, -0.11, { rz: -0.4 });
    add(g, box(0.07, 0.07, 0.015), steel, 0.11, 0.35, -0.11, { rz: -0.4 });
  } else if (weapon === 'bow') {
    add(g, torus(0.11, 0.009, 4, 12, Math.PI), wood, 0.07, 0.22, -0.06, { rz: -Math.PI / 2 });
    add(g, box(0.004, 0.22, 0.004), mat(PALETTE.cream), 0.07, 0.22, -0.06, { shadow: false });
    add(g, box(0.08, 0.06, 0.04), mat(PALETTE.leather), -0.07, 0.22, 0.05, { rz: 0.3 }); // quiver
  } else if (weapon === 'staff') {
    add(g, cyl(0.012, 0.014, 0.4, 6), mat(PALETTE.woodDark), 0.07, 0.24, -0.1);
    add(g, octa(0.04), mat(0x7cf07c, { emissive: 0x3ccf3c, emissiveIntensity: 1.8 }), 0.07, 0.46, -0.1, { shadow: false });
  }
  return { group: g, legs: [legL, legR] };
}

function wheels(parent, xs, z, r, material, y = r) {
  for (const x of xs) for (const s of [1, -1]) {
    add(parent, cyl(r, r, 0.04, 10), material, x, y, z * s, { rx: Math.PI / 2 });
    add(parent, cyl(r * 0.3, r * 0.3, 0.05, 6), mat(PALETTE.iron), x, y, z * s, { rx: Math.PI / 2 });
  }
}

// Battlement merlons around a ring top.
function merlonsRing(parent, r, y, n, material, size = 0.07) {
  for (let i = 0; i < n; i++) {
    const a = (i / n) * Math.PI * 2;
    add(parent, box(size, size, size), material, Math.cos(a) * r, y, Math.sin(a) * r, { ry: -a });
  }
}

// ---------- Enemies (rebel raiders), all facing +X ----------
export function enemyModel(type) {
  const g = new THREE.Group();
  const anim = { legs: null, wings: null, swing: null, body: null };
  const leather = mat(PALETTE.leather), wood = mat(PALETTE.wood), woodD = mat(PALETTE.woodDark), iron = mat(PALETTE.iron, { metal: 0.4 });
  switch (type) {
    case 'inf': { // Raider
      const p = person({ tunic: PALETTE.rebel, hat: 'hood', hatColor: PALETTE.leather, weapon: 'club' });
      g.add(p.group); anim.legs = p.legs; g.userData.height = 0.44;
      break;
    }
    case 'mech': { // Berserker
      const p = person({ tunic: PALETTE.rebelDark, trim: PALETTE.iron, pants: 0x3a2a1e, hat: 'horned', weapon: 'axe' });
      add(p.group, box(0.11, 0.05, 0.18), leather, 0, 0.25, 0); // shoulder pads
      p.group.scale.setScalar(1.18);
      g.add(p.group); anim.legs = p.legs; g.userData.height = 0.5;
      break;
    }
    case 'recon': { // Wolf rider
      const fur = mat(0x8a8f96), furD = mat(0x5f646b), eye = mat(0xffd84a, { emissive: 0xffb000 });
      add(g, box(0.3, 0.12, 0.13), fur, 0, 0.17, 0);
      add(g, box(0.12, 0.11, 0.11), fur, 0.19, 0.23, 0);
      add(g, box(0.08, 0.05, 0.07), furD, 0.28, 0.21, 0);
      add(g, cone(0.025, 0.06, 4), furD, 0.17, 0.31, 0.035);
      add(g, cone(0.025, 0.06, 4), furD, 0.17, 0.31, -0.035);
      add(g, box(0.012, 0.015, 0.015), eye, 0.25, 0.25, 0.04, { shadow: false });
      add(g, box(0.012, 0.015, 0.015), eye, 0.25, 0.25, -0.04, { shadow: false });
      add(g, cyl(0.02, 0.035, 0.16, 6), furD, -0.2, 0.22, 0, { rz: 1.0 });
      const a = new THREE.Group(), b = new THREE.Group();
      a.position.y = b.position.y = 0.12;
      for (const [grp, list] of [[a, [[0.1, 0.045], [-0.1, -0.045]]], [b, [[0.1, -0.045], [-0.1, 0.045]]]]) {
        for (const [x, z] of list) add(grp, box(0.04, 0.12, 0.04), furD, x, -0.05, z);
        g.add(grp);
      }
      anim.legs = [a, b];
      const rider = person({ tunic: PALETTE.rebel, hat: 'bandana', hatColor: PALETTE.rebelDark, weapon: 'sword' });
      rider.legs.forEach((l) => { l.visible = false; });
      rider.group.scale.setScalar(0.85);
      rider.group.position.set(-0.02, 0.13, 0);
      g.add(rider.group);
      g.userData.height = 0.48;
      break;
    }
    case 'apc': { // War wagon: covered cart with a spiked front
      add(g, box(0.52, 0.07, 0.3), woodD, 0, 0.14, 0);
      add(g, box(0.5, 0.1, 0.02), wood, 0, 0.21, 0.14);
      add(g, box(0.5, 0.1, 0.02), wood, 0, 0.21, -0.14);
      add(g, cyl(0.15, 0.15, 0.46, 10), mat(PALETTE.cream, { rough: 0.95 }), -0.02, 0.27, 0, { rz: Math.PI / 2 });
      for (const x of [-0.16, 0, 0.16]) add(g, cyl(0.153, 0.153, 0.03, 10), mat(PALETTE.rebel), x - 0.02, 0.27, 0, { rz: Math.PI / 2 });
      add(g, box(0.06, 0.06, 0.26), iron, 0.27, 0.16, 0);
      for (const z of [-0.08, 0, 0.08]) add(g, cone(0.02, 0.08, 4), mat(PALETTE.steel, { metal: 0.5 }), 0.33, 0.16, z, { rz: -Math.PI / 2 });
      wheels(g, [0.16, -0.16], 0.17, 0.075, wood);
      g.userData.height = 0.44;
      break;
    }
    case 'medic': { // Shaman (heals nearby raiders)
      const p = person({ tunic: 0x4f6b2f, trim: 0x2e3d1a, pants: 0x3a2a1e, hat: 'hood', hatColor: 0x3a5a24, weapon: 'staff', robe: true });
      add(p.group, torus(0.07, 0.01, 4, 10), mat(PALETTE.cream), 0, 0.25, 0, { rx: Math.PI / 2 });
      g.add(p.group); anim.legs = p.legs;
      g.userData.height = 0.5;
      break;
    }
    case 'tank': { // Battering ram under a hide roof
      const hide = mat(0x7a5232, { rough: 0.95 });
      for (const [x, z] of [[0.2, 0.15], [-0.2, 0.15], [0.2, -0.15], [-0.2, -0.15]]) add(g, box(0.04, 0.26, 0.04), woodD, x, 0.2, z);
      add(g, box(0.5, 0.025, 0.2), hide, 0, 0.36, 0.085, { rx: -0.55 });
      add(g, box(0.5, 0.025, 0.2), hide, 0, 0.36, -0.085, { rx: 0.55 });
      add(g, box(0.52, 0.04, 0.04), woodD, 0, 0.42, 0);
      const ram = new THREE.Group(); ram.position.y = 0.2; g.add(ram);
      add(ram, cyl(0.055, 0.055, 0.56, 8), wood, 0.04, 0, 0, { rz: Math.PI / 2 });
      add(ram, cyl(0.075, 0.06, 0.1, 8), iron, 0.34, 0, 0, { rz: Math.PI / 2 });
      add(ram, box(0.04, 0.04, 0.12), iron, 0.37, 0.04, 0);
      wheels(g, [0.17, -0.17], 0.18, 0.07, wood);
      anim.swing = ram;
      g.userData.height = 0.46;
      break;
    }
    case 'heli': { // Fire drake
      const body = new THREE.Group(); body.position.y = 1.15; g.add(body);
      const scale = mat(0x9b3b3b), belly = mat(0xe0b878), horn = mat(PALETTE.cream);
      const eye = mat(0xffd84a, { emissive: 0xffa000, emissiveIntensity: 2 });
      add(body, sph(0.13, 10, 8), scale, 0, 0, 0, { sc: [1.5, 0.85, 0.85] });
      add(body, sph(0.1, 8, 6), belly, 0.02, -0.04, 0, { sc: [1.4, 0.6, 0.8] });
      add(body, box(0.14, 0.06, 0.06), scale, 0.2, 0.05, 0, { rz: 0.5 });
      add(body, box(0.13, 0.08, 0.09), scale, 0.3, 0.1, 0);
      add(body, box(0.08, 0.025, 0.07), belly, 0.33, 0.06, 0);
      add(body, cone(0.016, 0.07, 4), horn, 0.27, 0.16, 0.03, { rz: 0.9 });
      add(body, cone(0.016, 0.07, 4), horn, 0.27, 0.16, -0.03, { rz: 0.9 });
      add(body, box(0.012, 0.015, 0.015), eye, 0.365, 0.12, 0.035, { shadow: false });
      add(body, box(0.012, 0.015, 0.015), eye, 0.365, 0.12, -0.035, { shadow: false });
      const tail = new THREE.Group(); tail.position.set(-0.18, 0, 0); body.add(tail);
      add(tail, cone(0.05, 0.3, 6), scale, -0.14, -0.02, 0, { rz: Math.PI / 2 });
      add(tail, cone(0.04, 0.06, 4), horn, -0.3, -0.02, 0, { rz: Math.PI / 2 });
      anim.wings = [1, -1].map((s) => {
        const w = new THREE.Group(); w.position.set(0, 0.05, 0.08 * s); w.userData.side = s; body.add(w);
        add(w, box(0.03, 0.02, 0.32), scale, 0.02, 0, 0.16 * s);
        add(w, box(0.22, 0.008, 0.3), mat(0xd27a5a, { rough: 0.9 }), -0.08, -0.005, 0.17 * s);
        return w;
      });
      anim.body = body;
      g.userData.height = 1.35; g.userData.fly = true;
      break;
    }
    case 'jet': { // Giant bat: small, fast
      const body = new THREE.Group(); body.position.y = 1.5; g.add(body);
      const fur = mat(0x3d2f4f), mem = mat(0x5a3f73, { rough: 0.9 });
      const eye = mat(0xff3b3b, { emissive: 0xff0000, emissiveIntensity: 2 });
      add(body, sph(0.08, 8, 6), fur, 0, 0, 0, { sc: [1.3, 1, 1] });
      add(body, sph(0.06, 8, 6), fur, 0.09, 0.03, 0);
      add(body, cone(0.025, 0.07, 4), fur, 0.08, 0.1, 0.03);
      add(body, cone(0.025, 0.07, 4), fur, 0.08, 0.1, -0.03);
      add(body, box(0.012, 0.015, 0.015), eye, 0.15, 0.04, 0.025, { shadow: false });
      add(body, box(0.012, 0.015, 0.015), eye, 0.15, 0.04, -0.025, { shadow: false });
      anim.wings = [1, -1].map((s) => {
        const w = new THREE.Group(); w.position.set(0, 0.02, 0.05 * s); w.userData.side = s; body.add(w);
        add(w, box(0.2, 0.008, 0.34), mem, -0.02, 0, 0.17 * s);
        add(w, box(0.02, 0.02, 0.34), fur, 0.06, 0.005, 0.17 * s);
        return w;
      });
      anim.body = body; anim.fast = true;
      g.userData.height = 1.65; g.userData.fly = true;
      break;
    }
    case 'boss': { // Stone golem
      const rock = mat(0x8a8478, { rough: 0.95 }), rockD = mat(0x6b665c, { rough: 0.95 }), moss = mat(0x5e8a3a);
      const glow = mat(0xff8a2a, { emissive: 0xff6a00, emissiveIntensity: 2.2 });
      const legL = new THREE.Group(); legL.position.set(0, 0.13, 0.07);
      const legR = new THREE.Group(); legR.position.set(0, 0.13, -0.07);
      add(legL, box(0.09, 0.13, 0.09), rockD, 0, -0.06, 0);
      add(legR, box(0.09, 0.13, 0.09), rockD, 0, -0.06, 0);
      g.add(legL, legR);
      add(g, box(0.2, 0.18, 0.26), rock, 0, 0.24, 0);
      add(g, box(0.14, 0.05, 0.2), moss, -0.02, 0.34, 0);
      add(g, box(0.02, 0.07, 0.04), glow, 0.1, 0.25, 0, { shadow: false });
      add(g, box(0.12, 0.1, 0.12), rock, 0.03, 0.38, 0);
      add(g, box(0.015, 0.02, 0.025), glow, 0.095, 0.4, 0.03, { shadow: false });
      add(g, box(0.015, 0.02, 0.025), glow, 0.095, 0.4, -0.03, { shadow: false });
      add(g, box(0.08, 0.2, 0.08), rockD, 0.03, 0.2, 0.17, { rz: -0.2 });
      add(g, box(0.08, 0.2, 0.08), rockD, 0.03, 0.2, -0.17, { rz: -0.2 });
      add(g, box(0.1, 0.08, 0.1), rock, 0.06, 0.09, 0.18);
      add(g, box(0.1, 0.08, 0.1), rock, 0.06, 0.09, -0.18);
      g.scale.setScalar(1.75);
      anim.legs = [legL, legR];
      g.userData.height = 0.78;
      break;
    }
  }
  g.userData.anim = anim;
  return g;
}

// ---------- Towers (royal army), turret faces +X ----------
export function towerModel(type, level) {
  const g = new THREE.Group();
  const stone = mat(PALETTE.stone), stoneD = mat(PALETTE.stoneDark), wood = mat(PALETTE.wood), woodD = mat(PALETTE.woodDark);
  const royal = mat(PALETTE.royal), gold = mat(PALETTE.gold, { metal: 0.5, rough: 0.4 });
  const bronze = mat(PALETTE.bronze, { metal: 0.6, rough: 0.35 });
  const turret = new THREE.Group();
  const parts = { turret, barrels: [], spin: null, glow: null, soldiers: [] };
  switch (type) {
    case 'rifle': { // Archer tower: wood platform → stone base → stone tower with a blue roof
      let h;
      if (level === 0) {
        h = 0.2;
        for (const [x, z] of [[0.22, 0.22], [-0.22, 0.22], [0.22, -0.22], [-0.22, -0.22]]) add(g, box(0.05, 0.2, 0.05), woodD, x, 0.1, z);
        add(g, box(0.52, 0.04, 0.52), wood, 0, 0.2, 0, { receive: true });
        for (const s of [1, -1]) { add(g, box(0.5, 0.06, 0.03), woodD, 0, 0.26, 0.24 * s); add(g, box(0.03, 0.06, 0.5), woodD, 0.24 * s, 0.26, 0); }
      } else if (level === 1) {
        h = 0.44;
        add(g, cyl(0.3, 0.32, 0.1, 8), stoneD, 0, 0.05, 0, { receive: true });
        for (const [x, z] of [[0.2, 0.2], [-0.2, 0.2], [0.2, -0.2], [-0.2, -0.2]]) add(g, box(0.05, 0.36, 0.05), woodD, x, 0.27, z);
        add(g, box(0.06, 0.4, 0.04), wood, 0, 0.26, 0.2, { rx: 0.6 });
        add(g, box(0.5, 0.04, 0.5), wood, 0, 0.44, 0, { receive: true });
        for (const s of [1, -1]) { add(g, box(0.5, 0.06, 0.03), woodD, 0, 0.5, 0.24 * s); add(g, box(0.03, 0.06, 0.5), woodD, 0.24 * s, 0.5, 0); }
        add(g, box(0.02, 0.3, 0.02), woodD, -0.22, 0.65, -0.22);
        add(g, box(0.14, 0.09, 0.01), royal, -0.15, 0.75, -0.22);
      } else {
        h = 0.56;
        add(g, cyl(0.27, 0.31, 0.56, 10), stone, 0, 0.28, 0, { receive: true });
        add(g, cyl(0.29, 0.29, 0.04, 10), stoneD, 0, 0.2, 0);
        add(g, box(0.02, 0.1, 0.06), mat(PALETTE.black), 0.29, 0.34, 0);
        merlonsRing(g, 0.27, 0.6, 10, stone, 0.08);
        for (const [x, z] of [[0.2, 0.2], [-0.2, 0.2], [0.2, -0.2], [-0.2, -0.2]]) add(g, box(0.03, 0.34, 0.03), woodD, x, 0.75, z);
        add(g, cone(0.36, 0.3, 8), royal, 0, 1.06, 0, { ry: Math.PI / 8 });
        add(g, sph(0.035, 6, 4), gold, 0, 1.23, 0);
      }
      turret.position.y = h + 0.02;
      g.add(turret);
      const count = level === 0 ? 1 : 2;
      for (let i = 0; i < count; i++) {
        const s = person({ tunic: PALETTE.royal, trim: PALETTE.gold, pants: 0x2b2f3a, hat: level === 2 ? 'plume' : level === 1 ? 'helmet' : 'hood', hatColor: PALETTE.royalDark, weapon: 'bow' });
        s.group.scale.setScalar(1.15);
        s.group.position.set(0.02, 0, count === 1 ? 0 : (i ? -0.11 : 0.11));
        turret.add(s.group);
        parts.soldiers.push(s.group);
      }
      parts.muzzle = new THREE.Vector3(0.2, h + 0.28, 0);
      break;
    }
    case 'artillery': { // Cannon on a stone bastion
      const hb = 0.14 + level * 0.06;
      add(g, cyl(0.36, 0.4, hb, 10), stone, 0, hb / 2, 0, { receive: true });
      merlonsRing(g, 0.36, hb + 0.035, 12, stoneD, 0.07);
      turret.position.y = hb; g.add(turret);
      add(turret, box(0.26, 0.08, 0.24), woodD, -0.02, 0.06, 0);
      wheels(turret, [-0.02], 0.13, 0.08, wood, 0.08);
      const n = level === 2 ? 2 : 1;
      for (let i = 0; i < n; i++) {
        const b = new THREE.Group(); b.position.set(0, 0.15, n === 1 ? 0 : (i ? -0.07 : 0.07)); b.rotation.z = 0.3; turret.add(b);
        const len = 0.34 + level * 0.06;
        add(b, cyl(0.045 + level * 0.005, 0.065 + level * 0.006, len, 10), bronze, len / 2 - 0.05, 0, 0, { rz: -Math.PI / 2 });
        add(b, cyl(0.062, 0.062, 0.03, 10), bronze, len - 0.05, 0, 0, { rz: -Math.PI / 2 });
        add(b, sph(0.07, 8, 6), bronze, -0.06, 0, 0);
        parts.barrels.push(b);
      }
      add(turret, sph(0.04, 6, 4), mat(PALETTE.black), -0.16, 0.05, 0.12);
      add(turret, sph(0.04, 6, 4), mat(PALETTE.black), -0.16, 0.05, 0.03);
      parts.muzzle = new THREE.Vector3(0.38, hb + 0.25, 0);
      break;
    }
    case 'emp': { // Frost spire: stone column with a floating ice crystal
      const h = 0.62 + level * 0.12;
      const ice = mat(PALETTE.ice, { rough: 0.2, emissive: 0x2aa8c8, emissiveIntensity: 0.6 });
      add(g, cyl(0.3, 0.34, 0.12, 8), stoneD, 0, 0.06, 0, { receive: true });
      add(g, cyl(0.13, 0.2, h - 0.1, 8), stone, 0, 0.12 + (h - 0.1) / 2, 0);
      for (let i = 0; i < 3 + level; i++) {
        const a = (i / (3 + level)) * Math.PI * 2;
        add(g, octa(0.07), ice, Math.cos(a) * 0.24, 0.16, Math.sin(a) * 0.24, { sc: [0.7, 1.6, 0.7] });
      }
      add(g, cyl(0.17, 0.12, 0.06, 8), stoneD, 0, h + 0.04, 0);
      parts.glow = add(g, octa(0.11 + level * 0.02), mat(PALETTE.ice, { emissive: 0x3fd8f0, emissiveIntensity: 2.2, rough: 0.2 }), 0, h + 0.22, 0, { shadow: false, sc: [1, 1.5, 1] });
      if (level >= 1) {
        const spin = new THREE.Group(); spin.position.y = h + 0.22; g.add(spin);
        for (let i = 0; i < 2 + level; i++) {
          const a = (i / (2 + level)) * Math.PI * 2;
          add(spin, octa(0.04), mat(PALETTE.ice, { emissive: 0x3fd8f0, emissiveIntensity: 1.8 }), Math.cos(a) * 0.24, 0, Math.sin(a) * 0.24, { shadow: false });
        }
        parts.spin = spin;
      }
      g.add(turret);
      parts.muzzle = new THREE.Vector3(0, h + 0.22, 0);
      break;
    }
    case 'tank': { // Ballista: heavy bolts that pierce armour
      add(g, box(0.62, 0.12, 0.62), stoneD, 0, 0.06, 0, { receive: true });
      if (level >= 1) for (const s of [1, -1]) add(g, box(0.62, 0.1, 0.06), stone, 0, 0.17, 0.28 * s);
      turret.position.y = 0.12; g.add(turret);
      add(turret, cyl(0.06, 0.08, 0.14, 8), woodD, 0, 0.07, 0);
      const n = level === 2 ? 2 : 1;
      for (let i = 0; i < n; i++) {
        const b = new THREE.Group(); b.position.set(0, 0.17, n === 1 ? 0 : (i ? -0.1 : 0.1)); turret.add(b);
        add(b, box(0.44, 0.05, 0.07), wood, 0.04, 0, 0);
        const span = 0.26 + level * 0.04;
        add(b, box(0.04, 0.035, span), woodD, 0.18, 0.02, span / 2 - 0.02, { ry: 0.35 });
        add(b, box(0.04, 0.035, span), woodD, 0.18, 0.02, -span / 2 + 0.02, { ry: -0.35 });
        add(b, box(0.005, 0.005, span * 1.7), mat(PALETTE.cream), 0.06, 0.03, 0, { shadow: false });
        add(b, cyl(0.014, 0.014, 0.46, 6), woodD, 0.1, 0.045, 0, { rz: Math.PI / 2 });
        add(b, cone(0.03, 0.08, 4), mat(PALETTE.steel, { metal: 0.6 }), 0.36, 0.045, 0, { rz: -Math.PI / 2 });
        parts.barrels.push(b);
      }
      parts.muzzle = new THREE.Vector3(0.45, 0.32, 0);
      break;
    }
    case 'sam': { // Arcane spire: hits flyers with homing bolts
      const h = 0.75 + level * 0.12;
      add(g, cyl(0.3, 0.34, 0.1, 8), stoneD, 0, 0.05, 0, { receive: true });
      add(g, cyl(0.08, 0.15, h, 6), stone, 0, h / 2 + 0.1, 0);
      for (let i = 0; i < 3; i++) add(g, box(0.04, h * 0.6, 0.04), gold, Math.cos(i * 2.09) * 0.13, 0.1 + h * 0.3, Math.sin(i * 2.09) * 0.13);
      parts.glow = add(g, octa(0.1 + level * 0.02), mat(PALETTE.arcane, { emissive: 0x9b4dff, emissiveIntensity: 2.2, rough: 0.2 }), 0, h + 0.28, 0, { shadow: false, sc: [1, 1.4, 1] });
      const spin = new THREE.Group(); spin.position.y = h + 0.28; g.add(spin);
      for (let i = 0; i <= level; i++) add(spin, torus(0.17 + i * 0.05, 0.012, 4, 20), mat(PALETTE.gold, { emissive: 0x6b4a00 }), 0, 0, 0, { rx: Math.PI / 2 + i * 0.6, shadow: false });
      parts.spin = spin;
      g.add(turret);
      parts.muzzle = new THREE.Vector3(0, h + 0.28, 0);
      break;
    }
  }
  // Tier pips on the plot edge.
  for (let i = 0; i <= level; i++) add(g, box(0.07, 0.03, 0.07), mat(PALETTE.gold, { emissive: 0x6b5200 }), -0.36, 0.13, (i - level / 2) * 0.1, { shadow: false });
  g.userData.parts = parts;
  return g;
}

// ---------- Structures ----------
// The player's castle keep.
export function hqModel(look = null) {
  const g = new THREE.Group();
  const stone = mat(PALETTE.stone), stoneD = mat(PALETTE.stoneDark), royal = mat(look ? look.a : PALETTE.royal), gold = mat(look ? look.b : PALETTE.gold, { metal: 0.5, rough: 0.4 });
  add(g, box(0.96, 0.1, 0.96), stoneD, 0, 0.05, 0, { receive: true });
  add(g, box(0.58, 0.56, 0.58), stone, 0, 0.38, 0);
  for (const [x, z] of [[1, 1], [1, -1], [-1, 1], [-1, -1]]) {
    const tw = new THREE.Group(); tw.position.set(x * 0.3, 0, z * 0.3); g.add(tw);
    add(tw, cyl(0.12, 0.13, 0.8, 8), stone, 0, 0.5, 0);
    merlonsRing(tw, 0.12, 0.93, 6, stoneD, 0.05);
    add(tw, cone(0.16, 0.26, 8), royal, 0, 1.06, 0);
  }
  for (let i = 0; i < 4; i++) {
    const a = i * Math.PI / 2;
    for (const s of [-0.12, 0.02, 0.16]) add(g, box(0.07, 0.08, 0.07), stoneD, Math.cos(a) * 0.29 - Math.sin(a) * s, 0.7, Math.sin(a) * 0.29 + Math.cos(a) * s);
  }
  add(g, box(0.02, 0.2, 0.16), mat(PALETTE.woodDark), -0.3, 0.2, 0);
  add(g, box(0.02, 0.04, 0.18), gold, -0.305, 0.31, 0);
  add(g, box(0.02, 0.08, 0.05), mat(PALETTE.black), -0.3, 0.48, 0.15);
  add(g, box(0.02, 0.08, 0.05), mat(PALETTE.black), -0.3, 0.48, -0.15);
  add(g, box(0.01, 0.22, 0.12), royal, -0.31, 0.5, 0); // hanging banner
  add(g, box(0.012, 0.05, 0.05), gold, -0.315, 0.52, 0);
  add(g, cyl(0.012, 0.012, 0.6), mat(PALETTE.woodDark), 0, 0.95, 0);
  const flag = add(g, box(0.28, 0.17, 0.01), royal, 0.14, 1.15, 0);
  add(flag, box(0.08, 0.08, 0.014), gold, 0, 0, 0, { shadow: false });
  const vane = new THREE.Group(); vane.position.set(0.3, 1.19, 0.3); g.add(vane);
  add(vane, cyl(0.008, 0.008, 0.1), gold, 0, 0.05, 0);
  add(vane, box(0.14, 0.02, 0.01), gold, 0, 0.1, 0);
  add(vane, cone(0.02, 0.04, 4), gold, 0.08, 0.1, 0, { rz: -Math.PI / 2 });
  g.userData.flag = flag;
  g.userData.dish = vane; // spun by main.js
  return g;
}

// The rebel camp gate where raiders march in.
export function gateModel() {
  const g = new THREE.Group();
  const wood = mat(PALETTE.wood), woodD = mat(PALETTE.woodDark), cloth = mat(PALETTE.rebel, { rough: 0.95 });
  const fire = mat(0xffa230, { emissive: 0xff6a00, emissiveIntensity: 2.4 });
  for (const s of [1, -1]) {
    add(g, cyl(0.06, 0.07, 0.8, 6), woodD, 0, 0.4, 0.46 * s);
    add(g, cone(0.065, 0.1, 6), woodD, 0, 0.85, 0.46 * s);
    for (let i = 0; i < 3; i++) add(g, cyl(0.04, 0.05, 0.42 - i * 0.07, 5), wood, -0.06 - i * 0.05, 0.2, (0.58 + i * 0.1) * s);
    add(g, cyl(0.02, 0.02, 0.12, 5), woodD, 0.08, 0.92, 0.46 * s);
  }
  add(g, box(0.1, 0.1, 1.06), woodD, 0, 0.74, 0);
  add(g, box(0.02, 0.24, 0.46), cloth, 0.06, 0.58, 0);
  add(g, sph(0.05, 6, 4), mat(PALETTE.cream), 0.075, 0.62, 0);
  const torches = new THREE.Group(); g.add(torches);
  add(torches, cone(0.045, 0.1, 6), fire, 0.08, 1.02, 0.46, { shadow: false });
  add(torches, cone(0.045, 0.1, 6), fire, 0.08, 1.02, -0.46, { shadow: false });
  g.userData.light = torches;
  return g;
}

// Decor pieces as [geometry, materialKey] so world.js can merge them per material.
// 0 pine, 1 round tree, 2 cactus, 3 dead tree, 4 snowy pine, 5 round tree (second colour).
export function treeGeometry(variant, far = false) {
  const pieces = [];
  if (variant === 2) {
    const body = new THREE.CylinderGeometry(0.07, 0.08, 0.5, 7); body.translate(0, 0.25, 0);
    const armL = new THREE.CylinderGeometry(0.045, 0.045, 0.2, 6); armL.rotateZ(Math.PI / 2); armL.translate(-0.1, 0.24, 0);
    const upL = new THREE.CylinderGeometry(0.045, 0.045, 0.16, 6); upL.translate(-0.19, 0.31, 0);
    const armR = new THREE.CylinderGeometry(0.04, 0.04, 0.16, 6); armR.rotateZ(Math.PI / 2); armR.translate(0.09, 0.32, 0);
    const upR = new THREE.CylinderGeometry(0.04, 0.04, 0.12, 6); upR.translate(0.16, 0.38, 0);
    const top = new THREE.SphereGeometry(0.07, 7, 4, 0, Math.PI * 2, 0, Math.PI / 2); top.translate(0, 0.5, 0);
    pieces.push([body, 'cactus'], [armL, 'cactus'], [upL, 'cactus'], [armR, 'cactus'], [upR, 'cactus'], [top, 'cactus']);
    return pieces;
  }
  if (variant === 3) {
    const trunk = new THREE.CylinderGeometry(0.03, 0.06, 0.5, 5); trunk.translate(0, 0.25, 0);
    const b1 = new THREE.CylinderGeometry(0.015, 0.025, 0.25, 4); b1.rotateZ(0.9); b1.translate(-0.09, 0.38, 0);
    const b2 = new THREE.CylinderGeometry(0.012, 0.02, 0.2, 4); b2.rotateZ(-0.8); b2.translate(0.08, 0.44, 0.02);
    const b3 = new THREE.CylinderGeometry(0.01, 0.018, 0.16, 4); b3.rotateX(0.8); b3.translate(0, 0.3, 0.07);
    pieces.push([trunk, 'dead'], [b1, 'dead'], [b2, 'dead'], [b3, 'dead']);
    return pieces;
  }
  const trunk = new THREE.CylinderGeometry(0.04, 0.06, 0.25, 6); trunk.translate(0, 0.125, 0);
  pieces.push([trunk, 'trunk']);
  if (variant === 0 || variant === 4) {
    const a = new THREE.ConeGeometry(0.28, 0.4, 7); a.translate(0, 0.38, 0);
    const b = new THREE.ConeGeometry(0.22, 0.34, 7); b.translate(0, 0.58, 0);
    const c = new THREE.ConeGeometry(0.14, 0.26, 7); c.translate(0, 0.76, 0);
    pieces.push([a, 'pine'], [b, 'pine'], [c, 'pine']);
    if (variant === 4) {
      const s1 = new THREE.ConeGeometry(0.155, 0.15, 7); s1.translate(0, 0.84, 0);
      const s2 = new THREE.ConeGeometry(0.235, 0.12, 7); s2.translate(0, 0.7, 0);
      const s3 = new THREE.ConeGeometry(0.295, 0.1, 7); s3.translate(0, 0.5, 0);
      pieces.push([s1, 'snow'], [s2, 'snow'], [s3, 'snow']);
    }
  } else {
    const key = variant === 5 ? 'leaf2' : 'leaf';
    for (const [r, x, y, z] of [[0.25, 0, 0.44, 0], [0.19, 0.17, 0.5, 0.06], [0.18, -0.16, 0.52, -0.05], [0.17, 0.02, 0.66, 0.03], [0.15, 0.03, 0.46, 0.19]]) {
      const a = new THREE.IcosahedronGeometry(r, far ? 0 : 1); a.scale(1, 0.88, 1); a.rotateY(x * 9); a.translate(x, y, z); pieces.push([a, key]);
    }
  }
  return pieces;
}

// Village pieces as [geometry, key] lists, centred on a cell. Keys: wall, timber, window, roof, stone, hay, wheat, soil.
export function villageGeometry(kind, opts = {}) {
  const P = [];
  const B = (w, h, d, x, y, z, key, ry = 0) => {
    const g = new THREE.BoxGeometry(w, h, d);
    if (ry) g.rotateY(ry);
    g.translate(x, y, z);
    P.push([g, key]);
  };
  if (kind === 'cottage') {
    if (opts.ruined) {
      B(0.4, 0.12, 0.3, 0, 0.06, 0, 'wall');
      B(0.08, 0.22, 0.06, 0.16, 0.11, 0.12, 'wall');
      B(0.06, 0.04, 0.05, 0.05, 0.02, -0.2, 'stone');
      B(0.3, 0.02, 0.04, -0.05, 0.13, 0.05, 'timber', 0.5);
      return P;
    }
    B(0.4, 0.26, 0.3, 0, 0.13, 0, 'wall');
    for (const [x, z] of [[0.19, 0.14], [-0.19, 0.14], [0.19, -0.14], [-0.19, -0.14]]) B(0.03, 0.26, 0.03, x, 0.13, z, 'timber');
    B(0.41, 0.025, 0.31, 0, 0.15, 0, 'timber');
    B(0.025, 0.26, 0.31, 0, 0.13, 0, 'timber');
    B(0.07, 0.12, 0.012, -0.08, 0.06, 0.152, 'timber');
    for (const z of [0.152, -0.152]) { B(0.05, 0.05, 0.012, 0.1, 0.2, z, 'window'); B(0.05, 0.05, 0.012, -0.1, 0.2, z, 'window'); }
    for (const x of [0.202, -0.202]) B(0.012, 0.05, 0.05, x, 0.2, 0, 'window');
    if (opts.flat) {
      B(0.44, 0.05, 0.34, 0, 0.265, 0, 'roof');
    } else {
      const roof = new THREE.CylinderGeometry(0.24, 0.24, 0.46, 3);
      roof.rotateZ(Math.PI / 2); roof.rotateX(-Math.PI / 2); roof.scale(1, 0.55, 0.88); roof.translate(0, 0.325, 0);
      P.push([roof, 'roof']);
      B(0.06, 0.16, 0.06, -0.12, 0.4, 0.07, 'stone');
    }
  } else if (kind === 'hay') {
    for (const [x, z, r] of [[0, 0, 0], [0.17, 0.06, 0.6]]) {
      const h = new THREE.CylinderGeometry(0.08, 0.08, 0.13, 8); h.rotateZ(Math.PI / 2); h.rotateY(r); h.translate(x, 0.08, z); P.push([h, 'hay']);
    }
  } else if (kind === 'well') {
    const ring = new THREE.CylinderGeometry(0.11, 0.12, 0.12, 8); ring.translate(0, 0.06, 0); P.push([ring, 'stone']);
    B(0.02, 0.24, 0.02, 0.1, 0.18, 0, 'timber'); B(0.02, 0.24, 0.02, -0.1, 0.18, 0, 'timber');
    const roof = new THREE.ConeGeometry(0.17, 0.1, 4); roof.rotateY(Math.PI / 4); roof.translate(0, 0.33, 0); P.push([roof, 'roof']);
  } else if (kind === 'fence') {
    for (const x of [-0.4, -0.13, 0.13, 0.4]) B(0.03, 0.13, 0.03, x, 0.065, 0, 'timber');
    B(0.84, 0.02, 0.02, 0, 0.09, 0, 'timber'); B(0.84, 0.02, 0.02, 0, 0.045, 0, 'timber');
  } else if (kind === 'crates') {
    B(0.1, 0.1, 0.1, 0, 0.05, 0, 'timber', 0.3); B(0.08, 0.08, 0.08, 0.1, 0.04, 0.06, 'timber', 0.8);
    const barrel = new THREE.CylinderGeometry(0.045, 0.045, 0.11, 8); barrel.translate(-0.08, 0.055, 0.08); P.push([barrel, 'timber']);
  } else if (kind === 'field') {
    B(0.86, 0.012, 0.86, 0, 0.004, 0, 'soil');
    for (let r = -3; r <= 3; r++) B(0.8, 0.07 + (r & 1) * 0.02, 0.06, 0, 0.04, r * 0.115, 'wheat');
  } else if (kind === 'wall') {
    // A length of curtain wall along X, one cell long.
    B(1.0, 0.26, 0.16, 0, 0.13, 0, 'stone');
    for (let i = 0; i < 4; i++) B(0.12, 0.08, 0.17, -0.375 + i * 0.25, 0.3, 0, 'stone');
  } else if (kind === 'tent') {
    const t = new THREE.ConeGeometry(0.3, 0.38, 4); t.rotateY(Math.PI / 4); t.translate(0, 0.19, 0); P.push([t, 'tent']);
    const pole = new THREE.CylinderGeometry(0.012, 0.012, 0.16, 4); pole.translate(0, 0.44, 0); P.push([pole, 'timber']);
    B(0.1, 0.16, 0.012, 0.15, 0.08, 0.0, 'timber', Math.PI / 2);
    const fire = new THREE.ConeGeometry(0.05, 0.12, 5); fire.translate(0.38, 0.06, 0.2); P.push([fire, 'flame']);
    for (let i = 0; i < 5; i++) { const st = new THREE.DodecahedronGeometry(0.03, 0); st.translate(0.38 + Math.cos(i * 1.26) * 0.07, 0.015, 0.2 + Math.sin(i * 1.26) * 0.07); P.push([st, 'stone']); }
  } else if (kind === 'flame') {
    const f = new THREE.ConeGeometry(0.05, 0.12, 5); f.translate(0, 0.06, 0); P.push([f, 'flame']);
  } else if (kind === 'walltower') {
    const t = new THREE.CylinderGeometry(0.17, 0.19, 0.42, 8); t.translate(0, 0.21, 0); P.push([t, 'stone']);
    const roof = new THREE.ConeGeometry(0.22, 0.24, 8); roof.translate(0, 0.54, 0); P.push([roof, 'banner']);
  }
  return P;
}

// A windmill with sails the view can spin (userData.sails).
export function windmillModel() {
  const g = new THREE.Group();
  add(g, cyl(0.15, 0.22, 0.7, 8), mat(PALETTE.cream), 0, 0.35, 0);
  add(g, cone(0.2, 0.25, 8), mat(0xa0442f), 0, 0.82, 0);
  add(g, box(0.02, 0.14, 0.08), mat(PALETTE.woodDark), 0.2, 0.08, 0);
  const sails = new THREE.Group(); sails.position.set(0.21, 0.62, 0); g.add(sails);
  for (let i = 0; i < 4; i++) {
    const arm = new THREE.Group(); arm.rotation.x = (i * Math.PI) / 2; sails.add(arm);
    add(arm, box(0.015, 0.42, 0.02), mat(PALETTE.woodDark), 0.01, 0.21, 0);
    add(arm, box(0.008, 0.3, 0.09), mat(PALETTE.cream, { rough: 0.95 }), 0.015, 0.26, 0.05);
  }
  g.userData.sails = sails;
  return g;
}

// Meteor for the Meteor Strike ability.
export function meteorModel() {
  const g = new THREE.Group();
  add(g, new THREE.IcosahedronGeometry(0.28, 0), mat(0x5a3b2a, { emissive: 0xff4a00, emissiveIntensity: 1.2, rough: 0.9 }));
  const halo = add(g, new THREE.IcosahedronGeometry(0.4, 1), new THREE.MeshBasicMaterial({ color: 0xffa040, transparent: true, opacity: 0.4, blending: THREE.AdditiveBlending, depthWrite: false }), 0, 0, 0, { shadow: false });
  halo.userData.halo = true;
  return g;
}
export const airstrikePlane = meteorModel;
