export async function api(url, options = {}) {
  const response = await fetch(url, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  const data = await response.json();

  if (!response.ok) {
    const error = new Error(data.error || 'Erro na requisição');
    error.detail = data.detail;
    throw error;
  }

  return data;
}
