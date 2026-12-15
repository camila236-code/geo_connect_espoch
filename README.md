# Geo Connect ESPOCH

Plataforma móvil de comunicación, orientación y asistencia inclusiva para la Escuela
Superior Politécnica de Chimborazo (ESPOCH).

Aplicación **Android** desarrollada en Flutter que reúne cinco módulos en una sola app:

| Módulo | Para quién | Qué hace |
|---|---|---|
| **TalkBoard Connect** | Personas con dificultad para hablar (CAA) | Pictogramas + frase + voz sintetizada |
| **Voz a texto** | Personas con dificultad motriz para escribir | Dictado en español, editable |
| **GeoESPOCH** | Todos los usuarios (diseño universal) | Mapa del campus, rutas y **cómo llegar a un aula** dentro de un edificio |
| **Alerta** | Todos | Contactos de confianza, SMS opcional con ubicación y correo manual. Se cancela al soltar dentro de Cancelar. |
| **Cuenta** | Todos | Sesión institucional simulada, ajustes de alerta y preferencias del mapa |

## Estado del proyecto

Entrega académica — **14 de diciembre de 2026**. Asignatura: Redes Inalámbricas y Móviles,
carrera de Telemática.

- `dart analyze` sin observaciones.
- `flutter test` en verde (89 pruebas).
- APK debug probado en emulador Android API 34 (`GeoConnect_API_34`); capturas en [`docs/evidencia/`](docs/evidencia/) y registro en [`docs/qa.md`](docs/qa.md).
- Cuenta permite simular el acceso institucional. Yankay y eLearning abren los portales oficiales dentro de la app.
- En **Cuenta → Alerta** se pueden guardar contactos y activar el envío real. Con permiso y servicio móvil Android intenta enviar SMS. Si falta el permiso, se requiere envío manual. El modo de prueba solo vibra. Queda pendiente validar la recepción en teléfonos físicos.
- La versión 1.2.5 incorpora rutas locales de OpenStreetMap, cambios de B44 y carné a pantalla completa. Las conexiones a edificios son aproximadas. Para regenerar la vista web de trayectos ejecuta `node tools/exportar-rutas.mjs` antes de `node tools/preparar-web.mjs`.

## Requisitos

- Flutter 3.50 (Dart 3.13) o superior.
- Android SDK con un emulador o dispositivo API 24+.
- La entrega se compila y se prueba en Android. El proyecto de iOS se conserva para una compilación futura.

## Ejecutar

```bash
flutter pub get
flutter run            # con un dispositivo/emulador conectado
```

Emulador recomendado (más liviano que API 35 en equipos de 8 GB):

```bash
flutter emulators --launch GeoConnect_API_34
```

Generar el APK de depuración:

```bash
flutter build apk --debug
# build/app/outputs/flutter-apk/app-debug.apk
```

## Estructura

```
lib/
  main.dart                 # rutas (go_router) y arranque de Firebase
  models/                   # Lugar, Pictograma, Aula/Edificio/Piso/Paso
  services/                 # TTS, alertas
  modules/
    talkboard/              # pictogramas y frase
    voice/                  # dictado (voz a texto)
    geo/                    # mapa, rutas y navegación interior
    alerts/                 # solicitud de ayuda
    settings/               # perfil, alerta y preferencias
  widgets/                  # navegación y componentes comunes
assets/
  pictograms/               # catálogo de pictogramas (JSON + PNG pendientes)
docs/                       # documentación técnica por módulo
test/                       # pruebas de widget y de datos
```

## Permisos Android

- `INTERNET`, `ACCESS_NETWORK_STATE`
- `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (mapa y alertas)
- `SEND_SMS` (envío opcional a contactos de confianza)
- `RECORD_AUDIO` (dictado y pictogramas con voz)
- `POST_NOTIFICATIONS` (alertas FCM)

Todos se solicitan en el momento de usar el módulo, no al abrir la app.

## Pruebas

```bash
flutter analyze
flutter test
```

## Documentación

- [`docs/arquitectura.md`](docs/arquitectura.md) — arquitectura, backlog y trazabilidad.
- [`docs/ui.md`](docs/ui.md) — navegación y modelo de pictogramas.
- [`docs/voz-accesibilidad.md`](docs/voz-accesibilidad.md) — dictado, TTS y accesibilidad.
- [`docs/geo.md`](docs/geo.md) — mapa, rutas y cómo llegar a un aula.
- [`docs/firebase.md`](docs/firebase.md) — alertas, Firestore y FCM.
- [`docs/qa.md`](docs/qa.md) — pruebas de aceptación (QA) y evidencia en [`docs/evidencia/`](docs/evidencia/).
- [`docs/proyecto-final.md`](docs/proyecto-final.md) — documento de entrega.

## Equipo

- **Camila (Cami)** — arquitectura, UI, GeoESPOCH, QA e integración.
- **Gaby** — módulo de voz y aseguramiento de calidad (no disponible en la fase final;
  sus tareas las asume Cami).
- **Anónimo** — módulo de alertas y Firebase (asumido por Cami por falta de contacto).

## Limitaciones conocidas

- Coordenadas, rutas y recorridos interiores marcados como **EJEMPLO - VALIDAR** hasta
  verificarlos en campo.
- Firebase sin proyecto configurado en este repositorio.
- Planos internos: solo hay **planta baja y segundo piso** de la FIE; falta el primer piso.
  Se muestran como referencia, sin ruta dibujada.
- Fotos de los ingresos: pendientes; la galería muestra “Foto pendiente”.
- Lengua de señas (LSE): **fuera de alcance**; requiere contenido grabado y validado por
  una persona sorda o intérprete.
