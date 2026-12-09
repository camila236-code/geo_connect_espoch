# Voz y accesibilidad — Geo Connect ESPOCH

**Responsable:** Gabriela Arcos · **Prompt:** 5 · **Estado:** módulo funcional en `feature/voz` · **Fecha:** 29/11/2026

## 1. Objetivo y relación con TalkBoard Connect

Este documento cubre el módulo **Voz a texto** (`lib/modules/voice/voice_page.dart`) y el **catálogo de pictogramas** que alimenta **TalkBoard Connect** (`assets/pictograms/pictogramas.json`).

Los dos módulos se complementan:

| Módulo | Entrada | Salida | Tecnología |
|---|---|---|---|
| TalkBoard Connect | Pictogramas | Voz (TTS) | `flutter_tts` vía `TtsService` |
| Voz a texto | Voz (STT) | Texto editable | `speech_to_text` |

La misma persona puede **dictar** con Voz a texto y **escuchar** la respuesta con TalkBoard Connect; por eso ambos comparten el servicio `lib/services/tts_service.dart` y la misma convención de accesibilidad (`Semantics`, objetivos ≥ 48 dp, texto escalable).

Objetivo específico del módulo de voz: permitir redactar sin escribir, con transcripción en tiempo real en español (`es-ES`), estado siempre visible y reproducción del texto resultante con la voz del sistema.

## 2. Diseño de interfaz

La pantalla es un `ListView` con este orden de lectura (de arriba abajo):

```text
AppBar: "Voz a texto" + botón Volver al menú
├─ Encabezado: "Dicta y convierte tu voz en texto"        (Semantics header)
├─ Tarjeta de estado                                       (Semantics liveRegion)
├─ TextField "Transcripción" (4–8 líneas, editable)
├─ Botón grande de micrófono (80 dp): Iniciar / Detener dictado
├─ Fila: [Reproducir]  [Limpiar]   (56 dp cada uno)
├─ Tarjeta de permiso (solo si falta RECORD_AUDIO)
└─ Tarjeta informativa (privacidad y uso de red)
```

### Estados visibles

| Estado | Texto | Icono | Color |
|---|---|---|---|
| `iniciando` | Preparando micrófono… | reloj de arena | gris (`outline`) |
| `listo` | Listo para dictar | micrófono | primario (teal) |
| `escuchando` | Escuchando… habla ahora | ecualizador | rojo (`error`) |
| `transcribiendo` | Transcribiendo… | sincronizar | naranja `#EF6C00` |
| `sinPermiso` | Sin permiso de micrófono | micrófono tachado | rojo (`error`) |
| `error` | Mensaje traducido del código de error | alerta | rojo (`error`) |

El estado **nunca** se comunica solo por color: siempre hay icono + texto, y el bloque se anuncia como región viva (`Semantics(liveRegion: true)`).

### Comportamiento

- **Iniciar dictado**: detiene cualquier TTS en curso (evita realimentación), guarda el texto ya escrito como prefijo y abre la escucha con resultados parciales.
- **Detener dictado**: llama a `stop()` y pasa a *Transcribiendo…* hasta recibir el resultado final.
- **Transcripción en tiempo real**: cada resultado parcial actualiza el `TextField`, que sigue siendo editable a mano.
- **Reproducir**: reutiliza `TtsService.hablar()` con el texto del campo; si está vacío, muestra aviso y no invoca el TTS.
- **Limpiar**: cancela la escucha, vacía el campo y vuelve a *Listo*.
- Al salir de la pantalla se llama a `_stt.cancel()` y `_tts.dispose()`.

### Objetivos táctiles

| Control | Alto mínimo | Criterio |
|---|---|---|
| Botón de micrófono | 80 dp | ≥ 48 dp (WCAG 2.5.5) |
| Reproducir / Limpiar | 56 dp | ≥ 48 dp |
| Botón Volver (AppBar) | 48 dp (estándar Material) | ≥ 48 dp |

## 3. Flujo de permiso `RECORD_AUDIO` en Android 13+

`speech_to_text` solicita el permiso en tiempo de ejecución al llamar a `initialize()`. La app **no** declara ni pide permisos por su cuenta: solo usa el resultado.

```text
Primera pulsación / apertura del módulo
        │
        ▼
initialize()  ──► Android muestra el diálogo de RECORD_AUDIO
        │
        ├── Concedido ──► initialize() = true  ──► estado "Listo para dictar"
        │
        ├── Denegado  ──► initialize() = false / onError "error_permission"
        │                 ├─ estado "Sin permiso de micrófono"
        │                 ├─ SnackBar: "Sin permiso de micrófono…" + acción "Configuración"
        │                 └─ tarjeta persistente "Abrir Configuración"
        │
        └── Denegado para siempre (Android 11+)
                          └─ el diálogo ya no se muestra: solo queda ir a Ajustes
```

Notas por versión:

- **Android 6–12**: el diálogo del sistema aparece en cada solicitud mientras no se marque "No volver a preguntar".
- **Android 13+ (API 33)**: `RECORD_AUDIO` sigue siendo un permiso normal de tiempo de ejecución; el cambio de 13 es que los permisos de **notificaciones** (`POST_NOTIFICATIONS`) y de **medios** (`READ_MEDIA_AUDIO`) se separaron, pero **no** afectan al dictado. El proyecto ya declara `POST_NOTIFICATIONS` para el módulo de Alertas.
- **Android 11+ (API 30)**: la visibilidad de paquetes exige declarar el servicio de reconocimiento. Por eso `android/app/src/main/AndroidManifest.xml` incluye:

```xml
<queries>
  <intent>
    <action android:name="android.speech.RecognitionService"/>
  </intent>
</queries>
```

- La navegación a Configuración usa `go_router` (`context.go('/settings')` / `GoRouter.of(context).go('/settings')`), tal como pide el diseño. La pantalla de Configuración es la de la app; abrir los Ajustes del sistema queda como mejora pendiente (requiere `permission_handler` o un canal nativo).

## 4. Configuración y errores de `speech_to_text` (`es-ES`)

### Configuración usada

```dart
await _stt.listen(
  onResult: ...,
  listenOptions: SpeechListenOptions(
    localeId: 'es-ES',
    listenFor: const Duration(seconds: 30),
    pauseFor: const Duration(seconds: 3),
    partialResults: true,   // transcripción en tiempo real
    cancelOnError: true,
    listenMode: ListenMode.dictation,
  ),
);
```

- `localeId: 'es-ES'` fija español de España. Si el equipo no lo tiene, el sistema puede caer a otro locale español; conviene validarlo con `await _stt.locales()` antes de una entrega (mejora pendiente).
- `partialResults: true` es lo que permite mostrar el texto mientras la persona habla.
- `pauseFor` de 3 s cierra la escucha tras una pausa; `listenFor` de 30 s pone un techo por sesión.
- En `speech_to_text` 7.5.0, `listenFor`, `pauseFor`, `localeId`, `partialResults` y `cancelOnError` están **deprecados** como parámetros directos de `listen()`: deben ir dentro de `SpeechListenOptions`.

### Errores traducidos

| Código (`errorMsg`) | Mensaje mostrado | ¿Permanente? |
|---|---|---|
| `error_permission` | Permiso de micrófono denegado | Sí |
| `error_no_match` | No se entendió lo que dijiste | No |
| `error_network`, `error_network_timeout`, `error_server`, `error_server_disconnected`, `error_too_many_requests` | Sin conexión con el servicio de voz | No |
| `error_busy` | El micrófono está ocupado por otra aplicación | No |
| `error_speech_timeout` | No se detectó voz | No |
| `error_language_not_supported`, `error_language_unavailable` | El idioma español no está disponible en este equipo | Sí |
| `error_audio_error` | Error de audio del micrófono | No |
| otro | No se pudo reconocer la voz | Según `permanent` |

En errores permanentes distintos del permiso se muestra un SnackBar y se permite seguir editando el texto a mano: el campo **nunca** se bloquea.

## 5. Reutilización de `tts_service.dart`

El módulo **no** crea un segundo servicio de voz. Instancia el existente:

```dart
final TtsService _tts = TtsService();

// Reproducir
await _tts.hablar(texto);

// Antes de escuchar (evita realimentación)
await _tts.detener();

// Al salir
_tts.dispose();
```

`TtsService` ya configura `es-ES`, velocidad 0.45, volumen 1.0 y tono 1.0 en `inicializar()`, y `hablar()` ignora textos vacíos. Cualquier cambio de voz (velocidad, idioma) debe hacerse **solo** en `tts_service.dart` para que TalkBoard Connect y Voz a texto suenen igual.

> **No modificar** `lib/services/tts_service.dart` en esta rama: es propiedad de la integración (Camila Alvarado).

## 6. Catálogo de pictogramas

Archivo: `assets/pictograms/pictogramas.json` · declarado en `pubspec.yaml` (`assets: - assets/pictograms/`) · modelo `Pictograma.fromJson` (`lib/models/pictogram.dart`).

> **EJEMPLO - VALIDAR**: el catálogo parte de los 12 ejemplos de `docs/ui.md` (con etiquetas corregidas) y se amplía a 45 entradas del campus. La selección final y la revisión con usuarios corresponde a Gabriela Arcos + Camila Alvarado.

### Tabla del catálogo

| id | etiqueta | categoría | asset | color |
|---|---|---|---|---|
| p01 | Hola | saludos | `assets/pictograms/hola.png` | `#2196F3` |
| p02 | Gracias | saludos | `assets/pictograms/gracias.png` | `#4CAF50` |
| p03 | Por favor | cortesia | `assets/pictograms/por_favor.png` | `#66BB6A` |
| p04 | Buenos días | saludos | `assets/pictograms/buenos_dias.png` | `#FFB300` |
| p05 | Buenas tardes | saludos | `assets/pictograms/buenas_tardes.png` | `#FB8C00` |
| p06 | Adiós | saludos | `assets/pictograms/adios.png` | `#7E57C2` |
| p07 | Perdón | cortesia | `assets/pictograms/perdon.png` | `#AB47BC` |
| p08 | Sí | respuestas | `assets/pictograms/si.png` | `#8BC34A` |
| p09 | No | respuestas | `assets/pictograms/no.png` | `#E91E63` |
| p10 | Tal vez | respuestas | `assets/pictograms/tal_vez.png` | `#FFA726` |
| p11 | Bien | estados | `assets/pictograms/bien.png` | `#43A047` |
| p12 | Mal | estados | `assets/pictograms/mal.png` | `#E53935` |
| p13 | No entiendo | comunicacion | `assets/pictograms/no_entiendo.png` | `#5C6BC0` |
| p14 | Repite, por favor | comunicacion | `assets/pictograms/repite.png` | `#3F51B5` |
| p15 | Más despacio | comunicacion | `assets/pictograms/mas_despacio.png` | `#3949AB` |
| p16 | ¿Dónde está? | preguntas | `assets/pictograms/donde_esta.png` | `#00897B` |
| p17 | Espera | acciones | `assets/pictograms/espera.png` | `#FDD835` |
| p18 | Agua | necesidades | `assets/pictograms/agua.png` | `#00BCD4` |
| p19 | Comida | necesidades | `assets/pictograms/comida.png` | `#FF9800` |
| p20 | Baño | necesidades | `assets/pictograms/bano.png` | `#9C27B0` |
| p21 | Medicina | salud | `assets/pictograms/medicina.png` | `#26A69A` |
| p22 | Dolor | salud | `assets/pictograms/dolor.png` | `#FF5722` |
| p23 | Enfermería | salud | `assets/pictograms/enfermeria.png` | `#EF5350` |
| p24 | Ayuda | emergencia | `assets/pictograms/ayuda.png` | `#F44336` |
| p25 | Emergencia | emergencia | `assets/pictograms/emergencia.png` | `#D32F2F` |
| p26 | Llamar | emergencia | `assets/pictograms/llamar.png` | `#C62828` |
| p27 | Seguridad | emergencia | `assets/pictograms/seguridad.png` | `#B71C1C` |
| p28 | Clase | campus | `assets/pictograms/clase.png` | `#3F51B5` |
| p29 | Biblioteca | campus | `assets/pictograms/biblioteca.png` | `#009688` |
| p30 | Laboratorio | campus | `assets/pictograms/laboratorio.png` | `#795548` |
| p31 | Comedor | campus | `assets/pictograms/comedor.png` | `#FF7043` |
| p32 | Administración | campus | `assets/pictograms/administracion.png` | `#546E7A` |
| p33 | Rectorado | campus | `assets/pictograms/rectorado.png` | `#455A64` |
| p34 | Aulas | campus | `assets/pictograms/aulas.png` | `#5E35B1` |
| p35 | Facultad de Informática y Electrónica | campus | `assets/pictograms/fie.png` | `#1E88E5` |
| p36 | Secretaría | campus | `assets/pictograms/secretaria.png` | `#6D4C41` |
| p37 | Entrada principal | campus | `assets/pictograms/entrada.png` | `#00838F` |
| p38 | Silla de ruedas | accesibilidad | `assets/pictograms/silla_ruedas.png` | `#1565C0` |
| p39 | Rampa | accesibilidad | `assets/pictograms/rampa.png` | `#0277BD` |
| p40 | Ascensor | accesibilidad | `assets/pictograms/ascensor.png` | `#0288D1` |
| p41 | Baño accesible | accesibilidad | `assets/pictograms/bano_accesible.png` | `#00838F` |
| p42 | Paradero de bus | transporte | `assets/pictograms/paradero.png` | `#F9A825` |
| p43 | Estacionamiento | transporte | `assets/pictograms/estacionamiento.png` | `#6D4C41` |
| p44 | Profesor | personas | `assets/pictograms/profesor.png` | `#3949AB` |
| p45 | Compañero | personas | `assets/pictograms/companero.png` | `#5C6BC0` |

### Origen, licencia y atribución

- **Origen previsto:** [ARASAAC](https://arasaac.org) — Centro Aragonés para la Comunicación Aumentativa y Alternativa.
- **Autor de los pictogramas:** Sergio Palao.
- **Titularidad:** Gobierno de Aragón (España).
- **Licencia:** Creative Commons **BY-NC-SA 4.0** (atribución, no comercial, compartir igual).
- **Atribución exacta a incluir** en la app y en el documento final:

```text
Pictogramas: Sergio Palao. Origen: ARASAAC (https://arasaac.org).
Licencia: CC (BY-NC-SA). Propiedad: Gobierno de Aragón.
```

> **Advertencia de licencia:** BY-NC-SA **prohíbe el uso comercial**. Si en el futuro la app se distribuye con fines comerciales, habrá que sustituir el catálogo o negociar permiso. Para uso académico (ESPOCH) es válido manteniendo la atribución y compartiendo igual.

### Assets pendientes

- Los **PNG no existen todavía**: el JSON declara la ruta esperada, pero no se crearon binarios falsos. Hasta que se incorporen los originales de ARASAAC (descarga manual con atribución), la UI debe usar el icono/etiqueta como respaldo y **no** asumir que `Image.asset` funcionará.
- Nombres de archivo en minúsculas y sin tildes (`bano.png`, `perdon.png`) para evitar problemas entre Windows/Android/iOS.
- `TalkBoardPage` mantiene por ahora su lista de 12 pictogramas en código; **cargar el JSON** es una tarea de integración con Camila Alvarado (no se modificó su módulo en esta rama).
- Validar con usuarios qué pictogramas del campus hacen falta de verdad antes de fijar los 45.

## 7. Checklist WCAG 2.1 AA

| Criterio | Nivel | Cómo se cumple | Evidencia |
|---|---|---|---|
| **1.4.3** Contraste (mínimo) | AA | Texto de estado y botones usan colores del tema sobre fondos claros; el rojo de "escuchando" se refuerza con texto e icono. Verificar 4.5:1 con herramienta antes de la entrega. | Tarjeta de estado, botones |
| **2.5.5** Tamaño del objetivo | AAA (adoptado) | Micrófono 80 dp; Reproducir/Limpiar 56 dp; botón Volver 48 dp. | `SizedBox(height: …)` |
| **3.3.2** Etiquetas o instrucciones | A | `TextField` con `labelText`/`hintText`; estados con texto explícito; tarjeta de permiso explica qué hacer. | `InputDecoration`, tarjeta |
| **4.1.2** Nombre, función, valor | A | `Semantics(button: true, toggled:, label:, hint:)` en micrófono; `Semantics(label:)` en Reproducir/Limpiar; `liveRegion` en el estado. | `voice_page.dart` |
| **1.4.4** Cambio de tamaño del texto | AA | Tipografía desde `Theme.of(context).textTheme`; sin alturas fijas de texto; probar a 200 % sin recortes. | `textTheme`, `ListView` |

Complementarios: **1.4.1** (no depender solo del color), **2.4.3** (orden de foco lógico de arriba abajo), **2.4.6** (encabezado con `Semantics(header: true)`).

## 8. Pruebas manuales con TalkBack

Requisitos: dispositivo Android real con TalkBack activo y el idioma del sistema en español.

1. **Activar TalkBack**: Ajustes → Accesibilidad → TalkBack → Activar. Recorrer la pantalla de inicio de la app para confirmar que anuncia los 5 botones.
2. **Entrar a Voz a texto** desde el menú: TalkBack debe leer "Voz a texto" y el botón Volver.
3. **Orden de foco**: deslizar hacia la derecha y comprobar el orden encabezado → estado → campo → micrófono → Reproducir → Limpiar.
4. **Estado inicial**: debe anunciarse "Estado del dictado: Listo para dictar" (región viva).
5. **Permiso concedido**: pulsar "Iniciar dictado", aceptar el diálogo del sistema y verificar que el estado pasa a "Escuchando… habla ahora" y que el texto aparece mientras se habla.
6. **Permiso denegado**: desinstalar/reinstalar o revocar el permiso en Ajustes, pulsar "Iniciar dictado" y comprobar:
   - estado "Sin permiso de micrófono";
   - SnackBar con acción "Configuración" que navega a `/settings`;
   - tarjeta persistente "Abrir Configuración" alcanzable con foco.
7. **Detener**: pulsar "Detener dictado" y confirmar el paso por "Transcribiendo…" hasta "Listo para dictar".
8. **Edición manual**: escribir en el campo y verificar que TalkBack anuncia "Transcripción editable" y el contenido.
9. **Reproducir**: pulsar "Reproducir" y oír el texto con voz `es-ES`; con el campo vacío debe anunciarse el aviso y no reproducir nada.
10. **Limpiar**: pulsar "Limpiar" y confirmar que el campo queda vacío y el estado vuelve a "Listo".
11. **Texto al 200 %**: Ajustes → Pantalla → Tamaño de fuente al máximo; repetir los pasos 3–10 sin recortes ni solapamientos.
12. **Objetivos táctiles**: con "Mostrar objetivos táctiles" activado en Opciones de desarrollador, confirmar que los botones miden ≥ 48 dp.

> Registrar resultado y fecha en `docs/qa.md` (Prompt 6). No marcar como aprobado nada que no se haya probado en dispositivo real.

## 9. Integración y pendientes

**Cambios de esta rama:**

- `lib/modules/voice/voice_page.dart` — módulo STT funcional (reemplaza el placeholder).
- `assets/pictograms/pictogramas.json` — catálogo de 45 pictogramas.
- `pubspec.yaml` — declara `assets/pictograms/`.
- `android/app/src/main/AndroidManifest.xml` — `<queries>` de `android.speech.RecognitionService`.
- `pubspec.yaml` — `environment.sdk` ajustado de `^3.14.0` a `^3.13.0` para compilar con el Flutter 3.47.6 del equipo (Dart 3.13.5); sigue aceptando Dart 3.14+.
- `lib/modules/alerts/alerts_page.dart` — botón **Dictar motivo** que reutiliza `speech_to_text` para describir la emergencia sin teclado (integración Voz a texto ↔ Alertas).

**Pendientes:**

1. Incorporar los PNG de ARASAAC con su atribución y validar la selección con usuarios.
2. Cargar `pictogramas.json` en TalkBoard Connect (integración con Camila Alvarado).
3. Verificar disponibilidad real de `es-ES` con `_stt.locales()` y ofrecer alternativa si falta.
4. Botón "Abrir Ajustes del sistema" para permisos denegados permanentemente.
5. Ejecutar la prueba manual con TalkBack y volcar resultados en `docs/qa.md`.
