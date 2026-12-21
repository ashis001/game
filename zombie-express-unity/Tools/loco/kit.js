// Small hard-surface kit for Baku (bpy-style JavaScript). Metres, Z up, +Y = front of the engine.
// Every primitive lays out its own clean UV islands (in metres) and keeps hard edges split, so the
// whole model can be packed into one atlas and baked. `dup` geometry re-uses another part's UVs.
export const V = {
  add: (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]], sub: (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]],
  mul: (a, s) => [a[0] * s, a[1] * s, a[2] * s], dot: (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2],
  cross: (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]],
  len: a => Math.hypot(a[0], a[1], a[2]), norm: a => { const l = Math.hypot(a[0], a[1], a[2]) || 1; return [a[0] / l, a[1] / l, a[2] / l]; },
};
let _s = 7; export function seed(n) { _s = n; }
export function rnd(a = 0, b = 1) { _s = (_s * 1103515245 + 12345) % 2147483648; return a + (b - a) * _s / 2147483648; }

export function frame(o, z, xHint) {   // right-handed axes with local z along `z`
  z = V.norm(z); let h = xHint || (Math.abs(z[2]) < 0.9 ? [0, 0, 1] : [0, 1, 0]);
  let y = V.norm(V.cross(z, h)), x = V.cross(y, z); return { o, x, y, z };
}
const at = (f, a, b, c) => [f.o[0] + f.x[0] * a + f.y[0] * b + f.z[0] * c, f.o[1] + f.x[1] * a + f.y[1] * b + f.z[1] * c, f.o[2] + f.x[2] * a + f.y[2] * b + f.z[2] * c];

export class Part {
  constructor(name, pivot = [0, 0, 0]) { this.name = name; this.pivot = pivot; this.pos = []; this.faces = []; this.uv = []; this.kind = []; this.smooth = []; this.isl = []; this.islands = []; this.den = 1; this.solids = []; }
  island(w, h) { this.islands.push({ w: w * this.den, h: h * this.den, d: this.den }); return this.islands.length - 1; }
  v(p) { this.pos.push(p); return this.pos.length - 1; }
  f(idx, uvs, kind, smooth, isl) { this.faces.push(idx); this.uv.push(uvs); this.kind.push(kind); this.smooth.push(smooth); this.isl.push(isl); }

  /** Surface of revolution about frame z. runs = list of smooth profiles [[r, h], ...]; a corner between runs is a hard edge. */
  lathe(fr, runs, seg, kind, a0 = 0, a1 = Math.PI * 2) {
    const full = Math.abs(a1 - a0 - Math.PI * 2) < 1e-6;
    for (const run of runs) {
      const flat = run.every(p => Math.abs(p[1] - run[0][1]) < 1e-6), rm = Math.max(...run.map(p => p[0]));
      let L = [0]; for (let i = 1; i < run.length; i++) L.push(L[i - 1] + Math.hypot(run[i][0] - run[i - 1][0], run[i][1] - run[i - 1][1]));
      const W = rm * (a1 - a0), isl = flat ? this.island(rm * 2, rm * 2) : this.island(W, L[L.length - 1]);
      const n = full ? seg : seg + 1, ring = [];
      for (const [r, h] of run) {
        if (r < 1e-6) { const c = this.v(at(fr, 0, 0, h)); ring.push(Array(n).fill(c)); continue; }
        const row = []; for (let i = 0; i < n; i++) { const a = a0 + (a1 - a0) * i / seg; row.push(this.v(at(fr, Math.cos(a) * r, Math.sin(a) * r, h))); } ring.push(row);
      }
      for (let j = 0; j + 1 < run.length; j++) for (let i = 0; i < seg; i++) {
        const k = (i + 1) % n; let q = [[j, i, i], [j, k, i + 1], [j + 1, k, i + 1], [j + 1, i, i]];
        if (run[j][0] < 1e-6) q.splice(1, 1); else if (run[j + 1][0] < 1e-6) q.splice(2, 1);
        const uv = q.map(([jj, , ii]) => { if (!flat) return [W * ii / seg, L[jj]]; const a = a0 + (a1 - a0) * ii / seg, r = run[jj][0]; return [rm + Math.cos(a) * r, rm + Math.sin(a) * r]; });
        this.f(q.map(([jj, ii]) => ring[jj][ii]), uv, kind, !flat, isl);
      }
    }
  }
  /** Solid cylinder / cone between two points. */
  cyl(a, b, r, kind, seg = 16, r2 = r, caps = 3) {
    const d = V.sub(b, a), h = V.len(d), fr = frame(a, d), runs = [[[r, 0], [r2, h]]];
    if (caps & 1) runs.push([[0, 0], [r, 0]]); if (caps & 2) runs.push([[r2, h], [0, h]]); this.lathe(fr, runs, seg, kind);
  }
  /** Box given centre, size and optional axes. */
  box(c, s, kind, ax) {
    const A = ax || { x: [1, 0, 0], y: [0, 1, 0], z: [0, 0, 1] };
    // longest side becomes u, the other four faces wrap around it
    const ord = [0, 1, 2].sort((i, j) => s[j] - s[i]), k = ['x', 'y', 'z'], [U, P, Q] = ord, hu = s[U] / 2, hp = s[P] / 2, hq = s[Q] / 2;
    const pt = (u, p, q) => { let r = c; r = V.add(r, V.mul(A[k[U]], u)); r = V.add(r, V.mul(A[k[P]], p)); return V.add(r, V.mul(A[k[Q]], q)); };
    const loop = [[-hp, -hq], [hp, -hq], [hp, hq], [-hp, hq]], w = [s[P], s[Q], s[P], s[Q]], side = this.island(s[U], 2 * (s[P] + s[Q])); let o = 0;
    const right = V.dot(V.cross(A[k[U]], A[k[P]]), A[k[Q]]) > 0;
    const put = (p4, uv, isl) => { const id = p4.map(p => this.v(p)), idx = right ? [0, 1, 2, 3] : [3, 2, 1, 0]; this.f(idx.map(i => id[i]), idx.map(i => uv[i]), kind, false, isl); };
    for (let i = 0; i < 4; i++) { const a = loop[i], b = loop[(i + 1) % 4]; put([pt(-hu, ...a), pt(-hu, ...b), pt(hu, ...b), pt(hu, ...a)], [[0, o], [0, o + w[i]], [s[U], o + w[i]], [s[U], o]], side); o += w[i]; }
    for (const e of [-1, 1]) { const q = e > 0 ? loop : [...loop].reverse(); put(q.map(l => pt(hu * e, ...l)), q.map(l => [l[0] + hp, l[1] + hq]), this.island(s[P], s[Q])); }
  }
  /** Rectangular bar from a to b: w across, t along `up`. */
  beam(a, b, w, t, kind, up = [0, 0, 1]) {
    const d = V.sub(b, a), y = V.norm(d); let x = V.norm(V.cross(y, up)); const z = V.cross(x, y);
    this.box(V.mul(V.add(a, b), 0.5), [w, V.len(d), t], kind, { x, y, z });
  }
  /** 2D outline (in frame x/y, counter-clockwise) extruded along frame z by d, centred. Outline may be concave. smooth = angle in degrees kept soft. */
  extrude(fr, poly, d, kind, soft = 0) {
    const n = poly.length; let area = 0; for (let i = 0; i < n; i++) { const a = poly[i], b = poly[(i + 1) % n]; area += a[0] * b[1] - b[0] * a[1]; } if (area < 0) poly = [...poly].reverse();
    const x0 = Math.min(...poly.map(p => p[0])), x1 = Math.max(...poly.map(p => p[0])), y0 = Math.min(...poly.map(p => p[1])), y1 = Math.max(...poly.map(p => p[1]));
    for (const e of [-1, 1]) { const q = e > 0 ? poly : [...poly].reverse(); this.f(q.map(p => this.v(at(fr, p[0], p[1], e * d / 2))), q.map(p => [p[0] - x0, p[1] - y0]), kind, false, this.island(x1 - x0, y1 - y0)); }
    let per = 0; const el = poly.map((p, i) => { const q = poly[(i + 1) % n], l = Math.hypot(q[0] - p[0], q[1] - p[1]); per += l; return l; }), isl = this.island(per, d);
    const dir = i => { const p = poly[(i + n) % n], q = poly[(i + 1) % n]; return Math.atan2(q[1] - p[1], q[0] - p[0]); };
    let o = 0, prev = null, first = null;
    for (let i = 0; i < n; i++) {
      const p = poly[i], q = poly[(i + 1) % n]; let t = Math.abs(dir(i) - dir(i - 1)); if (t > Math.PI) t = 2 * Math.PI - t; const softIn = soft && t * 57.3 < soft;
      const a = softIn && prev ? prev : [this.v(at(fr, p[0], p[1], -d / 2)), this.v(at(fr, p[0], p[1], d / 2))], b = [this.v(at(fr, q[0], q[1], -d / 2)), this.v(at(fr, q[0], q[1], d / 2))];
      this.f([a[0], b[0], b[1], a[1]], [[o, 0], [o + el[i], 0], [o + el[i], d], [o, d]], kind, !!soft, isl); prev = b; o += el[i];
    }
  }
  /** Round pipe along a polyline with filleted corners. */
  pipe(pts, r, kind, seg = 6, fil = 0.08, caps = true) {
    const P = [pts[0]];
    for (let i = 1; i + 1 < pts.length; i++) {
      const a = V.sub(pts[i - 1], pts[i]), b = V.sub(pts[i + 1], pts[i]), k = Math.min(fil, V.len(a) * 0.45, V.len(b) * 0.45), p = V.add(pts[i], V.mul(V.norm(a), k)), q = V.add(pts[i], V.mul(V.norm(b), k));
      for (let s = 0; s <= 3; s++) { const t = s / 3; P.push(V.add(V.add(V.mul(p, (1 - t) ** 2), V.mul(pts[i], 2 * t * (1 - t))), V.mul(q, t * t))); }
    }
    P.push(pts[pts.length - 1]);
    let L = [0]; for (let i = 1; i < P.length; i++) L.push(L[i - 1] + V.len(V.sub(P[i], P[i - 1])));
    const W = 2 * Math.PI * r, isl = this.island(L[L.length - 1], W); let x = null; const rows = [];
    for (let i = 0; i < P.length; i++) {
      const t = V.norm(V.sub(P[Math.min(i + 1, P.length - 1)], P[Math.max(i - 1, 0)]));
      if (!x) x = frame(P[0], t).x; x = V.norm(V.sub(x, V.mul(t, V.dot(x, t)))); const y = V.cross(t, x), row = [];
      for (let k = 0; k < seg; k++) { const a = 2 * Math.PI * k / seg; row.push(this.v(V.add(P[i], V.add(V.mul(x, Math.cos(a) * r), V.mul(y, Math.sin(a) * r))))); } rows.push(row);
    }
    for (let i = 0; i + 1 < P.length; i++) for (let k = 0; k < seg; k++) { const m = (k + 1) % seg; this.f([rows[i][k], rows[i][m], rows[i + 1][m], rows[i + 1][k]], [[L[i], W * k / seg], [L[i], W * (k + 1) / seg], [L[i + 1], W * (k + 1) / seg], [L[i + 1], W * k / seg]], kind, true, isl); }
    if (caps) for (const e of [0, 1]) { const row = e ? rows[rows.length - 1] : [...rows[0]].reverse(); this.f(row.map(i => this.v(this.pos[i])), row.map((_, k) => { const a = 2 * Math.PI * k / seg * 1; return [r + Math.cos(a) * r, r + Math.sin(a) * r]; }), kind, false, this.island(2 * r, 2 * r)); }
  }
  /** Domed rivet head; all rivets of a kind share one patch of the atlas. */
  rivet(p, n, kind, r = 0.024) {
    const fr = frame(p, n), seg = 6, h = r * 0.62; this.rv = this.rv || {}; let isl = this.rv[kind], dup = isl !== undefined;
    if (!dup) { const o = this.den; this.den = 3; isl = this.rv[kind] = this.island(0.056, 0.056); this.den = o; }
    const c = this.v(at(fr, 0, 0, h)), A = [], B = [];
    for (let i = 0; i < seg; i++) { const a = 2 * Math.PI * i / seg; A.push(this.v(at(fr, Math.cos(a) * r * .72, Math.sin(a) * r * .72, h * .72))); B.push(this.v(at(fr, Math.cos(a) * r, Math.sin(a) * r, -0.004))); }
    const U = (i, k) => { const a = 2 * Math.PI * i / seg; return [0.028 + Math.cos(a) * 0.026 * k, 0.028 + Math.sin(a) * 0.026 * k]; }, I = dup ? { dup: isl } : isl;
    for (let i = 0; i < seg; i++) { const m = (i + 1) % seg; this.f([c, A[i], A[m]], [[.028, .028], U(i, .68), U(i + 1, .68)], kind, true, I); this.f([A[i], B[i], B[m], A[m]], [U(i, .68), U(i, 1), U(i + 1, 1), U(i + 1, .68)], kind, true, I); }
  }
  rivets(a, b, n, nor, kind, r) { for (let i = 0; i < n; i++) this.rivet(V.add(a, V.mul(V.sub(b, a), n > 1 ? i / (n - 1) : 0.5)), nor, kind, r); }
  rivetRect(c, ux, uy, w, h, nor, kind, step = 0.2, r) {
    const nx = Math.max(2, Math.round(w / step) + 1), ny = Math.max(2, Math.round(h / step) + 1), P = (a, b) => V.add(c, V.add(V.mul(ux, a), V.mul(uy, b)));
    for (const s of [-1, 1]) { this.rivets(P(-w / 2, s * h / 2), P(w / 2, s * h / 2), nx, nor, kind, r); for (let j = 1; j < ny - 1; j++) this.rivet(P(s * w / 2, -h / 2 + h * j / (ny - 1)), nor, kind, r); }
  }
  /** Copy of another part's faces through fn(point); re-uses its UVs. `flip` for mirrored copies. */
  copy(src, fn, flip = false) {
    const first = !src.used; src.used = true; const b = this.pos.length; for (const p of src.pos) this.pos.push(fn(p));
    src.faces.forEach((f, i) => { const g = f.map(x => x + b), u = src.uv[i]; this.f(flip ? g.reverse() : g, flip ? [...u].reverse() : u, src.kind[i], src.smooth[i], { part: src, isl: src.isl[i], off: first ? 0 : 1 }); });
  }
}

/** Skyline packing of every island of every part into the unit square. Returns texture density (uv per metre). */
export function pack(parts, pad) {
  const R = []; parts.forEach(p => p.islands.forEach((s, i) => R.push({ p, i, w: s.w, h: s.h, d: s.d })));
  const attempt = S => {
    const it = R.map(r => { let w = r.w * S + pad, h = r.h * S + pad; const rot = h > w; return { r, w: rot ? h : w, h: rot ? w : h, rot }; }).sort((a, b) => b.h - a.h || b.w - a.w);
    let sky = [[0, 0, 1]]; // x, y, width
    for (const t of it) {
      let best = null;
      for (let i = 0; i < sky.length; i++) { const x = sky[i][0]; if (x + t.w > 1) break; let y = 0, left = t.w, j = i; while (left > 1e-9) { y = Math.max(y, sky[j][1]); left -= sky[j][2]; j++; } if (y + t.h <= 1 && (!best || y < best.y - 1e-9)) best = { x, y, i }; }
      if (!best) return null; t.x = best.x; t.y = best.y; const e = best.x + t.w, ns = [];
      for (const s of sky) { if (s[0] + s[2] <= best.x + 1e-12 || s[0] >= e - 1e-12) ns.push(s); else { if (s[0] < best.x) ns.push([s[0], s[1], best.x - s[0]]); if (s[0] + s[2] > e) ns.push([e, s[1], s[0] + s[2] - e]); } }
      ns.push([best.x, best.y + t.h, t.w]); ns.sort((a, b) => a[0] - b[0]); const m = []; for (const s of ns) { const q = m[m.length - 1]; if (q && Math.abs(q[1] - s[1]) < 1e-9) q[2] += s[2]; else m.push(s); } sky = m;
    } return it;
  };
  let lo = 0.0005, hi = 1, ok = null; for (let k = 0; k < 15; k++) { const m = Math.sqrt(lo * hi), r = attempt(m); if (r) { lo = m; ok = r; } else hi = m; }
  if (!ok) throw new Error('pack failed'); for (const t of ok) t.r.p.islands[t.r.i].at = { x: t.x + pad / 2, y: t.y + pad / 2, rot: t.rot, S: lo * t.r.d, h: t.r.h * lo };
  return lo;
}
export function cornerUVs(part) {
  const out = []; part.faces.forEach((f, i) => { let I = part.isl[i], P = part, off = 0; if (I.part) { P = I.part; off = I.off; I = I.isl; } else if (I.dup !== undefined) { I = I.dup; off = 1; }
    const a = P.islands[I].at; for (const [u, v] of part.uv[i]) { if (a.rot) out.push(a.x + a.h - v * a.S + off, a.y + u * a.S); else out.push(a.x + u * a.S + off, a.y + v * a.S); } });
  return out;
}

/** Unity culls back faces, so every closed solid must be consistently wound and face outwards. Solids are
 *  recorded per primitive (see `solid` below); returns how many were checked and which failed. */
export function insideOut(part) {
  const bad = []; const key = i => part.pos[i].map(v => Math.round(v * 1e4)).join();
  for (const [what, a, b] of part.solids) {
    let vol = 0; const o = part.pos[part.faces[a][0]], e = new Map();
    for (let f = a; f < b; f++) { const F = part.faces[f], p = V.sub(part.pos[F[0]], o); for (let i = 1; i + 1 < F.length; i++) vol += V.dot(p, V.cross(V.sub(part.pos[F[i]], o), V.sub(part.pos[F[i + 1]], o)));
      F.forEach((x, i) => { const p = key(x), q = key(F[(i + 1) % F.length]); if (p !== q) { const k = p < q ? p + '|' + q : q + '|' + p; e.set(k, (e.get(k) || 0) + (p < q ? 1 : -1)); } }); }
    const open = Array.from(e.values()).filter(x => x).length; if (open || vol <= 0) bad.push([what, a, open, vol > 0 ? 'out' : 'IN']);
  }
  return { solids: part.solids.length, bad: bad.length, first: bad.slice(0, 3) };
}
for (const fn of ['box', 'extrude', 'pipe', 'cyl']) { const raw = Part.prototype[fn]; Part.prototype[fn] = function (...a) { const n = this.faces.length; raw.apply(this, a); const closed = fn === 'cyl' ? (a[6] === undefined || a[6] === 3) : true; if (closed) this.solids.push([fn, n, this.faces.length]); }; }
