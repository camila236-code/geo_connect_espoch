import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/talkboard/talkboard_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Carga el catálogo JSON y filtra por categoría', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TalkBoardPage()));
    await tester.pumpAndSettle();

    expect(find.textContaining('45 pictogramas'), findsOneWidget);
    expect(find.text('Todas'), findsOneWidget);
    expect(find.text('Saludos'), findsOneWidget);
    expect(find.text('Hola'), findsOneWidget);

    await tester.tap(find.text('Respuestas'));
    await tester.pumpAndSettle();

    expect(find.text('Sí'), findsOneWidget);
    expect(find.text('Hola'), findsNothing);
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
}
