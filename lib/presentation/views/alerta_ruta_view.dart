import 'package:flutter/material.dart';

import '../controllers/alerta_ruta_controller.dart';

/// Vista de monitoreo del acelerómetro y alerta de impacto en ruta.
///
 /// La suscripción al stream se crea en `initState` y todos los recursos se
 /// liberan en `dispose`. El `build` solo dibuja el estado del controlador.
class AlertaRutaView extends StatefulWidget {
  const AlertaRutaView({super.key, AlertaRutaController? controller})
      : _controller = controller;

  final AlertaRutaController? _controller;

  @override
  State<AlertaRutaView> createState() => _AlertaRutaViewState();
}

class _AlertaRutaViewState extends State<AlertaRutaView> {
  late final AlertaRutaController _controller =
      widget._controller ?? AlertaRutaController();

  @override
  void initState() {
    super.initState();
    _controller.iniciar();
  }

  @override
  void dispose() {
    if (widget._controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme esquema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerta de impacto en ruta'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, Widget? child) {
            final Color estado = _controller.alertaActiva
                ? esquema.error
                : esquema.primary;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  color: _controller.alertaActiva
                      ? esquema.errorContainer
                      : esquema.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: estado,
                          child: Icon(
                            _controller.alertaActiva
                                ? Icons.warning_amber_rounded
                                : Icons.sensors,
                            color: esquema.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _controller.alertaActiva
                                    ? '¡Impacto detectado!'
                                    : 'Monitoreo activo',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: estado,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Umbral: > ${AlertaRutaController.umbral.toStringAsFixed(1)} m/s² en X, Y o Z',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _EjeTile(
                  etiqueta: 'Eje X',
                  valor: _controller.x,
                  color: esquema.primary,
                  icono: Icons.swap_horiz,
                ),
                _EjeTile(
                  etiqueta: 'Eje Y',
                  valor: _controller.y,
                  color: esquema.secondary,
                  icono: Icons.swap_vert,
                ),
                _EjeTile(
                  etiqueta: 'Eje Z',
                  valor: _controller.z,
                  color: esquema.tertiary,
                  icono: Icons.unfold_more,
                ),
                if (!_controller.sensorDisponible)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _controller.errorSensor ??
                          'Acelerómetro no disponible en este dispositivo.',
                      style: TextStyle(color: esquema.error),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('simular-impacto'),
                  onPressed: _controller.simularAlerta,
                  icon: const Icon(Icons.vibration),
                  label: const Text('Simular impacto manualmente'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(Icons.info_outline, color: esquema.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'El audio desde assets/audio y la notificación de alta prioridad '
                            'tienen un enfriamiento de '
                            '${AlertaRutaController.cooldown.inMilliseconds} ms. '
                            'La suscripción, el temporizador y el reproductor se liberan en dispose().',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EjeTile extends StatelessWidget {
  const _EjeTile({
    required this.etiqueta,
    required this.valor,
    required this.color,
    required this.icono,
  });

  final String etiqueta;
  final double valor;
  final Color color;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                etiqueta,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Text(
              '${valor.toStringAsFixed(2)} m/s²',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
