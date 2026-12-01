import { api } from './api.js';
import { $, escapeHtml, showAlert } from './dom.js';

let meta;
let rows = [];
let modalState = null;

export function bindAdminEvents(metadata) {
  meta = metadata;

  $('#content').addEventListener('click', (event) => {
    const tableButton = event.target.closest('[data-table]');
    if (tableButton) loadTable(tableButton.dataset.table);

    const editButton = event.target.closest('[data-edit]');
    if (editButton) openEdit(editButton.dataset.table, JSON.parse(decodeURIComponent(editButton.dataset.keys)));

    const deleteButton = event.target.closest('[data-delete]');
    if (deleteButton) removeRow(deleteButton.dataset.table, JSON.parse(decodeURIComponent(deleteButton.dataset.keys)));
  });

  $('#modal-close').addEventListener('click', closeModal);
  $('#modal-cancel').addEventListener('click', closeModal);
  $('#crud-form').addEventListener('submit', submitModal);

  document.addEventListener('click', (event) => {
    if (event.target.id === 'btn-new') openCreate(event.target.dataset.table);
  });

  document.addEventListener('input', (event) => {
    if (event.target.id === 'filter-input') filterRows(event.target.value);
  });

  document.addEventListener('click', (event) => {
    if (event.target.id === 'btn-back-admin') loadAdmin(meta);
  });
}

export function loadAdmin(metadata = meta) {
  meta = metadata;
  $('#content').innerHTML = `
    <section class="admin-section">
      <div class="admin-heading"><div><p>Tabelas</p><h2>Gerenciamento do sistema</h2></div></div>
      <div class="table-directory">
        ${Object.entries(meta.tables).map(([name, config]) => `
          <button class="directory-card" type="button" data-table="${name}">
            <span class="directory-icon">${escapeHtml(config.label.charAt(0))}</span>
            <span><strong>${escapeHtml(config.label)}</strong><small>${escapeHtml(name)}</small></span>
          </button>`).join('')}
      </div>
    </section>`;
}

async function loadTable(tableName) {
  const config = meta.tables[tableName];
  $('#page-title').textContent = config.label;
  $('#page-subtitle').textContent = `Tabela ${tableName} · Chave: ${config.pk.join(', ')}`;

  try {
    rows = (await api(`/api/tabelas/${tableName}`)).rows;
    renderTable(tableName, config);
  } catch (error) {
    showAlert('error', error.message);
  }
}

function renderTable(tableName, config) {
  $('#content').innerHTML = `
    <div class="panel admin-panel">
      <div class="toolbar">
        <button class="text-button" id="btn-back-admin" type="button">← Todas as tabelas</button>
        <div class="toolbar-actions">
          <input id="filter-input" class="search-input" type="search" placeholder="Filtrar registros" />
          <button class="btn btn-primary" id="btn-new" data-table="${tableName}" type="button">+ Novo registro</button>
        </div>
      </div>
      <div class="table-wrap">
        <table>
          <thead><tr>
            ${config.columns.map((column) => `<th>${escapeHtml(column.label)}</th>`).join('')}
            <th>Ações</th>
          </tr></thead>
          <tbody id="table-body"></tbody>
        </table>
      </div>
    </div>`;
  renderRows(config, tableName, rows);
}

function renderRows(config, tableName, list) {
  $('#table-body').innerHTML = list.length ? list.map((row) => {
    const keys = {};
    config.pk.forEach((key) => { keys[key] = row[key]; });
    const encodedKeys = encodeURIComponent(JSON.stringify(keys));
    return `<tr>
      ${config.columns.map((column) => `<td>${escapeHtml(row[column.name])}</td>`).join('')}
      <td class="actions-cell">
        <button class="btn btn-secondary btn-sm" type="button" data-edit data-table="${tableName}" data-keys="${encodedKeys}">Editar</button>
        <button class="btn btn-danger btn-sm" type="button" data-delete data-table="${tableName}" data-keys="${encodedKeys}">Excluir</button>
      </td>
    </tr>`;
  }).join('') : `<tr><td colspan="${config.columns.length + 1}" class="empty-table">Nenhum registro encontrado.</td></tr>`;
}

function filterRows(term) {
  const activeTableButton = $('#btn-new');
  if (!activeTableButton) return;
  const tableName = activeTableButton.dataset.table;
  const config = meta.tables[tableName];
  const lower = term.toLowerCase();
  const filtered = rows.filter((row) =>
    Object.values(row).some((value) => String(value ?? '').toLowerCase().includes(lower))
  );
  renderRows(config, tableName, filtered);
}

async function openCreate(tableName) {
  modalState = { mode: 'create', tableName, keys: null };
  await openModal(tableName);
}

async function openEdit(tableName, keys) {
  const row = rows.find((item) =>
    Object.entries(keys).every(([key, value]) => String(item[key]) === String(value))
  );
  modalState = { mode: 'edit', tableName, keys };
  await openModal(tableName, row);
}

async function openModal(tableName, row = null) {
  const config = meta.tables[tableName];
  const isEdit = modalState.mode === 'edit';
  $('#modal-title').textContent = isEdit ? `Editar ${config.label}` : `Novo registro em ${config.label}`;
  $('#modal-error').classList.add('hidden');

  const options = (await api(`/api/tabelas/${tableName}/options`)).fkOptions;
  $('#form-fields').innerHTML = config.columns
    .filter((column) => !column.readonly && !(column.auto && !isEdit))
    .map((column) => fieldHtml(column, row?.[column.name], options, isEdit))
    .join('');
  $('#modal-backdrop').classList.remove('hidden');
}

function fieldHtml(column, value = '', options, isEdit) {
  const disabled = isEdit && column.pk ? 'disabled' : '';
  const required = column.required ? 'required' : '';
  let input;

  if (column.type === 'select') {
    input = `<select name="${column.name}" ${disabled} ${required}>
      <option value="">Selecione...</option>
      ${(options[column.name] || []).map((option) =>
        `<option value="${escapeHtml(option.value)}" ${String(option.value) === String(value) ? 'selected' : ''}>${escapeHtml(option.label)}</option>`
      ).join('')}
    </select>`;
  } else if (column.type === 'enum' || column.type === 'enum_num') {
    input = `<select name="${column.name}" ${disabled} ${required}>
      <option value="">Selecione...</option>
      ${column.options.map((option) =>
        `<option value="${escapeHtml(option)}" ${String(option) === String(value) ? 'selected' : ''}>${escapeHtml(option)}</option>`
      ).join('')}
    </select>`;
  } else {
    const type = column.type === 'decimal' || column.type === 'number' ? 'number'
      : column.type === 'date' ? 'date'
      : column.type === 'time' ? 'time'
      : column.type === 'email' ? 'email' : 'text';
    input = `<input type="${type}" name="${column.name}" value="${escapeHtml(value)}"
      ${column.type === 'decimal' ? 'step="0.01"' : ''} ${disabled} ${required}>`;
  }

  return `<div class="form-group">
    <label>${escapeHtml(column.label)}${column.pk ? ' (PK)' : ''}</label>${input}
  </div>`;
}

function closeModal() {
  $('#modal-backdrop').classList.add('hidden');
}

async function submitModal(event) {
  event.preventDefault();
  const data = Object.fromEntries(new FormData(event.target).entries());

  try {
    if (modalState.mode === 'create') {
      await api(`/api/tabelas/${modalState.tableName}`, { method: 'POST', body: JSON.stringify(data) });
      showAlert('success', 'Registro incluído com sucesso.');
    } else {
      await api(`/api/tabelas/${modalState.tableName}`, {
        method: 'PUT',
        body: JSON.stringify({ keys: modalState.keys, data }),
      });
      showAlert('success', 'Registro atualizado com sucesso.');
    }
    closeModal();
    await loadTable(modalState.tableName);
  } catch (error) {
    $('#modal-error').innerHTML = `<strong>Operação bloqueada pelo banco:</strong> ${escapeHtml(error.message)}${error.detail ? `<br>${escapeHtml(error.detail)}` : ''}`;
    $('#modal-error').classList.remove('hidden');
  }
}

async function removeRow(tableName, keys) {
  if (!confirm('Confirmar remoção deste registro?')) return;
  try {
    await api(`/api/tabelas/${tableName}`, { method: 'DELETE', body: JSON.stringify({ keys }) });
    showAlert('success', 'Registro removido com sucesso.');
    await loadTable(tableName);
  } catch (error) {
    showAlert('error', `${error.message}${error.detail ? ` — ${error.detail}` : ''}`);
  }
}
