import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Preferencias de accesibilidad persistentes (Hive) para toda la app.
///
/// Se mantienen en un `ChangeNotifier` global para que cualquier pantalla pueda
/// leerlas y para que el tema reaccione en el acto.
class AjustesAccesibilidad extends ChangeNotifier {
  AjustesAccesibilidad._();

  static final AjustesAccesibilidad instancia = AjustesAccesibilidad._();

  static const String _caja = 'ajustes';
  static const String claveContraste = 'altoContraste';
  static const String claveEscala = 'escalaTexto';

  Box<dynamic>? _box;

  bool _altoContraste = false;
  double _escalaTexto = 1.0;

  bool get altoContraste => _altoContraste;
  double get escalaTexto => _escalaTexto;

  Future<void> cargar() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>(_caja);
    _box = box;
    _altoContraste = box.get(claveContraste, defaultValue: false) as bool;
    final escala = box.get(claveEscala, defaultValue: 1.0);
    _escalaTexto = (escala is num ? escala.toDouble() : 1.0).clamp(0.9, 1.6);
    notifyListeners();
  }

  Future<void> setAltoContraste(bool valor) async {
    if (_altoContraste == valor) return;
    _altoContraste = valor;
    notifyListeners();
    await _box?.put(claveContraste, valor);
  }

  Future<void> setEscalaTexto(double valor) async {
    final nuevo = valor.clamp(0.9, 1.6).toDouble();
    if (_escalaTexto == nuevo) return;
    _escalaTexto = nuevo;
    notifyListeners();
    await _box?.put(claveEscala, nuevo);
  }
}
