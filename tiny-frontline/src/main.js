// Game glue: boot, screens, input, the frame loop, and the view that mirrors the simulation.
import * as THREE from 'three';
import { World, toWorld, LOOKS } from './world.js';
import { FX, SLOW_RING_MAT } from './fx.js';
import { enemyModel, towerModel, meteorModel, mat } from './models.js';
import { Sim } from './core.js';
import { TOWERS, ENEMIES, SPELLS, TOWER_ORDER, RESEARCH, BOONS, RARITY, GIFTS, DAILY_REWARD, CASTLE_LOOKS, starsForLives } from './data.js';
import { rankOf, battleXp, addXp, castleLooks, giftReady, claimGift, dailyLevel, dailyWon, finishDaily, tasksToday, addTasks, hoursLeft } from './meta.js';
import { posAtProgress } from './core.js';
import { generateSector, BIOMES, MODES } from './gen.js';
import { Audio } from './audio.js';
import { loadSave, writeSave, Platform } from './save.js';
import { portal } from './portals.js';
import { $, show, hide, isShown, setLoad, renderIcons, Floaters, banner, setHint, bump, el } from './ui.js';

const save = loadSave();
const audio = new Audio();
let world, fx, icons, floaters;
let game = null;
let screen = 'loading'; // loading | title | levels | research | intro | playing | boon | paused | result
// A hit lights a raider up in its own colours. One bright copy is kept per material.
const hitMats = new Map();
function hitMat(base) {
  let m = hitMats.get(base);
  if (!m) { m = base.clone(); if (m.emissive) { m.emissive.setHex(0xffe2b0); m.emissiveIntensity = 0.16; } hitMats.set(base, m); }
  return m;
}

let lastSpeed = 1;
const touchFirst = matchMedia('(pointer: coarse)').matches;
const uprightQuery = matchMedia('(orientation: portrait) and (max-width: 760px)');
const upright = { get matches() { return touchFirst && uprightQuery.matches; } };

const V3 = THREE.Vector3;
const easeOutBack = (t) => { const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2); };
const lerpAngle = (a, b, t) => { let d = ((b - a + Math.PI) % (Math.PI * 2)) - Math.PI; if (d < -Math.PI) d += Math.PI * 2; return a + d * t; };
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
// Units are drawn larger than their 1-cell footprint so they read clearly at full-board zoom.
const ES = 1.45;
const flyY = (type) => (type === 'jet' ? 1.4 : 1.1);

// Shared view assets.
const planeGeo = new THREE.PlaneGeometry(1, 1);
const leftGeo = new THREE.PlaneGeometry(1, 1).translate(0.5, 0, 0);
const hpBg = new THREE.MeshBasicMaterial({ color: 0x111111, transparent: true, opacity: 0.7, depthWrite: false, depthTest: false });
const hpMats = [0x6ee05a, 0xf5c542, 0xf0533f].map((c) => new THREE.MeshBasicMaterial({ color: c, transparent: true, depthWrite: false, depthTest: false }));
const slowGeo = new THREE.RingGeometry(0.28, 0.36, 20);
const stunGeo = new THREE.OctahedronGeometry(0.045, 0);
const stunMat = new THREE.MeshBasicMaterial({ color: 0xfff27a });
const shellGeo = new THREE.SphereGeometry(0.07, 8, 6);
const apGeo = new THREE.CylinderGeometry(0.014, 0.014, 0.3, 5).rotateZ(Math.PI / 2);
const apTipGeo = new THREE.ConeGeometry(0.03, 0.08, 4).rotateZ(-Math.PI / 2).translate(0.18, 0, 0);
const missileGeo = new THREE.OctahedronGeometry(0.06, 0);
const healGeo = new THREE.RingGeometry(0.95, 1, 40);
const healMat = new THREE.MeshBasicMaterial({ color: 0x7cf07c, transparent: true, opacity: 0.35, depthWrite: false });

function researchPoints() {
  const earned = save.starTotal + save.bonus;
  let spent = 0;
  for (const r of RESEARCH) for (let i = 0; i < (save.research[r.id] || 0); i++) spent += r.costs[i];
  return { earned, spent, free: earned - spent };
}
const persist = () => writeSave(save);

// =====================================================================
class Game {
  constructor(level, demo = false) {
    this.L = level;
    this.sector = level.sector;
    this.demo = demo;
    this.sim = new Sim(level, demo ? {} : save.research);
    world.castle = CASTLE_LOOKS[save.castle] || CASTLE_LOOKS.royal;
    world.buildLevel(this.L);
    fx.clear();
    floaters.clear();
    this.enemyViews = new Map();
    this.towerViews = new Array(this.L.pads.length).fill(null);
    this.projViews = new Map();
    this.planes = [];
    this.timed = [];
    this.speed = 1;
    this.hitStop = 0;
    this.selected = -1;
    this.armed = null;
    this.time = 0;
    this.hud = {};
    this.overT = 0;
    this.lastFlash = 0;
    this.tutorial = !demo && !level.daily && this.sector === 1 && !save.tutorialDone ? 0 : -1;
    this.boonWait = false;
    this.idle = 0;
    if (this.tutorial === 0) this.setupFirstBattle();
    if (demo) this.setupDemo();
  }

  setupDemo() {
    const s = this.sim;
    s.gold = 99999;
    s.maxLives = s.lives = 9999;
    const plan = ['rifle', 'artillery', 'rifle', 'emp', 'tank', 'rifle', 'sam', 'artillery'];
    this.L.pads.forEach((_, i) => { if (i % 2 === 0) { s.build(i, plan[(i / 2) % plan.length]); if (i % 4 === 0) s.upgrade(i); } });
    s.gold = 99999;
    world.zoom = 1.18;
  }

  // Plots sorted by how much road they watch, best first.
  bestPads() {
    const p = this.sim.paths[0], pts = [];
    for (let d = 2; d < p.length * 0.75; d += 0.5) pts.push(posAtProgress(p, d));
    return this.L.pads.map(([x, y], i) => [i, pts.filter((q) => Math.hypot(q.x - x, q.y - y) < 2.4).length]).sort((a, b) => b[1] - a[1]).map((q) => q[0]);
  }

  // The very first battle opens with one tower already standing.
  setupFirstBattle() {
    const [first, second] = this.bestPads(), s = this.sim;
    s.gold += s.towerCost('rifle');
    s.build(first, 'rifle');
    s.stats.built = 0;
    this.arrowPad = second;
    this.skipBuild = true;
  }

  // ---------------- per-frame ----------------
  update(realDt) {
    const s = this.sim;
    if (this.demo) {
      if (s.canCallWave()) s.callWave();
      if (s.over) { startDemo(); return; }
      world.pan.set(Math.sin(this.time * 0.07) * 1.6, Math.sin(this.time * 0.05) * 0.6);
    }
    // A phone held upright shows "turn your phone": the battle waits behind it.
    const running = (screen === 'playing' && !upright.matches) || this.demo;
    let dt = 0;
    if (running) {
      const scale = this.hitStop > 0 ? 0.08 : 1;
      this.hitStop = Math.max(0, this.hitStop - realDt);
      dt = realDt * (this.demo ? 1 : this.speed) * scale;
      const steps = Math.min(10, Math.max(1, Math.ceil(dt / 0.02)));
      for (let i = 0; i < steps; i++) {
        s.update(dt / steps);
        const evs = s.events; s.events = [];
        for (const e of evs) this.onEvent(e);
      }
      this.time += dt;
      if (this.tutorial === 0 && this.sim.wave === 0 && (this.idle += dt) > 14) this.sim.callWave();
      if (this.boonWait && !this.demo && !this.sim.over) { this.boonWait = false; openBoons(); }
    }
    this.syncView(dt, realDt);
    if (!this.demo) {
      this.updateHud();
      if (s.over && screen === 'playing') {
        this.overT += realDt;
        if (this.overT > 1.4) showResult();
      }
    }
    fx.update(dt, realDt);
    floaters.update(realDt);
  }

  screenOf(v) { return world.project(v); }
  enemyPos(e) {
    const v = this.enemyViews.get(e.id);
    const w = toWorld(e.x, e.y);
    const h = e.fly ? flyY(e.type) : (v ? v.h * 0.5 : 0.2);
    return w.setY(0.1 + h);
  }
  floatAt(text, pos, cls) { if (this.demo) return; const p = world.project(pos); if (p.visible) floaters.spawn(text, p.x, p.y, cls); }
  sfx(name) { if (!this.demo) audio.play(name); }
  shake(a) { if (!this.demo) fx.addTrauma(a); }
  flash(color) {
    if (this.demo) return;
    const now = performance.now();
    if (now - this.lastFlash < 340) return; // at most ~3 large flashes per second
    this.lastFlash = now;
    fx.screenFlash($('flash'), color);
  }

  // ---------------- events from the sim ----------------
  onEvent(ev) {
    const s = this.sim;
    switch (ev.type) {
      case 'build': {
        this.setTowerModel(ev.tower);
        const p = toWorld(ev.tower.x, ev.tower.y);
        fx.burst(p.setY(0.2), { count: 14, color: 0xb59a6a, speed: 1.6, up: 1.6, size: 0.07, life: 0.6, gravity: 5 });
        this.sfx('build');
        if (this.skipBuild) this.skipBuild = false;
        else if (this.tutorial === 0) { this.tutorial = 1; this.tutorialHint(); if (s.wave === 0) s.callWave(); }
        break;
      }
      case 'upgrade': {
        this.setTowerModel(ev.tower);
        const p = toWorld(ev.tower.x, ev.tower.y);
        fx.glow(p.clone().setY(0.4), { count: 14, color: 0xffe066, size: 0.09, life: 0.6, speed: 1.2, up: 2 });
        fx.ring(p, { color: 0xffe066, r0: 0.2, r1: 0.8, life: 0.4 });
        this.floatAt('LEVEL ' + (ev.tower.level + 1), p.setY(1), 'big');
        this.sfx('upgrade');
        if (this.tutorial === 3) { this.tutorial = 4; this.tutorialHint(); }
        break;
      }
      case 'sell': {
        const v = this.towerViews[ev.tower.pad];
        if (v) { world.level.remove(v.obj); this.towerViews[ev.tower.pad] = null; }
        const p = toWorld(ev.tower.x, ev.tower.y);
        fx.burst(p.setY(0.25), { count: 16, color: 0x6b8a3a, speed: 1.8, up: 2, size: 0.06, life: 0.7 });
        this.floatAt('+' + s.sellValue(ev.tower), p.setY(0.8));
        this.sfx('sell');
        break;
      }
      case 'waveStart': {
        if (this.demo) break;
        if (ev.boss) { banner('Boss incoming!', ENEMIES.boss.name, 'boss'); this.sfx('boss'); this.shake(0.35); }
        else banner('Wave ' + ev.wave, ev.wave === s.totalWaves ? 'Final wave!' : '');
        if (!ev.boss) this.sfx('wave');
        if (!this.demo) audio.setCombat(true);
        for (const g of world.gates) fx.ring(g.position, { color: 0xff5544, r0: 0.3, r1: 1.4, life: 0.6 });
        if (this.tutorial === 0) { this.tutorial = 1; this.tutorialHint(); }
        else if (this.tutorial === 3) { this.tutorial = 4; this.tutorialHint(); }
        break;
      }
      case 'spawn': {
        this.makeEnemyView(ev.enemy);
        break;
      }
      case 'kill': this.onKill(ev.enemy, ev.bounty); break;
      case 'leak': {
        const v = this.enemyViews.get(ev.enemy.id);
        const hq = world.hq.position;
        fx.explosion(hq.clone().setY(0.4), 0.8);
        this.shake(0.3);
        this.flash('#e5484d');
        this.floatAt('-' + ev.lives + ' ❤', hq.clone().setY(1.2), 'red big');
        this.sfx('leak');
        if (!this.demo) bump('livesStat', 'hurt');
        if (v) v.dead = true;
        break;
      }
      case 'waveClear': {
        if (!this.demo) {
          this.floatAt('Wave cleared +' + ev.bonus, world.hq.position.clone().setY(1.4), 'big');
          if (ev.perfect) {
            const at = world.hq.position.clone().setY(2.1);
            this.timed.push({ t: 0.35, fn: () => { this.floatAt(`Perfect${ev.streak > 1 ? ' ×' + ev.streak : ''}! +${ev.perfect}`, at, 'big green'); this.sfx('star'); } });
          }
          if (ev.wave % 2 === 1 && ev.wave < s.totalWaves) this.boonWait = true;
          this.sfx('clear');
          if (s.queue.length === 0 && s.enemies.length === 0) audio.setCombat(false);
          if (this.tutorial === 1 || this.tutorial === 2) { this.tutorial = 3; this.tutorialHint(); }
        }
        break;
      }
      case 'victory': if (!this.demo) { this.sfx('victory'); audio.setCombat(false); } break;
      case 'defeat': {
        fx.explosion(world.hq.position.clone().setY(0.5), 2.2);
        this.shake(0.9); this.flash('#e5484d'); this.sfx('defeat'); audio.setCombat(false);
        break;
      }
      case 'shot': {
        const v = this.towerViews[ev.tower.pad];
        if (!v) break;
        const from = this.muzzleWorld(v);
        const to = this.enemyPos(ev.target);
        fx.tracer(from, to, 0xfff0c0);
        fx.glow(to, { count: 2, color: 0xffe2a0, size: 0.04, life: 0.12, speed: 0.5 });
        v.recoil = 1;
        this.sfx('rifle');
        break;
      }
      case 'fire': {
        const v = this.towerViews[ev.tower.pad];
        if (!v) break;
        const from = this.muzzleWorld(v);
        v.recoil = 1;
        if (v.type === 'artillery') {
          fx.muzzle(from, -v.yaw, 0.2);
          fx.burst(from, { count: 6, color: 0x9a9a9a, speed: 0.6, up: 0.8, size: 0.09, life: 0.9, gravity: -0.5, smoke: true });
          this.sfx('artillery'); this.shake(0.04);
        } else if (v.type === 'tank') {
          fx.burst(from, { count: 3, color: 0x9a6b3f, speed: 0.5, up: 0.4, size: 0.04, life: 0.4, gravity: 3 });
          this.sfx('tankshot');
        } else if (v.type === 'sam') {
          fx.glow(from, { count: 8, color: 0xc58bff, size: 0.07, life: 0.35, speed: 1.2 });
          this.sfx('missile');
        }
        break;
      }
      case 'castleShot': {
        const from = world.hq.position.clone().setY(1.1), to = this.enemyPos(ev.target);
        fx.tracer(from, to, 0xffe08a);
        fx.glow(to, { count: 5, color: 0xffd75e, size: 0.07, life: 0.25, speed: 1.2 });
        this.sfx('rifle');
        break;
      }
      case 'crit': this.floatAt('×3!', this.enemyPos(ev.enemy), 'red'); break;
      case 'pulse': {
        const p = toWorld(ev.tower.x, ev.tower.y);
        fx.ring(p, { color: 0x3fd8f0, r0: 0.3, r1: ev.range, life: 0.45, opacity: 0.75 });
        const v = this.towerViews[ev.tower.pad];
        if (v) v.recoil = 1;
        this.sfx('emp');
        break;
      }
      case 'explode': {
        const p = toWorld(ev.x, ev.y).setY(0.15);
        fx.explosion(p, 0.6 + ev.size * 0.5);
        this.shake(0.1);
        this.sfx('explode');
        break;
      }
      case 'apHit': {
        const p = toWorld(ev.x, ev.y).setY(0.3);
        fx.burst(p, { count: 7, color: 0x9a6b3f, speed: 1.4, up: 1.2, size: 0.05, life: 0.5, gravity: 5 });
        fx.glow(p, { count: 6, color: 0xfff1a8, size: 0.07, life: 0.2, speed: 2 });
        this.sfx('hit');
        break;
      }
      case 'missileHit': {
        const p = toWorld(ev.x, ev.y).setY(ev.fly ? 1.3 : 0.3);
        fx.glow(p, { count: 12, color: 0xc58bff, size: 0.08, life: 0.35, speed: 2 });
        fx.ring(p, { color: 0xb46cff, r0: 0.1, r1: 0.5, life: 0.3, opacity: 0.8 });
        this.sfx('explode');
        break;
      }
      case 'fizzle': fx.burst(toWorld(ev.x, ev.y).setY(1), { count: 4, color: 0xaaaaaa, speed: 0.3, up: 0.2, size: 0.08, life: 0.6, gravity: -0.2, smoke: true }); break;
      case 'airstrike': this.launchPlane(ev.x, ev.y); break;
      case 'bombs': {
        const c = toWorld(ev.x, ev.y);
        for (let i = 0; i < 6; i++) {
          const a = Math.random() * Math.PI * 2, r = Math.random() * SPELLS.airstrike.radius * s.mods.meteorR * 0.8;
          this.timed.push({ t: i * 0.05, fn: () => fx.explosion(new V3(c.x + Math.cos(a) * r, 0.15, c.z + Math.sin(a) * r), 1.1) });
        }
        fx.ring(c, { color: 0xffb02e, r0: 0.2, r1: SPELLS.airstrike.radius * s.mods.meteorR * 1.2, life: 0.5 });
        this.shake(0.55); this.flash('#ffb02e'); this.sfx('bigboom');
        world.marker.visible = false;
        break;
      }
      case 'empblast': {
        fx.dome(new V3(0, 0.1, 0), 0x3fd8f0, 13, 0.9);
        fx.ring(new V3(0, 0, 0), { color: 0x3fd8f0, r0: 0.5, r1: 12, life: 0.8 });
        this.flash('#3fd8f0'); this.shake(0.3); this.sfx('empblast');
        break;
      }
    }
  }

  onKill(e, bounty) {
    const v = this.enemyViews.get(e.id);
    const pos = this.enemyPos(e);
    if (v) v.dead = true;
    if (e.type === 'inf' || e.type === 'mech') {
      fx.burst(pos, { count: 9, color: e.type === 'mech' ? 0x7a2418 : 0xb33a2a, speed: 1.5, up: 2.2, size: 0.05, life: 0.7 });
      fx.burst(pos, { count: 3, color: 0x999999, speed: 0.4, up: 0.6, size: 0.07, life: 0.6, gravity: -0.5, smoke: true });
      this.sfx('kill');
    } else if (e.def.boss) {
      fx.explosion(pos, 2.8);
      this.timed.push({ t: 0.15, fn: () => fx.explosion(pos.clone().add(new V3(0.4, 0, 0.2)), 1.8) });
      this.timed.push({ t: 0.3, fn: () => fx.explosion(pos.clone().add(new V3(-0.3, 0, -0.3)), 1.8) });
      this.shake(0.9); this.flash('#ffb02e'); this.hitStop = 0.18; this.sfx('bigboom');
    } else {
      const scale = { recon: 0.55, apc: 0.9, medic: 0.5, tank: 1.1, heli: 0.9, jet: 0.6 }[e.type] || 1;
      fx.explosion(pos, scale);
      const debris = { apc: 0x9a6b3f, tank: 0x6b4627, heli: 0x9b3b3b, jet: 0x3d2f4f, recon: 0x8a8f96, medic: 0x4f6b2f }[e.type] || 0x8e6e3e;
      fx.burst(pos, { count: 10, color: debris, speed: 1.4, up: 1.4, size: 0.07, life: 1.1, gravity: 5 });
      this.shake(e.type === 'tank' ? 0.22 : 0.12);
      this.sfx('explode'); this.sfx('kill');
    }
    if (!this.demo) {
      this.floatAt('+' + bounty, pos.clone().setY(pos.y + 0.3));
      bump('goldStat');
    }
  }

  // ---------------- view objects ----------------
  makeEnemyView(e) {
    const holder = new THREE.Group();
    const obj = enemyModel(e.type);
    const us = e.fly ? 1.15 : ES;
    obj.scale.multiplyScalar(us);
    holder.add(obj);
    const meshes = [];
    obj.traverse((o) => { if (o.isMesh) { meshes.push(o); o.userData.baseMat = o.material; } });
    const h = (obj.userData.height || 0.4) * us;
    const W = e.def.boss ? 0.9 : 0.5;
    const bar = new THREE.Group();
    bar.position.y = h + 0.18;
    const bg = new THREE.Mesh(planeGeo, hpBg); bg.scale.set(W + 0.04, 0.085, 1); bg.renderOrder = 10;
    const fill = new THREE.Mesh(leftGeo, hpMats[0]); fill.position.set(-W / 2, 0, 0.002); fill.scale.set(W, 0.055, 1); fill.renderOrder = 11;
    bar.add(bg, fill);
    bar.visible = false;
    holder.add(bar);
    const slow = new THREE.Mesh(slowGeo, SLOW_RING_MAT); slow.rotation.x = -Math.PI / 2; slow.position.y = 0.04; slow.visible = false;
    if (e.def.boss) slow.scale.setScalar(2);
    holder.add(slow);
    const stun = new THREE.Group(); stun.position.y = h + 0.05; stun.visible = false;
    for (let i = 0; i < 3; i++) { const st = new THREE.Mesh(stunGeo, stunMat); const a = (i / 3) * Math.PI * 2; st.position.set(Math.cos(a) * 0.14, 0, Math.sin(a) * 0.14); stun.add(st); }
    holder.add(stun);
    let heal = null;
    if (e.def.heal) {
      heal = new THREE.Mesh(healGeo, healMat); heal.rotation.x = -Math.PI / 2; heal.position.y = 0.03; heal.scale.setScalar(e.def.heal.radius);
      holder.add(heal);
    }
    const w = toWorld(e.x, e.y);
    holder.position.set(w.x, 0.1, w.z);
    const yaw = -Math.atan2(e.dy, e.dx);
    obj.rotation.y = yaw;
    holder.scale.setScalar(0.01);
    world.level.add(holder);
    const v = { e, holder, obj, meshes, anim: obj.userData.anim, h, W, bar, fill, slow, stun, heal, yaw, phase: Math.random() * 6, flashOn: false, flashT: 0, flashCd: 0, lastHp: e.hp, us, spawnT: 0, dead: false };
    this.enemyViews.set(e.id, v);
    if (!e.fly && e.d === 0) fx.burst(w.setY(0.15), { count: 5, color: 0xb59a6a, speed: 0.6, up: 0.6, size: 0.06, life: 0.5, gravity: 2 });
  }

  setTowerModel(t) {
    const old = this.towerViews[t.pad];
    if (old) world.level.remove(old.obj);
    const obj = towerModel(t.type, t.level);
    const p = toWorld(t.x, t.y);
    obj.position.set(p.x, 0.15, p.z);
    obj.traverse((o) => { if (o.isMesh) o.castShadow = true; });
    world.level.add(obj);
    const parts = obj.userData.parts;
    for (const b of parts.barrels) b.userData.bx = b.position.x;
    const yaw = old ? old.yaw : -t.facing;
    if (parts.turret && t.type !== 'emp') parts.turret.rotation.y = yaw;
    this.towerViews[t.pad] = { t, obj, parts, type: t.type, yaw, pop: 0, recoil: 0 };
  }

  muzzleWorld(v) {
    const m = v.parts.muzzle || new V3(0, 0.4, 0);
    const c = Math.cos(v.yaw), s = Math.sin(v.yaw);
    const o = v.obj.position;
    return new V3(o.x + m.x * c + m.z * s, o.y + m.y, o.z - m.x * s + m.z * c);
  }

  launchPlane(x, y) {
    const target = toWorld(x, y);
    const rock = meteorModel();
    rock.scale.setScalar(1.4);
    const from = new V3(target.x - 3.5, 8, target.z - 2);
    rock.position.copy(from);
    world.level.add(rock);
    this.planes.push({ obj: rock, from, to: target.clone().setY(0.2), t: 0, dur: 0.9 });
    world.marker.visible = true;
    world.marker.position.set(target.x, 0.16, target.z);
    world.marker.scale.setScalar(SPELLS.airstrike.radius * this.sim.mods.meteorR);
    this.sfx('plane');
  }

  syncView(dt, realDt) {
    const s = this.sim;
    const camQ = world.camera.quaternion;
    // Enemies
    for (const [id, v] of this.enemyViews) {
      const e = v.e;
      if (v.dead || !e.alive) { world.level.remove(v.holder); this.enemyViews.delete(id); continue; }
      const w = toWorld(e.x, e.y);
      v.holder.position.set(w.x, 0.1, w.z);
      v.spawnT += dt;
      const sc = v.spawnT < 0.3 ? Math.max(0.01, easeOutBack(Math.min(1, v.spawnT / 0.3))) : 1;
      v.holder.scale.setScalar(sc);
      v.yaw = lerpAngle(v.yaw, -Math.atan2(e.dy, e.dx), 1 - Math.exp(-10 * dt));
      v.obj.rotation.y = v.yaw;
      const moving = e.stunT <= 0;
      const pace = moving ? e.speed * (e.slowT > 0 ? 1 - e.slowAmt : 1) : 0;
      v.phase += dt * pace * 16;
      const a = v.anim;
      if (a.legs) {
        const sw = Math.sin(v.phase) * 0.7;
        a.legs[0].rotation.z = sw; a.legs[1].rotation.z = -sw;
        v.obj.position.y = Math.abs(Math.sin(v.phase)) * 0.025;
      } else if (!e.fly) {
        v.obj.position.y = moving ? Math.abs(Math.sin(v.phase * 1.3)) * 0.01 : 0;
      }
      if (a.wings) {
        const f = Math.sin(this.time * (a.fast ? 22 : 11) + id) * (moving ? 0.6 : 0.25);
        for (const w of a.wings) w.rotation.x = f * w.userData.side;
      }
      if (a.tail) a.tail.rotation.y = Math.sin(this.time * 3 + id) * 0.3;
      if (a.swing) a.swing.position.x = moving ? Math.sin(v.phase * 0.5) * 0.04 : 0;
      if (a.body) {
        a.body.position.y = (flyY(e.type) + Math.sin(this.time * 2 + id) * 0.05) / v.us;
        if (e.type === 'jet') a.body.rotation.x = Math.sin(this.time * 2.5 + id) * 0.18;
        else a.body.rotation.z = 0.06;
      }
      if (a.turret) a.turret.rotation.y = Math.sin(this.time * 0.8 + id) * 0.25;
      // Brief flash on a new hit, rate-limited so constant fire doesn't leave units white.
      v.flashT -= realDt; v.flashCd -= realDt;
      if (e.hp < v.lastHp - 0.01 && v.flashCd <= 0) { v.flashT = 0.06; v.flashCd = 0.2; }
      v.lastHp = e.hp;
      const wantFlash = v.flashT > 0;
      if (wantFlash !== v.flashOn) {
        for (const m of v.meshes) m.material = wantFlash ? hitMat(m.userData.baseMat) : m.userData.baseMat;
        v.flashOn = wantFlash;
      }
      const r = Math.max(0, e.hp / e.maxHp);
      v.bar.visible = r < 0.999 || !!e.def.boss;
      if (v.bar.visible) {
        v.bar.quaternion.copy(camQ);
        v.fill.scale.x = Math.max(0.001, v.W * r);
        v.fill.material = r > 0.55 ? hpMats[0] : r > 0.25 ? hpMats[1] : hpMats[2];
        if (e.fly) v.bar.position.y = flyY(e.type) + 0.35;
      }
      v.slow.visible = e.slowT > 0 && !e.fly;
      v.stun.visible = e.stunT > 0;
      if (v.stun.visible) { v.stun.rotation.y += realDt * 5; if (e.fly) v.stun.position.y = flyY(e.type) + 0.25; }
      if (v.heal) { const k = (this.time * 0.8) % 1; v.heal.scale.setScalar(e.def.heal.radius * (0.4 + 0.6 * k)); v.heal.material.opacity = 0.4 * (1 - k); }
    }

    // Towers
    for (const v of this.towerViews) {
      if (!v) continue;
      v.pop += realDt;
      const k = Math.min(1, v.pop / 0.35);
      v.obj.scale.setScalar(0.4 + 0.6 * easeOutBack(k));
      if (v.parts.turret && v.type !== 'emp') {
        v.yaw = lerpAngle(v.yaw, -v.t.facing, 1 - Math.exp(-14 * Math.max(dt, 0.0001)));
        v.parts.turret.rotation.y = v.yaw;
      }
      v.recoil = Math.max(0, v.recoil - dt * 7);
      for (const b of v.parts.barrels) b.position.x = b.userData.bx - v.recoil * 0.07;
      for (const sd of v.parts.soldiers) sd.position.x = 0.02 - v.recoil * 0.02;
      if (v.parts.glow) v.parts.glow.scale.setScalar(1 + v.recoil * 0.6 + Math.sin(this.time * 4) * 0.08);
      if (v.parts.spin) v.parts.spin.rotation.y += dt * (v.type === 'emp' ? 3 : 1.2);
    }

    // Projectiles
    const seen = new Set();
    for (const p of s.projectiles) {
      seen.add(p);
      let m = this.projViews.get(p);
      if (!m) {
        if (p.kind === 'shell') m = new THREE.Mesh(shellGeo, mat(0x2b2b2b, { metal: 0.3 }));
        else if (p.kind === 'apshell') {
          m = new THREE.Group();
          m.add(new THREE.Mesh(apGeo, mat(0x6b4627)), new THREE.Mesh(apTipGeo, mat(0xaeb6c2, { metal: 0.6 })));
        } else {
          m = new THREE.Group();
          m.add(new THREE.Mesh(missileGeo, mat(0xd9b3ff, { emissive: 0x9b4dff, emissiveIntensity: 2.4 })));
          m.userData.y = 0.75;
        }
        m.castShadow = true;
        world.level.add(m);
        this.projViews.set(p, m);
      }
      const w = toWorld(p.x, p.y);
      if (p.kind === 'shell') {
        m.position.set(w.x, 0.55 + p.h, w.z);
        if (Math.random() < 0.3) fx.burst(m.position, { count: 1, color: 0xbbbbbb, speed: 0.05, up: 0.1, size: 0.05, life: 0.4, gravity: 0, smoke: true });
      } else {
        const t = p.target;
        const ty = t.fly ? flyY(t.type) : 0.3;
        if (p.kind === 'missile') m.userData.y += (ty - m.userData.y) * Math.min(1, dt * 4);
        const y = p.kind === 'missile' ? m.userData.y : 0.35;
        m.position.set(w.x, y, w.z);
        m.rotation.y = -Math.atan2(t.y - p.y, t.x - p.x);
        if (p.kind === 'missile') { m.rotation.x += dt * 8; if (Math.random() < 0.8) fx.glow(m.position, { count: 1, color: 0xb46cff, size: 0.06, life: 0.3, speed: 0.1 }); }
      }
    }
    for (const [p, m] of this.projViews) if (!seen.has(p)) { world.level.remove(m); this.projViews.delete(p); }

    // Planes, timed effects, structures
    for (let i = this.planes.length - 1; i >= 0; i--) {
      const pl = this.planes[i];
      pl.t += dt;
      const k = Math.min(1, pl.t / pl.dur);
      pl.obj.position.lerpVectors(pl.from, pl.to, k * k);
      pl.obj.rotation.x += dt * 6; pl.obj.rotation.z += dt * 4;
      if (Math.random() < 0.9) fx.burst(pl.obj.position, { count: 1, color: 0xff8a2a, speed: 0.1, up: 0.2, size: 0.12, life: 0.45, gravity: -0.3, smoke: true });
      if (k >= 1) { world.level.remove(pl.obj); this.planes.splice(i, 1); }
    }
    for (let i = this.timed.length - 1; i >= 0; i--) { const tm = this.timed[i]; tm.t -= dt; if (tm.t <= 0) { tm.fn(); this.timed.splice(i, 1); } }
    if (world.marker.visible) { world.marker.material.opacity = 0.5 + 0.4 * Math.sin(performance.now() / 90); }
    const hq = world.hq;
    if (hq) { hq.userData.flag.rotation.y = Math.sin(performance.now() / 260) * 0.25; hq.userData.dish.rotation.y += realDt * 0.8; }
    if (world.spinners) for (const sp of world.spinners) sp.rotation.x += realDt * 1.4;
    const active = s.queue.length > 0;
    for (const g of world.gates) g.userData.light.visible = !active || Math.sin(performance.now() / 120) > 0;

    // Pad highlights: selected pad bright, empty pads pulse while you can afford a tower.
    const cheapest = Math.min(...TOWER_ORDER.filter((t) => this.unlocked(t)).map((t) => s.towerCost(t)));
    world.padMeshes.forEach((pm, i) => {
      const open = !this.demo && !s.towers[i] && s.gold >= cheapest;
      world.padGlow(pm, open || i === this.selected, i === this.selected, performance.now() / 1000 + i * 0.35);
    });
    const arrow = $('arrow'), point = this.tutorial === 0 && screen === 'playing' && this.selected < 0;
    arrow.classList.toggle('hidden', !point);
    if (point) { const [x, y] = this.L.pads[this.arrowPad], p = world.project(toWorld(x, y).setY(0.2)); arrow.style.transform = `translate(${p.x}px, ${p.y}px)`; }
  }

  unlocked(type) { return TOWERS[type].unlock <= this.sector; }
  spellUnlocked(id) { return SPELLS[id].unlock <= this.sector; }

  // ---------------- HUD ----------------
  updateHud() {
    const s = this.sim, h = this.hud;
    const set = (key, val, fn) => { if (h[key] !== val) { h[key] = val; fn(val); } };
    set('lives', s.lives, (v) => { $('lives').textContent = v; });
    set('gold', s.gold, (v) => { $('gold').textContent = v; if (this.selected >= 0) refreshMenu(); });
    set('wave', s.wave + '/' + s.totalWaves, (v) => { $('wave').textContent = v; });
    let label, sub, enabled = s.canCallWave(), attention = false;
    if (s.wave === 0 && !s.queue.length) { label = 'Start wave 1'; sub = document.body.classList.contains('touch') ? 'Raiders are waiting' : 'Space'; attention = true; }
    else if (s.countdown !== null) { const b = Math.ceil(s.countdown) * 3; label = 'Call wave ' + (s.wave + 1); sub = `+${b} gold early · ${Math.ceil(s.countdown)}s`; }
    else if (s.wave >= s.totalWaves) { label = 'Final wave'; sub = 'Hold the line!'; }
    else { label = 'Wave ' + s.wave + ' incoming'; sub = 'Next wave after this one'; }
    set('waveLabel', label, (v) => { $('waveLabel').textContent = v; });
    set('waveSub', sub, (v) => { $('waveSub').textContent = v; });
    set('waveEnabled', enabled, (v) => { $('waveBtn').classList.toggle('disabled', !v); });
    set('waveAttn', attention, (v) => { $('waveBtn').classList.toggle('attention', v); });
    set('preview', s.wave, () => {
      const pv = $('preview');
      pv.innerHTML = '';
      const counts = s.nextWavePreview();
      if (!counts) { pv.classList.add('hidden'); return; }
      pv.classList.remove('hidden');
      pv.appendChild(el('span', 'lab', 'Next'));
      for (const [type, n] of Object.entries(counts)) {
        const p = el('span', 'p');
        p.title = ENEMIES[type].name;
        p.innerHTML = `<img alt="" src="${icons.enemy[type]}">×${n}`;
        pv.appendChild(p);
      }
    });
    for (const id of Object.keys(SPELLS)) {
      const btn = $('spell-' + id);
      if (!btn) continue;
      const sp = s.spells[id];
      const pct = Math.round((sp.cd / sp.max) * 100);
      set('sp' + id, pct + (this.armed === id ? 'a' : ''), () => {
        btn.querySelector('.cd').style.setProperty('--p', pct + '%');
        btn.querySelector('.cdt').textContent = sp.cd > 0 ? Math.ceil(sp.cd) : '';
        btn.classList.toggle('ready', sp.cd <= 0);
        btn.classList.toggle('armed', this.armed === id);
      });
    }
    if (this.tutorial === 4 && s.spells.airstrike.cd <= 0 && s.wave >= 2) { this.tutorial = 5; this.tutorialHint(); }
    if (this.selected >= 0) positionMenu();
  }

  tutorialHint() {
    const t = this.tutorial;
    const msgs = {
      0: 'Raiders are coming! Tap the glowing plot to build a tower.',
      1: 'Every raider that reaches the castle costs a life. Spend your gold on more towers!',
      3: 'Tap one of your towers to upgrade it or change who it targets.',
      4: 'Gold flows in from every kill. Spend it before the next wave!',
      5: 'Meteor ready! Tap ☄️ (or press Q), then tap the road.',
    };
    if (msgs[t]) setHint(msgs[t], t === 1 || t === 4 ? 6 : t === 3 ? 9 : 0);
    if (t === 6) { setHint(''); save.tutorialDone = true; persist(); }
  }

  dispose() {
    for (const v of this.enemyViews.values()) world.level.remove(v.holder);
    this.enemyViews.clear();
    for (const m of this.projViews.values()) world.level.remove(m);
    this.projViews.clear();
  }
}

// =====================================================================
// In-game menus: radial build ring and tower panel (DOM anchored to the 3D pad).
let menuEl = null, tipEl = null;

function closeMenu() {
  if (menuEl) { menuEl.remove(); menuEl = null; }
  if (tipEl) { tipEl.remove(); tipEl = null; }
  if (game) { game.selected = -1; }
  world.hideRange();
}

function selectPad(i) {
  closeMenu();
  game.selected = i;
  audio.play('click');
  const t = game.sim.towers[i];
  if (t) openTowerPanel(i); else openBuildRing(i);
  // On touch screens the tap that opened the menu also sends a click, which would press the button now under the finger.
  const born = performance.now();
  menuEl.addEventListener('click', (e) => { if (performance.now() - born < 300) { e.stopPropagation(); e.preventDefault(); } }, true);
  positionMenu();
}

function openBuildRing(i) {
  const s = game.sim;
  menuEl = el('div', 'radial');
  const center = el('button', 'center', '✕');
  center.setAttribute('aria-label', 'Close');
  center.onclick = (ev) => { ev.stopPropagation(); closeMenu(); };
  menuEl.appendChild(center);
  // The first battles only show what can be built, plus the next tower to look forward to.
  const open = TOWER_ORDER.filter((x) => game.unlocked(x)), shown = game.sector === 1 ? open : TOWER_ORDER.slice(0, open.length + 1);
  const n = shown.length, R = 84;
  shown.forEach((type, k) => {
    const def = TOWERS[type];
    const a = (n === 2 ? Math.PI : -Math.PI / 2) + (k / n) * Math.PI * 2;
    const b = el('button', 'opt');
    b.dataset.type = type;
    b.style.left = Math.cos(a) * R + 'px';
    b.style.top = Math.sin(a) * R + 'px';
    b.style.animationDelay = k * 0.03 + 's';
    const locked = !game.unlocked(type);
    b.innerHTML = locked ? `<img alt="" src="${icons.tower[type]}"><span class="cost">🔒 ${def.unlock}</span>` : `<img alt="" src="${icons.tower[type]}"><span class="cost">${s.towerCost(type)}</span>`;
    b.title = def.name;
    if (locked) b.classList.add('locked');
    b.onpointerenter = () => showTip(type, i);
    b.onfocus = () => showTip(type, i);
    b.onpointerleave = () => { if (tipEl) { tipEl.remove(); tipEl = null; } world.hideRange(); };
    b.onclick = (ev) => { ev.stopPropagation(); tryBuild(i, type); };
    menuEl.appendChild(b);
  });
  $('overlay').appendChild(menuEl);
  refreshMenu();
}

function showTip(type, pad) {
  const def = TOWERS[type], lv = def.levels[0];
  if (tipEl) tipEl.remove();
  const target = def.targets === 'both' ? 'Ground + air' : def.targets === 'air' ? 'Air only' : 'Ground only';
  tipEl = el('div', 'tip', `<b>${def.name}</b><br>${def.desc}<br><span class="muted">${target} · Range ${(lv.range * game.sim.mods.range).toFixed(1)}</span>`);
  $('overlay').appendChild(tipEl);
  const [x, y] = game.L.pads[pad];
  world.showRange(x, y, lv.range * game.sim.mods.range, 0xffffff);
  positionMenu();
}

function tryBuild(pad, type) {
  if (!game.unlocked(type)) return;
  if (game.sim.build(pad, type)) { closeMenu(); }
  else { audio.play('deny'); bump('goldStat', 'hurt'); }
}

function openTowerPanel(i) {
  menuEl = el('div', 'tower-panel');
  menuEl.addEventListener('pointerdown', (e) => e.stopPropagation());
  $('overlay').appendChild(menuEl);
  refreshMenu();
}

function refreshMenu() {
  if (!menuEl || !game || game.selected < 0) return;
  const s = game.sim, i = game.selected, t = s.towers[i];
  if (menuEl.classList.contains('radial')) {
    menuEl.querySelectorAll('.opt').forEach((b) => b.classList.toggle('poor', s.gold < s.towerCost(b.dataset.type)));
    return;
  }
  if (!t) { closeMenu(); return; }
  const def = TOWERS[t.type], lv = def.levels[t.level], nx = def.levels[t.level + 1];
  const up = s.upgradeCost(t);
  const dmgMul = s.mods.dmg[t.type] || 1;
  const stat = (name, cur, next, fmt = (v) => v) => `<span class="muted">${name}</span><span>${fmt(cur)}${next !== undefined && next !== cur ? ` <span class="up">→ ${fmt(next)}</span>` : ''}</span>`;
  const r1 = (v) => Math.round(v * 10) / 10;
  const rg = (v) => r1(v * s.mods.range);
  let rows = stat('Damage', Math.round(lv.dmg * dmgMul), nx && Math.round(nx.dmg * dmgMul));
  rows += stat('Fire rate', r1(lv.rate * s.mods.rate), nx && r1(nx.rate * s.mods.rate), (v) => v + '/s');
  rows += stat('Range', rg(lv.range), nx && rg(nx.range));
  if (lv.splash) rows += stat('Splash', lv.splash, nx && nx.splash);
  if (lv.slow) rows += stat('Slow', Math.round(lv.slow * 100), nx && Math.round(nx.slow * 100), (v) => v + '%');
  if (def.proj === 'missile') rows += stat('Missiles', lv.missiles || 1, nx && (nx.missiles || 1));
  const modeBtn = def.proj === 'pulse' ? '' : `<button class="btn small mode" data-act="mode">🎯 Target: ${t.mode}</button>`;
  menuEl.innerHTML = `
    <div class="hdr"><img alt="" src="${t.level === 2 ? icons.towerMax[t.type] : icons.tower[t.type]}"><div><b>${def.name}</b><span class="muted">Level ${t.level + 1}${t.level === 2 ? ' (max)' : ''}</span></div></div>
    <div class="tstats">${rows}</div>
    <div class="btns">
      ${modeBtn}
      <button class="btn primary ${up === null || s.gold < up ? 'disabled' : ''}" data-act="up">${up === null ? 'Max level' : `Upgrade<span class="c">💰 ${up}</span>`}</button>
      <button class="btn danger" data-act="sell">Sell<span class="c">+${s.sellValue(t)}</span></button>
    </div>`;
  menuEl.querySelectorAll('button').forEach((b) => {
    b.onclick = (ev) => {
      ev.stopPropagation();
      const act = b.dataset.act;
      if (act === 'up') { if (s.upgrade(i)) refreshMenu(); else audio.play('deny'); }
      else if (act === 'sell') { s.sell(i); closeMenu(); }
      else if (act === 'mode') { s.cycleMode(i); audio.play('click'); refreshMenu(); }
    };
  });
  world.showRange(t.x, t.y, s.rangeOf(t), 0x9be15d);
}

function positionMenu() {
  if (!menuEl || !game || game.selected < 0) return;
  const [x, y] = game.L.pads[game.selected];
  const p = world.project(toWorld(x, y).setY(0.3));
  const W = window.innerWidth, H = window.innerHeight;
  if (menuEl.classList.contains('radial')) {
    const cx = clamp(p.x, 130, W - 130), cy = clamp(p.y, 140, H - 140);
    menuEl.style.left = cx + 'px'; menuEl.style.top = cy + 'px';
    if (tipEl) {
      const below = cy < H / 2;
      tipEl.style.left = clamp(cx, 115, W - 115) + 'px';
      tipEl.style.top = (below ? cy + 136 : cy - 136 - tipEl.offsetHeight) + 'px';
    }
  } else {
    const ph = menuEl.offsetHeight || 240;
    const above = p.y - ph - 40 > 60;
    menuEl.style.left = clamp(p.x, 125, W - 125) + 'px';
    menuEl.style.top = clamp(above ? p.y - ph - 40 : p.y + 40, 60, H - ph - 10) + 'px';
  }
}

function armSpell(id) {
  if (!game || screen !== 'playing') return;
  const s = game.sim;
  if (!game.spellUnlocked(id)) return;
  if (s.spells[id].cd > 0) { audio.play('deny'); return; }
  closeMenu();
  if (id === 'empblast') { s.castEmpBlast(); return; }
  game.armed = game.armed === id ? null : id;
  audio.play('click');
  if (game.armed) setHint('Tap the battlefield to call down the meteor.', 4);
  else world.marker.visible = false;
}

function buildSpellButtons() {
  const host = $('spells');
  host.innerHTML = '';
  for (const [id, sp] of Object.entries(SPELLS)) {
    if (!game.spellUnlocked(id)) continue;
    const b = el('button', 'spell', `${sp.icon}<span class="lbl">${sp.name}</span><span class="cd"></span><span class="cdt"></span>`);
    b.id = 'spell-' + id;
    b.title = `${sp.name} (${id === 'airstrike' ? 'Q' : 'W'}): ${sp.desc}`;
    b.onclick = (e) => { e.stopPropagation(); armSpell(id); };
    host.appendChild(b);
  }
}

// =====================================================================
// Blessings: the battle stands still while the player picks one of three.
function openBoons() {
  const ids = game.sim.offerBoons();
  if (!ids.length) return;
  closeMenu(); game.armed = null; world.marker.visible = false;
  setHint('');
  screen = 'boon';
  const row = $('boonRow');
  row.innerHTML = '';
  ids.forEach((id, k) => {
    const b = BOONS[id];
    const text = b.gold ? `${game.sim.boonGold()} gold arrives right now.` : b.desc;
    const c = el('button', 'boon-card r' + b.rar, `<span class="r">${RARITY[b.rar].name}</span><span class="i">${b.icon}</span><b>${b.name}</b><span class="d">${text}</span><span class="k">${document.body.classList.contains('touch') ? '' : 'Key ' + (k + 1)}</span>`);
    c.onclick = (e) => { e.stopPropagation(); pickBoon(id, c); };
    row.appendChild(c);
  });
  game.offer = ids; game.offerAt = performance.now();
  show('boon');
  audio.play('clear');
}
function pickBoon(id, card) {
  // A short guard, so a fast tap meant for the battlefield never picks a card by accident.
  if (screen !== 'boon' || !game.offer || performance.now() - game.offerAt < 350) return;
  game.offer = null;
  for (const c of $('boonRow').children) c.classList.add(c === card ? 'taken' : 'gone');
  audio.play('upgrade');
  setTimeout(() => {
    hide('boon');
    if (screen !== 'boon') return;
    screen = 'playing';
    game.sim.takeBoon(id);
    game.boonCount = (game.boonCount || 0) + 1;
    drawBoonBar();
    banner(BOONS[id].name, BOONS[id].gold ? 'Gold for the crown' : BOONS[id].desc);
    if (game.tutorial === 3) game.tutorialHint();
  }, 260);
}
function drawBoonBar() {
  $('boonBar').innerHTML = Object.entries(game.sim.boons).map(([id, n]) => `<span class="r${BOONS[id].rar}" title="${BOONS[id].name}">${BOONS[id].icon}${n > 1 ? `<i>${n}</i>` : ''}</span>`).join('');
}

// =====================================================================
// Screens
function hideAllScreens() { for (const id of ['title', 'levels', 'research', 'settings', 'intro', 'pause', 'result', 'boon', 'gift']) hide(id); }

function startDemo() {
  if (game) game.dispose();
  const seed = (Math.random() * 1e9) | 0;
  game = new Game(generateSector(seed, 3 + Math.floor(Math.random() * 10)), true);
}

function showTitle() {
  hideAllScreens(); closeMenu(); setHint('');
  hide('hud');
  screen = 'title';
  if (!game || !game.demo) startDemo();
  $('playBtn').textContent = save.sector > 1 ? `▶ Continue · Realm ${save.sector}` : '▶ Play';
  $('titleStats').textContent = save.best > 0 ? `Best: Realm ${save.best} · ⭐ ${save.starTotal}` : 'An endless siege. Every realm is a new battlefield.';
  show('title');
  audio.setMode('menu');
  Platform.gameplayStop();
}

const biomeTag = (L) => `${BIOMES[L.biome].icon} ${BIOMES[L.biome].name}`;
const modeTag = (L) => `${MODES[L.mode].icon} ${MODES[L.mode].name}`;

// Top-down sketch of a generated sector for the war room.
function drawMinimap(canvas, L) {
  const ctx = canvas.getContext('2d');
  const cs = canvas.width / 20;
  const look = LOOKS[L.biome];
  const hex = (c) => '#' + c.toString(16).padStart(6, '0');
  const grass = `hsl(${look.grass[0] * 360}, ${look.grass[1] * 100}%, ${look.grass[2] * 100}%)`;
  ctx.fillStyle = L.night ? '#1d2a3c' : grass;
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.fillStyle = hex(look.water[0]);
  for (const [x, y, w, h] of L.water) ctx.fillRect(x * cs, y * cs, w * cs, h * cs);
  ctx.strokeStyle = L.night ? '#8a93a8' : '#4b4f5e';
  ctx.lineWidth = cs * 0.8; ctx.lineCap = 'square'; ctx.lineJoin = 'miter';
  for (const p of L.paths) {
    ctx.beginPath();
    p.forEach(([x, y], i) => (i ? ctx.lineTo : ctx.moveTo).call(ctx, (x + 0.5) * cs, (y + 0.5) * cs));
    ctx.stroke();
  }
  ctx.fillStyle = '#9aa1ab'; ctx.strokeStyle = '#facc15'; ctx.lineWidth = 1.5;
  for (const [x, y] of L.pads) { ctx.fillRect((x + 0.15) * cs, (y + 0.15) * cs, cs * 0.7, cs * 0.7); ctx.strokeRect((x + 0.15) * cs, (y + 0.15) * cs, cs * 0.7, cs * 0.7); }
  ctx.fillStyle = '#e5484d';
  for (const p of L.paths) { const [x, y] = p[0]; ctx.beginPath(); ctx.arc((x + 0.5) * cs, (y + 0.5) * cs, cs * 0.45, 0, 7); ctx.fill(); }
  const [hx, hy] = L.paths[0][L.paths[0].length - 1];
  ctx.fillStyle = '#5f8f2f'; ctx.strokeStyle = '#facc15'; ctx.lineWidth = 2;
  ctx.fillRect((hx + 0.05) * cs, (hy + 0.05) * cs, cs * 0.9, cs * 0.9); ctx.strokeRect((hx + 0.05) * cs, (hy + 0.05) * cs, cs * 0.9, cs * 0.9);
}

function showLevels() {
  hideAllScreens(); closeMenu(); setHint('');
  hide('hud');
  if (!game || !game.demo) startDemo();
  screen = 'levels';
  const L = generateSector(save.seed, save.sector);
  $('nextNum').textContent = 'Realm ' + L.sector + (L.boss ? ' · Boss' : '');
  $('nextName').textContent = L.name;
  $('nextTags').innerHTML = `<span class="chip">${biomeTag(L)}</span><span class="chip">${modeTag(L)}</span>${L.night && L.mode !== 'night' ? '<span class="chip">🌙 Night</span>' : ''}<span class="chip">🚩 ${L.waves.length} waves</span>`;
  $('nextDesc').textContent = L.desc;
  const icons2 = $('nextIcons');
  icons2.innerHTML = '';
  const seen = new Set();
  for (const w of L.waves) for (const part of w.split(',')) seen.add(part.trim().split('*')[0]);
  for (const t of Object.keys(ENEMIES)) if (seen.has(t)) icons2.appendChild(el('img', '', undefined)).src = icons.enemy[t];
  drawMinimap($('minimap'), L);
  $('bestSector').textContent = save.best;
  drawRank('rankName', 'rankBar', 'rankNext');
  // The road ahead: what the next realms bring.
  $('road').innerHTML = [0, 1, 2, 3, 4, 5].map((k) => {
    const n = save.sector + k, N = generateSector(save.seed, n);
    const what = n > 1 && N.newTowers.length ? '🗼 ' + TOWERS[N.newTowers[0]].short : N.newSpells.length && n > 1 ? SPELLS[N.newSpells[0]].icon + ' ' + SPELLS[N.newSpells[0]].name : N.boss ? '👹 Boss' : MODES[N.mode].icon + ' ' + MODES[N.mode].name;
    return `<div class="${k ? '' : 'now'} ${N.boss ? 'boss' : ''}"><b>${n}</b>${what}</div>`;
  }).join('');
  drawToday();
  show('levels');
  audio.setMode('menu');
  Platform.gameplayStop();
  if (giftReady(save)) showGift();
}

function drawRank(name, bar, next) {
  const r = rankOf(save.xp);
  $(name).textContent = '🎖️ ' + r.name;
  $(bar).style.width = Math.round(r.part * 100) + '%';
  $(next).textContent = r.next ? `${r.next.name}: ${r.next.xp - save.xp} honour to go` : 'Highest rank';
}

function drawToday() {
  const locked = save.best < 1, won = dailyWon(save), ready = giftReady(save);
  $('dailyText').textContent = locked ? 'Opens after your first victory.' : won ? `Won today ${'★'.repeat(save.daily.best)}. A new map in ${hoursLeft()}.` : `One map for every player today. Win ${DAILY_REWARD} scrolls.`;
  $('dailyBtn').textContent = won ? 'Fight again' : 'Fight';
  $('dailyBtn').classList.toggle('disabled', locked);
  $('dailyBtn').classList.toggle('primary', !locked && !won);
  $('dailyCard').classList.toggle('hot', !locked && !won);
  $('giftText').textContent = ready ? `${GIFTS[save.gift.step % GIFTS.length]} scroll${GIFTS[save.gift.step % GIFTS.length] > 1 ? 's' : ''} waiting for you.` : locked ? 'Opens after your first victory.' : `Next gift in ${hoursLeft()}.`;
  $('giftBtn').textContent = ready ? 'Open' : 'Look';
  $('giftBtn').classList.toggle('primary', ready);
  $('giftCard').classList.toggle('hot', ready);
  $('taskTime').textContent = 'new in ' + hoursLeft();
  $('taskList').innerHTML = tasksToday(save).map((t) => `<div class="task ${t.paid ? 'ok' : ''}"><span>${t.paid ? '✔ ' : ''}${t.text}</span><span>${t.paid ? '+1 📜' : t.got + '/' + t.n}</span><div class="xpbar"><i style="width:${Math.round(t.got / t.n * 100)}%"></i></div></div>`).join('');
}

function showGift() {
  const ready = giftReady(save), at = save.gift.step % GIFTS.length;
  $('giftRow').innerHTML = GIFTS.map((n, k) => `<div class="${k < at ? 'got' : k === at && ready ? 'now' : ''}">Day ${k + 1}<b>${k === 6 ? '👑' : '📜'}</b>${k < at ? '✔' : '+' + n}</div>`).join('');
  $('giftMsg').textContent = ready ? 'Scrolls pay for studies at the Royal Academy. Missing a day never sends you back.' : `Next gift in ${hoursLeft()}.`;
  $('giftClaim').textContent = ready ? 'Take it' : 'Close';
  show('gift');
}
function takeGift() {
  const n = claimGift(save);
  hide('gift');
  if (!n) { audio.play('click'); return; }
  persist(); audio.play('victory');
  if (screen === 'levels') drawToday();
  setHint(`+${n} scroll${n > 1 ? 's' : ''}! Spend them at the Royal Academy.`, 4);
}

function showResearch(from) {
  hideAllScreens();
  screen = 'research';
  researchReturn = from;
  renderResearch();
  show('research');
}
let researchReturn = 'title';

function renderResearch() {
  const pts = researchPoints();
  $('rpoints').textContent = pts.free;
  const grid = $('resGrid');
  grid.innerHTML = '';
  for (const r of RESEARCH) {
    const rank = save.research[r.id] || 0;
    const max = r.costs.length;
    const cost = r.costs[rank];
    const card = el('div', 'res-card');
    card.innerHTML = `<h3>${r.name}</h3><p>${r.desc}</p><div class="row"><div class="pips">${r.costs.map((_, k) => `<span class="pip ${k < rank ? 'on' : ''}"></span>`).join('')}</div></div>`;
    const b = el('button', 'btn small' + (rank < max && pts.free >= cost ? ' primary' : ' disabled'), rank >= max ? 'Maxed' : `Study · ${cost}📜`);
    b.onclick = () => {
      if (rank >= max || pts.free < cost) { audio.play('deny'); return; }
      save.research[r.id] = rank + 1; persist(); audio.play('upgrade'); renderResearch();
    };
    card.querySelector('.row').appendChild(b);
    grid.appendChild(card);
  }
  const looks = $('looks');
  looks.innerHTML = '';
  for (const c of castleLooks(save)) {
    const hex = (v) => '#' + v.toString(16).padStart(6, '0');
    const b = el('button', 'look' + (save.castle === c.id ? ' on' : '') + (c.open ? '' : ' shut'), `<i style="background:linear-gradient(135deg, ${hex(c.a)} 55%, ${hex(c.b)} 55%)"></i>${c.open ? c.name : '🔒 ' + c.rank}`);
    b.onclick = () => { if (!c.open) { audio.play('deny'); return; } save.castle = c.id; persist(); audio.play('click'); renderResearch(); };
    looks.appendChild(b);
  }
}

function showSettings(from) {
  settingsReturn = from;
  hide(from);
  const st = save.settings;
  const bind = (id, key, scale = 100) => {
    const input = $(id), out = $(id + 'V');
    input.value = Math.round(st[key] * scale);
    out.textContent = input.value;
    input.oninput = () => {
      st[key] = input.value / scale; out.textContent = input.value; applySettings();
      if (key === 'sfx') audio.play('click');
      if (key === 'shake') fx.addTrauma(0.4);
    };
    input.onchange = persist;
  };
  bind('setMusic', 'music'); bind('setSfx', 'sfx'); bind('setShake', 'shake');
  $('setFlash').checked = st.reduceFlash;
  $('setFlash').onchange = () => { st.reduceFlash = $('setFlash').checked; applySettings(); persist(); };
  show('settings');
}
let settingsReturn = 'title';

function applySettings() {
  const st = save.settings;
  audio.setVolume('music', st.music);
  audio.setVolume('sfx', st.sfx);
  fx.settings.shake = st.shake;
  fx.settings.reduceFlash = st.reduceFlash;
}

// Build realm n (deterministic per campaign seed). The briefing only appears when there is something new to show.
function startSector(n) { startBattle(generateSector(save.seed, n)); }
function startDaily() { startBattle(dailyLevel(save)); }
const again = () => (game.L.daily ? startDaily() : startSector(game.sector));

function startBattle(L) {
  hideAllScreens(); closeMenu(); setHint('');
  if (game) game.dispose();
  const n = L.sector;
  game = new Game(L);
  const list = $('introList');
  list.innerHTML = '';
  for (const t of L.newTowers) list.appendChild(el('div', 'intro-item', `<img alt="" src="${icons.tower[t]}"><div><b>${TOWERS[t].name}<span class="tag">NEW TOWER</span></b><span class="muted">${TOWERS[t].desc}</span></div>`));
  for (const id of L.newSpells) { const sp = SPELLS[id]; list.appendChild(el('div', 'intro-item', `<div style="font-size:44px;width:64px;text-align:center">${sp.icon}</div><div><b>${sp.name}<span class="tag">NEW ABILITY</span></b><span class="muted">${sp.desc}</span></div>`)); }
  if (n > 1) for (const type of L.intro) list.appendChild(el('div', 'intro-item', `<img alt="" src="${icons.enemy[type]}"><div><b>${ENEMIES[type].name}<span class="tag" style="background:#ff8a7a">ENEMY</span></b><span class="muted">${ENEMIES[type].desc}</span></div>`));
  if (!list.children.length || save.best >= n) { deploy(); return; }
  $('introNum').textContent = `Realm ${n} · ${biomeTag(L)} · ${modeTag(L)}`;
  $('introName').textContent = L.name;
  $('introDesc').textContent = L.desc;
  screen = 'intro';
  show('intro');
  audio.setMode('menu');
}

function deploy() {
  hide('intro');
  show('hud');
  buildSpellButtons();
  game.hud = {};
  game.speed = game.tutorial === 0 ? 1 : lastSpeed;
  $('speedBtn').textContent = game.speed + 'x';
  drawBoonBar();
  screen = 'playing';
  audio.setMode('game');
  Platform.gameplayStart();
  tell('level_started');
  if (game.tutorial === 0) game.tutorialHint();
  else banner(game.L.daily ? 'Battle of the day' : 'Realm ' + game.sector, game.L.daily ? modeTag(game.L) : game.L.name);
}

function pauseGame() {
  if (screen !== 'playing') return;
  closeMenu();
  screen = 'paused';
  show('pause');
  audio.setCombat(false);
  Platform.gameplayStop();
}
function resumeGame() {
  hide('pause'); hide('settings');
  screen = 'playing';
  if (game.sim.queue.length || game.sim.enemies.length) audio.setCombat(true);
  Platform.gameplayStart();
}

function showResult() {
  const s = game.sim, L = game.L, n = game.sector, daily = !!L.daily;
  screen = 'result';
  closeMenu(); setHint(''); hide('boon');
  Platform.gameplayStop();
  const win = s.over === 'victory';
  const stars = win ? starsForLives(s.lives, s.maxLives) : 0;
  const prev = daily ? 0 : save.sectorStars[n] || 0;
  let record = false, scrolls = 0, prize = 0;
  if (win && daily) prize = finishDaily(save, stars);
  if (win && !daily) {
    if (stars > prev) { scrolls = stars - prev; save.sectorStars[n] = stars; save.starTotal += scrolls; }
    if (n > save.best) { save.best = n; record = n > 1; }
    if (n >= save.sector) save.sector = n + 1;
    save.history = [{ n, name: L.name, biome: L.biome, mode: L.mode, stars: Math.max(stars, prev) }, ...save.history.filter((h) => h.n !== n)].slice(0, 12);
    if (n === 1) save.tutorialDone = true;
  }
  const was = rankOf(save.xp), xp = battleXp(s, win, stars, n), ranks = addXp(save, xp);
  const st = s.stats;
  const tasks = addTasks(save, { win: win ? 1 : 0, kill: st.kills, early: st.early, meteor: st.meteors, build: st.built, up: st.upgrades, perfect: st.perfect, boon: game.boonCount || 0 });
  persist();
  if (win) Platform.happytime();
  tell(win ? 'level_completed' : 'level_failed');

  $('resultTitle').textContent = win ? (daily ? 'Battle of the day won!' : `Realm ${n} defended!`) : 'The castle has fallen';
  const starsEl = $('resultStars');
  starsEl.innerHTML = win ? [0, 1, 2].map((k) => `<span class="${k < stars ? 'star-on' : 'star-off'}">★</span>`).join('') : '<span class="show" style="transform:none">💥</span>';
  if (win) [0, 1, 2].forEach((k) => setTimeout(() => { const sp = starsEl.children[k]; if (!sp) return; sp.classList.add('show'); if (k < stars) audio.play('star'); }, 350 + k * 320));
  const next = win && !daily ? generateSector(save.seed, n + 1) : null;
  const left = Math.max(1, s.totalWaves - s.wave + 1);
  $('resultMsg').textContent = next ? (next.newTowers.length ? `Next realm unlocks the ${TOWERS[next.newTowers[0]].name}!` : `Next: ${next.name}, ${BIOMES[next.biome].name} · ${MODES[next.mode].name}${next.boss ? ' · Boss' : ''}`)
    : win ? `A new map waits in ${hoursLeft()}.` : left <= 2 ? `So close! Only ${left === 1 ? 'the last wave' : left + ' waves'} left.` : `You held out until wave ${s.wave} of ${s.totalWaves}. You still earned honour.`;
  const lines = [];
  for (const r of ranks) lines.push(`<span class="up">🎖️ New rank: ${r.name}! +${r.scrolls} 📜${r.look ? ' and new castle colours' : ''}</span>`);
  if (record) lines.push('<span class="win">🏆 Your furthest realm yet</span>');
  if (scrolls) lines.push(`<span class="win">+${scrolls} 📜 for stars</span>`);
  if (prize) lines.push(`<span class="win">+${prize} 📜 for the battle of the day</span>`);
  for (const t of tasks.done) lines.push(`<span class="win">✔ ${t.text}: +1 📜</span>`);
  if (tasks.all) lines.push('<span class="up">All three tasks done: +2 📜</span>');
  $('earned').innerHTML = lines.join('');
  // The honour bar fills from where it was.
  $('resBar').style.transition = 'none'; $('resBar').style.width = (ranks.length ? 0 : Math.round(was.part * 100)) + '%'; void $('resBar').offsetWidth; $('resBar').style.transition = '';
  $('resRank').textContent = '🎖️ ' + rankOf(save.xp).name;
  $('resXp').textContent = `+${xp} honour`;
  setTimeout(() => { $('resBar').style.width = Math.round(rankOf(save.xp).part * 100) + '%'; }, 500);
  $('resultStats').innerHTML = `<span>Raiders defeated</span><span>${st.kills}</span><span>Perfect waves</span><span>${st.perfect}/${s.totalWaves}</span><span>Lives left</span><span>${s.lives}/${s.maxLives}</span>`;
  $('resNext').classList.toggle('hidden', !win || daily);
  $('resNext').textContent = `Realm ${n + 1} ▶`;
  $('resRetry').textContent = win ? '↻ Replay' : '↻ Retry';
  $('resRetry').classList.toggle('primary', !win);
  const free = researchPoints().free;
  $('resStudy').classList.toggle('hidden', free < 1);
  $('resStudy').textContent = `📜 Study (${free})`;
  hide('hud');
  show('result');
}

let adBusy = false, adOpen = false, away = false, prerollDue = !!(portal && portal.preroll);
const hush = () => audio.setPaused(adOpen || away || !!(portal && portal.held));
const tell = (name) => { if (portal && portal.tell) portal.tell(name); };
const progress = (p, text) => { setLoad(p, text); if (portal && portal.progress) portal.progress(p); };
async function withAd(fn) {
  if (adBusy) return; // a second press while the ad is loading
  adBusy = true;
  await Platform.midgameAd({
    onPause: () => { adOpen = true; pauseGame(); hush(); },
    onResume: () => { adOpen = false; hush(); },
  });
  adBusy = false;
  fn();
}
// Portals with an ad before the game show it after the first press of Play.
function play() {
  const go = () => (save.best === 0 && !save.tutorialDone && portal && portal.preroll ? startSector(1) : showLevels());
  if (!prerollDue) return go();
  prerollDue = false;
  withAd(go);
}
// Leaving the game pauses and mutes it, also when the player only clicks beside it.
function leave(gone) { away = gone; if (gone) pauseGame(); hush(); }

// =====================================================================
// Input: tap to select, drag to pan, wheel/pinch to zoom.
const pointers = new Map();
let drag = null, pinch = null;

function setupInput(canvas) {
  canvas.addEventListener('contextmenu', (e) => e.preventDefault());
  canvas.addEventListener('pointerdown', (e) => {
    audio.init();
    canvas.setPointerCapture(e.pointerId);
    pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
    if (pointers.size === 1) drag = { x: e.clientX, y: e.clientY, sx: e.clientX, sy: e.clientY, moved: false };
    if (pointers.size === 2) {
      const [a, b] = [...pointers.values()];
      pinch = { d: Math.hypot(a.x - b.x, a.y - b.y), zoom: world.zoom };
      drag = null;
    }
  });
  canvas.addEventListener('pointermove', (e) => {
    if (pointers.has(e.pointerId)) pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
    if (pinch && pointers.size === 2) {
      const [a, b] = [...pointers.values()];
      world.zoom = clamp(pinch.zoom * Math.hypot(a.x - b.x, a.y - b.y) / pinch.d, 1, 2.2);
      positionMenu();
      return;
    }
    if (drag) {
      if (!drag.moved && Math.hypot(e.clientX - drag.sx, e.clientY - drag.sy) > 8) drag.moved = true;
      if (drag.moved && screen === 'playing') {
        const k = (2 * (world.baseDist / world.zoom) * Math.tan(THREE.MathUtils.degToRad(world.camera.fov / 2))) / window.innerHeight;
        world.pan.x -= (e.clientX - drag.x) * k;
        world.pan.y -= (e.clientY - drag.y) * k / Math.sin(world.tilt);
        positionMenu();
      }
      drag.x = e.clientX; drag.y = e.clientY;
    } else if (game && screen === 'playing' && game.armed === 'airstrike' && e.pointerType === 'mouse') {
      const p = world.pick(e.clientX, e.clientY);
      if (p) { world.marker.visible = true; const w = toWorld(p.x, p.y); world.marker.position.set(w.x, 0.16, w.z); world.marker.scale.setScalar(SPELLS.airstrike.radius * game.sim.mods.meteorR); }
    }
  });
  const up = (e) => {
    pointers.delete(e.pointerId);
    if (pointers.size < 2) pinch = null;
    if (drag && !drag.moved && e.type === 'pointerup') tap(e.clientX, e.clientY);
    drag = null;
  };
  canvas.addEventListener('pointerup', up);
  canvas.addEventListener('pointercancel', up);
  canvas.addEventListener('wheel', (e) => {
    if (screen !== 'playing') return;
    e.preventDefault();
    world.zoom = clamp(world.zoom * (e.deltaY > 0 ? 0.9 : 1.1), 1, 2.2);
    positionMenu();
  }, { passive: false });
}

function tap(x, y) {
  if (!game || screen !== 'playing') return;
  const p = world.pick(x, y);
  if (game.armed === 'airstrike') {
    if (p && p.x > -0.5 && p.y > -0.5 && p.x < 19.5 && p.y < 10.5 && game.sim.castAirstrike(p.x, p.y)) {
      game.armed = null;
      setHint('');
      if (game.tutorial === 5) { game.tutorial = 6; game.tutorialHint(); }
    }
    return;
  }
  if (!p) { closeMenu(); return; }
  let best = -1, bd = 0.62;
  game.L.pads.forEach(([px, py], i) => {
    const d = Math.max(Math.abs(px - p.x), Math.abs(py - p.y));
    if (d < bd) { bd = d; best = i; }
  });
  if (best >= 0 && best !== game.selected) selectPad(best);
  else closeMenu();
}

function setupKeys() {
  window.addEventListener('keydown', (e) => {
    audio.init();
    if ([' ', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'].includes(e.key)) e.preventDefault();
    if (e.repeat) return;
    const k = e.key.toLowerCase();
    if (screen === 'playing') {
      if (k === 'escape') { if (game.armed) { game.armed = null; world.marker.visible = false; } else if (game.selected >= 0) closeMenu(); else pauseGame(); return; }
      if (k === 'p') return pauseGame();
      if (k === ' ') return callWave();
      if (k === 'f') return cycleSpeed();
      if (k === 'q') return armSpell('airstrike');
      if (k === 'w') return armSpell('empblast');
      if (game.selected >= 0) {
        const t = game.sim.towers[game.selected];
        if (!t && k >= '1' && k <= '5') return tryBuild(game.selected, TOWER_ORDER[+k - 1]);
        if (t && k === 'u') { if (game.sim.upgrade(game.selected)) refreshMenu(); else audio.play('deny'); return; }
        if (t && k === 's') { game.sim.sell(game.selected); closeMenu(); return; }
        if (t && k === 't') { game.sim.cycleMode(game.selected); refreshMenu(); return; }
      }
    } else if (screen === 'boon' && k >= '1' && k <= '3') { const id = game.offer && game.offer[+k - 1]; if (id) pickBoon(id, $('boonRow').children[+k - 1]);
    } else if (screen === 'paused' && (k === 'escape' || k === 'p')) {
      if (isShown('settings')) { hide('settings'); persist(); show('pause'); } else resumeGame();
    } else if (screen === 'intro' && (k === 'enter' || k === ' ')) deploy();
  });
}

function callWave() {
  if (!game || screen !== 'playing') return;
  const s = game.sim;
  if (!s.canCallWave()) { audio.play('deny'); return; }
  const bonus = s.callWave();
  if (bonus > 0) { game.floatAt('+' + bonus + ' early', world.gates[0].position.clone().setY(1), 'big'); bump('goldStat'); }
}

function cycleSpeed() {
  game.speed = game.speed === 1 ? 2 : game.speed === 2 ? 3 : 1;
  lastSpeed = game.speed;
  $('speedBtn').textContent = game.speed + 'x';
  audio.play('click');
}

function wireButtons() {
  const on = (id, fn) => $(id).addEventListener('click', (e) => { e.stopPropagation(); audio.init(); fn(); });
  on('playBtn', () => { audio.play('click'); play(); });
  on('deployBtn', () => { audio.play('click'); startSector(save.sector); });
  on('researchBtn', () => { audio.play('click'); showResearch('title'); });
  on('settingsBtn', () => { audio.play('click'); showSettings('title'); });
  on('levelsBack', () => { audio.play('click'); showTitle(); });
  on('levelsResearch', () => { audio.play('click'); showResearch('levels'); });
  on('resBack', () => { audio.play('click'); researchReturn === 'levels' ? showLevels() : showTitle(); });
  on('resReset', () => { save.research = {}; persist(); audio.play('sell'); renderResearch(); });
  on('setBack', () => {
    persist(); audio.play('click'); hide('settings');
    if (settingsReturn === 'pause') show('pause'); else show('title');
  });
  on('introGo', () => { audio.play('click'); deploy(); });
  on('pauseBtn', () => { audio.play('click'); pauseGame(); });
  on('resumeBtn', () => { audio.play('click'); resumeGame(); });
  on('restartBtn', () => { withAd(again); });
  on('pauseSettings', () => { audio.play('click'); showSettings('pause'); });
  on('quitBtn', () => { audio.play('click'); showLevels(); });
  on('speedBtn', cycleSpeed);
  on('waveBtn', callWave);
  on('resMenu', () => { audio.play('click'); showLevels(); });
  on('resStudy', () => { audio.play('click'); showResearch('levels'); });
  on('dailyBtn', () => { if (save.best < 1) { audio.play('deny'); return; } audio.play('click'); startDaily(); });
  on('giftBtn', () => { audio.play('click'); showGift(); });
  on('giftClaim', takeGift);
  on('resRetry', () => { withAd(again); });
  on('resNext', () => { const n = game.sector + 1; withAd(() => startSector(n)); });
  document.addEventListener('visibilitychange', () => { if (portal) leave(document.hidden); else if (document.hidden) pauseGame(); });
  if (portal) {
    window.addEventListener('blur', () => leave(true));
    window.addEventListener('focus', () => leave(false));
  }
  window.addEventListener('resize', () => positionMenu());
}

// =====================================================================
async function boot() {
  if (matchMedia('(pointer: coarse)').matches) document.body.classList.add('touch');
  progress(5, 'Summoning the royal court…');
  const sdkReady = Platform.init();
  if (portal && portal.first) { await sdkReady; document.body.classList.remove('waiting'); }
  if (portal && 'onHold' in portal) { portal.onHold = (stop) => { if (stop) pauseGame(); hush(); }; hush(); }
  world = new World($('scene'));
  fx = new FX(world.scene, world.camera);
  floaters = new Floaters($('overlay'));
  progress(15, 'Raising the castle walls…');
  icons = await renderIcons((k) => progress(15 + k * 60));
  progress(80, 'Sounding the horns…');
  await sdkReady;
  Platform.loadingStart();
  // Reload the save now that the SDK storage backend may be live.
  Object.assign(save, loadSave());
  applySettings();
  setupInput(world.renderer.domElement);
  setupKeys();
  wireButtons();
  world.renderer.domElement.addEventListener('webglcontextlost', (e) => e.preventDefault());
  const timer = new THREE.Timer();
  timer.connect(document);
  world.renderer.setAnimationLoop((ts) => {
    timer.update(ts);
    if (adOpen) return; // the picture stands still behind an ad
    const realDt = Math.min(timer.getDelta(), 0.1);
    if (game) game.update(realDt);
    fx.shakeOffset(realDt, world.shakeOffset);
    world.tick(realDt);
    world.watch(realDt);
    world.updateCamera();
    world.render();
  });
  progress(100, 'Ready!');
  Platform.loadingStop();
  hide('loading');
  // A new player lands straight in the first battle. Everyone else gets the title screen.
  if (save.best === 0 && !save.tutorialDone && !(portal && portal.preroll)) { startSector(1); banner('Tiny Bastion', 'Protect the castle!'); } else showTitle();
  requestAnimationFrame(() => tell('game_ready'));
  window.__tf = { get game() { return game; }, fx, world, save, startSector, showResult, generateSector };
}

boot();
