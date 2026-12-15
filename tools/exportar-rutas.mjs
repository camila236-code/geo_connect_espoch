// Genera los recorridos del sitio con las posiciones y el algoritmo de Android.
import {readFileSync, writeFileSync} from 'node:fs';
import {calcularRuta} from '../assets/visor3d/rutas.js';
import catalogo from '../docs/sitio/campus.js';
const dart=readFileSync('lib/modules/geo/modelos_3d.dart','utf8');
const red=JSON.parse(readFileSync('assets/gis/caminos.json'));
const plano=([lon,lat])=>[Math.round((lon+78.687)*100000),Math.round((-1.647-lat)*100000)];
const edificios=catalogo.modelos.map(({name,buildingId})=>{
  const bloque=dart.split("'"+buildingId+"': Modelo3d(")[1]?.split('),\n  ),')[0];
  const [,lat,lon]=bloque.match(/posicion: \(lat: ([-.\d]+), lon: ([-.\d]+)\)/);
  return {name,buildingId,coordenadas:[+lon,+lat]};
});
const rutas=edificios.map(a=>edificios.map(b=>{
  if(a===b)return null;
  const {camino,metros}=calcularRuta(red,a.coordenadas,b.coordenadas);
  return {camino:camino.map(plano),metros};
}));
const calles=red.tramos.map(([i,j])=>[red.puntos[i],red.puntos[j]].map(plano))
  .filter(par=>par.some(([x,y])=>x>450&&x<1480&&y>480&&y<1250));
const puntos=edificios.map(({name,buildingId,coordenadas})=>({name,buildingId,xy:plano(coordenadas)}));
writeFileSync('docs/sitio/recorridos.js','// Generado por tools/exportar-rutas.mjs · © OpenStreetMap contributors (ODbL)\nconst guiaCampus = '+JSON.stringify({puntos,rutas,calles})+';\n');
