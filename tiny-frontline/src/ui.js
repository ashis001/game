// DOM helpers (game-ui skill): screens, floating text, banners, hints, and 3D-rendered icons.
import * as THREE from 'three';
import { enemyModel, towerModel } from './models.js';
import { ENEMIES, TOWER_ORDER } from './data.js';

export const $ = (id) => document.getElementById(id);
export const show = (id) => { const el = $(id); el.classList.remove('hidden'); const p = el.querySelector('.screen-in'); if (p) { p.style.animation = 'none'; void p.offsetWidth; p.style.animation = ''; } };
export const hide = (id) => $(id).classList.add('hidden');
export const isShown = (id) => !$(id).classList.contains('hidden');

export function setLoad(pct, text) {
  $('loadFill').style.width = pct + '%';
  if (text) $('loadText').textContent = text;
}

// Render each tower/enemy model once into a transparent PNG for HUD and menus.
export async function renderIcons(onProgress) {
  const size = 128;
  const r = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true });
  r.setPixelRatio(1);
  r.setSize(size, size, false);
  r.toneMapping = THREE.ACESFilmicToneMapping;
  const scene = new THREE.Scene();
  scene.add(new THREE.HemisphereLight(0xffffff, 0x6b5a44, 1.7));
  const sun = new THREE.DirectionalLight(0xfff3dc, 2.6); sun.position.set(-3, 6, 5); scene.add(sun);
  const cam = new THREE.PerspectiveCamera(28, 1, 0.01, 100);
  const dir = new THREE.Vector3(0.15, 0.62, 1).normalize();
  const shot = (obj, yaw = -0.55) => {
    obj.rotation.y = yaw;
    scene.add(obj);
    obj.updateMatrixWorld(true);
    const box = new THREE.Box3().setFromObject(obj);
    const c = box.getCenter(new THREE.Vector3());
    const radius = box.getSize(new THREE.Vector3()).length() / 2;
    const dist = radius / Math.sin(THREE.MathUtils.degToRad(cam.fov / 2)) * 0.92;
    cam.position.copy(c).addScaledVector(dir, dist);
    cam.lookAt(c);
    r.render(scene, cam);
    const url = r.domElement.toDataURL('image/png');
    scene.remove(obj);
    return url;
  };
  const icons = { tower: {}, towerMax: {}, enemy: {} };
  const jobs = [];
  for (const t of TOWER_ORDER) { jobs.push(() => { icons.tower[t] = shot(towerModel(t, 0)); }); jobs.push(() => { icons.towerMax[t] = shot(towerModel(t, 2)); }); }
  for (const e of Object.keys(ENEMIES)) jobs.push(() => { icons.enemy[e] = shot(enemyModel(e), -0.75); });
  for (let i = 0; i < jobs.length; i++) {
    jobs[i]();
    onProgress && onProgress((i + 1) / jobs.length);
    if (i % 4 === 3) await new Promise((res) => setTimeout(res, 0));
  }
  r.dispose();
  r.forceContextLoss();
  return icons;
}

// Pooled floating text anchored to a screen point at spawn time.
export class Floaters {
  constructor(layer) { this.layer = layer; this.pool = []; this.live = []; }
  spawn(text, x, y, cls = '') {
    if (this.live.length > 40) this.recycle(this.live.shift());
    const el = this.pool.pop() || document.createElement('div');
    el.className = 'float ' + cls;
    el.textContent = text;
    el.style.opacity = '1';
    this.layer.appendChild(el);
    this.live.push({ el, x, y, t: 0, life: cls.includes('big') ? 1.4 : 0.95 });
  }
  recycle(f) { f.el.remove(); this.pool.push(f.el); }
  update(dt) {
    for (let i = this.live.length - 1; i >= 0; i--) {
      const f = this.live[i];
      f.t += dt;
      const k = f.t / f.life;
      if (k >= 1) { this.recycle(f); this.live.splice(i, 1); continue; }
      const pop = k < 0.15 ? 0.6 + (k / 0.15) * 0.5 : 1.1 - Math.min(0.1, (k - 0.15));
      f.el.style.transform = `translate(${f.x}px, ${f.y - 46 * k}px) translate(-50%, -50%) scale(${pop})`;
      f.el.style.opacity = k > 0.7 ? String(1 - (k - 0.7) / 0.3) : '1';
    }
  }
  clear() { for (const f of this.live) this.recycle(f); this.live.length = 0; }
}

export function banner(text, sub = '', cls = '') {
  const host = $('banner');
  host.innerHTML = '';
  const b = document.createElement('div');
  b.className = 'b ' + cls;
  b.textContent = text;
  if (sub) { const s = document.createElement('small'); s.textContent = sub; b.appendChild(s); }
  host.appendChild(b);
}

let hintTimer = 0;
export function setHint(text, seconds = 0) {
  const el = $('hint');
  clearTimeout(hintTimer);
  if (!text) { el.classList.add('hidden'); return; }
  el.textContent = text;
  el.classList.remove('hidden');
  el.style.animation = 'none'; void el.offsetWidth; el.style.animation = '';
  if (seconds) hintTimer = setTimeout(() => el.classList.add('hidden'), seconds * 1000);
}

export function bump(id, cls = 'bump') {
  const el = $(id);
  el.classList.remove('bump', 'hurt'); void el.offsetWidth; el.classList.add(cls);
}

export function el(tag, cls, html) {
  const e = document.createElement(tag);
  if (cls) e.className = cls;
  if (html !== undefined) e.innerHTML = html;
  return e;
}
