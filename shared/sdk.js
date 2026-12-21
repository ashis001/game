/**
 * ArcadeSDK — Zero-dependency shared foundation for the 40-Game HTML5 Arcade Factory.
 * Provides lifecycle hooks (Poki/CrazyGames/Telegram/Discord safe fallbacks),
 * deterministic daily PRNG, localStorage persistence & daily streak tracking,
 * procedural WebAudio SFX synthesizer, responsive DPR canvas, and unified input.
 */

const STORAGE_PREFIX = 'arcade_factory_v1:';
const memoryStorage = new Map();

function safeGetItem(key) {
  try {
    if (typeof localStorage !== 'undefined') {
      return localStorage.getItem(STORAGE_PREFIX + key);
    }
  } catch {
    // Fallback to in-memory storage when localStorage is blocked
  }
  return memoryStorage.has(key) ? memoryStorage.get(key) : null;
}

function safeSetItem(key, value) {
  try {
    if (typeof localStorage !== 'undefined') {
      localStorage.setItem(STORAGE_PREFIX + key, value);
      return;
    }
  } catch {
    // Fallback to in-memory storage
  }
  memoryStorage.set(key, String(value));
}

/**
 * Returns today's UTC date string in YYYY-MM-DD format.
 * @param {Date} [date]
 * @returns {string}
 */
export function todayKey(date = new Date()) {
  return date.toISOString().slice(0, 10);
}

function previousDateKey(dateStr) {
  const [y, m, d] = dateStr.split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d));
  dt.setUTCDate(dt.getUTCDate() - 1);
  return dt.toISOString().slice(0, 10);
}

function hashString(str) {
  let h = 2166136261 >>> 0;
  for (let i = 0; i < str.length; i++) {
    h ^= str.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

/**
 * Deterministic PRNG (Mulberry32) seeded by a date string (default: today UTC)
 * and optional salt. Returns a function yielding floats in [0, 1).
 * @param {string} [dateStr]
 * @param {string} [salt]
 * @returns {() => number}
 */
export function seededRandom(dateStr = todayKey(), salt = '') {
  let state = hashString(`${dateStr}:${salt}`) || 1;
  return function next() {
    state |= 0;
    state = (state + 0x6d2b79f5) | 0;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

class SoundSynth {
  constructor() {
    this.ctx = null;
    this.muted = safeGetItem('muted') === '1';
  }

  _ensureContext() {
    if (this.muted || typeof window === 'undefined') return null;
    if (!this.ctx) {
      const AudioCtx = window.AudioContext || window.webkitAudioContext;
      if (!AudioCtx) return null;
      try {
        this.ctx = new AudioCtx();
      } catch {
        return null;
      }
    }
    if (this.ctx.state === 'suspended') {
      this.ctx.resume().catch(() => {});
    }
    return this.ctx;
  }

  setMuted(muted) {
    this.muted = Boolean(muted);
    safeSetItem('muted', this.muted ? '1' : '0');
    return this.muted;
  }

  isMuted() {
    return this.muted;
  }

  toggleMute() {
    return this.setMuted(!this.muted);
  }

  _tone(freqStart, freqEnd, duration, type = 'sine', gainPeak = 0.18, delay = 0) {
    const ctx = this._ensureContext();
    if (!ctx) return;
    const now = ctx.currentTime + delay;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = type;
    osc.frequency.setValueAtTime(Math.max(20, freqStart), now);
    if (freqEnd !== freqStart) {
      osc.frequency.exponentialRampToValueAtTime(Math.max(20, freqEnd), now + duration);
    }
    gain.gain.setValueAtTime(0.0001, now);
    gain.gain.linearRampToValueAtTime(gainPeak, now + 0.01);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + duration);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + duration + 0.02);
  }

  /**
   * Procedural WebAudio SFX: 'jump' | 'hit' | 'coin' | 'win' | 'lose' | 'click'
   * @param {'jump'|'hit'|'coin'|'win'|'lose'|'click'} type
   */
  play(type) {
    if (this.muted) return;
    switch (type) {
      case 'jump':
        this._tone(220, 580, 0.14, 'square', 0.12);
        break;
      case 'hit':
        this._tone(180, 48, 0.18, 'sawtooth', 0.2);
        break;
      case 'coin':
        this._tone(880, 1175, 0.07, 'triangle', 0.16, 0);
        this._tone(1175, 1568, 0.12, 'triangle', 0.16, 0.06);
        break;
      case 'win':
        this._tone(523.25, 523.25, 0.1, 'triangle', 0.16, 0);
        this._tone(659.25, 659.25, 0.1, 'triangle', 0.16, 0.09);
        this._tone(783.99, 783.99, 0.12, 'triangle', 0.16, 0.18);
        this._tone(1046.5, 1046.5, 0.24, 'triangle', 0.18, 0.28);
        break;
      case 'lose':
        this._tone(392, 349, 0.14, 'sawtooth', 0.14, 0);
        this._tone(330, 261, 0.16, 'sawtooth', 0.14, 0.13);
        this._tone(246, 130, 0.28, 'sawtooth', 0.15, 0.27);
        break;
      case 'click':
      default:
        this._tone(640, 420, 0.045, 'sine', 0.12);
        break;
    }
  }
}

function inferGameId() {
  if (typeof window === 'undefined') return 'arcade-hub';
  const match = window.location.pathname.match(/\/games\/([^/]+)/);
  return match ? match[1] : 'arcade-hub';
}

export class ArcadeSDK {
  constructor(options = {}) {
    this.gameId = options.gameId || inferGameId();
    this.isReady = false;
    this.isPlaying = false;
    this.sfx = new SoundSynth();
    this._platformBootstrapped = false;
  }

  /**
   * Configure or re-bind the SDK to a specific gameId.
   */
  init(options = {}) {
    if (options.gameId) this.gameId = options.gameId;
    return this;
  }

  _callPlatform(fn) {
    try {
      fn();
    } catch {
      // Safe no-op fallback if third-party SDK is absent or restricted
    }
  }

  /**
   * Signal that the game has finished loading and is ready to display.
   */
  ready() {
    if (this.isReady) return;
    this.isReady = true;
    if (typeof window === 'undefined') return;

    this._callPlatform(() => window.PokiSDK?.gameLoadingFinished?.());
    this._callPlatform(() => window.CrazyGames?.SDK?.game?.loadingStop?.());
    this._callPlatform(() => {
      if (window.Telegram?.WebApp) {
        window.Telegram.WebApp.ready?.();
        window.Telegram.WebApp.expand?.();
      }
    });
    this._callPlatform(() => {
      if (window.parent && window.parent !== window) {
        window.parent.postMessage({ type: 'arcade:ready', gameId: this.gameId }, '*');
      }
    });
  }

  /**
   * Signal that active gameplay has started or resumed.
   */
  start() {
    if (!this.isReady) this.ready();
    this.isPlaying = true;
    if (typeof window === 'undefined') return;

    this._callPlatform(() => window.PokiSDK?.gameplayStart?.());
    this._callPlatform(() => window.CrazyGames?.SDK?.game?.gameplayStart?.());
  }

  /**
   * Signal that a run ended, persist high score & daily streak, and notify platforms.
   * @param {number} score
   * @param {Record<string, unknown>} [meta]
   */
  gameOver(score = 0, meta = {}) {
    this.isPlaying = false;
    const numericScore = Number.isFinite(Number(score)) ? Number(score) : 0;
    const prevBest = this.getBestScore(this.gameId);
    const isNewBest = numericScore > prevBest;
    const bestScore = isNewBest ? this.setBestScore(this.gameId, numericScore) : prevBest;
    const streak = this.recordDailyPlay();

    if (typeof window !== 'undefined') {
      this._callPlatform(() => window.PokiSDK?.gameplayStop?.());
      this._callPlatform(() => window.CrazyGames?.SDK?.game?.gameplayStop?.());
      this._callPlatform(() => {
        if (window.parent && window.parent !== window) {
          window.parent.postMessage(
            { type: 'arcade:gameover', gameId: this.gameId, score: numericScore, bestScore, isNewBest, streak, meta },
            '*'
          );
        }
      });
    }

    return { score: numericScore, bestScore, isNewBest, streak };
  }

  /**
   * Optional midroll / rewarded ad hooks with safe Promise fallbacks.
   */
  async commercialBreak() {
    if (typeof window !== 'undefined' && window.PokiSDK?.commercialBreak) {
      try {
        await window.PokiSDK.commercialBreak();
      } catch {
        // ignore
      }
    }
    return true;
  }

  async rewardedBreak() {
    if (typeof window !== 'undefined' && window.PokiSDK?.rewardedBreak) {
      try {
        return Boolean(await window.PokiSDK.rewardedBreak());
      } catch {
        return false;
      }
    }
    return true;
  }

  happyTime() {
    if (typeof window === 'undefined') return;
    this._callPlatform(() => window.PokiSDK?.happyTime?.());
    this._callPlatform(() => window.CrazyGames?.SDK?.game?.happytime?.());
  }

  getBestScore(gameId = this.gameId) {
    const raw = safeGetItem(`best:${gameId}`);
    const val = raw ? Number(raw) : 0;
    return Number.isFinite(val) ? val : 0;
  }

  setBestScore(gameId = this.gameId, score = 0) {
    const val = Number.isFinite(Number(score)) ? Number(score) : 0;
    safeSetItem(`best:${gameId}`, String(val));
    return val;
  }

  saveState(key, value, gameId = this.gameId) {
    try {
      safeSetItem(`state:${gameId}:${key}`, JSON.stringify(value));
    } catch {
      // ignore serialization errors
    }
  }

  loadState(key, fallback = null, gameId = this.gameId) {
    const raw = safeGetItem(`state:${gameId}:${key}`);
    if (raw === null) return fallback;
    try {
      return JSON.parse(raw);
    } catch {
      return fallback;
    }
  }

  getStreak() {
    const raw = safeGetItem('daily_streak');
    if (!raw) return { count: 0, lastDate: null, bestStreak: 0 };
    try {
      const parsed = JSON.parse(raw);
      return {
        count: Number(parsed.count) || 0,
        lastDate: parsed.lastDate || null,
        bestStreak: Number(parsed.bestStreak) || 0,
      };
    } catch {
      return { count: 0, lastDate: null, bestStreak: 0 };
    }
  }

  recordDailyPlay(dateStr = todayKey()) {
    const current = this.getStreak();
    if (current.lastDate === dateStr) {
      return current;
    }
    const yesterday = previousDateKey(dateStr);
    const count = current.lastDate === yesterday ? current.count + 1 : 1;
    const bestStreak = Math.max(current.bestStreak, count);
    const updated = { count, lastDate: dateStr, bestStreak };
    safeSetItem('daily_streak', JSON.stringify(updated));
    return updated;
  }

  seededRandom(dateStr = todayKey(), salt = this.gameId) {
    return seededRandom(dateStr, salt);
  }

  playSound(type) {
    this.sfx.play(type);
  }

  isMuted() {
    return this.sfx.isMuted();
  }

  setMuted(muted) {
    return this.sfx.setMuted(muted);
  }

  toggleMute() {
    return this.sfx.toggleMute();
  }
}

export const arcade = new ArcadeSDK();

/**
 * Configures a <canvas> with crisp DPR scaling and aspect-ratio letterboxing.
 * Game code can draw in logical (0..width, 0..height) coordinates.
 * @param {HTMLCanvasElement} canvas
 * @param {number} width
 * @param {number} height
 * @param {{ maxDpr?: number, container?: HTMLElement }} [options]
 */
export function createResponsiveCanvas(canvas, width = 800, height = 600, options = {}) {
  const ctx = canvas.getContext('2d');
  const maxDpr = options.maxDpr || 2;
  let dpr = 1;

  function resize() {
    dpr = Math.min(window.devicePixelRatio || 1, maxDpr);
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);

    const parent = options.container || canvas.parentElement || document.documentElement;
    const availW = parent.clientWidth || window.innerWidth;
    const availH = parent.clientHeight || window.innerHeight;
    const scale = Math.min(availW / width, availH / height);

    canvas.style.width = `${Math.floor(width * scale)}px`;
    canvas.style.height = `${Math.floor(height * scale)}px`;
    canvas.style.display = 'block';

    if (ctx) {
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    }
  }

  function toCanvasCoords(clientX, clientY) {
    const rect = canvas.getBoundingClientRect();
    if (!rect.width || !rect.height) return { x: 0, y: 0 };
    return {
      x: ((clientX - rect.left) / rect.width) * width,
      y: ((clientY - rect.top) / rect.height) * height,
    };
  }

  resize();
  window.addEventListener('resize', resize);
  let ro = null;
  if (typeof ResizeObserver !== 'undefined' && canvas.parentElement) {
    ro = new ResizeObserver(resize);
    ro.observe(canvas.parentElement);
  }

  function destroy() {
    window.removeEventListener('resize', resize);
    ro?.disconnect();
  }

  return { canvas, ctx, width, height, get dpr() { return dpr; }, resize, toCanvasCoords, destroy };
}

/**
 * Unified keyboard, pointer, and swipe input helper.
 * @param {HTMLElement|Window} target
 * @param {{ toCanvasCoords?: (x: number, y: number) => { x: number, y: number } }} [canvasHelper]
 */
export function createInput(target = window, canvasHelper = null) {
  const downKeys = new Set();
  const pressedKeys = new Set();
  const keyListeners = new Map();
  const tapListeners = [];
  const dragListeners = [];
  const swipeListeners = [];

  const pointer = { x: 0, y: 0, down: false, startX: 0, startY: 0, startTime: 0 };

  function mapCoords(e) {
    if (canvasHelper?.toCanvasCoords) {
      return canvasHelper.toCanvasCoords(e.clientX, e.clientY);
    }
    return { x: e.clientX, y: e.clientY };
  }

  function onKeyDown(e) {
    if (!downKeys.has(e.code)) {
      pressedKeys.add(e.code);
      const handlers = keyListeners.get(e.code);
      if (handlers) handlers.forEach((fn) => fn(e));
    }
    downKeys.add(e.code);
  }

  function onKeyUp(e) {
    downKeys.delete(e.code);
  }

  function onPointerDown(e) {
    const pt = mapCoords(e);
    pointer.x = pt.x;
    pointer.y = pt.y;
    pointer.startX = pt.x;
    pointer.startY = pt.y;
    pointer.startTime = performance.now();
    pointer.down = true;
  }

  function onPointerMove(e) {
    const pt = mapCoords(e);
    const dx = pt.x - pointer.x;
    const dy = pt.y - pointer.y;
    pointer.x = pt.x;
    pointer.y = pt.y;
    if (pointer.down) {
      dragListeners.forEach((fn) => fn({ x: pt.x, y: pt.y, dx, dy, event: e }));
    }
  }

  function onPointerUp(e) {
    if (!pointer.down) return;
    const pt = mapCoords(e);
    pointer.x = pt.x;
    pointer.y = pt.y;
    pointer.down = false;

    const dx = pt.x - pointer.startX;
    const dy = pt.y - pointer.startY;
    const dist = Math.hypot(dx, dy);
    const elapsed = performance.now() - pointer.startTime;

    if (dist < 14 && elapsed < 350) {
      tapListeners.forEach((fn) => fn({ x: pt.x, y: pt.y, event: e }));
    } else if (dist >= 28 && elapsed < 600) {
      const dir = Math.abs(dx) > Math.abs(dy)
        ? (dx > 0 ? 'right' : 'left')
        : (dy > 0 ? 'down' : 'up');
      swipeListeners.forEach((fn) => fn({ dir, dx, dy, event: e }));
    }
  }

  window.addEventListener('keydown', onKeyDown);
  window.addEventListener('keyup', onKeyUp);
  target.addEventListener('pointerdown', onPointerDown);
  window.addEventListener('pointermove', onPointerMove);
  window.addEventListener('pointerup', onPointerUp);

  return {
    pointer,
    isDown(code) {
      return downKeys.has(code);
    },
    wasPressed(code) {
      const hit = pressedKeys.has(code);
      pressedKeys.delete(code);
      return hit;
    },
    axis() {
      let x = 0;
      let y = 0;
      if (downKeys.has('ArrowLeft') || downKeys.has('KeyA')) x -= 1;
      if (downKeys.has('ArrowRight') || downKeys.has('KeyD')) x += 1;
      if (downKeys.has('ArrowUp') || downKeys.has('KeyW')) y -= 1;
      if (downKeys.has('ArrowDown') || downKeys.has('KeyS')) y += 1;
      return { x, y };
    },
    onKey(code, fn) {
      if (!keyListeners.has(code)) keyListeners.set(code, []);
      keyListeners.get(code).push(fn);
    },
    onTap(fn) {
      tapListeners.push(fn);
    },
    onDrag(fn) {
      dragListeners.push(fn);
    },
    onSwipe(fn) {
      swipeListeners.push(fn);
    },
    destroy() {
      window.removeEventListener('keydown', onKeyDown);
      window.removeEventListener('keyup', onKeyUp);
      target.removeEventListener('pointerdown', onPointerDown);
      window.removeEventListener('pointermove', onPointerMove);
      window.removeEventListener('pointerup', onPointerUp);
    },
  };
}

export default arcade;
