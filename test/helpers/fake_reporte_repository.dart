import 'package:actividad_sensores_multimedia/domain/entities/reporte_campo.dart';
import 'package:actividad_sensores_multimedia/domain/repositories/reporte_repository.dart';

/// Repositorio en memoria para pruebas unitarias: no usa SQLite ni plugins.
class FakeReporteRepository implements ReporteRepository {
  FakeReporteRepository([List<ReporteCampo>? iniciales])
      : _datos = <ReporteCampo>[...iniciales ?? const <ReporteCampo>[]];

  final List<ReporteCampo> _datos;

  int guardados = 0;
  int sincronizados = 0;

  @override
  Future<List<ReporteCampo>> obtenerTodos() async =>
      List<ReporteCampo>.unmodifiable(_datos);

  @override
  Future<List<ReporteCampo>> obtenerPendientes() async =>
      List<ReporteCampo>.unmodifiable(
        _datos.where((ReporteCampo r) => !r.sincronizado),
      );

  @override
  Future<ReporteCampo?> buscarPorCodigo(String codigo) async {
    for (final ReporteCampo reporte in _datos) {
      if (reporte.codigo == codigo) return reporte;
    }
    return null;
  }

  @override
  Future<void> guardar(ReporteCampo reporte) async {
    guardados++;
    _datos.removeWhere((ReporteCampo r) => r.id == reporte.id);
    _datos.add(reporte);
  }

  @override
  Future<void> marcarSincronizado(String id) async {
    sincronizados++;
    final int indice = _datos.indexWhere((ReporteCampo r) => r.id == id);
    if (indice >= 0) {
      _datos[indice] = _datos[indice].copyWith(sincronizado: true);
    }
  }
}
