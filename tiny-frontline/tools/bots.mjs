// node tools/bots.mjs [realms] [seeds]  How often three kinds of player win each realm, with saved stars and scrolls carried over.
import { Sim } from '../src/core.js';
import { generateSector } from '../src/gen.js';
import { BOONS, RESEARCH, TOWERS, starsForLives } from '../src/data.js';
const REALMS = +process.argv[2] || 12, SEEDS = +process.argv[3] || 14;
const KIND = { casual: { slack: 90, every: 2.5, boon: false, early: false }, normal: { slack: 40, every: 1.2, boon: true, early: false }, good: { slack: 0, every: .5, boon: true, early: true } };
export function battle(L, research, k) {
  const s = new Sim(L, research); let t = 0, next = 0, asked = 0;
  const types = Object.keys(TOWERS).filter((x) => TOWERS[x].unlock <= L.sector);
  const count = (x) => s.towers.filter((q) => q && q.type === x).length;
  const air = L.waves.some((w) => /heli|jet/.test(w)), armour = L.waves.some((w) => /tank|apc|boss/.test(w));
  while (!s.over && t < 2400) {
    if (t >= next) {
      next = t + k.every;
      if (s.wave === 0 && s.towers.filter(Boolean).length >= 2) s.callWave();
      const have = s.towers.filter(Boolean).length;
      let want = 'rifle';
      if (count('artillery') < have * .3) want = 'artillery';
      if (types.includes('emp') && have >= 3 && count('emp') < have * .18) want = 'emp';
      if (types.includes('tank') && armour && have >= 3 && count('tank') < have * .3) want = 'tank';
      if (types.includes('sam') && air && have >= 4 && count('sam') < 2) want = 'sam';
      const pad = s.towers.findIndex((q) => !q);
      const ups = s.towers.map((q, i) => [i, q && s.upgradeCost(q)]).filter(([, c]) => c).sort((a, b) => a[1] - b[1])[0];
      if (have < 6 && pad >= 0) { if (s.gold >= s.towerCost(want) + (have > 1 ? k.slack : 0)) s.build(pad, want); }
      else if (ups && s.gold >= ups[1] + k.slack) s.upgrade(ups[0]);
      else if (pad >= 0 && s.gold >= s.towerCost(want) + 120) s.build(pad, want);
      if (s.spells.airstrike.cd <= 0) { const e = s.enemies.filter((q) => q.alive).sort((a, b) => b.progressRatio - a.progressRatio)[0]; if (e && s.enemies.length > 3) s.castAirstrike(e.x, e.y); }
      if (L.sector >= 5 && s.spells.empblast.cd <= 0 && s.enemies.some((e) => e.progressRatio > .75)) s.castEmpBlast();
      if (k.early && s.canCallWave() && s.countdown !== null && s.lives > s.maxLives * .8 && !s.enemies.length) s.callWave();
    }
    s.update(.04); t += .04;
    for (const e of s.events) if (e.type === 'waveClear' && e.wave % 2 === 1 && e.wave < s.totalWaves) {
      const o = s.offerBoons(); if (o.length) s.takeBoon(k.boon ? o.sort((a, b) => BOONS[b].rar - BOONS[a].rar)[0] : o[Math.floor(Math.random() * o.length)]);
    }
    s.events = [];
  }
  return { win: s.over === 'victory', min: t / 60, lives: s.lives, stars: s.over === 'victory' ? starsForLives(s.lives, s.maxLives) : 0, wave: s.wave, W: s.totalWaves };
}
function study(save) { // spend scrolls on the cheapest open study
  for (;;) {
    let spent = 0; for (const r of RESEARCH) for (let i = 0; i < (save[r.id] || 0); i++) spent += r.costs[i];
    const o = RESEARCH.filter((r) => (save[r.id] || 0) < r.costs.length && !(r.tower === 'sam')).map((r) => [r.id, r.costs[save[r.id] || 0]]).sort((a, b) => a[1] - b[1])[0];
    if (!o || spent + o[1] > save._pts) return; save[o[0]] = (save[o[0]] || 0) + 1;
  }
}
if (process.argv[1].endsWith('bots.mjs')) for (const [name, k] of Object.entries(KIND)) {
  const row = Array.from({ length: REALMS }, () => ({ w: 0, m: 0, l: 0, tries: 0 }));
  for (let sd = 1; sd <= SEEDS; sd++) {
    const save = { _pts: 0 };
    for (let n = 1; n <= REALMS; n++) { const L = generateSector(sd * 7919, n);
      const first = battle(L, save, k); let r = first, tries = 1; while (!r.win && tries < 4) { save._pts += .5; study(save); r = battle(L, save, k); tries++; }
      row[n - 1].w += first.win; row[n - 1].m += first.min; row[n - 1].l += first.lives; row[n - 1].tries += tries; save._pts += Math.max(1, r.stars) + .8; study(save); }
  }
  console.log(name.padEnd(7), 'first-try win %:', row.map((r) => String(Math.round(r.w / SEEDS * 100)).padStart(4)).join(''), '\n        minutes:        ', row.map((r) => (r.m / SEEDS).toFixed(1).padStart(4)).join(''), '\n        tries:          ', row.map((r) => (r.tries / SEEDS).toFixed(1).padStart(4)).join(''));
}
