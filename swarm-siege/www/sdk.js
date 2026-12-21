/**
 * Minimal offline SDK for Swarm Siege: localStorage persistence (with an
 * in-memory fallback) and a procedural WebAudio SFX synthesizer. No network,
 * no third-party dependencies — everything the game needs runs fully offline.
 */
(function (global) {
  const PREFIX = 'swarm_siege_v1:';
  const mem = new Map();

  function getItem(key) {
    try {
      return localStorage.getItem(PREFIX + key);
    } catch {
      return mem.has(key) ? mem.get(key) : null;
    }
  }

  function setItem(key, value) {
    try {
      localStorage.setItem(PREFIX + key, value);
      return;
    } catch {
      mem.set(key, String(value));
    }
  }

  const Save = {
    getNumber(key, fallback = 0) {
      const raw = getItem(key);
      const n = raw === null ? NaN : Number(raw);
      return Number.isFinite(n) ? n : fallback;
    },
    setNumber(key, value) {
      setItem(key, String(value));
    },
    getJSON(key, fallback) {
      const raw = getItem(key);
      if (raw === null) return fallback;
      try {
        return JSON.parse(raw);
      } catch {
        return fallback;
      }
    },
    setJSON(key, value) {
      try {
        setItem(key, JSON.stringify(value));
      } catch {
        // ignore
      }
    },
  };

  class Sfx {
    constructor() {
      this.ctx = null;
      this.muted = getItem('muted') === '1';
    }

    _ctx() {
      if (this.muted) return null;
      if (!this.ctx) {
        const AudioCtx = global.AudioContext || global.webkitAudioContext;
        if (!AudioCtx) return null;
        try {
          this.ctx = new AudioCtx();
        } catch {
          return null;
        }
      }
      if (this.ctx.state === 'suspended') this.ctx.resume().catch(() => {});
      return this.ctx;
    }

    _tone(f0, f1, dur, type = 'sine', peak = 0.16, delay = 0) {
      const ctx = this._ctx();
      if (!ctx) return;
      const now = ctx.currentTime + delay;
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(Math.max(20, f0), now);
      if (f1 !== f0) osc.frequency.exponentialRampToValueAtTime(Math.max(20, f1), now + dur);
      gain.gain.setValueAtTime(0.0001, now);
      gain.gain.linearRampToValueAtTime(peak, now + 0.01);
      gain.gain.exponentialRampToValueAtTime(0.0001, now + dur);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(now);
      osc.stop(now + dur + 0.02);
    }

    play(type) {
      if (this.muted) return;
      switch (type) {
        case 'gate_add':
          this._tone(520, 880, 0.08, 'triangle', 0.14);
          break;
        case 'gate_sub':
          this._tone(420, 180, 0.12, 'sawtooth', 0.14);
          break;
        case 'clash':
          this._tone(140, 60, 0.1, 'square', 0.12);
          break;
        case 'win':
          this._tone(523, 523, 0.1, 'triangle', 0.16, 0);
          this._tone(659, 659, 0.1, 'triangle', 0.16, 0.09);
          this._tone(784, 784, 0.12, 'triangle', 0.17, 0.18);
          this._tone(1047, 1047, 0.26, 'triangle', 0.18, 0.28);
          break;
        case 'lose':
          this._tone(392, 349, 0.14, 'sawtooth', 0.14, 0);
          this._tone(300, 220, 0.18, 'sawtooth', 0.14, 0.13);
          this._tone(220, 110, 0.3, 'sawtooth', 0.15, 0.27);
          break;
        case 'click':
        default:
          this._tone(640, 420, 0.045, 'sine', 0.12);
          break;
      }
    }

    toggleMute() {
      this.muted = !this.muted;
      setItem('muted', this.muted ? '1' : '0');
      return this.muted;
    }
  }

  global.SwarmSDK = { Save, sfx: new Sfx() };
})(window);
