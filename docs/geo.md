# GeoESPOCH — mapa, ubicación y rutas

**Responsable:** Cami (en representación de Anónimo) · **Prompt:** 3 · **Fase:** F2 Prototipo

## 1. Arquitectura del módulo

| Capa | Tecnología | Uso |
|---|---|---|
| Mapa | `flutter_map` 8.3.2 + `latlong2` | Tiles OSM, marcadores, polylíneas |
| Ubicación | `geolocator` 14.0.1 | GPS del dispositivo, permisos y servicios |
| Red | `connectivity_plus` 7.3.2 | Estado Wi‑Fi / datos / sin conexión |
| Datos | `lib/modules/geo/datos_campus.dart` | Lugares y rutas del campus |
| Modelo | `lib/models/lugar.dart` | Nombre, categoría, coordenadas, accesibilidad |

Archivos:
- `lib/modules/geo/geo_page.dart` — pantalla del mapa (reemplaza el placeholder).
- `lib/modules/geo/datos_campus.dart` — inventario y rutas.
- `lib/modules/geo/datos_aulas.dart`, `edificio_page.dart`, `aula_detalle_page.dart`,
  `plano_piso.dart` y `lib/models/aula.dart` — navegación interior (ver sección 7).

## 2. Inventario de lugares

> **EJEMPLO - VALIDAR**: coordenadas aproximadas del campus (Riobamba). Confirmar en campo con GPS antes de la entrega final.

| Lugar | Categoría | Latitud | Longitud | Accesible |
|---|---|---|---|---|
| Facultad de Informática y Electrónica | Facultad | -1.2409 | -78.5238 | Parcial |
| Biblioteca Central | Servicio | -1.2402 | -78.5256 | Sí |
| Aulas Bloque A | Aulas | -1.2415 | -78.5244 | Sí |
| Comedor Universitario | Servicio | -1.2398 | -78.5241 | Sí |
| Administración / Rectorado | Administrativo | -1.2405 | -78.5263 | Parcial |

Centro aproximado del mapa: `LatLng(-1.2406, -78.5250)`.

## 3. Rutas peatonales

| Ruta | Puntos (EJEMPLO - VALIDAR) | Accesible |
|---|---|---|
| Entrada → Facultad de Informática | 4 puntos desde `-1.2419, -78.5255` hasta la facultad | Parcial |
| Facultad → Biblioteca Central | 3 puntos desde la facultad hasta la biblioteca | Sí |

Las rutas se dibujan con `PolylineLayer` sobre OSM. El trazado real (rampas, escalones, obstáculos) debe verificarse en campo.

## 4. Permisos y errores

- `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` ya declarados en el Manifest.
- Flujo: verificar servicio GPS → revisar permiso → solicitar permiso → obtener posición.
- Mensajes claros si: GPS apagado, permiso denegado, permiso permanente denegado o fallo de lectura.
- Botón “Ir a mi ubicación” con indicador de carga y `Semantics`.

## 5. Estrategia offline

- Los tiles de OSM se sirven desde la red; sin conexión el mapa puede no actualizarse.
- Se muestra un indicador de-red en la parte superior con `connectivity_plus`.
- **Pendiente:** caché de tiles y de datos del campus con Hive/SQLite, TTL y política de expiración.

## 6. Accesibilidad

- Marcadores con `Semantics(label: 'Ver <lugar>')`.
- Botones de 44–48 dp y contraste alto (teal sobre blanco).
- Ficha de lugar en `showModalBottomSheet` con nombre, categoría, accesibilidad y coordenadas.
- El texto respeta `MediaQuery.textScalerOf` de Material.

## 7. Cómo llegar a un aula (navegación interior)

**Objetivo:** explicar cómo llegar a un aula **dentro** de un edificio, sin depender
de GPS (que pierde precisión bajo techo) ni de hardware adicional.

### Flujo

1. En el mapa se toca el marcador de la **FIE**.
2. Botón **“Cómo llegar a un aula”**.
3. Lista de **bloques** de la facultad (la FIE tiene varios edificios).
4. En cada bloque: **Ver ingreso** (galería de fotos de la entrada) o **Aulas**.
5. Lista de aulas del bloque agrupada por piso, con buscador por código o nombre.
6. Pantalla del aula: paso a paso numerado, con icono, barra de progreso,
   botones **Anterior / Siguiente** y **Escuchar** (paso actual o ruta completa).
7. Si el piso tiene plano validado, se muestra arriba con la ruta dibujada.

### Jerarquía de datos

```
Facultad (FIE)
  └── Edificio / Bloque
        ├── Ingreso(s) con fotos
        └── Piso
              └── Aula
```

### Archivos

| Archivo | Contenido |
|---|---|
| `lib/models/aula.dart` | `Edificio`, `Ingreso`, `Piso`, `Aula`, `Paso` |
| `lib/modules/geo/datos_aulas.dart` | Bloques, ingresos y buscadores por id/lugar |
| `lib/modules/geo/facultad_page.dart` | Lista de bloques con acceso a su ingreso |
| `lib/modules/geo/edificio_page.dart` | Lista de aulas y búsqueda |
| `lib/modules/geo/aula_detalle_page.dart` | Pasos, TTS y navegación |
| `lib/modules/geo/ingreso_page.dart` | Galería de fotos del ingreso |
| `lib/modules/geo/planos_fie_page.dart` | Planos internos de la FIE con zoom |
| `lib/modules/geo/plano_piso.dart` | Plano con ruta (opcional) |

### Modelo de datos

- `Edificio`: id, nombre, `lugarCampus` (enlace con `datos_campus.dart`), entrada,
  `ingresos`, `validado` y lista de `Piso`.
- `Ingreso`: id, título, descripción y lista de `fotos` (rutas de assets).
- `Piso`: número, nombre, aulas, `planoAsset` (opcional) y `aspectoPlano`.
- `Aula`: id, código, nombre, piso y lista de `Paso`.
- `Paso`: texto, icono y `puntoPlano` normalizado (0.0–1.0) sobre la imagen.

### Galería de ingresos

Cada bloque puede tener uno o varios accesos. La galería muestra fotos reales de la
entrada para que la persona la reconozca antes de llegar.

- Si `Ingreso.fotos` está vacío, la app muestra **“Foto pendiente”**: nunca se usa una
  imagen genérica ni inventada.
- Las fotos se guardan en `assets/ingresos/` (registrada en `pubspec.yaml`) con nombres
  como `fie_b1_principal_1.jpg`.
- Luego se completan en `datos_aulas.dart`:

  ```dart
  Ingreso(
    id: 'fie-b1-i1',
    titulo: 'Ingreso principal',
    descripcion: '...',
    fotos: ['assets/ingresos/fie_b1_principal_1.jpg'],
  )
  ```

- Cuando haya varias fotos, se muestran como carrusel con indicadores.


### Estado actual de los datos

> **EJEMPLO - VALIDAR**: los recorridos de la FIE son un borrador. Mientras
> `Edificio.validado` sea `false`, la app muestra un aviso visible en la lista y
> en el detalle. Hay que caminarlos en campo y corregir textos, pisos y códigos.

### Planos internos de la FIE

La facultad entregó sus **planos de evacuación** de planta baja y segundo piso. Se
muestran en `/facultad/:lugar/planos`, con zoom (`InteractiveViewer`).

| Archivo | Piso |
|---|---|
| `assets/planos/fie_planta_baja.jpg` | Planta baja |
| `assets/planos/fie_segundo_piso.jpg` | Segundo piso |

Decisiones:

- Se muestran como **referencia**, con el aviso “Planos de evacuación del edificio”.
- **No se dibuja una ruta** encima: las posiciones de pasos y puertas no se verificaron
  en campo, y marcarlas sería inventar.
- Falta el **primer piso**; la app lo indica con una tarjeta de pendiente.
- Son fotos de letreros, no planos arquitectónicos: pueden tener perspectiva y reflejos.

### Plano del piso con ruta (opcional)

El widget `PlanoPiso` dibuja la ruta cuando un `Piso` tiene `planoAsset` y sus pasos
tienen `puntoPlano`. Sigue sin activarse: requiere un plano validado y puntos
normalizados verificados en campo.

### Accesibilidad

- Pasos en `Semantics(liveRegion: true)`, así TalkBack anuncia cada cambio.
- Botones de 52 dp y texto escalable.
- Icono + texto siempre juntos (no depende solo del color).
- Audio con el `TtsService` compartido (mismo que TalkBoard).

### Modelos 3D de los edificios

Carpeta `assets/modelos3d/`, declarada en `pubspec.yaml`. Cada edificio tiene un archivo con el `id` que usa en `assets/gis/campus_buildings.geojson`, por ejemplo `bldg_001.glb`. Formato recomendado: glTF binario (`.glb`), con el origen en el centro de la base del edificio y en metros, para que coincida con `height_m`.

La app tiene dos mapas: **2D** (`geo_page.dart`, flutter_map + OSM) y **3D** (`campus_3d_page.dart`, ruta `/map3d`; `/map25d` redirige ahí). El mapa 3D es la página `assets/visor3d/campus3d.html`, con MapLibre GL JS 4.7 (BSD-3) y three.js en una vista web: extrusiones de los edificios, los modelos en su lugar real y los interiores de la FIE por piso. Flutter dibuja encima la búsqueda, el selector de pisos, TalkBoard y el GPS, y le envía órdenes con `runJavaScript` (`window.geo.irA`, `geo.piso`, `geo.ubicacion`); los toques vuelven por el canal `Geo` y abren la misma ficha. Ya no se usa `maplibre_gl` nativo. El modelo se coloca en el centro de la huella del GeoJSON (`colocacionDeHuella`) con el giro `rotacion` de `modelos_3d.dart`. Ese giro se mide con `tools/modelos3d/orientar.py`, que compara la losa de la planta baja del modelo con la huella probando ángulos de 1°. En rectángulos casi simétricos puede quedar al revés (180°); se corrige en el mismo campo. La extrusión de un edificio se oculta solo cuando su modelo terminó de cargar. Los pisos se eligen en un menú desplegable (`MenuPisos`): con un piso activo, todos los modelos ocultan la cubierta y las plantas superiores (nodos `*_Planta_baja`, `*_Primera_planta`…), y los espacios de la FIE se dibujan como losas de color a la altura de su planta (3,7 m por piso) dentro del Modular. Los botones `BotonesZoom` (+/−) acercan y alejan el mapa sin pellizcar.

Además, cuando un edificio tiene modelo, su ficha (al tocarlo o buscarlo, también desde un espacio interior) ofrece **Ver modelo 3D**. Esa pantalla (`modelo3d_page.dart`) abre `assets/visor3d/visor.html` (three.js 0.170, MIT) en una vista web. Un servidor HTTP local en `127.0.0.1` (`ServidorAssets`) entrega solo `assets/visor3d/` y `assets/modelos3d/`. Android permite HTTP sin cifrar únicamente hacia esa dirección (`res/xml/network_security_config.xml`). El visor se gira y se acerca con los dedos. Los botones de piso ocultan la cubierta y los pisos superiores, según los nombres de nodo que describe `assets/modelos3d/LEEME.md`.

El emparejamiento está en `lib/modules/geo/modelos_3d.dart`:

| Modelo | Edificio | Estado |
|---|---|---|
| `Modular_de_aulas.glb` | `bldg_120` · B45/E02 | confirmado por medidas y por los espacios interiores |
| `Lab_Diseno_Grafico.glb` | `bldg_121` · B46/E02 | confirmado por medidas y nombre |
| `Lab_Electronica_Automatizacion.glb` | `bldg_118` · B47/E02 | **EJEMPLO - VALIDAR**: el visor muestra un aviso |
| `FIE_Edificio_Principal.glb` | `bldg_139` · B20/E02 | confirmado por el equipo; el modelo mide ~1,25 veces la huella por lado |
| `Abejita.glb` | `bldg_053` · «Galpón curvo» | **EJEMPLO - VALIDAR**: misma área (497 frente a 495 m²) y forma de barra de 55 × 9 m; falta confirmar en el mapa |
| `Diseno_grafico.glb` | sin huella en el GeoJSON; `posicion` fija al oeste del edificio principal | ubicado por el equipo; giro 48°, corregido por el equipo sobre el mapa (perpendicular a la calle Longitudinal 2) |
| `B44_Ciencias_Basicas.glb`, `Cafeteria_FIE.glb` | pendiente | falta confirmar a qué edificio corresponden |

En el Campus 3D no se dibujan los edificios de `edificiosOcultosEnCampus3d` (hoy `bldg_119`, el bloque en L pegado al Modular). Un modelo con `posicion` propia no tiene huella, así que no abre ficha al tocarlo.

Cada archivo de la carpeta entra en el APK (unos 15 MB en total), así que conviene mantener los modelos livianos.

## 8. Pendientes para F3/F4

1. Verificar coordenadas, rutas y recorridos interiores en campo.
2. Implementar caché offline real (no solo el aviso).
3. Cálculo automático de rutas (OSRM/GraphHopper) o polylíneas definitivas.
4. Incorporar los planos faltantes (primer piso) y, si se verifican en campo, los puntos
   normalizados para dibujar la ruta.
5. Auditoría con TalkBack y prueba en dispositivo real.
6. Integrar el módulo con Alertas para adjuntar la ubicación a la solicitud de ayuda.
