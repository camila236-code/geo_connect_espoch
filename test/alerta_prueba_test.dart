import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/modules/alerts/emergencia.dart';
import 'package:geo_connect_espoch/widgets/barra_principal.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AlertaPrueba alerta;
  late GoRouter router;

  Future<void> montar(
    WidgetTester tester, {
    bool activa = true,
    int segundos = AlertaPrueba.segundosPredeterminados,
  }) async {
    alerta = AlertaPrueba(activa: activa, segundos: segundos);
    router = GoRouter(
      routes: [
        ShellRoute(
          builder: (context, state, child) => BarraPrincipal(
            rutaActual: state.uri.path,
            alerta: alerta,
            child: child,
          ),
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Text('Mapa de prueba')),
            GoRoute(
              path: '/map3d',
              builder: (_, _) => const Text('Mapa 3D de prueba'),
            ),
            GoRoute(
              path: '/cuenta',
              builder: (_, state) => Text(
                state.uri.queryParameters['seccion'] ?? 'Perfil de prueba',
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(alerta.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  }

  final cuenta = find.text('Cuenta');

  testWidgets('el gesto solo solicita SMS al soltar fuera de Cancelar', (
    tester,
  ) async {
    await montar(tester);
    final canal = tester.binding.defaultBinaryMessenger;
    var envios = 0;
    canal.setMockMethodCallHandler(Emergencia.canal, (call) async {
      if (call.method != 'enviarSms') return null;
      envios++;
      return 'enviado';
    });
    addTearDown(() => canal.setMockMethodCallHandler(Emergencia.canal, null));
    alerta.config = const ConfigEmergencia(
      modo: ModoAlerta.directo,
      contactos: [Contacto('Demo', '+12025550101', '')],
    );
    await tester.pumpAndSettle();
    for (final salir in [false, true]) {
      final inicio = tester.getCenter(cuenta);
      final dedo = await tester.startGesture(inicio);
      await tester.pump(const Duration(seconds: 3));
      await dedo.moveTo(
        tester.getCenter(find.text('Suelta aquí para cancelar')),
      );
      await tester.pump();
      expect(envios, 0);
      if (salir) await dedo.moveTo(inicio);
      await dedo.up();
      await tester.pumpAndSettle();
      expect(envios, salir ? 1 : 0);
    }
    expect(find.textContaining('Entrega sin verificar'), findsOneWidget);
  });

  test('una preferencia de mensaje vacía recupera el texto predeterminado', () {
    final alerta = AlertaPrueba(mensaje: '  ');
    addTearDown(alerta.dispose);
    expect(alerta.mensaje, AlertaPrueba.mensajePredeterminado);
  });

  testWidgets('Atrás cierra el resultado sin quitar el mapa 3D apilado', (
    tester,
  ) async {
    await montar(tester);
    router.push('/map3d');
    await tester.pumpAndSettle();
    alerta.completar();
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(alerta.fase, FaseAlertaPrueba.reposo);
    expect(find.text('Mapa 3D de prueba'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Mapa de prueba'), findsOneWidget);
  });

  testWidgets('un toque abre Cuenta y soltar antes de 3 segundos no arma', (
    tester,
  ) async {
    await montar(tester);
    final dedo = await tester.startGesture(tester.getCenter(cuenta));
    await tester.pump(const Duration(milliseconds: 2999));
    expect(alerta.fase, FaseAlertaPrueba.manteniendo);
    await dedo.up();
    await tester.pumpAndSettle();
    expect(alerta.fase, FaseAlertaPrueba.reposo);
    await tester.tap(cuenta);
    await tester.pumpAndSettle();
    expect(find.text('Perfil de prueba'), findsOneWidget);
  });

  testWidgets('soltar tras armar completa una sola vez y pide la vibración', (
    tester,
  ) async {
    await montar(tester);
    final llamadas = <String>[];
    final canal = tester.binding.defaultBinaryMessenger;
    canal.setMockMethodCallHandler(AlertaPrueba.canalVibracion, (
      llamada,
    ) async {
      llamadas.add(llamada.method);
      return null;
    });
    addTearDown(
      () => canal.setMockMethodCallHandler(AlertaPrueba.canalVibracion, null),
    );
    var completadas = 0;
    alerta.addListener(() {
      if (alerta.fase == FaseAlertaPrueba.completada) completadas++;
    });
    final dedo = await tester.startGesture(tester.getCenter(cuenta));
    await tester.pump(const Duration(seconds: 3));
    expect(alerta.fase, FaseAlertaPrueba.armada);
    await tester.pump(const Duration(seconds: 8));
    expect(completadas, 0);
    expect(llamadas, isEmpty);
    await dedo.up();
    await tester.pump();
    expect(find.text('Prueba completada'), findsOneWidget);
    expect(llamadas, ['confirmarPrueba']);
    await tester.pump(const Duration(seconds: 6));
    expect(completadas, 1);
  });

  testWidgets('solo se cancela al soltar dentro de la zona', (tester) async {
    await montar(tester);
    final origen = tester.getCenter(cuenta);
    final dedo = await tester.startGesture(origen);
    await tester.pump(const Duration(seconds: 3));
    final zona = find.text('Suelta aquí para cancelar');
    expect(zona, findsOneWidget);
    await dedo.moveTo(tester.getCenter(zona));
    await tester.pump();
    expect(alerta.fase, FaseAlertaPrueba.armada);
    await dedo.up();
    await tester.pump();
    expect(find.text('Alerta cancelada'), findsOneWidget);
    expect(alerta.fase, FaseAlertaPrueba.reposo);
    expect(find.text('Prueba completada'), findsNothing);
  });

  testWidgets('pasar por Cancelar y soltar fuera confirma', (tester) async {
    await montar(tester);
    final origen = tester.getCenter(cuenta);
    final dedo = await tester.startGesture(origen);
    await tester.pump(const Duration(seconds: 3));
    await dedo.moveTo(tester.getCenter(find.text('Suelta aquí para cancelar')));
    await tester.pump();
    expect(alerta.fase, FaseAlertaPrueba.armada);
    await dedo.moveTo(origen);
    await tester.pump();
    await dedo.up();
    await tester.pump();
    expect(alerta.fase, FaseAlertaPrueba.completada);
  });

  testWidgets('perder el foco con el gesto armado no completa la alerta', (
    tester,
  ) async {
    await montar(tester);
    final dedo = await tester.startGesture(tester.getCenter(cuenta));
    await tester.pump(const Duration(seconds: 3));
    expect(alerta.fase, FaseAlertaPrueba.armada);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await dedo.up();
    await tester.pump();
    expect(alerta.fase, FaseAlertaPrueba.reposo);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets(
    'el umbral es configurable y arrastrar fuera de la zona envía al soltar',
    (tester) async {
      await montar(tester, segundos: 2);
      final origen = tester.getCenter(cuenta);
      final dedo = await tester.startGesture(origen);
      await tester.pump(const Duration(milliseconds: 1999));
      expect(alerta.fase, FaseAlertaPrueba.manteniendo);
      await tester.pump(const Duration(milliseconds: 1));
      expect(alerta.fase, FaseAlertaPrueba.armada);
      await dedo.moveBy(const Offset(0, -120));
      await tester.pump();
      expect(alerta.fase, FaseAlertaPrueba.armada);
      await dedo.up();
      await tester.pump();
      expect(alerta.fase, FaseAlertaPrueba.completada);
    },
  );

  testWidgets('arrastrar fuera o cancelar el toque no inicia una prueba', (
    tester,
  ) async {
    await montar(tester);
    final dedo = await tester.startGesture(tester.getCenter(cuenta));
    await dedo.moveBy(const Offset(-150, 0));
    await tester.pump(const Duration(seconds: 4));
    await dedo.up();
    await tester.pumpAndSettle();
    expect(alerta.fase, FaseAlertaPrueba.reposo);

    final nuevo = await tester.startGesture(tester.getCenter(cuenta));
    await tester.pump(const Duration(seconds: 3));
    await nuevo.cancel();
    await tester.pump(const Duration(seconds: 6));
    expect(alerta.fase, FaseAlertaPrueba.reposo);
  });

  testWidgets('la pulsación larga sin modo de prueba abre Alerta', (
    tester,
  ) async {
    await montar(tester, activa: false);
    final dedo = await tester.startGesture(tester.getCenter(cuenta));
    await tester.pump(const Duration(seconds: 3));
    await dedo.up();
    await tester.pumpAndSettle();
    expect(find.text('alerta'), findsOneWidget);
    expect(alerta.fase, FaseAlertaPrueba.reposo);
  });

  testWidgets('un segundo dedo sobre Cuenta cancela la pulsación', (
    tester,
  ) async {
    await montar(tester);
    final posicion = tester.getCenter(cuenta);
    final primero = await tester.startGesture(posicion);
    await tester.pump(const Duration(seconds: 2));
    final segundo = await tester.startGesture(posicion + const Offset(5, 0));
    await tester.pump(const Duration(seconds: 3));
    await segundo.up();
    await primero.up();
    await tester.pumpAndSettle();
    expect(alerta.fase, FaseAlertaPrueba.reposo);
  });
}
