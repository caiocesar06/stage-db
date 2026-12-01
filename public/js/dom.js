export const $ = (selector) => document.querySelector(selector);

export function escapeHtml(value) {
  if (value === null || value === undefined) return '';
  return String(value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

export function showAlert(type, message) {
  $('#alert-area').innerHTML = `
    <div class="alert alert-${type}">
      <strong>${type === 'error' ? 'Operação bloqueada:' : 'Sucesso:'}</strong>
      ${escapeHtml(message)}
    </div>`;
}
