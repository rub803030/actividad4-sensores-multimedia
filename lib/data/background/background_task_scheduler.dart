import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../dao/activity_record_dao.dart';
import '../database/app_database.dart';
import '../notifications/local_notification_service.dart';
import '../repositories/activity_record_repository_impl.dart';
import 'pending_activity_reminder.dart';

const String _pendingActivityTask =
    'com.example.actividad_sensores_multimedia.pending_activity_reminder';

class BackgroundTaskScheduler {
  static bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> initialize() async {
    if (!isSupportedPlatform) return;

    final workmanager = Workmanager();
    await workmanager.initialize(_backgroundCallbackDispatcher);
    await workmanager.registerPeriodicTask(
      _pendingActivityTask,
      _pendingActivityTask,
      frequency: const Duration(hours: 12),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  }
}

@pragma('vm:entry-point')
void _backgroundCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != _pendingActivityTask) return true;

    WidgetsFlutterBinding.ensureInitialized();
    final database = AppDatabase();
    try {
      final repository = ActivityRecordRepositoryImpl(
        ActivityRecordDao(() => database.database),
      );
      final reminder = PendingActivityReminder(
        repository: repository,
        notifier: LocalNotificationService(),
      );
      await reminder.checkAndNotify();
      return true;
    } finally {
      await database.close();
    }
  });
}
