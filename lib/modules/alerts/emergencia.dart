import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

enum ModoAlerta { apagada, prueba, manual, directo }

class Contacto {
  const Contacto(this.nombre, this.telefono, this.correo);
  final String nombre, telefono, correo;

  static String limpiar(String numero) =>
      numero.replaceAll(RegExp(r'[\s()-]'), '');
  static String clave(String numero) =>
      numero.startsWith('+593') ? '0${numero.substring(4)}' : numero;
  static String? validar(String telefono, String correo) {
    if (telefono.isEmpty && correo.isEmpty) {
      return 'Indica un teléfono o un correo.';
    }
    if (telefono.isNotEmpty &&
        !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(telefono)) {
      return 'Revisa el teléfono y su código de país.';
    }
    if (correo.isNotEmpty &&
        !RegExp(r'^[\w.+-]+@[\w-]+(?:\.[\w-]+)+$').hasMatch(correo)) {
      return 'Revisa el correo del contacto.';
    }
    return null;
  }

  Map<String, String> toJson() => {
    'nombre': nombre,
    'telefono': telefono,
    'correo': correo,
  };
}

class ConfigEmergencia {
  const ConfigEmergencia({
    this.modo = ModoAlerta.apagada,
    this.contactos = const [],
    this.gps = false,
  });
  static const clave = 'emergencia_v1';
  final ModoAlerta modo;
  final List<Contacto> contactos;
  final bool gps;
  bool get real => modo == ModoAlerta.directo || modo == ModoAlerta.manual;
  ConfigEmergencia cambiar({
    ModoAlerta? modo,
    List<Contacto>? contactos,
    bool? gps,
  }) => ConfigEmergencia(
    modo: modo ?? this.modo,
    contactos: contactos ?? this.contactos,
    gps: gps ?? this.gps,
  );
  String guardar() =>
      jsonEncode({'modo': modo.name, 'contactos': contactos, 'gps': gps});
  static ConfigEmergencia leer(String? datos, {bool pruebaAnterior = false}) {
    if (datos == null) {
      return ConfigEmergencia(
        modo: pruebaAnterior ? ModoAlerta.prueba : ModoAlerta.apagada,
      );
    }
    try {
      final json = jsonDecode(datos);
      final modo = ModoAlerta.values.byName(json['modo']);
      final contactos = <Contacto>[];
      for (final c in json['contactos']) {
        final persona = Contacto(c['nombre'], c['telefono'], c['correo']);
        if (Contacto.validar(persona.telefono, persona.correo) != null) {
          throw const FormatException();
        }
        contactos.add(persona);
      }
      if (contactos.isEmpty &&
          (modo == ModoAlerta.directo || modo == ModoAlerta.manual)) {
        throw const FormatException();
      }
      return ConfigEmergencia(
        modo: modo,
        contactos: contactos,
        gps: json['gps'],
      );
    } catch (_) {
      return const ConfigEmergencia();
    }
  }
}

class Emergencia {
  static const canal = MethodChannel('geo_connect_espoch/alerta');
  static Future<bool> solicitarSms() async {
    try {
      return await canal.invokeMethod<bool>('permisoSms') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> ubicacion() async {
    try {
      final permiso = await Geolocator.checkPermission();
      if (permiso != LocationPermission.always &&
          permiso != LocationPermission.whileInUse) {
        return null;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 4),
        ),
      );
      return 'https://maps.google.com/?q=${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}';
    } catch (_) {
      return null;
    }
  }

  static Future<String> enviar(String numero, String texto) async {
    try {
      return await canal
              .invokeMethod<String>('enviarSms', {
                'numero': numero,
                'texto': texto,
              })
              .timeout(const Duration(seconds: 35)) ??
          'incierto';
    } on MissingPluginException {
      return 'manual';
    } catch (_) {
      return 'incierto';
    }
  }
}
