import 'package:flutter/material.dart';

import '../../data/remote/activity_sync_service.dart';
import '../../domain/entities/activity_record.dart';
import '../../domain/entities/activity_record_stats.dart';
import '../../domain/repositories/activity_record_repository.dart';

class ActivityReportsView extends StatefulWidget {
  const ActivityReportsView({
    super.key,
    required this.repository,
    this.activitySyncService,
    this.requestNotificationPermission,
  });

  final ActivityRecordRepository repository;
  final ActivitySyncService? activitySyncService;
  final Future<bool> Function()? requestNotificationPermission;

  @override
  State<ActivityReportsView> createState() => _ActivityReportsViewState();
}

class _ActivityReportsViewState extends State<ActivityReportsView> {
  late Future<_ReportSnapshot> _reportFuture;
  Future<RemoteActivityStats>? _remoteStatsFuture;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _reportFuture = _loadReport();
    _remoteStatsFuture = widget.activitySyncService?.getStats();
  }

  Future<_ReportSnapshot> _loadReport() async {
    final stats = await widget.repository.getStats();
    final history = await widget.repository.getHistory(limit: 20);
    final typeCounts = await widget.repository.getTypeCounts();
    return _ReportSnapshot(
      stats: stats,
      history: history,
      typeCounts: typeCounts,
    );
  }

  void _reload() {
    setState(() {
      _reportFuture = _loadReport();
      _remoteStatsFuture = widget.activitySyncService?.getStats();
    });
  }

  void _retryRemoteStats() {
    final syncService = widget.activitySyncService;
    if (syncService == null) return;
    setState(() {
      _remoteStatsFuture = syncService.getStats();
    });
  }

  Future<void> _syncPendingActivities() async {
    final syncService = widget.activitySyncService;
    if (syncService == null || _isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final syncedCount = await syncService.syncPending();
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            syncedCount == 0
                ? 'No hay actividades pendientes para sincronizar.'
                : 'Se sincronizaron $syncedCount actividades.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudieron sincronizar actividades: $error'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _enableNotifications() async {
    final requestPermission = widget.requestNotificationPermission;
    if (requestPermission == null) return;
    try {
      final granted = await requestPermission();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            granted
                ? 'Avisos de actividades pendientes habilitados.'
                : 'No se concedió el permiso para mostrar avisos.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo habilitar los avisos: $error')),
      );
    }
  }

  Future<void> _registerActivity() async {
    final record = await showDialog<ActivityRecord>(
      context: context,
      builder: (_) => const _ActivityFormDialog(),
    );
    if (record == null || !mounted) return;

    try {
      await widget.repository.add(record);
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Actividad guardada localmente.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar la actividad: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes de actividad'),
        actions: [
          if (widget.requestNotificationPermission != null)
            IconButton(
              tooltip: 'Activar avisos de actividades pendientes',
              onPressed: _enableNotifications,
              icon: const Icon(Icons.notifications_active_outlined),
            ),
          if (widget.activitySyncService != null)
            IconButton(
              key: const Key('sync-activities-button'),
              tooltip: 'Sincronizar actividades',
              onPressed: _isSyncing ? null : _syncPendingActivities,
              icon: _isSyncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
            ),
          IconButton(
            tooltip: 'Actualizar reportes',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _registerActivity,
        icon: const Icon(Icons.add),
        label: const Text('Registrar actividad'),
      ),
      body: FutureBuilder<_ReportSnapshot>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ReportError(error: snapshot.error!, onRetry: _reload);
          }
          final report = snapshot.data;
          if (report == null) {
            return _ReportError(
              error: StateError('The report returned no data.'),
              onRetry: _reload,
            );
          }
          return _ReportContent(
            report: report,
            remoteStatsFuture: _remoteStatsFuture,
            onRetryRemoteStats: _retryRemoteStats,
          );
        },
      ),
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent({
    required this.report,
    required this.remoteStatsFuture,
    required this.onRetryRemoteStats,
  });

  final _ReportSnapshot report;
  final Future<RemoteActivityStats>? remoteStatsFuture;
  final VoidCallback onRetryRemoteStats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final syncedRatio = report.stats.total == 0
        ? 0.0
        : report.stats.synced / report.stats.total;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(
              'Resumen general',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (remoteStatsFuture != null) ...[
              const SizedBox(height: 12),
              _RemoteActivityStatsCard(
                future: remoteStatsFuture!,
                onRetry: onRetryRemoteStats,
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _MetricCard(
                  label: 'Total registros',
                  value: report.stats.total,
                  icon: Icons.receipt_long_outlined,
                  color: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
                _MetricCard(
                  label: 'Sincronizados',
                  value: report.stats.synced,
                  icon: Icons.cloud_done_outlined,
                  color: scheme.tertiaryContainer,
                  foreground: scheme.onTertiaryContainer,
                ),
                _MetricCard(
                  label: 'Pendientes',
                  value: report.stats.pending,
                  icon: Icons.cloud_upload_outlined,
                  color: scheme.secondaryContainer,
                  foreground: scheme.onSecondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estado de sincronización',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: syncedRatio,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(syncedRatio * 100).round()}% sincronizado',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            if (report.typeCounts.isNotEmpty) ...[
              const SizedBox(height: 16),
              _ActivityTypeChart(counts: report.typeCounts),
            ],
            const SizedBox(height: 20),
            Text(
              'Historial reciente',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (report.history.isEmpty)
              const _EmptyHistory()
            else
              ...report.history.map((record) => _HistoryCard(record: record)),
          ],
        ),
      ),
    );
  }
}

class _RemoteActivityStatsCard extends StatelessWidget {
  const _RemoteActivityStatsCard({required this.future, required this.onRetry});

  final Future<RemoteActivityStats> future;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<RemoteActivityStats>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: LinearProgressIndicator(),
            ),
          );
        }
        if (snapshot.hasError) {
          return Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.cloud_off_outlined, color: scheme.error),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'No se pudieron cargar las estadísticas del servidor.',
                        ),
                        const SizedBox(height: 4),
                        Text('${snapshot.error}'),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            tooltip: 'Reintentar estadísticas del servidor',
                            onPressed: onRetry,
                            icon: const Icon(Icons.refresh),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final stats = snapshot.data;
        if (stats == null) {
          return const SizedBox.shrink();
        }
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estadísticas del servidor',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Actividades remotas: ${stats.total}'),
                for (final entry in stats.byType.entries)
                  Text('${entry.key}: ${entry.value}'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActivityTypeChart extends StatelessWidget {
  const _ActivityTypeChart({required this.counts});

  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxCount = counts.values.reduce(
      (largest, count) => count > largest ? count : largest,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Actividades por tipo',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            for (final entry in counts.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${entry.value}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      label: '${entry.key}: ${entry.value} registros',
                      child: LinearProgressIndicator(
                        value: entry.value / maxCount,
                        color: scheme.primary,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.foreground,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground),
              const SizedBox(height: 12),
              Text(
                '$value',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: foreground, fontWeight: FontWeight.bold),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.record});

  final ActivityRecord record;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final localTime = record.createdAt.toLocal();
    final timestamp =
        '${localTime.day.toString().padLeft(2, '0')}/'
        '${localTime.month.toString().padLeft(2, '0')}/'
        '${localTime.year} '
        '${localTime.hour.toString().padLeft(2, '0')}:'
        '${localTime.minute.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(Icons.event_note_outlined, color: scheme.primary),
        ),
        title: Text(record.type),
        subtitle: Text('${record.description}\n$timestamp'),
        isThreeLine: true,
        trailing: Icon(
          record.isSynced ? Icons.cloud_done : Icons.cloud_upload_outlined,
          color: record.isSynced ? scheme.tertiary : scheme.secondary,
          semanticLabel: record.isSynced
              ? 'Sincronizado'
              : 'Pendiente de sincronizar',
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 44, color: scheme.primary),
            const SizedBox(height: 10),
            Text(
              'Aún no hay registros de actividad.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Los registros se guardan en este dispositivo.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportError extends StatelessWidget {
  const _ReportError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          color: scheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: scheme.onErrorContainer),
                const SizedBox(height: 8),
                Text(
                  'No se pudieron cargar los reportes: $error',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: onRetry,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityFormDialog extends StatefulWidget {
  const _ActivityFormDialog();

  @override
  State<_ActivityFormDialog> createState() => _ActivityFormDialogState();
}

class _ActivityFormDialogState extends State<_ActivityFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  String _type = 'Eco';

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ActivityRecord(
        type: _type,
        description: _descriptionController.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Registrar actividad'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [
                DropdownMenuItem(value: 'Eco', child: Text('Eco')),
                DropdownMenuItem(value: 'Ruta', child: Text('Ruta')),
                DropdownMenuItem(value: 'Sensor', child: Text('Sensor')),
                DropdownMenuItem(value: 'Otro', child: Text('Otro')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('activity-description'),
              controller: _descriptionController,
              maxLength: 180,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Escribe una descripción.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('save-activity-button'),
          onPressed: _save,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

class _ReportSnapshot {
  const _ReportSnapshot({
    required this.stats,
    required this.history,
    required this.typeCounts,
  });

  final ActivityRecordStats stats;
  final List<ActivityRecord> history;
  final Map<String, int> typeCounts;
}
