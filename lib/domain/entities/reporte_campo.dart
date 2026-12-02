import 'estado_reporte.dart';
import 'tipo_reporte.dart';

/// Entidad inmutable del negocio: un reporte levantado en campo.
///
 /// Todos sus campos son privados y se exponen únicamente mediante getters.
 /// Las reglas de negocio se validan en tiempo de desarrollo con `assert`
 /// dentro de la lista de inicializadores del constructor `const`.
class ReporteCampo {
  /// Código oficial de identificación: ET- seguido de cuatro dígitos.
  static final RegExp codigoValido = RegExp(r'^ET-[0-9]{4}$');

  final String _id;
  final String _codigo;
  final String _titulo;
  final String _descripcion;
  final TipoReporte _tipo;
  final EstadoReporte _estado;
  final String _responsable;
  final double _latitud;
  final double _longitud;
  final DateTime _creadoEn;
  final bool _sincronizado;

  ReporteCampo({
    required String id,
    required String codigo,
    required String titulo,
    required String descripcion,
    required TipoReporte tipo,
    required EstadoReporte estado,
    required String responsable,
    required double latitud,
    required double longitud,
    required DateTime creadoEn,
    bool sincronizado = false,
  })  : _id = id,
        _codigo = codigo,
        _titulo = titulo,
        _descripcion = descripcion,
        _tipo = tipo,
        _estado = estado,
        _responsable = responsable,
        _latitud = latitud,
        _longitud = longitud,
        _creadoEn = creadoEn,
        _sincronizado = sincronizado,
        assert(
          codigoValido.hasMatch(codigo),
          'El código debe tener el formato ET-0000',
        ),
        assert(id.trim().isNotEmpty, 'El id no puede estar vacío'),
        assert(titulo.trim().length >= 4, 'El título es demasiado corto'),
        assert(descripcion.trim().isNotEmpty, 'La descripción es obligatoria'),
        assert(responsable.trim().isNotEmpty, 'El responsable es obligatorio'),
        assert(
          latitud >= -90 && latitud <= 90,
          'La latitud debe estar entre -90 y 90',
        ),
        assert(
          longitud >= -180 && longitud <= 180,
          'La longitud debe estar entre -180 y 180',
        );

  /// Datos de ejemplo usados para sembrar la base de datos y las pruebas.
  static final List<ReporteCampo> iniciales =
      List<ReporteCampo>.unmodifiable(<ReporteCampo>[
    ReporteCampo(
      id: 'semilla-1',
      codigo: 'ET-1001',
      titulo: 'Ruta norte sin cobertura',
      descripcion: 'Tramo sin señal entre el km 12 y el km 18.',
      tipo: TipoReporte.ruta,
      estado: EstadoReporte.pendiente,
      responsable: 'Ana Torres',
      latitud: -34.9011,
      longitud: -56.1645,
      creadoEn: DateTime.utc(2026, 12, 1, 8),
    ),
    ReporteCampo(
      id: 'semilla-2',
      codigo: 'ET-1002',
      titulo: 'Inventario de bodega sur',
      descripcion: 'Conteo de cajas ecológicas en bodega sur.',
      tipo: TipoReporte.inventario,
      estado: EstadoReporte.enProceso,
      responsable: 'Luis Pérez',
      latitud: -34.9033,
      longitud: -56.1789,
      creadoEn: DateTime.utc(2026, 12, 1, 9, 30),
      sincronizado: true,
    ),
    ReporteCampo(
      id: 'semilla-3',
      codigo: 'ET-1003',
      titulo: 'Impacto detectado en camión 4',
      descripcion: 'Posible golpe en el chasis al salir del túnel.',
      tipo: TipoReporte.emergencia,
      estado: EstadoReporte.pendiente,
      responsable: 'Ana Torres',
      latitud: -34.8977,
      longitud: -56.1712,
      creadoEn: DateTime.utc(2026, 12, 1, 10, 15),
    ),
  ]);

  String get id => _id;
  String get codigo => _codigo;
  String get titulo => _titulo;
  String get descripcion => _descripcion;
  TipoReporte get tipo => _tipo;
  EstadoReporte get estado => _estado;
  String get responsable => _responsable;
  double get latitud => _latitud;
  double get longitud => _longitud;
  DateTime get creadoEn => _creadoEn;
  bool get sincronizado => _sincronizado;

  /// Un reporte es crítico cuando es una emergencia aún no sincronizada.
  bool get esCritico =>
      _tipo == TipoReporte.emergencia && !_sincronizado;

  /// Etiqueta calculada para el tablero de reportes.
  String get etiquetaPrioridad => esCritico ? 'CRÍTICO' : 'NORMAL';

  /// Coordenadas formateadas para mostrar en la tarjeta.
  String get coordenadas =>
      '${_latitud.toStringAsFixed(4)}, ${_longitud.toStringAsFixed(4)}';

  /// Resumen corto calculado a partir de dos propiedades privadas.
  String get resumen => '$_codigo · $_titulo';

  /// Convierte la entidad a un mapa para persistirla con el DAO.
  Map<String, Object?> toMap() => <String, Object?>{
        'id': _id,
        'codigo': _codigo,
        'titulo': _titulo,
        'descripcion': _descripcion,
        'tipo': _tipo.name,
        'estado': _estado.name,
        'responsable': _responsable,
        'latitud': _latitud,
        'longitud': _longitud,
        'creado_en': _creadoEn.millisecondsSinceEpoch,
        'sincronizado': _sincronizado ? 1 : 0,
      };

  /// Reconstruye la entidad desde una fila de SQLite.
  factory ReporteCampo.fromMap(Map<String, Object?> map) => ReporteCampo(
        id: map['id']! as String,
        codigo: map['codigo']! as String,
        titulo: map['titulo']! as String,
        descripcion: map['descripcion']! as String,
        tipo: TipoReporte.values.byName(map['tipo']! as String),
        estado: EstadoReporte.values.byName(map['estado']! as String),
        responsable: map['responsable']! as String,
        latitud: (map['latitud']! as num).toDouble(),
        longitud: (map['longitud']! as num).toDouble(),
        creadoEn: DateTime.fromMillisecondsSinceEpoch(map['creado_en']! as int),
        sincronizado: (map['sincronizado']! as num) == 1,
      );

  /// Devuelve una copia inmutable con los campos solicitados cambiados.
  ReporteCampo copyWith({
    String? id,
    String? codigo,
    String? titulo,
    String? descripcion,
    TipoReporte? tipo,
    EstadoReporte? estado,
    String? responsable,
    double? latitud,
    double? longitud,
    DateTime? creadoEn,
    bool? sincronizado,
  }) =>
      ReporteCampo(
        id: id ?? _id,
        codigo: codigo ?? _codigo,
        titulo: titulo ?? _titulo,
        descripcion: descripcion ?? _descripcion,
        tipo: tipo ?? _tipo,
        estado: estado ?? _estado,
        responsable: responsable ?? _responsable,
        latitud: latitud ?? _latitud,
        longitud: longitud ?? _longitud,
        creadoEn: creadoEn ?? _creadoEn,
        sincronizado: sincronizado ?? _sincronizado,
      );

  @override
  String toString() => 'ReporteCampo($_codigo, $_titulo, ${_tipo.etiqueta})';
}
