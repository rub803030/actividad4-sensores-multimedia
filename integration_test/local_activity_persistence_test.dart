import 'dart:io';

import 'package:actividad_sensores_multimedia/data/dao/activity_record_dao.dart';
import 'package:actividad_sensores_multimedia/data/database/app_database.dart';
import 'package:actividad_sensores_multimedia/data/repositories/activity_record_repository_impl.dart';
import 'package:actividad_sensores_multimedia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('activity remains in SQLite after reopening the database', (
    WidgetTester tester,
  ) async {
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'local_activity_integration_',
    );
    final databasePath = path.join(temporaryDirectory.path, 'activity.db');
    var database = AppDatabase(path: databasePath);
    var repository = ActivityRecordRepositoryImpl(
      ActivityRecordDao(() => database.database),
    );

    try {
      await tester.pumpWidget(MyApp(activityRecordRepository: repository));
      await tester.tap(find.byTooltip('Reportes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar actividad'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('activity-description')),
        'Persistencia local verificada',
      );
      await tester.tap(find.byKey(const Key('save-activity-button')));
      await tester.pumpAndSettle();

      expect(await repository.getHistory(), hasLength(1));

      await database.close();
      database = AppDatabase(path: databasePath);
      repository = ActivityRecordRepositoryImpl(
        ActivityRecordDao(() => database.database),
      );

      final restoredHistory = await repository.getHistory();
      expect(restoredHistory, hasLength(1));
      expect(
        restoredHistory.single.description,
        'Persistencia local verificada',
      );
    } finally {
      await database.close();
      await temporaryDirectory.delete(recursive: true);
    }
  });
}
