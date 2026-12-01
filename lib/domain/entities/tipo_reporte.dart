/// Tipos de reportes que se pueden registrar en campo.
enum TipoReporte {
  ruta('Ruta'),
  inventario('Inventario'),
  emergencia('Emergencia'),
  mantenimiento('Mantenimiento');

  const TipoReporte(this.etiqueta);

  /// Texto listo para mostrar en la interfaz.
  final String etiqueta;
}
