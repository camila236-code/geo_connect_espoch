import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/widgets/ficha_mapa.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('la ficha del mapa se amplía al arrastrar y se puede cerrar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => mostrarFichaMapa(
                context: context,
                titulo: 'Edificio de prueba',
                contenido: (_) => const [Text('Datos de la ficha')],
              ),
              child: const Text('Abrir ficha'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir ficha'));
    await tester.pumpAndSettle();
    final lista = find.byType(ListView);
    final inicio = tester.getTopLeft(lista).dy;
    await tester.drag(lista, const Offset(0, -160));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(lista).dy, lessThan(inicio));
    expect(find.text('Datos de la ficha'), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar ficha'));
    await tester.pumpAndSettle();
    expect(find.text('Edificio de prueba'), findsNothing);
    expect(find.text('Abrir ficha'), findsOneWidget);
  });
}
