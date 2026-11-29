import 'package:geo_connect_espoch/models/lugar.dart';
import 'package:latlong2/latlong.dart';

// EJEMPLO - VALIDAR: coordenadas aproximadas de Riobamba. Confirmar en campo
// antes de publicar. El centro aproximado del campus es LatLng(-1.2406, -78.5250).
final LatLng centroCampus = LatLng(-1.2406, -78.5250);

final List<Lugar> lugaresCampus = [
  Lugar(
    nombre: 'Facultad de Informática y Electrónica',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.2409, -78.5238),
    descripcion: 'EJEMPLO - VALIDAR: sede de las carreras de Telemática y afines.',
    accesible: 'Parcial',
  ),
  Lugar(
    nombre: 'Biblioteca Central',
    categoria: 'Servicio',
    ubicacion: LatLng(-1.2402, -78.5256),
    descripcion: 'EJEMPLO - VALIDAR: sala de estudio y préstamo de libros.',
    accesible: 'Sí',
  ),
  Lugar(
    nombre: 'Aulas Bloque A',
    categoria: 'Aulas',
    ubicacion: LatLng(-1.2415, -78.5244),
    descripcion: 'EJEMPLO - VALIDAR: aulas de clases generales.',
    accesible: 'Sí',
  ),
  Lugar(
    nombre: 'Comedor Universitario',
    categoria: 'Servicio',
    ubicacion: LatLng(-1.2398, -78.5241),
    descripcion: 'EJEMPLO - VALIDAR: servicio de alimentación.',
    accesible: 'Sí',
  ),
  Lugar(
    nombre: 'Administración / Rectorado',
    categoria: 'Administrativo',
    ubicacion: LatLng(-1.2405, -78.5263),
    descripcion: 'EJEMPLO - VALIDAR: oficinas administrativas principales.',
    accesible: 'Parcial',
  ),
];

/// Rutas peatonales de ejemplo. Confirmar trazado real en campo.
final List<RutaCampus> rutasCampus = [
  RutaCampus(
    nombre: 'Entrada → Facultad de Informática',
    puntos: [
      LatLng(-1.2419, -78.5255),
      LatLng(-1.2414, -78.5248),
      LatLng(-1.2410, -78.5242),
      LatLng(-1.2409, -78.5238),
    ],
    accesible: 'Parcial',
  ),
  RutaCampus(
    nombre: 'Facultad → Biblioteca Central',
    puntos: [
      LatLng(-1.2409, -78.5238),
      LatLng(-1.2406, -78.5246),
      LatLng(-1.2402, -78.5256),
    ],
    accesible: 'Sí',
  ),
];

class RutaCampus {
  const RutaCampus({
    required this.nombre,
    required this.puntos,
    required this.accesible,
  });

  final String nombre;
  final List<LatLng> puntos;
  final String accesible;
}
