import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';

import 'data/dao/reporte_dao.dart';
import 'data/services/notificaciones_service.dart';
import 'data/services/sincronizacion_service.dart';
import 'presentation/views/dashboard_view.dart';

/// Entry point AOT de la tarea periódica en segundo plano.
///
 /// `@pragma('vm:entry-point')` evita que el compilador Release elimine esta
 /// función de nivel superior durante la optimización.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    try {
      switch (task) {
        case 'sincronizacionReportes':
          final SincronizacionService servicio = SincronizacionService(
            repositorio: ReporteDao(),
          );
          await servicio.sincronizarPendientes();
          break;
      }
      return true;
    } catch (error) {
      debugPrint('Error en tarea en segundo plano: $error');
      return false;
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Telemetría global de errores: Flutter y errores nativos del plataforma.
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Error Flutter: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Error de plataforma: $error\n$stack');
    return true;
  };

  await NotificacionesService.inicializar();

  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    'sincronizacion_reportes',
    'sincronizacionReportes',
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
  );

  runApp(const EcoTrackApp());
}

class EcoTrackApp extends StatelessWidget {
  const EcoTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme esquema = ColorScheme.fromSeed(
      seedColor: const Color(0xFF00695C),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'EcoTrack & RutaSegura Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: esquema,
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        appBarTheme: AppBarTheme(
          backgroundColor: esquema.primary,
          foregroundColor: esquema.onPrimary,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const DashboardView(),
    );
  }
}
