import 'package:flutter/material.dart';

import '../../data/services/notificaciones_service.dart';
import '../../domain/entities/estado_reporte.dart';
import '../../domain/entities/reporte_campo.dart';
import '../../domain/entities/tipo_reporte.dart';
import '../controllers/reportes_controller.dart';

/// Formulario de captura validada de reportes en campo.
///
 /// Usa `Form` + `GlobalKey<FormState>` y RegExp para el código. El botón de
 /// envío permanece deshabilitado hasta aceptar los términos de seguridad.
class NuevoReporteView extends StatefulWidget {
  const NuevoReporteView({
    super.key,
    required this.controlador,
    Future<bool> Function(ReporteCampo reporte)? onGuardar,
    Future<void> Function(String codigo)? onNotificar,
  })  : _onGuardar = onGuardar,
        _onNotificar = onNotificar;

  final ReportesController controlador;
  final Future<bool> Function(ReporteCampo reporte)? _onGuardar;
  final Future<void> Function(String codigo)? _onNotificar;

  @override
  State<NuevoReporteView> createState() => _NuevoReporteViewState();
}

class _NuevoReporteViewState extends State<NuevoReporteView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codigo = TextEditingController();
  final TextEditingController _titulo = TextEditingController();
  final TextEditingController _descripcion = TextEditingController();
  final TextEditingController _responsable = TextEditingController();

  TipoReporte _tipo = TipoReporte.ruta;
  EstadoReporte _estado = EstadoReporte.pendiente;
  bool _aceptaTerminos = false;
  bool _guardando = false;

  bool get _puedeEnviar => _aceptaTerminos && !_guardando;

  @override
  void dispose() {
    _codigo.dispose();
    _titulo.dispose();
    _descripcion.dispose();
    _responsable.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);
    final ReporteCampo reporte = ReporteCampo(
      id: 'reporte-${DateTime.now().microsecondsSinceEpoch}',
      codigo: _codigo.text.trim().toUpperCase(),
      titulo: _titulo.text.trim(),
      descripcion: _descripcion.text.trim(),
      tipo: _tipo,
      estado: _estado,
      responsable: _responsable.text.trim(),
      latitud: -34.9011,
      longitud: -56.1645,
      creadoEn: DateTime.now().toUtc(),
    );

    final bool guardado = await (widget._onGuardar ??
        widget.controlador.agregarReporte)(reporte);
    if (!mounted) return;
    setState(() => _guardando = false);

    if (!guardado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el reporte')),
      );
      return;
    }

    await (widget._onNotificar ??
        NotificacionesService.mostrarNotificacionEnvio)(reporte.codigo);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme esquema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo reporte de campo')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(
                'Captura offline',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Los datos se guardan en SQLite y se sincronizan después.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              TextFormField(
                key: const Key('campo-codigo'),
                controller: _codigo,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Código de identificación (ET-0000)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.fingerprint),
                ),
                validator: (String? valor) {
                  final String texto = valor?.trim().toUpperCase() ?? '';
                  if (!ReporteCampo.codigoValido.hasMatch(texto)) {
                    return 'Use el formato ET- seguido de 4 dígitos';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('campo-titulo'),
                controller: _titulo,
                decoration: const InputDecoration(
                  labelText: 'Título del reporte',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (String? valor) =>
                    (valor?.trim().length ?? 0) >= 4
                        ? null
                        : 'El título debe tener al menos 4 caracteres',
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('campo-descripcion'),
                controller: _descripcion,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (String? valor) => valor?.trim().isNotEmpty ?? false
                    ? null
                    : 'La descripción es obligatoria',
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('campo-responsable'),
                controller: _responsable,
                decoration: const InputDecoration(
                  labelText: 'Responsable',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (String? valor) => valor?.trim().isNotEmpty ?? false
                    ? null
                    : 'Indique el responsable',
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<TipoReporte>(
                key: const Key('campo-tipo'),
                initialValue: _tipo,
                decoration: const InputDecoration(
                  labelText: 'Tipo de reporte',
                  border: OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<TipoReporte>>[
                  for (final TipoReporte tipo in TipoReporte.values)
                    DropdownMenuItem<TipoReporte>(
                      value: tipo,
                      child: Text(tipo.etiqueta),
                    ),
                ],
                onChanged: (TipoReporte? valor) {
                  if (valor != null) setState(() => _tipo = valor);
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<EstadoReporte>(
                key: const Key('campo-estado'),
                initialValue: _estado,
                decoration: const InputDecoration(
                  labelText: 'Estado',
                  border: OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<EstadoReporte>>[
                  for (final EstadoReporte estado in EstadoReporte.values)
                    DropdownMenuItem<EstadoReporte>(
                      value: estado,
                      child: Text(estado.etiqueta),
                    ),
                ],
                onChanged: (EstadoReporte? valor) {
                  if (valor != null) setState(() => _estado = valor);
                },
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                key: const Key('aceptar-terminos'),
                value: _aceptaTerminos,
                onChanged: (bool? valor) =>
                    setState(() => _aceptaTerminos = valor ?? false),
                title: const Text('Acepto los términos de seguridad en campo'),
                subtitle: const Text(
                  'Confirmo que la información registrada es verídica.',
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                key: const Key('guardar-reporte'),
                onPressed: _puedeEnviar ? _guardar : null,
                icon: const Icon(Icons.save_outlined),
                label: Text(_guardando ? 'Guardando...' : 'Guardar reporte'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: esquema.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
