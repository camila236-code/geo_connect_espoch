import 'package:geo_connect_espoch/models/aula.dart';
import 'package:material_ui/material_ui.dart';

// EJEMPLO - VALIDAR: estos recorridos son un borrador. Antes de la entrega hay
// que caminarlos en la Facultad de Informática y Electrónica (FIE) y corregir
// textos, pisos y códigos de aula. Mientras `validado` sea false la app muestra
// un aviso visible.
//
// Cuando llegue el plano del piso (foto del letrero de evacuación o solicitud a
// infraestructura), se guarda en `assets/planos/`, se registra la carpeta en
// `pubspec.yaml`, se asigna a `Piso.planoAsset` y se añaden los `puntoPlano`
// normalizados a cada paso.

const Paso _pasoEntrada = Paso(
  texto: 'Ubícate en la puerta principal de la Facultad de Informática.',
  icono: Icons.door_front_door,
);

const Paso _pasoPasillo = Paso(
  texto: 'Entra y avanza recto por el pasillo central.',
  icono: Icons.straight,
);

const Paso _pasoEscalera = Paso(
  texto: 'Llega a la escalera derecha y sube un piso.',
  icono: Icons.stairs,
);

final Edificio edificioFie = Edificio(
  id: 'fie',
  nombre: 'Facultad de Informática y Electrónica',
  lugarCampus: 'Facultad de Informática y Electrónica',
  entrada: 'Puerta principal, frente a la plazoleta.',
  validado: false,
  pisos: [
    Piso(
      numero: 0,
      nombre: 'Planta baja',
      aulas: [
        Aula(
          id: 'fie-pb-1',
          codigo: 'PB-1',
          nombre: 'Aula de clases PB-1',
          pisoNumero: 0,
          pisoNombre: 'Planta baja',
          pasos: const [
            _pasoEntrada,
            _pasoPasillo,
            Paso(
              texto: 'Continúa recto y pasa junto a la escalera.',
              icono: Icons.straight,
            ),
            Paso(
              texto: 'El Aula PB-1 es la segunda puerta a la derecha.',
              icono: Icons.meeting_room,
            ),
          ],
        ),
        Aula(
          id: 'fie-pb-lab',
          codigo: 'LAB-REDES',
          nombre: 'Laboratorio de Redes',
          pisoNumero: 0,
          pisoNombre: 'Planta baja',
          pasos: const [
            _pasoEntrada,
            _pasoPasillo,
            Paso(
              texto: 'La primera puerta a la izquierda es el Laboratorio de Redes.',
              icono: Icons.lan,
            ),
          ],
        ),
      ],
    ),
    Piso(
      numero: 1,
      nombre: 'Primer piso',
      aulas: [
        Aula(
          id: 'fie-p1-3',
          codigo: 'P1-3',
          nombre: 'Aula de clases P1-3',
          pisoNumero: 1,
          pisoNombre: 'Primer piso',
          pasos: const [
            _pasoEntrada,
            _pasoPasillo,
            _pasoEscalera,
            Paso(
              texto: 'Al terminar la escalera, gira a la izquierda.',
              icono: Icons.turn_left,
            ),
            Paso(
              texto: 'El Aula P1-3 es la tercera puerta del pasillo.',
              icono: Icons.meeting_room,
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Edificios con recorrido interior disponible.
final List<Edificio> edificiosConAulas = [edificioFie];

/// Busca el edificio asociado a un lugar del mapa del campus.
Edificio? edificioDeLugar(String nombreLugar) {
  for (final edificio in edificiosConAulas) {
    if (edificio.lugarCampus == nombreLugar) return edificio;
  }
  return null;
}

Edificio? edificioPorId(String id) {
  for (final edificio in edificiosConAulas) {
    if (edificio.id == id) return edificio;
  }
  return null;
}
