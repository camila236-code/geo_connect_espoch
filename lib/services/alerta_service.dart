import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Servicio de alertas: envío a Firestore, notificaciones FCM y cola offline.
class AlertaService {
  Box? _cola;
  bool _inicializado = false;

  Future<void> inicializar() async {
    if (_inicializado) return;
    await Hive.initFlutter();
    _cola = await Hive.openBox('alertas_pendientes');
    try {
      await FirebaseMessaging.instance.requestPermission();
      await FirebaseMessaging.instance.subscribeToTopic('alertas');
    } catch (_) {
      // FCM queda pendiente hasta configurar Firebase.
    }
    _inicializado = true;
  }

  Future<bool> hayRed() async {
    final resultados = await Connectivity().checkConnectivity();
    return resultados.any(
      (r) => r == ConnectivityResult.wifi || r == ConnectivityResult.mobile,
    );
  }

  Future<Position?> ubicacionActual() async {
    try {
      final servicio = await Geolocator.isLocationServiceEnabled();
      if (!servicio) return null;
      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied ||
          permiso == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// Envía la alerta o la deja en cola si no hay red o falla Firestore.
  Future<String> enviar({
    required String motivo,
    required double? latitud,
    required double? longitud,
  }) async {
    await inicializar();
    final datos = <String, dynamic>{
      'motivo': motivo,
      'latitud': latitud,
      'longitud': longitud,
      'creadoEn': DateTime.now().toIso8601String(),
      'estado': 'enviada',
    };

    if (await hayRed()) {
      try {
        await FirebaseFirestore.instance.collection('alertas').add(datos);
        return 'enviada';
      } catch (_) {
        await _cola!.add(datos);
        return 'en cola';
      }
    }

    await _cola!.add(datos);
    return 'en cola';
  }

  /// Reenvía las alertas guardadas cuando vuelve la conexión.
  Future<int> reenviarPendientes() async {
    await inicializar();
    if (!await hayRed() || _cola!.isEmpty) return 0;

    var enviadas = 0;
    final pendientes = _cola!.toMap();
    for (final entrada in pendientes.entries) {
      try {
        final datos = Map<String, dynamic>.from(entrada.value as Map);
        await FirebaseFirestore.instance.collection('alertas').add(datos);
        await _cola!.delete(entrada.key);
        enviadas++;
      } catch (_) {
        // Se conserva en la cola para el próximo intento.
      }
    }
    return enviadas;
  }

  int get pendientes => _cola?.length ?? 0;
}
