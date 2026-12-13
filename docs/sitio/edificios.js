const plan = document.querySelector('#plano');
const marker = document.querySelector('#pin');
const list = document.querySelector('#lista');
const search = document.querySelector('#buscar');
const filters = document.querySelectorAll('.filters button');
const reset = document.querySelector('#restablecer');
const roomLink = document.querySelector('#ver-aula');
const dialog = document.querySelector('#visor');
const gallery = document.querySelector('#modelos');
const opener = document.querySelector('#abrir-aulas');
const floorPanel = document.querySelector('#plantas');
const roomPicker = document.querySelector('#aula');
const statusMessage = document.querySelector('#estado');
const container = document.querySelector('.viewer');
let canvas = container.querySelector('canvas');
const floorNames = ['Planta baja', 'Primer piso', 'Segundo piso', 'Tercer piso'];
const models = catalogo.modelos;
const rooms = catalogo.aulas;
let labelsByRoom = [];
const roomName = room => room.label || 'Aula ' + room.number;
let viewer;
let loading;
let generation = 0;
let searchedRoom;

function loadScript(path) {
  return new Promise((resolve, reject) => {
    const script = document.createElement('script');
    script.src = path;
    script.onload = () => {
      script.remove();
      resolve(script.modelo);
    };
    script.onerror = () => {
      script.remove();
      reject(new Error('No se pudo cargar ' + path));
    };
    document.head.append(script);
  });
}

async function modelBytes(model) {
  if (!model) return null;
  if (!/^[a-z0-9_]+$/i.test(model.file)) throw new Error('Archivo no válido');
  const data = await loadScript('sitio/modelos/' + model.file + '.js');
  return Uint8Array.from(atob(data), char => char.charCodeAt(0));
}

function chooseRoom(room) {
  roomPicker.value = room.id ?? '';
  for (const button of floorPanel.children) {
    button.setAttribute('aria-pressed', Number(button.dataset.floor) === room.floor);
  }
  viewer.show(room);
}

function setupFloors(available, initialRoom) {
  floorPanel.replaceChildren();
  roomPicker.replaceChildren(new Option('Seleccionar', ''));
  for (const room of available) roomPicker.add(new Option(roomName(room), room.id));
  roomPicker.firstChild.disabled = true;
  roomPicker.parentElement.hidden = !available.length;
  roomPicker.onchange = () => chooseRoom(available.find(room => room.id === roomPicker.value));
  for (let floor = -1; floor < viewer.levels; floor++) {
    const button = document.createElement('button');
    button.textContent = floor === -1 ? 'Completo' : floorNames[floor];
    button.dataset.floor = floor;
    button.onclick = () => chooseRoom(available.find(room => room.floor === floor) || {floor});
    floorPanel.append(button);
  }
  chooseRoom(initialRoom || available[0] || {floor: -1});
}

async function openBuilding(model, building, initialRoom) {
  if (viewer) releaseViewer();
  const token = ++generation;
  const available = model ? rooms.filter(room => (room.buildingId ?? 'bldg_120') === model.buildingId) : [];
  const controls = document.querySelector('.visor-controls');
  document.querySelector('#titulo-visor').textContent = model?.name || building.name;
  document.querySelector('#tipo-modelo').textContent = model ? 'Modelo arquitectónico' : 'Volumen aproximado';
  let notice = '';
  if (!model) notice = 'Forma y altura estimadas a partir del plano del campus.';
  else if (!model.confirmed) notice = 'La ubicación de este modelo está pendiente de confirmación.';
  else if (available.length) notice = 'La numeración de las aulas está pendiente de verificación en el edificio.';
  document.querySelector('#aviso').textContent = notice;
  controls.hidden = true;
  canvas.hidden = true;
  statusMessage.hidden = false;
  statusMessage.textContent = 'Cargando el modelo 3D…';
  dialog.showModal();
  try {
    loading ??= loadScript('sitio/modular.js').catch(error => {
      loading = null;
      throw error;
    });
    const [bytes] = await Promise.all([modelBytes(model), loading]);
    if (token !== generation) return;
    const instance = await window.crearVisor(container, available, chooseRoom, building, bytes);
    if (token !== generation) {
      instance.dispose();
      return;
    }
    viewer = instance;
    canvas.hidden = false;
    statusMessage.hidden = true;
    controls.hidden = !viewer.levels;
    setupFloors(available, initialRoom);
  } catch (error) {
    if (token !== generation) return;
    console.error(error);
    statusMessage.textContent = 'No se pudo abrir el modelo. Comprueba que tu navegador admita WebGL 2.';
  }
}

for (const model of models) gallery.add(new Option(model.name, model.file));
opener.disabled = !models.length;
opener.onclick = () => openBuilding(models[gallery.selectedIndex], null);
roomLink.onclick = () => openBuilding(selected.model, selected,
  searchedRoom?.buildingId === selected.id ? searchedRoom : null);
document.querySelector('#centrar').onclick = () => viewer?.reset();
document.querySelector('#cerrar').onclick = () => dialog.close();
function releaseViewer() {
  generation++;
  viewer?.dispose();
  viewer = null;
  // Cada visor posee su propio contexto, incluso si se cierra en plena carga.
  const replacement = canvas.cloneNode();
  canvas.replaceWith(replacement);
  canvas = replacement;
}
dialog.onclose = () => {
  if (!dialog.open) releaseViewer();
};
const priority = ['bldg_139', 'bldg_120', 'bldg_121', 'bldg_118', 'bldg_119'];
const labels = {
  bldg_139: 'Edificio principal de la FIE',
  bldg_120: 'Modular de aulas de la FIE',
  bldg_121: 'Laboratorio de Diseño Gráfico',
  bldg_118: 'Laboratorio de Industria 4.0 y Robótica de la FIE',
  bldg_119: 'Aulas de la FIE'
};
const normalize = value => value.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();
const byName = new Intl.Collator('es', { numeric: true });
const areaFormat = new Intl.NumberFormat('es-EC', { maximumFractionDigits: 1 });
let filter = '';
let selected;
let zoom = 1;
let center = { x: 700, y: 775 };

function prepare(record) {
  const { id, points } = record;
  const codes = record.name.match(/IMR B[\d/]+E\d+/g) || [];
  const code = [...new Set([record.code, ...codes].filter(Boolean))].join(' · ');
  let name = record.name;
  for (const value of codes) name = name.replace(value, '');
  name = name.replace(/^[ /]+|[ /]+$/g, '').toLowerCase()
    .replace(/\b(fade|fepoch|fie|imr)\b/g, word => word.toUpperCase());
  const number = id.slice(-3);
  const hasName = /[a-záéíóúñ]/i.test(name);
  name = record.name === record.name.toUpperCase() && labels[id]
    ? labels[id]
    : hasName ? name.charAt(0).toUpperCase() + name.slice(1) : 'Edificio ' + Number(number);
  const description = [code, 'N.º ' + number].filter(Boolean).join(' · ');
  const faculty = labels[id] ? 'FIE Facultad de Informática y Electrónica' : '';
  const model = models.find(item => item.buildingId === id);
  const keywords = normalize([model?.name, name, code, id, number, record.name, faculty].join(' '));
  const polygon = document.createElementNS(plan.namespaceURI, 'polygon');
  polygon.setAttribute('points', points.join(' '));
  const title = document.createElementNS(plan.namespaceURI, 'title');
  title.textContent = name + ' · ' + description;
  polygon.append(title);
  document.querySelector('#huellas').append(polygon);
  const button = document.createElement('button');
  const sub = document.createElement('small');
  sub.textContent = description;
  button.append(name, sub);
  const midpoint = axis => {
    const values = points.map(point => point[axis]);
    return (Math.max(...values) + Math.min(...values)) / 2;
  };
  const building = {
    ...record, model, name, description, keywords, polygon, button,
    x: midpoint(0), y: midpoint(1),
    rank: priority.includes(id) ? priority.indexOf(id) : priority.length
  };
  button.onclick = () => {
    select(building);
    if (matchMedia('(max-width: 900px)').matches) {
      document.querySelector('.panel').scrollIntoView({ block: 'nearest' });
    }
  };
  polygon.onclick = () => {
    if (moved) return;
    select(building);
    list.scrollTop = button.offsetTop - list.firstElementChild.offsetTop;
  };
  return building;
}

const buildings = catalogo.campus.map(prepare).sort((a, b) =>
  a.rank - b.rank || byName.compare(a.name, b.name)
);

const caption = document.createElementNS(plan.namespaceURI, 'text');
marker.append(caption);

function draw() {
  const width = 1400 / zoom;
  const height = 1550 / zoom;
  plan.setAttribute('viewBox', [center.x - width / 2, center.y - height / 2, width, height].join(' '));
  marker.style.display = selected ? '' : 'none';
  if (selected) {
    caption.textContent = selected.code?.replace('IMR ', '') || 'N.º ' + selected.id.slice(-3);
    caption.setAttribute('y', -145);
    caption.setAttribute('x', 0);
    marker.setAttribute('transform', 'translate(' + selected.x + ' ' + selected.y + ') scale(' + 1 / zoom + ')');
  }
}

function select(building) {
  selected?.button.setAttribute('aria-pressed', 'false');
  selected?.polygon.classList.remove('selected');
  selected = building;
  if (building) {
    building.button.setAttribute('aria-pressed', 'true');
    building.polygon.classList.add('selected');
    center = { x: building.x, y: building.y };
    zoom = 3;
  } else {
    center = { x: 700, y: 775 };
    zoom = 1;
  }
  document.querySelector('#codigo').textContent = building?.description || '';
  document.querySelector('#nombre').textContent = building?.name || 'Sin coincidencias';
  document.querySelector('#area').textContent = building
    ? 'Superficie en el plano · ' + areaFormat.format(building.area) + ' m²'
    : 'Prueba con otro nombre o código, o cambia el filtro.';
  roomLink.hidden = !building;
  const matched = searchedRoom && searchedRoom.buildingId === building?.id;
  roomLink.textContent = matched
    ? 'Ver ' + roomName(searchedRoom) + ' en 3D · ' + floorNames[searchedRoom.floor]
    : building?.model ? 'Ver modelo 3D por pisos' : 'Ver volumen en 3D';
  const salas = labelsByRoom.filter(item => item.buildingId === building?.id);
  document.querySelector('#salas').replaceChildren(...salas.map(item => {
    const row = document.createElement('li');
    row.textContent = item.label + ' · ' + (floorNames[item.floor] || 'Planta ' + item.floor);
    return row;
  }));
  draw();
}

function updateResults() {
  const query = normalize(search.value).trim();
  const roomQuery = query.match(/^aula\s*(\d+)$/);
  searchedRoom = query && rooms.find(room => normalize(roomName(room)) === query
    || (!room.label && roomQuery && room.number === Number(roomQuery[1])));
  const terms = query.split(/\s+/);
  const matches = buildings.filter(building => {
    const named = labelsByRoom.some(room => room.buildingId === building.id &&
      (roomQuery ? normalize(room.label) === query : terms.every(term => normalize(room.label).includes(term))));
    const match = building.keywords.includes(filter) && (named || (roomQuery
      ? Boolean(searchedRoom) && building.id === searchedRoom.buildingId
      : terms.every(term => building.keywords.includes(term))));
    building.polygon.classList.toggle('dim', !match);
    return match;
  });
  list.replaceChildren(...matches.map(item => item.button));
  list.scrollTop = 0;
  reset.hidden = matches.length !== 0;
  document.querySelector('#cantidad').textContent = matches.length === 1
    ? '1 resultado' : matches.length + ' resultados';
  select(matches[0]);
}

function setFilter(value) {
  filter = value;
  filters.forEach(button => button.setAttribute('aria-pressed', button.dataset.filter === value));
  updateResults();
}
filters.forEach(button => button.onclick = () => setFilter(button.dataset.filter));
search.oninput = updateResults;
reset.onclick = () => {
  search.value = '';
  setFilter('');
  search.focus();
};

document.querySelector('#mas').onclick = () => {
  zoom = Math.min(12, zoom * 1.5);
  draw();
};
document.querySelector('#menos').onclick = () => {
  zoom = Math.max(1, zoom / 1.5);
  draw();
};
document.querySelector('#todo').onclick = () => {
  zoom = 1;
  center = { x: 700, y: 775 };
  draw();
};

let drag;
let moved = false;
plan.onpointerdown = event => {
  if (!event.isPrimary) return;
  moved = false;
  drag = { x: event.clientX, y: event.clientY, center, scale: plan.getScreenCTM().a };
};
plan.onpointermove = event => {
  if (!drag || !event.isPrimary || !event.buttons) return;
  const dx = event.clientX - drag.x;
  const dy = event.clientY - drag.y;
  if (Math.hypot(dx, dy) < 5 && !moved) return;
  moved = true;
  plan.setPointerCapture(event.pointerId);
  center = {
    x: Math.max(0, Math.min(1400, drag.center.x - dx / drag.scale)),
    y: Math.max(0, Math.min(1550, drag.center.y - dy / drag.scale))
  };
  draw();
};
plan.onpointerup = plan.onpointercancel = () => { drag = null; };
updateResults();
etiquetas.then(items => {
  if (!items.length) return;
  const byId = new Map(rooms.map(room => [room.id, room]));
  labelsByRoom = items.filter(item => {
    const room = byId.get(item.id);
    if (!room) return true;
    if (item.buildingId !== room.buildingId || item.floor !== room.floor) return false;
    room.label = item.label;
    return true;
  });
  const previous = selected;
  updateResults();
  if (previous?.button.isConnected) select(previous);
  if (viewer) {
    for (const option of roomPicker.options) {
      const room = byId.get(option.value);
      if (room) option.textContent = roomName(room);
    }
    viewer.updateLabels();
  }
});
