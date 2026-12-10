# UI y navegación — Geo Connect ESPOCH

**Responsable:** Camila Alvarado · **Prompt:** 2 · **Estado:** prototipo inicial

## 1. Árbol de widgets y rutas

```text
GeoConnectApp (MaterialApp.router, tema en lib/theme/app_theme.dart)
└─ GoRouter
   ├─ /home        → HomeMenu (encabezado de marca + 5 módulos + accesos rápidos)
   ├─ /talkboard   → TalkBoardPage (cuadrícula + frase + TTS)
   ├─ /voice       → VoicePage (STT)
   ├─ /map         → GeoPage (OSM)
   ├─ /map25d      → Campus25dPage (MapLibre)
   ├─ /qr          → QrScannerPage (bloque y piso)
   ├─ /facultad/:lugar            → FacultadPage (bloques de la FIE)
   ├─ /facultad/:lugar/planos     → PlanosFiePage (PB, P1, P2)
   ├─ /bloque/:id                 → EdificioPage (aulas del bloque)
   ├─ /bloque/:id/aula/:aulaId    → AulaDetallePage (pasos)
   ├─ /bloque/:id/ingreso/:id     → IngresoPage (galería)
   ├─ /help        → AlertsPage
   └─ /settings    → SettingsPage
```

## 2. Identidad visual

**Archivos:** `lib/theme/app_theme.dart`, `assets/branding/`.

- Color institucional **teal** (`#00695C`) con acento cian (`#26C6DA`) y un acento por
  módulo; el resto del sistema es neutro para no competir con el contenido.
- Tipografía del sistema (Roboto), títulos en `w700`, cuerpo con altura de línea 1.35.
- Tarjetas de 20 dp de radio, borde `#D8E0DE`, sin elevación; botones de 16 dp y 52 dp de alto.
- **Marca:** pin de mapa con rosa de los vientos. `logo.png` (icono de app y encabezado),
  `logo_mark.png` (marca blanca para fondos oscuros) y splash teal con la marca al centro.
- Icono de lanzador generado en todos los `mipmap-*`; etiqueta de Android:
  “Geo Connect ESPOCH”.

## 3. Accesibilidad aplicada

- **Configuración → Alto contraste** y **Tamaño de texto (0.9x–1.6x)** se guardan con
  Hive (`lib/theme/ajustes.dart`) y se aplican en vivo a toda la app mediante
  `MediaQuery.textScaler` y una variante de alto contraste del tema.
- Objetivos táctiles mínimos de 48 dp (78 dp en las tarjetas del menú).
- El mapa usa teselas locales (`assets/tiles/`) para la zona del campus, así que
  sigue visible sin conexión.

## 4. Modelo de pictograma

```dart
class Pictograma {
  final String id;
  final String etiqueta;
  final String categoria;
  final String asset;
  final Color color;
}
```

### Ejemplo de datos (`assets/pictograms/pictogramas.json`)

> Ejemplos marcados como **EJEMPLO - VALIDAR**; el catálogo definitivo lo aporta Gabriela Arcos.

```json
[
  {"id":"p01","etiqueta":"Hola","categoria":"saludos","asset":"hola.png","color":"#2196F3"},
  {"id":"p02","etiqueta":"Gracias","categoria":"saludos","asset":"gracias.png","color":"#4CAF50"},
  {"id":"p03","etiqueta":"Ayuda","categoria":"emergencia","asset":"ayuda.png","color":"#F44336"},
  {"id":"p04","etiqueta":"Agua","categoria":"necesidades","asset":"agua.png","color":"#00BCD4"},
  {"id":"p05","etiqueta":"Comida","categoria":"necesidades","asset":"comida.png","color":"#FF9800"},
  {"id":"p06","etiqueta":"Baño","categoria":"necesidades","asset":"bano.png","color":"#9C27B0"},
  {"id":"p07","etiqueta":"Clase","categoria":"campus","asset":"clase.png","color":"#3F51B5"},
  {"id":"p08","etiqueta":"Biblioteca","categoria":"campus","asset":"biblioteca.png","color":"#009688"},
  {"id":"p09","etiqueta":"Laboratorio","categoria":"campus","asset":"laboratorio.png","color":"#795548"},
  {"id":"p10","etiqueta":"Sí","categoria":"respuestas","asset":"si.png","color":"#8BC34A"},
  {"id":"p11","etiqueta":"No","categoria":"respuestas","asset":"no.png","color":"#E91E63"},
  {"id":"p12","etiqueta":"Dolor","categoria":"emergencia","asset":"dolor.png","color":"#FF5722"}
]
```

## 5. Código de referencia

El archivo `lib/modules/talkboard/talkboard_page.dart` implementa:

- cuadrícula de pictogramas con `Wrap`;
- frase acumulada en una tarjeta;
- botón **Reproducir frase** usando `flutter_tts`;
- botón **Borrar** y control de errores de TTS.

## 6. Checklist de accesibilidad

- [x] Botones táctiles ≥ 48 dp.
- [x] `Semantics` con etiqueta en cada botón del menú.
- [x] Contraste alto (teal sobre blanco).
- [x] Texto escalable (`MediaQuery.textScalerOf` respetado por Material).
- [x] Iconos + texto, nunca solo iconos.
- [ ] Modo alto contraste (pendiente Configuración).
- [ ] Auditoría con TalkBack (pendiente Gabriela Arcos).

## 7. Pruebas de widget sugeridas

1. Tocar 3 pictogramos → la frase contiene las 3 etiquetas en orden.
2. Tocar “Borrar” → la frase queda vacía.
3. Tocar “Reproducir frase” con frase vacía → no lanza TTS y muestra aviso.
