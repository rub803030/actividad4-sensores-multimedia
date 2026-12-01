import 'package:flutter/foundation.dart';

import '../../data/dao/reporte_dao.dart';
import '../../data/services/sincronizacion_service.dart';
import '../../domain/entities/reporte_campo.dart';
import '../../domain/entities/tipo_reporte.dart';
import '../../domain/repositories/reporte_repository.dart';

/// Estado observable del tablero de reportes.
///
 /// Toda la lógica de negocio vive aquí; los widgets solo dibujan lo que el
 /// controlador expone y se redibujan con `ListenableBuilder`.
class ReportesController extends ChangeNotifier {
  ReportesController({
    ReporteRepository? repositorio,
    SincronizacionService? sincronizacion,
    List<ReporteCampo>? semilla,
  })  : _repositorio = repositorio ?? ReporteDao(),
        _sincronizacion = sincronizacion ??
            SincronizacionService(
              repositorio: repositorio ?? ReporteDao(),
            ),
        _reportes = List<ReporteCampo>.unmodifiable(
          semilla ?? ReporteCampo.iniciales,
        ) {
    _recalcular();
  }

  final ReporteRepository _repositorio;
  final SincronizacionService _sincronizacion;

  List<ReporteCampo> _reportes;
  List<ReporteCampo> _visibles = <ReporteCampo>[];
  TipoReporte? _filtroTipo;
  bool _cargando = false;
  bool _sincronizando = false;
  String? _mensaje;

  /// Reportes filtrados que se muestran en el `SliverGrid`.
  List<ReporteCampo> get reportes => _visibles;

  /// Copia de solo lectura con todos los reportes.
  List<ReporteCampo> get todos => _reportes;

  int get total => _reportes.length;
  int get pendientes =>
      _reportes.where((ReporteCampo r) => !r.sincronizado).length;
  int get criticos =>
      _reportes.where((ReporteCampo r) => r.esCritico).length;

  TipoReporte? get filtroTipo => _filtroTipo;
  bool get cargando => _cargando;
  bool get sincronizando => _sincronizando;
  String? get mensaje => _mensaje;

  void aplicarFiltro(TipoReporte? tipo) {
    _filtroTipo = tipo;
    _recalcular();
    notifyListeners();
  }

  /// Carga desde SQLite (DAO) y siembra la base la primera vez.
  Future<void> cargar() async {
    _cargando = true;
    notifyListeners();

    try {
      if (_repositorio is ReporteDao) {
        await _repositorio.sembrarSiEsNecesario();
      }
      final List<ReporteCampo> guardados =
          await _repositorio.obtenerTodos();
      _reportes = guardados;
      _recalcular();
      _mensaje = '${guardados.length} reportes cargados desde SQLite';
    } catch (error) {
      _mensaje = 'No se pudo leer la base local: $error';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Guarda un reporte nuevo y refresca el tablero.
  Future<bool> agregarReporte(ReporteCampo reporte) async {
    try {
      await _repositorio.guardar(reporte);
      _reportes = <ReporteCampo>[reporte, ..._reportes];
      _recalcular();
      _mensaje = 'Reporte ${reporte.codigo} guardado en modo offline';
      notifyListeners();
      return true;
    } catch (error) {
      _mensaje = 'No se pudo guardar el reporte: $error';
      notifyListeners();
      return false;
    }
  }

  /// Intenta sincronizar los pendientes con la API REST.
  Future<int> sincronizar() async {
    _sincronizando = true;
    notifyListeners();
    try {
      final int enviados = await _sincronizacion.sincronizarPendientes();
      if (enviados > 0) {
        await cargar();
      }
      _mensaje = '$enviados reporte(s) sincronizado(s) con la nube';
      return enviados;
    } catch (error) {
      _mensaje = 'Sin conexión: $error. Los datos siguen guardados en SQLite.';
      return 0;
    } finally {
      _sincronizando = false;
      notifyListeners();
    }
  }

  void limpiarMensaje() {
    _mensaje = null;
    notifyListeners();
  }

  void _recalcular() {
    _visibles = _filtroTipo == null
        ? List<ReporteCampo>.unmodifiable(_reportes)
        : List<ReporteCampo>.unmodifiable(
            _reportes.where(
              (ReporteCampo reporte) => reporte.tipo == _filtroTipo,
            ),
          );
  }
}
