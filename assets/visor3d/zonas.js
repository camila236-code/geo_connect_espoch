import * as THREE from 'three';

// Los contornos ya están en coordenadas locales del modelo, en metros.
export function iniciarZonas({escena, camara, controles, canvas, pisos, botones}) {
  const titulo = document.getElementById('zona');
  const rayo = new THREE.Raycaster();
  let planos = [], visibles = [], activa, planta, inicio;
  const inicioCamara = camara.position.clone();
  const objetivo = controles.target.clone();

  function limpiar() {
    for (const {malla, boton} of visibles) {
      escena.remove(malla);
      malla.geometry.dispose();
      malla.material.dispose();
      boton.remove();
    }
    visibles = [];
    activa = planta = null;
    titulo.hidden = true;
  }

  function rotular() {
    for (const {zona, boton} of visibles) boton.ariaLabel = zona.nombre;
    titulo.textContent = activa
      ? [activa.zona.numero, activa.zona.nombre, planta.planta].join(' · ')
      : planta.planta + ' · Toca una zona';
  }

  function elegir(item, acercar = false) {
    activa = item;
    for (const v of visibles) {
      v.malla.material.color.set(v === item ? '#ed3555' : '#b5c7d4');
      v.boton.setAttribute('aria-pressed', String(v === item));
    }
    rotular();
    if (acercar) {
      const distancia = item.malla.geometry.boundingSphere.radius * 3.4 / Math.min(camara.aspect, 1);
      controles.target.copy(item.centro);
      camara.position.copy(item.centro).addScaledVector(
        new THREE.Vector3(.34, 1, .48).normalize(), Math.max(10, distancia));
      controles.update();
    }
  }

  function mostrar(i) {
    limpiar();
    controles.target.copy(objetivo);
    camara.position.copy(inicioCamara);
    if (!planos[i]) return;
    planta = planos[i];
    const caja = new THREE.Box3().setFromObject(pisos[i][0]);
    controles.target.copy(caja.getCenter(new THREE.Vector3()));
    controles.target.y = planta.altura;
    const tam = caja.getSize(new THREE.Vector3());
    const distancia = 1.52 * Math.max((tam.x + tam.z * .25)/camara.aspect, tam.z + tam.x * .25);
    camara.position.copy(controles.target).addScaledVector(
      new THREE.Vector3(.24, 1, .52).normalize(), distancia);
    controles.update();
    titulo.hidden = false;
    for (const zona of planta.zonas) {
      const forma = new THREE.Shape(zona.contorno.map(([x,z]) => new THREE.Vector2(x,-z)));
      const geo = new THREE.ShapeGeometry(forma);
      geo.rotateX(-Math.PI / 2);
      geo.computeBoundingSphere();
      const malla = new THREE.Mesh(geo, new THREE.MeshBasicMaterial({
        color:'#b5c7d4', side:THREE.DoubleSide, polygonOffset:true,
        polygonOffsetFactor:-1, polygonOffsetUnits:-1
      }));
      // En la cafetería los accesos exteriores son inclinados. Se marca
      // su ubicación sin dibujar una losa flotante sobre las escaleras.
      const acceso = zona.id.startsWith('fie_cafeteria_fie_') && zona.numero !== 1;
      malla.position.y = (acceso ? .8 : planta.altura) + .045;
      malla.material.colorWrite = !acceso;
      malla.material.depthWrite = !acceso;
      escena.add(malla);
      const boton = document.createElement('button');
      boton.className = 'marca';
      boton.textContent = zona.numero;
      document.body.append(boton);
      const centro = new THREE.Vector3(zona.centro[0],malla.position.y,zona.centro[1]);
      const v = {zona, malla, centro, boton};
      boton.onclick = () => elegir(v);
      visibles.push(v);
    }
    rotular();
  }

  botones.forEach((b,j) => b.addEventListener('click', () => mostrar(j-1)));
  window.cargarZonas = (datos, id) => {
    planos = datos || [];
    const i = planos.findIndex(p => p.zonas.some(z => z.id === id));
    if (i >= 0 && botones[i+1]) {
      botones[i+1].click();
      elegir(visibles.find(v=>v.zona.id === id), true);
    } else if (planos.length) botones[1]?.click();
  };
  window.actualizarNombres = nombres => {
    for (const p of planos) for (const z of p.zonas) {
      if (nombres[z.id]) z.nombre = nombres[z.id];
    }
    if (planta) rotular();
  };
  window.Geo?.postMessage('planos');

  canvas.addEventListener('pointerdown', e => { inicio = [e.clientX,e.clientY]; });
  canvas.addEventListener('click', e => {
    if (!inicio || Math.hypot(inicio[0]-e.clientX,inicio[1]-e.clientY)>6) return;
    rayo.setFromCamera({x:e.clientX/innerWidth*2-1,y:1-e.clientY/innerHeight*2},camara);
    const hit = rayo.intersectObjects(visibles.map(v=>v.malla))[0];
    if (hit) elegir(visibles.find(v => v.malla === hit.object));
  });

  const pantalla = new THREE.Vector3();
  return () => {
    const usados = [];
    for (const v of activa ? [activa,...visibles.filter(o=>o!==activa)] : visibles) {
      pantalla.copy(v.centro).project(camara);
      const x=(1+pantalla.x)*innerWidth/2, y=(1-pantalla.y)*innerHeight/2;
      const oculto = Math.abs(pantalla.z)>1 || x<0 || x>innerWidth || y<0 || y>innerHeight ||
        usados.some(([a,b])=>Math.hypot(x-a,y-b)<32);
      v.boton.hidden = oculto;
      if (!oculto) {
        usados.push([x,y]);
        v.boton.style.transform = 'translate(-50%,-50%) translate('+x+'px,'+y+'px)';
      }
    }
  };
}
