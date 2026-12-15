import 'dart:io';

import 'package:flutter/services.dart';

/// Servidor HTTP en 127.0.0.1 que entrega el visor 3D, los modelos y el GIS.
///
/// La vista web de Android no deja que una página abierta como archivo cargue
/// módulos JavaScript ni otros archivos; servirlos por HTTP local lo resuelve.
class ServidorAssets {
  ServidorAssets._(this._servidor, this._bundle) {
    _servidor.listen(_responder);
  }

  static const _carpetas = [
    'assets/visor3d/',
    'assets/modelos3d/',
    'assets/gis/',
  ];
  static const _tipos = {
    'html': 'text/html; charset=utf-8',
    'js': 'text/javascript; charset=utf-8',
    'css': 'text/css; charset=utf-8',
    'geojson': 'application/json; charset=utf-8',
    'json': 'application/json; charset=utf-8',
    'glb': 'model/gltf-binary',
  };

  final HttpServer _servidor;
  final AssetBundle _bundle;

  static Future<ServidorAssets> iniciar({AssetBundle? bundle}) async =>
      ServidorAssets._(
        await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
        bundle ?? rootBundle,
      );

  Uri get base => Uri(scheme: 'http', host: '127.0.0.1', port: _servidor.port);

  Future<void> cerrar() => _servidor.close(force: true);

  Future<void> _responder(HttpRequest peticion) async {
    final respuesta = peticion.response;
    // normalizePath resuelve «..» antes de comprobar la carpeta permitida.
    final ruta = peticion.uri.normalizePath().path.replaceFirst('/', '');
    final tipo = _tipos[ruta.split('.').last];
    try {
      if (!_carpetas.any(ruta.startsWith) || tipo == null) {
        throw const FormatException('Ruta no permitida');
      }
      final datos = await _bundle.load(ruta);
      respuesta.headers.set(HttpHeaders.contentTypeHeader, tipo);
      respuesta.add(
        datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes),
      );
    } catch (_) {
      respuesta.statusCode = HttpStatus.notFound;
    }
    await respuesta.close();
  }
}
