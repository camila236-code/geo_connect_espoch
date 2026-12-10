import 'dart:io';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/geo/offline_tiles.dart';
import 'package:geo_connect_espoch/theme/ajustes.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Los ajustes de accesibilidad limitan la escala de texto', () async {
    final ajustes = AjustesAccesibilidad.instancia;

    await ajustes.setEscalaTexto(9);
    expect(ajustes.escalaTexto, 1.6);

    await ajustes.setEscalaTexto(0.1);
    expect(ajustes.escalaTexto, 0.9);

    await ajustes.setEscalaTexto(1.2);
    expect(ajustes.escalaTexto, 1.2);
  });

  test('El proveedor de teselas arma la ruta local y la URL de red', () {
    final proveedor = TeselasCampus();
    final imagen = proveedor.getImage(
      const TileCoordinates(36890, 66138, 17),
      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
    );

    expect(imagen, isA<ImageProvider>());
    expect(
      imagen.toString(),
      contains('assets/tiles/17_36890_66138.png'),
    );
  });

  test('La instantánea del campus contiene teselas en zoom 14 a 19', () {
    final carpeta = Directory('assets/tiles');
    final teselas = carpeta
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.png'))
        .toList();

    for (final zoom in [14, 15, 16, 17, 18, 19]) {
      final delZoom =
          teselas.where((n) => n.startsWith('${zoom}_')).length;
      expect(delZoom, greaterThan(0), reason: 'Falta el zoom $zoom');
    }
  });
}
