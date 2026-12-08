import 'package:geo_connect_espoch/models/aula.dart';
import 'package:material_ui/material_ui.dart';

// EJEMPLO - VALIDAR: estos recorridos son un borrador. Antes de la entrega hay
// que caminarlos en la Facultad de Informática y Electrónica (FIE) y corregir
// textos, bloques, pisos y códigos de aula. Mientras `validado` sea false la
// app muestra un aviso visible.
//
// La FIE tiene varios bloques/edificios. Cada uno tiene su propia entrada y sus
// propios recorridos: no se mezclan.

const String lugarFie = 'Facultad de Informática y Electrónica';

const Paso _pasoEntrada = Paso(
  texto: 'Ubícate en el ingreso del bloque de la Facultad de Informática.',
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

/// Bloque 1: el que agrupa las aulas de planta baja y primer piso.
final Edificio bloque1Fie = Edificio(
  id: 'fie-b1',
  nombre: 'Bloque 1',
  lugarCampus: lugarFie,
  entrada: 'Ingreso principal de la FIE, frente a la plazoleta.',
  ingresos: [
    Ingreso(
      id: 'fie-b1-i1',
      titulo: 'Ingreso principal',
      descripcion: 'Puerta de vidrio frente a la plazoleta. Desde aquí empiezan '
          'todos los recorridos del Bloque 1.',
    ),
  ],
  validado: false,
  pisos: [
    Piso(
      numero: 0,
      nombre: 'Planta baja',
      aulas: [
        Aula(
          id: 'fie-b1-pb1',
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
          id: 'fie-b1-lab',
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
          id: 'fie-b1-p13',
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

/// Bloque 2: segundo edificio de la facultad.
final Edificio bloque2Fie = Edificio(
  id: 'fie-b2',
  nombre: 'Bloque 2',
  lugarCampus: lugarFie,
  entrada: 'Ingreso lateral norte, junto al Bloque 1.',
  ingresos: [
    Ingreso(
      id: 'fie-b2-i1',
      titulo: 'Ingreso lateral norte',
      descripcion: 'Acceso lateral que conecta con el Bloque 1.',
    ),
  ],
  validado: false,
  pisos: [
    Piso(
      numero: 0,
      nombre: 'Planta baja',
      aulas: [
        Aula(
          id: 'fie-b2-pb2',
          codigo: 'PB-2',
          nombre: 'Aula de clases PB-2',
          pisoNumero: 0,
          pisoNombre: 'Planta baja',
          pasos: const [
            Paso(
              texto: 'Ubícate en el ingreso lateral norte del Bloque 2.',
              icono: Icons.door_front_door,
            ),
            Paso(
              texto: 'Entra y avanza hasta el final del pasillo.',
              icono: Icons.straight,
            ),
            Paso(
              texto: 'El Aula PB-2 es la última puerta a la derecha.',
              icono: Icons.meeting_room,
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Bloque 3: tercer edificio de la facultad.
final Edificio bloque3Fie = Edificio(
  id: 'fie-b3',
  nombre: 'Bloque 3',
  lugarCampus: lugarFie,
  entrada: 'Ingreso posterior, por el lado sur.',
  ingresos: [
    Ingreso(
      id: 'fie-b3-i1',
      titulo: 'Ingreso posterior',
      descripcion: 'Acceso por el lado sur del edificio.',
    ),
  ],
  validado: false,
  pisos: [
    Piso(
      numero: 0,
      nombre: 'Planta baja',
      aulas: [
        Aula(
          id: 'fie-b3-lab2',
          codigo: 'LAB-2',
          nombre: 'Laboratorio 2',
          pisoNumero: 0,
          pisoNombre: 'Planta baja',
          pasos: const [
            Paso(
              texto: 'Ubícate en el ingreso posterior del Bloque 3.',
              icono: Icons.door_front_door,
            ),
            Paso(
              texto: 'Entra y gira a la derecha por el pasillo.',
              icono: Icons.turn_right,
            ),
            Paso(
              texto: 'El Laboratorio 2 es la segunda puerta a la izquierda.',
              icono: Icons.meeting_room,
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Edificios (bloques) de la FIE con recorrido interior disponible.
final List<Edificio> edificiosFie = [bloque1Fie, bloque2Fie, bloque3Fie];

/// Todos los edificios con aulas registradas.
final List<Edificio> edificiosConAulas = [...edificiosFie];

/// Bloques asociados a un lugar del mapa del campus.
List<Edificio> edificiosDeLugar(String nombreLugar) => [
      for (final edificio in edificiosConAulas)
        if (edificio.lugarCampus == nombreLugar) edificio,
    ];

Edificio? edificioPorId(String id) {
  for (final edificio in edificiosConAulas) {
    if (edificio.id == id) return edificio;
  }
  return null;
}
