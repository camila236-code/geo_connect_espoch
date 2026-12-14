import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/main.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

const _vino = Color(0xFF7D1726);

void main() {
  late Directory directorio;
  late Box<String> caja;

  void abrirEnConfiguracion(WidgetTester tester) {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/settings';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);
  }

  Future<void> abrirCaja(WidgetTester tester) async {
    caja = (await tester.runAsync(
      () => Hive.openBox<String>('preferencias', path: directorio.path),
    ))!;
  }

  Future<void> conEscritura(
    WidgetTester tester,
    Future<void> Function() accion,
  ) async {
    await tester.runAsync(() async {
      await accion();
      await caja.flush();
    });
    await tester.pumpAndSettle();
  }

  BuildContext contexto(WidgetTester tester) =>
      tester.element(find.text('Alto contraste'));

  setUp(() {
    directorio = Directory.systemTemp.createTempSync('geo_accesibilidad_');
  });

  tearDown(() async {
    if (Hive.isBoxOpen('preferencias')) {
      await Hive.box<String>('preferencias').close();
    }
    directorio.deleteSync(recursive: true);
  });

  testWidgets('alto contraste se guarda y cambia el tema de toda la app', (
    tester,
  ) async {
    abrirEnConfiguracion(tester);
    await abrirCaja(tester);
    await tester.pumpWidget(GeoConnectApp(preferencias: caja));
    await tester.pumpAndSettle();

    await conEscritura(tester, () => tester.tap(find.text('Alto contraste')));

    expect(caja.get('altoContraste'), 'true');
    expect(Theme.of(contexto(tester)).colorScheme.primary, _vino);
  });

  testWidgets('tamaño de texto se guarda y se aplica', (tester) async {
    abrirEnConfiguracion(tester);
    await abrirCaja(tester);
    await tester.pumpWidget(GeoConnectApp(preferencias: caja));
    await tester.pumpAndSettle();

    await conEscritura(
      tester,
      () => tester.drag(find.byType(Slider), const Offset(2000, 0)),
    );

    expect(caja.get('tamanoTexto'), '1.6');
    expect(MediaQuery.textScalerOf(contexto(tester)).scale(10), 16);
  });

  testWidgets('modo oscuro se aplica y queda guardado', (tester) async {
    abrirEnConfiguracion(tester);
    await abrirCaja(tester);
    await tester.pumpWidget(GeoConnectApp(preferencias: caja));
    await tester.pumpAndSettle();

    final modo = find.widgetWithText(ListTile, 'Modo oscuro');
    await tester.ensureVisible(modo);
    await conEscritura(
      tester,
      () =>
          tester.tap(find.descendant(of: modo, matching: find.byType(Switch))),
    );

    expect(caja.get('modoOscuro'), 'true');
    expect(Theme.of(tester.element(modo)).brightness, Brightness.dark);
  });

  testWidgets('restaura las preferencias al reabrir', (tester) async {
    abrirEnConfiguracion(tester);
    await abrirCaja(tester);
    await tester.runAsync(() async {
      await caja.put('altoContraste', 'true');
      await caja.put('tamanoTexto', '1.6');
      await caja.close();
    });
    await abrirCaja(tester);
    await tester.pumpWidget(GeoConnectApp(preferencias: caja));
    await tester.pumpAndSettle();

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    await tester.scrollUntilVisible(find.byType(Slider), 200);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 1.6);
  });

  testWidgets('sin almacenamiento la configuración sigue funcionando', (
    tester,
  ) async {
    abrirEnConfiguracion(tester);
    await tester.pumpWidget(const GeoConnectApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alto contraste'));
    await tester.ensureVisible(find.byType(Slider));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), const Offset(2000, 0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });

  testWidgets('Acerca de muestra el aviso académico', (tester) async {
    abrirEnConfiguracion(tester);
    await tester.pumpWidget(const GeoConnectApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Acerca de Geo Connect'), 200);
    await tester.ensureVisible(find.text('Acerca de Geo Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acerca de Geo Connect'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('no es una aplicación oficial de la ESPOCH'),
      findsOneWidget,
    );
  });
}
