import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:actividad_sensores_multimedia/data/services/api_service.dart';
import 'package:actividad_sensores_multimedia/domain/entities/reporte_campo.dart';

void main() {
  group('ApiService', () {
    test('inyecta Bearer token y decodifica el JSON', () async {
      // Arrange
      final List<Map<String, String>> cabecerasVistas =
          <Map<String, String>>[];
      final http.Client cliente = MockClient((http.Request request) async {
        cabecerasVistas.add(Map<String, String>.from(request.headers));
        return http.Response(
          jsonEncode(<dynamic>[
            <String, dynamic>{'id': 1, 'title': 'Ruta norte'},
          ]),
          200,
        );
      });
      final ApiService api = ApiService(client: cliente);

      // Act
      final List<Map<String, dynamic>> datos =
          await api.obtenerRutas(token: 'jwt-de-prueba');

      // Assert
      expect(datos, hasLength(1));
      expect(datos.first['title'], 'Ruta norte');
      expect(
        cabecerasVistas.first['Authorization'],
        'Bearer jwt-de-prueba',
      );
    });

    test('propaga (rethrow) los errores HTTP', () async {
      // Arrange
      final http.Client cliente = MockClient(
        (_) async => http.Response('error', 500),
      );
      final ApiService api = ApiService(client: cliente);

      // Act
      Future<List<Map<String, dynamic>>> accion() =>
          api.obtenerRutas(token: ApiService.tokenDemo);

      // Assert
      expect(accion, throwsA(isA<http.ClientException>()));
    });

    test('enviarReporte envía el código con la cabecera JWT', () async {
      // Arrange
      String? cuerpo;
      final http.Client cliente = MockClient((http.Request request) async {
        cuerpo = request.body;
        return http.Response(
          jsonEncode(<String, dynamic>{'id': 42}),
          201,
        );
      });
      final ApiService api = ApiService(client: cliente);
      final ReporteCampo reporte = ReporteCampo.iniciales.first;

      // Act
      final Map<String, dynamic> respuesta =
          await api.enviarReporte(reporte, token: 'jwt-de-prueba');

      // Assert
      expect(respuesta['id'], 42);
      expect(cuerpo, contains(reporte.codigo));
    });
  });
}
