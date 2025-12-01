const inventoryRoot = document.getElementById('inventory');
const inventoryGrid = document.getElementById('inventory-grid');
const summaryWeight = document.getElementById('summary-weight');
const summarySlots = document.getElementById('summary-slots');
const summaryCategories = document.getElementById('summary-categories');
const subtitle = document.getElementById('inventory-subtitle');
const legend = document.getElementById('inventory-legend');
const closeButton = document.getElementById('inventory-close');
const resourceName = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'inventory';

const state = {
    visible: false,
    payload: null
};

const statusLabels = {
    hunger: 'Fome',
    thirst: 'Sede',
    stress: 'Stress'
};

const iconEmojis = {
    agua: '💧',
    cafe: '☕',
    sandes: '🥪',
    'pastel-nata': '🍮',
    galao: '🥛',
    'sumo-laranja': '🧃',
    'kit-medico': '🩺',
    'kit-rodoviario': '🛠️',
    desfibrilhador: '⚡',
    cartao: '💳',
    carta: '🪪',
    ferramenta: '🧰',
    radio: '📻',
    smartphone: '📱',
    tablet: '💻',
    router: '📶'
};

function resolveIconSymbol(item) {
    if (!item) return '📦';
    const candidates = [item.icon, item.name, item.category];
    for (const key of candidates) {
        if (key && iconEmojis[key]) {
            return iconEmojis[key];
        }
    }
    if (item.label) {
        return item.label.slice(0, 1).toUpperCase();
    }
    return '📦';
}

function post(action, data = {}) {
    fetch(`https://${resourceName}/${action}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8'
        },
        body: JSON.stringify(data)
    }).catch(() => {
        // Falha silenciosa para evitar erros na consola do jogador.
    });
}

function toggleVisibility(show) {
    state.visible = show;
    if (show) {
        inventoryRoot.classList.remove('hidden');
    } else {
        inventoryRoot.classList.add('hidden');
    }
}

function formatNumber(value, decimals = 1) {
    return Number(value || 0).toFixed(decimals).replace('.', ',');
}

function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
}

function buildLegend(categories = {}) {
    legend.innerHTML = '';
    Object.entries(categories).forEach(([key, info]) => {
        const pill = document.createElement('span');
        pill.className = 'legend-pill';
        const colour = document.createElement('span');
        colour.style.background = info.colour || 'rgba(255,255,255,0.35)';
        const label = document.createElement('strong');
        label.textContent = info.label || key;
        pill.append(colour, label);
        legend.appendChild(pill);
    });
}

function renderSummary(summary = {}, items = []) {
    summaryWeight.textContent = `${formatNumber(summary.weight, 1)} / ${formatNumber(summary.maxWeight, 1)} kg`;
    summarySlots.textContent = `${summary.usedSlots || 0} / ${summary.maxSlots || 0}`;

    const categorySet = new Set();
    items.forEach((item) => {
        if (item.categoryLabel) {
            categorySet.add(item.categoryLabel);
        } else if (item.category) {
            categorySet.add(item.category);
        }
    });
    summaryCategories.textContent = categorySet.size;
    subtitle.textContent = `Capacidade disponível: ${formatNumber((summary.maxWeight || 0) - (summary.weight || 0), 1)} kg livres.`;
}

function createInfoBlock(title, value) {
    const container = document.createElement('div');
    container.textContent = title ? `${title}: ${value}` : value;
    return container;
}

function formatEffects(effects = {}) {
    const entries = [];
    Object.entries(effects).forEach(([key, value]) => {
        const label = statusLabels[key] || key;
        if (typeof value === 'number' && value !== 0) {
            const prefix = value > 0 ? '+' : '';
            entries.push(`${label} ${prefix}${value}`);
        }
    });
    return entries;
}

function renderItems(items = [], categories = {}) {
    inventoryGrid.innerHTML = '';

    if (!items.length) {
        const placeholder = document.createElement('div');
        placeholder.className = 'inventory__placeholder';
        placeholder.innerHTML = '<p>O inventário está vazio. Conclua tarefas, trabalhos ou compras para recolher novos itens.</p>';
        inventoryGrid.appendChild(placeholder);
        return;
    }

    items.forEach((item) => {
        const card = document.createElement('article');
        card.className = 'item-card';
        card.dataset.slot = item.slot;

        const header = document.createElement('div');
        header.className = 'item-card__header';

        const heading = document.createElement('div');
        heading.className = 'item-card__heading';

        const emblem = document.createElement('span');
        emblem.className = 'item-card__icon';
        emblem.textContent = resolveIconSymbol(item);
        emblem.title = item.icon || item.name || '';

        const name = document.createElement('span');
        name.className = 'item-card__name';
        name.textContent = item.label || item.name;

        heading.append(emblem, name);

        const count = document.createElement('span');
        count.className = 'item-card__count';
        count.textContent = `x${item.count}`;

        header.append(heading, count);
        card.appendChild(header);

        if (item.categoryLabel || item.category) {
            const badge = document.createElement('span');
            badge.className = 'item-card__category';
            badge.textContent = item.categoryLabel || item.category;
            if (item.category && categories[item.category] && categories[item.category].colour) {
                badge.style.background = `${categories[item.category].colour}33`;
                badge.style.border = `1px solid ${categories[item.category].colour}88`;
            }
            card.appendChild(badge);
        }

        if (item.description) {
            const description = document.createElement('p');
            description.className = 'item-card__description';
            description.textContent = item.description;
            card.appendChild(description);
        }

        const meta = document.createElement('div');
        meta.className = 'item-card__meta';
        meta.append(
            createInfoBlock('Peso', `${formatNumber(item.weight, 2)} kg`),
            createInfoBlock('Total', `${formatNumber(item.totalWeight, 2)} kg`),
            createInfoBlock('Qualidade', `${item.quality || 100}%`)
        );
        card.appendChild(meta);

        const metadataEntries = [];
        Object.entries(item.catalogMetadata || {}).forEach(([key, value]) => {
            metadataEntries.push(`${key}: ${value}`);
        });
        Object.entries(item.metadata || {}).forEach(([key, value]) => {
            metadataEntries.push(`${key}: ${value}`);
        });
        if (metadataEntries.length) {
            const metadataBlock = document.createElement('div');
            metadataBlock.className = 'item-card__metadata';
            metadataEntries.forEach((text) => metadataBlock.appendChild(createInfoBlock('', text)));
            card.appendChild(metadataBlock);
        }

        const effectEntries = formatEffects(item.effects);
        if (effectEntries.length) {
            const effectsBlock = document.createElement('div');
            effectsBlock.className = 'item-card__effects';
            effectEntries.forEach((text) => effectsBlock.appendChild(createInfoBlock('Efeito', text)));
            card.appendChild(effectsBlock);
        }

        const actions = document.createElement('div');
        actions.className = 'item-card__actions';

        const quantityInput = document.createElement('input');
        quantityInput.type = 'number';
        quantityInput.min = '1';
        quantityInput.max = String(item.count);
        quantityInput.value = String(item.count);
        quantityInput.className = 'item-card__quantity';
        quantityInput.dataset.slot = item.slot;
        actions.appendChild(quantityInput);

        const useButton = document.createElement('button');
        useButton.dataset.action = 'use';
        useButton.dataset.slot = item.slot;
        useButton.type = 'button';
        useButton.textContent = 'Usar';
        if (!item.consumable) {
            useButton.disabled = true;
            useButton.title = 'Este item não é consumível.';
            useButton.style.opacity = '0.55';
        }
        actions.appendChild(useButton);

        const dropButton = document.createElement('button');
        dropButton.dataset.action = 'drop';
        dropButton.dataset.slot = item.slot;
        dropButton.type = 'button';
        dropButton.textContent = 'Largar';
        actions.appendChild(dropButton);

        card.appendChild(actions);
        inventoryGrid.appendChild(card);
    });
}

function update(payload = {}) {
    state.payload = payload;
    const summary = payload.summary || {};
    const items = payload.items || [];
    const categories = payload.categories || {};
    renderSummary(summary, items);
    buildLegend(categories);
    renderItems(items, categories);
}

window.addEventListener('message', (event) => {
    const data = event.data || {};
    if (data.action === 'inventory:visible') {
        toggleVisibility(Boolean(data.visible));
    }
    if (data.action === 'inventory:update') {
        update(data.payload || {});
    }
});

closeButton?.addEventListener('click', () => {
    post('inventory:close');
});

inventoryGrid.addEventListener('click', (event) => {
    const button = event.target.closest('button[data-action]');
    if (!button) return;

    const slot = Number(button.dataset.slot);
    if (!slot) return;

    if (button.dataset.action === 'use') {
        post('inventory:use', { slot });
        return;
    }

    if (button.dataset.action === 'drop') {
        const card = button.closest('.item-card');
        const input = card ? card.querySelector('.item-card__quantity') : null;
        const max = input ? Number(input.max) : 1;
        const desired = input ? Number(input.value) : 1;
        const count = clamp(desired || 1, 1, max || 1);
        post('inventory:drop', { slot, count });
        if (input) {
            input.value = Math.max(1, Math.min(max || 1, count));
        }
    }
});

inventoryGrid.addEventListener('input', (event) => {
    const input = event.target;
    if (!input.classList.contains('item-card__quantity')) return;
    const max = Number(input.max) || 1;
    const min = Number(input.min) || 1;
    input.value = clamp(Number(input.value) || min, min, max);
});

// Garantir estado inicial oculto
toggleVisibility(false);
