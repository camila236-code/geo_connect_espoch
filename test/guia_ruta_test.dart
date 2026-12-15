import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/geo/guia_ruta.dart';
import 'package:geo_connect_espoch/services/etiquetas_salas.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('selecciona GPS, punto del mapa o una zona de otro edificio', (
    tester,
  ) async {
    const destino = EtiquetaSala('a', 'ciencias_basicas', 3, 'Aula 301');
    const salida = EtiquetaSala('b', 'bldg_120', 0, 'Sala de Mediciones');
    Object? origen;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                origen = await elegirSalida(context, destino, [
                  destino,
                  salida,
                ]);
              },
              child: const Text('Cómo llegar'),
            ),
          ),
        ),
      ),
    );
    for (final opcion in [
      'Desde mi ubicación GPS',
      'Elegir inicio en el mapa',
      'Sala de Mediciones',
    ]) {
      await tester.tap(find.text('Cómo llegar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Piso 3'), findsOneWidget);
      expect(find.text('Aula 301'), findsNothing);
      if (opcion == salida.nombre) {
        await tester.enterText(find.byType(TextField), 'medici');
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(opcion));
      await tester.pumpAndSettle();
      expect(
        origen,
        opcion == salida.nombre
            ? salida
            : opcion.contains('GPS')
            ? OrigenRuta.gps
            : OrigenRuta.mapa,
      );
    }
  });
}
