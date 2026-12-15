import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/main.dart';
import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/widgets/barra_principal.dart';
import 'package:geo_connect_espoch/widgets/icono_navegacion.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Finder destino(String nombre) => find.byKey(ValueKey('destino-$nombre'));
  Finder icono(SimboloNavegacion simbolo) => find.byWidgetPredicate(
    (widget) => widget is IconoNavegacion && widget.simbolo == simbolo,
  );

  void verificarSeleccion(WidgetTester tester, String nombre) {
    expect(tester.widget<Semantics>(destino(nombre)).properties.selected, true);
  }

  testWidgets(
    'mantiene Mapa al centro y usa la barra roja en todas las rutas',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 760);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final alerta = AlertaPrueba();
      addTearDown(alerta.dispose);
      const rojo = Color(0xFFA62230);
      for (final (ruta, seleccion, color) in const [
        ('/map', 'Mapa', rojo),
        ('/yankay', 'Yankay', rojo),
        ('/calendario', 'Calendario', rojo),
        ('/elearning', 'eLearning', rojo),
        ('/cuenta', 'Cuenta', rojo),
        ('/cuenta/configuracion', 'Cuenta', rojo),
        ('/map3d', 'Mapa', rojo),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: rojo)
                  .copyWith(primary: rojo),
            ),
            home: BarraPrincipal(
              rutaActual: ruta,
              alerta: alerta,
              child: const SizedBox.expand(),
            ),
          ),
        );
        verificarSeleccion(tester, seleccion);
        final fondo = tester.widget<AnimatedContainer>(
          find.byKey(const ValueKey('fondo-barra-principal')),
        );
        expect((fondo.decoration as BoxDecoration).color, color);
        final posiciones = [
          for (final nombre in [
            'Yankay',
            'Calendario',
            'Mapa',
            'eLearning',
            'Cuenta',
          ])
            tester.getCenter(destino(nombre)).dx,
        ];
        final indicador = tester.widget<AnimatedAlign>(
          find.byKey(const ValueKey('indicador-barra-principal')),
        );
        final indice = [
          'Yankay',
          'Calendario',
          'Mapa',
          'eLearning',
          'Cuenta',
        ].indexOf(seleccion);
        expect(indicador.alignment, Alignment(indice / 2 - 1, -1));
        expect(posiciones, orderedEquals([...posiciones]..sort()));
        expect(tester.getCenter(destino('Mapa')).dx, 180);
        expect(
          tester.getTopLeft(icono(SimboloNavegacion.mapa)).dy,
          lessThan(tester.getTopLeft(icono(SimboloNavegacion.cuenta)).dy),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'anima solo el icono seleccionado y respeta movimiento reducido',
    (tester) async {
      final alerta = AlertaPrueba();
      addTearDown(alerta.dispose);

      Widget app(String ruta, {bool reducirMovimiento = false}) => MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reducirMovimiento),
          child: child!,
        ),
        home: BarraPrincipal(
          rutaActual: ruta,
          alerta: alerta,
          child: const SizedBox.expand(),
        ),
      );

      CustomPainter trazos(SimboloNavegacion simbolo) => tester
          .widget<CustomPaint>(
            find.descendant(
              of: icono(simbolo),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter!;

      await tester.pumpWidget(app('/map'));
      await tester.pumpAndSettle();
      final calendario = trazos(SimboloNavegacion.calendario);
      final cuenta = trazos(SimboloNavegacion.cuenta);

      await tester.pumpWidget(app('/calendario'));
      await tester.pump(const Duration(milliseconds: 160));
      expect(
        trazos(SimboloNavegacion.calendario).shouldRepaint(calendario),
        true,
      );
      expect(trazos(SimboloNavegacion.cuenta).shouldRepaint(cuenta), false);
      await tester.pumpAndSettle();
      expect(
        trazos(SimboloNavegacion.calendario).shouldRepaint(calendario),
        false,
      );

      await tester.pumpWidget(app('/cuenta', reducirMovimiento: true));
      await tester.pump(const Duration(milliseconds: 160));
      expect(trazos(SimboloNavegacion.cuenta).shouldRepaint(cuenta), false);
    },
  );

  testWidgets('mantiene el acceso existente a Configuración y a Cuenta', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/cuenta';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(const GeoConnectApp());
    expect(find.widgetWithText(AppBar, 'Cuenta'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Perfil'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Alerta'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Configuración'), findsOneWidget);
    await tester.tap(find.text('Configuración'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    const llaveTransicion = ValueKey('tarjeta-cuenta-en-transicion');
    expect(find.byKey(llaveTransicion), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Mapa al abrir la app'), findsOneWidget);
    final barra = find.byType(BarraPrincipal);
    verificarSeleccion(tester, 'Cuenta');
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(find.byKey(llaveTransicion), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Configuración'), findsOneWidget);
    await tester.tap(find.text('Yankay').last);
    await tester.pumpAndSettle();
    expect(find.text('yankay2.espoch.edu.ec'), findsOneWidget);
    verificarSeleccion(tester, 'Yankay');

    GoRouter.of(tester.element(barra)).go('/settings');
    await tester.pumpAndSettle();
    expect(find.text('Mapa al abrir la app'), findsOneWidget);
    verificarSeleccion(tester, 'Cuenta');
    await tester.tap(destino('Cuenta'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Configuración'), findsOneWidget);

    GoRouter.of(tester.element(barra)).go('/help');
    await tester.pumpAndSettle();
    expect(find.text('Modo de prueba'), findsOneWidget);
    expect(
      find.text('Agrega contactos y activa la alerta para pedir ayuda.'),
      findsOneWidget,
    );
  });

  testWidgets('permite probar la alerta desde Cuenta sin mantener pulsado', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/help';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const GeoConnectApp());

    await tester.tap(find.widgetWithText(SwitchListTile, 'Modo de prueba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Probar alerta'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar alerta de prueba'), findsOneWidget);
    await tester.tap(find.text('Iniciar prueba'));
    await tester.pumpAndSettle();
    expect(find.text('Prueba completada'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.text('Prueba completada'), findsNothing);
  });

  testWidgets('el modo guardado se aplica aunque se cierre Cuenta', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/help';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);
    final preferencias = _PreferenciasConEscrituraPendiente();
    await tester.pumpWidget(GeoConnectApp(preferencias: preferencias));

    await tester.tap(find.widgetWithText(SwitchListTile, 'Modo de prueba'));
    await tester.pump();
    await tester.tap(find.text('Yankay'));
    await tester.pumpAndSettle();
    preferencias.escritura.complete();
    await tester.pumpAndSettle();

    final dedo = await tester.startGesture(
      tester.getCenter(find.text('Cuenta')),
    );
    await tester.pump(
      const Duration(seconds: AlertaPrueba.segundosPredeterminados),
    );
    await dedo.up();
    await tester.pumpAndSettle();
    expect(find.text('Prueba completada'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'la sesión institucional de prueba valida el dominio y permite cerrar',
    (tester) async {
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.defaultRouteNameTestValue = '/cuenta';
      addTearDown(dispatcher.clearDefaultRouteNameTestValue);
      await tester.pumpWidget(const GeoConnectApp());
      await tester.tap(find.widgetWithText(ListTile, 'Perfil'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'usuario@otro.edu.ec',
      );
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(
        find.text('Usa un correo con el dominio @espoch.edu.ec.'),
        findsOneWidget,
      );
      expect(find.text('Escribe una contraseña ficticia.'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Estudiante.Demo@espoch.edu.ec',
      );
      await tester.enterText(find.byType(TextFormField).last, 'x');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('estudiante.demo@espoch.edu.ec'), findsOneWidget);
      expect(find.text('Sesión del prototipo'), findsOneWidget);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Iniciar sesión'), findsOneWidget);
    },
  );
}

class _PreferenciasConEscrituraPendiente extends Fake implements Box<String> {
  final escritura = Completer<void>();

  @override
  String? get(dynamic key, {String? defaultValue}) => defaultValue;

  @override
  Future<void> put(dynamic key, String value) => escritura.future;

  // La app escucha las claves de accesibilidad; esta caja nunca las cambia.
  @override
  Stream<BoxEvent> watch({dynamic key}) => const Stream.empty();
}
