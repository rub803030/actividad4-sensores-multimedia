import 'package:flutter/material.dart';

import 'data/background/background_task_scheduler.dart';
import 'data/dao/activity_record_dao.dart';
import 'data/database/app_database.dart';
import 'data/notifications/local_notification_service.dart';
import 'data/repositories/activity_record_repository_impl.dart';
import 'domain/repositories/activity_record_repository.dart';
import 'presentation/views/catalogo_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackgroundTaskScheduler.initialize();

  final database = AppDatabase();
  final repository = ActivityRecordRepositoryImpl(
    ActivityRecordDao(() => database.database),
  );
  final notificationService = LocalNotificationService();
  runApp(
    MyApp(
      activityRecordRepository: repository,
      requestNotificationPermission:
          LocalNotificationService.isSupportedPlatform
          ? notificationService.requestPermission
          : null,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.activityRecordRepository,
    this.requestNotificationPermission,
  });

  final ActivityRecordRepository activityRecordRepository;
  final Future<bool> Function()? requestNotificationPermission;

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
      home: CatalogoView(
        activityRecordRepository: activityRecordRepository,
        requestNotificationPermission: requestNotificationPermission,
      ),
    );
  }
}
