import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/main.dart';
import 'package:geo_connect_espoch/modules/geo/mapa_inicio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Muestra el menú principal con los cinco módulos', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/home';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const GeoConnectApp());

    expect(find.text('Geo Connect ESPOCH'), findsOneWidget);
    expect(find.text('¿Qué necesitas hoy?'), findsOneWidget);
    expect(find.text('TalkBoard Connect'), findsOneWidget);
    expect(find.text('Voz a texto'), findsOneWidget);
    expect(find.text('GeoESPOCH'), findsOneWidget);
    expect(find.text('Alertas'), findsOneWidget);
    expect(find.text('Configuración'), findsOneWidget);
  });

  testWidgets('Recuerda la elección de mapa al reiniciar la app', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/settings';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);

    final directorio = Directory.systemTemp.createTempSync('geo_mapa_inicio_');
    final ruta = directorio.path;
    var preferencias = (await tester.runAsync(
      () => Hive.openBox<String>('preferencias', path: ruta),
    ))!;
    addTearDown(() async {
      await preferencias.close();
      directorio.deleteSync(recursive: true);
    });

    MapaInicio? seleccionado() => tester
        .widget<RadioGroup<MapaInicio>>(find.byType(RadioGroup<MapaInicio>))
        .groupValue;

    await tester.pumpWidget(GeoConnectApp(preferencias: preferencias));
    expect(seleccionado(), MapaInicio.dosYMedioD);

    await tester.runAsync(() async {
      await tester.tap(find.text('Mapa 2D'));
      await preferencias.flush();
    });
    await tester.pumpAndSettle();
    expect(seleccionado(), MapaInicio.dosD);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await preferencias.close();
      preferencias = await Hive.openBox<String>('preferencias', path: ruta);
    });
    await tester.pumpWidget(GeoConnectApp(preferencias: preferencias));
    expect(seleccionado(), MapaInicio.dosD);
    expect(MapaInicio.leer(preferencias).ruta, '/map');
  });
}
