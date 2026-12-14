import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/geo/aulas_registradas.dart';
import 'package:geo_connect_espoch/services/etiquetas_salas.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'conserva el edificio y el piso al combinar catálogo y base remota',
    () async {
      final locales = await cargarAulasRegistradas(Future.value({}));
      expect(locales.where((s) => s.edificio == 'bldg_120'), hasLength(11));
      final aula = locales.first;
      final salas = await cargarAulasRegistradas(
        Future.value({
          aula.id: EtiquetaSala(
            aula.id,
            aula.edificio,
            aula.piso,
            'Nombre actualizado',
          ),
          'otra': const EtiquetaSala(
            'otra',
            'ciencias_basicas',
            1,
            'Sala registrada',
          ),
        }),
      );
      expect(
        salas.singleWhere((s) => s.id == aula.id).nombre,
        'Nombre actualizado',
      );
      expect(
        salas.singleWhere((s) => s.edificio == 'ciencias_basicas').id,
        'otra',
      );
      expect(salas.where((s) => s.edificio == 'cafeteria_fie'), isEmpty);
    },
  );
}
