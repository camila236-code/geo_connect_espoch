# GeoESPOCH — mapa, ubicación y rutas

**Responsable:** Camila Alvarado (en representación de Luis Vizuete) · **Prompt:** 3 · **Fase:** F2 Prototipo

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

Las coordenadas provienen del plano CAD institucional
(`assets/gis/campus_buildings.geojson`): son el centroide de la huella real de cada
edificio de la FIE, no valores aproximados. La accesibilidad física queda marcada
como **por validar** hasta recorrer los edificios.

| Lugar | Categoría | Latitud | Longitud | Accesible |
|---|---|---|---|---|
| Facultad de Informática y Electrónica | Facultad | -1.656077 | -78.675740 | Por validar |
| Aulas de la FIE | Aulas | -1.655480 | -78.676231 | Por validar |
| Laboratorio de Industria 4.0 y Robótica | Laboratorio | -1.655716 | -78.676606 | Por validar |
| Laboratorio de Diseño Gráfico | Laboratorio | -1.655230 | -78.676530 | Por validar |
| Laboratorios de Mecánica (FIE) | Laboratorio | -1.656781 | -78.675535 | Por validar |

Centro del mapa: `LatLng(-1.6557, -78.6761)` (área de la FIE).

## 3. Rutas peatonales

No se dibujan rutas inventadas sobre el plano. La orientación exterior se resuelve
con los marcadores de edificios y el mapa; la navegación interior se explica paso a
paso dentro de cada bloque (sección 7).

## 4. Permisos y errores

- `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` ya declarados en el Manifest.
- Flujo: verificar servicio GPS → revisar permiso → solicitar permiso → obtener posición.
- Mensajes claros si: GPS apagado, permiso denegado, permiso permanente denegado o fallo de lectura.
- Botón “Ir a mi ubicación” con indicador de carga y `Semantics`.

## 5. Estrategia offline

- **Teselas del campus incluidas en la app:** `assets/tiles/` guarda una instantánea de
  OpenStreetMap (zoom 14–19) del área del campus y la FIE, con nombres planos
  `z_x_y.png`. `TeselasCampus`
  (`lib/modules/geo/offline_tiles.dart`) lee primero el archivo local y solo usa la red
  fuera de esa zona, así que el mapa se ve completo sin conexión.
- El mapa 2.5D dibuja los edificios desde GeoJSON local; si no hay red queda el fondo
  neutro con las volumetrías, sin depender del servicio de teselas.
- Se muestra un indicador de red en la parte superior con `connectivity_plus`.
- **Pendiente:** actualización periódica de la instantánea y caché de datos vivos.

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

## 8. Pendientes para F3/F4

1. Verificar en campo la accesibilidad de cada edificio (hoy figura "por validar").
2. Actualizar la instantánea de teselas cuando cambie el campus.
3. Cálculo automático de rutas (OSRM/GraphHopper) si se decide incorporarlo.
4. Incorporar fotos reales de ingresos y, si se verifican en campo, los puntos
   normalizados para dibujar la ruta.
5. Auditoría con TalkBack y prueba en dispositivo real.
6. Integrar el módulo con Alertas para adjuntar la ubicación a la solicitud de ayuda.
