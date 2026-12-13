import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/widgets/controles_mapa.dart';
import 'package:geo_connect_espoch/widgets/menu_pisos.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget hijo) => MaterialApp(
  home: Scaffold(body: Center(child: hijo)),
);

void main() {
  testWidgets('cerrado muestra solo el botón con el piso actual', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(MenuPisos(pisoActivo: null, alSeleccionar: (_) {})),
    );
    expect(find.text('Pisos · Ext'), findsOneWidget);
    expect(find.text('P1'), findsNothing);
  });

  testWidgets('al abrir muestra los pisos y al elegir uno avisa y se cierra', (
    tester,
  ) async {
    int? elegido = -1;
    await tester.pumpWidget(
      _app(MenuPisos(pisoActivo: null, alSeleccionar: (p) => elegido = p)),
    );
    await tester.tap(find.text('Pisos · Ext'));
    await tester.pumpAndSettle();
    for (final piso in ['P2', 'P1', 'PB', 'Ext']) {
      expect(find.text(piso), findsOneWidget);
    }

    await tester.tap(find.text('P1'));
    await tester.pumpAndSettle();
    expect(elegido, 1);
    expect(find.text('P2'), findsNothing);
  });

  testWidgets('el botón indica el piso elegido', (tester) async {
    await tester.pumpWidget(
      _app(MenuPisos(pisoActivo: 0, alSeleccionar: (_) {})),
    );
    expect(find.text('Pisos · PB'), findsOneWidget);
  });

  testWidgets('los botones de zoom acercan y alejan', (tester) async {
    var acercar = 0, alejar = 0;
    await tester.pumpWidget(
      _app(BotonesZoom(alAcercar: () => acercar++, alAlejar: () => alejar++)),
    );
    await tester.tap(find.byTooltip('Acercar'));
    await tester.tap(find.byTooltip('Alejar'));
    expect((acercar, alejar), (1, 1));
    expect(
      tester.getSize(find.byTooltip('Acercar')).height,
      greaterThanOrEqualTo(48),
    );
  });
}
