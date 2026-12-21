/**
 * Swarm Siege — offline single-player horde-lane-pusher.
 * Pure Canvas 2D, zero dependencies, runs fully offline (localStorage only).
 */
(function () {
  const { Save, sfx } = window.SwarmSDK;

  // ---------- Canvas / responsive setup ----------
  const LOGICAL_W = 420;
  const LOGICAL_H = 860;
  const canvas = document.getElementById('game-canvas');
  const ctx = canvas.getContext('2d');
  let dpr = 1;

  function resize() {
    dpr = Math.min(window.devicePixelRatio || 1, 2.5);
    canvas.width = Math.round(LOGICAL_W * dpr);
    canvas.height = Math.round(LOGICAL_H * dpr);
    const availW = window.innerWidth;
    const availH = window.innerHeight;
    const scale = Math.min(availW / LOGICAL_W, availH / LOGICAL_H);
    canvas.style.width = `${Math.floor(LOGICAL_W * scale)}px`;
    canvas.style.height = `${Math.floor(LOGICAL_H * scale)}px`;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }
  window.addEventListener('resize', resize);
  resize();

  function toLogicalX(clientX) {
    const rect = canvas.getBoundingClientRect();
    return ((clientX - rect.left) / rect.width) * LOGICAL_W;
  }

  // ---------- Lane geometry ----------
  const LANE_LEFT = 46;
  const LANE_RIGHT = LOGICAL_W - 46;
  const LANE_W = LANE_RIGHT - LANE_LEFT;
  const PLAYER_Y = LOGICAL_H * 0.76;

  // ---------- Persistent progression ----------
  const UPGRADE_DEFS = [
    {
      key: 'recruits',
      name: 'Recruits',
      desc: '+3 starting troops per level',
      maxLevel: 10,
      cost: (lv) => Math.round(40 * Math.pow(1.35, lv)),
    },
    {
      key: 'ferocity',
      name: 'Ferocity',
      desc: '-5% troop losses in every clash',
      maxLevel: 8,
      cost: (lv) => Math.round(60 * Math.pow(1.4, lv)),
    },
    {
      key: 'luck',
      name: 'Lucky Gates',
      desc: 'Better odds on gate rewards',
      maxLevel: 5,
      cost: (lv) => Math.round(80 * Math.pow(1.5, lv)),
    },
  ];

  const progress = {
    get coins() { return Save.getNumber('coins', 0); },
    set coins(v) { Save.setNumber('coins', Math.max(0, Math.round(v))); },
    get level() { return Save.getNumber('level', 1); },
    set level(v) { Save.setNumber('level', v); },
    get upgrades() { return Save.getJSON('upgrades', { recruits: 0, ferocity: 0, luck: 0 }); },
    set upgrades(v) { Save.setJSON('upgrades', v); },
  };

  function startingTroops() {
    return 10 + progress.upgrades.recruits * 3;
  }
  function lossFactor() {
    return Math.max(0.55, 1 - progress.upgrades.ferocity * 0.05);
  }
  function luckBias() {
    return progress.upgrades.luck * 0.06; // shifts gate roll distribution
  }

  // ---------- Deterministic per-level RNG ----------
  function hashString(str) {
    let h = 2166136261 >>> 0;
    for (let i = 0; i < str.length; i++) {
      h ^= str.charCodeAt(i);
      h = Math.imul(h, 16777619);
    }
    return h >>> 0;
  }
  function makeRng(seed) {
    let state = hashString(String(seed)) || 1;
    return function next() {
      state |= 0;
      state = (state + 0x6d2b79f5) | 0;
      let t = Math.imul(state ^ (state >>> 15), 1 | state);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }

  // ---------- Level generation ----------
  const GATE_POOL = [
    { kind: 'add', val: 5 }, { kind: 'add', val: 10 }, { kind: 'add', val: 15 },
    { kind: 'add', val: 20 }, { kind: 'mul', val: 1.5 }, { kind: 'mul', val: 2 },
    { kind: 'sub', val: 5 }, { kind: 'sub', val: 10 },
  ];

  function rollGateValue(rng, bias) {
    // Weighted pick: bias shifts weight away from "sub" toward "add"/"mul".
    const weights = GATE_POOL.map((g) => {
      if (g.kind === 'sub') return Math.max(0.05, 0.22 - bias);
      if (g.kind === 'mul') return 0.16 + bias * 0.4;
      return 0.14 + bias * 0.2;
    });
    const total = weights.reduce((a, b) => a + b, 0);
    let r = rng() * total;
    for (let i = 0; i < GATE_POOL.length; i++) {
      r -= weights[i];
      if (r <= 0) return GATE_POOL[i];
    }
    return GATE_POOL[0];
  }

  function applyGate(n, gate) {
    if (gate.kind === 'add') return n + gate.val;
    if (gate.kind === 'mul') return Math.round(n * gate.val);
    // Gates are a growth risk, never an instant wipe — only lost clashes end a run.
    return Math.max(1, n - gate.val);
  }

  function gateLabel(gate) {
    if (gate.kind === 'add') return `+${gate.val}`;
    if (gate.kind === 'mul') return `x${gate.val}`;
    return `-${gate.val}`;
  }

  function buildLevel(levelNum) {
    const rng = makeRng(`level-${levelNum}`);
    const bias = luckBias();
    const entities = [];
    let y = 260;

    const numGateWaves = 3 + Math.min(5, Math.floor(levelNum / 2));
    const numTurrets = 2 + Math.min(4, Math.floor(levelNum / 3));

    const gateWavesPerTurret = Math.max(1, Math.round(numGateWaves / (numTurrets + 1)));
    let gatesPlaced = 0;
    let turretsPlaced = 0;

    while (turretsPlaced < numTurrets || gatesPlaced < numGateWaves) {
      // place a small cluster of gates
      const burst = 1 + Math.floor(rng() * 2);
      for (let i = 0; i < burst && gatesPlaced < numGateWaves; i++) {
        const left = rollGateValue(rng, bias);
        let right = rollGateValue(rng, bias);
        let guard = 0;
        // Never trap the player between two losing sides.
        while (((right.kind === left.kind && right.val === left.val) || (left.kind === 'sub' && right.kind === 'sub')) && guard < 8) {
          right = rollGateValue(rng, bias);
          guard++;
        }
        entities.push({ type: 'gate', worldY: y, left, right, resolved: false });
        y += 95 + rng() * 35;
        gatesPlaced++;
      }
      if (turretsPlaced < numTurrets) {
        const base = 13 + levelNum * 4.5;
        const growth = 1 + turretsPlaced * 0.45;
        const enemyCount = Math.round(base * growth * (0.85 + rng() * 0.3));
        entities.push({ type: 'turret', worldY: y, enemyCount, maxCount: enemyCount, resolved: false });
        y += 150 + rng() * 40;
        turretsPlaced++;
      }
      if (gatesPlaced >= numGateWaves && turretsPlaced >= numTurrets) break;
    }

    y += 90;
    const bossCount = Math.round((15 + levelNum * 6.5) * 1.7);
    entities.push({ type: 'boss', worldY: y, enemyCount: bossCount, maxCount: bossCount, resolved: false });
    const length = y + 160;

    return { entities, length };
  }

  // ---------- Game state ----------
  const State = { HOME: 'home', PLAYING: 'playing', PAUSED: 'paused', RESULT: 'result' };
  let state = State.HOME;

  const run = {
    level: 1,
    entities: [],
    length: 1,
    traveled: 0,
    speed: 128, // world units per second
    troopCount: 0,
    playerX: LOGICAL_W / 2,
    targetX: LOGICAL_W / 2,
    floaters: [],
    outcome: null, // 'win' | 'lose'
    coinsEarned: 0,
  };

  function resetRun(levelNum) {
    const built = buildLevel(levelNum);
    run.level = levelNum;
    run.entities = built.entities;
    run.length = built.length;
    run.traveled = 0;
    run.troopCount = startingTroops();
    run.playerX = LOGICAL_W / 2;
    run.targetX = LOGICAL_W / 2;
    run.floaters = [];
    run.outcome = null;
  }

  function addFloater(text, x, y, color) {
    run.floaters.push({ text, x, y, life: 0.9, color });
  }

  function clusterRadius(n) {
    return Math.min(70, 10 + Math.sqrt(Math.max(0, n)) * 3.6);
  }

  // ---------- Input ----------
  let dragging = false;
  canvas.addEventListener('pointerdown', (e) => {
    dragging = true;
    run.targetX = clamp(toLogicalX(e.clientX), LANE_LEFT + 14, LANE_RIGHT - 14);
  });
  window.addEventListener('pointermove', (e) => {
    if (!dragging) return;
    run.targetX = clamp(toLogicalX(e.clientX), LANE_LEFT + 14, LANE_RIGHT - 14);
  });
  window.addEventListener('pointerup', () => { dragging = false; });

  const keys = new Set();
  window.addEventListener('keydown', (e) => keys.add(e.code));
  window.addEventListener('keyup', (e) => keys.delete(e.code));

  function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

  // ---------- Update ----------
  let lastTime = 0;
  function update(dt) {
    if (state !== State.PLAYING) return;

    if (keys.has('ArrowLeft') || keys.has('KeyA')) run.targetX = clamp(run.targetX - 220 * dt, LANE_LEFT + 14, LANE_RIGHT - 14);
    if (keys.has('ArrowRight') || keys.has('KeyD')) run.targetX = clamp(run.targetX + 220 * dt, LANE_LEFT + 14, LANE_RIGHT - 14);

    run.playerX += (run.targetX - run.playerX) * Math.min(1, dt * 10);
    run.traveled += run.speed * dt;

    for (const ent of run.entities) {
      if (ent.resolved) continue;
      if (run.traveled < ent.worldY) continue;
      ent.resolved = true;

      if (ent.type === 'gate') {
        const onLeft = run.playerX < LOGICAL_W / 2;
        const gate = onLeft ? ent.left : ent.right;
        const before = run.troopCount;
        run.troopCount = applyGate(run.troopCount, gate);
        const delta = run.troopCount - before;
        addFloater(delta >= 0 ? `+${delta}` : `${delta}`, run.playerX, PLAYER_Y - 40, delta >= 0 ? '#4ade80' : '#f87171');
        sfx.play(delta >= 0 ? 'gate_add' : 'gate_sub');
      } else {
        // turret or boss clash
        const losses = Math.round(ent.enemyCount * lossFactor());
        sfx.play('clash');
        if (run.troopCount > ent.enemyCount) {
          run.troopCount = Math.max(0, run.troopCount - losses);
          addFloater(`-${losses}`, run.playerX, PLAYER_Y - 40, '#f87171');
          if (ent.type === 'boss') {
            finishRun('win');
            return;
          }
        } else {
          run.troopCount = 0;
        }
      }

      if (run.troopCount <= 0) {
        finishRun('lose');
        return;
      }
    }

    for (const f of run.floaters) { f.y -= 28 * dt; f.life -= dt; }
    run.floaters = run.floaters.filter((f) => f.life > 0);

    updateHud();
  }

  function finishRun(outcome) {
    run.outcome = outcome;
    if (outcome === 'win') {
      const coins = 20 + run.level * 5 + Math.floor(run.troopCount * 0.5);
      run.coinsEarned = coins;
      progress.coins = progress.coins + coins;
      if (progress.level === run.level) progress.level = run.level + 1;
      sfx.play('win');
    } else {
      run.coinsEarned = 0;
      sfx.play('lose');
    }
    showResult();
  }

  // ---------- Render ----------
  function render() {
    ctx.clearRect(0, 0, LOGICAL_W, LOGICAL_H);
    if (state === State.HOME) return;

    // lane background
    const grad = ctx.createLinearGradient(0, 0, 0, LOGICAL_H);
    grad.addColorStop(0, '#111a33');
    grad.addColorStop(1, '#0a0f20');
    ctx.fillStyle = grad;
    ctx.fillRect(0, 0, LOGICAL_W, LOGICAL_H);

    ctx.fillStyle = '#161f3b';
    ctx.fillRect(LANE_LEFT, 0, LANE_W, LOGICAL_H);

    // scrolling center divider
    ctx.strokeStyle = 'rgba(255,255,255,0.12)';
    ctx.setLineDash([14, 16]);
    ctx.lineWidth = 2;
    const off = (run.traveled * 0.6) % 30;
    ctx.beginPath();
    ctx.moveTo(LOGICAL_W / 2, -off);
    ctx.lineTo(LOGICAL_W / 2, LOGICAL_H);
    ctx.stroke();
    ctx.setLineDash([]);

    ctx.strokeStyle = 'rgba(56,189,248,0.4)';
    ctx.lineWidth = 3;
    ctx.strokeRect(LANE_LEFT, 0, LANE_W, LOGICAL_H);

    for (const ent of run.entities) {
      const screenY = PLAYER_Y - (ent.worldY - run.traveled);
      if (screenY < -140 || screenY > LOGICAL_H + 60) continue;
      if (ent.type === 'gate') drawGate(ent, screenY);
      else drawEnemyCluster(ent, screenY, ent.type === 'boss');
    }

    drawPlayerCluster();

    for (const f of run.floaters) {
      ctx.globalAlpha = Math.max(0, Math.min(1, f.life / 0.6));
      ctx.fillStyle = f.color;
      ctx.font = '800 20px -apple-system, sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText(f.text, f.x, f.y);
      ctx.globalAlpha = 1;
    }
  }

  function drawGate(ent, y) {
    if (ent.resolved) return;
    const half = LANE_W / 2;
    ctx.fillStyle = 'rgba(74,222,128,0.16)';
    if (ent.left.kind === 'sub') ctx.fillStyle = 'rgba(248,113,113,0.16)';
    ctx.fillRect(LANE_LEFT, y - 26, half, 52);
    ctx.fillStyle = 'rgba(74,222,128,0.16)';
    if (ent.right.kind === 'sub') ctx.fillStyle = 'rgba(248,113,113,0.16)';
    ctx.fillRect(LANE_LEFT + half, y - 26, half, 52);

    ctx.strokeStyle = 'rgba(255,255,255,0.35)';
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(LOGICAL_W / 2, y - 26);
    ctx.lineTo(LOGICAL_W / 2, y + 26);
    ctx.stroke();

    ctx.font = '800 22px -apple-system, sans-serif';
    ctx.textAlign = 'center';
    ctx.fillStyle = '#f1f5f9';
    ctx.fillText(gateLabel(ent.left), LANE_LEFT + half / 2, y + 7);
    ctx.fillText(gateLabel(ent.right), LANE_LEFT + half * 1.5, y + 7);
  }

  function drawEnemyCluster(ent, y, isBoss) {
    if (ent.resolved) return;
    const r = clusterRadius(ent.enemyCount) * (isBoss ? 1.15 : 1);
    ctx.fillStyle = isBoss ? 'rgba(168,85,247,0.9)' : 'rgba(248,113,113,0.85)';
    const dots = Math.min(60, Math.max(6, Math.round(Math.sqrt(ent.enemyCount) * 2)));
    for (let i = 0; i < dots; i++) {
      const a = (i / dots) * Math.PI * 2 + ent.worldY;
      const rr = r * (0.3 + 0.6 * ((i % 3) / 3));
      ctx.beginPath();
      ctx.arc(LOGICAL_W / 2 + Math.cos(a) * rr, y + Math.sin(a) * rr * 0.7, 4.2, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.font = '800 15px -apple-system, sans-serif';
    ctx.textAlign = 'center';
    ctx.fillStyle = '#fff';
    ctx.fillText(String(ent.enemyCount), LOGICAL_W / 2, y + r + 16);
    ctx.font = '700 10px -apple-system, sans-serif';
    ctx.fillStyle = 'rgba(255,255,255,0.7)';
    ctx.fillText(isBoss ? 'STRONGHOLD' : 'OUTPOST', LOGICAL_W / 2, y - r - 8);
  }

  function drawPlayerCluster() {
    const r = clusterRadius(run.troopCount);
    const dots = Math.min(80, Math.max(4, Math.round(Math.sqrt(run.troopCount) * 2.4)));
    ctx.fillStyle = '#38bdf8';
    for (let i = 0; i < dots; i++) {
      const a = (i / dots) * Math.PI * 2 + run.traveled * 0.02;
      const rr = r * (0.25 + 0.65 * ((i % 4) / 4));
      ctx.beginPath();
      ctx.arc(run.playerX + Math.cos(a) * rr, PLAYER_Y + Math.sin(a) * rr * 0.7, 4.6, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.font = '800 16px -apple-system, sans-serif';
    ctx.textAlign = 'center';
    ctx.fillStyle = '#fff';
    ctx.fillText(String(run.troopCount), run.playerX, PLAYER_Y + r + 18);
  }

  // ---------- Loop ----------
  function loop(ts) {
    const dt = Math.min(0.05, (ts - lastTime) / 1000 || 0);
    lastTime = ts;
    update(dt);
    render();
    requestAnimationFrame(loop);
  }
  requestAnimationFrame((ts) => { lastTime = ts; requestAnimationFrame(loop); });

  // ---------- UI wiring ----------
  const screens = {
    home: document.getElementById('screen-home'),
    upgrades: document.getElementById('screen-upgrades'),
    result: document.getElementById('screen-result'),
    pause: document.getElementById('screen-pause'),
  };
  const hud = document.getElementById('hud');

  function showScreen(name) {
    for (const el of Object.values(screens)) el.classList.add('hidden');
    if (name) screens[name].classList.remove('hidden');
  }

  function updateHud() {
    document.getElementById('hud-level').textContent = run.level;
    document.getElementById('hud-count').textContent = run.troopCount;
    const pct = clamp((run.traveled / run.length) * 100, 0, 100);
    document.getElementById('hud-progress').style.width = `${pct}%`;
  }

  function goHome() {
    state = State.HOME;
    showScreen('home');
    hud.classList.add('hidden');
    document.getElementById('home-level').textContent = progress.level;
    document.getElementById('home-coins').textContent = progress.coins;
  }

  function startLevel(levelNum) {
    resetRun(levelNum);
    state = State.PLAYING;
    showScreen(null);
    hud.classList.remove('hidden');
    updateHud();
  }

  function showResult() {
    state = State.RESULT;
    const title = document.getElementById('result-title');
    title.textContent = run.outcome === 'win' ? 'Victory!' : 'Overrun!';
    title.className = run.outcome === 'win' ? 'screen-title win' : 'screen-title lose';
    document.getElementById('result-troops').textContent = run.troopCount;
    document.getElementById('result-coins').textContent = run.coinsEarned;
    document.getElementById('btn-continue').classList.toggle('hidden', run.outcome !== 'win');
    showScreen('result');
    hud.classList.add('hidden');
  }

  function renderUpgrades() {
    document.getElementById('upg-coins').textContent = progress.coins;
    const list = document.getElementById('upgrade-list');
    list.innerHTML = '';
    const ups = progress.upgrades;
    for (const def of UPGRADE_DEFS) {
      const lvl = ups[def.key] || 0;
      const maxed = lvl >= def.maxLevel;
      const cost = def.cost(lvl);
      const card = document.createElement('div');
      card.className = 'upgrade-card';
      card.innerHTML = `
        <div class="upgrade-info">
          <div class="upgrade-name">${def.name}</div>
          <div class="upgrade-desc">${def.desc}</div>
          <div class="upgrade-level">Level ${lvl} / ${def.maxLevel}</div>
        </div>
        <button class="upgrade-buy" ${maxed || progress.coins < cost ? 'disabled' : ''}>
          ${maxed ? 'MAX' : `🪙 ${cost}`}
        </button>
      `;
      const btn = card.querySelector('button');
      if (!maxed) {
        btn.addEventListener('click', () => {
          if (progress.coins < cost) return;
          sfx.play('click');
          progress.coins = progress.coins - cost;
          const next = { ...progress.upgrades };
          next[def.key] = lvl + 1;
          progress.upgrades = next;
          renderUpgrades();
        });
      }
      list.appendChild(card);
    }
  }

  document.getElementById('btn-play').addEventListener('click', () => {
    sfx.play('click');
    startLevel(progress.level);
  });
  document.getElementById('btn-upgrades').addEventListener('click', () => {
    sfx.play('click');
    renderUpgrades();
    showScreen('upgrades');
  });
  document.getElementById('btn-upgrades-back').addEventListener('click', () => {
    sfx.play('click');
    goHome();
  });
  document.getElementById('btn-continue').addEventListener('click', () => {
    sfx.play('click');
    startLevel(progress.level);
  });
  document.getElementById('btn-retry').addEventListener('click', () => {
    sfx.play('click');
    startLevel(run.level);
  });
  document.getElementById('btn-menu').addEventListener('click', () => {
    sfx.play('click');
    goHome();
  });
  document.getElementById('pause-btn').addEventListener('click', () => {
    if (state !== State.PLAYING) return;
    sfx.play('click');
    state = State.PAUSED;
    showScreen('pause');
  });
  document.getElementById('btn-resume').addEventListener('click', () => {
    sfx.play('click');
    state = State.PLAYING;
    showScreen(null);
  });
  document.getElementById('btn-pause-menu').addEventListener('click', () => {
    sfx.play('click');
    goHome();
  });

  goHome();
})();
