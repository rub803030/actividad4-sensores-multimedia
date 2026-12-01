import '../entities/reporte_campo.dart';

/// Contrato de persistencia definido en el dominio.
///
 /// La capa de datos lo implementa con SQLite; los controladores y las pruebas
 /// unitarias dependen solo de esta abstracción, nunca de sqflite.
abstract class ReporteRepository {
  Future<List<ReporteCampo>> obtenerTodos();

  Future<List<ReporteCampo>> obtenerPendientes();

  Future<ReporteCampo?> buscarPorCodigo(String codigo);

  Future<void> guardar(ReporteCampo reporte);

  Future<void> marcarSincronizado(String id);
}
