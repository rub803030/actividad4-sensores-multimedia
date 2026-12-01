import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/reporte_campo.dart';

/// Cliente HTTP de la API REST pública.
///
 /// Inyecta siempre la cabecera `Authorization: Bearer <token>`, decodifica el
 /// JSON y propaga cualquier excepción de red mediante `rethrow`.
class ApiService {
  ApiService({
    http.Client? client,
    this.baseUrl = 'https://jsonplaceholder.typicode.com',
  }) : _client = client;

  http.Client? _client;
  final String baseUrl;

  /// El cliente se crea solo cuando se realiza una petición real.
  http.Client get cliente => _client ??= http.Client();

  /// Token JWT de demostración (en producción vendría de un almacén seguro).
  static const String tokenDemo =
      'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJlY290cmFjayJ9.dGVzdC1zaWduYXR1cmU';

  Map<String, String> get _cabeceras => <String, String>{
        'Authorization': 'Bearer $tokenDemo',
        'Content-Type': 'application/json; charset=utf-8',
      };

  /// Descarga información remota y la devuelve ya decodificada.
  Future<List<Map<String, dynamic>>> obtenerRutas({
    required String token,
  }) async {
    final Uri uri = Uri.parse('$baseUrl/todos?_limit=10');
    try {
      final http.Response respuesta = await cliente.get(
        uri,
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=utf-8',
        },
      );
      if (respuesta.statusCode != 200) {
        throw http.ClientException(
          'Error HTTP ${respuesta.statusCode} al descargar las rutas',
          uri,
        );
      }
      final Object? decodificado = jsonDecode(respuesta.body);
      if (decodificado is! List) {
        throw const FormatException('La API no devolvió una lista JSON');
      }
      return decodificado
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    } catch (_) {
      // Se preserva el stack original para que la capa superior pueda
      // registrar la telemetría y decidir cómo notificar al usuario.
      rethrow;
    }
  }

  /// Envía un reporte pendiente a la nube cuando hay conectividad.
  Future<Map<String, dynamic>> enviarReporte(
    ReporteCampo reporte, {
    required String token,
  }) async {
    final Uri uri = Uri.parse('$baseUrl/posts');
    try {
      final http.Response respuesta = await cliente.post(
        uri,
        headers: _cabeceras,
        body: jsonEncode(<String, Object?>{
          'title': reporte.codigo,
          'body': reporte.resumen,
          'userId': 1,
        }),
      );
      if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
        throw http.ClientException(
          'Error HTTP ${respuesta.statusCode} al sincronizar ${reporte.codigo}',
          uri,
        );
      }
      final Object? decodificado = jsonDecode(respuesta.body);
      if (decodificado is! Map<String, dynamic>) {
        throw const FormatException('Respuesta inesperada de la API');
      }
      return decodificado;
    } catch (_) {
      rethrow;
    }
  }
}
