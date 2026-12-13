import { createServer } from 'node:http';
import { DatabaseSync } from 'node:sqlite';
import { mkdirSync } from 'node:fs';
import { readFile } from 'node:fs/promises';
import { extname } from 'node:path';
import { fileURLToPath } from 'node:url';
import catalogo from '../docs/sitio/campus.js';
import aulas from '../docs/sitio/aulas.js';

const directorio = new URL('./datos/', import.meta.url);
mkdirSync(directorio, {recursive: true});
const db = new DatabaseSync(fileURLToPath(new URL('campus.sqlite', directorio)));
db.exec('PRAGMA foreign_keys = ON; PRAGMA busy_timeout = 5000; BEGIN IMMEDIATE');
try {
  db.exec(`
    CREATE TABLE IF NOT EXISTS edificios (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, code TEXT,
      area REAL NOT NULL, height REAL NOT NULL, points TEXT NOT NULL CHECK(json_valid(points))
    );
    CREATE TABLE IF NOT EXISTS modelos (
      file TEXT PRIMARY KEY, name TEXT NOT NULL, buildingId TEXT UNIQUE REFERENCES edificios(id),
      confirmed INTEGER NOT NULL CHECK(confirmed IN (0,1))
    );
    CREATE TABLE IF NOT EXISTS aulas (
      buildingId TEXT REFERENCES edificios(id) NOT NULL, number INTEGER NOT NULL,
      floor INTEGER NOT NULL, x REAL NOT NULL, z REAL NOT NULL,
      points TEXT NOT NULL CHECK(json_valid(points)), PRIMARY KEY(buildingId, number)
    );
  `);
  if (db.prepare('PRAGMA user_version').get().user_version === 0) {
    const edificio = db.prepare('INSERT INTO edificios VALUES (?, ?, ?, ?, ?, ?)');
    for (const item of catalogo.campus) {
      edificio.run(item.id, item.name, item.code, item.area, item.height, JSON.stringify(item.points));
    }
    const modelo = db.prepare('INSERT INTO modelos VALUES (?, ?, ?, ?)');
    for (const item of catalogo.modelos) {
      modelo.run(item.file, item.name, item.buildingId, Number(item.confirmed));
    }
    const aula = db.prepare('INSERT INTO aulas VALUES (?, ?, ?, ?, ?, ?)');
    for (const item of aulas) {
      aula.run('bldg_120', item.number, item.floor, item.x, item.z, JSON.stringify(item.points));
    }
    db.exec('PRAGMA user_version = 1');
  }
  if (db.prepare('PRAGMA user_version').get().user_version === 1) {
    db.exec('ALTER TABLE aulas ADD COLUMN id TEXT');
    const vincular = db.prepare('UPDATE aulas SET id = ? WHERE buildingId = ? AND number = ? AND floor = ?');
    for (const sala of aulas) vincular.run(sala.id, sala.buildingId, sala.number, sala.floor);
    db.exec('CREATE UNIQUE INDEX aulas_id ON aulas(id); PRAGMA user_version = 2');
  }
  db.exec('COMMIT');
} catch (error) {
  db.exec('ROLLBACK');
  throw error;
}
db.exec('PRAGMA query_only = ON');

const conPuntos = row => ({...row, points: JSON.parse(row.points)});
const conModelo = row => ({...row, confirmed: Boolean(row.confirmed)});
const edificios = db.prepare('SELECT * FROM edificios ORDER BY id');
const modelos = db.prepare('SELECT * FROM modelos ORDER BY rowid');
const espacios = db.prepare('SELECT * FROM aulas ORDER BY buildingId, number');
const edificioPorId = db.prepare('SELECT * FROM edificios WHERE id = ?');
const modeloPorId = db.prepare('SELECT * FROM modelos WHERE buildingId = ?');
const aulasPorId = db.prepare('SELECT * FROM aulas WHERE buildingId = ? ORDER BY number');

function consultar(path) {
  switch (path) {
    case '/api/catalogo':
      return {
        campus: edificios.all().map(conPuntos),
        modelos: modelos.all().map(conModelo),
        aulas: espacios.all().map(conPuntos)
      };
    case '/api/edificios': return edificios.all().map(conPuntos);
    case '/api/modelos': return modelos.all().map(conModelo);
    case '/api/aulas': return espacios.all().map(conPuntos);
  }
  const id = path.match(/^\/api\/edificios\/([a-z0-9_]+)$/)?.[1];
  if (!id) return null;
  const edificio = edificioPorId.get(id);
  if (!edificio) return null;
  const modelo = modeloPorId.get(id);
  return {...conPuntos(edificio), modelo: modelo ? conModelo(modelo) : null, aulas: aulasPorId.all(id).map(conPuntos)};
}

const tipos = {
  '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8', '.svg': 'image/svg+xml',
  '.woff2': 'font/woff2', '.png': 'image/png', '.txt': 'text/plain; charset=utf-8',
  '.json': 'application/json'
};
const sitio = new URL('../docs/', import.meta.url);
const servidor = createServer(async (req, res) => {
  try {
    if (!['GET', 'HEAD'].includes(req.method)) {
      res.writeHead(405, {Allow: 'GET, HEAD'}).end();
      return;
    }
    const path = new URL(req.url, 'http://localhost').pathname;
    if (path.startsWith('/api/')) {
      const result = consultar(path);
      res.writeHead(result ? 200 : 404, {'Content-Type': 'application/json', 'Cache-Control': 'no-store'});
      res.end(JSON.stringify(result ?? {error: 'Registro o ruta inexistente'}));
      return;
    }
    const file = path === '/' ? 'index.html' : path.slice(1);
    const type = tipos[extname(file)];
    if (!type || !/^(?:index\.html|edificios\.html|(?:sitio\/(?:modelos\/)?|evidencia\/)[\w-]+\.\w+)$/.test(file)) {
      res.writeHead(404).end();
      return;
    }
    const body = await readFile(new URL(file, sitio));
    res.writeHead(200, {'Content-Type': type, 'Content-Length': body.length});
    res.end(body);
  } catch (error) {
    if (error.code !== 'ENOENT') console.error(error);
    res.writeHead(error.code === 'ENOENT' ? 404 : 500).end();
  }
});
servidor.listen(Number(process.env.PORT || 4173), '127.0.0.1', () => {
  console.log('Geo Connect disponible en http://127.0.0.1:' + servidor.address().port);
});
