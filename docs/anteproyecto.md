**ESCUELA SUPERIOR POLITÉCNICA DE CHIMBORAZO**

**FACULTAD DE INFORMÁTICA Y ELECTRÓNICA**

**CARRERA DE TELEMÁTICA**

**ASIGNATURA: REDES INALÁMBRICAS Y MÓVILES**

# PROYECTO

## Geo Connect ESPOCH: aplicación móvil de comunicación, orientación y asistencia inclusiva en el campus de la ESPOCH

**Presentado por:**

Camila Alvarado · Gabriela Arcos · Luis Vizuete · Diego Pinillo

**Docente tutor:**

Ing. María Gabriela Moyano Jácome

**Fecha de presentación:**

09 de diciembre de 2026

**Riobamba – Ecuador**

---

> **Nota de alcance:** este documento se elabora para la asignatura **Redes Inalámbricas y Móviles**. No constituye un trabajo de titulación; los encabezados se conservan según el formato solicitado.

```{=openxml}
<w:p><w:r><w:br w:type="page"/></w:r></w:p>
```

# 1. Título del proyecto

**Geo Connect ESPOCH: aplicación móvil de comunicación, orientación y asistencia inclusiva en el campus de la ESPOCH.**

Aplicación Android desarrollada en Flutter que reúne, en una sola instalación, comunicación asistida mediante **57 pictogramas (incluyendo 12 áreas de la FIE)** y voz, dictado de voz a texto, orientación en el campus con **mapa 2.5D (MapLibre GL)**, **escáner QR de ubicación por bloque** y navegación interior en la Facultad de Informática y Electrónica (FIE) con planos de los tres pisos, solicitud de ayuda con ubicación y configuración de accesibilidad.

# 2. Líneas y programas de investigación - ESPOCH-FIE-TELEMÁTICA

| Línea | Programa |
|---|---|
| Telecomunicaciones y redes *(propuesta, sujeta a confirmación con la docente)* | Redes inalámbricas y móviles; servicios y aplicaciones sobre redes |

El proyecto se vincula con la línea de telecomunicaciones y redes porque emplea conectividad móvil, servicios en la nube y APIs del sistema Android (GPS, micrófono, síntesis de voz, mensajería) para construir una solución de software sobre infraestructura de red existente.

# 3. Información general

## 3.1 Proponente(s)

**Facultad:** Informática y Electrónica · **Carrera:** Telemática · **Nivel:** ______________

| Nombre y apellidos | Cédula | Código | Correo institucional | Teléfono |
|---|---|---|---|---|
| Andrea Camila Alvarado Carrera | 0605752526 | 84 | camila.alvarado@espoch.edu.ec | 0983167255 |
| Gabriela Anahí Arcos Valdiviezo | 0605740685 | 86 | gabriela.arcos@espoch.edu.ec | 0992237769 |
| Luis Eduardo Vizuete Lema | 0604364885 | 104 | luis.vizuete@espoch.edu.ec | 0967535429 |
| Diego Javier Pinillo Angulo | 0804345544 | 97 | diego.pinillo@espoch.edu.ec | 0967986443 |

## 3.2 Docente

| Nombre y apellidos | Cédula | Correo institucional |
|---|---|---|
| Ing. María Gabriela Moyano Jácome | — | maria.moyano@espoch.edu.ec |

# 4. Formulación general del trabajo de titulación

*(Contenido adaptado al proyecto de la asignatura Redes Inalámbricas y Móviles.)*

## 4.1 Planteamiento del problema

### 4.1.1 Antecedentes

En el campus de la ESPOCH convive una población con necesidades muy distintas: estudiantes con discapacidad auditiva, del habla, motriz o visual; personas con discapacidad intelectual; adultos mayores; y estudiantes sin discapacidad que simplemente no conocen el edificio al que deben llegar. Según la Organización Mundial de la Salud, más de mil millones de personas viven con alguna forma de discapacidad, y las barreras de comunicación y orientación limitan su participación en espacios educativos.

Hoy las soluciones disponibles dependen de terceros o de habilidades que no todos tienen: carteles que suponen buena visión, indicaciones verbales que suponen saber hablar y escuchar, grupos de WhatsApp que suponen leer y escribir con fluidez, o preguntar a un guardia que no siempre está disponible. Además, dentro de los edificios el GPS pierde precisión, por lo que las aplicaciones de mapas tradicionales no resuelven cómo llegar a un aula concreta.

En la Facultad de Informática y Electrónica (FIE) existen varios bloques, pisos y aulas, y el estudiantado nuevo o visitante se orienta con dificultad. Los planos de evacuación del edificio están publicados en físico, pero no son accesibles desde el teléfono ni se pueden ampliar con facilidad.

### 4.1.2 Formulación del problema

¿Cómo puede una aplicación móvil Android, construida sobre tecnologías de red inalámbrica y servicios del dispositivo, reducir las barreras de comunicación, orientación y solicitud de ayuda que enfrentan las personas con necesidades de accesibilidad en el campus de la ESPOCH?

### 4.1.3 Sistematización del problema

1. ¿Cómo puede una persona expresarse mediante pictogramas y voz sintetizada cuando no puede hablar?
2. ¿Cómo puede una persona redactar texto mediante dictado cuando no puede usar el teclado?
3. ¿Cómo puede una persona ubicarse en el campus y llegar paso a paso a un aula dentro de un bloque de la FIE?
4. ¿Cómo puede una persona solicitar ayuda adjuntando su ubicación, incluso cuando no tiene conexión?
5. ¿Cómo se puede ajustar la interfaz (texto, contraste, permisos) para distintas necesidades visuales y motrices?
6. ¿Qué prácticas de accesibilidad y de ingeniería permiten verificar que la aplicación sea usable por personas con y sin discapacidad?

## 4.2 Justificación

### 4.2.1 Justificación teórica

El proyecto se sustenta en el **diseño universal** y en las **Pautas de Accesibilidad para el Contenido Web (WCAG 2.1)**, que establecen criterios de percepción, operación, comprensión y robustez aplicables también a aplicaciones móviles. Se apoya en la **comunicación aumentativa y alternativa (CAA)**, que demuestra que los pictogramas y la voz sintetizada permiten la expresión de personas con dificultades del habla, y en la **accesibilidad de la información espacial**, que recomienda instrucciones claras, multimodales y verificables en entornos donde el GPS no es suficiente.

Asimismo, el proyecto integra conceptos de la asignatura: comunicaciones inalámbricas, servicios en la nube, protocolos de mensajería, consumo de APIs y diseño de aplicaciones móviles con conectividad intermitente.

### 4.2.2 Justificación aplicativa

El teléfono celular ya integra GPS, micrófono, altavoz, cámara y conectividad. Reunir esas capacidades en una sola aplicación evita instalar cinco apps distintas, reduce la curva de aprendizaje y permite un diseño consistente. La aplicación es útil para cualquier persona en un momento de necesidad, no solo para un perfil diagnóstico: un estudiante nuevo, un visitante, una persona con baja visión o alguien que sufre una emergencia pueden usar los mismos módulos.

El alcance se concentra en la **FIE**, que cuenta con varios bloques y una población estudiantil numerosa, y utiliza los **planos de evacuación reales** del edificio como referencia para la orientación interior, sin inventar recorridos.

## 4.3 Objetivos

### 4.3.1 Objetivo general

Desarrollar una aplicación móvil en Flutter para Android que integre comunicación asistida, dictado de voz a texto, orientación en el campus con navegación interior, solicitud de ayuda con ubicación y configuración de accesibilidad, aplicando criterios verificables de accesibilidad.

### 4.3.2 Objetivos específicos

1. Diseñar una aplicación Android con cinco módulos accesibles desde una pantalla principal común.
2. Implementar la comunicación mediante pictogramas, formación de frases y síntesis de voz en español.
3. Implementar la conversión de voz a texto editable en español (`es-ES`) y su reutilización en el módulo de alertas.
4. Implementar un mapa del campus y una guía paso a paso para llegar a un aula dentro de los bloques de la FIE, con planos internos de referencia.
5. Implementar la solicitud de ayuda con ubicación, confirmación previa y cola local cuando no hay conexión.
6. Aplicar y verificar pautas de accesibilidad: etiquetas semánticas, objetivos táctiles de al menos 48 dp, contraste, texto escalable y navegación con lector de pantalla.

## 4.4 Marco teórico

### 4.4.1 Accesibilidad y diseño universal

La accesibilidad busca que los productos puedan ser usados por la mayor cantidad de personas, con o sin discapacidad. Las WCAG 2.1 organizan los criterios en cuatro principios: perceptible, operable, comprensible y robusto. En una aplicación móvil, esto se traduce en etiquetas para lectores de pantalla, tamaños táctiles suficientes, alternativas textuales, contraste adecuado y compatibilidad con el escalado de texto del sistema.

### 4.4.2 Comunicación aumentativa y alternativa (CAA)

La CAA agrupa recursos que complementan o sustituyen el habla. Los sistemas con pictogramas permiten construir mensajes seleccionando símbolos; la salida de voz sintetizada convierte la selección en audio. La evidencia en educación y salud muestra que estos sistemas mejoran la participación de personas con parálisis cerebral, trastornos del espectro autista, afasia o esclerosis lateral amiotrófica.

### 4.4.3 Voz y habla en Android

Android ofrece `SpeechRecognizer` para reconocimiento de voz y `TextToSpeech` para síntesis. Ambas APIs funcionan sin hardware adicional y permiten seleccionar el idioma español. La aplicación maneja permisos de micrófono, estados de escucha, resultados parciales y errores de red o de micrófono ocupado.

### 4.4.4 Geolocalización, mapas y orientación interior

La geolocalización por GPS permite ubicar al usuario y los edificios en el campus. Para interiores, el GPS pierde precisión; por eso se emplean instrucciones paso a paso y planos publicados por la institución. OpenStreetMap proporciona la cartografía base mediante `flutter_map`; el uso de mosaicos respeta la política de uso del proveedor.

### 4.4.5 Servicios en la nube y mensajería

Firebase ofrece autenticación, base de datos en la nube (Cloud Firestore) y mensajería (Firebase Cloud Messaging). Para las alertas se plantea guardar la solicitud con ubicación y notificar a contactos autorizados. La aplicación contempla conectividad intermitente mediante una cola local y reintentos manuales.

### 4.4.6 Flutter y Dart

Flutter es un framework de código abierto para construir aplicaciones multiplataforma con una sola base de código. Para este proyecto se compila únicamente para Android. Dart es el lenguaje; Material 3 aporta componentes accesibles y consistentes. La navegación se gestiona con `go_router` y la persistencia local con Hive.

## 4.5 Temario tentativo desglosado, capítulos, subcapítulos

**Capítulo 1. Planteamiento del problema**
1.1 Antecedentes y contexto institucional
1.2 Formulación y sistematización
1.3 Justificación y alcance

**Capítulo 2. Marco teórico**
2.1 Accesibilidad y diseño universal
2.2 Comunicación aumentativa y alternativa
2.3 Reconocimiento y síntesis de voz
2.4 Geolocalización, mapas y orientación interior
2.5 Servicios en la nube y mensajería
2.6 Flutter, Dart y arquitectura móvil

**Capítulo 3. Diseño metodológico**
3.1 Tipo de estudio y enfoque
3.2 Métodos, técnicas e instrumentos
3.3 Población y muestra
3.4 Recursos y cronograma

**Capítulo 4. Desarrollo de la aplicación**
4.1 Arquitectura general y estructura de módulos
4.2 TalkBoard Connect: pictogramas y voz
4.3 Voz a texto
4.4 GeoESPOCH: mapa 2D/2.5D (MapLibre), bloques, escáner QR, ingresos y planos (PB, P1 y P2)
4.5 Alertas y cola sin conexión
4.6 Configuración y accesibilidad

**Capítulo 5. Pruebas y resultados**
5.1 Pruebas automáticas
5.2 Pruebas de usabilidad y accesibilidad
5.3 Resultados y limitaciones

**Capítulo 6. Conclusiones y recomendaciones**

# 5. Ejecución del proyecto

## 5.1 Diseño del trabajo

### 5.1.1 Tipo de estudio

Estudio **aplicado**, de enfoque **mixto** y alcance **descriptivo-propositivo**. Se describe la situación de accesibilidad en el campus, se identifican barreras de comunicación y orientación, y se propone e implementa una solución tecnológica. La validación combina pruebas técnicas automatizadas con observación de uso y listas de cotejo de accesibilidad.

### 5.1.2 Métodos y técnicas

| Objetivo | Método | Técnica | Fuente |
|---|---|---|---|
| Identificar barreras de comunicación y orientación | Analítico-sintético | Revisión documental y entrevistas breves | Documentos institucionales, estudiantes y personal de la FIE |
| Definir requisitos y alcance | Inductivo-deductivo | Análisis de requisitos y priorización | Enunciado de la asignatura, docentes, literatura |
| Diseñar la aplicación | Diseño centrado en el usuario | Prototipos, mapas de navegación, revisión de accesibilidad | Estudiantes y docentes |
| Implementar los módulos | Iterativo e incremental | Desarrollo por módulos con pruebas continuas | Equipo de trabajo |
| Verificar accesibilidad y usabilidad | Experimental y descriptivo | Pruebas automatizadas, lista de cotejo WCAG, observación | Emulador, teléfonos Android, usuarios |
| Validar la orientación en la FIE | Observación de campo | Recorridos guiados y registro de tiempos | Bloques e ingresos de la FIE |

### 5.1.3 Instrumentos

- Guion de entrevista semiestructurada para estudiantes y personal de la FIE.
- Lista de cotejo basada en WCAG 2.1 y en las guías de accesibilidad de Android.
- Ficha de pruebas funcionales por módulo (paso, resultado esperado, resultado obtenido, evidencia).
- Cuestionario de usabilidad percibida (escala SUS adaptada).
- Registro de fallos y bitácora de cambios del repositorio.
- Capturas de pantalla y registros del emulador Android.

### 5.1.4 Población y muestra

La población objetivo son estudiantes, docentes y visitantes del campus de la ESPOCH, con énfasis en la Facultad de Informática y Electrónica. Se trabajará con una **muestra no probabilística por conveniencia** de aproximadamente 20 a 30 personas, incluyendo al menos una persona con discapacidad o experiencia en accesibilidad. La muestra se ajustará a la disponibilidad y al consentimiento de los participantes.

### 5.1.5 Otros

Se solicitará consentimiento informado verbal para las pruebas de uso. No se recopilarán datos personales innecesarios ni se almacenarán grabaciones de audio de los participantes. Las pruebas con personas se realizarán en un entorno tranquilo y con acompañamiento.

## 5.2 Recursos necesarios

### 5.2.1 Institucionales

- Escuela Superior Politécnica de Chimborazo y Facultad de Informática y Electrónica.
- Aulas, laboratorios y espacios de la FIE para pruebas de orientación.
- Biblioteca y acceso a bases de datos académicas.
- Red inalámbrica institucional y acceso a internet.
- Planos de evacuación del edificio FIE (planta baja y segundo piso) y plano arquitectónico del primer piso.

### 5.2.2 Materiales

| Recurso | Uso |
|---|---|
| Computadoras portátiles | Desarrollo, compilación y pruebas |
| Teléfonos Android | Pruebas en dispositivo real |
| Emulador Android (API 34) | Pruebas automatizadas y capturas |
| Flutter, Dart y Android SDK | Desarrollo de la aplicación |
| OpenStreetMap, `flutter_map`, `maplibre_gl` y `mobile_scanner` | Cartografía base, extrusión 2.5D por piso y escáner QR |
| Planos CAD (`fichas fie.dxf`) y PostGIS/Supabase | Extracción de 149 edificios y 29 espacios FIE en GeoJSON |
| Firebase (Firestore y FCM) | Alertas y notificaciones |
| Repositorio GitHub | Control de versiones y trabajo colaborativo |

### 5.2.3 Talento humano

| Integrante | Rol |
|---|---|
| Camila Alvarado | Arquitectura, interfaz, módulo GeoESPOCH, integración y documentación |
| Gabriela Arcos | Revisión de contenido, apoyo en pruebas y documentación |
| Luis Vizuete | Apoyo en pruebas de accesibilidad y revisión técnica |
| Diego Pinillo | Apoyo en pruebas funcionales y validación de datos del campus |
| Ing. María Gabriela Moyano Jácome | Docente tutor y revisión académica |

### 5.2.4 Otros

- Transporte y movilización para el levantamiento de datos en la FIE.
- Materiales de impresión para instrumentos y actas.
- Servicios en la nube gratuitos o de nivel inicial.

## 5.3 Cronograma tentativo (Gantt)

| Actividad | 10–16 nov | 17–23 nov | 24–30 nov | 1–7 dic | 8–14 dic |
|---|---|---|---|---|---|
| Revisión documental y definición del problema | X |  |  |  |  |
| Levantamiento de requisitos y entrevistas | X | X |  |  |  |
| Diseño de arquitectura y prototipos |  | X | X |  |  |
| Desarrollo de TalkBoard y Voz a texto |  | X | X |  |  |
| Desarrollo de GeoESPOCH y navegación interior |  |  | X | X |  |
| Desarrollo de Alertas y Configuración |  |  | X | X |  |
| Integración y pruebas automatizadas |  |  |  | X |  |
| Pruebas de usabilidad y accesibilidad |  |  |  | X | X |
| Documentación y entrega |  |  |  |  | X |

## 5.4 Presupuesto

| Rubro | Descripción | Cantidad | Costo unitario | Costo total |
|---|---|---|---|---|
| Equipos de cómputo | Computadoras portátiles de los estudiantes (ya disponibles) | 2 | $0,00 | $0,00 |
| Dispositivos móviles | Teléfonos Android de los estudiantes (ya disponibles) | 2 | $0,00 | $0,00 |
| Conectividad | Plan de datos e internet durante el proyecto | 2 meses | $20,00 | $40,00 |
| Transporte | Movilización para levantamiento y pruebas en la FIE | 10 viajes | $3,00 | $30,00 |
| Materiales | Impresión de instrumentos y documentos | 1 | $10,00 | $10,00 |
| Software | Flutter, Android SDK, OpenStreetMap y Firebase (nivel gratuito) | — | $0,00 | $0,00 |
| **Total estimado** |  |  |  | **$80,00** |

> Valores estimados. Los equipos y las licencias de software libre no generan costo adicional porque ya son propiedad de los estudiantes.

## 5.5 Fuente de financiamiento

El proyecto será **autofinanciado por los estudiantes** que conforman el equipo. No se requiere financiamiento externo ni compra de licencias. En caso de necesitar servicios en la nube de pago, se utilizará el nivel gratuito de Firebase o una cuenta de prueba.

# 6. Referencias bibliográficas

1. Flutter. *Flutter documentation*. https://docs.flutter.dev (consultado en diciembre de 2026).
2. W3C. *Web Content Accessibility Guidelines (WCAG) 2.1*. 2018. https://www.w3.org/TR/WCAG21/
3. OpenStreetMap Foundation. *Tile usage policy*. https://operations.osmfoundation.org/policies/tiles/
4. Google. *Cloud Firestore documentation*. https://firebase.google.com/docs/firestore
5. Google. *Firebase Cloud Messaging documentation*. https://firebase.google.com/docs/cloud-messaging
6. Android Developers. *SpeechRecognizer*. https://developer.android.com/reference/android/speech/SpeechRecognizer
7. Beukelman, D. y Mirenda, P. *Augmentative and Alternative Communication: Supporting Children and Adults with Complex Communication Needs*. 4.ª ed. Baltimore: Paul H. Brookes, 2013.
8. Organización Mundial de la Salud. *Discapacidad y salud*. 2023. https://www.who.int/es/news-room/fact-sheets/detail/disability-and-health
9. Escuela Superior Politécnica de Chimborazo. *Plan de investigación e innovación*. 2025. https://espoch.edu.ec/wp-content/uploads/2025/06/plan_de_investigacion_e_innovacion.pdf

---

_________________________                    _________________________

**Estudiante**                                            **Docente**
