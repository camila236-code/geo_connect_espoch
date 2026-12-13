import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';
import 'package:material_ui/material_ui.dart';

const _rojo = Color(0xFFA62230);
const _vino = Color(0xFF7D1726);

Widget _app(EncabezadoPoli encabezado) => MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _rojo)
        .copyWith(primary: _rojo, tertiary: _vino),
  ),
  home: Scaffold(appBar: encabezado),
);

void main() {
  testWidgets('muestra título y subtítulo institucional por defecto', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const EncabezadoPoli(titulo: 'Cuenta')));
    expect(find.text('Cuenta'), findsOneWidget);
    expect(find.text('ESPOCH · Telemática'), findsOneWidget);
  });

  testWidgets('usa el subtítulo recibido', (tester) async {
    await tester.pumpWidget(
      _app(
        const EncabezadoPoli(
          titulo: 'Yankay',
          subtitulo: 'yankay2.espoch.edu.ec',
        ),
      ),
    );
    expect(find.text('yankay2.espoch.edu.ec'), findsOneWidget);
    expect(find.text('ESPOCH · Telemática'), findsNothing);
  });

  testWidgets(
    'pinta el degradado rojo-vino con esquinas inferiores redondeadas',
    (tester) async {
      await tester.pumpWidget(_app(const EncabezadoPoli(titulo: 'Cuenta')));
      final caja = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(EncabezadoPoli),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoracion = caja.decoration as BoxDecoration;
      expect((decoracion.gradient! as LinearGradient).colors, [_rojo, _vino]);
      expect(
        decoracion.borderRadius,
        const BorderRadius.vertical(bottom: Radius.circular(24)),
      );
    },
  );

  testWidgets('el degradado cubre todo el alto de la cabecera', (tester) async {
    await tester.pumpWidget(_app(const EncabezadoPoli(titulo: 'Cuenta')));
    final fondo = find
        .descendant(
          of: find.byType(EncabezadoPoli),
          matching: find.byType(DecoratedBox),
        )
        .first;
    expect(tester.getSize(fondo), tester.getSize(find.byType(EncabezadoPoli)));
  });

  testWidgets('título largo con texto 1.6 no desborda', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 760);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      _app(
        EncabezadoPoli(
          titulo: 'Bloque B1 de la Facultad de Informática y Electrónica · Planta baja',
          leading: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back),
          ),
          acciones: [IconButton(onPressed: () {}, icon: const Icon(Icons.mic))],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('con texto del sistema 1.3 y de la app 1.6 el título cabe', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3 * 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      _app(const EncabezadoPoli(titulo: 'Ingreso principal · Bloque 1')),
    );
    final cabecera = tester.getRect(find.byType(EncabezadoPoli));
    for (final texto in [
      'ESPOCH · Telemática',
      'Ingreso principal · Bloque 1',
    ]) {
      final caja = tester.getRect(find.text(texto));
      expect(caja.top, greaterThanOrEqualTo(cabecera.top), reason: texto);
      expect(caja.bottom, lessThanOrEqualTo(cabecera.bottom), reason: texto);
    }
  });
}
