import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'data/background/background_task_scheduler.dart';
import 'data/dao/activity_record_dao.dart';
import 'data/database/app_database.dart';
import 'data/notifications/local_notification_service.dart';
import 'data/remote/activity_sync_service.dart';
import 'data/remote/api_client.dart';
import 'data/repositories/activity_record_repository_impl.dart';
import 'data/security/access_token_store.dart';
import 'domain/repositories/activity_record_repository.dart';
import 'presentation/views/sensor_home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackgroundTaskScheduler.initialize();

  final database = AppDatabase();
  final repository = ActivityRecordRepositoryImpl(
    ActivityRecordDao(() => database.database),
  );
  const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  final apiUri = apiBaseUrl.isEmpty ? null : Uri.tryParse(apiBaseUrl);
  if (apiBaseUrl.isNotEmpty && apiUri == null) {
    throw FormatException('API_BASE_URL must be a valid absolute URL.');
  }
  final apiClient = apiUri == null
      ? null
      : ApiClient(
          baseUri: apiUri,
          tokenStore: SecureAccessTokenStore(),
          allowInsecureForDevelopment: kDebugMode,
        );
  final activitySyncService = apiClient == null
      ? null
      : ActivitySyncService(repository, apiClient);
  final notificationService = LocalNotificationService();
  runApp(
    MyApp(
      activityRecordRepository: repository,
      activitySyncService: activitySyncService,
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
    this.activitySyncService,
    this.requestNotificationPermission,
  });

  final ActivityRecordRepository activityRecordRepository;
  final ActivitySyncService? activitySyncService;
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
      home: SensorHomeView(
        repository: activityRecordRepository,
        activitySyncService: activitySyncService,
        requestNotificationPermission: requestNotificationPermission,
      ),
    );
  }
}
