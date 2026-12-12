import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/calendario/calendario_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('muestra fechas próximas y conserva los eventos en curso', (
    tester,
  ) async {
    Future<void> mostrar(DateTime hoy) =>
        tester.pumpWidget(MaterialApp(home: CalendarioPage(hoy: hoy)));

    final refuerzo = find.text('Actividades de refuerzo académico');
    final recuperacion = find.text('Evaluaciones de recuperación');

    await mostrar(DateTime(2027, 1, 20, 14));
    expect(
      tester.getTopLeft(refuerzo).dy,
      lessThan(tester.getTopLeft(recuperacion).dy),
    );
    expect(find.text('Último día de clases'), findsNothing);
    await mostrar(DateTime(2027, 1, 22, 23));
    expect(refuerzo, findsOneWidget);
    await mostrar(DateTime(2027, 1, 23));
    expect(refuerzo, findsNothing);
  });

  testWidgets('conserva la fuente después de la última fecha', (tester) async {
    Uri? destino;
    await tester.pumpWidget(
      MaterialApp(
        home: CalendarioPage(
          hoy: DateTime(2027, 2, 10),
          abrir: (url) async {
            destino = url;
            return true;
          },
        ),
      ),
    );
    expect(find.text('No hay próximas fechas en esta copia'), findsOneWidget);
    await tester.tap(find.text('Ver calendario oficial'));
    await tester.pump();
    expect(
      destino,
      Uri.parse('https://www.espoch.edu.ec/calendario-academico-2/'),
    );
  });
}
