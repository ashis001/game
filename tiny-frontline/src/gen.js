// Endless sector generator: every sector gets its own roads, pads, water, landscape, mission
// mode and waves. Deterministic from (campaign seed, sector number), so a retry is the same map.
// Pure data, no three.js or DOM, so tools/check.mjs can validate thousands of sectors in Node.
import { COLS, ROWS, ENEMIES, TOWERS, SPELLS } from './data.js';
import { pathCells, buildPath } from './core.js';
import { curveSpec, pressures } from './balance.js';

// ---------------- seeded randomness ----------------
export function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
export const hash = (...xs) => {
  let h = 2166136261;
  for (const x of xs) { h ^= x >>> 0; h = Math.imul(h, 16777619); h ^= h >>> 13; }
  return h >>> 0;
};
const randInt = (r, a, b) => a + Math.floor(r() * (b - a + 1));
const pick = (r, arr) => arr[Math.floor(r() * arr.length)];
function shuffle(r, arr) { const a = arr.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; }
function weighted(r, entries) {
  const total = entries.reduce((s, [, w]) => s + w, 0);
  let x = r() * total;
  for (const [v, w] of entries) { x -= w; if (x <= 0) return v; }
  return entries[entries.length - 1][0];
}

// ---------------- content tables ----------------
export const BIOMES = {
  meadow:    { name: 'Green Vale', icon: '🌿' },
  desert:    { name: 'Sun Dunes',  icon: '🏜️' },
  snow:      { name: 'Frostlands', icon: '❄️' },
  autumn:    { name: 'Amber Wood', icon: '🍂' },
  wasteland: { name: 'Ashlands',  icon: '🌋' },
};
const BIOME_KEYS = Object.keys(BIOMES);

export const MODES = {
  standard:  { name: 'Raid',            icon: '⚔️', desc: 'A classic rebel assault on your castle.' },
  pincer:    { name: 'Pincer',          icon: '🔱', min: 3, roads: 2, desc: 'Two rebel columns attack from different camps.' },
  blitz:     { name: 'Blitz',           icon: '⚡', min: 2, speedMul: 1.2, bountyMul: 1.15, weights: { recon: 3, jet: 2 }, desc: 'Enemies move 20% faster but pay 15% more gold.' },
  armored:   { name: 'Siege Train',     icon: '🛡️', min: 3, gold: 80, weights: { tank: 3, apc: 3 }, desc: 'Rams and war wagons roll in. +80 starting gold.' },
  airraid:   { name: 'Sky Raid',        icon: '🐉', min: 4, weights: { heli: 4, jet: 3 }, desc: 'The sky fills with drakes and giant bats.' },
  swarm:     { name: 'Horde',           icon: '🪓', min: 2, spacingMul: 0.65, weights: { inf: 4, recon: 2, mech: 2 }, desc: 'Huge, tightly packed waves of raiders.' },
  night:     { name: 'Night Raid',      icon: '🌙', min: 2, night: true, bountyMul: 1.1, desc: 'Fight in the dark. Enemies pay 10% more gold.' },
  supply:    { name: 'Lean Harvest',    icon: '🌾', min: 3, goldMul: 0.75, bountyMul: 1.3, desc: 'Less starting gold, but every kill pays 30% more.' },
  longmarch: { name: 'Long March',      icon: '🥾', min: 2, legs: [5, 6], minGap: 2, extraWaves: 2, desc: 'A long winding road. Towers can cover two lanes at once.' },
  close:     { name: 'Close Quarters',  icon: '🎯', min: 3, legs: [1, 2], desc: 'A short road straight to the castle. Build fast!' },
};

// Sector in which each enemy first appears, threat points (relative size) and spawn spacing.
export const ENEMY_UNLOCK = { inf: 1, recon: 1, mech: 1, apc: 2, tank: 3, heli: 4, medic: 5, jet: 6 };
const POINTS = { inf: 1, mech: 2, recon: 1.4, apc: 4, medic: 3.5, tank: 7, heli: 3.5, jet: 2.4, boss: 30 };
const SPACING = { inf: 0.9, mech: 1.3, recon: 0.8, apc: 1.7, medic: 2.2, tank: 2.0, heli: 1.4, jet: 1.0, boss: 6 };

const ADJ = ['Oak', 'Raven', 'Stone', 'Wolf', 'Thorn', 'Ash', 'Elder', 'Frost', 'Gold', 'Red', 'Black', 'Iron', 'Silver', 'Storm', 'Briar', 'Hollow', 'Mill', 'Eagle', 'Kings', 'Dragon'];
const NOUN = ['ford', 'vale', 'moor', 'hold', 'wick', 'field', 'brook', 'haven', 'reach', 'crest', 'fall', 'gate', 'march', 'wood', 'barrow', 'helm', 'stead', 'watch', 'mere', 'dale'];

const HQ_X = COLS - 2;

// Waves grow with depth; the sizing pass below fits them to the pressure curve.
export function targetPressure(n) {
  return n <= 12 ? 0.62 + 0.029 * (n - 1) : Math.min(1.4, 0.94 + 0.015 * (n - 12));
}

// ---------------- roads ----------------
// A road runs left to right (or drops in from the top/bottom edge), turning at vertical "legs"
// spaced at least minGap columns apart, so it never touches itself.
function genRoad(r, { legs = [2, 4], minGap = 3, side = null, endRow = null } = {}) {
  for (let attempt = 0; attempt < 400; attempt++) {
    const s = side || pick(r, ['left', 'left', 'left', 'top', 'bottom']);
    const minX = s === 'left' ? 3 : 2, maxX = HQ_X - 3;
    const span = maxX - minX;
    const kMax = Math.floor(span / minGap) + 1;
    const k = Math.min(kMax, randInt(r, legs[0], legs[1]));
    // Spread k columns with at least minGap between them.
    let extra = span - minGap * (k - 1);
    const slots = new Array(k + 1).fill(0);
    while (extra-- > 0) slots[Math.floor(r() * slots.length)]++;
    const cols = [];
    let x = minX + slots[0];
    for (let i = 0; i < k; i++) { cols.push(x); x += minGap + slots[i + 1]; }

    let y = s === 'left' ? randInt(r, 1, ROWS - 2) : s === 'top' ? 0 : ROWS - 1;
    if (s === 'left' && endRow !== null && k === 1 && y === endRow) continue;
    const pts = s === 'left' ? [[0, y]] : [[cols[0], y]];
    let ok = true;
    for (let i = 0; i < k; i++) {
      const cx = cols[i];
      if (s === 'left' || i > 0) pts.push([cx, y]);
      let ny;
      if (endRow !== null && i === k - 1) ny = endRow;
      else {
        const options = [];
        for (let yy = 1; yy <= ROWS - 2; yy++) {
          if (Math.abs(yy - y) < 2) continue;
          if (endRow !== null && i === k - 2 && yy === endRow) continue;
          options.push(yy);
        }
        ny = pick(r, options);
      }
      if (ny === y) { ok = false; break; }
      pts.push([cx, ny]);
      y = ny;
    }
    if (!ok) continue;
    pts.push([HQ_X, y]);
    if (buildPath(pts).length < 20) continue;
    return { pts, side: s };
  }
  return null;
}

function roadCells(paths) {
  const set = new Set();
  for (const p of paths) for (const c of pathCells(p)) set.add(c);
  return set;
}

// ---------------- pads ----------------
function genPads(r, road, water, hq, gates, count) {
  const roadPts = [...road].map((k) => k.split(',').map(Number));
  const blocked = (x, y) => road.has(x + ',' + y) || water.has(x + ',' + y) || (Math.abs(x - hq[0]) <= 1 && Math.abs(y - hq[1]) <= 1)
    || gates.some(([gx, gy]) => Math.abs(gx - x) <= 1 && Math.abs(gy - y) <= 1);
  const cands = [];
  for (let x = 0; x < COLS; x++) for (let y = 0; y < ROWS; y++) {
    if (blocked(x, y)) continue;
    let near = false, cover = 0;
    for (const [rx, ry] of roadPts) {
      const d = Math.hypot(rx - x, ry - y);
      if (Math.max(Math.abs(rx - x), Math.abs(ry - y)) <= 1) near = true;
      if (d <= 2.6) cover++;
    }
    if (!near) continue;
    cands.push({ x, y, score: cover + r() * 3 });
  }
  cands.sort((a, b) => b.score - a.score);
  const pads = [];
  for (const c of cands) {
    if (pads.length >= count) break;
    if (pads.some(([px, py]) => Math.max(Math.abs(px - c.x), Math.abs(py - c.y)) <= 1)) continue;
    pads.push([c.x, c.y]);
  }
  return pads;
}

// ---------------- water ----------------
function genWater(r, paths, biome) {
  const rects = [];
  const n = biome === 'desert' ? randInt(r, 0, 1) : randInt(r, 0, 2);
  const waypoints = paths.flat();
  const hq = paths[0][paths[0].length - 1];
  const road = roadCells(paths);
  for (let i = 0; i < n; i++) {
    for (let a = 0; a < 40; a++) {
      const w = randInt(r, 2, 5), h = randInt(r, 2, 3);
      const x = randInt(r, 1, COLS - 2 - w), y = randInt(r, 0, ROWS - h);
      const inside = (px, py) => px >= x && px < x + w && py >= y && py < y + h;
      if (waypoints.some(([px, py]) => inside(px, py))) continue;
      if (Math.abs(hq[0] - x) < 3 + w && Math.abs(hq[1] - y) < 2 + h && inside(hq[0], hq[1])) continue;
      if (rects.some(([rx, ry, rw, rh]) => x < rx + rw + 1 && x + w + 1 > rx && y < ry + rh + 1 && y + h + 1 > ry)) continue;
      let bridge = 0;
      for (let xx = x; xx < x + w; xx++) for (let yy = y; yy < y + h; yy++) if (road.has(xx + ',' + yy)) bridge++;
      if (bridge > 3) continue;
      rects.push([x, y, w, h]);
      break;
    }
  }
  return rects;
}

// ---------------- waves ----------------
function genWaves(r, n, mode, W, boss) {
  const pool = Object.keys(ENEMY_UNLOCK).filter((t) => ENEMY_UNLOCK[t] <= n);
  const fresh = pool.filter((t) => ENEMY_UNLOCK[t] === n);
  const introAt = {};
  fresh.forEach((t, i) => { introAt[t] = n === 1 ? [0, 2, 4][i] ?? 4 : 1 + i * 2; });
  const waves = [];
  for (let w = 0; w < W; w++) {
    const avail = pool.filter((t) => introAt[t] === undefined || w >= introAt[t]);
    const groups = [];
    const progress = W > 1 ? w / (W - 1) : 1;
    const spacingK = (1 - 0.35 * progress) * (mode.spacingMul || 1);
    const points = 5 + 2.2 * w;
    const introType = Object.keys(introAt).find((t) => introAt[t] === w);
    let types;
    if (introType) types = [introType];
    else {
      const g = Math.min(avail.length, 1 + (w >= 2 ? 1 : 0) + (progress > 0.6 && r() < 0.5 ? 1 : 0));
      const entries = avail.map((t) => {
        let wt = 1;
        if (ENEMIES[t].fly && !(mode.weights && mode.weights[t])) wt = 0.55;
        if (ENEMY_UNLOCK[t] >= n - 2 && n > 1) wt *= 1.5;
        if (mode.weights && mode.weights[t]) wt *= mode.weights[t];
        if (t === 'inf' && n > 6) wt *= 0.6;
        return [t, wt];
      });
      types = [];
      while (types.length < g) {
        const t = weighted(r, entries.filter(([tt]) => !types.includes(tt)));
        types.push(t);
      }
    }
    if (boss && w === W - 1) {
      const bossCount = n >= 40 ? 3 : n >= 20 ? 2 : 1;
      groups.push({ type: 'boss', base: bossCount, spacing: SPACING.boss, delay: 0, fixed: true });
    }
    types.forEach((t, i) => {
      groups.push({
        type: t,
        base: Math.max(1, points / types.length / POINTS[t]),
        spacing: Math.max(0.35, Math.round(SPACING[t] * spacingK * 100) / 100),
        delay: groups.length ? Math.round((1.2 + r() * 2) * 10) / 10 : 0,
        fixed: false,
      });
    });
    waves.push(groups);
  }
  return waves;
}

// Size factor f scales unit counts; past MAX_GROUP (or below one unit) it scales health instead,
// so deep sectors get fewer, tougher enemies rather than hundreds of sprites.
const MAX_GROUP = 24;
const waveText = (groups, f) => groups.map((g) => {
  let count, hp = 1;
  if (g.fixed) { count = g.base; hp = Math.min(3, Math.max(0.3, f)); }
  else {
    const want = g.base * f;
    if (want > MAX_GROUP) { count = MAX_GROUP; hp = want / MAX_GROUP; }
    else if (want < 1) { count = 1; hp = Math.max(0.4, want); }
    else { count = Math.round(want); hp = want / count; } // fine-tune between whole units
  }
  hp = Math.round(hp * 100) / 100;
  return `${g.type}*${count}@${g.spacing}${hp !== 1 ? '^' + hp : ''}${g.delay ? '~' + g.delay : ''}`;
}).join(', ');

// Fit each wave's size, in order, to a rising pressure target with periodic breathers.
function sizeWaves(level, groupsList, n) {
  const T = targetPressure(n);
  const W = groupsList.length;
  level.waves = [];
  for (let w = 0; w < W; w++) {
    let target = w === 0 ? 0.55 : 0.62 + (T - 0.62) * (w / (W - 1));
    if (w % 4 === 3 && w !== W - 1) target -= 0.08;
    let lo = 0.05, hi = 40;
    for (let it = 0; it < 20; it++) {
      const mid = (lo + hi) / 2;
      level.waves[w] = waveText(groupsList[w], mid);
      const p = pressures(curveSpec(level, w + 1))[w];
      if (p > target) hi = mid; else lo = mid;
    }
    level.waves[w] = waveText(groupsList[w], lo);
  }
}

// ---------------- the sector ----------------
function biomeFor(seed, n) {
  if (n === 1) return 'meadow';
  const cycle = Math.floor((n - 1) / 5);
  const order = shuffle(rng(hash(seed, cycle, 77)), BIOME_KEYS);
  if (cycle > 0) {
    const prev = shuffle(rng(hash(seed, cycle - 1, 77)), BIOME_KEYS);
    if (order[0] === prev[prev.length - 1]) [order[0], order[1]] = [order[1], order[0]];
  }
  return order[(n - 1) % 5];
}

function modeFor(seed, n) {
  if (n === 1) return 'standard';
  const r = rng(hash(seed, n, 31));
  const prev = n > 2 ? modeFor(seed, n - 1) : 'standard';
  const entries = Object.entries(MODES).filter(([k, m]) => (m.min || 1) <= n && k !== prev).map(([k]) => [k, k === 'standard' ? 1.4 : 1]);
  return weighted(r, entries);
}

export function generateSector(seed, n) {
  const r = rng(hash(seed, n, 1));
  const biome = biomeFor(seed, n);
  const modeKey = modeFor(seed, n);
  const mode = MODES[modeKey];
  const boss = n % 5 === 0;

  // Roads
  let paths = null;
  for (let tries = 0; tries < 60 && !paths; tries++) {
    const legs = mode.legs || (n === 1 ? [3, 3] : [2, 4]);
    const main = genRoad(r, { legs, minGap: mode.minGap || 3, side: n === 1 || mode.roads === 2 ? 'left' : null });
    if (!main) continue;
    if (mode.roads === 2) {
      const endRow = main.pts[main.pts.length - 1][1];
      const mainCells = roadCells([main.pts]);
      let second = null;
      for (let a = 0; a < 80 && !second; a++) {
        const cand = genRoad(r, { legs: [1, 3], side: r() < 0.5 ? 'top' : 'bottom', endRow });
        if (!cand) continue;
        let touching = 0;
        for (const c of pathCells(cand.pts)) {
          if (mainCells.has(c)) continue;
          const [x, y] = c.split(',').map(Number);
          if ([[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => mainCells.has((x + dx) + ',' + (y + dy)))) touching++;
        }
        if (touching <= 4) second = cand;
      }
      if (!second) continue;
      paths = [main.pts, second.pts];
    } else paths = [main.pts];
  }

  if (!paths) paths = [[[0, 2], [5, 2], [5, 8], [11, 8], [11, 3], [HQ_X, 3]]];
  const water = genWater(r, paths, biome);
  const waterSet = new Set();
  for (const [wx, wy, ww, wh] of water) for (let x = wx; x < wx + ww; x++) for (let y = wy; y < wy + wh; y++) waterSet.add(x + ',' + y);
  const road = roadCells(paths);
  const hq = paths[0][paths[0].length - 1];
  const padCount = modeKey === 'close' ? 12 : modeKey === 'longmarch' ? 16 : randInt(r, 13, 15);
  const pads = genPads(r, road, waterSet, hq, paths.map((p) => p[0]), padCount);

  const W = Math.min(15, 7 + Math.floor((n + 1) / 2)) + (mode.extraWaves || 0);
  const level = {
    sector: n,
    seed,
    name: 'Siege of ' + pick(r, ADJ) + pick(r, NOUN),
    biome, mode: modeKey, boss, night: !!mode.night,
    startGold: Math.round((n === 1 ? 260 : 230 + 12 * Math.min(n - 1, 12)) * (mode.goldMul || 1) + (mode.gold || 0)),
    hpMul: 2.1,
    growth: 1.08,
    speedMul: mode.speedMul || 1,
    bountyMul: mode.bountyMul || 1,
    intro: Object.keys(ENEMY_UNLOCK).filter((t) => ENEMY_UNLOCK[t] === n).concat(boss && n === 5 ? ['boss'] : []),
    newTowers: Object.keys(TOWERS).filter((t) => n > 1 && TOWERS[t].unlock === n),
    newSpells: Object.keys(SPELLS).filter((s) => n > 1 && SPELLS[s].unlock === n),
    paths, pads, water,
    decorSeed: hash(seed, n, 5) % 100000,
    waves: [],
  };
  level.desc = mode.desc + (boss ? ' A Stone Golem leads the final wave!' : '');
  sizeWaves(level, genWaves(r, n, mode, W, boss), n);
  return level;
}
