import { api } from './api.js';
import { $, escapeHtml, showAlert } from './dom.js';

export function bindReportEvents() {
  $('#content').addEventListener('click', (event) => {
    const button = event.target.closest('[data-report]');
    if (button) loadReport(button.dataset.report);
  });
}

export function loadReports(meta) {
  $('#content').innerHTML = `
    <section class="admin-section">
      <div class="report-grid">
        ${meta.relatorios.map((report) => `
          <button class="report-card" type="button" data-report="${report.id}">
            <span>Relatório ${report.id}</span>
            <strong>${escapeHtml(report.titulo.replace(/^Relatório \d+ — /, ''))}</strong>
            <small>${escapeHtml(report.requisito)}</small>
          </button>`).join('')}
      </div>
      <div id="report-result"></div>
    </section>`;
}

async function loadReport(id) {
  try {
    const report = await api(`/api/relatorios/${id}`);
    $('#report-result').innerHTML = `
      <div class="panel report-result">
        <p class="report-description">${escapeHtml(report.descricao)}</p>
        <div class="table-wrap">
          <table>
            <thead><tr>${report.columns.map((column) => `<th>${escapeHtml(column)}</th>`).join('')}</tr></thead>
            <tbody>${report.rows.length
              ? report.rows.map((row) => `<tr>${report.columns.map((column) => `<td>${escapeHtml(row[column])}</td>`).join('')}</tr>`).join('')
              : `<tr><td colspan="${report.columns.length}" class="empty-table">Sem resultados.</td></tr>`}
            </tbody>
          </table>
        </div>
      </div>`;
  } catch (error) {
    showAlert('error', error.message);
  }
}
