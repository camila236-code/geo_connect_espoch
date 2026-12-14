// Ejecutar con node tools/exportar-campus.mjs al actualizar el plano de Flutter.
// El script clásico permite consultar la página también desde un archivo local.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';

const source = new URL('../assets/gis/campus_buildings.geojson', import.meta.url);
const target = new URL('../docs/sitio/campus.js', import.meta.url);
const { features } = JSON.parse(readFileSync(source, 'utf8'));
const records = features.map(({properties, geometry}) => {
  const { id, name, imr_code, area_m2, height_m } = properties;
  const points = geometry.coordinates[0].map(([lon, lat]) => [
    Math.round((lon + 78.687) * 100000),
    Math.round((-1.647 - lat) * 100000)
  ]);
  return JSON.stringify({id, name, code: imr_code, area: area_m2, height: height_m, points});
});
const models = [
  ['Modular_de_aulas', 'Modular de aulas', 'bldg_120', true],
  ['FIE_Edificio_Principal', 'Edificio principal de la FIE', 'bldg_139', true],
  ['Lab_Diseno_Grafico', 'Laboratorio de Diseño Gráfico', 'bldg_121', true],
  ['Lab_Electronica_Automatizacion', 'Laboratorio de Robótica y Electrónica', 'bldg_118', true],
  ['Abejita', 'Abejita', 'abejita', true],
  ['Diseno_grafico', 'Aulas de Diseño Gráfico', 'diseno_grafico', true],
  ['B44_Ciencias_Basicas', 'Ciencias Básicas (B44)', 'ciencias_basicas', true],
  ['Cafeteria_FIE', 'Cafetería de la FIE', 'cafeteria_fie', true]
].map(([file, name, buildingId, confirmed]) => ({file, name, buildingId, confirmed}));

// Los edificios sin huella GIS usan la misma posición que la app.
// Un símbolo en el plano evita atribuirles superficies inventadas.
for (const {name,buildingId:id} of models) {
  if (features.some(f => f.properties.id === id)) continue;
  const [x,y] = {abejita:[792,903], ciencias_basicas:[1224,891],
    diseno_grafico:[1059,955], cafeteria_fie:[1072,895]}[id];
  const points = [[x-9,y],[x,y-9],[x+9,y],[x,y+9]];
  records.push(JSON.stringify({id,name,code:'FIE',area:0,height:0,points}));
}

// Carga por demanda incluso desde file://, donde fetch no puede abrir un GLB.
mkdirSync(new URL('modelos/', target), {recursive: true});
for (const {file} of models) {
  const binary = readFileSync(new URL('../assets/modelos3d/' + file + '.glb', import.meta.url));
  writeFileSync(new URL('modelos/' + file + '.js', target),
    'document.currentScript.modelo = "' + binary.toString('base64') + '";\n');
}
writeFileSync(target, '// Generado por tools/exportar-campus.mjs\nconst campus = [\n' +
  records.join(',\n') + '\n];\nconst modelos = ' + JSON.stringify(models, null, 2) +
  ';\nif (typeof module !== "undefined") module.exports = {campus, modelos};\n');

const planos = JSON.parse(readFileSync(new URL('../assets/gis/zonas_fie.json', import.meta.url), 'utf8'));
const rooms = models.flatMap(({buildingId}) => planos[buildingId].flatMap(
  ({piso:floor, planta, altura, zonas}) => zonas.map(
    ({id, numero:number, nombre:label, centro:[x,z], contorno:points}) =>
      ({id,buildingId,number,floor,planta,altura,x,z,points,label})
  )
));
writeFileSync(new URL('aulas.js', target), '// Generado por tools/exportar-campus.mjs\nconst aulas = [\n' +
  rooms.map(room => JSON.stringify(room)).join(',\n') +
  '\n];\nif (typeof module !== "undefined") module.exports = aulas;\n');
