// Synthesized audio (audio-design skill): buses, squared slider gains, SFX variation,
// polyphony limits and two-layer adaptive music scheduled on the audio clock.
export class Audio {
  constructor() {
    this.ctx = null;
    this.vol = { music: 0.6, sfx: 0.8 };
    this.last = {};
    this.activeCount = {};
    this.combat = 0;
    this.musicOn = false;
    this.mode = 'menu';
  }

  init() {
    if (this.ctx) { if (this.ctx.state === 'suspended') this.ctx.resume(); return; }
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    const ctx = this.ctx = new AC();
    this.master = ctx.createGain(); this.master.gain.value = this.paused ? 0 : 0.9;
    const limiter = ctx.createDynamicsCompressor();
    limiter.threshold.value = -6; limiter.ratio.value = 12; limiter.attack.value = 0.003; limiter.release.value = 0.2;
    this.master.connect(limiter); limiter.connect(ctx.destination);
    this.musicBus = ctx.createGain();
    this.musicDuck = ctx.createGain();
    this.musicBus.connect(this.musicDuck); this.musicDuck.connect(this.master);
    this.sfxBus = ctx.createGain(); this.sfxBus.connect(this.master);
    this.uiBus = ctx.createGain(); this.uiBus.connect(this.master);
    this.baseLayer = ctx.createGain(); this.baseLayer.connect(this.musicBus);
    this.combatLayer = ctx.createGain(); this.combatLayer.gain.value = 0; this.combatLayer.connect(this.musicBus);
    const len = ctx.sampleRate;
    this.noise = ctx.createBuffer(1, len, ctx.sampleRate);
    const d = this.noise.getChannelData(0);
    for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    this.applyVolumes();
    this.startMusic();
  }

  // Slider 0..1 -> gain via square, true silence at 0.
  setVolume(bus, v) { this.vol[bus] = v; this.applyVolumes(); }
  applyVolumes() {
    if (!this.ctx) return;
    const g = (v) => (v <= 0 ? 0 : v * v);
    this.musicBus.gain.setTargetAtTime(g(this.vol.music) * 0.55, this.ctx.currentTime, 0.05);
    this.sfxBus.gain.setTargetAtTime(g(this.vol.sfx), this.ctx.currentTime, 0.05);
    this.uiBus.gain.setTargetAtTime(g(this.vol.sfx) * 0.8, this.ctx.currentTime, 0.05);
  }

  setPaused(p) {
    this.paused = p; // remembered, because the sound may only start later
    if (!this.ctx) return;
    this.master.gain.setTargetAtTime(p ? 0 : 0.9, this.ctx.currentTime, 0.05);
  }

  setCombat(on) {
    if (!this.ctx) return;
    this.combat = on ? 1 : 0;
    this.combatLayer.gain.setTargetAtTime(on ? 0.9 : 0, this.ctx.currentTime, 1.2);
  }

  setMode(mode) { this.mode = mode; if (mode !== 'game') this.setCombat(false); }

  duck(amount = 0.45, time = 0.6) {
    if (!this.ctx) return;
    const t = this.ctx.currentTime;
    this.musicDuck.gain.cancelScheduledValues(t);
    this.musicDuck.gain.setTargetAtTime(amount, t, 0.02);
    this.musicDuck.gain.setTargetAtTime(1, t + time, 0.3);
  }

  // Rate-limit one sound name and vary its pitch, so repeated shots don't machine-gun.
  gate(name, minGap = 0.035, maxActive = 6) {
    const now = this.ctx.currentTime;
    if (this.last[name] && now - this.last[name] < minGap) return false;
    if ((this.activeCount[name] || 0) >= maxActive) return false;
    this.last[name] = now;
    this.activeCount[name] = (this.activeCount[name] || 0) + 1;
    setTimeout(() => { this.activeCount[name]--; }, 400);
    return true;
  }
  vary(range = 0.06) { return 1 + (Math.random() * 2 - 1) * range; }

  osc(type, f0, f1, dur, vol, bus = this.sfxBus, t0 = this.ctx.currentTime) {
    const o = this.ctx.createOscillator(), g = this.ctx.createGain();
    o.type = type;
    o.frequency.setValueAtTime(f0, t0);
    if (f1 !== f0) o.frequency.exponentialRampToValueAtTime(Math.max(20, f1), t0 + dur);
    g.gain.setValueAtTime(0.0001, t0);
    g.gain.exponentialRampToValueAtTime(vol, t0 + 0.008);
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
    o.connect(g); g.connect(bus);
    o.start(t0); o.stop(t0 + dur + 0.05);
  }

  noiseHit(filterType, freq, q, dur, vol, bus = this.sfxBus, t0 = this.ctx.currentTime, freqEnd) {
    const src = this.ctx.createBufferSource(); src.buffer = this.noise;
    src.playbackRate.value = this.vary(0.1);
    const f = this.ctx.createBiquadFilter(); f.type = filterType; f.frequency.setValueAtTime(freq, t0); f.Q.value = q;
    if (freqEnd) f.frequency.exponentialRampToValueAtTime(freqEnd, t0 + dur);
    const g = this.ctx.createGain();
    g.gain.setValueAtTime(vol, t0);
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
    src.connect(f); f.connect(g); g.connect(bus);
    src.start(t0, Math.random() * 0.5); src.stop(t0 + dur + 0.05);
  }

  play(name) {
    if (!this.ctx || this.ctx.state !== 'running') return;
    const v = this.vary();
    switch (name) {
      case 'rifle': if (!this.gate(name, 0.05, 5)) return;
        this.noiseHit('highpass', 1800 * v, 0.7, 0.07, 0.22); this.osc('square', 220 * v, 90, 0.04, 0.05); break;
      case 'artillery': if (!this.gate(name, 0.08, 4)) return;
        this.noiseHit('lowpass', 900 * v, 0.8, 0.35, 0.45); this.osc('sine', 120 * v, 40, 0.3, 0.4); break;
      case 'tankshot': if (!this.gate(name, 0.07, 4)) return;
        this.noiseHit('bandpass', 1300 * v, 1.2, 0.18, 0.4); this.osc('sawtooth', 180 * v, 60, 0.15, 0.15); break;
      case 'missile': if (!this.gate(name, 0.06, 5)) return;
        this.noiseHit('bandpass', 600 * v, 2, 0.45, 0.22, this.sfxBus, this.ctx.currentTime, 2400); break;
      case 'emp': if (!this.gate(name, 0.08, 4)) return;
        this.osc('sawtooth', 900 * v, 120, 0.28, 0.08); this.osc('sine', 1400 * v, 300, 0.2, 0.06); break;
      case 'explode': if (!this.gate(name, 0.05, 6)) return;
        this.noiseHit('lowpass', 700 * v, 0.6, 0.5, 0.5, this.sfxBus, this.ctx.currentTime, 120); this.osc('sine', 90 * v, 35, 0.4, 0.35); break;
      case 'bigboom':
        this.noiseHit('lowpass', 600, 0.5, 1.2, 0.8, this.sfxBus, this.ctx.currentTime, 60); this.osc('sine', 70, 25, 1.0, 0.6); this.duck(0.35, 0.8); break;
      case 'hit': if (!this.gate(name, 0.04, 6)) return;
        this.noiseHit('bandpass', 2500 * v, 3, 0.05, 0.12); break;
      case 'kill': if (!this.gate(name, 0.04, 5)) return;
        this.osc('square', 880 * v, 880 * v, 0.05, 0.05, this.uiBus); this.osc('square', 1320 * v, 1320 * v, 0.07, 0.05, this.uiBus, this.ctx.currentTime + 0.05); break;
      case 'build':
        this.noiseHit('lowpass', 500, 1, 0.2, 0.4); this.osc('triangle', 440, 440, 0.1, 0.15, this.uiBus, this.ctx.currentTime + 0.08); this.osc('triangle', 660, 660, 0.15, 0.15, this.uiBus, this.ctx.currentTime + 0.16); break;
      case 'upgrade': [523, 659, 784, 1046].forEach((f, i) => this.osc('triangle', f, f, 0.14, 0.13, this.uiBus, this.ctx.currentTime + i * 0.06)); break;
      case 'sell': this.osc('square', 660, 330, 0.18, 0.08, this.uiBus); break;
      case 'click': this.osc('triangle', 700, 900, 0.05, 0.1, this.uiBus); break;
      case 'deny': this.osc('square', 180, 140, 0.15, 0.08, this.uiBus); break;
      case 'leak': this.osc('square', 520, 520, 0.12, 0.1, this.uiBus); this.osc('square', 390, 390, 0.18, 0.1, this.uiBus, this.ctx.currentTime + 0.13); break;
      case 'wave': { const t = this.ctx.currentTime; [[392, 0], [392, 0.14], [523, 0.28]].forEach(([f, d]) => { this.osc('sawtooth', f, f, 0.22, 0.09, this.uiBus, t + d); this.osc('sawtooth', f * 1.5, f * 1.5, 0.22, 0.05, this.uiBus, t + d); }); break; }
      case 'boss': { const t = this.ctx.currentTime; for (let i = 0; i < 3; i++) { this.osc('sawtooth', 220, 110, 0.5, 0.12, this.uiBus, t + i * 0.55); } this.duck(0.4, 1.6); break; }
      case 'clear': [784, 988, 1175].forEach((f, i) => this.osc('triangle', f, f, 0.18, 0.1, this.uiBus, this.ctx.currentTime + i * 0.08)); break;
      case 'plane': this.noiseHit('bandpass', 300, 1.5, 1.6, 0.35, this.sfxBus, this.ctx.currentTime, 1600); break;
      case 'empblast': this.osc('sine', 60, 600, 0.6, 0.3); this.osc('sawtooth', 1200, 80, 0.9, 0.12); this.duck(0.4, 0.8); break;
      case 'victory': { const t = this.ctx.currentTime; [523, 659, 784, 1046, 784, 1046].forEach((f, i) => this.osc('triangle', f, f, 0.3, 0.15, this.uiBus, t + i * 0.13)); this.duck(0.2, 1.4); break; }
      case 'defeat': { const t = this.ctx.currentTime; [392, 349, 311, 262].forEach((f, i) => this.osc('sawtooth', f, f * 0.98, 0.4, 0.1, this.uiBus, t + i * 0.28)); this.duck(0.2, 1.6); break; }
      case 'star': this.osc('triangle', 1046 * v, 1568 * v, 0.25, 0.14, this.uiBus); break;
    }
  }

  // ---- Music: A minor march, 104 BPM, base layer always, combat layer during waves ----
  startMusic() {
    if (this.musicOn) return;
    this.musicOn = true;
    this.bpm = 104;
    this.step = 0;
    this.nextTime = this.ctx.currentTime + 0.1;
    const tick = () => {
      if (!this.ctx) return;
      while (this.nextTime < this.ctx.currentTime + 0.15) {
        this.scheduleStep(this.step, this.nextTime);
        this.nextTime += 60 / this.bpm / 4; // sixteenth notes
        this.step = (this.step + 1) % 128;
      }
    };
    this.timer = setInterval(tick, 30);
  }

  scheduleStep(step, t) {
    const ctx = this.ctx;
    const chords = [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62]]; // Am F C G
    const bar = Math.floor(step / 16) % 8;
    const chord = chords[Math.floor(bar / 2) % 4];
    const s = step % 16;
    const hz = (n) => 440 * Math.pow(2, (n - 69) / 12);
    const note = (bus, type, n, dur, vol, at = t) => {
      const o = ctx.createOscillator(), g = ctx.createGain(), f = ctx.createBiquadFilter();
      o.type = type; o.frequency.value = hz(n);
      f.type = 'lowpass'; f.frequency.value = type === 'sine' ? 4000 : 1800;
      g.gain.setValueAtTime(0.0001, at);
      g.gain.exponentialRampToValueAtTime(vol, at + 0.01);
      g.gain.exponentialRampToValueAtTime(0.0001, at + dur);
      o.connect(f); f.connect(g); g.connect(bus);
      o.start(at); o.stop(at + dur + 0.05);
    };
    const drum = (freq, dur, vol, at = t, kick = false) => {
      if (kick) {
        const o = ctx.createOscillator(), g = ctx.createGain();
        o.frequency.setValueAtTime(140, at); o.frequency.exponentialRampToValueAtTime(40, at + dur);
        g.gain.setValueAtTime(vol, at); g.gain.exponentialRampToValueAtTime(0.0001, at + dur);
        o.connect(g); g.connect(this.combatLayer); o.start(at); o.stop(at + dur + 0.05);
        return;
      }
      const src = ctx.createBufferSource(); src.buffer = this.noise;
      const f = ctx.createBiquadFilter(); f.type = 'bandpass'; f.frequency.value = freq; f.Q.value = 0.8;
      const g = ctx.createGain(); g.gain.setValueAtTime(vol, at); g.gain.exponentialRampToValueAtTime(0.0001, at + dur);
      src.connect(f); f.connect(g); g.connect(this.combatLayer); src.start(at, Math.random() * 0.5); src.stop(at + dur + 0.05);
    };
    // Base layer: bass + soft pad + light snare roll (menu and build phase).
    if (s === 0 || s === 8) note(this.baseLayer, 'triangle', chord[0] - 24, 0.45, 0.22);
    if (s === 12 && bar % 2 === 1) note(this.baseLayer, 'triangle', chord[0] - 17, 0.2, 0.15);
    if (s === 0 && bar % 2 === 0) for (const n of chord) note(this.baseLayer, 'sine', n, 2.2, 0.035);
    if (this.mode === 'menu' && s % 4 === 2) note(this.baseLayer, 'sine', chord[(s / 4 | 0) % 3] + 12, 0.25, 0.03);
    // Combat layer: kick/snare march + arpeggio lead.
    if (s === 0 || s === 8) drum(0, 0.25, 0.5, t, true);
    if (s === 4 || s === 12) drum(1800, 0.14, 0.28);
    if (s === 14 || s === 15) drum(2200, 0.06, 0.12);
    if (s % 2 === 0) drum(8000, 0.03, 0.05);
    if (s % 2 === 0) note(this.combatLayer, 'square', chord[(s / 2) % 3] + 12 + (s >= 8 ? 12 : 0), 0.12, 0.025);
    if (bar % 4 === 3 && s === 0) {
      const motif = [69, 72, 76, 74];
      motif.forEach((n, i) => note(this.combatLayer, 'sawtooth', n, 0.22, 0.03, t + i * (60 / this.bpm / 2)));
    }
  }
}
