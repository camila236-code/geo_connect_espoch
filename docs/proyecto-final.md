# Geo Connect ESPOCH — Documento de entrega

**Institución:** Escuela Superior Politécnica de Chimborazo (ESPOCH)
**Facultad:** Informática y Electrónica
**Carrera:** Telemática
**Asignatura:** Redes Inalámbricas y Móviles
**Proyecto:** Geo Connect ESPOCH — plataforma móvil de comunicación, orientación y asistencia inclusiva
**Fecha de entrega:** 14 de diciembre de 2026
**Integrantes:** Camila (Cami), Gaby, Anónimo

---

## 1. Introducción

### 1.1 Contexto

Dentro de un campus universitario convive una población con necesidades muy distintas:
estudiantes con discapacidad auditiva, del habla, motriz o visual; personas con
discapacidad intelectual; adultos mayores; y estudiantes sin ninguna discapacidad que
simplemente no conocen el edificio al que deben llegar. Las soluciones actuales
(carteles, preguntar a un guardia, grupos de WhatsApp) dependen de que haya alguien
disponible o de que la persona pueda leer, hablar o desplazarse con facilidad.

### 1.2 Problema

No existe una herramienta única que permita, desde el teléfono:

1. Comunicarse cuando no se puede hablar.
2. Escribir cuando no se puede usar el teclado.
3. Ubicarse y llegar a un aula dentro de un edificio.
4. Pedir ayuda con la ubicación adjunta.
5. Ajustar la interfaz a necesidades visuales.

### 1.3 Justificación

El teléfono celular ya integra GPS, micrófono, altavoz y conectividad. Reunir esas
capacidades en una sola aplicación reduce la curva de aprendizaje, evita instalar cinco
apps distintas y permite un diseño consistente y accesible. El proyecto se alinea con el
**diseño universal**: las funciones no son exclusivas de un perfil, sino que sirven a
cualquier persona en un momento de necesidad.

---

## 2. Objetivos

### 2.1 Objetivo general

Desarrollar una aplicación móvil en Flutter para Android que integre comunicación
asistida, dictado, orientación en el campus, navegación interior y solicitud de ayuda con
ubicación, con criterios de accesibilidad verificables.

### 2.2 Objetivos específicos

1. Implementar cinco módulos funcionales desde una pantalla principal común.
2. Permitir la comunicación mediante pictogramas y voz sintetizada.
3. Convertir voz en texto editable en español (`es-ES`).
4. Mostrar el campus en un mapa y explicar paso a paso cómo llegar a un aula dentro de
   un edificio.
5. Enviar solicitudes de ayuda con ubicación, con cola local cuando no hay red.
6. Aplicar pautas de accesibilidad: etiquetas semánticas, objetivos táctiles grandes,
   contraste y texto escalable.

---

## 3. Alcance

### 3.1 Funcionalidades del enunciado

El documento del proyecto propone cinco funcionalidades. Todas están implementadas:

| # | Funcionalidad | Estado | Evidencia |
|---|---|---|---|
| 1 | Comunicación con pictogramas y voz (TalkBoard Connect) | Implementada | `lib/modules/talkboard/`, `docs/ui.md` |
| 2 | Conversión de voz a texto | Implementada | `lib/modules/voice/`, `docs/voz-accesibilidad.md` |
| 3 | Localización de edificios y rutas (GeoESPOCH) | Implementada | `lib/modules/geo/`, `docs/geo.md` |
| 4 | Solicitud de ayuda con ubicación | Implementada (Firebase pendiente de credenciales) | `lib/modules/alerts/`, `docs/firebase.md` |
| 5 | Configuración de accesibilidad | Implementada | `lib/modules/settings/` |

Además se añadieron dos funciones derivadas de la número 3, orientadas al diseño universal:

- **“Cómo llegar a un aula”**: navegación paso a paso dentro de un edificio.
- **Planos internos de la FIE**: fotos de los planos de evacuación (planta baja y segundo
  piso) con zoom, como referencia para ubicarse.

### 3.2 Fuera de alcance (trabajo futuro)

- Traducción automática español → Lengua de Señas Ecuatoriana (LSE): requiere contenido
  grabado y validado por una persona sorda o intérprete, y no cabe en el plazo.
- Reconocimiento de señas por cámara.
- Avatar 3D que reproduzca señas.
- Posicionamiento interior con BLE, Wi‑Fi fingerprinting o QR.
- Rutas automáticas con motores externos (OSRM/GraphHopper).

La justificación está en la sección 10.

---

## 4. Usuarios y perfiles

| Perfil | Necesidad | Módulo principal |
|---|---|---|
| Persona con discapacidad del habla (TEA, Down, parálisis cerebral, ELA, afasia) | Expresarse sin hablar | TalkBoard Connect |
| Persona con discapacidad motriz (tetraplejía, distrofia, artritis) | Escribir sin teclado | Voz a texto (también dentro de Alertas) |
| Persona sorda | Leer lo que otra persona dicta | Voz a texto |
| Estudiante nuevo, visitante, persona con baja visión | Ubicarse y llegar a un aula | GeoESPOCH |
| Cualquier persona en riesgo | Pedir ayuda rápido | Alertas |
| Todos | Ajustar texto, contraste y permisos | Configuración |

> Los módulos son apoyos funcionales, no diagnósticos ni tratamientos.

---

## 5. Marco tecnológico

| Capa | Tecnología | Versión |
|---|---|---|
| Framework | Flutter (Material 3) | 3.50 |
| Lenguaje | Dart | 3.13 |
| Navegación | `go_router` | 18.1.4 |
| Mapa | `flutter_map` + `latlong2` | 8.3.2 / 0.10.1 |
| Ubicación | `geolocator` | 14.0.1 |
| Red | `connectivity_plus` | 7.3.2 |
| Voz sintetizada | `flutter_tts` | 4.2.5 |
| Voz a texto | `speech_to_text` | 7.5.0 |
| Backend | Firebase Core / Firestore / Messaging | 5.2.0 / 7.2.0 / 17.1.0 |
| Persistencia local | Hive | 2.2.3 |

Se eligió Flutter por el requisito del enunciado y porque permite un solo código para
Android con acceso directo a los sensores del teléfono.

---

## 6. Arquitectura

### 6.1 Capas

```
UI (páginas y widgets)
   ↓
Servicios (TTS, alertas)  ←→  Modelos (Lugar, Pictograma, Aula…)
   ↓
Datos locales (assets, Hive)  /  Nube (Firestore, FCM)
```

- **UI:** una página por módulo, rutas declarativas con `go_router`.
- **Servicios:** lógica reutilizable, en especial `TtsService`, compartido por TalkBoard,
  Voz a texto y navegación interior.
- **Modelos:** clases inmutables con `const` donde es posible.
- **Datos:** catálogo de pictogramas en JSON, lugares del campus en Dart, alertas en
  Firestore con cola local.

### 6.2 Rutas

| Ruta | Pantalla |
|---|---|
| `/home` | Menú principal |
| `/talkboard` | Pictogramas |
| `/voice` | Dictado |
| `/map` | Mapa del campus |
| `/facultad/:lugar` | Bloques de la facultad (FIE) |
| `/facultad/:lugar/planos` | Planos internos de la FIE |
| `/bloque/:id` | Lista de aulas del bloque |
| `/bloque/:id/ingreso/:ingresoId` | Galería de fotos del ingreso |
| `/bloque/:id/aula/:aulaId` | Pasos para llegar al aula |
| `/help` | Alertas |
| `/settings` | Configuración |

### 6.3 Estructura de carpetas

```
lib/
  main.dart
  models/        lugar.dart, pictograma.dart, aula.dart
  services/      tts_service.dart, alerta_service.dart
  modules/
    talkboard/   talkboard_page.dart
    voice/       voice_page.dart
    geo/         geo_page.dart, datos_campus.dart, datos_aulas.dart,
                 facultad_page.dart, edificio_page.dart, ingreso_page.dart,
                 planos_fie_page.dart, aula_detalle_page.dart, plano_piso.dart
    alerts/      alerts_page.dart
    settings/    settings_page.dart
  widgets/       home_menu.dart, placeholder_page.dart
```

---

## 7. Desarrollo por módulo

### 7.1 Menú principal

Cinco tarjetas grandes (≥48 dp) con icono, título y descripción. Cada tarjeta tiene
`Semantics` para que TalkBack anuncie el destino.

### 7.2 TalkBoard Connect

- Cuadrícula de pictogramas por categoría (saludos, necesidades, campus, emociones).
- Frase acumulada visible en una franja superior.
- Botones **Reproducir** (TTS en español) y **Borrar**.
- Pensado para comunicación aumentativa y alternativa (CAA).
- Aviso en pantalla: los iconos son de apoyo y el catálogo está pendiente de validar.

### 7.3 Voz a texto

- Reconocimiento del sistema en `es-ES`, resultados parciales en tiempo real.
- Campo editable: el texto se puede corregir antes de usarlo.
- Estados visibles y anunciados: preparando, listo, escuchando, transcribiendo,
  sin permiso, error.
- Errores traducidos a lenguaje claro (sin red, micrófono ocupado, no se detectó voz…).
- **Integración con Alertas:** el botón *Dictar motivo* usa el mismo reconocimiento, de
  modo que quien no puede teclear sí puede describir su emergencia.

### 7.4 GeoESPOCH

- Mapa OpenStreetMap con marcadores de edificios y rutas peatonales.
- Ubicación del usuario con permisos explicados paso a paso.
- Indicador de conectividad (en línea / sin red).
- Ficha de cada lugar con categoría, accesibilidad y coordenadas.

**Navegación interior (“Cómo llegar a un aula”):**

El alcance del mapa se concentra en la **FIE**, que tiene varios bloques. La jerarquía es
Facultad → Bloque → Piso → Aula.

1. Desde la ficha de la FIE se abre la lista de **bloques**.
2. Cada bloque ofrece **Ver ingreso** (galería de fotos reales de la entrada) o **Aulas**.
3. Buscador por código o nombre dentro del bloque.
4. Pantalla del aula con:
   - paso actual, barra de progreso y total de pasos;
   - icono representativo (puerta, escalera, giro, aula);
   - botones **Anterior**, **Siguiente** y **Escuchar**;
   - audio del paso actual o de la ruta completa;
   - lista completa de pasos con marcas de los ya recorridos;
   - plano del piso con la ruta dibujada, cuando existe un plano validado.

**Galería de ingresos:** fotos de cada acceso para reconocerlo antes de llegar. Si aún no
hay foto, se muestra **“Foto pendiente”** en lugar de una imagen genérica; las fotos se
guardan en `assets/ingresos/` y se registran en `Ingreso.fotos`.

El GPS no se usa dentro del edificio: bajo techo pierde precisión. La guía es
instruccional y verificable, no depende de hardware adicional.

### 7.5 Alertas

- Motivo escrito o **dictado**.
- Confirmación explícita antes de enviar.
- Ubicación adjunta si está disponible.
- Estados: enviada, en cola sin red, reenvío pendiente.
- Cola local con reintento manual.
- Firestore + FCM preparados; requieren `google-services.json`.

### 7.6 Configuración

- Alto contraste.
- Tamaño de texto (factor 0.8×–2.0×).
- Acceso a permisos del sistema y aviso de privacidad.

---

## 8. Modelo de datos

### 8.1 Campus

```dart
class Lugar {
  final String nombre;
  final String categoria;
  final LatLng ubicacion;
  final String descripcion;
  final String accesible; // Sí / Parcial / No
}
```

### 8.2 Navegación interior

```dart
class Edificio {
  final String id;
  final String nombre;
  final String lugarCampus; // enlace con el marcador del mapa
  final String entrada;
  final List<Ingreso> ingresos;
  final List<Piso> pisos;
  final bool validado;
}

class Ingreso {
  final String id;
  final String titulo;
  final String descripcion;
  final List<String> fotos;   // vacío = "Foto pendiente"
}

class Piso {
  final int numero;
  final String nombre;
  final List<Aula> aulas;
  final String? planoAsset;   // null hasta tener plano validado
  final double aspectoPlano;
}

class Aula {
  final String id;
  final String codigo;        // el de la puerta
  final String nombre;
  final int pisoNumero;
  final List<Paso> pasos;
}

class Paso {
  final String texto;
  final IconData icono;
  final Offset? puntoPlano;   // normalizado 0.0–1.0
}
```

Las coordenadas del plano se guardan **normalizadas**, de modo que la ruta se dibuja
igual en cualquier resolución de pantalla.

### 8.3 Alertas (Firestore)

```
alertas/{id}
  motivo: string
  latitud: number | null
  longitud: number | null
  creadaEn: timestamp
  estado: "enviada" | "en_cola"
```

---

## 9. Accesibilidad

| Criterio | Implementación |
|---|---|
| Texto alternativo | `Semantics` en marcadores, botones y pasos |
| Anuncios dinámicos | `liveRegion` en cambios de paso y estado del dictado |
| Objetivos táctiles | ≥48 dp; botones principales de 52–80 dp |
| Contraste | Esquema Material 3 + opción de alto contraste |
| Texto escalable | `MediaQuery.textScalerOf` respetado; máximo configurable |
| No depender del color | Icono + texto en cada acción y estado |
| Audio | TTS en español para TalkBoard y pasos de la ruta |
| Entrada alternativa | Dictado en Voz a texto y en Alertas |

---

## 10. Pruebas y resultados

### 10.1 Verificación automática

| Prueba | Resultado |
|---|---|
| `flutter analyze` | Sin observaciones |
| `flutter test` | 15/15 en verde |
| Datos de aulas: códigos únicos y pasos no vacíos | Correcto |
| Enlace edificio ↔ lugar del campus | Correcto |
| Bloques e ingresos con ids únicos | Correcto |
| Assets de planos y fotos existentes en disco | Correcto |

### 10.2 Verificación manual en emulador (Android API 34)

| Caso | Resultado |
|---|---|
| Abrir la app y ver los cinco módulos | Correcto |
| Mapa carga y muestra marcadores | Correcto |
| Ficha de la FIE abre “Cómo llegar a un aula” | Correcto |
| Lista de aulas por piso y búsqueda | Correcto |
| Recorrido completo P1-3 (5 pasos) | Correcto |
| Botón Anterior deshabilitado en el paso 1 | Correcto |
| Último paso muestra “Llegaste al P1-3” | Correcto |
| Audio del paso en `es-ES` | Confirmado en logcat |
| Volver desde el detalle a la lista | Correcto |
| Planos de la FIE: planta baja y segundo piso con zoom | Correcto |

### 10.3 Pendiente

- Casos de prueba de QA (`docs/qa.md`) ejecutados por el equipo.
- Prueba con TalkBack en dispositivo físico.
- Prueba de envío real de alertas con Firebase configurado.
- Verificación en campo de coordenadas y recorridos.

---

## 11. Limitaciones y trabajo futuro

### 11.1 Datos de ejemplo

Los lugares, rutas y recorridos interiores están marcados **EJEMPLO - VALIDAR** en el
código y en la interfaz. Deben confirmarse caminando el campus antes de publicar.

### 11.2 Firebase

El proyecto no incluye `google-services.json`. La app arranca sin Firebase y encola las
alertas; al añadir el archivo basta ejecutar:

```bash
flutterfire configure --platforms=android
```

### 11.3 Planos de piso

La FIE entregó sus **planos de evacuación** de planta baja y segundo piso. Se muestran en
`/facultad/:lugar/planos` como referencia con zoom.

Limitaciones:

- Falta el plano del **primer piso**; la app lo indica en pantalla.
- Son mapas de evacuación, no planos arquitectónicos.
- No se dibuja una ruta sobre ellos: las posiciones no se verificaron en campo. El
  componente `PlanoPiso` sigue disponible para cuando exista un plano validado y puntos
  normalizados.

### 11.4 Lengua de señas

Quedó **fuera de alcance**. Se exploró un catálogo visual, pero se retiró porque:

- la LSE tiene gramática propia; unir palabras no equivale a traducir;
- no había videos ni imágenes con licencia ni validación de una persona sorda o
  intérprete, y no se quiso simular contenido;
- el tiempo restante se priorizó en la navegación interior y el QA.

No se implementó —ni se promete— traducción automática español → LSE, reconocimiento por
cámara ni avatar 3D: requieren modelos entrenados, contenido certificado y un tiempo que
excede el plazo.

### 11.5 Posicionamiento interior

BLE, Wi‑Fi fingerprinting o códigos QR requerirían hardware y un levantamiento que no
caben en el plazo. La guía paso a paso cubre la necesidad principal sin esa dependencia.

---

## 12. Conclusiones

1. La aplicación reúne las cinco funcionalidades del enunciado en un solo APK para
   Android, con una interfaz consistente y accesible.
2. La navegación interior demuestra que se puede guiar a un aula sin GPS ni hardware
   adicional, usando instrucciones verificables y audio.
3. La reutilización de servicios (TTS, reconocimiento de voz) redujo el esfuerzo y
   mantuvo una experiencia uniforme.
4. El proyecto deja una base clara para crecer: planos validados, Firebase en producción
   y contenido de lengua de señas certificado.
5. La principal deuda es la **validación en campo** de coordenadas y recorridos.

---

## 13. Referencias

- Flutter. *Flutter documentation*. https://docs.flutter.dev
- OpenStreetMap Foundation. *Tile usage policy*. https://operations.osmfoundation.org/policies/tiles/
- W3C. *Web Content Accessibility Guidelines (WCAG) 2.1*. https://www.w3.org/TR/WCAG21/
- Google. *Material Design 3 — Accessibility*. https://m3.material.io/foundations/accessible-design
- Firebase. *Cloud Firestore documentation*. https://firebase.google.com/docs/firestore
- Android Developers. *SpeechRecognizer*. https://developer.android.com/reference/android/speech/SpeechRecognizer

---

## 14. Anexos

### A. Comandos útiles

```bash
flutter analyze
flutter test
flutter run
flutter build apk --debug
```

### B. Documentación por módulo

- `docs/arquitectura.md`
- `docs/ui.md`
- `docs/voz-accesibilidad.md`
- `docs/geo.md`
- `docs/firebase.md`
- `docs/qa.md`
- `docs/prompts-equipo.md`

### C. Glosario

- **CAA:** comunicación aumentativa y alternativa.
- **LSE:** Lengua de Señas Ecuatoriana.
- **TTS:** text-to-speech (texto a voz).
- **STT:** speech-to-text (voz a texto).
- **FCM:** Firebase Cloud Messaging.
