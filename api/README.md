# Catálogo de Geo Connect

Desde la raíz del proyecto, con Node.js 24 o posterior, ejecuta `node api/servidor.mjs`. Abre [Edificios](http://127.0.0.1:4173/edificios.html). La variable `PORT` permite elegir otro puerto.

En el primer inicio el servidor crea `api/datos/campus.sqlite` con las tablas `edificios`, `modelos` y `zonas`. Las relaciones usan el identificador del plano. La API es de lectura y consulta SQLite en cada petición. Los cambios guardados en la base se reflejan al recargar la página. El servidor escucha en la interfaz local.

| Ruta GET | Contenido |
| --- | --- |
| `/api/catalogo` | Colecciones que consume el directorio |
| `/api/edificios` | Huellas y alturas del campus |
| `/api/edificios/bldg_120` | Un edificio, su modelo y sus aulas |
| `/api/modelos` | Modelos y estado de su asociación con el plano |
| `/api/aulas` | Aulas por edificio y planta |

La web busca la API en la ruta relativa `api/catalogo`. En alojamiento estático usa la copia incluida en `docs/sitio`. Para publicar la versión conectada, sirve la web y la API bajo el mismo origen con un proceso Node y almacenamiento persistente.

## Actualizar los recursos

- Ejecuta `node tools/exportar-campus.mjs` para regenerar la copia estática desde los recursos de Flutter. El exportador conserva la base local existente. Si ya tiene datos, actualízalos por separado.
- Para recompilar el visor, usa el comando de esbuild al inicio de `tools/visor-aulas.mjs`. Los modelos se cargan individualmente al abrir el visor.
- `points` en edificios usa coordenadas del plano en centésimas de milésima de grado respecto de longitud −78.687 y latitud −1.647, con Y hacia el sur. En aulas usa metros locales del modelo. Las ubicaciones interiores requieren validación en sitio.

## Publicar en AWS Amplify

La app `geo-connect-espoch` está en AWS Amplify Gen 3 (us-east-2). `amplify.jsonc` la nombra. Se publica como sitio estático, sin la API, y usa la copia del catálogo:

```bash
node tools/preparar-web.mjs
aws amplifygen3 deploy --prebuilt --cli-read-timeout 900
```

Sin `-e`, el comando publica en el entorno `preview`. `tools/preparar-web.mjs` copia a `build/web` las páginas, `docs/sitio` y las capturas que usa la web. El resto de `docs/` no se sube. Con una conexión lenta, el plazo por defecto de 10 s corta la subida; `--cli-read-timeout` lo amplía. Producción (`-e production`) todavía no está publicada.
