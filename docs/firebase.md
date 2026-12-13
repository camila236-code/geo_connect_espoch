# Firebase y alertas — Geo Connect ESPOCH

**Responsable:** Cami (en representación de Anónimo) · **Prompt:** 4 · **Fase:** F3 Integración

El flujo actual que se abre desde **Cuenta → Alerta** es una simulación en el dispositivo. El gesto utiliza `AlertaPrueba` y las dos vibraciones indican que la prueba local se completó. El código y las reglas descritos a continuación pertenecen al prototipo previo. La ruta `/help` abre la configuración de la simulación.

Para habilitar el envío faltan el canal y el destinatario autorizados, el control de acceso y una prueba de recepción. Un registro de Firestore y la aceptación en FCM son estados distintos de la entrega al dispositivo destinatario. [Entrega de mensajes de FCM](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-lifespan)

## 1. Arquitectura del prototipo anterior

| Servicio | Paquete | Función |
|---|---|---|
| Core | `firebase_core` | Inicialización de Firebase en `main()` |
| Base de datos | `cloud_firestore` | Persistencia de alertas y contactos |
| Notificaciones | `firebase_messaging` | Permiso, token y suscripción al tópico `alertas` |
| Red | `connectivity_plus` | Detección Wi‑Fi / datos / sin conexión |
| Cola local | `hive` + `hive_flutter` | Alertas pendientes de envío |

Archivos:
- `lib/services/alerta_service.dart` — envío, cola, reintento y ubicación.
- `lib/modules/alerts/alerts_page.dart` — interfaz de solicitud de ayuda.

> **Estado:** `firebase_options.dart` y `android/app/google-services.json` están pendientes
> de la configuración de Cami. El código usa `Firebase.initializeApp()` sin argumentos
> (válido en móvil) y no importa `firebase_options.dart`.

## 2. Modelo de datos (Firestore)

Colección `alertas`:

| Campo | Tipo | Descripción |
|---|---|---|
| `motivo` | string | Texto breve escrito por el usuario |
| `latitud` | number \| null | Latitud si el GPS está disponible |
| `longitud` | number \| null | Longitud si el GPS está disponible |
| `creadoEn` | string | ISO 8601 generado en el dispositivo |
| `estado` | string | `enviada` ( en cola local no se sube hasta el reintento ) |

Colección `contactos` (propuesta):

| Campo | Tipo | Descripción |
|---|---|---|
| `nombre` | string | Contacto autorizado |
| `telefono` | string | Datos de contacto |
| `tokenFCM` | string | Token de notificación |
| `autorizado` | boolean | Aprobado por el usuario |

## 3. Reglas de seguridad propuestas

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /alertas/{alertaId} {
      allow create: if request.auth != null;
      allow read, update, delete: if false;
    }
    match /contactos/{contactoId} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth != null
                                   && request.auth.uid == contactoId;
    }
  }
}
```

> Ajustar según el mecanismo de autenticación definitivo (Firebase Auth o lista local cifrada).

## 4. Flujo de una alerta

1. El usuario escribe el motivo y marca la confirmación.
2. Se solicita la ubicación; si falla, se envía sin coordenadas y se avisa.
3. Si hay red: `FirebaseFirestore.instance.collection('alertas').add(...)`.
4. Si no hay red o falla Firestore: se guarda en la caja Hive `alertas_pendientes`.
5. Al volver la conexión, el botón **Reintentar envío** reenvía la cola y borra los enviados.
6. FCM notifica al tópico `alertas` a los contactos suscritos.

## 5. Notificaciones FCM

- `FirebaseMessaging.instance.requestPermission()` al inicializar el servicio.
- `subscribeToTopic('alertas')` para recibir avisos generales.
- Pendiente: token por contacto y envío dirigido desde Cloud Functions.

## 6. Métricas Wi‑Fi vs datos móviles

| Métrica | Wi‑Fi | Datos móviles |
|---|---|---|
| Latencia de envío | Pendiente de medir | Pendiente de medir |
| Consumo de batería | Pendiente de medir | Pendiente de medir |
| Fiabilidad en el campus | Pendiente de medir | Pendiente de medir |
| Tamaño del payload | Pendiente de medir | Pendiente de medir |

La medición se hará en F4 con 10 envíos por red. La cola offline mitiga la pérdida de alertas.

## 7. Privacidad

- Consentimiento explícito antes de usar la ubicación y el micrófono.
- La ubicación se adjunta solo a la alerta que el usuario confirma.
- Retención de alertas: pendiente de definir con la ESPOCH.
- No subir service accounts, claves privadas ni `google-services.json` a documentación.

## 8. Pendientes

1. Crear proyecto Firebase y descargar `google-services.json`.
2. Ejecutar `flutterfire configure` y subir `lib/firebase_options.dart`.
3. Activar Firestore con reglas de producción.
4. Definir autenticación de contactos autorizados.
5. Medir las métricas Wi‑Fi vs datos móviles.
6. Probar notificaciones en dispositivo físico.
