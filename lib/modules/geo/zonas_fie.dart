import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:geo_connect_espoch/services/etiquetas_salas.dart';

/// Coordenadas X/Z en metros en el sistema local de cada GLB.
Future<Map<String, dynamic>> cargarPlanosFie() async =>
    jsonDecode(await rootBundle.loadString('assets/gis/zonas_fie.json'))
        as Map<String, dynamic>;

Future<List<EtiquetaSala>> catalogoFie(
  Map<String, EtiquetaSala> remotas,
) async {
  final edificios = await cargarPlanosFie();
  final salas = <String, EtiquetaSala>{};
  edificios.forEach((edificio, planos) {
    for (final plano in planos) {
      final piso = plano['piso'] as int;
      for (final zona in plano['zonas']) {
        final id = zona['id'] as String;
        final remota = remotas[id];
        salas[id] =
            remota != null &&
                remota.edificio == edificio &&
                remota.piso == piso &&
                remota.nombre.trim().isNotEmpty
            ? remota
            : EtiquetaSala(id, edificio, piso, zona['nombre']);
      }
    }
  });
  for (final sala in remotas.values) {
    if (sala.nombre.trim().isNotEmpty) salas.putIfAbsent(sala.id, () => sala);
  }
  return salas.values.toList()..sort(
    (a, b) => a.piso != b.piso
        ? a.piso.compareTo(b.piso)
        : a.nombre.compareTo(b.nombre),
  );
}
