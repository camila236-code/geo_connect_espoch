import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/main.dart';
import 'package:geo_connect_espoch/widgets/barra_principal.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('muestra las cinco pestañas con Mapa en el centro', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 760);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final ruta in ['/map', '/map25d']) {
      await tester.pumpWidget(
        MaterialApp(
          home: BarraPrincipal(
            rutaActual: ruta,
            child: const SizedBox.expand(),
          ),
        ),
      );
      final barra = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(barra.selectedIndex, 2);
      expect(
        barra.destinations.cast<NavigationDestination>().map((d) => d.label),
        ['Yankay', 'Calendario', 'Mapa', 'eLearning', 'Cuenta'],
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('mantiene el acceso existente a Configuración y a Cuenta', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/cuenta';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(const GeoConnectApp());
    expect(find.widgetWithText(AppBar, 'Cuenta'), findsOneWidget);
    expect(find.text('Mapa al abrir la app'), findsOneWidget);
    final barra = find.byType(NavigationBar);
    expect(tester.widget<NavigationBar>(barra).selectedIndex, 4);
    await tester.tap(find.text('Yankay').last);
    await tester.pumpAndSettle();
    expect(find.text('Abrir portal oficial'), findsOneWidget);
      expect(find.text('yankay2.espoch.edu.ec'), findsOneWidget);
    expect(tester.widget<NavigationBar>(barra).selectedIndex, 0);

    GoRouter.of(tester.element(barra)).go('/settings');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Configuración'), findsOneWidget);
    expect(find.byTooltip('Volver al menú'), findsOneWidget);
    expect(barra, findsNothing);
  });
}
