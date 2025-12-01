const app = document.getElementById('app');
const titleEl = document.getElementById('menu-title');
const subtitleEl = document.getElementById('menu-subtitle');
const taglineEl = document.getElementById('menu-tagline');
const highlightsEl = document.getElementById('menu-highlights');
const buttonsEl = document.getElementById('menu-buttons');
const hintEl = document.getElementById('menu-hint');
const toastEl = document.getElementById('menu-toast');

let toastTimeout = null;
let currentConfig = null;

const actionIcons = {
  enter: '🚀',
  command: '🧭',
  copy: '🔗',
  event: '🎭',
  server_event: '🛰️'
};

const invoke = (name, payload = {}) => {
  fetch(`https://startmenu/${name}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8'
    },
    body: JSON.stringify(payload)
  }).catch(() => {});
};

const showToast = (message) => {
  if (!toastEl) return;
  toastEl.textContent = message;
  toastEl.classList.add('visible');

  if (toastTimeout) {
    clearTimeout(toastTimeout);
  }

  toastTimeout = setTimeout(() => {
    toastEl.classList.remove('visible');
  }, 2400);
};

const copyToClipboard = async (text) => {
  try {
    await navigator.clipboard.writeText(text);
    showToast('Convite copiado para a área de transferência.');
  } catch (error) {
    showToast('Não foi possível copiar automaticamente.');
  }
};

const clearChildren = (element) => {
  if (!element) return;
  while (element.firstChild) {
    element.removeChild(element.firstChild);
  }
};

const renderHighlights = (items = []) => {
  clearChildren(highlightsEl);
  items.forEach((text) => {
    const card = document.createElement('div');
    card.className = 'highlight-card';

    const icon = document.createElement('span');
    icon.textContent = '✦';

    const label = document.createElement('p');
    label.textContent = text;

    card.appendChild(icon);
    card.appendChild(label);
    highlightsEl.appendChild(card);
  });
};

const renderButtons = (buttons = []) => {
  clearChildren(buttonsEl);
  buttons.forEach((button) => {
    const entry = document.createElement('button');
    entry.type = 'button';
    entry.className = 'menu-button';
    if (button.emphasis) {
      entry.classList.add('menu-button--primary');
    }

    const content = document.createElement('div');
    content.className = 'menu-button__content';

    const label = document.createElement('span');
    label.className = 'menu-button__label';
    label.textContent = button.label || 'Ação';

    const description = document.createElement('span');
    description.className = 'menu-button__description';
    description.textContent = button.description || '';

    const icon = document.createElement('span');
    icon.className = 'menu-button__icon';
    icon.textContent = actionIcons[button.action] || '➜';

    content.appendChild(label);
    content.appendChild(description);
    entry.appendChild(content);
    entry.appendChild(icon);

    entry.addEventListener('click', () => {
      invoke('button', { id: button.id });
    });

    buttonsEl.appendChild(entry);
  });
};

const openMenu = (data) => {
  currentConfig = data;
  app.classList.remove('hidden');

  document.documentElement.style.setProperty('--accent', data.accent || '#f6b73c');
  titleEl.textContent = data.title || 'Lusitano Roleplay';
  subtitleEl.textContent = data.subtitle || '';
  taglineEl.textContent = data.tagline || '';
  hintEl.textContent = `Prima ${data.reopenKey || 'F1'} para reabrir o menu inicial.`;

  renderHighlights(data.highlights || []);
  renderButtons(data.buttons || []);
};

const closeMenu = () => {
  app.classList.add('hidden');
};

window.addEventListener('message', (event) => {
  const { action, config, message, text } = event.data || {};

  if (action === 'open') {
    openMenu(config || {});
  }

  if (action === 'close') {
    closeMenu();
  }

  if (action === 'toast' && message) {
    showToast(message);
  }

  if (action === 'copy') {
    if (text) {
      copyToClipboard(text);
    } else {
      showToast('Nada para copiar.');
    }
  }
});

window.addEventListener('keydown', (event) => {
  if (event.key === 'Escape') {
    invoke('close', {});
  }
});
