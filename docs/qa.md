# Pruebas de aceptación (QA) — Geo Connect ESPOCH

**Responsable:** Cami (QA asumido por el equipo) · **Estado:** en ejecución

Lista para recorrer la app y dejar evidencia. Se ejecuta en **emulador Android**
(`GeoConnect_API_34`) y, cuando haga falta, en teléfono físico.

> **Nota:** Gaby no puede participar en la fase final. El QA lo asume Cami. Lo que no se
> pueda probar en emulador (micrófono real, TalkBack, GPS físico) se marca **“Pendiente en
> dispositivo”**, no se da por aprobado.

---

## 1. Cómo se ejecuta

```powershell
flutter emulators --launch GeoConnect_API_34
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
flutter build apk --debug
& $adb install -r build\app\outputs\flutter-apk\app-debug.apk
& $adb shell am start -n com.example.geo_connect_espoch/.MainActivity
```

Captura de evidencia:

```powershell
& $adb exec-out screencap -p > docs\evidencia\<paso>.png
```

Estados posibles: **✔** funciona · **✘** falla · **—** no aplica · **⏳** pendiente en
dispositivo real.

---

## 2. Lista de comprobación

### 2.1 Menú principal

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 1 | Abrir la app | Se ven **5 tarjetas**: TalkBoard, Voz a texto, GeoESPOCH, Alertas, Configuración | ✔ | `docs/evidencia/01_menu_principal.png` |
| 2 | Girar el teléfono | La pantalla no se rompe ni se superpone | ⏳ | Pendiente rotación en dispositivo |
| 3 | Tocar cada tarjeta y volver | Siempre se regresa al menú | ✔ | Verificado en emulador en los 5 módulos |

### 2.2 TalkBoard — Pictogramas

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 4 | Tocar 3 pictogramas | Aparecen en la franja superior formando una frase | ✔ | `docs/evidencia/05_talkboard_frase.png` |
| 5 | Tocar **Reproducir frase** | Se escucha la frase en español | ⏳ | Pendiente audio en dispositivo físico |
| 6 | Tocar **Borrar** | La frase queda vacía | ✔ | Verificado en `test/talkboard_test.dart` |
| 7 | Tocar **Reproducir** sin pictogramas | Avisa “Primero elige un pictograma” | ✔ | Verificado en `test/talkboard_test.dart` |

**Revisión de contenido:** ¿los 45 pictogramas del catálogo JSON cubren necesidades básicas? Anotar propuestas:

```
Catálogo ampliado a 45 pictogramas en pictogramas.json con filtros por categoría,
chips eliminables, botón "Último" y "Detener". Faltan las imágenes PNG validadas.
```

### 2.3 Voz a texto

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 8 | Abrir Voz a texto y aceptar el micrófono | El permiso se explica antes de pedirlo | ✔ | `docs/evidencia/08_voz_a_texto.png` |
| 9 | Decir una frase corta | El texto aparece en el campo y se puede editar | ⏳ | Pendiente micrófono en dispositivo físico |
| 10 | Hablar sin parar 5 segundos | El texto se sigue agregando | ⏳ | Pendiente micrófono en dispositivo físico |
| 11 | Negar el permiso | La app explica qué hacer, no se cierra | ⏳ | Pendiente validación manual de denegación |

> Micrófono real: **⏳ pendiente en dispositivo físico**.

### 2.4 Alertas

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 12 | Abrir Alertas | Se ven los motivos y el botón **Dictar motivo** | ✔ | `docs/evidencia/12_alertas.png` |
| 13 | Tocar **Dictar motivo** y hablar | El motivo se escribe en el campo | ⏳ | Pendiente micrófono en dispositivo físico |
| 14 | Enviar sin escribir motivo | Avisa que falta el motivo | ⏳ | Pendiente prueba interactiva en dispositivo |
| 15 | Enviar con motivo (sin internet) | Queda **en cola** y se puede reintentar | ⏳ | Lógica implementada en Hive; pendiente prueba en dispositivo |
| 16 | Enviar con internet | Confirma el envío | ⏳ | Sin `google-services.json` |

> Sin `google-services.json`, el envío real queda **⏳ pendiente**.

### 2.5 GeoESPOCH y FIE

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 17 | Abrir GeoESPOCH y aceptar la ubicación | El mapa carga y se ve el punto azul | ✔ | `docs/evidencia/17_geoespoch_mapa.png` |
| 18 | Tocar el marcador de la **FIE** | Se abre la ficha con la descripción | ✔ | `docs/evidencia/18_fie_ficha.png` |
| 19 | Tocar **Cómo llegar a un aula** | Se ven los **3 bloques** de la FIE | ✔ | `docs/evidencia/19_fie_bloques.png` (corregido bug de decodificación URI) |
| 20 | Tocar **Planos de la FIE** | Se ven planta baja y segundo piso; falta el primero | ✔ | `docs/evidencia/20_fie_planos.png` |
| 21 | Abrir un plano y pellizcar | La imagen se acerca y se aleja | ⏳ | `InteractiveViewer` verificado en código; pendiente gesto multi-touch en físico |
| 22 | Tocar **Ver ingreso** en Bloque 1 | Galería con “Foto pendiente” (aún no hay fotos) | ✔ | `docs/evidencia/22_fie_ingreso.png` |
| 23 | Tocar **Aulas** en Bloque 1 | Lista por piso: Planta baja y Primer piso | ✔ | `docs/evidencia/23_fie_aulas.png` |
| 24 | Buscar “P1-3” | El buscador filtra el aula | ✔ | Verificado en `Bloque 1` (`docs/evidencia/23_fie_aulas.png`) |
| 25 | Abrir el aula P1-3 | Pasos numerados y barra de progreso | ✔ | `docs/evidencia/25_fie_aula_pasos.png` (corregida ruta `/edificio/` → `/bloque/`) |
| 26 | Tocar **Escuchar** | Se oye el paso en español | ⏳ | Pendiente audio en dispositivo físico |
| 27 | Avanzar hasta el último paso | Dice “Llegaste…”; **Siguiente** se desactiva | ✔ | `docs/evidencia/27_fie_aula_llegaste.png` |
| 28 | Activar modo avión | El mapa avisa que no hay red, no se queda en blanco | ⏳ | Pendiente prueba sin red en dispositivo |

> GPS y audio: verificar en emulador con `adb emu geo fix` y confirmar en dispositivo.

### 2.6 Configuración

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 29 | Subir el tamaño de texto | Todo el texto crece sin cortarse | ⏳ | UI visible en `docs/evidencia/29_configuracion.png`; persistencia global pendiente |
| 30 | Activar alto contraste | Los colores cambian y siguen legibles | ⏳ | UI visible en `docs/evidencia/29_configuracion.png`; tema global pendiente |
| 31 | Cerrar y volver a abrir | La preferencia se mantiene | ⏳ | Pendiente persistencia en Hive |

### 2.7 Accesibilidad con TalkBack

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 32 | Recorrer el menú con TalkBack | Anuncia cada tarjeta y su destino | ⏳ | Pendiente en dispositivo físico |
| 33 | Recorrer un pictograma | Anuncia “Agregar …” | ⏳ | Pendiente en dispositivo físico |
| 34 | Recorrer un paso de aula | Anuncia el paso automáticamente (liveRegion) | ⏳ | Pendiente en dispositivo físico |

> TalkBack se valida en **dispositivo físico**: ⏳.

---

## 3. Resultado general

- Total probado: 15 / 34 en emulador `GeoConnect_API_34` y pruebas automatizadas (`flutter test` 16/16)
- Fallos críticos (la app se cierra o bloquea una tarea): 2 encontrados y corregidos durante QA (`Uri.decodeComponent` duplicado en `/facultad/:lugar` y ruta `/edificio/` obsoleta en `edificio_page.dart`)
- Fallos menores (texto, orden, color): 0 observados en las pantallas recorridas
- Pendientes en dispositivo: 19 pasos (micrófono real, TTS en altavoz, TalkBack, gestos multi-touch, Firebase real con `google-services.json`, persistencia global de Configuración)

**Firma:** Camila Alvarado (con soporte QA automatizado) **Fecha:** 2026-12-08

---

## 4. Cómo reportar un fallo

1. Número de la prueba (por ejemplo, “#24”).
2. Qué esperabas y qué pasó.
3. Captura en `docs/evidencia/` o video corto.
4. Modelo del teléfono o versión del emulador.

---

## 5. Pruebas automáticas

```bash
flutter analyze
flutter test
```

Deben pasar sin observaciones. No reemplazan la prueba visual: confirman lógica, datos y
assets (incluida la existencia de planos y fotos registradas).

## 6. Barra inferior y servicios académicos (12 de diciembre de 2026)

Validación en `Pixel_API_36` con el APK de depuración.

| Prueba | Resultado |
|---|---|
| Inicio con Mapa seleccionado y preferencia de vista | 2.5D sin preferencias guardadas. Ambas vistas verificadas después de cambiar la preferencia y reiniciar la app. |
| Yankay y eLearning | Android recibió ambos enlaces HTTPS en el navegador. Atrás devolvió al usuario a la pestaña correspondiente. |
| Calendario académico | Las fechas siguieron visibles con Wi-Fi y datos móviles desactivados. |
| Cuenta y área segura de la barra | Se revisaron las cinco etiquetas y la selección visible con el texto de Android al 130 %. |
| Herramientas desde Mapa | Se abrieron TalkBoard, Voz a texto y Alertas. La prueba de Voz a texto denegó el permiso de micrófono. |
| Aula P1-3 de la FIE y botón Atrás | Se llegó desde el mapa 2D y se volvió al mapa por los niveles anteriores. En una pestaña raíz, Atrás devolvió al usuario al sistema. |

`dart analyze` sin observaciones, 25 pruebas de Flutter aprobadas y APK generado. El acceso con credenciales institucionales queda fuera de esta verificación.
