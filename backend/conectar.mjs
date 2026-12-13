import { readFileSync, writeFileSync } from 'node:fs';

const output = new URL('amplify_outputs.json', import.meta.url);
const { data } = JSON.parse(readFileSync(output, 'utf8'));
if (!data?.url || new URL(data.url).protocol !== 'https:' || !data.api_key?.trim()) {
  throw new Error('Falta la URL HTTPS o la clave pública de Amplify Data.');
}
const config = { SALAS_URL: data.url, SALAS_API_KEY: data.api_key };
writeFileSync(new URL('../docs/sitio/amplify.json', import.meta.url), JSON.stringify(config, null, 2));
console.log('Configuración de lectura generada para la web y Flutter.');
