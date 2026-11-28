let META = { tables: {}, relatorios: [] };
let COUNTS = {};
let CURRENT_VIEW = { type: 'dashboard', id: null };
let MODAL_STATE = { mode: 'create', tabela: null, keys: null };
let CURRENT_ROWS = [];

const $ = (sel) => document.querySelector(sel);

function escapeHtml(str) {
  if (str === null || str === undefined) return '<span style="color:#94a3b8">NULL</span>';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function showAlert(type, message, sql = null) {
  const area = $('#alert-area');
  area.innerHTML = `
    <div class="alert alert-${type}">
      <strong>${type === 'error' ? 'Regra / Erro do PostgreSQL:' : 'Sucesso:'}</strong> ${escapeHtml(message)}
      ${sql ? `<div style="margin-top:6px;font-size:12px;opacity:.85"><code>${escapeHtml(sql)}</code></div>` : ''}
    </div>
  `;
}

function clearAlert() {
  $('#alert-area').innerHTML = '';
}

async function api(url, opts = {}) {
  const res = await fetch(url, {
    headers: { 'Content-Type': 'application/json' },
    ...opts,
  });
  const data = await res.json();
  if (!res.ok) {
    const err = new Error(data.error || 'Erro na requisição');
    err.detail = data.detail;
    err.sql = data.sql;
    throw err;
  }
  return data;
}

async function init() {
  META = await api('/api/meta');
  buildSidebar();
  await loadDashboard();
}

function buildSidebar() {
  const repEl = $('#nav-reports');
  repEl.innerHTML = META.relatorios
    .map(
      (r) => `<button class="nav-item" data-view="report" data-id="${r.id}">
        <span>${r.id}. ${escapeHtml(r.titulo.replace(/^Relatório \d+ — /, ''))}</span>
      </button>`
    )
    .join('');

  const groups = {};
  for (const [key, cfg] of Object.entries(META.tables)) {
    if (!groups[cfg.group]) groups[cfg.group] = [];
    groups[cfg.group].push({ key, ...cfg });
  }

  const tblEl = $('#nav-tables');
  tblEl.innerHTML = Object.entries(groups)
    .map(
      ([grp, items]) => `
      <div class="nav-group-label">${escapeHtml(grp)}</div>
      ${items
        .map(
          (t) => `<button class="nav-item" data-view="table" data-id="${t.key}">
            <span>${escapeHtml(t.label)}</span>
            <span class="nav-count" id="cnt-${t.key}">-</span>
          </button>`
        )
        .join('')}
    `
    )
    .join('');

  document.querySelectorAll('.nav-item').forEach((btn) => {
    btn.addEventListener('click', () => {
      const view = btn.dataset.view;
      const id = btn.dataset.id || null;
      setActiveNav(view, id);
      clearAlert();
      if (view === 'dashboard') loadDashboard();
      else if (view === 'table') loadTable(id);
      else if (view === 'report') loadReport(id);
    });
  });
}

function setActiveNav(view, id) {
  CURRENT_VIEW = { type: view, id };
  document.querySelectorAll('.nav-item').forEach((b) => {
    const match = b.dataset.view === view && (b.dataset.id || null) === id;
    b.classList.toggle('active', match);
  });
}

async function refreshCounts() {
  try {
    const dash = await api('/api/dashboard');
    COUNTS = {};
    for (const row of dash.counts) {
      COUNTS[row.tabela] = row.total;
      const badge = $(`#cnt-${row.tabela}`);
      if (badge) badge.textContent = row.total;
    }
    const pill = $('#db-status');
    pill.textContent = `PostgreSQL Online (${dash.db.db})`;
    pill.className = 'status-pill ok';
    return dash;
  } catch (err) {
    const pill = $('#db-status');
    pill.textContent = 'Banco desconectado';
    pill.className = 'status-pill err';
    showAlert('error', `Não foi possível conectar ao PostgreSQL: ${err.message}`);
    return null;
  }
}

async function loadDashboard() {
  $('#page-title').textContent = 'Visão Geral — Stage DB';
  $('#page-subtitle').textContent = 'Banco PostgreSQL (Supabase) · 15 tabelas normalizadas (3FN) · 7 gatilhos PL/pgSQL · 5 relatórios SQL';
  const dash = await refreshCounts();
  if (!dash) return;

  const totalReg = dash.counts.reduce((acc, c) => acc + c.total, 0);
  $('#content').innerHTML = `
    <div class="panel">
      <div class="toolbar">
        <div>
          <strong>Resumo do Banco</strong>
          <span class="badge" style="margin-left:8px">${dash.counts.length} tabelas</span>
          <span class="badge" style="margin-left:6px">${totalReg} registros totais</span>
        </div>
        <div style="font-size:12px;color:#64748b">${escapeHtml(dash.db.version.split(' on ')[0])}</div>
      </div>
      <div class="cards-grid">
        ${dash.resumoEventos
          .map(
            (e) => `<div class="stat-card" onclick="openTableFromCard('evento')">
              <div class="label">Eventos ${escapeHtml(e.tipo_evento)}</div>
              <div class="value">${e.qtd_eventos}</div>
              <div class="sub">${e.total_inscritos || 0} inscritos ativos</div>
            </div>`
          )
          .join('')}
      </div>
    </div>

    <div class="panel">
      <h3 style="margin-bottom:12px;font-size:16px">Povoamento das 15 Tabelas (clique para abrir o CRUD)</h3>
      <div class="cards-grid">
        ${dash.counts
          .map((c) => {
            const cfg = META.tables[c.tabela];
            return `<div class="stat-card" onclick="openTableFromCard('${c.tabela}')">
              <div class="label">${escapeHtml(cfg ? cfg.label : c.tabela)}</div>
              <div class="value">${c.total}</div>
              <div class="sub">${escapeHtml(c.tabela)}</div>
            </div>`;
          })
          .join('')}
      </div>
    </div>
  `;
}

window.openTableFromCard = (tabela) => {
  setActiveNav('table', tabela);
  clearAlert();
  loadTable(tabela);
};

async function loadTable(tabela) {
  const cfg = META.tables[tabela];
  $('#page-title').textContent = cfg.label;
  $('#page-subtitle').textContent = `Tabela SQL: ${tabela} · Chave Primária: (${cfg.pk.join(', ')})`;

  try {
    const res = await api(`/api/tabelas/${tabela}`);
    CURRENT_ROWS = res.rows;
    renderTableView(tabela, cfg, res.rows, res.sql);
    refreshCounts();
  } catch (err) {
    showAlert('error', err.message);
  }
}

function renderTableView(tabela, cfg, rows, sql) {
  const cols = cfg.columns;
  $('#content').innerHTML = `
    <div class="panel">
      <div class="toolbar">
        <input id="filter-input" class="search-input" type="text" placeholder="Filtrar registros em ${escapeHtml(tabela)}..." />
        <div style="display:flex;gap:8px">
          <button class="btn btn-secondary" id="btn-reload">Atualizar</button>
          <button class="btn btn-primary" id="btn-new">+ Novo Registro</button>
        </div>
      </div>

      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              ${cols.map((c) => `<th>${escapeHtml(c.label)}${c.pk ? ' 🔑' : ''}</th>`).join('')}
              <th>Ações</th>
            </tr>
          </thead>
          <tbody id="table-body"></tbody>
        </table>
      </div>

      <div style="margin-top:16px">
        <div class="sql-header"><span>Última consulta SQL executada</span><span>${rows.length} registro(s)</span></div>
        <div class="sql-box" id="last-sql">${escapeHtml(sql)}</div>
      </div>
    </div>
  `;

  const renderRows = (list) => {
    const tbody = $('#table-body');
    if (list.length === 0) {
      tbody.innerHTML = `<tr><td colspan="${cols.length + 1}" style="text-align:center;color:#64748b;padding:18px">Nenhum registro encontrado.</td></tr>`;
      return;
    }
    tbody.innerHTML = list
      .map((row, idx) => {
        const keyObj = {};
        cfg.pk.forEach((k) => (keyObj[k] = row[k]));
        const keyJson = encodeURIComponent(JSON.stringify(keyObj));
        return `<tr>
          ${cols.map((c) => `<td>${escapeHtml(row[c.name])}</td>`).join('')}
          <td class="actions-cell">
            <button class="btn btn-secondary btn-sm" onclick="openEditModal('${tabela}', '${keyJson}')">Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRow('${tabela}', '${keyJson}')">Excluir</button>
          </td>
        </tr>`;
      })
      .join('');
  };

  renderRows(rows);

  $('#filter-input').addEventListener('input', (e) => {
    const q = e.target.value.toLowerCase();
    const filtered = CURRENT_ROWS.filter((r) =>
      Object.values(r).some((v) => v !== null && String(v).toLowerCase().includes(q))
    );
    renderRows(filtered);
  });

  $('#btn-reload').addEventListener('click', () => loadTable(tabela));
  $('#btn-new').addEventListener('click', () => openCreateModal(tabela));
}

async function openCreateModal(tabela) {
  MODAL_STATE = { mode: 'create', tabela, keys: null };
  await openCrudModal(tabela, null);
}

window.openEditModal = async (tabela, keyJson) => {
  const keys = JSON.parse(decodeURIComponent(keyJson));
  const row = CURRENT_ROWS.find((r) => Object.entries(keys).every(([k, v]) => String(r[k]) === String(v)));
  MODAL_STATE = { mode: 'edit', tabela, keys };
  await openCrudModal(tabela, row);
};

async function openCrudModal(tabela, row) {
  const cfg = META.tables[tabela];
  const isEdit = MODAL_STATE.mode === 'edit';
  $('#modal-title').textContent = isEdit ? `Editar registro em ${cfg.label}` : `Novo registro em ${cfg.label}`;
  $('#modal-error').classList.add('hidden');

  const { fkOptions } = await api(`/api/tabelas/${tabela}/options`);
  const fieldsHtml = cfg.columns
    .filter((c) => !c.readonly && !(c.auto && !isEdit))
    .map((c) => {
      const val = row && row[c.name] !== null && row[c.name] !== undefined ? row[c.name] : '';
      const disabled = isEdit && c.pk ? 'disabled' : '';
      const req = c.required ? 'required' : '';
      let inputHtml = '';

      if (c.type === 'select') {
        const opts = fkOptions[c.name] || [];
        inputHtml = `<select name="${c.name}" ${disabled} ${req}>
          <option value="">Selecione...</option>
          ${opts
            .map(
              (o) => `<option value="${escapeHtml(o.value)}" ${String(o.value) === String(val) ? 'selected' : ''}>${escapeHtml(o.label)}</option>`
            )
            .join('')}
        </select>`;
      } else if (c.type === 'enum' || c.type === 'enum_num') {
        inputHtml = `<select name="${c.name}" ${disabled} ${req}>
          <option value="">Selecione...</option>
          ${c.options
            .map(
              (o) => `<option value="${escapeHtml(o)}" ${String(o) === String(val) ? 'selected' : ''}>${escapeHtml(o)}</option>`
            )
            .join('')}
        </select>`;
      } else {
        const htmlType =
          c.type === 'decimal' ? 'number' : c.type === 'date' ? 'date' : c.type === 'time' ? 'time' : c.type === 'email' ? 'email' : c.type === 'number' ? 'number' : 'text';
        const step = c.type === 'decimal' ? 'step="0.01"' : '';
        const ph = c.placeholder ? `placeholder="${escapeHtml(c.placeholder)}"` : '';
        inputHtml = `<input type="${htmlType}" name="${c.name}" value="${escapeHtml(val)}" ${step} ${ph} ${disabled} ${req} />`;
      }

      return `<div class="form-group">
        <label>${escapeHtml(c.label)}${c.pk ? ' (PK)' : ''}</label>
        ${inputHtml}
      </div>`;
    })
    .join('');

  $('#form-fields').innerHTML = fieldsHtml;
  $('#modal-backdrop').classList.remove('hidden');
}

function closeModal() {
  $('#modal-backdrop').classList.add('hidden');
}

$('#modal-close').addEventListener('click', closeModal);
$('#modal-cancel').addEventListener('click', closeModal);

$('#crud-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  const { mode, tabela, keys } = MODAL_STATE;
  const formData = new FormData(e.target);
  const data = {};
  for (const [k, v] of formData.entries()) {
    data[k] = v;
  }

  try {
    let res;
    if (mode === 'create') {
      res = await api(`/api/tabelas/${tabela}`, { method: 'POST', body: JSON.stringify(data) });
      showAlert('success', `Registro incluído com sucesso em ${tabela}.`, res.sql);
    } else {
      res = await api(`/api/tabelas/${tabela}`, { method: 'PUT', body: JSON.stringify({ keys, data }) });
      showAlert('success', `Registro atualizado com sucesso em ${tabela}.`, res.sql);
    }
    closeModal();
    await loadTable(tabela);
  } catch (err) {
    const errEl = $('#modal-error');
    errEl.innerHTML = `<strong>Operação bloqueada pelo banco:</strong> ${escapeHtml(err.message)}${
      err.detail ? `<br><small>${escapeHtml(err.detail)}</small>` : ''
    }`;
    errEl.classList.remove('hidden');
  }
});

window.deleteRow = async (tabela, keyJson) => {
  const keys = JSON.parse(decodeURIComponent(keyJson));
  const label = Object.entries(keys)
    .map(([k, v]) => `${k}=${v}`)
    .join(', ');
  if (!confirm(`Confirmar remoção do registro (${label}) em "${tabela}"?`)) return;

  try {
    const res = await api(`/api/tabelas/${tabela}`, {
      method: 'DELETE',
      body: JSON.stringify({ keys }),
    });
    showAlert('success', `Registro (${label}) removido com sucesso de ${tabela}.`, res.sql);
    await loadTable(tabela);
  } catch (err) {
    showAlert('error', err.message + (err.detail ? ` — ${err.detail}` : ''), err.sql);
  }
};

async function loadReport(id) {
  try {
    const rel = await api(`/api/relatorios/${id}`);
    $('#page-title').textContent = rel.titulo;
    $('#page-subtitle').textContent = rel.requisito;

    $('#content').innerHTML = `
      <div class="panel">
        <p style="margin-bottom:12px;color:#334155">${escapeHtml(rel.descricao)}</p>
        <div class="sql-header">
          <span>Sentença SQL Executada no PostgreSQL</span>
          <button class="btn btn-secondary btn-sm" id="btn-copy-sql">Copiar SQL</button>
        </div>
        <div class="sql-box">${escapeHtml(rel.sql)}</div>

        <div class="sql-header" style="margin-bottom:10px">
          <span>Resultado da Consulta</span>
          <span class="badge">${rel.rows.length} linha(s) retornada(s)</span>
        </div>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>${rel.columns.map((c) => `<th>${escapeHtml(c)}</th>`).join('')}</tr>
            </thead>
            <tbody>
              ${
                rel.rows.length === 0
                  ? `<tr><td colspan="${rel.columns.length}" style="text-align:center;color:#64748b;padding:18px">Sem resultados.</td></tr>`
                  : rel.rows
                      .map((r) => `<tr>${rel.columns.map((c) => `<td>${escapeHtml(r[c])}</td>`).join('')}</tr>`)
                      .join('')
              }
            </tbody>
          </table>
        </div>
      </div>
    `;

    $('#btn-copy-sql').addEventListener('click', () => {
      navigator.clipboard.writeText(rel.sql);
      $('#btn-copy-sql').textContent = 'Copiado!';
      setTimeout(() => ($('#btn-copy-sql').textContent = 'Copiar SQL'), 1500);
    });
  } catch (err) {
    showAlert('error', err.message, err.sql);
  }
}

init();
