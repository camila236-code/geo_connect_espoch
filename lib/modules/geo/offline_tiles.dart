import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

/// Proveedor de teselas que prioriza la instantánea del campus incluida en la app.
///
/// La FIE y su entorno (zoom 14–18) viajan dentro de `assets/tiles`, de modo que
/// el mapa se ve completo en la feria aunque no haya internet. Fuera de esa área
/// o en otros zooms se descargan las teselas de OpenStreetMap.
class TeselasCampus extends TileProvider {
  TeselasCampus({this.usarRed = true});

  final bool usarRed;

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final url = (options.urlTemplate ?? '')
        .replaceAll('{z}', '${coordinates.z}')
        .replaceAll('{x}', '${coordinates.x}')
        .replaceAll('{y}', '${coordinates.y}');
    final asset = 'assets/tiles/${coordinates.z}_${coordinates.x}_${coordinates.y}.png';
    return _TeselaLocal(asset: asset, red: usarRed ? url : null);
  }
}

class _TeselaLocal extends ImageProvider<_TeselaLocal> {
  const _TeselaLocal({required this.asset, required this.red});

  final String asset;
  final String? red;

  @override
  Future<_TeselaLocal> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_TeselaLocal>(this);

  @override
  ImageStreamCompleter loadImage(
    _TeselaLocal key,
    ImageDecoderCallback decode,
  ) =>
      OneFrameImageStreamCompleter(_cargar(key, decode));

  Future<ImageInfo> _cargar(_TeselaLocal key, ImageDecoderCallback decode) async {
    final bytes = await _bytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await decode(buffer);
    final frame = await codec.getNextFrame();
    return ImageInfo(image: frame.image);
  }

  Future<Uint8List> _bytes() async {
    try {
      final data = await rootBundle.load(asset);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      // Sin tesela local: se intenta la red (si hay).
    }
    final url = red;
    if (url == null) throw StateError('Tesela sin conexión: $asset');
    final cliente = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final solicitud = await cliente.getUrl(Uri.parse(url));
      solicitud.headers.set(
        HttpHeaders.userAgentHeader,
        'GeoConnectESPOCH/1.0 (proyecto academico)',
      );
      final respuesta = await solicitud.close();
      if (respuesta.statusCode != HttpStatus.ok) {
        throw StateError('HTTP ${respuesta.statusCode} en $url');
      }
      final datos = await respuesta.fold<List<int>>(
        <int>[],
        (previo, trozo) => previo..addAll(trozo),
      );
      return Uint8List.fromList(datos);
    } finally {
      cliente.close(force: true);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _TeselaLocal && other.asset == asset && other.red == red;

  @override
  int get hashCode => Object.hash(asset, red);

  @override
  String toString() => 'TeselaLocal($asset)';
}
