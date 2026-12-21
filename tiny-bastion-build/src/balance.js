// Pressure model from the tower-defense skill (td_curve_check.py), used at runtime by the
// sector generator to size every wave, and by tools/check.mjs to verify the curve.
import { ENEMIES } from './data.js';
import { buildPath, parseWave } from './core.js';

// Research a player is expected to own when they reach sector n (about 2.5 stars per sector).
export function expectedResearch(n) {
  const stars = Math.min(30, Math.round((n - 1) * 2.5));
  return {
    dmgMul: 1 + Math.min(0.3, stars * 0.02),
    gold: stars >= 14 ? 100 : stars >= 7 ? 50 : 0,
    costMul: stars >= 22 ? 0.92 : 1,
  };
}

export function curveSpec(level, waveCount = level.waves.length) {
  const r = expectedResearch(level.sector || 1);
  const pathLen = Math.min(...level.paths.map((p) => buildPath(p).length));
  const speedMul = level.speedMul || 1, bountyMul = level.bountyMul || 1;
  const waves = level.waves.slice(0, waveCount).map((w, wi) => ({
    groups: parseWave(w).map((g) => ({
      hp: ENEMIES[g.type].hp * level.hpMul * Math.pow(level.growth, wi) * g.hp,
      count: g.count, speed: ENEMIES[g.type].speed * speedMul, spacing: g.spacing,
      bounty: ENEMIES[g.type].bounty * bountyMul, armor: ENEMIES[g.type].armor / 2,
    })),
    clear_bonus: 15 + 4 * (wi + 1),
  }));
  return {
    start_gold: level.startGold + r.gold,
    tower: { cost: Math.round(100 * r.costMul), dps: Math.round(26 * r.dmgMul * 10) / 10 },
    // Towers only cover so much road: past ~24 cells a longer road no longer means a longer kill zone.
    kill_zone: Math.round(Math.min(pathLen, 24) * 0.6 * 10) / 10,
    efficiency: 0.6,
    waves,
  };
}

// Same maths as td_curve_check.py (analyse + required_dps): pressure per wave.
export function pressures(spec) {
  let gold = spec.start_gold, towers = 0;
  const out = [];
  for (const wave of spec.waves) {
    const bought = Math.floor(gold / spec.tower.cost);
    towers += bought; gold -= bought * spec.tower.cost;
    const owned = towers * spec.tower.dps * spec.efficiency;
    let total = 0, spawn = 0, burst = 0, lastCross = 0;
    for (const g of wave.groups) {
      const ehp = g.hp / (1 - g.armor);
      const cross = spec.kill_zone / g.speed;
      total += ehp * g.count; spawn += g.spacing * g.count;
      burst = Math.max(burst, ehp / cross); lastCross = cross;
    }
    spawn -= wave.groups[wave.groups.length - 1].spacing;
    const need = Math.max(total / (Math.max(spawn, 0) + lastCross), burst);
    const p = owned ? need / owned : Infinity;
    out.push(p);
    const killed = p <= 1 ? 1 : 1 / p;
    gold += killed * wave.groups.reduce((s, g) => s + g.bounty * g.count, 0) + (p <= 1 ? wave.clear_bonus : 0);
  }
  return out;
}
