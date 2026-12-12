import 'package:hive_flutter/hive_flutter.dart';

enum MapaInicio {
  dosD('/map'),
  dosYMedioD('/map25d');

  const MapaInicio(this.ruta);

  static const clave = 'mapa_inicio';
  final String ruta;

  static MapaInicio leer(Box<String>? preferencias) =>
      preferencias?.get(clave) == dosD.name ? dosD : dosYMedioD;
}
