import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {calcularRuta} from '../assets/visor3d/rutas.js';
import red from '../assets/gis/caminos.json' with {type:'json'};
import zonas from '../assets/gis/zonas_fie.json' with {type:'json'};
import {registerHooks} from 'node:module';
registerHooks({resolve(spec,context,next){
  return next(spec==='three'?new URL('../assets/visor3d/three.module.min.js',import.meta.url).href:spec,context);
}});
Object.assign(globalThis,{self:globalThis,createImageBitmap:async()=>({width:1,height:1})});
const THREE=await import('three');
const {GLTFLoader}=await import('../assets/visor3d/loaders/GLTFLoader.js');

const simple={puntos:[[0,0],[.001,0],[.001,.001],[.002,.001]],tramos:[[0,1,'A'],[1,2,'B'],[2,3,'C']]};
assert.equal(calcularRuta(simple,[.0001,0],[.0002,0]).metros,11);
assert.deepEqual(calcularRuta(simple,[.0001,0],[.0019,.001]).pasos.map(p=>p.nombre),['A','B','C']);
assert.deepEqual(calcularRuta(simple,[.0001,0],[.0019,.001]).pasos.map(p=>p.accion),
  ['Avanza','Gira a la izquierda','Gira a la derecha']);
assert.throws(()=>calcularRuta({...simple,tramos:[simple.tramos[0],simple.tramos[2]]},[0,0],[.002,.001]),/conexión/);
assert.throws(()=>calcularRuta(red,[0,0],red.puntos[0]),/lejos/);
const dart=readFileSync('lib/modules/geo/modelos_3d.dart','utf8');
let n=0;
for(const [id,pisos] of Object.entries(zonas)){
  const bloque=dart.split("'"+id+"': Modelo3d(")[1];
  const bytes=readFileSync('assets/modelos3d/'+bloque.split("'")[1]);
  const {scene}=await new GLTFLoader().parseAsync(bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength),'');
  const centro=new THREE.Box3().setFromObject(scene).getCenter(new THREE.Vector3());
  const angulo=THREE.MathUtils.degToRad(Number(bloque.match(/rotacion: (\d+)/)[1]));
  const [,lat,lon]=bloque.match(/lat: ([-.\d]+), lon: ([-.\d]+)/);
  for(const piso of pisos)for(const z of piso.zonas){
    const p=new THREE.Vector3(z.centro[0]-centro.x,0,z.centro[1]-centro.z);
    p.applyAxisAngle(new THREE.Vector3(0,1,0),angulo);
    const destino=[+lon+p.x/111150,+lat-p.z/111150];
    const ruta=calcularRuta(red,[-78.6801,-1.657],destino);
    assert(ruta.metros>0 && ruta.metros<2000,z.id);
    n++;
  }
}
assert.equal(n,159);
console.log(n,'zonas con edificio conectado a la red');
