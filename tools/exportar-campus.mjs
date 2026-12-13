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
  ['Lab_Electronica_Automatizacion', 'Laboratorio de Electrónica y Automatización', 'bldg_118', false],
  ['Abejita', 'Abejita', 'bldg_053', false],
  ['Diseno_grafico', 'Diseño Gráfico', null, true],
  ['B44_Ciencias_Basicas', 'Ciencias Básicas (B44)', null, false],
  ['Cafeteria_FIE', 'Cafetería de la FIE', null, false]
].map(([file, name, buildingId, confirmed]) => ({file, name, buildingId, confirmed}));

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

// El GIS ajusta cada planta por separado a la huella exterior. Estos límites
// interiores del GLB (x, z, metros) permiten resaltar los recintos sin que
// el color atraviese los muros. La numeración requiere validación en sitio.
const westNorth = [-12.4, -1.2, -4.3, 4.8];
const westSouth = [-12.4, 5.9, -4.3, 12.3];
const east = [5.9, -1.2, 11.4, 5.7];
const bounds = {
  1: [-1.3, -12.3, 4.6, -4.1],
  2: [5.9, -12.3, 12.3, -4.1],
  3: east, 4: westNorth, 5: westSouth,
  8: east, 9: westSouth, 10: westNorth,
  13: east, 14: westSouth, 15: westNorth
};
const interiors = new URL('../assets/gis/fie_aulas_all.geojson', import.meta.url);
const rooms = JSON.parse(readFileSync(interiors, 'utf8')).features
  .filter(({properties: p}) => p.building_id === 'bldg_120' && p.category === 'aula')
  .map(({properties: p}) => {
    const number = Number(p.name.match(/AULA (\d+)/i)[1]);
    const [left, top, right, bottom] = bounds[number];
    const points = [[left, top], [left, bottom], [right, bottom], [right, top]];
    return {id: p.id, buildingId: p.building_id, number, floor: p.floor, x: (left + right) / 2, z: (top + bottom) / 2, points};
  }).sort((a, b) => a.number - b.number);
writeFileSync(new URL('aulas.js', target), '// Generado por tools/exportar-campus.mjs\nconst aulas = [\n' +
  rooms.map(room => JSON.stringify(room)).join(',\n') +
  '\n];\nif (typeof module !== "undefined") module.exports = aulas;\n');
