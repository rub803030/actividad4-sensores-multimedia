import 'package:sqflite/sqflite.dart';

import '../../domain/entities/reporte_campo.dart';
import '../../domain/repositories/reporte_repository.dart';
import '../database/database_helper.dart';

/// DAO de reportes: única clase autorizada para ejecutar SQL en la app.
class ReporteDao implements ReporteRepository {
  ReporteDao({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper();

  final DatabaseHelper _helper;

  Future<Database> get _db => _helper.database;

  @override
  Future<List<ReporteCampo>> obtenerTodos() async {
    final List<Map<String, Object?>> filas = await (await _db).query(
      DatabaseHelper.tablaReportes,
      columns: DatabaseHelper.columnasReporte,
      orderBy: '${DatabaseHelper.columnaCreadoEn} DESC',
    );
    return filas.map(ReporteCampo.fromMap).toList(growable: false);
  }

  @override
  Future<List<ReporteCampo>> obtenerPendientes() async {
    // Parámetros posicionales (whereArgs): nunca concatenar valores en SQL.
    final List<Map<String, Object?>> filas = await (await _db).query(
      DatabaseHelper.tablaReportes,
      columns: DatabaseHelper.columnasReporte,
      where: '${DatabaseHelper.columnaSincronizado} = ?',
      whereArgs: <Object?>[0],
      orderBy: '${DatabaseHelper.columnaCreadoEn} DESC',
    );
    return filas.map(ReporteCampo.fromMap).toList(growable: false);
  }

  @override
  Future<ReporteCampo?> buscarPorCodigo(String codigo) async {
    final List<Map<String, Object?>> filas = await (await _db).query(
      DatabaseHelper.tablaReportes,
      columns: DatabaseHelper.columnasReporte,
      where: '${DatabaseHelper.columnaCodigo} = ?',
      whereArgs: <Object?>[codigo],
      limit: 1,
    );
    if (filas.isEmpty) return null;
    return ReporteCampo.fromMap(filas.first);
  }

  @override
  Future<void> guardar(ReporteCampo reporte) async {
    await (await _db).insert(
      DatabaseHelper.tablaReportes,
      reporte.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Siembra los datos iniciales solo cuando la tabla está vacía.
  Future<void> sembrarSiEsNecesario() async {
    final Database db = await _db;
    final int cantidad = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DatabaseHelper.tablaReportes}',
          ),
        ) ??
        0;
    if (cantidad > 0) return;

    final Batch lote = db.batch();
    for (final ReporteCampo reporte in ReporteCampo.iniciales) {
      lote.insert(DatabaseHelper.tablaReportes, reporte.toMap());
    }
    await lote.commit();
  }

  @override
  Future<void> marcarSincronizado(String id) async {
    await (await _db).update(
      DatabaseHelper.tablaReportes,
      <String, Object?>{DatabaseHelper.columnaSincronizado: 1},
      where: '${DatabaseHelper.columnaId} = ?',
      whereArgs: <Object?>[id],
    );
  }
}
