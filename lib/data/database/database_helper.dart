import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Configuración centralizada de la base de datos embebida `ecotrack.db`.
class DatabaseHelper {
  DatabaseHelper({this.nombre = nombreBase});

  static const String nombreBase = 'ecotrack.db';
  static const int version = 1;
  static const String tablaReportes = 'reportes';

  static const String columnaId = 'id';
  static const String columnaCodigo = 'codigo';
  static const String columnaTitulo = 'titulo';
  static const String columnaDescripcion = 'descripcion';
  static const String columnaTipo = 'tipo';
  static const String columnaEstado = 'estado';
  static const String columnaResponsable = 'responsable';
  static const String columnaLatitud = 'latitud';
  static const String columnaLongitud = 'longitud';
  static const String columnaCreadoEn = 'creado_en';
  static const String columnaSincronizado = 'sincronizado';

  /// Todas las consultas seleccionan columnas explícitas.
  static const List<String> columnasReporte = <String>[
    columnaId,
    columnaCodigo,
    columnaTitulo,
    columnaDescripcion,
    columnaTipo,
    columnaEstado,
    columnaResponsable,
    columnaLatitud,
    columnaLongitud,
    columnaCreadoEn,
    columnaSincronizado,
  ];

  final String nombre;
  Database? _instancia;

  Future<Database> get database async {
    final Database? abierta = _instancia;
    if (abierta != null && abierta.isOpen) return abierta;

    // Evita abrir dos conexiones simultáneas mientras se crea la base.
    final Future<Database>? enCurso = _apertura;
    if (enCurso != null) return enCurso;

    _apertura = _abrir();
    try {
      return await _apertura!;
    } finally {
      _apertura = null;
    }
  }

  Future<Database>? _apertura;

  Future<Database> _abrir() async {
    final String directorio = await getDatabasesPath();
    final Database db = await openDatabase(
      p.join(directorio, nombre),
      version: version,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $tablaReportes (
            $columnaId TEXT PRIMARY KEY,
            $columnaCodigo TEXT NOT NULL UNIQUE,
            $columnaTitulo TEXT NOT NULL,
            $columnaDescripcion TEXT NOT NULL,
            $columnaTipo TEXT NOT NULL,
            $columnaEstado TEXT NOT NULL,
            $columnaResponsable TEXT NOT NULL,
            $columnaLatitud REAL NOT NULL,
            $columnaLongitud REAL NOT NULL,
            $columnaCreadoEn INTEGER NOT NULL,
            $columnaSincronizado INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    _instancia = db;
    return db;
  }

  Future<void> cerrar() async {
    await _instancia?.close();
    _instancia = null;
  }
}
