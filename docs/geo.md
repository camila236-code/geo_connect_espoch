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

1. En el mapa se toca el marcador del edificio (hoy: Facultad de Informática).
2. Botón **“Cómo llegar a un aula”**.
3. Lista de aulas agrupada por piso, con buscador por código o nombre.
4. Pantalla del aula: paso a paso numerado, con icono, barra de progreso,
   botones **Anterior / Siguiente** y **Escuchar** (paso actual o ruta completa).
5. Si el piso tiene plano validado, se muestra arriba con la ruta dibujada.

### Archivos

| Archivo | Contenido |
|---|---|
| `lib/models/aula.dart` | `Edificio`, `Piso`, `Aula`, `Paso` |
| `lib/modules/geo/datos_aulas.dart` | Recorridos y buscadores por id/lugar |
| `lib/modules/geo/edificio_page.dart` | Lista de aulas y búsqueda |
| `lib/modules/geo/aula_detalle_page.dart` | Pasos, TTS y navegación |
| `lib/modules/geo/plano_piso.dart` | Plano con ruta (opcional) |

### Modelo de datos

- `Edificio`: id, nombre, `lugarCampus` (enlace con `datos_campus.dart`), entrada,
  `validado` y lista de `Piso`.
- `Piso`: número, nombre, aulas, `planoAsset` (opcional) y `aspectoPlano`.
- `Aula`: id, código, nombre, piso y lista de `Paso`.
- `Paso`: texto, icono y `puntoPlano` normalizado (0.0–1.0) sobre la imagen.

### Estado actual de los datos

> **EJEMPLO - VALIDAR**: los recorridos de la FIE son un borrador. Mientras
> `Edificio.validado` sea `false`, la app muestra un aviso visible en la lista y
> en el detalle. Hay que caminarlos en campo y corregir textos, pisos y códigos.

### Plano del piso (pendiente de asset)

El código de `PlanoPiso` ya está listo, pero no se activa hasta tener una imagen
validada. Para habilitarlo:

1. Guardar el plano en `assets/planos/fie_pb.png` (foto del letrero de
   evacuación o plano entregado por infraestructura).
2. Registrar la carpeta en `pubspec.yaml`.
3. Asignar `planoAsset` al `Piso` y añadir `puntoPlano` a cada `Paso`.
4. Marcar `validado: true` cuando los pasos también estén verificados.

### Accesibilidad

- Pasos en `Semantics(liveRegion: true)`, así TalkBack anuncia cada cambio.
- Botones de 52 dp y texto escalable.
- Icono + texto siempre juntos (no depende solo del color).
- Audio con el `TtsService` compartido (mismo que TalkBoard).

## 8. Pendientes para F3/F4

1. Verificar coordenadas, rutas y recorridos interiores en campo.
2. Implementar caché offline real (no solo el aviso).
3. Cálculo automático de rutas (OSRM/GraphHopper) o polylíneas definitivas.
4. Incorporar planos de piso validados y sus puntos normalizados.
5. Auditoría con TalkBack y prueba en dispositivo real.
6. Integrar el módulo con Alertas para adjuntar la ubicación a la solicitud de ayuda.
