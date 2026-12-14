import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/geo/modelos_3d.dart';
import 'package:geo_connect_espoch/services/servidor_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('cada modelo existe y apunta a un edificio del mapa', () {
    final campus = jsonDecode(
      File('assets/gis/campus_buildings.geojson').readAsStringSync(),
    ) as Map<String, dynamic>;
    final ids = {
      for (final f in campus['features'] as List)
        (f as Map)['properties']['id'] as String,
    };
    // Ubicados por el equipo sobre el mapa 3D.
    expect(modelosPorEdificio['abejita']?.archivo, 'Abejita.glb');
    expect(modelosPorEdificio.length, 8);
    expect(modelosPorEdificio['cafeteria_fie']?.archivo, 'Cafeteria_FIE.glb');
    expect(
      modelosPorEdificio['ciencias_basicas']?.archivo,
      'B44_Ciencias_Basicas.glb',
    );
    // Diseño gráfico no tiene huella en el GeoJSON: lleva su propia posición.
    expect(modelosPorEdificio['diseno_grafico']?.posicion, isNotNull);
    expect(edificiosOcultosEnCampus3d, contains('bldg_119'));
    expect(ids, containsAll(edificiosOcultosEnCampus3d));
    expect(
      modelosPorEdificio['bldg_139']?.archivo,
      'FIE_Edificio_Principal.glb',
    );
    modelosPorEdificio.forEach((edificio, modelo) {
      if (modelo.posicion == null) expect(ids, contains(edificio));
      expect(modelo.rotacion, inInclusiveRange(0, 359));
      expect(
        File('assets/modelos3d/${modelo.archivo}').existsSync(),
        isTrue,
        reason: modelo.archivo,
      );
    });
  });

  group('colocación desde la huella del edificio', () {
    // Rectángulo de largo × ancho metros girado `rumbo` grados desde el este.
    Map<String, dynamic> rectangulo(double largo, double ancho, double rumbo) {
      const lat0 = -1.6555, lon0 = -78.6762;
      final t = rumbo * math.pi / 180;
      final puntos = [
        for (final (a, b) in [(-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1)])
          () {
            final x = a * largo / 2 * math.cos(t) - b * ancho / 2 * math.sin(t);
            final y = a * largo / 2 * math.sin(t) + b * ancho / 2 * math.cos(t);
            return [
              lon0 + x / (111320 * math.cos(lat0 * math.pi / 180)),
              lat0 + y / 110540,
            ];
          }(),
      ];
      return {
        'type': 'Polygon',
        'coordinates': [puntos],
      };
    }

    test('centro de un rectángulo, alineado o girado', () {
      for (final rumbo in [0.0, 30.0, 120.0]) {
        final c = colocacionDeHuella(rectangulo(40, 10, rumbo))!;
        expect(c.lat, closeTo(-1.6555, 1e-7));
        expect(c.lon, closeTo(-78.6762, 1e-7));
      }
    });

    test('acepta MultiPolygon y rechaza geometrías vacías', () {
      final multi = {
        'type': 'MultiPolygon',
        'coordinates': [rectangulo(40, 10, 0)['coordinates']],
      };
      expect(colocacionDeHuella(multi)!.lon, closeTo(-78.6762, 1e-7));
      expect(
        colocacionDeHuella({'type': 'Polygon', 'coordinates': []}),
        isNull,
      );
    });
  });

  group('servidor local de assets', () {
    late ServidorAssets servidor;
    late HttpClient cliente;

    // flutter_test reemplaza HttpClient por uno que responde 400 a todo.
    setUpAll(() => HttpOverrides.global = null);

    setUp(() async {
      servidor = await ServidorAssets.iniciar();
      cliente = HttpClient();
    });

    tearDown(() async {
      cliente.close(force: true);
      await servidor.cerrar();
    });

    Future<HttpClientResponse> pedir(String ruta) async =>
        (await cliente.getUrl(servidor.base.resolve(ruta))).close();

    test('entrega el visor como HTML', () async {
      final r = await pedir('assets/visor3d/visor.html');
      expect(r.statusCode, 200);
      expect(r.headers.contentType?.mimeType, 'text/html');
    });

    test('entrega los modelos como glTF binario', () async {
      final r = await pedir('assets/modelos3d/Modular_de_aulas.glb');
      expect(r.statusCode, 200);
      expect(r.headers.contentType?.mimeType, 'model/gltf-binary');
      expect((await r.fold<int>(0, (n, b) => n + b.length)), greaterThan(1000));
    });

    test(
      'entrega el GeoJSON del campus y la hoja de estilos del mapa',
      () async {
        final geo = await pedir('assets/gis/campus_buildings.geojson');
        expect(geo.statusCode, 200);
        expect(geo.headers.contentType?.mimeType, 'application/json');
        final css = await pedir('assets/visor3d/maplibre-gl.css');
        expect(css.headers.contentType?.mimeType, 'text/css');
      },
    );

    test('rechaza assets fuera del visor, los modelos y el GIS', () async {
      expect(
        (await pedir('assets/pictograms/pictogramas.json')).statusCode,
        404,
      );
      expect(
        (await pedir('assets/visor3d/../pictograms/pictogramas.json'))
            .statusCode,
        404,
      );
      expect((await pedir('assets/modelos3d/no_existe.glb')).statusCode, 404);
    });

    test('solo escucha en la interfaz local', () {
      expect(servidor.base.host, '127.0.0.1');
    });
  });
}
