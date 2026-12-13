import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/main.dart';
import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:geo_connect_espoch/widgets/barra_principal.dart';
import 'package:go_router/go_router.dart';
import 'package:geo_connect_espoch/modules/geo/edificio_page.dart';
import 'package:geo_connect_espoch/modules/geo/facultad_page.dart';
import 'package:geo_connect_espoch/modules/geo/ingreso_page.dart';
import 'package:geo_connect_espoch/modules/geo/planos_fie_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Cada aula tiene pasos y códigos únicos por bloque', () {
    for (final edificio in edificiosConAulas) {
      final codigos = <String>{};
      expect(edificio.pisos, isNotEmpty);
      expect(edificio.aulas, isNotEmpty);
      for (final piso in edificio.pisos) {
        for (final aula in piso.aulas) {
          expect(aula.pasos, isNotEmpty, reason: '${aula.codigo} sin pasos');
          expect(aula.pisoNumero, piso.numero);
          expect(codigos.add(aula.codigo), isTrue,
              reason: 'Código repetido en ${edificio.id}: ${aula.codigo}');
        }
      }
    }
  });

  test('La FIE tiene más de un bloque con aulas', () {
    final bloques = edificiosDeLugar(lugarFie);
    expect(bloques.length, greaterThanOrEqualTo(2));
    for (final bloque in bloques) {
      expect(bloque.entrada.trim(), isNotEmpty);
    }
  });

  test('Los bloques se buscan por id y no se mezclan', () {
    final bloque = edificioPorId('fie-b1');
    expect(bloque, isNotNull);
    expect(bloque!.nombre, 'Bloque 1');

    final aula = bloque.buscarAula('fie-b1-p13');
    expect(aula, isNotNull);
    expect(aula!.pisoNombre, 'Primer piso');
    expect(bloque.buscarAula('no-existe'), isNull);
    expect(edificioPorId('no-existe'), isNull);
  });

  testWidgets('La lista de bloques de la FIE muestra los edificios',
      (tester) async {
    _tamanoTelefono(tester);
    await tester.pumpWidget(
      MaterialApp(home: FacultadPage(lugar: lugarFie)),
    );

    expect(find.textContaining('¿En qué bloque'), findsOneWidget);
    expect(find.text('Bloque 1'), findsOneWidget);
    expect(find.text('Bloque 2'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Bloque 3'), 200);
    expect(find.text('Bloque 3'), findsOneWidget);
  });

  testWidgets('La lista de aulas muestra el aviso de validación',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: EdificioPage(edificioId: 'fie-b1')),
    );

    expect(find.text('Planta baja'), findsWidgets);
    expect(find.text('Primer piso'), findsWidgets);
    expect(find.text('PB-1'), findsOneWidget);
    expect(find.textContaining('EJEMPLO - VALIDAR'), findsOneWidget);
  });

  testWidgets('Cada bloque de la FIE ofrece ver su ingreso', (tester) async {
    _tamanoTelefono(tester);
    await tester.pumpWidget(
      MaterialApp(home: FacultadPage(lugar: lugarFie)),
    );

    for (final nombre in ['Bloque 1', 'Bloque 2', 'Bloque 3']) {
      await tester.scrollUntilVisible(find.text(nombre), 200);
      final tarjeta = find.ancestor(
        of: find.text(nombre),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: tarjeta, matching: find.text('Ver ingreso')),
        findsOneWidget,
      );
    }
  });

  testWidgets('La galería del ingreso avisa cuando falta la foto',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: IngresoPage(edificioId: 'fie-b1', ingresoId: 'fie-b1-i1'),
      ),
    );

    expect(find.text('Foto pendiente'), findsOneWidget);
    expect(find.textContaining('Ingreso principal'), findsWidgets);
    expect(find.textContaining('EJEMPLO - VALIDAR'), findsOneWidget);
  });

  test('Los planos y fotos registrados existen en disco', () {
    for (final plano in planosFie) {
      expect(File(plano.asset).existsSync(), isTrue,
          reason: 'Falta el archivo ${plano.asset}');
    }
    for (final edificio in edificiosConAulas) {
      for (final ingreso in edificio.ingresos) {
        for (final foto in ingreso.fotos) {
          expect(File(foto).existsSync(), isTrue,
              reason: 'Falta la foto $foto');
        }
      }
    }
  });

  test('Los bloques y sus ingresos tienen ids únicos', () {
    final idsBloques = <String>{};
    for (final edificio in edificiosConAulas) {
      expect(idsBloques.add(edificio.id), isTrue,
          reason: 'Bloque repetido: ${edificio.id}');
      final idsIngresos = <String>{};
      for (final ingreso in edificio.ingresos) {
        expect(idsIngresos.add(ingreso.id), isTrue,
            reason: 'Ingreso repetido: ${ingreso.id}');
        expect(ingreso.titulo.trim(), isNotEmpty);
      }
    }
  });

  testWidgets('Los planos de la FIE avisan que son de evacuación',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PlanosFiePage()));

    expect(find.textContaining('Planos de evacuación'), findsOneWidget);
    expect(find.text('Planta baja'), findsOneWidget);
    expect(find.text('Segundo piso'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Falta el plano del primer piso'),
      200,
    );
    expect(find.textContaining('Falta el plano del primer piso'),
        findsOneWidget);
  });

  testWidgets('La facultad ofrece abrir los planos de la FIE',
      (tester) async {
    _tamanoTelefono(tester);
    await tester.pumpWidget(
      MaterialApp(home: FacultadPage(lugar: lugarFie)),
    );

    expect(find.text('Planos de la FIE'), findsOneWidget);
  });

  testWidgets('Navegar a la FIE y abrir un aula funciona sin errores',
      (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/yankay';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const GeoConnectApp());
    final router = GoRouter.of(tester.element(find.byType(BarraPrincipal)));
    router.push('/facultad/${Uri.encodeComponent(lugarFie)}');
    await tester.pumpAndSettle();
    expect(find.text('Bloque 1'), findsOneWidget);

    await tester.tap(find.text('Aulas').first);
    await tester.pumpAndSettle();
    expect(find.text('P1-3'), findsOneWidget);

    await tester.tap(find.text('P1-3'));
    await tester.pumpAndSettle();
    expect(find.text('Ver todos los pasos'), findsOneWidget);
  });

  test('Los assets GeoJSON 2.5D del campus y FIE existen y son válidos', () {
    final campusFile = File('assets/gis/campus_buildings.geojson');
    final fieFile = File('assets/gis/fie_aulas_all.geojson');
    expect(campusFile.existsSync(), isTrue);
    expect(fieFile.existsSync(), isTrue);

    final campus = jsonDecode(campusFile.readAsStringSync()) as Map<String, dynamic>;
    final fie = jsonDecode(fieFile.readAsStringSync()) as Map<String, dynamic>;
    expect((campus['features'] as List).length, 149);
    expect((fie['features'] as List).length, 29);
  });
}

/// Pantalla de un teléfono como el Pixel del emulador (360x800 dp).
void _tamanoTelefono(WidgetTester tester) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(1080, 2400);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
