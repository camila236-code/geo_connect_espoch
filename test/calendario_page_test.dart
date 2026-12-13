import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/calendario/calendario_page.dart';
import 'package:geo_connect_espoch/modules/calendario/datos_calendario.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('cuentaRegresiva', () {
    final fecha = FechaAcademica('X', DateTime(2026, 12, 25));

    test('cuenta días de calendario aunque hoy tenga hora', () {
      expect(
        cuentaRegresiva(fecha, DateTime(2026, 12, 13, 9)),
        'Faltan 12 días',
      );
    });

    test('usa el singular la noche anterior', () {
      expect(
        cuentaRegresiva(fecha, DateTime(2026, 12, 24, 23, 30)),
        'Falta 1 día',
      );
    });

    test('indica que el evento de un día es hoy', () {
      expect(cuentaRegresiva(fecha, DateTime(2026, 12, 25, 8)), 'Es hoy');
    });

    test('indica que un evento de varios días está en curso', () {
      final evento = FechaAcademica(
        'Y',
        DateTime(2027, 1, 18),
        DateTime(2027, 1, 22),
      );
      expect(cuentaRegresiva(evento, DateTime(2027, 1, 20)), 'En curso');
    });
  });

  testWidgets('destaca el próximo evento', (tester) async {
    final hoy = DateTime(2026, 12, 13);
    await tester.pumpWidget(MaterialApp(home: CalendarioPage(hoy: hoy)));

    final tarjeta = find.widgetWithText(Card, 'Próximo');
    expect(tarjeta, findsOneWidget);
    expect(
      find.descendant(of: tarjeta, matching: find.text('Faltan 12 días')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: tarjeta,
        matching: find.text(fechasDesde(hoy).first.titulo),
      ),
      findsOneWidget,
    );
  });

  testWidgets('muestra fechas próximas y conserva los eventos en curso', (
    tester,
  ) async {
    Future<void> mostrar(DateTime hoy) =>
        tester.pumpWidget(MaterialApp(home: CalendarioPage(hoy: hoy)));

    final refuerzo = find.widgetWithText(
      ListTile,
      'Actividades de refuerzo académico',
    );
    final recuperacion = find.widgetWithText(
      ListTile,
      'Evaluaciones de recuperación',
    );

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
    expect(find.text('Próximo'), findsNothing);
    await tester.tap(find.text('Ver calendario oficial'));
    await tester.pump();
    expect(
      destino,
      Uri.parse('https://www.espoch.edu.ec/calendario-academico-2/'),
    );
  });

  testWidgets('la tarjeta Próximo usa el color legible de su fondo', (
    tester,
  ) async {
    final tema = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFA62230),
        contrastLevel: 1,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: tema,
        home: CalendarioPage(hoy: DateTime(2026, 12, 13)),
      ),
    );
    final textos = find.descendant(
      of: find.ancestor(of: find.text('Próximo'), matching: find.byType(Card)),
      matching: find.byType(Text),
    );
    expect(textos, findsNWidgets(4));
    for (final elemento in textos.evaluate()) {
      final texto = elemento.widget as Text;
      final color = DefaultTextStyle.of(elemento).style
          .merge(texto.style)
          .color;
      expect(color, tema.colorScheme.onPrimaryContainer, reason: texto.data);
    }
  });
}
