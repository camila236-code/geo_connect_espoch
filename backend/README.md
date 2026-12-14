# Etiquetas de salas de Geo Connect

El backend de datos de Amplify Gen 2 es independiente del alojamiento de la web. Define el modelo RoomLabel en AppSync y DynamoDB. Los clientes solo leen etiquetas públicas. Las ediciones se hacen desde una herramienta de administración autorizada en AWS. La sesión de prueba de Cuenta carece de permisos de edición.

## Conexión cuando exista el entorno AWS

1. En `backend/`, instala con `npm ci` y valida con `npm run check`. Para crear un entorno de prueba en AWS, con credenciales configuradas, ejecuta `npx ampx sandbox --once` desde esa carpeta. Ese paso aprovisiona recursos en la cuenta. Para un backend Gen 2 ya desplegado usa `npx ampx generate outputs --app-id <ID> --branch <RAMA>` con el mismo esquema.
2. Con `backend/amplify_outputs.json` disponible, ejecuta `npm run conectar`. El script escribe en `docs/sitio/amplify.json` únicamente la URL GraphQL y la clave pública de lectura. La clave se configura con una vigencia de 365 días. Cuando se renueve, regenera la configuración y distribuye de nuevo los clientes.
3. Desde la raíz, sirve la web con `node api/servidor.mjs` o publica los archivos web con el JSON generado en la ruta relativa `sitio/amplify.json`. Abrir el HTML por archivo local utiliza el catálogo incluido. En compilación remota genera el JSON antes de copiar el sitio, ya que Git lo ignora.
4. Desde la raíz, ejecuta `flutter run --dart-define-from-file=docs/sitio/amplify.json` o `flutter build apk --dart-define-from-file=docs/sitio/amplify.json`. El APK recibe los dos valores públicos. Mantén las credenciales privadas de AWS fuera de estos archivos.

## Identificar cada sala

| Campo | Uso |
| --- | --- |
| `id` | Identificador permanente y único del espacio físico. Para salas con geometría usa exactamente `properties.id` de `assets/gis/fie_aulas_all.geojson`. |
| `buildingId` | Identificador del edificio en `assets/gis/campus_buildings.geojson`, por ejemplo `bldg_120`. |
| `floor` | Número entero de la planta, empezando en 0 para planta baja. |
| `label` | Texto público vigente. Actualiza este campo cuando cambie la asignación. |

Para una sala nueva sin geometría asigna un ID único permanente. Aparecerá en el directorio y el buscador del mapa 3D a nivel de edificio. Para colocarla dentro del visor se necesita su geometría. En salas ya dibujadas deben coincidir ID, edificio y planta. Los marcadores del Modular son aproximados.

La tabla se crea vacía. Al abrir el directorio web o el mapa 3D de la app, los clientes consultan todas las páginas de `listRoomLabels`. Si no hay conexión o falta una etiqueta, se usan las referencias locales disponibles. Los cambios de nombre se reflejan al volver a abrir la vista. No hace falta regenerar modelos ni recompilar para cambiar una etiqueta.

## Zonas de la FIE en la app

Desde la raíz, con AWS CLI autenticada en el perfil `geo-connect-espoch`, ejecuta `node backend/zonas.mjs`. El script consulta AppSync en Ohio, compara los nombres y genera `build/zonas-aws.json` con la configuración pública de lectura. Si AWS CLI está fuera del PATH, define `AWS_CLI` con la ruta al ejecutable. Para compilar usa `flutter build apk --release --dart-define-from-file=build/zonas-aws.json`.

La opción `node backend/zonas.mjs --insertar` agrega únicamente los ID ausentes mediante escrituras condicionales. Si un administrador cambió una etiqueta, la comparación informa una diferencia y conserva el dato de AWS. La app usa el nombre de AWS cuando coinciden ID, planta y edificio. El catálogo del APK sirve de respaldo sin conexión.

Para reconstruir el catálogo desde la edición de 18 páginas de «Planos FIE - Actualizado con Cafeteria.pdf», instala pypdf y ejecuta desde la raíz del proyecto

```sh
python tools/modelos3d/extraer_campos.py "Planos FIE - Actualizado con Cafeteria.pdf"
node tools/modelos3d/zonas.cjs
node test/zonas_3d.mjs
```

La prueba de Three.js usa Node 24 o posterior y simula la interfaz y las texturas. La geometría procede de los GLB reales. Los contornos, el orden de las anotaciones libres, las correspondencias con el Modular y las transformaciones dependen de esta edición del PDF. Revisa esos datos antes de importar otra versión. Las oficinas pequeñas del edificio principal y las gradas de Abejita tienen límites aproximados. Los accesos inclinados de la cafetería llevan marcadores sin superficies horizontales. En Abejita P1 y P2 corresponden a «Segunda planta» y «Tercera planta» del documento.
