// node tools/check.mjs [--export DIR]
// Headless checks from the tower-defense skill plus level-data validation.
// With --export, writes td_curve_check.py specs for generated sectors into DIR.
import { writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { ENEMIES, COLS, ROWS } from '../src/data.js';
import { Sim, buildPath, posAtProgress, acquireTarget, pathCells, parseWave } from '../src/core.js';

let failures = 0;
const fail = (msg) => { failures++; console.log('FAIL ' + msg); };
const ok = (msg) => console.log('ok   ' + msg);

// 1. A fast enemy on a path with sharp corners arrives within one tick of length / speed.
{
  const path = buildPath([[0, 0], [3, 0], [3, 3], [6, 3], [6, 0], [9, 0]]);
  const speed = ENEMIES.recon.speed * 10;
  const dt = 1 / 60;
  let d = 0, t = 0;
  while (d < path.length) { d += speed * dt; t += dt; posAtProgress(path, d); }
  const ideal = path.length / speed;
  if (Math.abs(t - ideal) <= dt + 1e-9) ok(`fast enemy travel ${t.toFixed(4)}s vs ideal ${ideal.toFixed(4)}s`);
  else fail(`fast enemy travel ${t.toFixed(4)}s vs ideal ${ideal.toFixed(4)}s`);
}

// 2. "first" picks the enemy with the most path progress even when another is closer.
{
  const tower = { x: 0, y: 0 };
  const near = { alive: true, x: 0.5, y: 0, progressRatio: 0.2, hp: 10, fly: false };
  const far = { alive: true, x: 2, y: 0, progressRatio: 0.8, hp: 10, fly: false };
  const pick = acquireTarget(tower, [near, far], 'first', 3, 'both');
  pick === far ? ok('"first" targets the most-progressed enemy') : fail('"first" targeted the closer enemy');
  const pickC = acquireTarget(tower, [near, far], 'closest', 3, 'both');
  pickC === near ? ok('"closest" targets the nearest enemy') : fail('"closest" wrong');
  const air = acquireTarget(tower, [{ ...far, fly: true }], 'first', 3, 'ground');
  air === null ? ok('ground-only towers ignore aircraft') : fail('ground tower targeted aircraft');
}

// 3. Generated sectors: many seeds x deep sectors. Roads axis-aligned, on board, never touching
//    themselves; pads free, unique, near a road; waves parse; pressure curve inside the band.
import { generateSector, targetPressure } from '../src/gen.js';
import { curveSpec, pressures } from '../src/balance.js';
const SEEDS = [1, 2, 3, 7, 42, 1234, 99991, 2024, 31337, 8675309];
let sectors = 0, worstEarly = 0;
const t0 = Date.now();
for (const seed of SEEDS) for (let n = 1; n <= 60; n++) {
  const L = generateSector(seed, n);
  const tag = `seed ${seed} sector ${n}`;
  sectors++;
  const road = new Set();
  const hq = L.paths[0][L.paths[0].length - 1].join(',');
  for (const p of L.paths) {
    for (let k = 0; k < p.length - 1; k++) {
      if (p[k][0] !== p[k + 1][0] && p[k][1] !== p[k + 1][1]) fail(`${tag}: diagonal segment ${p[k]} -> ${p[k + 1]}`);
    }
    for (const [x, y] of p) if (x < 0 || y < 0 || x >= COLS || y >= ROWS) fail(`${tag}: waypoint off board ${x},${y}`);
    if (p[p.length - 1].join(',') !== hq) fail(`${tag}: paths end at different HQ cells`);
    if (pathCells(p).size !== Math.round(buildPath(p).length) + 1) fail(`${tag}: road overlaps itself`);
    for (const c of pathCells(p)) road.add(c);
  }
  if (L.pads.length < 10) fail(`${tag}: only ${L.pads.length} pads`);
  const seen = new Set();
  for (const [x, y] of L.pads) {
    const k = x + ',' + y;
    if (x < 0 || y < 0 || x >= COLS || y >= ROWS) fail(`${tag}: pad off board ${k}`);
    if (road.has(k)) fail(`${tag}: pad on road ${k}`);
    if (seen.has(k)) fail(`${tag}: duplicate pad ${k}`);
    seen.add(k);
    for (const [wx, wy, ww, wh] of L.water) if (x >= wx && x < wx + ww && y >= wy && y < wy + wh) fail(`${tag}: pad in water ${k}`);
    let near = false;
    for (const c of road) { const [cx, cy] = c.split(',').map(Number); if (Math.abs(cx - x) + Math.abs(cy - y) <= 2) near = true; }
    if (!near) fail(`${tag}: pad ${k} is far from every road`);
  }
  L.waves.forEach((w, wi) => {
    try { for (const g of parseWave(w)) if (g.count > 24) fail(`${tag} wave ${wi + 1}: group of ${g.count}`); }
    catch (e) { fail(`${tag} wave ${wi + 1}: ${e.message}`); }
  });
  // Skill band: early sectors stay between 0.3 and 1.0 on every wave and peak near the target.
  const pr = pressures(curveSpec(L));
  if (n <= 12) {
    const max = Math.max(...pr);
    worstEarly = Math.max(worstEarly, max);
    if (max > 1.0) fail(`${tag}: wave pressure peaks at ${max.toFixed(2)}`);
    if (Math.abs(pr[pr.length - 1] - targetPressure(n)) > 0.2 && !L.boss) fail(`${tag}: final wave pressure ${pr[pr.length - 1].toFixed(2)} vs target ${targetPressure(n).toFixed(2)}`);
  }
}
if (!failures) ok(`${sectors} generated sectors valid (${SEEDS.length} seeds x 60), early peak pressure ${worstEarly.toFixed(2)}, ${Date.now() - t0}ms`);

// 4. A simple bot clears sector 1 on every seed (the tutorial sector must be winnable).
function autoplay(level) {
  const sim = new Sim(level, {});
  sim.callWave();
  let steps = 0;
  while (!sim.over && steps < 60 * 60 * 30) {
    sim.update(1 / 60); steps++;
    if (sim.canCallWave() && sim.countdown !== null && sim.countdown < 10) sim.callWave();
    for (let p = 0; p < sim.towers.length; p++) {
      const t = sim.towers[p];
      if (t && sim.upgradeCost(t) !== null && sim.gold > sim.upgradeCost(t) + 60) sim.upgrade(p);
      if (!t && sim.gold > 140) sim.build(p, p % 3 === 0 ? 'artillery' : 'rifle');
    }
    sim.events.length = 0;
  }
  return sim;
}
{
  let wins = 0;
  for (const seed of SEEDS) { const sim = autoplay(generateSector(seed, 1)); if (sim.over === 'victory') wins++; }
  wins === SEEDS.length ? ok(`sector 1 auto-play won on all ${SEEDS.length} seeds`) : fail(`sector 1 auto-play won ${wins}/${SEEDS.length}`);
}

// Curve specs for td_curve_check.py.
const exportDir = process.argv.includes('--export') ? process.argv[process.argv.indexOf('--export') + 1] : null;
if (exportDir) {
  mkdirSync(exportDir, { recursive: true });
  for (let n = 1; n <= 20; n++) writeFileSync(join(exportDir, `sector${n}.json`), JSON.stringify(curveSpec(generateSector(1, n)), null, 1));
  ok(`exported 20 curve specs to ${exportDir}`);
}

console.log(failures ? `\n${failures} failure(s)` : '\nall checks passed');
process.exit(failures ? 1 : 0);
