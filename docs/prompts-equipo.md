# Prompts por rol — Geo Connect ESPOCH

Cada integrante debe abrir un chat nuevo, pegar primero el **contexto** y luego su prompt.
Trabajar sobre `develop`, en rama `feature/*`, y abrir PR a `develop`.

---

## Contexto del proyecto (pegar primero)

```text
Proyecto: Geo Connect ESPOCH — app móvil Flutter/Dart de comunicación, orientación y
asistencia inclusiva para personas con necesidades de accesibilidad en el campus de la ESPOCH.
Asignatura: Redes Inalámbricas y Móviles · Carrera: Telemática.

Repo: https://github.com/camila236-code/geo_connect_espoch
Rama base de trabajo: develop. Toda entrega va en rama feature/* y se sube con Pull Request a develop.
Equipo: Camila Alvarado = arquitectura/UI/integración; Gabriela Arcos (Garcos22) = voz, accesibilidad y QA;
Luis Vizuete (vixzuz) = mapas, redes y Firebase.

Módulos acordados (nombres únicos):
1) TalkBoard Connect  2) Voz a texto  3) GeoESPOCH (incluye rutas peatonales)
4) Alertas  5) Configuración

Estado actual del código:
- Dependencias instaladas: flutter_map, latlong2, geolocator, flutter_tts, speech_to_text,
  firebase_core, cloud_firestore, firebase_messaging, connectivity_plus, go_router,
  hive, hive_flutter, path_provider.
- IMPORTANTE: este Flutter importa Material desde 'package:material_ui/material_ui.dart',
  NO desde 'package:flutter/material.dart'.
- Ya existen: docs/arquitectura.md, docs/ui.md, lib/main.dart (GoRouter),
  lib/widgets/home_menu.dart, lib/modules/talkboard/talkboard_page.dart,
  lib/services/tts_service.dart, lib/models/pictogram.dart.
- lib/modules/voice/voice_page.dart, lib/modules/geo/geo_page.dart y
  lib/modules/alerts/alerts_page.dart son SOLO placeholders: reemplázalos.
- Permisos Android ya agregados: INTERNET, ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION,
  RECORD_AUDIO, POST_NOTIFICATIONS, FOREGROUND_SERVICE.

Reglas:
- Responder en español. No inventar datos; marcar lo tentativo como "EJEMPLO - VALIDAR".
- No modificar main.dart, docs/arquitectura.md, docs/ui.md ni módulos de otros integrantes.
- Seguir la Guía de Elaboración de la ESPOCH y las guías editoriales de Camila Alvarado: tienen prioridad.
- No subir secretos, service accounts ni archivos privados de Firebase.
- Verificar con flutter analyze antes de abrir el PR.
```

---

## Prompt 3 — Luis Vizuete: GeoESPOCH y rutas

```text
Eres el responsable de mapas y redes. Trabaja en rama feature/geo partiendo de develop.
Entregable: docs/geo.md + código + PR a develop.

1) Crea docs/geo.md con:
   - Arquitectura del módulo: flutter_map + latlong2 + geolocator + connectivity_plus.
   - Inventario de lugares del campus ESPOCH en una tabla: nombre, categoría, latitud,
     longitud, descripción breve, acceso accesible (sí/no/parcial).
   - Incluye al menos: Facultad de Informática y Electrónica, Biblioteca, Aulas,
     Comedor, Administración. Marca las coordenadas como "EJEMPLO - VALIDAR" si no
     están verificadas en campo; NO inventes precisiones falsas.
   - Diseño de marcadores, ficha de lugar y capa de rutas peatonales (polylíneas).
   - Manejo de permisos de ubicación (fine/coarse) y mensaje si se niegan.
   - Estrategia offline: caché de tiles y datos con Hive/SQLite; qué se guarda y por cuánto tiempo.
   - Consideraciones de accesibilidad: Semantics, targets >=48dp, contraste, texto escalable.

2) Reemplaza lib/modules/geo/geo_page.dart por el mapa funcional:
   - FlutterMap con TileLayer de OpenStreetMap y marcadores desde un archivo de datos
     (por ejemplo lib/modules/geo/datos_campus.dart).
   - Botón "Mi ubicación" con geolocator y control de permisos/servicios desactivados.
   - Ficha del lugar al tocar un marcador, con nombre, descripción y coordenadas.
   - Rutas peatonales como PolylineLayer sobre el mapa.
   - Indicador de conectividad con connectivity_plus y aviso cuando no hay red.

3) Verifica con flutter analyze (0 errores) y sube:
   git checkout develop && git pull && git checkout -b feature/geo
   git add .
   git commit -m "feat: GeoESPOCH con mapa OSM, ubicacion y rutas"
   git push -u origin feature/geo
   Abre PR feature/geo -> develop.
```

---

## Prompt 4 — Luis Vizuete: Firebase y alertas

```text
Eres el responsable de Firebase y alertas. Trabaja en rama feature/firebase partiendo de develop.
Entregable: docs/firebase.md + código + PR a develop.

1) Crea docs/firebase.md con:
   - Arquitectura: Firebase Core + Firestore + Cloud Messaging + Connectivity Plus + Hive.
   - Modelo de datos: colecciones alertas y contactos, con campos y tipos.
   - Reglas de seguridad Firestore propuestas (lectura/escritura por contacto autorizado).
   - Flujo de alerta: redactar -> confirmar -> geolocalizar -> enviar -> estado
     (enviada / en cola / fallida) -> reintento al volver la red.
   - Diseño de notificación FCM y datos incluidos.
   - Tabla de métricas Wi-Fi vs datos móviles: latencia, consumo, fiabilidad,
     tamaño de payload. Dejar los valores como "Pendiente de medir".
   - Privacidad: consentimiento de ubicación, retención de alertas, no guardar secretos.

2) Reemplaza lib/modules/alerts/alerts_page.dart:
   - Formulario breve con motivo de ayuda, botón de confirmación y envío.
   - Obtener ubicación con geolocator; si falla, permitir enviar sin coordenadas y avisar.
   - Si no hay red (connectivity_plus), guardar la alerta en Hive y ponerla en cola;
     reenviar cuando vuelva la conexión.
   - Integrar Firestore y FCM. IMPORTANTE: firebase_options.dart aún no existe, por lo que
     en móvil usa Firebase.initializeApp() sin argumentos (google-services.json lo provee).
     No importes firebase_options.dart todavía.
   - Widgets con Semantics, botones >=48dp y mensajes claros de estado.

3) Código de reglas de seguridad de ejemplo dentro de docs/firebase.md, no en archivos
   accidentalmente ejecutables. NO subir service accounts ni claves privadas.

4) Verifica con flutter analyze (0 errores) y sube:
   git checkout develop && git pull && git checkout -b feature/firebase
   git add .
   git commit -m "feat: alertas con Firestore, FCM y cola offline"
   git push -u origin feature/firebase
   Abre PR feature/firebase -> develop.
```

---

## Prompt 5 — Gabriela Arcos: voz, pictogramas y accesibilidad

```text
Eres la responsable de voz y accesibilidad. Trabaja en rama feature/voz partiendo de develop.
Entregable: docs/voz-accesibilidad.md + código + PR a develop.

1) Crea docs/voz-accesibilidad.md con objetivo, diseño de interfaz, flujo de permisos
   RECORD_AUDIO, configuración de speech_to_text en es-ES, reutilización de
   lib/services/tts_service.dart, tabla del catálogo de pictogramas con origen/licencia,
   checklist WCAG 2.1 AA (1.4.3, 2.5.5, 3.3.2, 4.1.2, 1.4.4) y procedimiento TalkBack.

2) Reemplaza lib/modules/voice/voice_page.dart con STT real: iniciar/detener escucha,
   transcripción en tiempo real, campo editable, reproducir con TtsService,
   manejo de permiso denegado y Semantics en todos los controles.

3) Crea assets/pictograms/pictogramas.json con al menos 30 pictogramas en español,
   partiendo de los 12 ejemplos de docs/ui.md. Si no hay imágenes reales aún, documenta
   el pendiente; no inventes archivos binarios.

4) Commit en feature/voz y PR a develop. Verifica flutter analyze.
```

---

## Prompt 6 — Gabriela Arcos: QA y documento ESPOCH

```text
Eres la responsable de QA y del documento final según la guía de la ESPOCH.
Trabaja en rama feature/qa partiendo de develop. Entregable: docs/qa.md + PR a develop.

1) docs/qa.md: 15 casos de prueba en tabla (ID | Módulo | Caso | Pasos | Esperado |
   Prioridad | Tipo | Estado) cubriendo navegación, TalkBoard, voz, GeoESPOCH,
   alertas, conectividad Wi-Fi vs datos y accesibilidad (TalkBack, contraste, texto, 48dp).

2) Sección "Estructura del documento según Guía de Elaboración de la ESPOCH": portada,
   introducción, objetivos, marco teórico, metodología, diseño e implementación,
   resultados y pruebas, conclusiones, recomendaciones, bibliografía. Si no tienes la
   guía, marca cada sección como "PENDIENTE: completar con la Guía ESPOCH" y no inventes normas.

3) Matriz de trazabilidad: requisito del PDF -> caso de prueba -> módulo.
   No inventar resultados de pruebas no ejecutadas: marcar "Pendiente de ejecutar".

4) Commit en feature/qa y PR a develop.
```

---

## Prompt 7 — Camila Alvarado (integración final)

Se ejecuta al final, cuando estén `docs/arquitectura.md`, `docs/ui.md`,
`docs/voz-accesibilidad.md`, `docs/qa.md`, `docs/geo.md` y `docs/firebase.md` en `develop`.
Consiste en generar `docs/proyecto-final.md` y actualizar `README.md` unificando entregables.
