import 'dart:convert';

import 'package:http/http.dart' as http;

class EtiquetaSala {
  const EtiquetaSala(this.id, this.edificio, this.piso, this.nombre);

  final String id;
  final String edificio;
  final int piso;
  final String nombre;
}

class EtiquetasSalas {
  const EtiquetasSalas({
    this.url = const String.fromEnvironment('SALAS_URL'),
    this.clave = const String.fromEnvironment('SALAS_API_KEY'),
  });

  final String url;
  final String clave;

  static const consulta = r'''
    query Salas($token: String) {
      listRoomLabels(limit: 500, nextToken: $token) {
        items { id buildingId floor label }
        nextToken
      }
    }
  ''';

  Future<Map<String, EtiquetaSala>> cargar({http.Client? cliente}) async {
    final destino = Uri.tryParse(url);
    if (destino == null || destino.scheme != 'https' || clave.isEmpty) {
      return {};
    }
    final conexion = cliente ?? http.Client();
    try {
      return await _paginas(
        conexion,
        destino,
      ).timeout(const Duration(seconds: 10));
    } on Exception {
      // La búsqueda local sigue disponible si AppSync está fuera de línea.
      return {};
    } finally {
      if (cliente == null) conexion.close();
    }
  }

  Future<Map<String, EtiquetaSala>> _paginas(
    http.Client cliente,
    Uri destino,
  ) async {
    final salas = <String, EtiquetaSala>{};
    final vistos = <String>{};
    String? token;
    do {
      final respuesta = await cliente.post(
        destino,
        headers: {'Content-Type': 'application/json', 'x-api-key': clave},
        body: jsonEncode({
          'query': consulta,
          'variables': {'token': token},
        }),
      );
      if (respuesta.statusCode != 200) return {};
      final json = jsonDecode(utf8.decode(respuesta.bodyBytes));
      if (json is! Map || json['errors'] != null || json['data'] is! Map) {
        return {};
      }
      final pagina = json['data']['listRoomLabels'];
      if (pagina is! Map || pagina['items'] is! List) return {};
      for (final item in pagina['items']) {
        if (item case {
          'id': String id,
          'buildingId': String edificio,
          'floor': int piso,
          'label': String nombre,
        }) {
          if (id.isNotEmpty &&
              edificio.isNotEmpty &&
              nombre.trim().isNotEmpty) {
            salas[id] = EtiquetaSala(id, edificio, piso, nombre.trim());
          }
        }
      }
      final siguiente = pagina['nextToken'];
      if (siguiente == null) break;
      if (siguiente is! String || !vistos.add(siguiente)) return {};
      token = siguiente;
    } while (true);
    return salas;
  }
}
