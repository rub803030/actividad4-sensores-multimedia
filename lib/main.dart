import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';

import 'data/services/notificaciones_service.dart';
import 'presentation/views/catalogo_view.dart';

/// Punto de entrada de las tareas en segundo plano. Debe ser una función de
/// nivel superior y llevar la anotación vm:entry-point para que el compilador
/// AOT de Release no la elimine al optimizar.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case 'sincronizacionInventario':
        // Sincronización silenciosa de inventario (simulación).
        debugPrint('Sincronizando inventario en segundo plano...');
        break;
    }
    return true;
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificacionesService.inicializar();

  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    'sincronizacion_inventario',
    'sincronizacionInventario',
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF00695C),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Actividad Sensores y Multimedia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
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
      ),
      home: const CatalogoView(),
    );
  }
}
