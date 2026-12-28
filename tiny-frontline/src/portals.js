// Ads for portals other than CrazyGames. tools/build.sh sets __PORTAL__ and __PORTAL_IDS__,
// and the bundler drops the code of every portal that isn't being built.
// The tests are written out in full so that the bundler can settle them while packing.
const IDS = typeof __PORTAL_IDS__ === 'undefined' ? {} : __PORTAL_IDS__;

const START_LIMIT = 6000; // an ad that hasn't begun by then must not hold the player back

function loadScript(src, id) {
  return new Promise((resolve, reject) => {
    const s = document.createElement('script');
    s.src = src; s.async = true; if (id) s.id = id;
    s.onload = resolve; s.onerror = () => reject(new Error('blocked: ' + src));
    document.head.appendChild(s);
  });
}
const limit = (p, ms) => Promise.race([p, new Promise((_, no) => setTimeout(() => no(new Error('timeout')), ms))]);

// Runs one ad break. begin() is called when the ad really opens, end() exactly once when it is over.
function adBreak({ onPause, onResume }, request) {
  return new Promise((resolve) => {
    let open = false, done = false;
    const begin = () => { open = true; onPause(); };
    const over = () => { if (open) end(); };
    const end = () => { if (open) { open = false; onResume(); } if (!done) { done = true; resolve(); } };
    setTimeout(() => { if (!open) end(); }, START_LIMIT);
    try { request(begin, end, over); } catch { end(); }
  });
}

// ---------------- Y8 ----------------
// Y8 runs its own ad before the game, so the game only asks for breaks after a button press.
const y8 = typeof __PORTAL__ === 'undefined' || __PORTAL__ !== 'y8' ? null : {
  sdk: null,
  async init() {
    const ready = new Promise((resolve) => window.addEventListener('y8sdk.ready', resolve, { once: true }));
    await limit(loadScript('https://cdn.y8.com/minimal-sdk/2-0/y8.min.js'), 6000);
    if (window.y8 && window.y8.emitReadyEvent) window.y8.emitReadyEvent();
    await limit(ready, 4000);
    const sdk = window.y8.sdk();
    await sdk.init({ appId: IDS.appId, autoLogin: true }, { gameId: IDS.gameId, preloadAdBreaks: 'on', sound: 'on' });
    this.sdk = sdk;
  },
  ad(hooks) {
    if (!this.sdk) return Promise.resolve();
    return adBreak(hooks, (begin, end) => {
      const p = this.sdk.showAd({ type: 'next', name: 'between-battles', beforeAd: begin, afterAd: end, adBreakDone: end });
      if (p && p.catch) p.catch(end);
    });
  },
};

// ---------------- GameDistribution ----------------
const gamedistribution = typeof __PORTAL__ === 'undefined' || __PORTAL__ !== 'gamedistribution' ? null : {
  preroll: true, // the first ad must follow the Play button
  on: null,
  async init() {
    window.GD_OPTIONS = {
      gameId: IDS.gameId,
      onEvent: (e) => {
        if (!this.on) return;
        if (e.name === 'SDK_GAME_PAUSE') this.on.begin();
        else if (e.name === 'SDK_GAME_START') this.on.over(); // it can also fire without an ad
      },
    };
    await limit(loadScript('https://html5.api.gamedistribution.com/main.min.js', 'gamedistribution-jssdk'), 6000);
  },
  ad(hooks) {
    if (typeof window.gdsdk === 'undefined' || !window.gdsdk.showAd) return Promise.resolve();
    return adBreak(hooks, (begin, end, over) => {
      this.on = { begin, over };
      const p = window.gdsdk.showAd();
      if (p && p.then) p.then(end, end);
    });
  },
};

// ---------------- Playgama ----------------
// Rules: the Bridge starts before the game does anything, saves go only through its storage,
// and it decides itself how often an ad appears. index.html loads the script first in <head>.
const playgama = typeof __PORTAL__ === 'undefined' || __PORTAL__ !== 'playgama' ? null : {
  first: true,   // wait for init() before loading or drawing
  held: false,
  onHold: null,  // called when the platform pauses or mutes the game
  cache: {},
  on: null,
  async init(keys) {
    if (!window.bridge) return;
    const b = window.bridge;
    await limit(b.initialize(), 10000);
    this.b = b;
    try { const v = await limit(b.storage.get(keys), 5000); keys.forEach((k, i) => { if (v[i] != null) this.cache[k] = typeof v[i] === 'string' ? v[i] : JSON.stringify(v[i]); }); this.canSave = true; } catch { /* play without saving rather than overwrite a save that couldn't be read */ }
    const look = () => { this.held = b.platform.isAudioEnabled === false || !!this.paused; if (this.onHold) this.onHold(!!this.paused); };
    b.platform.on(b.EVENT_NAME.AUDIO_STATE_CHANGED, look);
    b.platform.on(b.EVENT_NAME.PAUSE_STATE_CHANGED, (p) => { this.paused = p; look(); });
    b.advertisement.on(b.EVENT_NAME.INTERSTITIAL_STATE_CHANGED, (s) => {
      if (!this.on) return;
      if (s === 'opened') this.on.begin();
      else if (s === 'closed' || s === 'failed') this.on.end();
    });
    look();
  },
  storage() {
    return {
      get: (k) => (k in this.cache ? this.cache[k] : null),
      set: (k, v) => { this.cache[k] = v; if (this.canSave) this.b.storage.set(k, v).catch(() => {}); },
      remove: (k) => { delete this.cache[k]; },
    };
  },
  progress(p) { if (this.b) this.b.setGameLoadingProgress(p); },
  tell(name) { if (this.b) this.b.platform.sendMessage(name); },
  ad(hooks) {
    if (!this.b || !this.b.advertisement.isInterstitialSupported) return Promise.resolve();
    return adBreak(hooks, (begin, end) => { this.on = { begin, end }; this.b.advertisement.showInterstitial('level_completed'); });
  },
};

export const portal = y8 || gamedistribution || playgama;
