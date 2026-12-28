// The painted ground: one canvas picture per realm with grass, worn roads, ponds and shores.
import * as THREE from 'three';
import { COLS, ROWS } from './data.js';

// The picture reaches past the board so the land runs on into the forest.
export const PAD_X = 8, PAD_Y = 8;
export const GW = COLS + PAD_X * 2, GH = ROWS + PAD_Y * 2;

const css = (c, a = 1) => { const k = new THREE.Color(c); return `rgba(${Math.round(k.r ** (1 / 2.2) * 255)},${Math.round(k.g ** (1 / 2.2) * 255)},${Math.round(k.b ** (1 / 2.2) * 255)},${a})`; };
const hsl = (h, s, l, a = 1) => `hsla(${((h % 1) + 1) % 1 * 360},${s * 100}%,${l * 100}%,${a})`;

function blob(color) {
  const c = document.createElement('canvas'); c.width = c.height = 64;
  const g = c.getContext('2d'), r = g.createRadialGradient(32, 32, 0, 32, 32, 32);
  r.addColorStop(0, color(1)); r.addColorStop(0.5, color(0.55)); r.addColorStop(1, color(0));
  g.fillStyle = r; g.fillRect(0, 0, 64, 64);
  return c;
}

export function paintGround(L, look, rand, px) {
  const cv = document.createElement('canvas'); cv.width = GW * px; cv.height = GH * px;
  const g = cv.getContext('2d');
  const X = (x) => (x + 0.5 + PAD_X) * px, Y = (y) => (y + 0.5 + PAD_Y) * px;
  const [h, s, l] = look.ground;
  g.fillStyle = hsl(h, s, l); g.fillRect(0, 0, cv.width, cv.height);
  // Soft patches of darker and lighter grass.
  const kinds = [[-0.025, 0.05, -0.075], [0.02, 0.02, 0.07], [0.045, -0.02, 0.035], [-0.045, 0.02, -0.04]].map(([a, b, c]) => blob((k) => hsl(h + a, s + b, l + c, k)));
  for (let i = 0; i < 520; i++) {
    const r = (0.7 + rand() * 2.4) * px;
    g.globalAlpha = 0.22 + rand() * 0.3;
    g.drawImage(kinds[Math.floor(rand() * 4)], rand() * cv.width - r, rand() * cv.height - r, r * 2, r * 1.5);
  }
  // Short brush strokes, like blades and stones seen from above.
  g.lineCap = 'round';
  for (let i = 0; i < 9000; i++) {
    const x = rand() * cv.width, y = rand() * cv.height, d = rand();
    g.globalAlpha = 0.2 + rand() * 0.25;
    g.strokeStyle = hsl(h + (rand() - 0.5) * 0.05, s, l + (d < 0.5 ? -0.1 : 0.1) * (0.5 + rand() * 0.6));
    g.lineWidth = (0.018 + rand() * 0.022) * px;
    g.beginPath(); g.moveTo(x, y); g.lineTo(x + (rand() - 0.5) * 0.09 * px, y - (0.06 + rand() * 0.1) * px); g.stroke();
  }
  g.globalAlpha = 1;

  // Ponds: wet bank, foam line, then water that gets deeper towards the middle.
  for (const [wx, wy, ww, wh] of L.water) {
    const pond = (grow, color, wob) => {
      const x0 = X(wx - 0.5) - grow * px, y0 = Y(wy - 0.5) - grow * px, w = (ww + grow * 2) * px, hh = (wh + grow * 2) * px, r = Math.min(w, hh) * 0.36;
      g.fillStyle = color; g.beginPath();
      const N = 64;
      for (let i = 0; i <= N; i++) { // a rounded rectangle with a slightly uneven shore
        const a = i / N * Math.PI * 2, cx = Math.cos(a), cy = Math.sin(a), e = 0.34;
        const ux = Math.sign(cx) * Math.abs(cx) ** e, uy = Math.sign(cy) * Math.abs(cy) ** e, k = 1 + Math.sin(a * 5 + wx) * wob + Math.sin(a * 9 + wy) * wob * 0.6;
        const qx = x0 + w / 2 + ux * (w / 2) * k, qy = y0 + hh / 2 + uy * (hh / 2) * k;
        i ? g.lineTo(qx, qy) : g.moveTo(qx, qy);
      }
      g.closePath(); g.fill(); return r;
    };
    pond(0.16, css(look.soil, 0.5), 0.02); pond(0.06, css(look.road, 0.95), 0.02);
    pond(-0.06, css(look.foam || 0xe8f6f2, 0.75), 0.015); pond(-0.11, css(look.water[0]), 0.015);
    g.globalAlpha = 0.35; pond(-0.45, css(look.deep || 0x1c6a92), 0.02); g.globalAlpha = 0.3; pond(-0.8, css(look.deep || 0x1c6a92), 0.02); g.globalAlpha = 1;
    g.strokeStyle = 'rgba(255,255,255,.35)'; g.lineWidth = 0.03 * px;
    for (let i = 0; i < ww * wh * 1.6; i++) { const x = X(wx - 0.2 + rand() * (ww - 0.6)), y = Y(wy - 0.1 + rand() * (wh - 0.8)), n = (0.12 + rand() * 0.2) * px; g.beginPath(); g.moveTo(x, y); g.quadraticCurveTo(x + n / 2, y - n * 0.3, x + n, y); g.stroke(); }
  }

  // Roads: the first leg runs on out of the board, to the raiders' lands.
  const line = (p) => {
    const [a, b] = p, dx = Math.sign(a[0] - b[0]), dy = Math.sign(a[1] - b[1]);
    return [[a[0] + dx * 12, a[1] + dy * 12], ...p];
  };
  const trace = (p) => { g.beginPath(); p.forEach(([x, y], i) => (i ? g.lineTo(X(x), Y(y)) : g.moveTo(X(x), Y(y)))); };
  g.lineJoin = 'round';
  for (const [w, c] of [[1.26, css(look.soil, 0.28)], [1.08, css(look.soil, 0.55)], [0.94, css(look.road)]]) for (const p of L.paths) { g.strokeStyle = c; g.lineWidth = w * px; trace(line(p)); g.stroke(); }
  const each = (p, step, fn) => { const q = line(p); for (let i = 0; i < q.length - 1; i++) { const [x0, y0] = q[i], [x1, y1] = q[i + 1], n = Math.hypot(x1 - x0, y1 - y0), ux = (x1 - x0) / n, uy = (y1 - y0) / n; for (let d = 0; d < n; d += step) fn(x0 + ux * d, y0 + uy * d, -uy, ux); } };
  const dust = blob((k) => css(look.road, k)), dark = blob((k) => css(look.soil, k)), light = blob((k) => css(look.cobble[2], k));
  for (const p of L.paths) {
    each(p, 0.12, (x, y, nx, ny) => { // ragged edges
      for (const sd of [-1, 1]) { const o = sd * (0.42 + rand() * 0.14), r = (0.07 + rand() * 0.12) * px; g.globalAlpha = 0.75; g.drawImage(rand() < 0.6 ? dust : dark, X(x + nx * o) - r, Y(y + ny * o) - r, r * 2, r * 2); }
    });
    each(p, 0.2, (x, y, nx, ny) => { // trodden middle and wheel ruts
      const r = (0.2 + rand() * 0.25) * px, o = (rand() - 0.5) * 0.4; g.globalAlpha = 0.3; g.drawImage(rand() < 0.65 ? light : dark, X(x + nx * o) - r, Y(y + ny * o) - r, r * 2, r * 2);
      for (const sd of [-0.2, 0.2]) { const q = 0.07 * px; g.globalAlpha = 0.4; g.drawImage(dark, X(x + nx * (sd + (rand() - 0.5) * 0.04)) - q, Y(y + ny * sd) - q, q * 2, q * 2); }
    });
    each(p, 0.055, (x, y, nx, ny) => { // pebbles
      if (rand() < 0.45) return; const o = (rand() - 0.5) * 0.84, r = (0.018 + rand() * 0.04) * px, cx = X(x + nx * o), cy = Y(y + ny * o);
      g.globalAlpha = 0.28; g.fillStyle = css(look.soil); g.beginPath(); g.ellipse(cx + r * 0.3, cy + r * 0.45, r * 1.1, r * 0.8, 0, 0, 7); g.fill();
      g.globalAlpha = 0.85; g.fillStyle = css(look.cobble[Math.floor(rand() * 3)]); g.beginPath(); g.ellipse(cx, cy, r, r * 0.75, rand() * 3, 0, 7); g.fill();
    });
  }
  // Trampled earth around build plots and the castle.
  const [hx, hy] = L.paths[0][L.paths[0].length - 1];
  for (const [x, y, r] of [...L.pads.map(([x, y]) => [x, y, 0.72]), [hx, hy, 2]]) { const q = r * px; g.globalAlpha = 0.6; g.drawImage(dark, X(x) - q, Y(y) - q, q * 2, q * 2); }
  g.globalAlpha = 1;
  const tex = new THREE.CanvasTexture(cv);
  tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 8;
  return tex;
}

// Slow cloud shadows that drift over the land.
export function cloudTexture() {
  const c = document.createElement('canvas'); c.width = c.height = 256;
  const g = c.getContext('2d'), b = blob((k) => `rgba(10,20,40,${k})`);
  let s = 7; const r = () => (s = (s * 16807) % 2147483647) / 2147483647;
  for (let i = 0; i < 26; i++) { const x = r() * 256, y = r() * 256, q = 24 + r() * 38; g.globalAlpha = 0.5; for (const ox of [-256, 0, 256]) for (const oy of [-256, 0, 256]) g.drawImage(b, x + ox - q, y + oy - q, q * 2, q * 1.3); }
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(1.6, 1.2); return t;
}
export function beamTexture() {
  const c = document.createElement('canvas'); c.width = 4; c.height = 64;
  const g = c.getContext('2d'), l = g.createLinearGradient(0, 0, 0, 64); l.addColorStop(0, 'rgba(255,255,255,0)'); l.addColorStop(1, 'rgba(255,255,255,.9)');
  g.fillStyle = l; g.fillRect(0, 0, 4, 64); return new THREE.CanvasTexture(c);
}
