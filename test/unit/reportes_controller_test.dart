import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_sensores_multimedia/data/services/api_service.dart';
import 'package:actividad_sensores_multimedia/data/services/sincronizacion_service.dart';
import 'package:actividad_sensores_multimedia/domain/entities/reporte_campo.dart';
import 'package:actividad_sensores_multimedia/domain/entities/tipo_reporte.dart';
import 'package:actividad_sensores_multimedia/presentation/controllers/reportes_controller.dart';
import '../helpers/fake_reporte_repository.dart';

void main() {
  late FakeReporteRepository repositorio;
  late ReportesController controlador;

  setUp(() {
    repositorio = FakeReporteRepository(ReporteCampo.iniciales);
    controlador = ReportesController(
      repositorio: repositorio,
      semilla: const <ReporteCampo>[],
      sincronizacion: SincronizacionService(
        repositorio: repositorio,
        api: ApiService(),
      ),
    );
  });

  tearDown(() => controlador.dispose());

  test('cargar() obtiene los reportes del repositorio y notifica', () async {
    // Arrange
    int cambios = 0;
    controlador.addListener(() => cambios++);

    // Act
    await controlador.cargar();

    // Assert
    expect(controlador.total, 3);
    expect(controlador.pendientes, 2);
    expect(cambios, greaterThanOrEqualTo(2));
  });

  test('aplicarFiltro() reduce la lista visible', () async {
    // Arrange
    await controlador.cargar();

    // Act
    controlador.aplicarFiltro(TipoReporte.emergencia);

    // Assert
    expect(controlador.reportes, hasLength(1));
    expect(controlador.reportes.first.codigo, 'ET-1003');
    expect(controlador.filtroTipo, TipoReporte.emergencia);
  });

  test('agregarReporte() persiste y actualiza el estado', () async {
    // Arrange
    await controlador.cargar();
    final ReporteCampo nuevo = ReporteCampo.iniciales.first.copyWith(
      id: 'nuevo',
      codigo: 'ET-2001',
      titulo: 'Reporte nuevo en campo',
    );

    // Act
    final bool guardado = await controlador.agregarReporte(nuevo);

    // Assert
    expect(guardado, isTrue);
    expect(repositorio.guardados, 1);
    expect(controlador.total, 4);
    expect(controlador.reportes.first.codigo, 'ET-2001');
  });

  test('sincronizar() marca pendientes como sincronizados', () async {
    // Arrange
    await controlador.cargar();
    final SincronizacionService local = SincronizacionService(
      repositorio: repositorio,
      api: _ApiFalso(),
    );
    final ReportesController control =
        ReportesController(repositorio: repositorio, sincronizacion: local);

    // Act
    final int enviados = await control.sincronizar();

    // Assert
    expect(enviados, 2);
    expect(repositorio.sincronizados, 2);
    control.dispose();
  });
}

/// API falsa que simula respuestas correctas sin abrir sockets.
class _ApiFalso extends ApiService {
  _ApiFalso() : super(baseUrl: 'https://ejemplo.invalid');

  @override
  Future<Map<String, dynamic>> enviarReporte(
    ReporteCampo reporte, {
    required String token,
  }) async {
    expect(token, ApiService.tokenDemo);
    return <String, dynamic>{'id': 99, 'title': reporte.codigo};
  }
}
