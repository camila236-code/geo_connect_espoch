# GeoConnect – modelos 3D de la FIE (ESPOCH)

8 edificios en GLB (glTF 2.0 binario, Y arriba, metros, texturas embebidas). Sin terreno.
Cada archivo trae un nodo por piso (interior + su franja de fachada) y la cubierta aparte:

| Archivo | Nodos |
|---|---|
| B44_Ciencias_Basicas.glb | B44_Planta_baja, B44_Primera_planta, B44_Segunda_planta, B44_Tercera_planta, B44_Cubierta |
| FIE_Edificio_Principal.glb | FIE_Planta_baja, FIE_Primera_planta, FIE_Segunda_planta, FIE_Cubierta |
| Modular_de_aulas.glb | Modular_Planta_baja, Modular_Primera_planta, Modular_Segunda_planta, Modular_Cubierta |
| Abejita.glb | Abejita_Planta_baja, Abejita_Primera_planta, Abejita_Segunda_planta, Abejita_Cubierta |
| Diseno_grafico.glb | Diseno_Planta_baja, Diseno_Primera_planta, Diseno_Cubierta |
| Lab_Diseno_Grafico.glb | LabDiseno_Planta_baja, LabDiseno_Cubierta |
| Lab_Electronica_Automatizacion.glb | LabElectronica_Planta_baja, LabElectronica_Cubierta |
| Cafeteria_FIE.glb | Cafeteria_Planta_baja, Cafeteria_Cubierta |

- Origen de cada modelo: centro de su huella en planta, a nivel del suelo (z=0 → y=0 en glTF).
- Para ver un piso: ocultar la Cubierta y los nodos de pisos superiores.
- Puertas exteriores abiertas; puertas interiores quitadas (vanos libres).
