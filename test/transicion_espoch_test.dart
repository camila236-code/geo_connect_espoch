import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/widgets/transicion_espoch.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<Widget> transicion(WidgetTester tester, {required bool reducir}) async {
    late Widget resultado;
    const hijo = SizedBox(key: ValueKey('hijo'));
    final ruta = MaterialPageRoute<void>(builder: (_) => hijo);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reducir),
        child: Builder(
          builder: (context) {
            resultado = const TransicionEspoch().buildTransitions(
              ruta,
              context,
              kAlwaysCompleteAnimation,
              kAlwaysDismissedAnimation,
              hijo,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    return resultado;
  }

  testWidgets('sin animación si el sistema pide reducir movimiento', (
    tester,
  ) async {
    final resultado = await transicion(tester, reducir: true);
    expect(resultado, isA<SizedBox>());
    expect(resultado.key, const ValueKey('hijo'));
  });

  testWidgets('con movimiento normal delega en FadeForwards', (tester) async {
    final resultado = await transicion(tester, reducir: false);
    expect(resultado, isNot(isA<SizedBox>()));
  });
}
