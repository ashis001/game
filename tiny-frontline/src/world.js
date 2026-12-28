// Renderer, scene, lights, camera and the per-level diorama board.
import * as THREE from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
import { COLS, ROWS } from './data.js';
import { pathCells } from './core.js';
import { paintGround, cloudTexture, beamTexture, GW, GH } from './ground.js';
import { mat, PALETTE, hqModel, gateModel, treeGeometry, villageGeometry, windmillModel } from './models.js';

export const toWorld = (x, y) => new THREE.Vector3(x - (COLS - 1) / 2, 0, y - (ROWS - 1) / 2);
export const fromWorld = (v) => ({ x: v.x + (COLS - 1) / 2, y: v.z + (ROWS - 1) / 2 });

function rng(seed) {
  let s = seed >>> 0 || 1;
  return () => { s ^= s << 13; s ^= s >>> 17; s ^= s << 5; return ((s >>> 0) % 100000) / 100000; };
}


// Landscape looks per biome (colours, decor, water, village style) plus a night lighting variant.
// village: wall, timber, roof, roof2, stone, hay, wheat, soil, banner, tent; flat = flat roofs; ruined = burnt village; fields = wheat plots; mill = windmill.
export const LOOKS = {
  meadow: {
    ground: [0.24, 0.36, 0.34], motes: [0xfff3c0, 0.05, 0.25], tuft: 1,
    grass: [0.27, 0.55, 0.48], soil: 0x8a6a45, rim: 0x6e5236, road: 0xb89466, cobble: [0xb9b0a0, 0x9d9486, 0xcfc6b4],
    water: [0x3aa0d0, { rough: 0.15, metal: 0.1, transparent: true, opacity: 0.92 }],
    fog: 0xbfe3f2, sky: ['#8fc6e0', '#bfe3f2', '#d8ecd9'], trees: [0, 0, 1, 1, 5, 5], density: 1, flowers: true,
    mats: { trunk: 0x7a5232, pine: 0x2f6b40, leaf: 0x5b9340, leaf2: 0x86a045, rock: 0x9aa0a6, bush: 0x4c8a45, flower: 0xf6e05e },
    village: { wall: 0xf1e6cc, timber: 0x6b4627, roof: 0xc4553a, roof2: 0x3f6fb5, fields: true, mill: true },
  },
  desert: {
    ground: [0.085, 0.46, 0.5], motes: [0xf3d9a2, 0.05, 0.9], tuft: 0.25, deep: 0x147a80,
    grass: [0.085, 0.55, 0.5], soil: 0x8f5f30, light: { sunI: 2.0, hemiI: 1.0 }, rim: 0x8a6a3e, road: 0xddb87a, cobble: [0xe6cd98, 0xc8a56c, 0xf0dcae],
    water: [0x2bb5b0, { rough: 0.15, metal: 0.1, transparent: true, opacity: 0.92 }],
    fog: 0xf2dcb0, sky: ['#e9b872', '#f4d9a8', '#f6ead0'], trees: [2, 2, 2, 3], density: 0.55, flowers: false,
    mats: { cactus: 0x5d9b4a, dead: 0x8a6a45, rock: 0xc29a6a, bush: 0x9aa04a },
    village: { wall: 0xe3c48f, timber: 0x8a5a35, roof: 0xc9a46a, roof2: 0xb5864f, stone: 0xd2b98a, flat: true, mill: true },
  },
  snow: {
    ground: [0.58, 0.2, 0.8], motes: [0xffffff, 0.075, 0.5, -0.5], tuft: 0.2, deep: 0x8cc9e4, foam: 0xffffff,
    grass: [0.58, 0.18, 0.83], soil: 0x8796a4, rim: 0x6b7886, road: 0x9a8f86, cobble: [0x8c96a0, 0x7a838c, 0xa6aeb6],
    water: [0xc8ecf7, { rough: 0.25, metal: 0.05 }],
    fog: 0xe2ecf3, sky: ['#9fb9d0', '#d8e5ef', '#eef3f7'], trees: [4, 4, 4, 3], density: 0.9, flowers: false,
    mats: { trunk: 0x5a4030, pine: 0x2d5e48, snow: 0xf4f8fb, rock: 0x8c96a0, bush: 0xb9cbd0, dead: 0x5a4a40 },
    village: { wall: 0xd8cbb5, timber: 0x5a4030, roof: 0xf4f8fb, roof2: 0xe3ebf2, stone: 0xa7a59f },
  },
  autumn: {
    ground: [0.145, 0.42, 0.33], motes: [0xe08a34, 0.1, 0.5, -0.4], tuft: 0.9,
    grass: [0.16, 0.48, 0.46], soil: 0x7a5a3a, rim: 0x5e4329, road: 0xa98258, cobble: [0xa8a096, 0x8f877c, 0xbeb5a8],
    water: [0x3a8fb0, { rough: 0.15, metal: 0.1, transparent: true, opacity: 0.92 }],
    fog: 0xf0dcc4, sky: ['#e3a376', '#f2cfae', '#efe3cf'], trees: [1, 5, 1, 5, 0], density: 1, flowers: true,
    mats: { trunk: 0x6b4429, pine: 0x3d6b35, leaf: 0xd9622b, leaf2: 0xe8a83a, rock: 0x9a9288, bush: 0xb5532a, flower: 0xffd166 },
    village: { wall: 0xeadcc0, timber: 0x5e3b20, roof: 0x8a3b2a, roof2: 0x6b4a2f, fields: true, mill: true },
  },
  wasteland: {
    ground: [0.045, 0.17, 0.27], motes: [0xff8a3a, 0.055, 0.35, 0.5], tuft: 0.2, deep: 0xffc24a, foam: 0x2a1a14,
    grass: [0.04, 0.22, 0.17], soil: 0x3d3530, light: { sun: 0xffc49a, sunI: 2.2, hemiI: 1.0 }, rim: 0x2a2420, road: 0x86705f, cobble: [0x5f5650, 0x4c4540, 0x6e6560],
    water: [0xff5a1f, { rough: 0.6, emissive: 0xff3300, emissiveIntensity: 0.9 }],
    fog: 0x8a6f62, sky: ['#3f3434', '#6e544a', '#8f7766'], trees: [3, 3, 3], density: 0.6, flowers: false,
    mats: { dead: 0x3a2f2a, rock: 0x5f5650, bush: 0x4f4638 },
    village: { wall: 0x6b5f55, timber: 0x2e2620, roof: 0x3a2f2a, roof2: 0x2e2620, stone: 0x5f5650, ruined: true },
  },
};
const VILLAGE = { wall: 0xf1e6cc, timber: 0x6b4627, roof: 0xc4553a, roof2: 0x3f6fb5, stone: 0xbdb4a3, window: 0xffd27a, hay: 0xd9b44a, wheat: 0xe2c35a, soil: 0x7a5534, banner: 0x2f5fc4, tent: 0xb33a2a, flame: 0xffa230 };
const NIGHT = { fog: 0x1b2233, sky: ['#0b1424', '#1b2a44', '#2b3a52'] };

export class World {
  constructor(canvas) {
    this.renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'high-performance' });
    this.pixelCap = 1.5;
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, this.pixelCap));
    this.renderer.shadowMap.enabled = true;
    this.renderer.shadowMap.type = THREE.PCFShadowMap;
    this.renderer.toneMapping = THREE.ACESFilmicToneMapping;
    this.renderer.toneMappingExposure = 1.05;

    this.scene = new THREE.Scene();
    this.scene.fog = new THREE.Fog(0xbfe3f2, 27, 56);

    this.camera = new THREE.PerspectiveCamera(38, 1, 0.1, 100);
    this.camTarget = new THREE.Vector3(0, 0, 0);
    this.zoom = 1;
    this.pan = new THREE.Vector2(0, 0);
    this.shakeOffset = new THREE.Vector3();

    this.hemi = new THREE.HemisphereLight(0xe6f4ff, 0x5b4a36, 1.35);
    this.scene.add(this.hemi);
    const sun = new THREE.DirectionalLight(0xfff3dc, 2.6);
    sun.position.set(-9, 13, 7);
    sun.castShadow = true;
    sun.shadow.mapSize.set(2048, 2048);
    const sc = sun.shadow.camera;
    sc.near = 2; sc.far = 40; sc.left = -16; sc.right = 16; sc.top = 12; sc.bottom = -12;
    sun.shadow.bias = -0.0006;
    sun.shadow.normalBias = 0.02;
    this.scene.add(sun, sun.target);
    this.sun = sun;

    this.wind = { value: 0 };
    this.clouds = new THREE.Mesh(new THREE.PlaneGeometry(60, 44), new THREE.MeshBasicMaterial({ map: cloudTexture(), transparent: true, opacity: 0.34, depthWrite: false, fog: false }));
    this.clouds.rotation.x = -Math.PI / 2; this.clouds.position.y = 2.6; this.clouds.renderOrder = 5;
    this.scene.add(this.clouds);
    const M = 110, mp = new Float32Array(M * 3);
    for (let i = 0; i < M; i++) { mp[i * 3] = (Math.random() - 0.5) * 26; mp[i * 3 + 1] = Math.random() * 5; mp[i * 3 + 2] = (Math.random() - 0.5) * 16; }
    this.motes = new THREE.Points(new THREE.BufferGeometry().setAttribute('position', new THREE.BufferAttribute(mp, 3)), new THREE.PointsMaterial({ size: 0.07, transparent: true, opacity: 0.85, depthWrite: false }));
    this.motes.frustumCulled = false;
    this.scene.add(this.motes);
    this.level = new THREE.Group();
    this.scene.add(this.level);
    // Shared look of the glowing build plots.
    this.glow = {
      ring: new THREE.MeshBasicMaterial({ color: 0xffb81f, transparent: true, depthWrite: false }),
      beam: new THREE.MeshBasicMaterial({ color: 0xffb020, map: beamTexture(), transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending }),
      plus: new THREE.MeshStandardMaterial({ color: 0xffd34d, emissive: 0xffa800, emissiveIntensity: 0.9, roughness: 0.4 }),
      ringGeo: new THREE.RingGeometry(0.4, 0.56, 28), beamGeo: new THREE.CylinderGeometry(0.5, 0.44, 0.75, 20, 1, true).translate(0, 0.375, 0),
      plusGeo: mergeGeometries([new THREE.BoxGeometry(0.34, 0.1, 0.1), new THREE.BoxGeometry(0.1, 0.34, 0.1)]),
    };
    this.raycaster = new THREE.Raycaster();
    this.groundPlane = new THREE.Plane(new THREE.Vector3(0, 1, 0), -0.1);

    this.resize();
    window.addEventListener('resize', () => this.resize());
    Object.assign(window, { renderer: this.renderer, scene: this.scene });
  }

  resize() {
    const w = window.innerWidth, h = window.innerHeight;
    this.renderer.setSize(w, h, false);
    this.renderer.domElement.style.width = w + 'px';
    this.renderer.domElement.style.height = h + 'px';
    this.camera.aspect = w / h;
    this.camera.updateProjectionMatrix();
    this.fitDistance();
  }

  // A low, three-quarter view on wide screens; tall phones look down more steeply so the board fills them.
  // The distance is the closest one that keeps the whole board on screen.
  fitDistance() {
    const wide = THREE.MathUtils.clamp((this.camera.aspect - 0.6) / 0.9, 0, 1);
    this.tilt = THREE.MathUtils.degToRad(THREE.MathUtils.lerp(56, 43, wide));
    const tv = Math.tan(THREE.MathUtils.degToRad(this.camera.fov) / 2), th = tv * this.camera.aspect;
    const sn = Math.sin(this.tilt), cs = Math.cos(this.tilt);
    const pts = this.area || [[-10, -5.5], [10, -5.5], [-10, 5.5], [10, 5.5]];
    let best = null;
    const room = window.innerHeight < 520 ? 0.7 : 0.78; // small screens: the top bar takes a bigger share
    // Try aim points; keep the one that puts the battle in the middle of the screen, as close as it fits.
    for (let ax = -2; ax <= 2; ax += 0.25) for (let az = -6; az <= 6; az += 0.2) {
      let d = 0;
      for (const [x, z] of pts) d = Math.max(d, Math.max(Math.abs(x - ax) / th, Math.abs(z - az) * sn / tv / room) + (z - az) * cs);
      let top = -9, low = 9;
      for (const [, z] of pts) { const v = -(z - az) * sn / (d - (z - az) * cs) / tv; top = Math.max(top, v); low = Math.min(low, v); }
      const cost = d + Math.abs(top + low) * 8;
      if (!best || cost < best.cost) best = { cost, d, ax, az };
    }
    this.baseDist = Math.max(best.d, 12);
    this.aimX = best.ax; this.aimZ = best.az;
  }

  updateCamera() {
    const d = this.baseDist / this.zoom;
    const maxPan = new THREE.Vector2((COLS / 2) * (1 - 1 / this.zoom), (ROWS / 2) * (1 - 1 / this.zoom));
    this.pan.x = THREE.MathUtils.clamp(this.pan.x, -maxPan.x, maxPan.x);
    this.pan.y = THREE.MathUtils.clamp(this.pan.y, -maxPan.y, maxPan.y);
    const t = this.camTarget.clone().add(new THREE.Vector3(this.pan.x + this.aimX, 0, this.pan.y + this.aimZ));
    this.camera.position.set(t.x, t.y + Math.sin(this.tilt) * d, t.z + Math.cos(this.tilt) * d);
    this.camera.position.add(this.shakeOffset);
    this.camera.lookAt(t.x + this.shakeOffset.x * 0.5, 0, t.z + this.shakeOffset.z * 0.5);
  }

  // Board cell under a screen point, or null.
  pick(clientX, clientY) {
    const ndc = new THREE.Vector2((clientX / window.innerWidth) * 2 - 1, -(clientY / window.innerHeight) * 2 + 1);
    this.raycaster.setFromCamera(ndc, this.camera);
    const hit = new THREE.Vector3();
    if (!this.raycaster.ray.intersectPlane(this.groundPlane, hit)) return null;
    const p = fromWorld(hit);
    return { x: p.x, y: p.y, cx: Math.round(p.x), cy: Math.round(p.y) };
  }

  project(v) {
    const p = v.clone().project(this.camera);
    return { x: (p.x + 1) / 2 * window.innerWidth, y: (1 - p.y) / 2 * window.innerHeight, visible: p.z < 1 };
  }

  clearLevel() {
    this.level.traverse((o) => { if (o.isMesh && o.userData.ownGeo) o.geometry.dispose(); if (o.userData.ownMat) { if (o.material.map) o.material.map.dispose(); o.material.dispose(); } });
    this.scene.remove(this.level);
    this.level = new THREE.Group();
    this.scene.add(this.level);
  }

  setAtmosphere(look, night) {
    const sky = night ? NIGHT.sky : look.sky;
    this.scene.fog.color.setHex(night ? NIGHT.fog : look.fog);
    this.hemi.color.setHex(night ? 0x7f95c9 : 0xe6f4ff);
    this.hemi.intensity = night ? 1.25 : 1.35;
    const lt = look.light || {};
    this.hemi.intensity = night ? 1.25 : (lt.hemiI ?? 1.35);
    this.sun.color.setHex(night ? 0xaabfff : (lt.sun ?? 0xfff3dc));
    this.sun.intensity = night ? 1.7 : (lt.sunI ?? 2.6);
    this.renderer.toneMappingExposure = night ? 1.1 : 1.05;
    this.clouds.visible = !night && this.quality !== 0;
    const [mc, ms, drift, fall = 0] = look.motes;
    this.motes.material.color.setHex(night ? 0xbfe08a : mc); this.motes.material.size = ms * 1.6; this.moteMove = [drift, fall];
    document.body.style.background = `linear-gradient(180deg, ${sky[0]} 0%, ${sky[1]} 55%, ${sky[2]} 100%)`;
  }

  buildLevel(L) {
    this.clearLevel();
    const look = LOOKS[L.biome] || LOOKS.meadow;
    // The camera frames the part of the board where the battle happens.
    const hq0 = L.paths[0][L.paths[0].length - 1], c = (x, y) => [x - (COLS - 1) / 2, y - (ROWS - 1) / 2];
    this.area = [...L.paths.flat().map((q) => [...q, 0.1]), ...L.pads.map((q) => [...q, 0.75])].flatMap(([x, y, m]) => [c(x - m, y - 0.8), c(x + m, y - 0.8), c(x - m, y + 0.5), c(x + m, y + 0.5)]).concat([c(hq0[0] + 1.3, hq0[1] - 1.4), c(hq0[0] + 1.3, hq0[1] + 1)]);
    this.fitDistance();
    this.setAtmosphere(look, !!L.night);
    const rand = rng(L.decorSeed * 7919);
    const road = new Set();
    for (const p of L.paths) for (const c of pathCells(p)) road.add(c);
    const water = new Set();
    for (const [wx, wy, ww, wh] of L.water) for (let x = wx; x < wx + ww; x++) for (let y = wy; y < wy + wh; y++) water.add(x + ',' + y);
    const pads = new Set(L.pads.map(([x, y]) => x + ',' + y));
    const hqCell = L.paths[0][L.paths[0].length - 1];

    // One painted land, and a plain skirt far below the edges for very wide screens.
    const px = Math.min(this.renderer.capabilities.maxTextureSize, 4096) >= 4096 && !document.body.classList.contains('touch') ? 72 : 52;
    const land = new THREE.Mesh(new THREE.PlaneGeometry(GW, GH), new THREE.MeshStandardMaterial({ map: paintGround(L, look, rand, px), roughness: 0.96 }));
    land.rotation.x = -Math.PI / 2; land.position.y = 0.1; land.receiveShadow = true; land.userData.ownGeo = land.userData.ownMat = true;
    this.level.add(land);
    const skirt = new THREE.Mesh(new THREE.PlaneGeometry(160, 120), new THREE.MeshStandardMaterial({ color: new THREE.Color().setHSL(...look.ground, THREE.SRGBColorSpace), roughness: 1 }));
    skirt.rotation.x = -Math.PI / 2; skirt.position.y = 0.02; skirt.userData.ownGeo = skirt.userData.ownMat = true;
    this.level.add(skirt);
    const m4 = new THREE.Matrix4(), col = new THREE.Color();
    // A thin glossy sheet lets the sun glint on the ponds.
    for (const [wx, wy, ww, wh] of L.water) {
      const c = toWorld(wx + (ww - 1) / 2, wy + (wh - 1) / 2);
      const sheet = new THREE.Mesh(new THREE.PlaneGeometry(ww - 0.5, wh - 0.5), mat(look.water[0], { ...look.water[1], rough: 0.12, transparent: true, opacity: 0.28 }));
      sheet.rotation.x = -Math.PI / 2; sheet.position.set(c.x, 0.112, c.z); sheet.userData.ownGeo = true;
      this.level.add(sheet);
    }
    const roadCells = [...road].map((k) => k.split(',').map(Number));
    const planks = [];
    for (const [x, y] of roadCells) if (water.has(x + ',' + y)) for (let k = -2; k <= 2; k++) planks.push({ x, y, k });
    const q = new THREE.Quaternion(), sc = new THREE.Vector3(), up = new THREE.Vector3(0, 1, 0);
    const plankGeo = new THREE.BoxGeometry(0.17, 0.03, 0.96);
    if (planks.length) {
      const plankMesh = new THREE.InstancedMesh(plankGeo, mat(0x8a5a35), planks.length);
      planks.forEach((p, i) => {
        const w = toWorld(p.x, p.y);
        const horiz = road.has((p.x - 1) + ',' + p.y) || road.has((p.x + 1) + ',' + p.y);
        q.setFromAxisAngle(up, horiz ? 0 : Math.PI / 2); sc.set(1, 1, 1);
        m4.compose(new THREE.Vector3(w.x + (horiz ? p.k * 0.19 : 0), 0.155, w.z + (horiz ? 0 : p.k * 0.19)), q, sc);
        plankMesh.setMatrixAt(i, m4);
      });
      plankMesh.receiveShadow = true; plankMesh.userData.ownGeo = true;
      this.level.add(plankMesh);
    }
    for (const [x, y] of roadCells) {
      if (!water.has(x + ',' + y)) continue;
      const w = toWorld(x, y);
      const horiz = road.has((x - 1) + ',' + y) || road.has((x + 1) + ',' + y);
      for (const s of [1, -1]) {
        const rail = new THREE.Mesh(box1, mat(PALETTE.woodDark));
        rail.scale.set(horiz ? 1 : 0.06, 0.12, horiz ? 0.06 : 1);
        rail.position.set(w.x + (horiz ? 0 : 0.47 * s), 0.24, w.z + (horiz ? 0.47 * s : 0));
        rail.castShadow = true;
        this.level.add(rail);
      }
    }

    // Build plots: octagonal stone plinths with gold studs.
    const plinthGeo = new THREE.CylinderGeometry(0.44, 0.47, 0.1, 8); plinthGeo.rotateY(Math.PI / 8);
    const plinthTop = new THREE.CylinderGeometry(0.36, 0.36, 0.012, 8); plinthTop.rotateY(Math.PI / 8);
    this.padMeshes = L.pads.map(([x, y]) => {
      const g = new THREE.Group();
      g.position.copy(toWorld(x, y));
      const slab = new THREE.Mesh(plinthGeo, mat(look.village?.stone ?? VILLAGE.stone, { rough: 0.9 }));
      slab.position.y = 0.1; slab.receiveShadow = true; slab.castShadow = true;
      g.add(slab);
      const top = new THREE.Mesh(plinthTop, mat(PALETTE.stoneDark, { rough: 0.9 }));
      top.position.y = 0.156; top.receiveShadow = true;
      g.add(top);
      for (let i = 0; i < 4; i++) {
        const a = Math.PI / 4 + i * Math.PI / 2;
        const c = new THREE.Mesh(box1, mat(PALETTE.gold, { emissive: 0x4a3800 }));
        c.scale.set(0.06, 0.03, 0.06); c.position.set(Math.cos(a) * 0.4, 0.16, Math.sin(a) * 0.4);
        g.add(c);
      }
      const ring = new THREE.Mesh(this.glow.ringGeo, this.glow.ring); ring.rotation.x = -Math.PI / 2; ring.position.y = 0.172;
      const beam = new THREE.Mesh(this.glow.beamGeo, this.glow.beam); beam.position.y = 0.16;
      const plus = new THREE.Mesh(this.glow.plusGeo, this.glow.plus); plus.castShadow = true;
      ring.visible = beam.visible = plus.visible = false;
      g.add(ring, beam, plus);
      Object.assign(g.userData, { ring, beam, plus });
      this.level.add(g);
      return g;
    });

    // Castle keep and rebel camp gates.
    this.hq = hqModel(this.castle);
    this.hq.scale.setScalar(1.3);
    this.hq.position.copy(toWorld(hqCell[0], hqCell[1]));
    this.hq.position.y = 0.06;
    this.level.add(this.hq);
    this.gates = L.paths.map((p) => {
      const gate = gateModel();
      const [x, y] = p[0], [nx, ny] = p[1];
      gate.position.copy(toWorld(x, y));
      gate.rotation.y = -Math.atan2(ny - y, nx - x);
      this.level.add(gate);
      return gate;
    });

    // Decor on free cells, merged per material to keep draw calls low.
    const blocked = new Set([...road, ...water, ...pads]);
    blocked.add(hqCell.join(','));
    const free = (x, y) => x >= 0 && y >= 0 && x < COLS && y < ROWS && !blocked.has(x + ',' + y);
    const V = { ...VILLAGE, ...(look.village || {}) };
    const buckets = {};
    const tree = (far) => treeGeometry(look.trees[Math.floor(rand() * look.trees.length)], far);
    const place = (pieces, x, y, s, r, lift = 0.1, outer = '') => {
      const w = toWorld(x, y);
      for (const [g, key] of pieces) {
        const gg = g.clone();
        gg.scale(s, s, s); gg.rotateY(r);
        // Darker towards the ground, lighter on top, and no two pieces quite the same.
        const pos = gg.attributes.position, c = new Float32Array(pos.count * 3), tint = 0.93 + rand() * 0.14, warm = (rand() - 0.5) * 0.1;
        for (let i = 0; i < pos.count; i++) { const k = (0.62 + 0.5 * Math.min(1, pos.getY(i) / (0.85 * s))) * tint; c[i * 3] = k * (1 + warm); c[i * 3 + 1] = k; c[i * 3 + 2] = k * (1 - warm); }
        gg.setAttribute('color', new THREE.BufferAttribute(c, 3));
        gg.translate(w.x, lift, w.z);
        (buckets[outer + key] ||= []).push(gg);
        g.dispose();
      }
    };
    // Nothing tall may stand right in front of a plot or the road.
    const low = (x, y) => (pads.has(x + ',' + (y - 1)) ? 0.5 : road.has(x + ',' + (y - 1)) ? 0.72 : 1);
    const recolor = (pieces, from, to) => pieces.map(([g, k]) => [g, k === from ? to : k]);
    const take = (x, y) => blocked.add(x + ',' + y);

    // Curtain wall around the keep, with towers at the corners and a gap where the road enters.
    const [hx, hy] = hqCell;
    for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) {
      if (!dx && !dy) continue;
      const x = hx + dx, y = hy + dy;
      if (!free(x, y)) continue;
      const corner = dx && dy;
      if (corner) {
        const t = villageGeometry('walltower');
        t.push(...villageGeometry('flame').map(([g, k]) => { g.translate(0, 0.72, 0); return [g, k]; }));
        place(t, x - dx * 0.2, y - dy * 0.2, 1.05, 0);
      } else {
        place(villageGeometry('wall'), x - dx * 0.25, y - dy * 0.25, 1, dy ? 0 : Math.PI / 2);
      }
      take(x, y);
    }

    // Rebel camps: tents and a campfire beside each spawn gate.
    for (const p of L.paths) {
      const [gx, gy] = p[0];
      let tents = 0;
      for (const [dx, dy] of [[0, -1], [0, 1], [1, -1], [1, 1], [-1, 0], [0, -2], [0, 2]]) {
        if (tents >= 2) break;
        const x = gx + dx, y = gy + dy;
        if (!free(x, y)) continue;
        place(villageGeometry('tent'), x, y, 0.9 + rand() * 0.2, rand() * 6.28);
        take(x, y); tents++;
      }
    }

    // A windmill on open ground, away from the road.
    this.spinners = [];
    if (V.mill) {
      const spots = [];
      for (let x = 1; x < COLS - 3; x++) for (let y = 1; y < ROWS - 1; y++) {
        let ok = free(x, y);
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) ok = ok && free(x + dx, y + dy);
        if (ok) spots.push([x, y]);
      }
      if (spots.length) {
        const [x, y] = spots[Math.floor(rand() * spots.length)];
        const mill = windmillModel();
        mill.position.copy(toWorld(x, y)).setY(0.1);
        mill.scale.setScalar(1.45);
        mill.rotation.y = Math.PI * 0.75;
        mill.traverse((o) => { if (o.isMesh) { o.castShadow = true; o.receiveShadow = true; } });
        this.level.add(mill);
        this.spinners.push(mill.userData.sails);
        take(x, y);
      }
    }

    const decorAt = (x, y, edge) => {
      const hd = Math.max(Math.abs(x - hx), Math.abs(y - hy));
      // Village around the castle.
      if (hd <= 4 && x >= hx - 6 && rand() < (hd <= 2 ? 0.75 : 0.5)) {
        const roll = rand();
        if (roll < 0.62) {
          const roof = rand() < 0.5 ? 'roof' : 'roof2';
          place(recolor(villageGeometry('cottage', { flat: V.flat, ruined: V.ruined }), 'roof', roof), x + (rand() - 0.5) * 0.2, y + (rand() - 0.5) * 0.2, 1.25 + rand() * 0.25, Math.floor(rand() * 4) * Math.PI / 2 + (rand() - 0.5) * 0.3);
        } else if (roll < 0.74) place(villageGeometry('well'), x, y, 1.1, rand() * 6.28);
        else if (roll < 0.88) place(villageGeometry('hay'), x, y, 1.2, rand() * 6.28);
        else place(villageGeometry('crates'), x, y, 1.3, rand() * 6.28);
        return;
      }
      // Wheat plots with a fence on open farmland.
      if (V.fields && !edge && rand() < 0.11) {
        place(villageGeometry('field'), x, y, 1, 0, 0.1);
        if (rand() < 0.7) place(villageGeometry('fence'), x, y + (rand() < 0.5 ? -0.46 : 0.46), 1, 0);
        return;
      }
      const roll = rand();
      const jx = x + (rand() - 0.5) * 0.5, jy = y + (rand() - 0.5) * 0.5;
      if (roll < (edge ? 0.55 : 0.32) * look.density) {
        place(tree(), jx, jy, (0.8 + rand() * 0.6) * low(x, y), rand() * 6.28);
        if (rand() < 0.4) place(tree(), x + (rand() - 0.5) * 0.7, y + (rand() - 0.5) * 0.7, (0.6 + rand() * 0.4) * low(x, y), rand() * 6.28);
      } else if (roll < (edge ? 0.68 : 0.42)) {
        const r = new THREE.DodecahedronGeometry(0.12 + rand() * 0.12, 0); r.scale(1, 0.7, 1); r.translate(0, 0.06, 0);
        place([[r, 'rock']], jx, jy, 1, rand() * 6.28);
      } else if (roll < (edge ? 0.78 : 0.55)) {
        const b = new THREE.IcosahedronGeometry(0.13, 0); b.scale(1, 0.75, 1); b.translate(0, 0.08, 0);
        place([[b, 'bush']], jx, jy, 0.8 + rand() * 0.5, 0);
      } else if (roll < 0.62 && look.flowers) {
        for (let i = 0; i < 3; i++) {
          const f = new THREE.SphereGeometry(0.03, 5, 4); f.translate((rand() - 0.5) * 0.5, 0.03, (rand() - 0.5) * 0.5);
          place([[f, 'flower']], x, y, 1, 0);
        }
      } else if (roll < 0.66 && V.fields) {
        place(villageGeometry('fence'), x, y, 1, rand() < 0.5 ? 0 : Math.PI / 2);
      }
    };
    for (let x = 0; x < COLS; x++) for (let y = 0; y < ROWS; y++) {
      if (!free(x, y)) continue;
      const edge = x === 0 || y === 0 || x === COLS - 1 || y === ROWS - 1;
      decorAt(x, y, edge);
    }
    // The forest around the battlefield. The castle side gets lower growth so nothing hides the fight.
    const simple = document.body.classList.contains('touch');
    const roadOut = L.paths.map(([a, b]) => [a, Math.sign(a[0] - b[0]), Math.sign(a[1] - b[1])]);
    for (let y = -20; y < ROWS + 5; y++) for (let x = -7 + Math.min(0, y); x < COLS + 7 - Math.min(0, y); x++) {
      const far = y < -7;
      if (far && (x + y) % 2) continue; // thinner and bigger where the mist begins
      if (x >= 0 && y >= 0 && x < COLS && y < ROWS) continue;
      if (roadOut.some(([a, dx, dy]) => (dx ? Math.sign(x - a[0]) === dx && Math.abs(y - a[1]) < 2 : dy && Math.sign(y - a[1]) === dy && Math.abs(x - a[0]) < 2))) continue;
      const near = x >= -1 && y >= -1 && x <= COLS && y <= ROWS, front = y >= ROWS;
      const jx = x + (rand() - 0.5) * 0.7, jy = y + (rand() - 0.5) * 0.7, roll = rand();
      if (roll < (near ? 0.4 : 0.78) * (0.35 + look.density * 0.65)) place(tree(far || simple), jx, jy, (front ? 0.7 : far ? 1.9 : 1.15) + rand() * 0.75, rand() * 6.28, 0.1, far || x < -3 || x > COLS + 2 ? '~' : '');
      else if (roll < 0.9) { const b = new THREE.IcosahedronGeometry(0.17, 0); b.scale(1, 0.75, 1); b.translate(0, 0.1, 0); place([[b, 'bush']], jx, jy, 0.9 + rand() * 0.8, 0); }
      else { const r = new THREE.DodecahedronGeometry(0.2, 0); r.scale(1, 0.7, 1); r.translate(0, 0.08, 0); place([[r, 'rock']], jx, jy, 0.8 + rand(), rand() * 6.28); }
    }

    // Tufts of grass that move in the wind.
    const spotsT = [];
    for (let i = 0; i < 2600 * look.tuft; i++) {
      const x = rand() * (COLS + 6) - 3.5, y = rand() * (ROWS + 5) - 3, k = Math.round(x) + ',' + Math.round(y);
      if (road.has(k) || water.has(k) || pads.has(k)) continue;
      spotsT.push([x, y]);
    }
    if (spotsT.length) {
      const blade = (a, lean) => { const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute([-0.022, 0, 0, 0.022, 0, 0, lean, 0.17, 0, 0.022, 0, 0, -0.022, 0, 0, lean, 0.17, 0], 3)); g.rotateY(a); g.setAttribute('normal', new THREE.Float32BufferAttribute([0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0], 3)); return g; };
      const tufts = new THREE.InstancedMesh(mergeGeometries([blade(0, 0.05), blade(1.1, -0.04), blade(2.2, 0.03), blade(2.8, -0.06)]), this.windy(new THREE.MeshStandardMaterial({ roughness: 1 }), true), spotsT.length);
      spotsT.forEach(([x, y], i) => {
        const w = toWorld(x, y), k = 0.7 + rand() * 0.8; q.setFromAxisAngle(up, rand() * 6.28);
        tufts.setMatrixAt(i, m4.compose(new THREE.Vector3(w.x, 0.1, w.z), q, sc.set(k, k, k)));
        tufts.setColorAt(i, col.setHSL(look.ground[0] + (rand() - 0.5) * 0.04, look.ground[1] + 0.06, look.ground[2] + 0.02 + rand() * 0.12, THREE.SRGBColorSpace));
      });
      tufts.receiveShadow = false; tufts.userData.ownGeo = tufts.userData.ownMat = true;
      this.level.add(tufts);
    }
    const colorFor = (key) => look.mats[key] ?? V[key] ?? 0x888888;
    const optsFor = (key) => key === 'flower' ? { emissive: 0x3a3000 }
      : key === 'window' ? { emissive: 0xffa000, emissiveIntensity: L.night ? 1.6 : 0.35 }
      : key === 'flame' ? { emissive: 0xff6a00, emissiveIntensity: 2.4 }
      : key === 'tent' || key === 'wheat' ? { rough: 0.95 } : {};
    for (const bucket in buckets) {
      const outer = bucket[0] === '~', key = outer ? bucket.slice(1) : bucket; // the outer forest casts no shadows
      const merged = mergeGeometries(buckets[bucket].map((g) => g.index ? g.toNonIndexed() : g), false);
      const base = mat(colorFor(key), optsFor(key)).clone(); base.vertexColors = true;
      const mesh = new THREE.Mesh(merged, ['leaf', 'leaf2', 'pine', 'snow', 'bush', 'wheat'].includes(key) ? this.windy(base) : base);
      mesh.userData.ownMat = true;
      mesh.castShadow = !outer && key !== 'flower' && key !== 'flame' && key !== 'soil';
      mesh.receiveShadow = true;
      mesh.userData.ownGeo = true;
      this.level.add(mesh);
      for (const g of buckets[bucket]) g.dispose();
    }

    // Range indicator, reused.
    this.rangeRing = new THREE.Mesh(new THREE.CircleGeometry(1, 48), new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.16, depthWrite: false }));
    this.rangeRing.rotation.x = -Math.PI / 2; this.rangeRing.position.y = 0.13; this.rangeRing.visible = false;
    this.rangeEdge = new THREE.Mesh(new THREE.RingGeometry(0.97, 1, 64), new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.7, depthWrite: false }));
    this.rangeEdge.rotation.x = -Math.PI / 2; this.rangeEdge.position.y = 0.135; this.rangeEdge.visible = false;
    this.level.add(this.rangeRing, this.rangeEdge);

    // Meteor target marker.
    this.marker = new THREE.Mesh(new THREE.RingGeometry(0.8, 1, 40), new THREE.MeshBasicMaterial({ color: 0xff4d4d, transparent: true, opacity: 0.8, depthWrite: false }));
    this.marker.rotation.x = -Math.PI / 2; this.marker.position.y = 0.16; this.marker.visible = false;
    this.level.add(this.marker);

    this.zoom = 1; this.pan.set(0, 0);
    this.renderer.shadowMap.needsUpdate = true;
  }

  // Leaves and grass lean with slow gusts; the higher the point, the more it moves.
  windy(m, grass = false) {
    m.onBeforeCompile = (s) => {
      s.uniforms.uWind = this.wind;
      s.vertexShader = 'uniform float uWind;\n' + s.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>
        ${grass ? 'vec3 wp = instanceMatrix[3].xyz; float lift = position.y * .55;' : 'vec3 wp = position; float lift = max(0., position.y - .3) * .075;'}
        float gust = sin(uWind * .55 + wp.x * .22 + wp.z * .1) * .5 + .6;
        transformed.x += (sin(uWind * 1.5 + wp.x * .9 + wp.z * .7) * .6 + .5) * gust * lift;
        transformed.z += cos(uWind * 1.2 + wp.z * .8) * .35 * gust * lift;`);
    };
    m.customProgramCacheKey = () => 'wind' + grass;
    return m;
  }

  padGlow(g, on, selected, t) {
    const u = g.userData;
    u.ring.visible = u.beam.visible = on;
    u.plus.visible = on && !selected;
    if (u.plus.visible) { u.plus.position.y = 0.52 + Math.sin(t * 3) * 0.06; u.plus.rotation.set(-0.9, 0, 0); u.plus.scale.setScalar(1.15 + Math.sin(t * 3) * 0.1); }
  }

  showRange(x, y, r, color = 0xffffff) {
    const w = toWorld(x, y);
    for (const m of [this.rangeRing, this.rangeEdge]) {
      m.visible = true; m.position.x = w.x; m.position.z = w.z; m.scale.setScalar(r); m.material.color.setHex(color);
    }
  }
  hideRange() { if (!this.rangeRing) return; this.rangeRing.visible = false; this.rangeEdge.visible = false; }

  tick(dt) {
    this.wind.value += dt;
    const t = this.wind.value, k = 0.5 + 0.5 * Math.sin(t * 3.2);
    this.glow.ring.opacity = 0.6 + 0.4 * k; this.glow.beam.opacity = 0.35 + 0.35 * k;
    this.clouds.material.map.offset.set(t * 0.006, t * 0.0025);
    const p = this.motes.geometry.attributes.position, [drift, fall] = this.moteMove || [0.3, 0];
    for (let i = 0; i < p.count; i++) {
      let x = p.getX(i) + dt * drift * (0.6 + (i % 5) * 0.2), y = p.getY(i) + dt * (fall * (0.7 + (i % 3) * 0.3) + Math.sin(t + i) * 0.08);
      if (x > 13) x = -13; if (y < 0.1) y = 5; if (y > 5) y = 0.1;
      p.setXYZ(i, x, y, p.getZ(i) + Math.sin(t * 0.8 + i * 2) * dt * 0.2);
    }
    p.needsUpdate = true;
  }

  // Watches the real frame time. If the device struggles for a while, picture quality goes down one step at a time.
  watch(realDt) {
    if (document.hidden) return;
    this.slowT = (this.slowT || 0) + realDt; this.slowN = (this.slowN || 0) + 1;
    if (this.slowT < 3) return;
    const fps = this.slowN / this.slowT;
    this.slowT = this.slowN = 0;
    if (fps > 40 || this.quality === 0) { this.badRounds = 0; return; }
    if ((this.badRounds = (this.badRounds || 0) + 1) < 2) return;
    this.badRounds = 0;
    this.quality = (this.quality ?? 3) - 1;
    if (this.quality === 2) { this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 1)); this.resize(); }
    if (this.quality === 1) { this.sun.shadow.mapSize.set(512, 512); if (this.sun.shadow.map) { this.sun.shadow.map.dispose(); this.sun.shadow.map = null; } this.renderer.shadowMap.autoUpdate = false; this.renderer.shadowMap.needsUpdate = true; }
    if (this.quality === 0) { this.renderer.setPixelRatio(0.75); this.resize(); this.clouds.visible = this.motes.visible = false; }
  }

  render() { this.renderer.render(this.scene, this.camera); }
}

const box1 = new THREE.BoxGeometry(1, 1, 1);
