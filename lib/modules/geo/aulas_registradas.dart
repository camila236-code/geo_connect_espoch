import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:geo_connect_espoch/services/etiquetas_salas.dart';
import 'package:material_ui/material_ui.dart';

Future<List<EtiquetaSala>> cargarAulasRegistradas(
  Future<Map<String, EtiquetaSala>> etiquetas,
) async {
  final json = jsonDecode(
    await rootBundle.loadString('assets/gis/fie_aulas_all.geojson'),
  );
  final remotas = await etiquetas;
  final salas = <EtiquetaSala>[];
  final ids = <String>{};
  for (final ft in json['features']) {
    final p = ft['properties'];
    ids.add(p['id']);
    if (p['category'] != 'aula') continue;
    final local = EtiquetaSala(
      p['id'],
      p['building_id'],
      p['floor'],
      p['name'],
    );
    final remota = remotas[local.id];
    salas.add(
      remota != null &&
              remota.edificio == local.edificio &&
              remota.piso == local.piso
          ? remota
          : local,
    );
  }
  salas.addAll(remotas.values.where((s) => !ids.contains(s.id)));
  salas.sort(
    (a, b) => a.piso != b.piso
        ? a.piso.compareTo(b.piso)
        : a.nombre.compareTo(b.nombre),
  );
  return salas;
}

class AulasRegistradas extends StatelessWidget {
  const AulasRegistradas({
    super.key,
    required this.edificio,
    required this.aulas,
  });
  final String edificio;
  final Future<List<EtiquetaSala>> aulas;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<EtiquetaSala>>(
    future: aulas,
    builder: (_, snapshot) {
      if (snapshot.hasError) {
        return const Text('No se pudo cargar el catálogo de aulas.');
      }
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final salas = snapshot.data!.where((s) => s.edificio == edificio);
      if (salas.isEmpty) {
        return const Text('Sin aulas registradas en el catálogo disponible.');
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aulas registradas',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final s in salas)
            Text(
              '${s.nombre} · ${s.piso == 0 ? 'Planta baja' : 'Piso ${s.piso}'}',
            ),
        ],
      );
    },
  );
}
