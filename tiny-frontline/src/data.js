// Pure game data: no three.js, no DOM. Units: cells and seconds.
export const COLS = 20;
export const ROWS = 11;
export const START_LIVES = 20;
export const SELL_REFUND = 0.7;
export const WAVE_COUNTDOWN = 18;
export const EARLY_CALL_GOLD_PER_SEC = 3;

// dmgType: 'phys' is reduced by armor, 'magic' and 'pierce' ignore it.
export const TOWERS = {
  rifle: {
    name: 'Archer Tower', short: 'Archers', icon: '🏹', cost: 70, unlock: 1,
    desc: 'Rapid arrows at one target. Hits ground and air.',
    targets: 'both', dmgType: 'phys', proj: 'bullet',
    levels: [
      { dmg: 8,  rate: 2.2, range: 2.4, upgrade: 60 },
      { dmg: 13, rate: 2.6, range: 2.6, upgrade: 110 },
      { dmg: 20, rate: 3.2, range: 2.9 },
    ],
  },
  artillery: {
    name: 'Cannon Bastion', short: 'Cannon', icon: '💣', cost: 120, unlock: 1,
    desc: 'Slow cannonballs that splash a crowd. Ground only.',
    targets: 'ground', dmgType: 'phys', proj: 'shell',
    levels: [
      { dmg: 30, rate: 0.55, range: 3.3, splash: 0.9, upgrade: 110 },
      { dmg: 52, rate: 0.6,  range: 3.6, splash: 1.05, upgrade: 180 },
      { dmg: 90, rate: 0.65, range: 4.0, splash: 1.2 },
    ],
  },
  emp: {
    name: 'Frost Spire', short: 'Frost', icon: '❄️', cost: 100, unlock: 2,
    desc: 'Icy pulses that slow everything nearby. Ignores armor.',
    targets: 'both', dmgType: 'magic', proj: 'pulse',
    levels: [
      { dmg: 5,  rate: 0.85, range: 1.9, slow: 0.35, slowTime: 1.5, upgrade: 90 },
      { dmg: 9,  rate: 0.9,  range: 2.1, slow: 0.45, slowTime: 1.6, upgrade: 140 },
      { dmg: 15, rate: 1.0,  range: 2.3, slow: 0.55, slowTime: 1.8 },
    ],
  },
  tank: {
    name: 'Ballista', short: 'Ballista', icon: '🎯', cost: 150, unlock: 3,
    desc: 'Huge bolts that pierce armor. Ground only.',
    targets: 'ground', dmgType: 'pierce', proj: 'apshell',
    levels: [
      { dmg: 45,  rate: 0.8, range: 2.7, upgrade: 130 },
      { dmg: 80,  rate: 0.9, range: 2.9, upgrade: 200 },
      { dmg: 140, rate: 1.0, range: 3.2 },
    ],
  },
  sam: {
    name: 'Arcane Spire', short: 'Arcane', icon: '🔮', cost: 110, unlock: 4,
    desc: 'Homing arcane bolts that shred flyers. Air only.',
    targets: 'air', dmgType: 'phys', proj: 'missile',
    levels: [
      { dmg: 28, rate: 1.4, range: 3.6, upgrade: 100 },
      { dmg: 48, rate: 1.7, range: 3.9, upgrade: 160 },
      { dmg: 80, rate: 2.0, range: 4.3, missiles: 2 },
    ],
  },
};
export const TOWER_ORDER = ['rifle', 'artillery', 'emp', 'tank', 'sam'];
export const TARGET_MODES = ['first', 'last', 'strongest', 'closest'];

// Each enemy counters one lazy build (tower-defense skill, step 2).
export const ENEMIES = {
  inf:    { name: 'Raider',        hp: 34,   speed: 0.75, armor: 0,   bounty: 5,   lives: 1, desc: 'Rebel foot soldier with a club.' },
  mech:   { name: 'Berserker',     hp: 70,   speed: 0.68, armor: 0.1, bounty: 8,   lives: 1, desc: 'Tougher raider with an axe and shoulder plates.' },
  recon:  { name: 'Wolf Rider',    hp: 45,   speed: 1.6,  armor: 0,   bounty: 7,   lives: 1, desc: 'Very fast. Punishes slow towers.' },
  apc:    { name: 'War Wagon',     hp: 140,  speed: 0.9,  armor: 0.4, bounty: 14,  lives: 2, desc: 'Armored. Releases 3 raiders when destroyed.', spawnOnDeath: { type: 'inf', count: 3 } },
  medic:  { name: 'Shaman',        hp: 110,  speed: 0.8,  armor: 0.2, bounty: 15,  lives: 1, desc: 'Heals nearby raiders. Kill it first!', heal: { radius: 1.6, perSec: 0.06 } },
  tank:   { name: 'Battering Ram', hp: 260,  speed: 0.6,  armor: 0.6, bounty: 22,  lives: 2, desc: 'Heavy armor. Use Frost Spires or Ballistas.' },
  heli:   { name: 'Fire Drake',    hp: 110,  speed: 0.95, armor: 0,   bounty: 14,  lives: 1, fly: true, desc: 'Flies straight to your castle. Archers, Frost and Arcane Spires can hit it.' },
  jet:    { name: 'Giant Bat',     hp: 60,   speed: 2.0,  armor: 0,   bounty: 12,  lives: 1, fly: true, desc: 'Extremely fast flyer.' },
  boss:   { name: 'Stone Golem',   hp: 1100, speed: 0.36, armor: 0.5, bounty: 200, lives: 10, boss: true, desc: 'Boss. Massive armor and health.' },
};

export const SPELLS = {
  airstrike: { name: 'Meteor', icon: '☄️', cooldown: 40, dmg: 160, radius: 1.6, unlock: 1, desc: 'Tap the map to drop a meteor on an area.' },
  empblast:  { name: 'Frost Nova', icon: '🌀', cooldown: 60, stun: 3.0, unlock: 5, desc: 'Freezes every enemy for 3 seconds.' },
};

// Waves: "type*count@spacing[~delayBefore][:pathIndex]" groups separated by commas.
// Levels are generated per sector by src/gen.js (endless campaign).

export const RESEARCH = [
  { id: 'rifle',     name: 'Fletching',         desc: '+15% Archer Tower damage per rank.', costs: [1, 2, 3, 4, 6], tower: 'rifle', dmgPer: 0.15 },
  { id: 'artillery', name: 'Black Powder',      desc: '+15% Cannon damage per rank.', costs: [1, 2, 3, 4, 6], tower: 'artillery', dmgPer: 0.15 },
  { id: 'emp',       name: 'Deep Frost',        desc: '+15% Frost Spire damage and slow time per rank.', costs: [1, 2, 3, 4, 6], tower: 'emp', dmgPer: 0.15 },
  { id: 'tank',      name: 'Steel Bolts',       desc: '+15% Ballista damage per rank.', costs: [1, 2, 3, 4, 6], tower: 'tank', dmgPer: 0.15 },
  { id: 'sam',       name: 'Runecraft',         desc: '+15% Arcane Spire damage per rank.', costs: [1, 2, 3, 4, 6], tower: 'sam', dmgPer: 0.15 },
  { id: 'gold',      name: 'Royal Treasury',         desc: '+50 starting gold per rank.', costs: [2, 3, 5, 7] },
  { id: 'lives',     name: 'Stone Walls',       desc: '+5 lives per rank.', costs: [2, 4, 6] },
  { id: 'air',       name: 'Star Lore',         desc: 'Meteor: -25% cooldown and +25% damage per rank.', costs: [2, 3, 5] },
  { id: 'logistics', name: 'Guild Masons',      desc: 'All towers cost 8% less per rank.', costs: [3, 6] },
];

export function starsForLives(lives, maxLives) {
  const ratio = lives / maxLives;
  if (ratio >= 0.9) return 3;
  if (ratio >= 0.5) return 2;
  return 1;
}

// Royal Blessings: after waves 1, 3, 5... the player picks one of three. They last for one battle.
// rar: 0 common, 1 rare, 2 epic. tower: only offered once that tower is unlocked. max: how often it can be taken.
export const BOONS = {
  arrows:  { name: 'Sharp Arrows',   icon: '🏹', rar: 0, max: 3, tower: 'rifle',     desc: 'Archer Towers deal 25% more damage.', dmg: ['rifle', 0.25] },
  powder:  { name: 'Hot Powder',     icon: '💣', rar: 0, max: 3, tower: 'artillery', desc: 'Cannons deal 25% more damage.', dmg: ['artillery', 0.25] },
  frost:   { name: 'Bitter Cold',    icon: '❄️', rar: 0, max: 3, tower: 'emp',       desc: 'Frost Spires deal 40% more damage.', dmg: ['emp', 0.4] },
  bolts:   { name: 'Heavy Bolts',    icon: '🎯', rar: 0, max: 3, tower: 'tank',      desc: 'Ballistas deal 25% more damage.', dmg: ['tank', 0.25] },
  runes:   { name: 'Storm Runes',    icon: '🔮', rar: 0, max: 3, tower: 'sam',       desc: 'Arcane Spires deal 25% more damage.', dmg: ['sam', 0.25] },
  cart:    { name: 'Treasure Cart',  icon: '💰', rar: 0, max: 9, desc: 'Gold arrives right now.', gold: true },
  well:    { name: 'Healing Well',   icon: '❤️', rar: 0, max: 9, desc: 'Win back 5 lives.', lives: 5 },
  eyes:    { name: 'Eagle Eyes',     icon: '🦅', rar: 0, max: 3, desc: 'Every tower sees 10% further.', add: ['range', 0.1] },
  drums:   { name: 'War Drums',      icon: '🥁', rar: 1, max: 3, desc: 'Every tower attacks 15% faster.', add: ['rate', 0.15] },
  tax:     { name: 'Royal Tax',      icon: '👑', rar: 1, max: 3, desc: 'Kills pay 25% more gold.', add: ['bounty', 0.25] },
  masons:  { name: 'Cheap Stone',    icon: '🧱', rar: 1, max: 2, desc: 'Towers and upgrades cost 12% less.', cost: 0.88 },
  stars:   { name: 'Falling Stars',  icon: '☄️', rar: 1, max: 2, desc: 'Meteor returns 35% sooner and hits a wider area.', meteor: true },
  lucky:   { name: 'Lucky Strike',   icon: '🍀', rar: 1, max: 2, desc: '10% of hits deal triple damage.', add: ['crit', 0.1] },
  builder: { name: 'Master Builder', icon: '🔨', rar: 1, max: 9, desc: 'Two of your towers level up for free.', free: 2 },
  twin:    { name: 'Twin Arrows',    icon: '🎇', rar: 2, max: 2, tower: 'rifle',     desc: 'Archers shoot one more enemy with every volley.', add: ['multi', 1] },
  fire:    { name: 'Burning Shells', icon: '🔥', rar: 2, max: 2, tower: 'artillery', desc: 'Cannonballs set enemies on fire.', add: ['burn', 0.5] },
  deep:    { name: 'Deep Freeze',    icon: '🧊', rar: 2, max: 2, tower: 'emp',       desc: 'Frost pulses can freeze enemies solid.', add: ['freeze', 0.12] },
  guard:   { name: 'Castle Guard',   icon: '🏰', rar: 2, max: 3, desc: 'Your castle shoots at enemies that come close.', add: ['castle', 1] },
};
export const BOON_ORDER = Object.keys(BOONS);
export const RARITY = [{ name: 'Common', w: 60 }, { name: 'Rare', w: 30 }, { name: 'Epic', w: 10 }];
export const PERFECT_GOLD = 12;   // bonus for a wave with no leaks, grows with the streak

// Kingdom ranks: every battle, won or lost, earns honour. Each rank pays scrolls; some give the castle new colours.
export const RANKS = [
  { name: 'Squire', xp: 0 }, { name: 'Knight', xp: 120, scrolls: 2 }, { name: 'Captain', xp: 320, scrolls: 2, look: 'crimson' },
  { name: 'Baron', xp: 640, scrolls: 3 }, { name: 'Count', xp: 1100, scrolls: 3, look: 'emerald' }, { name: 'Marquis', xp: 1750, scrolls: 4 },
  { name: 'Duke', xp: 2600, scrolls: 4, look: 'violet' }, { name: 'Prince', xp: 3800, scrolls: 5 }, { name: 'King', xp: 5400, scrolls: 6, look: 'golden' },
  { name: 'High King', xp: 7800, scrolls: 8 }, { name: 'Emperor', xp: 11000, scrolls: 10, look: 'midnight' },
];
export const CASTLE_LOOKS = {
  royal:    { name: 'Royal Blue', a: 0x2f5fc4, b: 0xe7b53c }, crimson: { name: 'Crimson', a: 0xb7323a, b: 0xf0d9a8 },
  emerald:  { name: 'Emerald', a: 0x1f8a5b, b: 0xe7b53c }, violet: { name: 'Violet', a: 0x7440b8, b: 0xd8dce6 },
  golden:   { name: 'Golden', a: 0xd9a126, b: 0x8a2f2a }, midnight: { name: 'Midnight', a: 0x232a4d, b: 0x7fd7e8 },
};

// Daily gift: a seven-step road. A missed day never sends the player back.
export const GIFTS = [1, 1, 2, 1, 2, 2, 5];
export const DAILY_REWARD = 3;
export const TASKS = [
  { id: 'win',    text: 'Win 2 battles', n: 2 },
  { id: 'kill',   text: 'Defeat 120 raiders', n: 120 },
  { id: 'early',  text: 'Call 5 waves early', n: 5 },
  { id: 'meteor', text: 'Hit raiders with 4 meteors', n: 4 },
  { id: 'build',  text: 'Build 12 towers', n: 12 },
  { id: 'up',     text: 'Upgrade towers 10 times', n: 10 },
  { id: 'perfect', text: 'Finish 8 waves without a leak', n: 8 },
  { id: 'boon',   text: 'Pick 6 blessings', n: 6 },
];
