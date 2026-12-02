import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_sensores_multimedia/domain/entities/reporte_campo.dart';
import 'package:actividad_sensores_multimedia/domain/entities/tipo_reporte.dart';
import 'package:actividad_sensores_multimedia/presentation/controllers/reportes_controller.dart';
import 'package:actividad_sensores_multimedia/presentation/views/dashboard_view.dart';
import '../helpers/fake_reporte_repository.dart';

void main() {
  late ReportesController controlador;

  setUp(() {
    controlador = ReportesController(
      repositorio: FakeReporteRepository(ReporteCampo.iniciales),
      semilla: const <ReporteCampo>[],
    );
  });

  tearDown(() => controlador.dispose());

  testWidgets('el tablero renderiza filtros y la cuadrícula', (
    WidgetTester tester,
  ) async {
    // Arrange
    await tester.pumpWidget(
      MaterialApp(home: DashboardView(controller: controlador)),
    );
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.byKey(const Key('filtro-emergencia')));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.byType(SliverGrid), findsOneWidget);
    expect(find.byType(Wrap), findsWidgets);
    expect(controlador.filtroTipo, TipoReporte.emergencia);
    expect(controlador.reportes, hasLength(1));
    expect(find.text('ET-1003'), findsOneWidget);
  });

  testWidgets('los botones de acción responden al tap', (
    WidgetTester tester,
  ) async {
    // Arrange
    await tester.pumpWidget(
      MaterialApp(home: DashboardView(controller: controlador)),
    );
    await tester.pumpAndSettle();

    // Act: abre el formulario y luego regresa al tablero.
    await tester.tap(find.byKey(const Key('accion-nuevo-reporte')));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Nuevo reporte de campo'), findsOneWidget);
    expect(find.byKey(const Key('campo-codigo')), findsOneWidget);

    final NavigatorState navigator =
        tester.state(find.byType(Navigator).first);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('accion-alerta-ruta')), findsOneWidget);
  });
}
