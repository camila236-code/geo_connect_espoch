# UI y navegación — Geo Connect ESPOCH

**Responsable:** Cami · **Prompt:** 2 · **Estado:** prototipo inicial

## 1. Árbol de widgets y rutas

```text
GeoConnectApp (MaterialApp.router)
└─ GoRouter
   ├─ /            → Abre el mapa elegido en Configuración (3D por defecto)
   ├─ /home        → Redirección heredada al mapa de inicio
   ├─ /talkboard   → TalkBoardPage (cuadrícula + frase + TTS)
   ├─ /voice       → VoicePage (STT, pendiente Gaby)
   ├─ /map         → GeoPage (OSM)
   ├─ /map3d       → Campus3dPage (MapLibre GL JS + three.js en vista web; /map25d redirige)
   ├─ /yankay      → Sistema académico en una vista web integrada
   ├─ /calendario  → Calendario académico disponible sin conexión
   ├─ /elearning   → Aula virtual en una vista web integrada
   ├─ /cuenta      → Menú de tarjetas para Perfil, Alerta y Configuración
   ├─ /help        → Redirección a Cuenta → Alerta
   └─ /settings    → Redirección a Cuenta → Configuración
```

Las cinco secciones comparten una barra con **Mapa** en un botón circular elevado en el centro. La barra inferior usa el rojo institucional en todas las pestañas. La app abre en el mapa según la vista de inicio guardada. Todas las pantallas comparten la cabecera curva `EncabezadoPoli`: degradado del rojo `#A62230` al vino `#7D1726`, esquinas inferiores redondeadas, subtítulo «ESPOCH · Telemática» (o el dominio en los portales) y el título. En los mapas, el mapa se ve detrás de las esquinas de la cabecera. Las pantallas cambian con un desvanecido con desplazamiento lateral (`TransicionEspoch`), que se desactiva con «reducir movimiento». La alerta usa un rojo más oscuro y un icono de emergencia. **TalkBoard** y el GPS están en las esquinas inferiores de ambas vistas. La barra de TalkBoard da acceso a **Voz a texto**.

La barra redondeada cambia de color de forma gradual y su indicador se desliza al icono seleccionado. Cada icono reproduce un movimiento breve al seleccionarlo. Las fichas de ambos mapas se abren en paneles flotantes que se amplían al arrastrarlos. En Cuenta, la tarjeta seleccionada se expande a su pantalla y se recoge al volver. Las transiciones respetan la preferencia de movimiento reducido del sistema.

Los cinco iconos vectoriales se dibujan en Flutter con el mismo grosor de trazo. Representan una llama para Yankay, un calendario con verificación, un mapa del campus, un aula virtual con estudiante y pizarra, y una credencial estudiantil.

En **Cuenta → Alerta** se habilita la prueba local. Se puede elegir el tiempo de pulsación de 2 a 5 segundos, editar el mensaje y comprobar el permiso de ubicación. Mantener **Cuenta** pulsado arma la prueba al alcanzar el tiempo elegido. Al soltar se completa de inmediato y se solicitan dos vibraciones. Llevar el mismo dedo a la zona izquierda cancela el gesto. Salir de la app mientras se mantiene pulsado también lo cancela. **Probar alerta** ofrece una alternativa con confirmación por botón.

**Cuenta → Perfil** simula una sesión con un correo de formato institucional. La sesión se almacena en el dispositivo. **Yankay** y **eLearning** abren sus portales oficiales en una vista web, con la barra inferior visible. La sesión simulada permanece separada del acceso en los portales.

## 2. Modelo de pictograma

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

> Ejemplos marcados como **EJEMPLO - VALIDAR**; el catálogo definitivo lo aporta Gaby.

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

## 3. Código de referencia

El archivo `lib/modules/talkboard/talkboard_page.dart` implementa:

- cuadrícula de pictogramas con `Wrap`;
- frase acumulada en una tarjeta;
- botón **Reproducir frase** usando `flutter_tts`;
- botón **Borrar** y control de errores de TTS.

## 4. Checklist de accesibilidad

- [x] Botones táctiles ≥ 48 dp.
- [x] `Semantics` con etiqueta en cada botón del menú.
- [x] Contraste alto (teal sobre blanco).
- [x] Texto escalable (`MediaQuery.textScalerOf` respetado por Material).
- [x] Iconos + texto, nunca solo iconos.
- [ ] Modo alto contraste (pendiente Configuración).
- [ ] Auditoría con TalkBack (pendiente Gaby).

## 5. Pruebas de widget sugeridas

1. Tocar 3 pictogramos → la frase contiene las 3 etiquetas en orden.
2. Tocar “Borrar” → la frase queda vacía.
3. Tocar “Reproducir frase” con frase vacía → no lanza TTS y muestra aviso.

## Identidad visual

- **Logo:** pin blanco con el Chimborazo nevado sobre degradado rojo-vino (`assets/branding/logo.svg`). Es un símbolo original del proyecto; no reproduce el escudo de la ESPOCH.
- **Ícono y pantalla de carga:** generados desde `assets/branding/*.png` con `flutter_launcher_icons` y `flutter_native_splash` (configuración en `pubspec.yaml`). Para regenerarlos: `dart run flutter_launcher_icons && dart run flutter_native_splash:create`.
- **Nombre visible:** «Geo Connect».
- **Accesibilidad:** alto contraste y tamaño de texto (0,8×–1,6×, multiplicado por la escala del sistema) se guardan en Hive y se aplican a toda la app.
- **Calendario:** la tarjeta «Próximo» muestra el siguiente evento con su cuenta regresiva.
