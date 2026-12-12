import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/servicios/portal_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('abre el portal oficial al pulsar el botón', (tester) async {
    final llamadas = <Uri>[];
    for (final (titulo, direccion) in const [
      ('Yankay', 'https://yankay2.espoch.edu.ec/'),
      ('eLearning', 'https://elearning.espoch.edu.ec/'),
    ]) {
      final destino = Uri.parse(direccion);
      await tester.pumpWidget(
        MaterialApp(
          home: PortalPage(
            titulo: titulo,
            url: destino,
            abrir: (url) async {
              llamadas.add(url);
              return true;
            },
          ),
        ),
      );
      expect(llamadas, isEmpty);
      await tester.tap(find.text('Abrir portal oficial'));
      await tester.pump();
      expect(llamadas, [destino]);
      llamadas.clear();
    }
  });

  testWidgets('permite reintentar cuando falla la apertura', (tester) async {
    var intentos = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PortalPage(
          titulo: 'Yankay',
          url: Uri.parse('https://yankay2.espoch.edu.ec/'),
          abrir: (_) async {
            intentos++;
            if (intentos == 2) throw StateError('Sin navegador');
            return intentos == 3;
          },
        ),
      ),
    );
    final boton = find.text('Abrir portal oficial');
    for (var i = 0; i < 2; i++) {
      await tester.tap(boton);
      await tester.pumpAndSettle();
      expect(find.text('No se pudo abrir el portal'), findsOneWidget);
    }
    await tester.tap(boton);
    await tester.pumpAndSettle();
    expect(intentos, 3);
    expect(find.text('No se pudo abrir el portal'), findsNothing);
  });
}
