// Distancias en metros, aproximación local para la latitud de Riobamba.
const distancia = (a,b) => Math.hypot(a[0]-b[0],a[1]-b[1])*111150;

function conectar(p,red) {
  let mejor;
  for (const tramo of red.tramos) {
    const [i,j]=tramo, a=red.puntos[i], b=red.puntos[j];
    const x=b[0]-a[0], y=b[1]-a[1];
    if (!x && !y) continue;
    const t=Math.max(0,Math.min(1,((p[0]-a[0])*x+(p[1]-a[1])*y)/(x*x+y*y)));
    const punto=[a[0]+t*x,a[1]+t*y], d=distancia(p,punto);
    if (!mejor || d<mejor.d) mejor={tramo,punto,d};
  }
  if (!mejor || mejor.d>120) throw Error('El punto está lejos de los caminos registrados. Elige otro en el campus.');
  return mejor;
}

export function calcularRuta(red,desde,hasta) {
  const inicio=conectar(desde,red), fin=conectar(hasta,red);
  const puntos=[...red.puntos,inicio.punto,fin.punto];
  const s=puntos.length-2, t=s+1;
  const ady=puntos.map(()=>[]);
  function unir(a,b,nombre) {
    const d=distancia(puntos[a],puntos[b]);
    ady[a].push({id:b,d,nombre});
    ady[b].push({id:a,d,nombre});
  }
  for (const [a,b,n] of red.tramos) unir(a,b,n);
  for (const [id,{tramo:[a,b,n]}] of [[s,inicio],[t,fin]]) {
    unir(id,a,n);
    unir(id,b,n);
  }
  if (inicio.tramo===fin.tramo) unir(s,t,inicio.tramo[2]);
  // Dijkstra sobre los cruces reales, con dos nodos temporales proyectados.
  const pendientes=new Set([s]), anterior=[], coste=puntos.map(()=>Infinity);
  coste[s]=0;
  while (pendientes.size) {
    let u;
    for (const i of pendientes) if (u===undefined || coste[i]<coste[u]) u=i;
    if (u===t) break;
    pendientes.delete(u);
    for (const {id,d,nombre} of ady[u]) {
      if (coste[id]<=coste[u]+d) continue;
      coste[id]=coste[u]+d;
      anterior[id]={u,nombre,d};
      pendientes.add(id);
    }
  }
  if (!anterior[t]) throw Error('No hay conexión entre esos caminos.');
  const camino=[fin.punto], segmentos=[], pasos=[];
  for (let i=t;i!==s;) {
    const {u,nombre,d}=anterior[i];
    camino.unshift(puntos[u]);
    if (d>0.5) segmentos.unshift({nombre,d,rumbo:Math.atan2(
      puntos[i][0]-puntos[u][0],puntos[i][1]-puntos[u][1]
    )*180/Math.PI});
    i=u;
  }
  let previo;
  for (const {nombre,d,rumbo} of segmentos) {
    const giro=previo===undefined?0:(rumbo-previo+540)%360-180;
    const ultimo=pasos.at(-1);
    if (ultimo?.nombre===nombre && Math.abs(giro)<45) ultimo.metros+=d;
    else {
      const accion=previo===undefined?'Avanza':Math.abs(giro)<45?'Continúa':
        Math.abs(giro)>155?'Da la vuelta':giro>0?'Gira a la derecha':'Gira a la izquierda';
      pasos.push({nombre,metros:d,accion});
    }
    previo=rumbo;
  }
  return {camino,pasos,metros:Math.round(coste[t]+inicio.d+fin.d)};
}

export function navegador(mapa,objetos,origen,metro,avisar) {
  let seleccionando=false, version=0, datos;
  const marcas=[];
  const vacio={type:'FeatureCollection',features:[]};
  mapa.addSource('ruta',{type:'geojson',data:vacio});
  for (const [id,color,ancho] of [['borde-ruta','#ffffff',8],['guia-ruta','#134cbe',5]]) {
    mapa.addLayer({id,type:'line',source:'ruta',paint:{
      'line-color':id==='borde-ruta'?color:['case',['get','aprox'],'#d45608',color],
      'line-width':ancho,'line-dasharray':id==='borde-ruta'?[1.75,.75]:[2.8,1.2]
    }});
  }
  function limpiar() {
    version++;
    seleccionando=false;
    mapa.getSource('ruta').setData(vacio);
    for (const m of marcas.splice(0)) m.remove();
  }
  function marca(p,texto,color) {
    const el=document.createElement('div');
    el.textContent=texto;
    el.style.cssText='background:'+color+';color:white;font:bold 13px system-ui;padding:5px 9px;border-radius:16px;border:2px solid white;box-shadow:0 2px 6px #0005;pointer-events:none';
    marcas.push(new maplibregl.Marker({element:el,anchor:'bottom'}).setLngLat(p).addTo(mapa));
  }
  function ubicar(lugar,planos) {
    if (Array.isArray(lugar)) return lugar;
    const obj=objetos[lugar.edificio];
    const zona=planos[lugar.edificio]?.flatMap(p=>p.zonas).find(z=>z.id===lugar.id);
    if (!obj || !zona) return [lugar.lon,lugar.lat];
    const p=obj.children[0].position.clone();
    p.x+=zona.centro[0];
    p.z+=zona.centro[1];
    obj.localToWorld(p);
    return new maplibregl.MercatorCoordinate(origen.x+p.x*metro,origen.y+p.z*metro).toLngLat().toArray();
  }
  async function trazar(salida,destino) {
    limpiar();
    const turno=version;
    try {
      datos ??= Promise.all(['caminos','zonas_fie'].map(async n=>(await fetch('../gis/'+n+'.json')).json()));
      const [red,planos]=await datos;
      if (turno!==version) return;
      const a=ubicar(salida,planos), b=ubicar(destino,planos);
      const mismo=salida.edificio===destino.edificio;
      const cerca=mismo || distancia(a,b)<20;
      const {camino,pasos,metros}=cerca
        ? {camino:[],pasos:[],metros:Math.round(distancia(a,b))}
        : calcularRuta(red,a,b);
      const linea=(coordinates,aprox)=>({type:'Feature',properties:{aprox},geometry:{type:'LineString',coordinates}});
      const features=cerca?[linea([a,b],true)]:[
        linea([a,camino[0]],true),linea(camino,false),linea([camino.at(-1),b],true)];
      mapa.getSource('ruta').setData({type:'FeatureCollection',features});
      if (distancia(a,b)>2) marca(a,'Inicio','#1247ac');
      marca(b,destino.piso===0?'PB':'P'+destino.piso,'#a52133');
      const limites=new maplibregl.LngLatBounds(a,a);
      limites.extend([a[0]+.00001,a[1]+.00001]);
      for (const p of [...camino,b]) limites.extend(p);
      const alto=mapa.getContainer().clientHeight;
      mapa.fitBounds(limites,{padding:{top:Math.min(210,alto*.34),bottom:Math.min(175,alto*.3),left:48,right:48},maxZoom:20,pitch:35,duration:650});
      avisar({ruta:'lista',metros,pasos,mismo});
    } catch(e) {
      datos=null;
      limpiar();
      avisar({ruta:'error',mensaje:e.message});
    }
  }
  return {trazar,limpiar,elegir(){limpiar();seleccionando=true},tocar(p){
    if (!seleccionando) return false;
    seleccionando=false;
    avisar({ruta:'origen',punto:p.toArray()});
    return true;
  }};
}
