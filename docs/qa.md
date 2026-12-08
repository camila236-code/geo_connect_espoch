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
| 1 | Abrir la app | Se ven **5 tarjetas**: TalkBoard, Voz a texto, GeoESPOCH, Alertas, Configuración | | |
| 2 | Girar el teléfono | La pantalla no se rompe ni se superpone | | |
| 3 | Tocar cada tarjeta y volver | Siempre se regresa al menú | | |

### 2.2 TalkBoard — Pictogramas

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 4 | Tocar 3 pictogramas | Aparecen en la franja superior formando una frase | | |
| 5 | Tocar **Reproducir frase** | Se escucha la frase en español | | |
| 6 | Tocar **Borrar** | La frase queda vacía | | |
| 7 | Tocar **Reproducir** sin pictogramas | Avisa “Primero elige un pictograma” | | |

**Revisión de contenido:** ¿los 12 iconos cubren necesidades básicas? Anotar propuestas:

```
______________________________________________________________________
```

### 2.3 Voz a texto

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 8 | Abrir Voz a texto y aceptar el micrófono | El permiso se explica antes de pedirlo | | |
| 9 | Decir una frase corta | El texto aparece en el campo y se puede editar | | |
| 10 | Hablar sin parar 5 segundos | El texto se sigue agregando | | |
| 11 | Negar el permiso | La app explica qué hacer, no se cierra | | |

> Micrófono real: **⏳ pendiente en dispositivo físico**.

### 2.4 Alertas

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 12 | Abrir Alertas | Se ven los motivos y el botón **Dictar motivo** | | |
| 13 | Tocar **Dictar motivo** y hablar | El motivo se escribe en el campo | | |
| 14 | Enviar sin escribir motivo | Avisa que falta el motivo | | |
| 15 | Enviar con motivo (sin internet) | Queda **en cola** y se puede reintentar | | |
| 16 | Enviar con internet | Confirma el envío | | |

> Sin `google-services.json`, el envío real queda **⏳ pendiente**.

### 2.5 GeoESPOCH y FIE

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 17 | Abrir GeoESPOCH y aceptar la ubicación | El mapa carga y se ve el punto azul | | |
| 18 | Tocar el marcador de la **FIE** | Se abre la ficha con la descripción | | |
| 19 | Tocar **Cómo llegar a un aula** | Se ven los **3 bloques** de la FIE | | |
| 20 | Tocar **Planos de la FIE** | Se ven planta baja y segundo piso; falta el primero | | |
| 21 | Abrir un plano y pellizcar | La imagen se acerca y se aleja | | |
| 22 | Tocar **Ver ingreso** en Bloque 1 | Galería con “Foto pendiente” (aún no hay fotos) | | |
| 23 | Tocar **Aulas** en Bloque 1 | Lista por piso: Planta baja y Primer piso | | |
| 24 | Buscar “P1-3” | El buscador filtra el aula | | |
| 25 | Abrir el aula P1-3 | Pasos numerados y barra de progreso | | |
| 26 | Tocar **Escuchar** | Se oye el paso en español | | |
| 27 | Avanzar hasta el último paso | Dice “Llegaste…”; **Siguiente** se desactiva | | |
| 28 | Activar modo avión | El mapa avisa que no hay red, no se queda en blanco | | |

> GPS y audio: verificar en emulador con `adb emu geo fix` y confirmar en dispositivo.

### 2.6 Configuración

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 29 | Subir el tamaño de texto | Todo el texto crece sin cortarse | | |
| 30 | Activar alto contraste | Los colores cambian y siguen legibles | | |
| 31 | Cerrar y volver a abrir | La preferencia se mantiene | | |

### 2.7 Accesibilidad con TalkBack

| # | Paso | Resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| 32 | Recorrer el menú con TalkBack | Anuncia cada tarjeta y su destino | | |
| 33 | Recorrer un pictograma | Anuncia “Agregar …” | | |
| 34 | Recorrer un paso de aula | Anuncia el paso automáticamente (liveRegion) | | |

> TalkBack se valida en **dispositivo físico**: ⏳.

---

## 3. Resultado general

- Total probado: ____ / 34
- Fallos críticos (la app se cierra o bloquea una tarea): ______________________
- Fallos menores (texto, orden, color): ______________________
- Pendientes en dispositivo: ______________________

**Firma:** ______________________ **Fecha:** __________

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
