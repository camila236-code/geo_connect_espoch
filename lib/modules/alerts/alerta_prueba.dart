import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum FaseAlertaPrueba { reposo, manteniendo, armada, completada }

/// Simulación local del gesto. No escribe alertas ni envía notificaciones.
class AlertaPrueba extends ChangeNotifier {
  AlertaPrueba({
    this._activa = false,
    String mensaje = mensajePredeterminado,
    int segundos = segundosPredeterminados,
  }) : _mensaje = normalizarMensaje(mensaje),
       _segundos = _normalizarDuracion(segundos);

  static const claveActiva = 'alerta_modo_prueba';
  static const claveMensaje = 'alerta_mensaje';
  static const claveDuracion = 'alerta_duracion_pulsacion';
  static const mensajePredeterminado = 'Necesito ayuda en el campus.';
  static const segundosPredeterminados = 3;
  static const opcionesDuracion = [2, 3, 4, 5];
  static const canalVibracion = MethodChannel('geo_connect_espoch/alerta');

  bool _activa;
  String _mensaje;
  int _segundos;
  FaseAlertaPrueba _fase = FaseAlertaPrueba.reposo;
  bool _cerrada = false;

  bool get activa => _activa;
  String get mensaje => _mensaje;
  FaseAlertaPrueba get fase => _fase;
  int get segundos => _segundos;
  Duration get duracionPulsacion => Duration(seconds: _segundos);

  set activa(bool valor) {
    if (_cerrada || _activa == valor) return;
    _activa = valor;
    _cambiarFase(FaseAlertaPrueba.reposo);
  }

  set mensaje(String valor) => _mensaje = normalizarMensaje(valor);

  set segundos(int valor) {
    final segundos = _normalizarDuracion(valor);
    if (_cerrada || _segundos == segundos) return;
    _segundos = segundos;
    _cambiarFase(FaseAlertaPrueba.reposo);
  }

  static int _normalizarDuracion(int valor) =>
      opcionesDuracion.contains(valor) ? valor : segundosPredeterminados;

  static String normalizarMensaje(String texto) {
    final mensaje = texto.trim();
    return mensaje.isEmpty ? mensajePredeterminado : mensaje;
  }

  void presionar() {
    if (_activa && _fase == FaseAlertaPrueba.reposo) {
      _cambiarFase(FaseAlertaPrueba.manteniendo);
    }
  }

  void armar() {
    if (_fase == FaseAlertaPrueba.manteniendo) {
      _cambiarFase(FaseAlertaPrueba.armada);
    }
  }

  void soltar() {
    if (_fase == FaseAlertaPrueba.armada) {
      completar();
    } else if (_fase != FaseAlertaPrueba.completada) {
      cancelar();
    }
  }

  void completar() {
    if (!_activa ||
        (_fase != FaseAlertaPrueba.reposo &&
            _fase != FaseAlertaPrueba.armada)) {
      return;
    }
    _cambiarFase(FaseAlertaPrueba.completada);
    unawaited(_vibrar());
  }

  void cancelar() {
    if (_fase != FaseAlertaPrueba.reposo) _cambiarFase(FaseAlertaPrueba.reposo);
  }

  Future<void> _vibrar() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await canalVibracion.invokeMethod<void>('confirmarPrueba');
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await HapticFeedback.mediumImpact();
        await Future<void>.delayed(const Duration(milliseconds: 160));
        if (!_cerrada) await HapticFeedback.mediumImpact();
      }
    } on MissingPluginException {
      // El resultado visual también está disponible sin vibración.
    } on PlatformException {
      // La confirmación de la prueba sigue visible si el sistema la suprime.
    }
  }

  void _cambiarFase(FaseAlertaPrueba fase) {
    _fase = fase;
    notifyListeners();
  }

  @override
  void dispose() {
    _cerrada = true;
    super.dispose();
  }
}
