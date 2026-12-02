import 'dart:io';

import 'package:actividad_sensores_multimedia/data/dao/activity_record_dao.dart';
import 'package:actividad_sensores_multimedia/data/database/app_database.dart';
import 'package:actividad_sensores_multimedia/data/remote/activity_sync_service.dart';
import 'package:actividad_sensores_multimedia/data/remote/api_client.dart';
import 'package:actividad_sensores_multimedia/data/security/access_token_store.dart';
import 'package:actividad_sensores_multimedia/data/repositories/activity_record_repository_impl.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record.dart';
import 'package:actividad_sensores_multimedia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;

const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'syncs a pending local activity with the configured API',
    skip: apiBaseUrl.isEmpty,
    (WidgetTester tester) async {
      final temporaryDirectory = await Directory.systemTemp.createTemp(
        'local_api_sync_',
      );
      final database = AppDatabase(
        path: path.join(temporaryDirectory.path, 'activities.db'),
      );
      final repository = ActivityRecordRepositoryImpl(
        ActivityRecordDao(() => database.database),
      );
      final apiClient = ApiClient(
        baseUri: Uri.parse(apiBaseUrl),
        tokenStore: _EmptyAccessTokenStore(),
        allowInsecureForDevelopment: true,
      );
      final syncService = ActivitySyncService(repository, apiClient);

      try {
        final pendingRecord = await repository.add(
          ActivityRecord(
            type: 'Sensor',
            description: 'Android API integration test',
            createdAt: DateTime.now().toUtc(),
          ),
        );
        await tester.pumpWidget(
          MyApp(
            activityRecordRepository: repository,
            activitySyncService: syncService,
          ),
        );
        await tester.tap(find.byTooltip('Reportes'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('sync-activities-button')));
        await tester.pumpAndSettle();

        expect((await repository.getById(pendingRecord.id!))?.isSynced, isTrue);
        expect(find.text('Actividades remotas: 1'), findsOneWidget);
      } finally {
        apiClient.close();
        await database.close();
        await temporaryDirectory.delete(recursive: true);
      }
    },
  );
}

class _EmptyAccessTokenStore implements AccessTokenStore {
  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}
}
