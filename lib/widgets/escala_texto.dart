import 'package:material_ui/material_ui.dart';

/// Aplica el tamaño de texto elegido en la app sobre la escala del sistema,
/// sin perder la escala no lineal de Android 14+.
class EscalaTexto extends TextScaler {
  const EscalaTexto(this.sistema, this.factor);

  final TextScaler sistema;
  final double factor;

  @override
  double scale(double fontSize) => sistema.scale(fontSize) * factor;

  // Obligatorio en TextScaler aunque esté obsoleto.
  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => sistema.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is EscalaTexto &&
      other.sistema == sistema &&
      other.factor == factor;

  @override
  int get hashCode => Object.hash(sistema, factor);
}
