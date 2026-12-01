import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:geo_connect_espoch/modules/geo/edificio_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Cada aula tiene pasos y códigos únicos', () {
    for (final edificio in edificiosConAulas) {
      final codigos = <String>{};
      expect(edificio.pisos, isNotEmpty);
      for (final piso in edificio.pisos) {
        for (final aula in piso.aulas) {
          expect(aula.pasos, isNotEmpty, reason: '${aula.codigo} sin pasos');
          expect(aula.pisoNumero, piso.numero);
          expect(codigos.add(aula.codigo), isTrue,
              reason: 'Código repetido: ${aula.codigo}');
        }
      }
    }
  });

  test('El edificio de la FIE se encuentra desde el lugar del campus', () {
    final edificio = edificioDeLugar('Facultad de Informática y Electrónica');
    expect(edificio, isNotNull);
    expect(edificio!.pisos.length, greaterThanOrEqualTo(2));
  });

  test('Las aulas se buscan por id', () {
    final edificio = edificioPorId('fie');
    expect(edificio, isNotNull);
    final aula = edificio!.buscarAula('fie-p1-3');
    expect(aula, isNotNull);
    expect(aula!.pisoNombre, 'Primer piso');
    expect(edificio.buscarAula('no-existe'), isNull);
  });

  testWidgets('La lista de aulas muestra el aviso de validación', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: EdificioPage(edificioId: 'fie')),
    );

    expect(find.text('Planta baja'), findsWidgets);
    expect(find.text('Primer piso'), findsWidgets);
    expect(find.text('PB-1'), findsOneWidget);
    expect(find.textContaining('EJEMPLO - VALIDAR'), findsOneWidget);
  });
}
