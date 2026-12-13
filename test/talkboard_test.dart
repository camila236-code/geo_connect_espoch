import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/talkboard/talkboard_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Carga el catálogo JSON y filtra por categoría', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TalkBoardPage()));
    await tester.pumpAndSettle();

    expect(find.textContaining('57 pictogramas'), findsOneWidget);
    expect(find.text('Todas'), findsOneWidget);
    expect(find.text('Saludos'), findsOneWidget);
    expect(find.text('Hola'), findsOneWidget);

    await tester.tap(find.text('Respuestas'));
    await tester.pumpAndSettle();

    expect(find.text('Sí'), findsOneWidget);
    expect(find.text('Hola'), findsNothing);
  });

  testWidgets('Frase rápida y categoría Áreas FIE funcionan', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TalkBoardPage()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('¿Dónde está Telemática?'));
    await tester.pump();
    expect(find.text('¿Dónde está Telemática?'), findsNWidgets(2));
    expect(find.text('Mapa 2.5D'), findsOneWidget);

    await tester.tap(find.text('Áreas FIE'));
    await tester.pumpAndSettle();

    expect(find.text('Telemática'), findsOneWidget);
    expect(find.text('Lab. de Redes'), findsOneWidget);
  });

  testWidgets('Arma frase, quita el último y borra todo', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TalkBoardPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hola'));
    await tester.pump();
    await tester.tap(find.text('Gracias'));
    await tester.pump();

    expect(find.text('Hola Gracias'), findsOneWidget);
    expect(find.byType(InputChip), findsNWidgets(2));

    await tester.tap(find.text('Último'));
    await tester.pump();

    expect(find.text('Hola Gracias'), findsNothing);
    expect(find.byType(InputChip), findsOneWidget);
    expect(find.text('Hola'), findsNWidgets(3));

    await tester.tap(find.text('Borrar'));
    await tester.pump();

    expect(find.byType(InputChip), findsNothing);
    expect(
      find.text('Toca los pictogramas para formar una frase'),
      findsOneWidget,
    );
  });

  testWidgets('Reproducir con frase vacía muestra aviso', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TalkBoardPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reproducir'));
    await tester.pump();

    expect(find.text('Primero elige un pictograma'), findsOneWidget);
  });

  testWidgets('con texto a 1.6 las etiquetas caben en un teléfono de 320 dp', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1400);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MaterialApp(home: TalkBoardPage()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final etiqueta = find.text('Lab. de Redes');
    await tester.scrollUntilVisible(
      etiqueta,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final boton = find.ancestor(
      of: etiqueta,
      matching: find.byType(ElevatedButton),
    );
    expect(
      tester.getRect(etiqueta).bottom,
      lessThanOrEqualTo(tester.getRect(boton).bottom),
    );
  });
}
