// Copia a build/web solo lo que publica la web (sin los .md ni el resto de docs/).
// Uso: node tools/preparar-web.mjs && aws amplifygen3 deploy --prebuilt
import { cpSync, readFileSync, rmSync } from 'node:fs';

const docs = new URL('../docs/', import.meta.url);
const salida = new URL('../build/web/', import.meta.url);
rmSync(salida, {recursive: true, force: true});

const capturas = new Set();
for (const pagina of ['index.html', 'edificios.html']) {
  cpSync(new URL(pagina, docs), new URL(pagina, salida));
  const html = readFileSync(new URL(pagina, docs), 'utf8');
  for (const [, nombre] of html.matchAll(/data-file="([^"]+)"/g)) capturas.add(`${nombre}.png`);
  for (const [, nombre] of html.matchAll(/src="evidencia\/([^"]+)"/g)) capturas.add(nombre);
}
cpSync(new URL('sitio/', docs), new URL('sitio/', salida), {recursive: true});
for (const nombre of capturas) {
  cpSync(new URL(`evidencia/${nombre}`, docs), new URL(`evidencia/${nombre}`, salida));
}
console.log(`build/web listo: 2 páginas, sitio/ y ${capturas.size} capturas.`);
