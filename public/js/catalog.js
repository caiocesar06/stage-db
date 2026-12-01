import { api } from './api.js';
import { $, escapeHtml, showAlert } from './dom.js';

let events = [];

export function bindCatalogSearch() {
  $('#catalog-search').addEventListener('input', (event) => render(event.target.value));
  $('#content').addEventListener('click', (event) => {
    const button = event.target.closest('[data-register-event]');
    if (button) openSignup(button.dataset.registerEvent, button.dataset.eventTitle);
  });

  $('#signup-close').addEventListener('click', closeSignup);
  $('#signup-cancel').addEventListener('click', closeSignup);
  $('#signup-form').addEventListener('submit', submitSignup);
}

export async function loadCatalog() {
  $('.catalog-hero').classList.remove('compact');
  $('#page-title').textContent = 'Encontre seu próximo evento';
  $('#page-subtitle').textContent = 'Shows, esportes, palestras e encontros acadêmicos em um só lugar.';
  $('#catalog-search').value = '';

  try {
    events = (await api('/api/eventos-publicos')).eventos;
    render();
  } catch (error) {
    showAlert('error', `Não foi possível carregar os eventos: ${error.message}`);
  }
}

function render(search = '') {
  const term = search.trim().toLowerCase();
  const filtered = events.filter((event) =>
    [event.titulo, event.nome_local, event.cidade, event.tipo_evento]
      .some((value) => String(value || '').toLowerCase().includes(term))
  );

  const sections = [
    ['ARTISTICO', 'Eventos artísticos', 'Arte, música e cultura'],
    ['ESPORTIVO', 'Eventos esportivos', 'Competições e atividades físicas'],
    ['ACADEMICO', 'Eventos acadêmicos', 'Conhecimento, pesquisa e carreira'],
    ['OUTROS', 'Outros eventos', 'Feiras, encontros e experiências'],
  ];

  $('#content').innerHTML = sections.map(([type, title, subtitle]) => {
    const items = filtered.filter((event) => event.tipo_evento === type);
    return items.length ? `
      <section class="event-section">
        <div class="section-heading">
          <div><p>${subtitle}</p><h2>${title}</h2></div>
          <span>${items.length} evento${items.length === 1 ? '' : 's'}</span>
        </div>
        <div class="event-grid">${items.map(card).join('')}</div>
      </section>` : '';
  }).join('') || `
    <div class="empty-state">
      <h2>Nenhum evento encontrado</h2>
      <p>Tente buscar por outro título, local ou categoria.</p>
    </div>`;
}

function card(event) {
  const occupied = Number(event.total_inscritos || 0);
  const soldOut = occupied >= Number(event.vagas_totais);
  const percent = event.vagas_totais
    ? Math.min(100, Math.round((occupied * 100) / event.vagas_totais))
    : 0;
  const date = formatDate(event.data_inicio);

  return `
    <article class="event-card">
      <div class="event-cover cover-${event.tipo_evento.toLowerCase()}">
        <span class="event-category">${categoryLabel(event.tipo_evento)}</span>
        <div class="event-date"><strong>${date.day}</strong><span>${date.month}</span></div>
      </div>
      <div class="event-body">
        <h3>${escapeHtml(event.titulo)}</h3>
        <p class="event-highlight">${escapeHtml(event.destaque || 'Inscrições abertas')}</p>
        <p class="event-location">⌖ ${escapeHtml(event.nome_local)} · ${escapeHtml(event.cidade)}</p>
        <div class="event-progress"><span style="width:${percent}%"></span></div>
        <div class="event-footer">
          <strong>${formatPrice(event.valor_inscricao)}</strong>
          <span>${occupied}/${event.vagas_totais} inscritos</span>
        </div>
        <button class="btn btn-primary event-cta" type="button"
          data-register-event="${event.cod_evento}" data-event-title="${escapeHtml(event.titulo)}"
          ${soldOut ? 'disabled' : ''}>
          ${soldOut ? 'Esgotado' : 'Inscrever-se'}
        </button>
      </div>
    </article>`;
}

function categoryLabel(type) {
  return { ARTISTICO: 'Artístico', ESPORTIVO: 'Esportivo', ACADEMICO: 'Acadêmico', OUTROS: 'Outros' }[type] || type;
}

function formatDate(value) {
  if (!value) return { day: '--', month: 'A confirmar' };
  const date = new Date(`${value}T12:00:00`);
  return {
    day: new Intl.DateTimeFormat('pt-BR', { day: '2-digit' }).format(date),
    month: new Intl.DateTimeFormat('pt-BR', { month: 'short' }).format(date),
  };
}

function formatPrice(value) {
  if (Number(value) === 0) return 'Gratuito';
  return new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' }).format(Number(value));
}

function openSignup(eventId, title) {
  $('#signup-form').reset();
  $('#signup-error').classList.add('hidden');
  $('#signup-title').textContent = `Inscrição: ${title}`;
  $('#signup-backdrop').dataset.eventId = eventId;
  $('#signup-backdrop').classList.remove('hidden');
}

function closeSignup() {
  $('#signup-backdrop').classList.add('hidden');
}

async function submitSignup(event) {
  event.preventDefault();
  const backdrop = $('#signup-backdrop');
  const form = Object.fromEntries(new FormData(event.currentTarget).entries());

  try {
    await api(`/api/eventos/${backdrop.dataset.eventId}/inscricoes`, {
      method: 'POST',
      body: JSON.stringify(form),
    });
    closeSignup();
    showAlert('success', 'Inscrição registrada com sucesso.');
    await loadCatalog();
  } catch (error) {
    const message = $('#signup-error');
    message.textContent = error.detail ? `${error.message}: ${error.detail}` : error.message;
    message.classList.remove('hidden');
  }
}
