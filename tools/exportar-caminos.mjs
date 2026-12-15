// node tools/exportar-caminos.mjs build/campus-osm.json
// https://api.openstreetmap.org/api/0.6/map.json?bbox=-78.688,-1.663,-78.672,-1.648
import {readFileSync, writeFileSync} from 'node:fs';
const {elements} = JSON.parse(readFileSync(process.argv[2]));
const puntos = new Map(elements.filter(e => e.type === 'node').map(n => [n.id,n]));
const permitido = ({tags:t={}}) => !['private','no','customers','use_sidepath'].includes(t.foot ?? t.access);
const vias = new Set(['pedestrian','footway','path','steps','living_street','service','residential','track','tertiary','secondary','secondary_link','primary']);
const aristas = [], vecinos = new Map();
for (const {type,tags:t,nodes} of elements) {
  if (type !== 'way' || !vias.has(t?.highway) || !permitido({tags:t}) || t.area === 'yes' || t.sidewalk === 'no' && t.foot !== 'yes') continue;
  for (let i=1;i<nodes.length;i++) {
    const a=nodes[i-1], b=nodes[i];
    if (![a,b].every(id => puntos.has(id) && permitido(puntos.get(id)))) continue;
    for (const [u,v] of [[a,b],[b,a]]) {
      if (!vecinos.has(u)) vecinos.set(u,[]);
      vecinos.get(u).push(v);
    }
    aristas.push([a,b,t.name || (t.highway==='steps'?'Escaleras':'')]);
  }
}
// Conservar la componente de Longitudinal 2. No inventar enlaces a vías aisladas.
const ids=new Set([aristas.find(e=>e[2]==='Longitudinal 2')[0]]);
for (const id of ids) for(const vecino of vecinos.get(id)) ids.add(vecino);
const indice=new Map([...ids].map((id,i)=>[id,i]));
const red={
  licencia:'© OpenStreetMap contributors, ODbL 1.0 https://www.openstreetmap.org/copyright',
  puntos:[...ids].map(id=>[puntos.get(id).lon,puntos.get(id).lat]),
  tramos:aristas.filter(([a])=>ids.has(a)).map(([a,b,n])=>[indice.get(a),indice.get(b),n])
};
console.log(red.puntos.length,red.tramos.length,aristas.length);
writeFileSync('assets/gis/caminos.json',JSON.stringify(red));
