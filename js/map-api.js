/**
 * Loads map data. The popups are built as HTML and names come from users, so
 * every text is made safe here, once.
 */
const API_BASE_URL = 'api/map.php';

function safeText(value) {
  if (typeof value === 'string') return value.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
  if (Array.isArray(value)) return value.map(safeText);
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, safeText(v)]));
  return value;
}

async function fetchMap(path) {
  const response = await fetch(`${API_BASE_URL}/${path}`);
  return { ok: response.ok, status: response.status, json: async () => safeText(await response.json()) };
}
