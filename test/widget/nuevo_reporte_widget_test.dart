import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_sensores_multimedia/domain/entities/reporte_campo.dart';
import 'package:actividad_sensores_multimedia/presentation/controllers/reportes_controller.dart';
import 'package:actividad_sensores_multimedia/presentation/views/nuevo_reporte_view.dart';
import '../helpers/fake_reporte_repository.dart';

void main() {
  late ReportesController controlador;
  late List<ReporteCampo> guardados;
  late List<String> notificados;

  setUp(() {
    controlador = ReportesController(
      repositorio: FakeReporteRepository(),
      semilla: const <ReporteCampo>[],
    );
    guardados = <ReporteCampo>[];
    notificados = <String>[];
  });

  tearDown(() => controlador.dispose());

  Widget construirApp() => MaterialApp(
        home: NuevoReporteView(
          controlador: controlador,
          onGuardar: (ReporteCampo reporte) async {
            guardados.add(reporte);
            return true;
          },
          onNotificar: (String codigo) async => notificados.add(codigo),
        ),
      );

  /// El formulario usa un ListView perezoso: se amplía el viewport para que
  /// todos los campos estén montados y se pueda simular el tap sobre ellos.
  void configurarPantalla(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('el botón permanece deshabilitado hasta aceptar términos', (
    WidgetTester tester,
  ) async {
    // Arrange
    configurarPantalla(tester);
    await tester.pumpWidget(construirApp());
    await tester.ensureVisible(find.byKey(const Key('guardar-reporte')));
    await tester.pump();

    // Act
    final FilledButton antes = tester.widget<FilledButton>(
      find.byKey(const Key('guardar-reporte')),
    );
    await tester.ensureVisible(find.byKey(const Key('aceptar-terminos')));
    await tester.tap(find.byKey(const Key('aceptar-terminos')));
    await tester.pump();
    final FilledButton despues = tester.widget<FilledButton>(
      find.byKey(const Key('guardar-reporte')),
    );

    // Assert
    expect(antes.onPressed, isNull);
    expect(despues.onPressed, isNotNull);
  });

  testWidgets('valida el código con RegExp y guarda un reporte válido', (
    WidgetTester tester,
  ) async {
    // Arrange
    configurarPantalla(tester);
    await tester.pumpWidget(construirApp());
    await tester.ensureVisible(find.byKey(const Key('aceptar-terminos')));
    await tester.tap(find.byKey(const Key('aceptar-terminos')));
    await tester.pump();

    // Act: código inválido primero.
    await tester.enterText(find.byKey(const Key('campo-codigo')), 'ABC-1');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('guardar-reporte')));
    await tester.tap(find.byKey(const Key('guardar-reporte')));
    await tester.pump();

    // Assert: la validación bloquea el guardado.
    expect(find.text('Use el formato ET- seguido de 4 dígitos'), findsOneWidget);
    expect(guardados, isEmpty);

    // Act: datos válidos y segundo tap.
    await tester.enterText(find.byKey(const Key('campo-codigo')), 'et-2026');
    await tester.ensureVisible(find.byKey(const Key('campo-titulo')));
    await tester.enterText(find.byKey(const Key('campo-titulo')), 'Ruta revisada');
    await tester.ensureVisible(find.byKey(const Key('campo-descripcion')));
    await tester.enterText(
      find.byKey(const Key('campo-descripcion')),
      'Revisión del tramo sur sin cobertura.',
    );
    await tester.ensureVisible(find.byKey(const Key('campo-responsable')));
    await tester.enterText(find.byKey(const Key('campo-responsable')), 'Ana');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('guardar-reporte')));
    await tester.tap(find.byKey(const Key('guardar-reporte')));
    await tester.pumpAndSettle();

    // Assert
    expect(guardados, hasLength(1));
    expect(guardados.first.codigo, 'ET-2026');
    expect(notificados, <String>['ET-2026']);
  });
}
