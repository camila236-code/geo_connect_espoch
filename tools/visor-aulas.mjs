// Empaquetar desde la raíz para que funcione también al abrir docs/edificios.html localmente.
// esbuild tools/visor-aulas.mjs --bundle --minify --alias:three=./assets/visor3d/three.module.min.js --outfile=docs/sitio/modular.js
import { Raycaster, Box3, DirectionalLight, HemisphereLight, Mesh,
  MeshBasicMaterial, PerspectiveCamera, Scene, Shape,
  ExtrudeGeometry, MeshStandardMaterial, ShapeGeometry, Vector3, WebGLRenderer, DoubleSide } from 'three';
import { GLTFLoader } from '../assets/visor3d/loaders/GLTFLoader.js';
import { OrbitControls } from '../assets/visor3d/controls/OrbitControls.js';

// Geometría simplificada para las huellas que carecen de modelo arquitectónico.
function extrude(building) {
  const shape = new Shape();
  building.points.forEach(([x, y], i) => {
    const px = (x - building.x) * 1.113;
    const py = (building.y - y) * 1.105;
    if (i === 0) shape.moveTo(px, py);
    else shape.lineTo(px, py);
  });
  const geometry = new ExtrudeGeometry(shape, {depth: building.height, bevelEnabled: false});
  geometry.rotateX(-Math.PI / 2);
  return new Mesh(geometry, [
    new MeshStandardMaterial({color: 0xf66a77}),
    new MeshStandardMaterial({color: 0xa62230})
  ]);
}

window.crearVisor = async function (container, rooms, onSelect, building, bytes) {
  const canvas = container.querySelector('canvas');
  const model = bytes
    ? (await new GLTFLoader().parseAsync(bytes.buffer, '')).scene
    : extrude(building);
  if (!canvas.isConnected) throw new Error('Visor cerrado');
  const renderer = new WebGLRenderer({ canvas, antialias: true, alpha: true });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  const scene = new Scene();
  const camera = new PerspectiveCamera(35, 1, .2, 300);
  const controls = new OrbitControls(camera, canvas);
  controls.enablePan = false;
  controls.minDistance = 12;
  controls.maxDistance = 110;
  controls.maxPolarAngle = Math.PI * .45;
  scene.add(new HemisphereLight(0xffffff, 0xbba6aa, 2.3));
  const sun = new DirectionalLight(0xffffff, 1.8);
  sun.position.set(30, 60, 40);
  scene.add(sun);
  scene.add(model);
  const box = new Box3().setFromObject(model);
  const size = box.getSize(new Vector3()).length();
  const levels = ['Planta_baja', 'Primera_planta', 'Segunda_planta', 'Tercera_planta'];
  const layers = levels.map(suffix => model.children.find(node => node.name.endsWith('_' + suffix))).filter(Boolean);
  const roof = model.children.find(node => node.name.endsWith('_Cubierta'));
  const floors = layers.map(layer => new Box3().setFromObject(layer).min.y);
  const marks = rooms.map(room => {
    const shape = new Shape();
    room.points.forEach(([x, z], i) => i ? shape.lineTo(x, -z) : shape.moveTo(x, -z));
    const patch = new Mesh(new ShapeGeometry(shape), new MeshBasicMaterial({
      transparent: true, side: DoubleSide, depthWrite: false
    }));
    patch.rotation.x = -Math.PI / 2;
    const acceso = room.buildingId === 'cafeteria_fie' && room.number !== 1;
    patch.position.y = (acceso ? .8 : room.altura) + .045;
    patch.material.colorWrite = !acceso;
    scene.add(patch);
    const tag = document.createElement('button');
    tag.className = 'room';
    tag.onclick = () => onSelect(room);
    container.append(tag);
    return {room, tag, patch, anchor: new Vector3(room.x, patch.position.y, room.z)};
  });
  function updateLabels() {
    for (const {tag, room} of marks) {
      tag.textContent = room.number;
      tag.title = room.label || 'Aula ' + room.number;
      tag.setAttribute('aria-label', tag.title);
    }
  }
  updateLabels();
  function render() {
    if (!container.clientWidth) return;
    renderer.render(scene, camera);
    const placed = [];
    for (const {tag, patch, anchor} of [...marks].sort((a,b)=>Number(b.room === active)-Number(a.room === active))) {
      const point = anchor.clone().project(camera);
      tag.hidden = !patch.visible || Math.abs(point.x) > 1 || Math.abs(point.y) > 1 || Math.abs(point.z) > 1;
      const x = point.x * container.clientWidth / 2, y = point.y * container.clientHeight / 2;
      if (!tag.hidden) {
        tag.hidden = placed.some(([a,b]) => Math.hypot(x-a,y-b) < 34);
        if (!tag.hidden) placed.push([x,y]);
      }
      tag.style.left = (1 + point.x) * 50 + '%';
      tag.style.top = (1 - point.y) * 50 + '%';
    }
  }
  let active;
  function reset() {
    const {clientWidth: width, clientHeight: height} = container;
    if (!width || !height || !active) return;
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
    box.getCenter(controls.target);
    if (active.floor >= 0) controls.target.y = floors[active.floor] + 1;
    const direction = new Vector3(.32, active.floor < 0 ? .38 : 1, .51).normalize();
    const right = new Vector3().crossVectors(camera.up, direction).normalize();
    const up = new Vector3().crossVectors(direction, right);
    const slope = Math.tan(camera.fov * Math.PI / 360);
    let distance = 0;
    // Ajustar el encuadre a las ocho esquinas, también en edificios alargados.
    for (const x of [box.min.x, box.max.x]) {
      for (const y of [box.min.y, box.max.y]) {
        for (const z of [box.min.z, box.max.z]) {
          const corner = new Vector3(x, y, z).sub(controls.target);
          const extent = Math.max(Math.abs(corner.dot(right)) / camera.aspect, Math.abs(corner.dot(up)));
          distance = Math.max(distance, corner.dot(direction) + extent * 1.12 / slope);
        }
      }
    }

    camera.far = distance * 5;
    camera.updateProjectionMatrix();
    controls.minDistance = size * .25;
    controls.maxDistance = distance * 2;
    camera.position.copy(direction).multiplyScalar(distance).add(controls.target);
    controls.update();
    render();
  }
  function show(room) {
    const changeFloor = active?.floor !== room.floor;
    active = room;
    layers.forEach((layer, i) => { layer.visible = active.floor < 0 || i <= active.floor; });
    if (roof) roof.visible = active.floor < 0;
    for (const mark of marks) {
      const selected = mark.room === active;
      mark.tag.setAttribute('aria-pressed', selected);
      mark.patch.visible = mark.room.floor === active.floor;
      mark.patch.material.color.set(selected ? 0xed3555 : 0xb5c7d4);
      mark.patch.material.opacity = selected ? .98 : .94;
    }
    if (changeFloor) reset();
    else render();
  }
  let start;
  canvas.onpointerdown = e => { start = [e.clientX,e.clientY]; };
  canvas.onclick = e => {
    if (!start || Math.hypot(e.clientX-start[0], e.clientY-start[1])>6) return;
    const rect = canvas.getBoundingClientRect();
    const ray = new Raycaster();
    ray.setFromCamera({x:2*(e.clientX-rect.left)/rect.width-1,y:1-2*(e.clientY-rect.top)/rect.height},camera);
    const hit = ray.intersectObjects(marks.filter(m=>m.patch.visible).map(m=>m.patch))[0];
    if (hit) onSelect(marks.find(m=>m.patch===hit.object).room);
  };
  controls.addEventListener('change', render);
  const observer = new ResizeObserver(reset);
  observer.observe(container);
  function dispose() {
    observer.disconnect();
    controls.dispose();
    marks.forEach(mark => mark.tag.remove());
    scene.traverse(node => {
      if (!node.isMesh) return;
      node.geometry.dispose();
      for (const material of [node.material].flat()) {
        material.map?.dispose();
        material.dispose();
      }
    });
    renderer.dispose();
    renderer.forceContextLoss();
  }
  return {show, reset, dispose, updateLabels, levels: layers.length};
};
