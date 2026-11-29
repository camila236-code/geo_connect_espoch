import 'package:latlong2/latlong.dart';

/// Lugar del campus ESPOCH con coordenadas y metadata de accesibilidad.
class Lugar {
  const Lugar({
    required this.nombre,
    required this.categoria,
    required this.ubicacion,
    required this.descripcion,
    required this.accesible,
  });

  final String nombre;
  final String categoria;
  final LatLng ubicacion;
  final String descripcion;
  final String accesible;
}
