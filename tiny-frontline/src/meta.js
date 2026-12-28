// Everything that lives between battles: ranks, the daily gift, the daily battle and the three daily tasks.
// Pure data (no DOM), so tools/meta_test.mjs can check it.
import { RANKS, GIFTS, TASKS, DAILY_REWARD, CASTLE_LOOKS } from './data.js';
import { today } from './save.js';
import { hash, rng, generateSector } from './gen.js';

export function rankOf(xp) {
  let i = 0;
  while (i < RANKS.length - 1 && xp >= RANKS[i + 1].xp) i++;
  const cur = RANKS[i], next = RANKS[i + 1] || null;
  return { i, name: cur.name, next, from: cur.xp, part: next ? (xp - cur.xp) / (next.xp - cur.xp) : 1 };
}

// Honour for a battle: losing still moves the player forward.
export const battleXp = (sim, win, stars, sector) => Math.round(sim.wave * 3 + sim.stats.kills * 0.15 + (win ? 25 + stars * 8 + Math.min(40, sector * 2) : 0));

// Adds honour and pays for every rank passed. Returns the new ranks.
export function addXp(save, amount) {
  const before = rankOf(save.xp).i;
  save.xp += amount;
  const after = rankOf(save.xp).i, up = [];
  for (let k = before + 1; k <= after; k++) { save.bonus += RANKS[k].scrolls || 0; up.push(RANKS[k]); }
  return up;
}

export function castleLooks(save) {
  const r = rankOf(save.xp).i;
  return Object.keys(CASTLE_LOOKS).map((id) => {
    const at = RANKS.findIndex((k) => k.look === id);
    return { id, ...CASTLE_LOOKS[id], open: at < 0 || r >= at, rank: at < 0 ? null : RANKS[at].name };
  });
}

// ---------------- daily gift ----------------
export const giftReady = (save, day = today()) => save.best > 0 && save.gift.day !== day;
export function claimGift(save, day = today()) {
  if (!giftReady(save, day)) return 0;
  const n = GIFTS[save.gift.step % GIFTS.length];
  save.bonus += n;
  save.gift = { step: save.gift.step + 1, day };
  return n;
}

// ---------------- daily battle: the same map for everyone, sized to the player's own progress ----------------
export function dailyLevel(save, day = today()) {
  const seed = hash(...[...day].map((c) => c.charCodeAt(0)));
  const n = Math.max(2, Math.min(save.best + 1, 30));
  const L = generateSector(seed, n);
  L.daily = true;
  L.name = 'Battle of the Day';
  L.intro = []; L.newTowers = []; L.newSpells = [];
  return L;
}
export const dailyWon = (save, day = today()) => save.daily.day === day && save.daily.won;
export function finishDaily(save, stars, day = today()) {
  const first = !dailyWon(save, day);
  const best = save.daily.day === day ? save.daily.best : 0;
  save.daily = { day, won: true, best: Math.max(best, stars), wins: save.daily.wins + (first ? 1 : 0) };
  if (first) save.bonus += DAILY_REWARD;
  return first ? DAILY_REWARD : 0;
}

// ---------------- three tasks a day ----------------
export function tasksToday(save, day = today()) {
  if (save.tasks.day !== day || save.tasks.list.length !== 3) {
    const r = rng(hash(save.seed, ...[...day].map((c) => c.charCodeAt(0))));
    const pool = TASKS.slice(), list = [];
    while (list.length < 3) list.push({ id: pool.splice(Math.floor(r() * pool.length), 1)[0].id, got: 0, paid: false });
    save.tasks = { day, list, all: false };
  }
  return save.tasks.list.map((t) => ({ ...TASKS.find((x) => x.id === t.id), ...t }));
}
// counts: { win: 1, kill: 34, ... } from one battle. Pays a scroll per finished task and 2 more for all three.
export function addTasks(save, counts, day = today()) {
  tasksToday(save, day);
  const done = [];
  for (const t of save.tasks.list) {
    const def = TASKS.find((x) => x.id === t.id);
    if (!def || t.paid) continue;
    t.got = Math.min(def.n, t.got + (counts[t.id] || 0));
    if (t.got >= def.n) { t.paid = true; save.bonus += 1; done.push(def); }
  }
  let all = false;
  if (!save.tasks.all && save.tasks.list.every((t) => t.paid)) { save.tasks.all = true; save.bonus += 2; all = true; }
  return { done, all };
}

export function hoursLeft(d = new Date()) {
  const end = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 1);
  const m = Math.max(1, Math.round((end - d) / 60000));
  return m >= 60 ? Math.round(m / 60) + ' h' : m + ' min';
}
