import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'emergencia.dart';

enum FaseAlertaPrueba { reposo, manteniendo, armada, completada }

/// El modo anterior solo habilita pruebas. El envío requiere activación aparte.
class AlertaPrueba extends ChangeNotifier {
  AlertaPrueba({
    bool activa = false,
    ConfigEmergencia? config,
    String mensaje = mensajePredeterminado,
    int segundos = segundosPredeterminados,
  }) : _config =
           config ??
           ConfigEmergencia(
             modo: activa ? ModoAlerta.prueba : ModoAlerta.apagada,
           ),
       _mensaje = normalizarMensaje(mensaje),
       _segundos = _normalizarDuracion(segundos);

  static const claveActiva = 'alerta_modo_prueba';
  static const claveMensaje = 'alerta_mensaje';
  static const claveDuracion = 'alerta_duracion_pulsacion';
  static const mensajePredeterminado = 'Necesito ayuda en el campus.';
  static const segundosPredeterminados = 3;
  static const opcionesDuracion = [2, 3, 4, 5];
  static const canalVibracion = MethodChannel('geo_connect_espoch/alerta');

  ConfigEmergencia _config;
  ConfigEmergencia get config => _config;
  String? textoAviso;
  bool enviando = false;
  bool sinGps = false;
  final estados = <String, String>{};
  String _mensaje;
  int _segundos;
  FaseAlertaPrueba _fase = FaseAlertaPrueba.reposo;
  bool _cerrada = false;

  bool get activa => _config.modo != ModoAlerta.apagada;
  String get mensaje => _mensaje;
  FaseAlertaPrueba get fase => _fase;
  int get segundos => _segundos;
  Duration get duracionPulsacion => Duration(seconds: _segundos);

  set config(ConfigEmergencia valor) {
    if (_cerrada || enviando) return;
    _config = valor;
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
    if (activa && _fase == FaseAlertaPrueba.reposo) {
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
      if (config.real) {
        confirmarEmergencia();
      } else {
        completar();
      }
    } else if (_fase != FaseAlertaPrueba.completada) {
      cancelar();
    }
  }

  void completar() {
    if (_config.modo != ModoAlerta.prueba ||
        (_fase != FaseAlertaPrueba.reposo &&
            _fase != FaseAlertaPrueba.armada)) {
      return;
    }
    _cambiarFase(FaseAlertaPrueba.completada);
    unawaited(_vibrar());
  }

  void confirmarEmergencia() {
    if (_cerrada ||
        !_config.real ||
        _config.contactos.isEmpty ||
        enviando ||
        (_fase != FaseAlertaPrueba.armada &&
            _fase != FaseAlertaPrueba.reposo)) {
      return;
    }
    enviando = true;
    sinGps = false;
    textoAviso = null;
    estados.clear();
    _cambiarFase(FaseAlertaPrueba.completada);
    unawaited(_vibrar());
    unawaited(_enviar(_config, 'Emergencia Geo Connect. $mensaje'));
  }

  Future<void> _enviar(ConfigEmergencia ajustes, String texto) async {
    if (ajustes.gps) {
      final enlace = await Emergencia.ubicacion().timeout(
        const Duration(seconds: 5),
        onTimeout: () => null,
      );
      sinGps = enlace == null;
      if (enlace != null) texto += '\n$enlace';
    }
    if (_cerrada) return;
    textoAviso = texto;
    final numeros = ajustes.contactos
        .map((c) => c.telefono)
        .where((t) => t.isNotEmpty)
        .toSet();
    for (final numero in numeros) {
      estados[numero] = ajustes.modo == ModoAlerta.directo
          ? 'enviando'
          : 'manual';
    }
    notifyListeners();
    if (ajustes.modo == ModoAlerta.directo) {
      await Future.wait(
        numeros.map((numero) async {
          estados[numero] = await Emergencia.enviar(numero, texto);
          if (!_cerrada) notifyListeners();
        }),
      );
    }
    enviando = false;
    if (!_cerrada) notifyListeners();
  }

  void cancelar() {
    if (enviando) return;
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
