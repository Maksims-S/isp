'use strict';

const games = [
  { id: 'warframe', title: 'Warframe', category: 'action', genre: 'Darbība', image: 'trending-01.jpg', mode: 'Solo vai komandā', description: 'Ātras cīņas un zinātniskās fantastikas pasaule. Izvēlies savu Warframe, apgūsti tā spējas un dodies misijās viens vai kopā ar draugiem.' },
  { id: 'apex', title: 'Apex Legends', category: 'action', genre: 'Darbība', image: 'top-game-03.jpg', mode: 'Daudzspēlētāju', description: 'Komandas šāvējspēle, kurā katram tēlam ir savas spējas. Svarīga ir ne tikai precizitāte, bet arī sadarbība un pareizais lēmums īstajā brīdī.' },
  { id: 'destiny', title: 'Destiny 2', category: 'adventure', genre: 'Piedzīvojumi', image: 'top-game-06.jpg', mode: 'Solo vai komandā', description: 'Kosmiski piedzīvojumi, stāsta misijas un kopīgi izaicinājumi. Atklāj Saules sistēmas pasaules un atrodi savu spēles stilu.' },
  { id: 'dota', title: 'Dota 2', category: 'strategy', genre: 'Stratēģija', image: 'categories-02.jpg', mode: 'Daudzspēlētāju', description: 'Divas komandas, viena karte un neskaitāmas taktikas. Izvēlies varoni, sadarbojies ar komandu un pielāgo plānu katram mačam.' },
  { id: 'pubg', title: 'PUBG: Battlegrounds', category: 'action', genre: 'Darbība', image: 'top-game-02.jpg', mode: 'Daudzspēlētāju', description: 'Izdzīvošanas šāvējspēle ar atvērtu karti un mainīgu spēles laukumu. Izvēlies piezemēšanās vietu un pārdomā katru nākamo soli.' },
  { id: 'brawlhalla', title: 'Brawlhalla', category: 'action', genre: 'Darbība', image: 'categories-01.jpg', mode: 'Solo vai ar draugiem', description: 'Krāsaina platformu cīņas spēle īsiem, enerģiskiem mačiem. Izmēģini dažādus tēlus un izaicini draugus uz vēl vienu raundu.' },
  { id: 'sims', title: 'The Sims 4', category: 'relax', genre: 'Atpūta', image: 'top-game-04.jpg', mode: 'Vienspēlētāja', description: 'Izveido tēlus, iekārto mājokli un izstāsti savu stāstu. Mierīgam vakaram, kurā tempu un mērķus izvēlies pats.' },
  { id: 'lostark', title: 'Lost Ark', category: 'adventure', genre: 'Piedzīvojumi', image: 'top-game-05.jpg', mode: 'Daudzspēlētāju', description: 'Fantāzijas pasaule ar dažādām klasēm, izpēti un cīņām. Dodies ceļojumā un iepazīsti jaunus reģionus savā ritmā.' },
  { id: 'ac2', title: 'Assassin’s Creed II', category: 'adventure', genre: 'Piedzīvojumi', image: 'banner-image.jpg', mode: 'Vienspēlētāja', description: 'Iepazīsti renesanses Itāliju Ecio Auditore lomā. Stāsts, pilsētu izpēte un slepenas misijas vakaram, kuru gribas veltīt vienam piedzīvojumam.' },
];

const storageKey = 'lan-party.favorites.v1';
const knownIds = new Set(games.map(game => game.id));
const grid = document.querySelector('#game-grid');
const savedGrid = document.querySelector('#saved-grid');
const dialog = document.querySelector('#game-dialog');
const searchInput = document.querySelector('#game-search');
let filter = 'all';
let query = '';
let activeGame = null;
let dialogInvoker = null;
let saved = new Set();
let announcementTimer;

function storageWarning() { document.querySelector('#storage-warning').hidden = false; }
try {
  const stored = JSON.parse(localStorage.getItem(storageKey) || '[]');
  if (Array.isArray(stored)) saved = new Set(stored.filter(id => knownIds.has(id)));
} catch { storageWarning(); }

function announce(message) {
  clearTimeout(announcementTimer);
  document.querySelector('#announcement').textContent = message;
  announcementTimer = setTimeout(() => { document.querySelector('#announcement').textContent = ''; }, 4500);
}

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function gameImage(game) {
  const image = element('img');
  image.src = `assets/images/${game.image}`;
  image.alt = '';
  image.width = 300;
  image.height = 220;
  image.loading = 'lazy';
  return image;
}

function saveButton(game, removeOnly = false) {
  const button = element('button', `save-game${removeOnly ? ' remove-game' : ''}`);
  button.type = 'button';
  button.dataset.save = game.id;
  if (removeOnly) button.dataset.remove = 'true';
  updateSaveButton(button, game, removeOnly);
  return button;
}

function updateSaveButton(button, game, removeOnly = false) {
  const selected = saved.has(game.id);
  button.textContent = removeOnly ? '×' : selected ? '✓' : '+';
  button.setAttribute('aria-label', removeOnly ? `Izņemt no izlases: ${game.title}` : `Saglabāt izlasē: ${game.title}`);
  if (!removeOnly) button.setAttribute('aria-pressed', String(selected));
}

function renderCatalog() {
  const normalized = query.toLocaleLowerCase('lv');
  const visible = games.filter(game => (filter === 'all' || game.category === filter) && `${game.title} ${game.genre}`.toLocaleLowerCase('lv').includes(normalized));
  grid.replaceChildren(...visible.map(game => {
    const card = element('article', 'game-card');
    const header = element('header');
    const genre = element('span', 'game-category', game.genre);
    const heading = element('h3');
    const title = element('button', 'game-title', game.title);
    title.type = 'button';
    title.dataset.detail = game.id;
    title.lang = 'en';
    heading.append(title);
    header.append(genre, heading);
    card.append(gameImage(game), header, saveButton(game));
    return card;
  }));
  document.querySelector('#result-count').textContent = `${visible.length} ${visible.length === 1 ? 'spēle' : 'spēles'}`;
  document.querySelector('#no-results').hidden = visible.length > 0;
  document.querySelectorAll('[data-filter]').forEach(button => button.setAttribute('aria-pressed', String(button.dataset.filter === filter)));
}

function renderSaved() {
  document.querySelector('#saved-count').textContent = saved.size;
  document.querySelector('#favorites-empty').hidden = saved.size > 0;
  savedGrid.replaceChildren(...games.filter(game => saved.has(game.id)).map(game => {
    const card = element('article', 'saved-item');
    const copy = element('div');
    const heading = element('h3');
    const title = element('button', 'game-title', game.title);
    title.type = 'button';
    title.dataset.detail = game.id;
    title.lang = 'en';
    heading.append(title);
    copy.append(heading, element('p', '', game.genre));
    card.append(gameImage(game), copy, saveButton(game, true));
    return card;
  }));
}

function updateDialogSave() {
  if (!activeGame) return;
  const selected = saved.has(activeGame.id);
  const button = document.querySelector('#dialog-save');
  button.textContent = selected ? 'Izņemt no izlases' : 'Pievienot izlasei';
}

function toggleSave(id, trigger) {
  const game = games.find(item => item.id === id);
  if (!game) return;
  const wasSaved = saved.has(id);
  if (wasSaved) saved.delete(id); else saved.add(id);
  try { localStorage.setItem(storageKey, JSON.stringify([...saved])); } catch { storageWarning(); }
  // Keep the clicked catalog button in place so keyboard focus is not lost.
  grid.querySelectorAll('[data-save]').forEach(button => {
    const item = games.find(candidate => candidate.id === button.dataset.save);
    updateSaveButton(button, item);
  });
  const removedFromSaved = trigger?.dataset.remove === 'true';
  const previousIndex = removedFromSaved ? [...savedGrid.querySelectorAll('[data-remove]')].indexOf(trigger) : -1;
  renderSaved();
  if (removedFromSaved) {
    const buttons = savedGrid.querySelectorAll('[data-remove]');
    (buttons[Math.min(previousIndex, buttons.length - 1)] || document.querySelector('#izlase .button')).focus();
  }
  updateDialogSave();
  const message = wasSaved ? `${game.title} izņemta no izlases.` : `${game.title} pievienota izlasei.`;
  if (dialog.open) {
    document.querySelector('.dialog-note').textContent = message;
  } else announce(message);
}

function openGame(id, invoker) {
  const game = games.find(item => item.id === id);
  if (!game) return;
  activeGame = game;
  dialogInvoker = invoker;
  document.querySelector('#dialog-title').textContent = game.title;
  document.querySelector('#dialog-title').lang = 'en';
  document.querySelector('#dialog-category').textContent = game.genre;
  document.querySelector('#dialog-description').textContent = game.description;
  const image = document.querySelector('#dialog-image');
  image.src = `assets/images/${game.image}`;
  image.alt = '';
  const facts = document.querySelector('#dialog-facts');
  facts.replaceChildren(element('dt', '', 'Spēles veids'), element('dd', '', game.mode));
  document.querySelector('.dialog-note').textContent = 'Izlase tiek saglabāta tikai šajā pārlūkā.';
  updateDialogSave();
  dialog.showModal();
}

function updateUrl() {
  const url = new URL(location.href);
  if (query) url.searchParams.set('q', query); else url.searchParams.delete('q');
  if (filter !== 'all') url.searchParams.set('genre', filter); else url.searchParams.delete('genre');
  history.replaceState(null, '', url);
}

document.addEventListener('click', event => {
  const detail = event.target.closest('[data-detail]');
  if (detail) openGame(detail.dataset.detail, detail);
  const save = event.target.closest('[data-save]');
  if (save) toggleSave(save.dataset.save, save);
  const filterButton = event.target.closest('[data-filter]');
  if (filterButton) { filter = filterButton.dataset.filter; renderCatalog(); updateUrl(); }
  const shortcut = event.target.closest('[data-shortcut]');
  if (shortcut) {
    filter = shortcut.dataset.shortcut;
    query = '';
    searchInput.value = '';
    renderCatalog();
    updateUrl();
    document.querySelector('#catalog-title').focus();
  }
});

document.querySelector('#dialog-save').addEventListener('click', () => { if (activeGame) toggleSave(activeGame.id); });
dialog.addEventListener('close', () => {
  // Native focus return handles ordinary invokers. A removed saved card needs a remaining target.
  if (dialogInvoker && !dialogInvoker.isConnected) document.querySelector('#izlase .button').focus();
  activeGame = null;
  dialogInvoker = null;
});
document.querySelector('#search-form').addEventListener('submit', event => {
  event.preventDefault();
  query = searchInput.value.trim();
  filter = 'all';
  renderCatalog();
  updateUrl();
  document.querySelector('#catalog-title').focus();
});
document.querySelector('#reset-search').addEventListener('click', () => {
  query = '';
  filter = 'all';
  searchInput.value = '';
  renderCatalog();
  updateUrl();
  document.querySelector('#catalog-title').focus();
});

const params = new URLSearchParams(location.search);
query = (params.get('q') || '').trim();
searchInput.value = query;
const requestedGenre = params.get('genre');
if (games.some(game => game.category === requestedGenre)) filter = requestedGenre;
renderCatalog();
renderSaved();
