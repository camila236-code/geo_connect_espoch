import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/geo/aulas_registradas.dart';
import 'package:geo_connect_espoch/modules/geo/modelos_3d.dart';
import 'package:geo_connect_espoch/modules/geo/zonas_fie.dart';
import 'package:geo_connect_espoch/services/etiquetas_salas.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    '18 plantas con 159 zonas identificadas, sin notas ni duplicados',
    () async {
      final planos = await cargarPlanosFie();
      expect(planos.keys, unorderedEquals(modelosPorEdificio.keys));
      final pisos = planos.values.expand((p) => p as List);
      expect(pisos, hasLength(18));
      final ids = <String>{};
      for (final p in pisos) {
        for (final z in p['zonas']) {
          expect(ids.add(z['id']), isTrue);
          expect(z['contorno'].length, greaterThanOrEqualTo(3));
          expect(z['nombre'].trim(), isNotEmpty);
          expect(z['nombre'].toLowerCase(), isNot(contains('por validar')));
        }
      }
      expect(ids, hasLength(159));
      final salas = await cargarAulasRegistradas(Future.value({}));
      expect(salas.where((s) => s.edificio == 'bldg_139'), hasLength(41));
      expect(salas.where((s) => s.edificio == 'bldg_120'), hasLength(16));
      expect(
        salas.singleWhere((s) => s.id == 'fie_b45_f0_06').nombre,
        'Sala de Mediciones',
      );
      expect(salas.where((s) => s.edificio == 'cafeteria_fie'), hasLength(4));
    },
  );

  test('acepta el nombre remoto solo si coinciden edificio y planta', () async {
    final locales = await catalogoFie({});
    final a = locales.first, b = locales.last;
    final salas = await catalogoFie({
      a.id: EtiquetaSala(a.id, a.edificio, a.piso, 'Actualizada'),
      b.id: EtiquetaSala(b.id, b.edificio, b.piso + 1, 'Otro piso'),
      'otra': const EtiquetaSala(
        'otra',
        'ciencias_basicas',
        1,
        'Sala registrada',
      ),
    });
    expect(salas.singleWhere((s) => s.id == a.id).nombre, 'Actualizada');
    expect(salas.singleWhere((s) => s.id == b.id).nombre, b.nombre);
    expect(salas, hasLength(160));
  });
}
