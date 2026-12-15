import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/settings/carnet_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('permite guardar, recuperar y borrar la copia del carné', (
    tester,
  ) async {
    final imagen = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jR1sAAAAASUVORK5CYII=',
    );
    Uint8List? guardada;
    final messenger = tester.binding.defaultBinaryMessenger;
    const canal = MethodChannel('geo_connect_espoch/carnet');
    messenger.setMockMethodCallHandler(canal, (llamada) async {
      switch (llamada.method) {
        case 'importar':
          return guardada = imagen;
        case 'borrar':
          guardada = null;
          return null;
        case 'leer':
          return guardada;
        default:
          fail('Operación inesperada: ${llamada.method}');
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(canal, null));

    const app = MaterialApp(home: Scaffold(body: CarnetPage()));
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importar imagen'));
    await tester.pumpAndSettle();
    expect(guardada, imagen);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byType(InteractiveViewer));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cerrar vista ampliada'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar vista ampliada'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('Reemplazar imagen'), findsOneWidget);
    await tester.ensureVisible(find.text('Borrar copia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar copia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar'));
    await tester.pumpAndSettle();
    expect(guardada, isNull);
    expect(find.text('Importar imagen'), findsOneWidget);
  });
}
