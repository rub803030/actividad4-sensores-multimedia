/// Estados del ciclo de vida de un reporte.
enum EstadoReporte {
  pendiente('Pendiente'),
  enProceso('En proceso'),
  resuelto('Resuelto');

  const EstadoReporte(this.etiqueta);

  /// Texto listo para mostrar en la interfaz.
  final String etiqueta;
}
