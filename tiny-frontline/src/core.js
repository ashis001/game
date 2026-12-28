// Pure simulation: plain objects only, no three.js and no DOM, so it can be tested in Node.
import {
  TOWERS, ENEMIES, SPELLS, RESEARCH, START_LIVES, SELL_REFUND,
  WAVE_COUNTDOWN, EARLY_CALL_GOLD_PER_SEC, BOONS, BOON_ORDER, RARITY, PERFECT_GOLD,
} from './data.js';

export function parseWave(text) {
  return text.split(',').map((raw) => {
    const s = raw.trim();
    // type*count@spacing[^hpScale][~delay][:path]
    const m = s.match(/^(\w+)\*(\d+)@([\d.]+)(?:\^([\d.]+))?(?:~([\d.]+))?(?::(\d+))?$/);
    if (!m) throw new Error('Bad wave group: ' + s);
    const type = m[1];
    if (!ENEMIES[type]) throw new Error('Unknown enemy: ' + type);
    return {
      type, count: +m[2], spacing: +m[3],
      hp: m[4] ? +m[4] : 1,
      delay: m[5] ? +m[5] : 0,
      path: m[6] !== undefined ? +m[6] : null,
    };
  });
}

export function buildPath(points) {
  const pts = points.map(([x, y]) => ({ x, y }));
  const segLen = [];
  let length = 0;
  for (let i = 0; i < pts.length - 1; i++) {
    const l = Math.hypot(pts[i + 1].x - pts[i].x, pts[i + 1].y - pts[i].y);
    segLen.push(l);
    length += l;
  }
  return { pts, segLen, length };
}

// Position along a path by distance travelled; carrying distance through corners is exact.
export function posAtProgress(path, d) {
  if (d <= 0) {
    const a = path.pts[0], b = path.pts[1];
    const l = path.segLen[0] || 1;
    return { x: a.x, y: a.y, dx: (b.x - a.x) / l, dy: (b.y - a.y) / l };
  }
  let rem = d;
  for (let i = 0; i < path.segLen.length; i++) {
    const l = path.segLen[i];
    const a = path.pts[i], b = path.pts[i + 1];
    if (rem <= l || i === path.segLen.length - 1) {
      const t = Math.min(rem / l, 1);
      return { x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t, dx: (b.x - a.x) / l, dy: (b.y - a.y) / l };
    }
    rem -= l;
  }
  const last = path.pts[path.pts.length - 1];
  return { x: last.x, y: last.y, dx: 1, dy: 0 };
}

// Every grid cell a road passes through, as "c,r" keys.
export function pathCells(points) {
  const cells = new Set();
  for (let i = 0; i < points.length - 1; i++) {
    const [x0, y0] = points[i], [x1, y1] = points[i + 1];
    const sx = Math.sign(x1 - x0), sy = Math.sign(y1 - y0);
    let x = x0, y = y0;
    cells.add(x + ',' + y);
    while (x !== x1 || y !== y1) {
      x += sx; y += sy;
      cells.add(x + ',' + y);
    }
  }
  return cells;
}

export function acquireTarget(tower, enemies, mode, range, targets) {
  let best = null, bestScore = -Infinity;
  for (const e of enemies) {
    if (!e.alive) continue;
    if (targets === 'ground' && e.fly) continue;
    if (targets === 'air' && !e.fly) continue;
    const dist = Math.hypot(e.x - tower.x, e.y - tower.y);
    if (dist > range) continue;
    let score;
    if (mode === 'last') score = -e.progressRatio;
    else if (mode === 'strongest') score = e.hp;
    else if (mode === 'closest') score = -dist;
    else score = e.progressRatio; // 'first': most path progress, so leaks get stopped
    if (score > bestScore) { bestScore = score; best = e; }
  }
  return best;
}

export function researchMods(research) {
  const rank = (id) => research[id] || 0;
  const dmg = {};
  for (const r of RESEARCH) if (r.tower) dmg[r.tower] = 1 + rank(r.id) * r.dmgPer;
  return {
    dmg,
    startGold: rank('gold') * 50,
    lives: rank('lives') * 5,
    airCooldown: Math.pow(0.75, rank('air')),
    airDmg: 1 + 0.25 * rank('air'),
    costMul: 1 - 0.08 * rank('logistics'),
    empSlowTime: 1 + rank('emp') * 0.15,
    // changed only by blessings, for one battle
    rate: 1, range: 1, bounty: 1, crit: 0, multi: 0, burn: 0, freeze: 0, castle: 0, meteorR: 1,
  };
}

export function waveSpawnList(level, waveIdx, paths) {
  const groups = parseWave(level.waves[waveIdx]);
  const list = [];
  let t = 0, rr = 0;
  for (const g of groups) {
    t += g.delay;
    for (let i = 0; i < g.count; i++) {
      const p = g.path !== null ? Math.min(g.path, paths - 1) : (rr++ % paths);
      list.push({ t, type: g.type, path: p, hp: g.hp });
      t += g.spacing;
    }
  }
  return list;
}

export class Sim {
  constructor(level, research = {}) {
    this.level = level;
    this.mods = researchMods(research);
    this.paths = this.level.paths.map(buildPath);
    this.airPaths = this.level.paths.map((p) => buildPath([p[0], p[p.length - 1]]));
    this.gold = this.level.startGold + this.mods.startGold;
    this.maxLives = START_LIVES + this.mods.lives;
    this.lives = this.maxLives;
    this.wave = 0;             // waves started so far
    this.totalWaves = this.level.waves.length;
    this.countdown = null;     // null = waiting for the player to start wave 1
    this.queue = [];
    this.waveClock = 0;
    this.remaining = {};       // waveId -> unresolved enemies
    this.enemies = [];
    this.towers = new Array(this.level.pads.length).fill(null);
    this.projectiles = [];
    this.events = [];
    this.time = 0;
    this.nextId = 1;
    this.over = null;          // 'victory' | 'defeat'
    this.spells = {
      airstrike: { cd: 0, max: SPELLS.airstrike.cooldown * this.mods.airCooldown },
      empblast: { cd: 0, max: SPELLS.empblast.cooldown },
    };
    this.pendingStrikes = [];
    this.stats = { kills: 0, leaks: 0, built: 0, goldEarned: 0, upgrades: 0, early: 0, meteors: 0, perfect: 0 };
    this.boons = {};           // blessing id -> times taken
    this.leaked = {};          // waveId -> true when something got through
    this.streak = 0;           // perfect waves in a row
    this.castleCd = 0;
  }

  emit(type, data = {}) { this.events.push({ type, ...data }); }

  towerCost(type) { return Math.round(TOWERS[type].cost * this.mods.costMul); }
  upgradeCost(t) {
    const lv = TOWERS[t.type].levels[t.level];
    return lv.upgrade ? Math.round(lv.upgrade * this.mods.costMul) : null;
  }
  sellValue(t) { return Math.floor(t.spent * SELL_REFUND); }

  rangeOf(t) { return TOWERS[t.type].levels[t.level].range * this.mods.range; }

  // Three different blessings the player can still use.
  offerBoons(rand = Math.random) {
    const pool = BOON_ORDER.filter((id) => {
      const b = BOONS[id];
      if ((this.boons[id] || 0) >= b.max) return false;
      if (b.tower && (TOWERS[b.tower].unlock > (this.level.sector || 1) || (b.rar === 0 && !this.towers.some((t) => t && t.type === b.tower)))) return false;
      if (b.lives && this.lives >= this.maxLives) return false;
      if (b.free && !this.towers.some((t) => t && t.level < 2)) return false;
      return true;
    });
    const out = [];
    while (out.length < 3 && pool.length) {
      const total = pool.reduce((s, id) => s + RARITY[BOONS[id].rar].w, 0);
      let x = rand() * total, k = 0;
      while (k < pool.length - 1 && (x -= RARITY[BOONS[pool[k]].rar].w) > 0) k++;
      out.push(pool.splice(k, 1)[0]);
    }
    return out;
  }
  boonGold() { return 70 + 15 * this.wave; }

  takeBoon(id) {
    const b = BOONS[id], m = this.mods;
    this.boons[id] = (this.boons[id] || 0) + 1;
    if (b.dmg) m.dmg[b.dmg[0]] = (m.dmg[b.dmg[0]] || 1) + b.dmg[1];
    if (b.add) m[b.add[0]] += b.add[1];
    if (b.cost) m.costMul *= b.cost;
    if (b.gold) this.gold += this.boonGold();
    if (b.lives) this.lives = Math.min(this.maxLives, this.lives + b.lives);
    if (b.meteor) { m.meteorR += 0.25; this.spells.airstrike.max *= 0.65; this.spells.airstrike.cd *= 0.65; }
    if (b.free) {
      const ts = this.towers.filter((t) => t && t.level < 2).sort((p, q) => q.spent - p.spent).slice(0, b.free);
      for (const t of ts) { t.level++; this.emit('upgrade', { tower: t, free: true }); }
    }
    this.emit('boon', { id });
  }

  build(padIdx, type) {
    if (this.towers[padIdx] || this.over) return false;
    const cost = this.towerCost(type);
    if (this.gold < cost) return false;
    const [x, y] = this.level.pads[padIdx];
    this.gold -= cost;
    const t = { id: this.nextId++, pad: padIdx, type, level: 0, x, y, cd: 0.3, mode: 'first', spent: cost, facing: 0, shots: 0 };
    this.towers[padIdx] = t;
    this.stats.built++;
    this.emit('build', { tower: t });
    return true;
  }

  upgrade(padIdx) {
    const t = this.towers[padIdx];
    if (!t) return false;
    const cost = this.upgradeCost(t);
    if (cost === null || this.gold < cost) return false;
    this.gold -= cost;
    t.spent += cost;
    t.level++;
    this.stats.upgrades++;
    this.emit('upgrade', { tower: t });
    return true;
  }

  sell(padIdx) {
    const t = this.towers[padIdx];
    if (!t) return false;
    this.gold += this.sellValue(t);
    this.towers[padIdx] = null;
    this.emit('sell', { tower: t });
    return true;
  }

  cycleMode(padIdx) {
    const t = this.towers[padIdx];
    if (!t) return;
    const modes = ['first', 'last', 'strongest', 'closest'];
    t.mode = modes[(modes.indexOf(t.mode) + 1) % modes.length];
  }

  canCallWave() { return !this.over && this.wave < this.totalWaves && (this.countdown !== null || this.wave === 0) && this.queue.length === 0; }

  callWave() {
    if (!this.canCallWave()) return 0;
    let bonus = 0;
    if (this.countdown !== null && this.wave > 0) {
      bonus = Math.ceil(this.countdown) * EARLY_CALL_GOLD_PER_SEC;
      this.gold += bonus;
      this.stats.early++;
    }
    this.startWave();
    return bonus;
  }

  startWave() {
    const id = this.wave;
    const list = waveSpawnList(this.level, id, this.paths.length);
    this.queue = list.map((s) => ({ ...s, wave: id }));
    this.remaining[id] = list.length;
    this.waveClock = 0;
    this.countdown = null;
    this.wave++;
    this.emit('waveStart', { wave: this.wave, boss: list.some((s) => ENEMIES[s.type].boss) });
  }

  nextWavePreview() {
    if (this.wave >= this.totalWaves) return null;
    const groups = parseWave(this.level.waves[this.wave]);
    const counts = {};
    for (const g of groups) counts[g.type] = (counts[g.type] || 0) + g.count;
    return counts;
  }

  enemyHp(type, wave) {
    return ENEMIES[type].hp * this.level.hpMul * Math.pow(this.level.growth, wave);
  }

  spawnEnemy(type, pathIdx, wave, d = 0, hpScale = 1) {
    const def = ENEMIES[type];
    const path = def.fly ? this.airPaths[pathIdx] : this.paths[pathIdx];
    const hp = this.enemyHp(type, wave) * hpScale;
    const p = posAtProgress(path, d);
    const e = {
      id: this.nextId++, type, def, wave, pathIdx, path, fly: !!def.fly,
      d, x: p.x, y: p.y, dx: p.dx, dy: p.dy, progressRatio: d / path.length,
      hp, maxHp: hp, armor: def.armor, speed: def.speed * (this.level.speedMul || 1),
      slowT: 0, slowAmt: 0, stunT: 0, hitT: 0, alive: true, age: 0,
    };
    this.enemies.push(e);
    this.emit('spawn', { enemy: e });
    return e;
  }

  damage(e, amount, dmgType) {
    if (!e.alive) return;
    if (this.mods.crit && dmgType !== 'burn' && Math.random() < this.mods.crit) { amount *= 3; this.emit('crit', { enemy: e }); }
    const dealt = dmgType === 'phys' ? amount * (1 - e.armor) : amount;
    e.hp -= dealt;
    e.hitT = 0.09;
    if (e.hp <= 0) this.kill(e);
  }

  kill(e) {
    e.alive = false;
    const bounty = Math.round(e.def.bounty * (this.level.bountyMul || 1) * this.mods.bounty);
    this.gold += bounty;
    this.stats.kills++;
    this.stats.goldEarned += bounty;
    this.emit('kill', { enemy: e, bounty });
    const sod = e.def.spawnOnDeath;
    if (sod) {
      for (let i = 0; i < sod.count; i++) {
        this.remaining[e.wave] = (this.remaining[e.wave] || 0) + 1;
        this.spawnEnemy(sod.type, e.pathIdx, e.wave, Math.max(0, e.d - i * 0.22), 0.6);
      }
    }
    this.resolve(e);
  }

  leak(e) {
    e.alive = false;
    this.lives = Math.max(0, this.lives - e.def.lives);
    this.stats.leaks++;
    this.leaked[e.wave] = true;
    this.emit('leak', { enemy: e, lives: e.def.lives });
    this.resolve(e);
    if (this.lives <= 0 && !this.over) {
      this.over = 'defeat';
      this.emit('defeat');
    }
  }

  resolve(e) {
    this.remaining[e.wave]--;
    if (this.remaining[e.wave] === 0 && this.lives > 0) {
      const bonus = 15 + 4 * (e.wave + 1);
      this.gold += bonus;
      let perfect = 0;
      if (!this.leaked[e.wave]) { this.streak++; this.stats.perfect++; perfect = PERFECT_GOLD + 4 * Math.min(5, this.streak - 1); this.gold += perfect; }
      else this.streak = 0;
      this.emit('waveClear', { wave: e.wave + 1, bonus, perfect, streak: this.streak });
    }
  }

  castAirstrike(x, y) {
    const s = this.spells.airstrike;
    if (s.cd > 0 || this.over) return false;
    s.cd = s.max;
    this.stats.meteors++;
    this.pendingStrikes.push({ x, y, t: 0.9 });
    this.emit('airstrike', { x, y });
    return true;
  }

  castEmpBlast() {
    const s = this.spells.empblast;
    if (s.cd > 0 || this.over) return false;
    s.cd = s.max;
    for (const e of this.enemies) if (e.alive) e.stunT = Math.max(e.stunT, SPELLS.empblast.stun);
    this.emit('empblast');
    return true;
  }

  update(dt) {
    if (this.over) return;
    this.time += dt;
    for (const k in this.spells) this.spells[k].cd = Math.max(0, this.spells[k].cd - dt);

    // Spawning, timed on the game clock (fast-forward multiplies dt, not frames).
    if (this.queue.length) {
      this.waveClock += dt;
      while (this.queue.length && this.queue[0].t <= this.waveClock) {
        const s = this.queue.shift();
        this.spawnEnemy(s.type, s.path, s.wave, 0, s.hp || 1);
      }
      if (!this.queue.length && this.wave < this.totalWaves) this.countdown = WAVE_COUNTDOWN;
    } else if (this.countdown !== null) {
      this.countdown -= dt;
      if (this.countdown <= 0) this.startWave();
    }

    // Enemies
    for (const e of this.enemies) {
      if (!e.alive) continue;
      e.age += dt;
      e.hitT = Math.max(0, e.hitT - dt);
      if (e.def.heal) {
        const h = e.def.heal;
        for (const o of this.enemies) {
          if (o === e || !o.alive || o.fly) continue;
          if (Math.hypot(o.x - e.x, o.y - e.y) <= h.radius) o.hp = Math.min(o.maxHp, o.hp + o.maxHp * h.perSec * dt);
        }
      }
      if (e.burnT > 0) { e.burnT -= dt; this.damage(e, e.burnDps * dt, 'burn'); if (!e.alive) continue; }
      if (e.stunT > 0) { e.stunT -= dt; continue; }
      let speed = e.speed;
      if (e.slowT > 0) { e.slowT -= dt; speed *= 1 - e.slowAmt; }
      e.d += speed * dt;
      if (e.d >= e.path.length) { this.leak(e); continue; }
      const p = posAtProgress(e.path, e.d);
      e.x = p.x; e.y = p.y; e.dx = p.dx; e.dy = p.dy;
      e.progressRatio = e.d / e.path.length;
    }

    // Towers
    for (const t of this.towers) {
      if (!t) continue;
      const def = TOWERS[t.type];
      const lv = def.levels[t.level], range = lv.range * this.mods.range, rate = lv.rate * this.mods.rate;
      t.cd -= dt;
      if (t.cd > 0) continue;
      const dmgMul = this.mods.dmg[t.type] || 1;
      if (def.proj === 'pulse') {
        let hitAny = false;
        for (const e of this.enemies) {
          if (!e.alive || Math.hypot(e.x - t.x, e.y - t.y) > range) continue;
          hitAny = true;
          e.slowAmt = e.slowT > 0 ? Math.max(e.slowAmt, lv.slow) : lv.slow;
          e.slowT = Math.max(e.slowT, lv.slowTime * this.mods.empSlowTime);
          if (this.mods.freeze && !e.def.boss && Math.random() < this.mods.freeze) e.stunT = Math.max(e.stunT, 1.1);
          this.damage(e, lv.dmg * dmgMul, def.dmgType);
        }
        if (hitAny) { t.cd = 1 / rate; this.emit('pulse', { tower: t, range }); }
        else t.cd = 0;
        continue;
      }
      const target = acquireTarget(t, this.enemies, t.mode, range, def.targets);
      if (!target) { t.cd = 0; continue; }
      t.cd = 1 / rate;
      t.facing = Math.atan2(target.y - t.y, target.x - t.x);
      t.shots++;
      const dmg = lv.dmg * dmgMul;
      if (def.proj === 'bullet') {
        this.emit('shot', { tower: t, target });
        this.damage(target, dmg, def.dmgType);
        if (this.mods.multi) {
          let left = this.mods.multi;
          for (const o of this.enemies) {
            if (!left) break;
            if (o === target || !o.alive || Math.hypot(o.x - t.x, o.y - t.y) > range) continue;
            left--;
            this.emit('shot', { tower: t, target: o });
            this.damage(o, dmg, def.dmgType);
          }
        }
      } else if (def.proj === 'shell') {
        const flight = 0.9;
        const lead = posAtProgress(target.path, target.d + target.speed * (target.slowT > 0 ? 1 - target.slowAmt : 1) * flight);
        this.projectiles.push({ kind: 'shell', sx: t.x, sy: t.y, x: t.x, y: t.y, tx: lead.x, ty: lead.y, t: 0, dur: flight, dmg, splash: lv.splash, dmgType: def.dmgType, h: 0 });
        this.emit('fire', { tower: t });
      } else if (def.proj === 'apshell') {
        this.projectiles.push({ kind: 'apshell', x: t.x, y: t.y, target, speed: 9, dmg, dmgType: def.dmgType });
        this.emit('fire', { tower: t });
      } else if (def.proj === 'missile') {
        const n = lv.missiles || 1;
        for (let i = 0; i < n; i++) {
          this.projectiles.push({ kind: 'missile', x: t.x, y: t.y, h: 0.6, target, speed: 5.5, dmg, dmgType: def.dmgType, wobble: (i - (n - 1) / 2) * 0.9, age: 0 });
        }
        this.emit('fire', { tower: t });
      }
    }

    // Castle Guard blessing: the keep defends itself.
    if (this.mods.castle) {
      this.castleCd -= dt;
      if (this.castleCd <= 0) {
        const p = this.paths[0].pts, hq = p[p.length - 1];
        const tgt = acquireTarget(hq, this.enemies, 'first', 3.6, 'both');
        if (tgt) {
          this.castleCd = 0.55;
          this.emit('castleShot', { target: tgt });
          this.damage(tgt, 18 * this.mods.castle * Math.pow(this.level.growth, this.wave), 'magic');
        }
      }
    }

    // Projectiles
    for (const p of this.projectiles) {
      if (p.done) continue;
      if (p.kind === 'shell') {
        p.t += dt;
        const k = Math.min(p.t / p.dur, 1);
        p.x = p.sx + (p.tx - p.sx) * k;
        p.y = p.sy + (p.ty - p.sy) * k;
        p.h = Math.sin(k * Math.PI) * 1.8;
        if (k >= 1) {
          p.done = true;
          for (const e of this.enemies) {
            if (!e.alive || e.fly) continue;
            const dist = Math.hypot(e.x - p.x, e.y - p.y);
            if (dist > p.splash) continue;
            if (this.mods.burn) { e.burnT = 3; e.burnDps = Math.max(e.burnDps || 0, p.dmg * this.mods.burn / 3); }
            this.damage(e, p.dmg * (1 - 0.5 * dist / p.splash), p.dmgType);
          }
          this.emit('explode', { x: p.x, y: p.y, size: p.splash });
        }
      } else {
        const tgt = p.target;
        if (!tgt.alive) {
          if (p.kind === 'missile') {
            const alt = this.enemies.find((e) => e.alive && e.fly && Math.hypot(e.x - p.x, e.y - p.y) < 3);
            if (alt) p.target = alt; else { p.done = true; this.emit('fizzle', { x: p.x, y: p.y }); }
          } else p.done = true;
          continue;
        }
        if (p.kind === 'missile') p.age += dt;
        const dx = tgt.x - p.x, dy = tgt.y - p.y;
        const dist = Math.hypot(dx, dy);
        const step = p.speed * dt;
        if (dist <= step + 0.05) {
          p.done = true;
          this.damage(tgt, p.dmg, p.dmgType);
          this.emit(p.kind === 'missile' ? 'missileHit' : 'apHit', { x: tgt.x, y: tgt.y, fly: tgt.fly });
        } else {
          let nx = dx / dist, ny = dy / dist;
          if (p.kind === 'missile' && p.age < 0.35) { // curve out sideways first
            const w = p.wobble * (0.35 - p.age) * 3;
            nx += -ny * w; ny += nx * w;
            const n = Math.hypot(nx, ny); nx /= n; ny /= n;
          }
          p.x += nx * step; p.y += ny * step;
        }
      }
    }
    this.projectiles = this.projectiles.filter((p) => !p.done);

    // Airstrikes land after the plane's flyover.
    for (const s of this.pendingStrikes) {
      s.t -= dt;
      if (s.t <= 0 && !s.done) {
        s.done = true;
        const sp = SPELLS.airstrike;
        for (const e of this.enemies) {
          if (!e.alive) continue;
          const dist = Math.hypot(e.x - s.x, e.y - s.y);
          const R = sp.radius * this.mods.meteorR;
          if (dist <= R) this.damage(e, sp.dmg * this.mods.airDmg * Math.pow(this.level.growth, this.wave) * (1 - 0.4 * dist / R), 'magic');
        }
        this.emit('bombs', { x: s.x, y: s.y });
      }
    }
    this.pendingStrikes = this.pendingStrikes.filter((s) => !s.done);

    this.enemies = this.enemies.filter((e) => e.alive);

    if (!this.over && this.wave >= this.totalWaves && !this.queue.length && this.enemies.length === 0 && this.lives > 0) {
      this.over = 'victory';
      this.emit('victory');
    }
  }
}
