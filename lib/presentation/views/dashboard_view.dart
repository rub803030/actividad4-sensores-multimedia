import 'package:flutter/material.dart';

import '../../domain/entities/reporte_campo.dart';
import '../../domain/entities/tipo_reporte.dart';
import '../controllers/reportes_controller.dart';
import 'alerta_ruta_view.dart';
import 'nuevo_reporte_view.dart';

/// Tablero responsivo de reportes de campo.
///
 /// La vista es pasiva: no ejecuta SQL, HTTP ni lógica de negocio en `build`.
 /// Solo crea la estructura con Slivers y observa al controlador.
class DashboardView extends StatefulWidget {
  const DashboardView({
    super.key,
    ReportesController? controller,
  }) : _controller = controller;

  final ReportesController? _controller;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final ReportesController _controller =
      widget._controller ?? ReportesController();

  @override
  void initState() {
    super.initState();
    _controller.cargar();
  }

  void _abrirNuevoReporte() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NuevoReporteView(controlador: _controller),
      ),
    );
  }

  void _abrirAlerta() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AlertaRutaView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final ColorScheme esquema = tema.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 190,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'EcoTrack & RutaSegura',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Image.asset(
                    'assets/images/banner_catalogo.jpg',
                    fit: BoxFit.cover,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          Color(0x33000000),
                          Color(0x99000000),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filtros adaptativos con Wrap: nunca desborda en pantallas estrechas.
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              child: ListenableBuilder(
                listenable: _controller,
                builder: (BuildContext context, Widget? child) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilterChip(
                      key: const Key('filtro-todos'),
                      label: const Text('Todos'),
                      selected: _controller.filtroTipo == null,
                      onSelected: (_) => _controller.aplicarFiltro(null),
                    ),
                    for (final TipoReporte tipo in TipoReporte.values)
                      FilterChip(
                        key: Key('filtro-${tipo.name}'),
                        label: Text(tipo.etiqueta),
                        selected: _controller.filtroTipo == tipo,
                        onSelected: (bool seleccionado) =>
                            _controller.aplicarFiltro(
                          seleccionado ? tipo : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Indicadores y acciones principales.
          SliverToBoxAdapter(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (BuildContext context, Widget? child) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        _Indicador(
                          icono: Icons.assignment_outlined,
                          etiqueta: 'Reportes',
                          valor: '${_controller.total}',
                          color: esquema.primary,
                        ),
                        const SizedBox(width: 10),
                        _Indicador(
                          icono: Icons.cloud_off,
                          etiqueta: 'Pendientes',
                          valor: '${_controller.pendientes}',
                          color: esquema.tertiary,
                        ),
                        const SizedBox(width: 10),
                        _Indicador(
                          icono: Icons.warning_amber_rounded,
                          etiqueta: 'Críticos',
                          valor: '${_controller.criticos}',
                          color: esquema.error,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        FilledButton.icon(
                          key: const Key('accion-nuevo-reporte'),
                          onPressed: _abrirNuevoReporte,
                          icon: const Icon(Icons.add_location_alt_outlined),
                          label: const Text('Nuevo reporte'),
                        ),
                        OutlinedButton.icon(
                          key: const Key('accion-alerta-ruta'),
                          onPressed: _abrirAlerta,
                          icon: const Icon(Icons.sensors),
                          label: const Text('Alerta en ruta'),
                        ),
                        TextButton.icon(
                          key: const Key('accion-sincronizar'),
                          onPressed: _controller.sincronizando
                              ? null
                              : () async {
                                  await _controller.sincronizar();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        _controller.mensaje ?? 'Sin cambios',
                                      ),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.cloud_sync_outlined),
                          label: Text(_controller.sincronizando
                              ? 'Sincronizando...'
                              : 'Sincronizar'),
                        ),
                      ],
                    ),
                    if (_controller.mensaje != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _controller.mensaje!,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: esquema.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Row(
                children: <Widget>[
                  Icon(Icons.grid_view_rounded, color: esquema.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Reportes registrados',
                    style: tema.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          // Catálogo bidimensional con childAspectRatio y maxCrossAxisExtent.
          ListenableBuilder(
            listenable: _controller,
            builder: (BuildContext context, Widget? child) {
              if (_controller.cargando && _controller.reportes.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (_controller.reportes.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No hay reportes para este filtro.',
                      style: tema.textTheme.bodyLarge,
                    ),
                  ),
                );
              }
              return SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int indice) =>
                      _TarjetaReporte(reporte: _controller.reportes[indice]),
                  childCount: _controller.reportes.length,
                ),
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 230,
                  childAspectRatio: 0.66,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
              );
            },
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 28)),
        ],
      ),
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    required this.color,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: <Widget>[
              Icon(icono, color: color),
              const SizedBox(height: 6),
              Text(
                valor,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold, color: color),
              ),
              Text(
                etiqueta,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaReporte extends StatelessWidget {
  const _TarjetaReporte({required this.reporte});

  final ReporteCampo reporte;

  @override
  Widget build(BuildContext context) {
    final ColorScheme esquema = Theme.of(context).colorScheme;
    final Color prioridad =
        reporte.esCritico ? esquema.error : esquema.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 16,
                  backgroundColor: prioridad.withValues(alpha: 0.16),
                  child: Icon(
                    reporte.esCritico
                        ? Icons.warning_amber_rounded
                        : Icons.assignment_outlined,
                    size: 18,
                    color: prioridad,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reporte.codigo,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Icon(
                  reporte.sincronizado
                      ? Icons.cloud_done
                      : Icons.cloud_off_outlined,
                  size: 18,
                  color: reporte.sincronizado
                      ? esquema.primary
                      : esquema.outline,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              reporte.titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                reporte.descripcion,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 6),
            Chip(
              label: Text(
                '${reporte.tipo.etiqueta} · ${reporte.estado.etiqueta}',
              ),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(height: 6),
            Text(
              '${reporte.etiquetaPrioridad} · ${reporte.coordenadas}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: prioridad,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
