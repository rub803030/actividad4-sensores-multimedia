import '../../domain/entities/reporte_campo.dart';
import '../../domain/repositories/reporte_repository.dart';
import 'api_service.dart';

/// Orquesta el flujo Offline-First: lee pendientes de SQLite y los envía
 /// a la API tan pronto como el sistema informa que hay conectividad.
class SincronizacionService {
  SincronizacionService({
    required ReporteRepository repositorio,
    ApiService? api,
    String token = ApiService.tokenDemo,
  })  : _repositorio = repositorio,
        _api = api ?? ApiService(),
        _token = token;

  final ReporteRepository _repositorio;
  final ApiService _api;
  final String _token;

  /// Devuelve cuántos reportes se enviaron correctamente.
  Future<int> sincronizarPendientes() async {
    final List<ReporteCampo> pendientes =
        await _repositorio.obtenerPendientes();
    int enviados = 0;

    for (final ReporteCampo reporte in pendientes) {
      await _api.enviarReporte(reporte, token: _token);
      await _repositorio.marcarSincronizado(reporte.id);
      enviados++;
    }
    return enviados;
  }

  /// Comprueba la API y devuelve la cantidad de elementos remotos leídos.
  /// Se usa al iniciar la app para validar la cabecera JWT.
  Future<int> verificarConexionRemota() async {
    final List<Map<String, dynamic>> rutas =
        await _api.obtenerRutas(token: _token);
    return rutas.length;
  }
}
