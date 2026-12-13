// El mismo sitio funciona con el servidor local y como página estática.
async function cargarCatalogo() {
  if (location.protocol !== 'file:') {
    try {
      const response = await fetch('api/catalogo', {signal: AbortSignal.timeout(4000)});
      if (response.ok) {
        const data = await response.json();
        if (Array.isArray(data.campus) && Array.isArray(data.modelos) && Array.isArray(data.aulas)) {
          document.querySelector('#origen').textContent = 'Datos de la API del campus.';
          return data;
        }
      }
    } catch {
      // Un alojamiento estático puede devolver HTML para una ruta inexistente.
    }
  }
  document.querySelector('#origen').textContent = 'Copia local del catálogo.';
  return {campus, modelos, aulas};
}

async function etiquetasSalas() {
  if (location.protocol === 'file:') return [];
  try {
    const signal = AbortSignal.timeout(10000);
    const config = await fetch('sitio/amplify.json', {signal, cache: 'no-store'});
    if (!config.ok) return [];
    const {SALAS_URL, SALAS_API_KEY} = await config.json();
    if (!SALAS_API_KEY || new URL(SALAS_URL).protocol !== 'https:') return [];
    const query = `query Salas($token: String) {
      listRoomLabels(limit: 500, nextToken: $token) {
        items { id buildingId floor label }
        nextToken
      }
    }`;
    const salas = new Map();
    const vistos = new Set();
    let token = null;
    do {
      const response = await fetch(SALAS_URL, {
        method: 'POST', signal,
        headers: {'Content-Type': 'application/json', 'x-api-key': SALAS_API_KEY},
        body: JSON.stringify({query, variables: {token}})
      });
      if (!response.ok) return [];
      const result = await response.json();
      if (result.errors) return [];
      const page = result.data.listRoomLabels;
      for (const item of page.items) {
        if (typeof item?.id === 'string' && item.id && typeof item.buildingId === 'string'
          && item.buildingId && Number.isInteger(item.floor) && typeof item.label === 'string' && item.label.trim()) {
          salas.set(item.id, {...item, label: item.label.trim()});
        }
      }
      token = page.nextToken;
      if (token != null && (typeof token !== 'string' || vistos.has(token))) return [];
      vistos.add(token);
    } while (token != null);
    return [...salas.values()];
  } catch {
    return [];
  }
}

const etiquetas = etiquetasSalas();
cargarCatalogo().then(datos => {
  window.catalogo = datos;
  const script = document.createElement('script');
  script.src = 'sitio/edificios.js';
  document.head.append(script);
});
