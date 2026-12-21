// Visual feedback layer (game-feel skill): never touches the simulation.
import * as THREE from 'three';
import { mat, PALETTE } from './models.js';

const MAX_PARTICLES = 700;

export class FX {
  constructor(scene, camera) {
    this.scene = scene;
    this.camera = camera;
    this.settings = { shake: 0.8, reduceFlash: false };
    this.trauma = 0;
    this.shakeT = 0;

    // Instanced cube particles (debris, sparks, smoke).
    const geo = new THREE.BoxGeometry(1, 1, 1);
    this.pMesh = new THREE.InstancedMesh(geo, new THREE.MeshStandardMaterial({ roughness: 0.8, flatShading: true }), MAX_PARTICLES);
    this.pMesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
    this.pMesh.frustumCulled = false;
    this.pMesh.castShadow = false;
    this.particles = [];
    const zero = new THREE.Matrix4().makeScale(0, 0, 0);
    for (let i = 0; i < MAX_PARTICLES; i++) { this.pMesh.setMatrixAt(i, zero); this.pMesh.setColorAt(i, new THREE.Color(1, 1, 1)); }
    scene.add(this.pMesh);

    // Glowing additive particles for fire and sparks.
    this.gMesh = new THREE.InstancedMesh(new THREE.IcosahedronGeometry(1, 0), new THREE.MeshBasicMaterial({ transparent: true, blending: THREE.AdditiveBlending, depthWrite: false }), 300);
    this.gMesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
    this.gMesh.frustumCulled = false;
    for (let i = 0; i < 300; i++) { this.gMesh.setMatrixAt(i, zero); this.gMesh.setColorAt(i, new THREE.Color(1, 1, 1)); }
    this.glows = [];
    scene.add(this.gMesh);

    this.pools = {};
    this.active = [];
    this.tmpM = new THREE.Matrix4();
    this.tmpQ = new THREE.Quaternion();
    this.tmpS = new THREE.Vector3();
    this.tmpP = new THREE.Vector3();
    this.tmpC = new THREE.Color();
    this.tmpE = new THREE.Euler();
  }

  addTrauma(a) { this.trauma = Math.min(1, this.trauma + a); }

  // Screen shake: offset = trauma^2 * summed sines, decayed in real time.
  shakeOffset(realDt, out) {
    this.trauma = Math.max(0, this.trauma - 1.25 * realDt);
    this.shakeT += realDt * 30;
    const s = this.trauma * this.trauma * this.settings.shake;
    out.set(
      0.32 * s * (0.6 * Math.sin(this.shakeT * 1.7) + 0.4 * Math.sin(this.shakeT * 3.1 + 1.3)),
      0.16 * s * Math.sin(this.shakeT * 2.3 + 0.7),
      0.24 * s * (0.6 * Math.sin(this.shakeT * 1.3 + 2.1) + 0.4 * Math.sin(this.shakeT * 2.9)),
    );
    return out;
  }

  burst(pos, { count = 10, color = 0xaaaaaa, speed = 2, up = 2, size = 0.06, life = 0.7, gravity = 6, spread = 1, smoke = false }) {
    const c = new THREE.Color(color);
    for (let i = 0; i < count; i++) {
      if (this.particles.length >= MAX_PARTICLES) this.particles.shift();
      const a = Math.random() * Math.PI * 2;
      const sp = speed * (0.3 + Math.random() * 0.7) * spread;
      this.particles.push({
        x: pos.x, y: pos.y, z: pos.z,
        vx: Math.cos(a) * sp, vy: up * (0.4 + Math.random() * 0.8), vz: Math.sin(a) * sp,
        rx: Math.random() * 6, ry: Math.random() * 6, spin: (Math.random() - 0.5) * 12,
        size: size * (0.6 + Math.random() * 0.8), life: life * (0.6 + Math.random() * 0.6), t: 0,
        gravity, color: c.clone().offsetHSL(0, 0, (Math.random() - 0.5) * 0.12), smoke,
      });
    }
  }

  glow(pos, { count = 6, color = 0xffaa33, size = 0.15, life = 0.35, speed = 1.5, up = 1 }) {
    for (let i = 0; i < count; i++) {
      if (this.glows.length >= 300) this.glows.shift();
      const a = Math.random() * Math.PI * 2, sp = speed * Math.random();
      this.glows.push({
        x: pos.x, y: pos.y, z: pos.z, vx: Math.cos(a) * sp, vy: up * Math.random(), vz: Math.sin(a) * sp,
        size: size * (0.6 + Math.random() * 0.8), life: life * (0.7 + Math.random() * 0.6), t: 0, color: new THREE.Color(color),
      });
    }
  }

  explosion(pos, scale = 1) {
    this.glow(pos.clone().setY(pos.y + 0.15), { count: Math.round(10 * scale), color: 0xffb02e, size: 0.22 * scale, life: 0.35, speed: 2 * scale, up: 1.5 });
    this.glow(pos.clone().setY(pos.y + 0.15), { count: Math.round(5 * scale), color: 0xff4d1a, size: 0.3 * scale, life: 0.25, speed: 1 * scale });
    this.burst(pos, { count: Math.round(10 * scale), color: 0x5b5b5b, speed: 1.2 * scale, up: 1.4, size: 0.12 * scale, life: 1.0, gravity: -0.6, smoke: true });
    this.burst(pos, { count: Math.round(8 * scale), color: 0x6b4f2a, speed: 2.5 * scale, up: 3, size: 0.05, life: 0.8, gravity: 9 });
    this.ring(pos, { color: 0xffd08a, r0: 0.1, r1: 0.9 * scale, life: 0.3, opacity: 0.6 });
  }

  pooled(kind, make) {
    const pool = this.pools[kind] || (this.pools[kind] = []);
    const obj = pool.pop() || make();
    obj.visible = true;
    if (!obj.parent) this.scene.add(obj);
    return obj;
  }
  release(kind, obj) { obj.visible = false; (this.pools[kind] || (this.pools[kind] = [])).push(obj); }

  ring(pos, { color = 0x22d3ee, r0 = 0.2, r1 = 2, life = 0.5, opacity = 0.7, y = 0.18 }) {
    const m = this.pooled('ring', () => {
      const mesh = new THREE.Mesh(new THREE.RingGeometry(0.85, 1, 40), new THREE.MeshBasicMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide }));
      mesh.rotation.x = -Math.PI / 2;
      return mesh;
    });
    m.material.color.setHex(color);
    m.position.set(pos.x, y, pos.z);
    this.active.push({ kind: 'ring', obj: m, t: 0, life, r0, r1, opacity });
  }

  dome(pos, color, r1, life) {
    const m = this.pooled('dome', () => new THREE.Mesh(new THREE.SphereGeometry(1, 24, 12, 0, Math.PI * 2, 0, Math.PI / 2), new THREE.MeshBasicMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending })));
    m.material.color.setHex(color);
    m.position.copy(pos);
    this.active.push({ kind: 'dome', obj: m, t: 0, life, r0: 0.2, r1, opacity: 0.5 });
  }

  tracer(from, to, color = 0xffe08a) {
    const m = this.pooled('tracer', () => new THREE.Mesh(new THREE.BoxGeometry(1, 1, 1), new THREE.MeshBasicMaterial({ transparent: true, blending: THREE.AdditiveBlending, depthWrite: false })));
    m.material.color.setHex(color);
    const len = from.distanceTo(to);
    m.position.copy(from).lerp(to, 0.5);
    m.scale.set(0.025, 0.025, len);
    m.lookAt(to);
    this.active.push({ kind: 'tracer', obj: m, t: 0, life: 0.07, opacity: 1 });
  }

  muzzle(pos, dirAngle, size = 0.12) {
    const m = this.pooled('muzzle', () => new THREE.Mesh(new THREE.ConeGeometry(1, 2, 6), new THREE.MeshBasicMaterial({ color: 0xffd36b, transparent: true, blending: THREE.AdditiveBlending, depthWrite: false })));
    m.position.copy(pos);
    m.rotation.set(0, -dirAngle, -Math.PI / 2);
    m.scale.setScalar(size);
    this.active.push({ kind: 'muzzle', obj: m, t: 0, life: 0.06, opacity: 1, size });
  }

  screenFlash(el, color) {
    if (!el) return;
    el.style.background = this.settings.reduceFlash
      ? `radial-gradient(ellipse at center, transparent 60%, ${color}55 100%)`
      : `radial-gradient(ellipse at center, transparent 45%, ${color} 100%)`;
    el.classList.remove('flash'); void el.offsetWidth; el.classList.add('flash');
  }

  update(dt, realDt) {
    // Cube particles
    const pm = this.pMesh;
    let i = 0;
    for (let k = this.particles.length - 1; k >= 0; k--) {
      const p = this.particles[k];
      p.t += dt;
      if (p.t >= p.life) { this.particles.splice(k, 1); continue; }
      p.vy -= p.gravity * dt;
      if (!p.smoke) { p.vx *= 0.98; p.vz *= 0.98; } else { p.vx *= 0.94; p.vz *= 0.94; }
      p.x += p.vx * dt; p.y += p.vy * dt; p.z += p.vz * dt;
      if (p.y < 0.12 && !p.smoke) { p.y = 0.12; p.vy *= -0.3; p.vx *= 0.6; p.vz *= 0.6; p.spin *= 0.6; }
      p.rx += p.spin * dt; p.ry += p.spin * dt * 0.7;
    }
    for (const p of this.particles) {
      const k = p.t / p.life;
      const s = p.smoke ? p.size * (1 + k * 2.2) * (1 - k * 0.7) : p.size * (1 - k * k);
      this.tmpQ.setFromEuler(this.tmpE.set(p.rx, p.ry, 0));
      this.tmpM.compose(this.tmpP.set(p.x, p.y, p.z), this.tmpQ, this.tmpS.set(s, s, s));
      pm.setMatrixAt(i, this.tmpM);
      pm.setColorAt(i, p.color);
      i++;
    }
    const zero = this.tmpM.makeScale(0, 0, 0);
    for (let j = i; j < (this.lastP || 0); j++) pm.setMatrixAt(j, zero);
    this.lastP = i;
    pm.instanceMatrix.needsUpdate = true;
    if (pm.instanceColor) pm.instanceColor.needsUpdate = true;

    // Glow particles
    let gi = 0;
    for (let k = this.glows.length - 1; k >= 0; k--) {
      const p = this.glows[k];
      p.t += dt;
      if (p.t >= p.life) { this.glows.splice(k, 1); continue; }
      p.x += p.vx * dt; p.y += p.vy * dt; p.z += p.vz * dt;
      p.vx *= 0.9; p.vz *= 0.9;
    }
    for (const p of this.glows) {
      const k = p.t / p.life;
      const s = p.size * (1 - k);
      this.tmpM.compose(this.tmpP.set(p.x, p.y, p.z), this.tmpQ.identity(), this.tmpS.set(s, s, s));
      this.gMesh.setMatrixAt(gi, this.tmpM);
      this.tmpC.copy(p.color).multiplyScalar(1 - k * 0.5);
      this.gMesh.setColorAt(gi, this.tmpC);
      gi++;
    }
    const zero2 = this.tmpM.makeScale(0, 0, 0);
    for (let j = gi; j < (this.lastG || 0); j++) this.gMesh.setMatrixAt(j, zero2);
    this.lastG = gi;
    this.gMesh.instanceMatrix.needsUpdate = true;
    if (this.gMesh.instanceColor) this.gMesh.instanceColor.needsUpdate = true;

    // Timed meshes (rings, tracers, flashes)
    for (let k = this.active.length - 1; k >= 0; k--) {
      const a = this.active[k];
      a.t += dt;
      const t = Math.min(a.t / a.life, 1);
      if (a.kind === 'ring' || a.kind === 'dome') {
        const e = 1 - Math.pow(1 - t, 3);
        a.obj.scale.setScalar(a.r0 + (a.r1 - a.r0) * e);
        a.obj.material.opacity = a.opacity * (1 - t);
      } else if (a.kind === 'tracer') {
        a.obj.material.opacity = 1 - t;
      } else if (a.kind === 'muzzle') {
        a.obj.material.opacity = 1 - t;
        a.obj.scale.setScalar(a.size * (1 + t));
      }
      if (t >= 1) { this.release(a.kind, a.obj); this.active.splice(k, 1); }
    }
  }

  clear() {
    this.particles.length = 0;
    this.glows.length = 0;
    for (const a of this.active) this.release(a.kind, a.obj);
    this.active.length = 0;
    this.trauma = 0;
  }
}

export const FLASH_MATERIAL = new THREE.MeshBasicMaterial({ color: 0xffffff });
export const SLOW_RING_MAT = new THREE.MeshBasicMaterial({ color: 0x67e8f9, transparent: true, opacity: 0.6, depthWrite: false });
export { mat, PALETTE };
