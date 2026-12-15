import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/modules/alerts/emergencia.dart';
import 'package:geo_connect_espoch/modules/alerts/panel_alerta_prueba.dart';
import 'package:geo_connect_espoch/modules/settings/ajustes_alerta.dart';
import 'package:geo_connect_espoch/modules/settings/perfil_prueba.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';

class _Caja extends Fake implements Box<String> {
  final datos = <String, String>{};
  @override
  String? get(dynamic key, {String? defaultValue}) =>
      datos[key] ?? defaultValue;
  @override
  Future<void> put(dynamic key, String value) async {
    datos[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    datos.remove(key);
  }
}

void main() {
  const config = ConfigEmergencia(
    modo: ModoAlerta.directo,
    contactos: [
      Contacto('Ana', '+12025550101', 'ana@example.org'),
      Contacto('Luis', '+12025550102', ''),
      Contacto('Mar', '', 'mar@example.org'),
    ],
  );
  test(
    'conserva contactos y no convierte una prueba antigua en envío real',
    () {
      expect(
        ConfigEmergencia.leer(null, pruebaAnterior: true).modo,
        ModoAlerta.prueba,
      );
      expect(ConfigEmergencia.leer('texto inválido').real, isFalse);
      final copia = ConfigEmergencia.leer(config.guardar());
      expect(copia.guardar(), config.guardar());
      expect(Contacto.validar('', ''), isNotNull);
      expect(Contacto.validar('123', ''), isNotNull);
      expect(Contacto.validar('', 'a@'), isNotNull);
      expect(
        Contacto.clave(Contacto.limpiar('+593 99 999 9999')),
        '0999999999',
      );
    },
  );

  testWidgets('solo dispara al confirmar y separa los resultados de cada SMS', (
    tester,
  ) async {
    final alerta = AlertaPrueba(config: config);
    final llamadas = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(Emergencia.canal, (call) async {
      if (call.method != 'enviarSms') return null;
      llamadas.add(call.arguments['numero']);
      expect(call.arguments['texto'], contains(alerta.mensaje));
      return llamadas.length == 1 ? 'enviado' : 'fallo';
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(Emergencia.canal, null),
    );
    addTearDown(alerta.dispose);
    alerta
      ..presionar()
      ..armar()
      ..cancelar()
      ..soltar()
      ..completar();
    await tester.pump();
    expect(llamadas, isEmpty);
    alerta
      ..presionar()
      ..armar()
      ..soltar()
      ..soltar()
      ..confirmarEmergencia();
    await tester.pumpAndSettle();
    expect(llamadas, ['+12025550101', '+12025550102']);
    expect(alerta.enviando, isFalse);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PanelAlertaPrueba(alerta: alerta)),
      ),
    );
    expect(find.textContaining('Entrega sin verificar'), findsOneWidget);
    expect(find.textContaining('Falló el envío'), findsOneWidget);
    expect(find.text('Abrir Mensajes'), findsOneWidget);
    expect(find.text('Preparar correo'), findsNWidgets(2));
    alerta
      ..cancelar()
      ..config = config.cambiar(modo: ModoAlerta.manual)
      ..confirmarEmergencia();
    await tester.pumpAndSettle();
    expect(llamadas, hasLength(2));
    expect(alerta.estados.values, everyElement('manual'));
  });

  testWidgets('guarda un contacto y ofrece envío manual al denegar SMS', (
    tester,
  ) async {
    final caja = _Caja();
    final alerta = AlertaPrueba();
    addTearDown(alerta.dispose);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(Emergencia.canal, (call) async {
      expect(call.method, 'permisoSms');
      return false;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(Emergencia.canal, null),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AjustesAlerta(preferencias: caja, alerta: alerta),
        ),
      ),
    );
    Future<void> pulsar(String texto) async {
      await tester.ensureVisible(find.text(texto));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    await pulsar('Agregar contacto');
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .first,
      'Ana',
    );
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .at(1),
      '+1 202 555 0101',
    );
    await pulsar('Guardar contacto');
    expect(alerta.config.contactos.single.telefono, '+12025550101');
    expect(alerta.activa, isFalse);
    await pulsar('Activar alerta real');
    await pulsar('Activar');
    expect(
      ConfigEmergencia.leer(caja.get(ConfigEmergencia.clave)).modo,
      ModoAlerta.manual,
    );
    await tester.tap(find.byTooltip('Quitar a Ana'));
    await tester.pumpAndSettle();
    await pulsar('Quitar');
    expect(alerta.activa, isFalse);
    expect(alerta.config.contactos, isEmpty);
  });

  testWidgets(
    'al reabrir el perfil solo recupera el correo y permite cerrar sesión',
    (tester) async {
      final caja = _Caja();
      final app = MaterialApp(
        home: Scaffold(body: PerfilPrueba(preferencias: caja)),
      );
      await tester.pumpWidget(app);
      await tester.enterText(
        find.byType(TextFormField).first,
        'demo@espoch.edu.ec',
      );
      await tester.enterText(find.byType(TextFormField).last, 'ficticia');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(caja.datos.values, ['demo@espoch.edu.ec']);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app);
      expect(find.text('demo@espoch.edu.ec'), findsOneWidget);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(caja.datos, isEmpty);
    },
  );
}
