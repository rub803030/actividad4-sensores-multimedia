import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_sensores_multimedia/domain/entities/estado_reporte.dart';
import 'package:actividad_sensores_multimedia/domain/entities/reporte_campo.dart';
import 'package:actividad_sensores_multimedia/domain/entities/tipo_reporte.dart';

void main() {
  group('ReporteCampo (entidad inmutable)', () {
    test('los getters privados y calculados devuelven el estado correcto', () {
      // Arrange
      final ReporteCampo reporte = ReporteCampo.iniciales.first;

      // Act
      final String resumen = reporte.resumen;
      final bool critico = reporte.esCritico;

      // Assert
      expect(reporte.codigo, 'ET-1001');
      expect(resumen, 'ET-1001 · Ruta norte sin cobertura');
      expect(critico, isFalse);
      expect(reporte.etiquetaPrioridad, 'NORMAL');
      expect(reporte.coordenadas, contains(','));
    });

    test('una emergencia pendiente se marca como crítica', () {
      // Arrange
      final ReporteCampo emergencia = ReporteCampo.iniciales[2];

      // Act
      final bool esCritico = emergencia.esCritico;

      // Assert
      expect(esCritico, isTrue);
      expect(emergencia.etiquetaPrioridad, 'CRÍTICO');
    });

    test('assert rechaza códigos con formato inválido', () {
      // Arrange / Act
      void crear() => ReporteCampo(
            id: 'x',
            codigo: 'ABC-1',
            titulo: 'Título válido',
            descripcion: 'Descripción',
            tipo: TipoReporte.ruta,
            estado: EstadoReporte.pendiente,
            responsable: 'Ana',
            latitud: 0,
            longitud: 0,
            creadoEn: DateTime.utc(2026),
          );

      // Assert
      expect(crear, throwsA(isA<AssertionError>()));
    });

    test('toMap y fromMap conservan todos los datos (persistencia)', () {
      // Arrange
      final ReporteCampo original = ReporteCampo.iniciales[1];

      // Act
      final ReporteCampo reconstruido =
          ReporteCampo.fromMap(original.toMap());

      // Assert
      expect(reconstruido.codigo, original.codigo);
      expect(reconstruido.tipo, TipoReporte.inventario);
      expect(reconstruido.estado, EstadoReporte.enProceso);
      expect(reconstruido.sincronizado, isTrue);
      expect(reconstruido.latitud, original.latitud);
    });

    test('copyWith genera una copia sin mutar el original', () {
      // Arrange
      final ReporteCampo original = ReporteCampo.iniciales.first;

      // Act
      final ReporteCampo copia =
          original.copyWith(sincronizado: true, titulo: 'Ruta actualizada');

      // Assert
      expect(copia.titulo, 'Ruta actualizada');
      expect(copia.sincronizado, isTrue);
      expect(original.sincronizado, isFalse);
    });
  });
}
