import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/widgets/escala_texto.dart';
import 'package:material_ui/material_ui.dart';

/// Escala no lineal como la de Android 14+: suma en vez de multiplicar.
class _EscalaSistema extends TextScaler {
  const _EscalaSistema();
  @override
  double scale(double fontSize) => fontSize + 4;
  @override
  double get textScaleFactor => 1.4;
}

void main() {
  test('multiplica la escala del sistema sin volverla lineal', () {
    const escala = EscalaTexto(_EscalaSistema(), 1.5);
    expect(escala.scale(10), (10 + 4) * 1.5);
    expect(escala.scale(20), (20 + 4) * 1.5);
  });

  test('con factor 1 respeta exactamente la escala del sistema', () {
    expect(const EscalaTexto(_EscalaSistema(), 1).scale(10), 14);
  });
}
