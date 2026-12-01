import { api } from './js/api.js';
import { loadCatalog, bindCatalogSearch } from './js/catalog.js';
import { loadAdmin, bindAdminEvents } from './js/admin.js';
import { loadReports, bindReportEvents } from './js/reports.js';

const meta = await api('/api/meta');

function setView(view) {
  document.querySelectorAll('.top-nav-item').forEach((item) => {
    item.classList.toggle('active', item.dataset.view === view);
  });
}

async function openView(view) {
  document.querySelector('#alert-area').innerHTML = '';
  setView(view);

  if (view === 'catalog') {
    await loadCatalog();
  } else if (view === 'admin') {
    document.querySelector('.catalog-hero').classList.add('compact');
    document.querySelector('#page-title').textContent = 'Área administrativa';
    document.querySelector('#page-subtitle').textContent = 'Gerencie as tabelas do banco e execute operações CRUD.';
    loadAdmin(meta);
  } else {
    document.querySelector('.catalog-hero').classList.add('compact');
    document.querySelector('#page-title').textContent = 'Relatórios SQL';
    document.querySelector('#page-subtitle').textContent = 'Consultas exigidas pelo trabalho executadas no PostgreSQL.';
    loadReports(meta);
  }
}

document.querySelector('#btn-home').addEventListener('click', () => openView('catalog'));
document.querySelectorAll('.top-nav-item').forEach((item) => {
  item.addEventListener('click', () => openView(item.dataset.view));
});

bindCatalogSearch();
bindAdminEvents(meta);
bindReportEvents();
await openView('catalog');
