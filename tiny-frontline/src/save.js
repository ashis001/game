// Versioned save (save-systems skill) + guarded CrazyGames SDK v3 wrapper.
// Storage chain: CrazyGames SDK.data -> localStorage -> in-memory.

const KEY = 'tinyFrontline.save';
export const SAVE_VERSION = 2;

const memory = {};
const local = (() => {
  try { const k = '__tf_probe'; localStorage.setItem(k, '1'); localStorage.removeItem(k); return localStorage; } catch { return null; }
})();

let backend = {
  get: (k) => (local ? local.getItem(k) : (k in memory ? memory[k] : null)),
  set: (k, v) => { if (local) local.setItem(k, v); else memory[k] = v; },
  remove: (k) => { if (local) local.removeItem(k); else delete memory[k]; },
};

export function defaultSave() {
  return {
    version: SAVE_VERSION,
    seed: newSeed(),    // campaign seed: every sector's map is generated from (seed, sector)
    sector: 1,          // next sector to play
    best: 0,            // highest sector cleared
    starTotal: 0,       // research points earned
    sectorStars: {},    // sector -> best stars
    history: [],        // most recent battles, newest first
    research: {},       // id -> rank
    settings: { music: 0.6, sfx: 0.8, shake: 0.8, reduceFlash: false },
    tutorialDone: false,
    seenEnemies: [],
  };
}

// Migration table: MIGRATIONS[n] upgrades a version-n save to n+1.
const MIGRATIONS = {
  0: (s) => ({ ...s, version: 1 }),
  // v1 had 10 fixed levels; v2 is the endless campaign. Earned stars carry over as research points.
  1: (s) => {
    const starTotal = Array.isArray(s.stars) ? s.stars.reduce((a, b) => a + (b | 0), 0) : 0;
    const { stars, ...rest } = s;
    return { ...rest, starTotal, version: 2 };
  },
};

function newSeed() { return (Math.random() * 0x7fffffff) >>> 0 || 1; }

function validate(s) {
  const d = defaultSave();
  if (!s || typeof s !== 'object') return d;
  const out = { ...d, ...s };
  out.seed = Number.isInteger(s.seed) && s.seed > 0 ? s.seed : newSeed();
  out.sector = Math.max(1, s.sector | 0 || 1);
  out.best = Math.max(0, s.best | 0);
  out.starTotal = Math.max(0, s.starTotal | 0);
  out.sectorStars = s.sectorStars && typeof s.sectorStars === 'object' ? { ...s.sectorStars } : {};
  out.history = Array.isArray(s.history) ? s.history.filter((h) => h && typeof h === 'object').slice(0, 12) : [];
  out.research = s.research && typeof s.research === 'object' ? { ...s.research } : {};
  out.settings = { ...d.settings, ...(s.settings || {}) };
  out.seenEnemies = Array.isArray(s.seenEnemies) ? s.seenEnemies.filter((x) => typeof x === 'string') : [];
  out.tutorialDone = !!s.tutorialDone;
  out.version = SAVE_VERSION;
  return out;
}

function parse(raw) {
  if (!raw) return null;
  let s;
  try { s = JSON.parse(raw); } catch { return null; }
  if (!s || typeof s !== 'object') return null;
  let v = Number.isInteger(s.version) ? s.version : 0;
  if (v > SAVE_VERSION) return { tooNew: true };
  while (v < SAVE_VERSION) {
    const m = MIGRATIONS[v];
    if (!m) return null;
    s = m(s); v++;
  }
  return validate(s);
}

export function loadSave() {
  for (const k of [KEY, KEY + '.bak']) {
    let raw = null;
    try { raw = backend.get(k); } catch { /* backend unavailable */ }
    const s = parse(raw);
    if (s && s.tooNew) return { ...defaultSave(), readOnly: true };
    if (s) return s;
  }
  return defaultSave();
}

// Write tmp, verify, rotate the previous main to .bak, then write main.
export function writeSave(save) {
  if (save.readOnly) return false;
  const data = JSON.stringify({ ...save, version: SAVE_VERSION });
  try {
    backend.set(KEY + '.tmp', data);
    if (backend.get(KEY + '.tmp') !== data) return false;
    const prev = backend.get(KEY);
    if (prev) backend.set(KEY + '.bak', prev);
    backend.set(KEY, data);
    backend.remove(KEY + '.tmp');
    return true;
  } catch { return false; }
}

// ---------------- CrazyGames SDK v3 ----------------
export const Platform = {
  sdk: null,
  ready: false,
  inGameplay: false,

  async init() {
    try {
      await new Promise((resolve, reject) => {
        if (window.CrazyGames && window.CrazyGames.SDK) return resolve();
        const s = document.createElement('script');
        s.src = 'https://sdk.crazygames.com/crazygames-sdk-v3.js';
        s.onload = resolve; s.onerror = reject;
        document.head.appendChild(s);
        setTimeout(() => reject(new Error('sdk timeout')), 6000);
      });
      const SDK = window.CrazyGames.SDK;
      await SDK.init();
      this.sdk = SDK;
      this.ready = true;
      // On CrazyGames, prefer their cloud-synced data module.
      if (SDK.data && SDK.environment !== 'disabled') {
        backend = {
          get: (k) => SDK.data.getItem(k),
          set: (k, v) => SDK.data.setItem(k, v),
          remove: (k) => SDK.data.removeItem(k),
        };
      }
    } catch {
      this.sdk = null; this.ready = false;
    }
  },

  call(fn) { try { if (this.ready) fn(this.sdk); } catch { /* never let the SDK break the game */ } },
  loadingStart() { this.call((s) => s.game.loadingStart()); },
  loadingStop() { this.call((s) => s.game.loadingStop()); },
  gameplayStart() { if (this.inGameplay) return; this.inGameplay = true; this.call((s) => s.game.gameplayStart()); },
  gameplayStop() { if (!this.inGameplay) return; this.inGameplay = false; this.call((s) => s.game.gameplayStop()); },
  happytime() { this.call((s) => s.game.happytime()); },

  // Midgame ad between levels. onPause/onResume mute audio and freeze the game.
  midgameAd({ onPause, onResume }) {
    return new Promise((resolve) => {
      if (!this.ready) return resolve(false);
      let done = false;
      const finish = (shown) => { if (done) return; done = true; onResume && onResume(); resolve(shown); };
      try {
        this.sdk.ad.requestAd('midgame', {
          adStarted: () => onPause && onPause(),
          adFinished: () => finish(true),
          adError: () => finish(false),
        });
      } catch { finish(false); }
    });
  },
};
