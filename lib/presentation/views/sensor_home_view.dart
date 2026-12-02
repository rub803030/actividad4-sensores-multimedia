import 'package:flutter/material.dart';

import '../../data/remote/activity_sync_service.dart';
import '../../domain/repositories/activity_record_repository.dart';
import 'activity_reports_view.dart';
import 'monitor_sensores_view.dart';

class SensorHomeView extends StatelessWidget {
  const SensorHomeView({
    super.key,
    required this.repository,
    this.activitySyncService,
    this.requestNotificationPermission,
  });

  final ActivityRecordRepository repository;
  final ActivitySyncService? activitySyncService;
  final Future<bool> Function()? requestNotificationPermission;

  void _openMonitor(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MonitorSensoresView(repository: repository),
      ),
    );
  }

  void _openReports(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActivityReportsView(
          repository: repository,
          activitySyncService: activitySyncService,
          requestNotificationPermission: requestNotificationPermission,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensores y multimedia'),
        actions: [
          IconButton(
            key: const Key('sensor-home-reports-action'),
            tooltip: 'Reportes',
            onPressed: () => _openReports(context),
            icon: const Icon(Icons.assessment_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    Image.asset(
                      'assets/images/sensor_header.jpg',
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        'Explora los sensores de tu dispositivo',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Funciones disponibles',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _SensorFeatureCard(
                icon: Icons.screen_rotation_alt,
                color: scheme.primary,
                title: 'Acelerómetro',
                description:
                    'Consulta los ejes X, Y y Z y detecta movimientos bruscos.',
              ),
              const SizedBox(height: 10),
              _SensorFeatureCard(
                icon: Icons.graphic_eq,
                color: scheme.secondary,
                title: 'Alerta multimedia',
                description:
                    'Reproduce un aviso sonoro cuando se detecta una sacudida.',
              ),
              const SizedBox(height: 10),
              _SensorFeatureCard(
                icon: Icons.save_outlined,
                color: scheme.tertiary,
                title: 'Registro local',
                description:
                    'Las sacudidas detectadas se guardan en el dispositivo '
                    'y aparecen en los reportes.',
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const Key('open-sensor-monitor-button'),
                onPressed: () => _openMonitor(context),
                icon: const Icon(Icons.sensors),
                label: const Text('Abrir monitor de sensores'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('open-sensor-reports-button'),
                onPressed: () => _openReports(context),
                icon: const Icon(Icons.assessment_outlined),
                label: const Text('Ver reportes locales'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SensorFeatureCard extends StatelessWidget {
  const _SensorFeatureCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(description),
        isThreeLine: true,
      ),
    );
  }
}
