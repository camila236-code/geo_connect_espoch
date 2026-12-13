import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/services/etiquetas_salas.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const servicio = EtiquetasSalas(
    url: 'https://example.org/graphql',
    clave: 'prueba',
  );

  test('sin configuración se usa el mapa local sin peticiones', () async {
    final cliente = MockClient((_) async => fail('Petición inesperada'));
    expect(
      await const EtiquetasSalas(url: '', clave: '').cargar(cliente: cliente),
      isEmpty,
    );
  });

  test('recupera todas las páginas por id estable y conserva tildes', () async {
    var llamadas = 0;
    final cliente = MockClient((request) async {
      final token = jsonDecode(request.body)['variables']['token'];
      expect(request.headers['x-api-key'], 'prueba');
      expect(token, llamadas == 0 ? null : 'siguiente');
      llamadas++;
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'data': {
              'listRoomLabels': {
                'items': [
                  {
                    'id': 's$llamadas',
                    'buildingId': 'bldg_120',
                    'floor': 0,
                    'label': 'Sala de Física',
                  },
                ],
                'nextToken': llamadas == 1 ? 'siguiente' : null,
              },
            },
          }),
        ),
        200,
      );
    });
    final salas = await servicio.cargar(cliente: cliente);
    expect(salas.length, 2);
    expect(salas['s2']?.nombre, 'Sala de Física');
  });

  test('una respuesta GraphQL con errores descarta datos parciales', () async {
    final cliente = MockClient(
      (_) async => http.Response('{"errors":[{"message":"error"}]}', 200),
    );
    expect(await servicio.cargar(cliente: cliente), isEmpty);
  });
}
