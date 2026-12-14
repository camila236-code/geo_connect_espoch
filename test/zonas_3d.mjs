import {registerHooks} from 'node:module';
import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
registerHooks({resolve(spec,context,next){
  return next(spec==='three'?new URL('../assets/visor3d/three.module.min.js',import.meta.url).href:spec,context);
}});
const THREE=await import('three');
const {GLTFLoader}=await import('../assets/visor3d/loaders/GLTFLoader.js');
const {iniciarZonas}=await import('../assets/visor3d/zonas.js');
const datos=JSON.parse(readFileSync('assets/gis/zonas_fie.json'));
const modelos=readFileSync('lib/modules/geo/modelos_3d.dart','utf8');
const titulo={}, marcas=new Set();
function elemento(){
  return {style:{},setAttribute(k,v){this[k]=v},remove(){marcas.delete(this)},addEventListener(k,f){this[k]=f}};
}
Object.assign(globalThis,{self:globalThis,createImageBitmap:async()=>({width:1,height:1}),window:globalThis,innerWidth:390,innerHeight:690,document:{
  getElementById:()=>titulo,createElement:elemento,body:{append:b=>marcas.add(b)}
}});
let n=0;
for(const [id,planos] of Object.entries(datos)){
  const archivo=modelos.split("'"+id+"': Modelo3d(")[1].split("'")[1];
  const bytes=readFileSync('assets/modelos3d/'+archivo);
  const {scene}=await new GLTFLoader().parseAsync(bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength),'');
  const pisos=scene.children.filter(n=>!n.name.endsWith('_Cubierta')).map(n=>[n]);
  assert.equal(pisos.length,planos.length);
  const botones=[{},...pisos].map(elemento);
  const camara=new THREE.PerspectiveCamera(45,390/690,.1,3000);
  const controles={target:new THREE.Vector3(),update(){camara.lookAt(this.target);camara.updateMatrixWorld()}};
  const escena=new THREE.Scene();
  const frame=iniciarZonas({escena,camara,controles,canvas:elemento(),pisos,botones});
  for(const p of planos){
    const caja=new THREE.Box3().setFromObject(pisos[p.piso][0]).expandByScalar(.5);
    for(const z of p.zonas){
      const [x,y]=z.centro;
      assert(caja.containsPoint(new THREE.Vector3(x,p.altura,y)),z.nombre);
      cargarZonas(planos,z.id);
      frame();
      assert(titulo.textContent.includes(z.nombre));
      assert.equal(marcas.size,p.zonas.length);
      const b=[...marcas].find(m=>m['aria-pressed']==='true');
      assert(!b.hidden);
      assert.equal(escena.children.filter(m=>m.material.color.getHexString()==='ed3555').length,1);
      assert(escena.children.every(m=>m.geometry.index.count>0));
      actualizarNombres({[z.id]:'Prueba AWS'});
      assert(titulo.textContent.includes('Prueba AWS'));
      n++;
    }
  }
  botones[0].click();
  assert.equal(marcas.size,0);
  assert.equal(escena.children.length,0);
  console.log(archivo,planos.length);
}
assert.equal(n,159);
console.log(n,'zonas verificadas');
