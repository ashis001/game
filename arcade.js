import { arcade, todayKey } from './shared/sdk.js';

const gridEl = document.getElementById('games-grid');
const searchEl = document.getElementById('search-input');
const categoryFiltersEl = document.getElementById('category-filters');
const statusFiltersEl = document.getElementById('status-filters');
const playableCountEl = document.getElementById('playable-count');
const streakBadgeEl = document.getElementById('streak-badge');
const seedBadgeEl = document.getElementById('seed-badge');

const stageOverlayEl = document.getElementById('stage-overlay');
const stageTitleEl = document.getElementById('stage-title');
const stageCategoryEl = document.getElementById('stage-category');
const stageDirectLinkEl = document.getElementById('stage-direct-link');
const stageFrameEl = document.getElementById('stage-frame');
const stageCloseEl = document.getElementById('stage-close');

let allGames = [];
let activeCategory = 'All';
let activeStatus = 'all';
let searchQuery = '';

function isPlayable(game) {
  return game.status === 'playable' || game.status === 'built' || game.status === 'ready';
}

function updateHeaderBadges() {
  const playable = allGames.filter(isPlayable).length;
  playableCountEl.textContent = `${playable} / ${allGames.length} Playable`;

  const streak = arcade.getStreak();
  streakBadgeEl.textContent = `Streak: ${streak.count}d`;
  seedBadgeEl.textContent = `Daily Seed: ${todayKey()}`;
}

function renderCategories() {
  const categories = ['All', ...new Set(allGames.map((g) => g.category))];
  categoryFiltersEl.innerHTML = '';
  for (const cat of categories) {
    const btn = document.createElement('button');
    btn.className = `pill${cat === activeCategory ? ' active' : ''}`;
    btn.textContent = cat;
    btn.addEventListener('click', () => {
      arcade.playSound('click');
      activeCategory = cat;
      renderCategories();
      renderGrid();
    });
    categoryFiltersEl.appendChild(btn);
  }
}

function openStage(game) {
  arcade.playSound('click');
  stageTitleEl.textContent = `#${game.id} ${game.title}`;
  stageCategoryEl.textContent = game.category;
  stageDirectLinkEl.href = game.path;
  stageFrameEl.src = game.path;
  stageOverlayEl.classList.remove('hidden');
}

function closeStage() {
  stageOverlayEl.classList.add('hidden');
  stageFrameEl.src = 'about:blank';
  updateHeaderBadges();
  renderGrid();
}

function renderGrid() {
  const q = searchQuery.trim().toLowerCase();
  const filtered = allGames.filter((game) => {
    if (activeCategory !== 'All' && game.category !== activeCategory) return false;
    const playable = isPlayable(game);
    if (activeStatus === 'playable' && !playable) return false;
    if (activeStatus === 'planned' && playable) return false;
    if (q) {
      const hay = `${game.id} ${game.title} ${game.category} ${game.inspiration} ${game.innovativeTwist}`.toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });

  gridEl.innerHTML = '';
  if (filtered.length === 0) {
    const empty = document.createElement('div');
    empty.className = 'empty-state';
    empty.textContent = 'No games match your current filters.';
    gridEl.appendChild(empty);
    return;
  }

  for (const game of filtered) {
    const playable = isPlayable(game);
    const best = arcade.getBestScore(`${game.id}-${game.slug}`);

    const card = document.createElement('article');
    card.className = `game-card${playable ? '' : ' is-planned'}`;
    card.dataset.gameId = game.id;

    card.innerHTML = `
      <div>
        <div class="card-top">
          <span class="card-id">#${game.id} · ${game.category}</span>
          <span class="badge ${playable ? 'badge-success' : ''}">${playable ? 'Playable' : 'Planned'}</span>
        </div>
        <h2 class="card-title">${game.title}</h2>
        <div class="card-inspiration">Inspired by ${game.inspiration}</div>
        <p class="card-twist">${game.innovativeTwist}</p>
      </div>
      <div class="card-footer">
        <span class="card-best">Best: ${best > 0 ? best.toLocaleString() : '—'}</span>
        <div class="hud-group" style="gap: 6px;"></div>
      </div>
    `;

    const actionsEl = card.querySelector('.card-footer .hud-group');
    if (playable) {
      const playBtn = document.createElement('button');
      playBtn.className = 'btn btn-sm btn-primary';
      playBtn.textContent = 'Play';
      playBtn.addEventListener('click', () => openStage(game));

      const link = document.createElement('a');
      link.className = 'btn btn-sm';
      link.href = game.path;
      link.textContent = 'Direct';
      actionsEl.append(playBtn, link);
    } else {
      const badgeBtn = document.createElement('span');
      badgeBtn.className = 'card-id';
      badgeBtn.textContent = 'In Queue';
      actionsEl.append(badgeBtn);
    }

    gridEl.appendChild(card);
  }
}

async function init() {
  arcade.init({ gameId: 'arcade-hub' });
  arcade.ready();

  searchEl.addEventListener('input', (e) => {
    searchQuery = e.target.value;
    renderGrid();
  });

  statusFiltersEl.querySelectorAll('.pill').forEach((btn) => {
    btn.addEventListener('click', () => {
      arcade.playSound('click');
      activeStatus = btn.dataset.status || 'all';
      statusFiltersEl.querySelectorAll('.pill').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      renderGrid();
    });
  });

  stageCloseEl.addEventListener('click', closeStage);
  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !stageOverlayEl.classList.contains('hidden')) {
      closeStage();
    }
  });
  window.addEventListener('message', (e) => {
    if (e.data?.type === 'arcade:gameover') {
      updateHeaderBadges();
    }
  });

  try {
    const res = await fetch('games/manifest.json');
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const manifest = await res.json();
    allGames = Array.isArray(manifest.games) ? manifest.games : [];
    updateHeaderBadges();
    renderCategories();
    renderGrid();
  } catch (err) {
    gridEl.innerHTML = `<div class="empty-state">Failed to load games/manifest.json: ${err.message}</div>`;
  }
}

init();
