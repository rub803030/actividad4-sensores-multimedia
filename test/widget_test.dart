// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';

import 'package:actividad_sensores_multimedia/domain/entities/activity_record.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record_stats.dart';
import 'package:actividad_sensores_multimedia/domain/repositories/activity_record_repository.dart';
import 'package:actividad_sensores_multimedia/data/remote/activity_sync_service.dart';
import 'package:actividad_sensores_multimedia/data/remote/api_client.dart';
import 'package:actividad_sensores_multimedia/data/security/access_token_store.dart';
import 'package:actividad_sensores_multimedia/presentation/views/monitor_sensores_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sensors_plus/sensors_plus.dart';

import 'package:actividad_sensores_multimedia/main.dart';

void main() {
  testWidgets('sensor home describes available sensor features', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(activityRecordRepository: _FakeActivityRecordRepository()),
    );

    expect(find.text('Explora los sensores de tu dispositivo'), findsOneWidget);
    expect(find.text('Acelerómetro'), findsOneWidget);
    expect(find.text('Alerta multimedia'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('open-sensor-monitor-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('open-sensor-monitor-button')), findsOneWidget);
    expect(find.byTooltip('Reportes'), findsOneWidget);
  });

  testWidgets('sensor home remains usable on a narrow screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(activityRecordRepository: _FakeActivityRecordRepository()),
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const Key('open-sensor-reports-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('open-sensor-reports-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sensor home opens the live monitor', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(activityRecordRepository: _FakeActivityRecordRepository()),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('open-sensor-monitor-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(
      find.byKey(const Key('open-sensor-monitor-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-sensor-monitor-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Monitor de Sensores'), findsOneWidget);
    expect(find.text('Probar audio manualmente'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sensor home opens local reports', (WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(activityRecordRepository: _FakeActivityRecordRepository()),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('open-sensor-reports-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(
      find.byKey(const Key('open-sensor-reports-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-sensor-reports-button')));
    await tester.pumpAndSettle();

    expect(find.text('Reportes de actividad'), findsOneWidget);
    expect(find.text('Total registros'), findsOneWidget);
  });

  testWidgets('audio errors show while the accelerometer is available', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MonitorSensoresView(
          repository: _FakeActivityRecordRepository(),
          accelerometerEvents: const Stream<AccelerometerEvent>.empty(),
          playAlert: () async {
            throw StateError('audio unavailable');
          },
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Probar audio manualmente'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Probar audio manualmente'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No se pudo reproducir el audio de alerta: Bad state: audio unavailable',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'No se detectó un acelerómetro disponible en este dispositivo.',
      ),
      findsNothing,
    );
  });

  testWidgets('reports layout remains usable on a narrow screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(activityRecordRepository: _FakeActivityRecordRepository()),
    );
    await tester.tap(find.byTooltip('Reportes'));
    await tester.pumpAndSettle();

    expect(find.text('Total registros'), findsOneWidget);
    expect(find.text('Pendientes'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Aún no hay registros de actividad.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('activity form remains usable when the keyboard is visible', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(
      MyApp(activityRecordRepository: _FakeActivityRecordRepository()),
    );
    await tester.tap(find.byTooltip('Reportes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar actividad'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('activity-description')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports can save and display a local activity', (
    WidgetTester tester,
  ) async {
    final repository = _FakeActivityRecordRepository();
    await tester.pumpWidget(MyApp(activityRecordRepository: repository));
    await tester.tap(find.byTooltip('Reportes'));
    await tester.pumpAndSettle();

    expect(find.text('Aún no hay registros de actividad.'), findsOneWidget);
    await tester.tap(find.text('Registrar actividad'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('activity-description')),
      'Ruta guardada sin conexión',
    );
    await tester.tap(find.byKey(const Key('save-activity-button')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ruta guardada sin conexión'), findsOneWidget);
    expect(find.text('Total registros'), findsOneWidget);
    expect(find.text('Actividades por tipo'), findsOneWidget);
    expect(repository.records, hasLength(1));
  });

  testWidgets('reports can show remote stats and sync a pending activity', (
    WidgetTester tester,
  ) async {
    final repository = _FakeActivityRecordRepository();
    await repository.add(
      ActivityRecord(
        type: 'Sensor',
        description: 'Pending shake',
        createdAt: DateTime.utc(2026, 12, 2, 10),
      ),
    );
    var remoteCount = 0;
    final apiClient = ApiClient(
      baseUri: Uri.https('api.example.test', '/api/v1'),
      tokenStore: _FakeAccessTokenStore(),
      client: _FakeHttpClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'total': remoteCount,
              'byType': remoteCount == 0 ? <String, int>{} : {'Sensor': 1},
            }),
            200,
          );
        }

        final body =
            jsonDecode((request as http.Request).body) as Map<String, dynamic>;
        final activities = body['activities'] as List<dynamic>;
        remoteCount += activities.length;
        return http.Response(
          jsonEncode({'synced': activities.length, 'activities': activities}),
          200,
        );
      }),
    );
    final syncService = ActivitySyncService(repository, apiClient);

    await tester.pumpWidget(
      MyApp(
        activityRecordRepository: repository,
        activitySyncService: syncService,
      ),
    );
    await tester.tap(find.byTooltip('Reportes'));
    await tester.pumpAndSettle();
    expect(find.text('Actividades remotas: 0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sync-activities-button')));
    await tester.pumpAndSettle();

    expect(repository.records.single.isSynced, isTrue);
    expect(find.text('Actividades remotas: 1'), findsOneWidget);
    expect(find.text('Se sincronizaron 1 actividades.'), findsOneWidget);
    apiClient.close();
  });
}

class _FakeActivityRecordRepository implements ActivityRecordRepository {
  final List<ActivityRecord> records = [];

  @override
  Future<ActivityRecord> add(ActivityRecord record) async {
    final saved = ActivityRecord(
      id: records.length + 1,
      type: record.type,
      description: record.description,
      createdAt: record.createdAt,
    );
    records.insert(0, saved);
    return saved;
  }

  @override
  Future<int> delete(int id) async {
    final oldLength = records.length;
    records.removeWhere((record) => record.id == id);
    return oldLength - records.length;
  }

  @override
  Future<ActivityRecord?> getById(int id) async {
    for (final record in records) {
      if (record.id == id) return record;
    }
    return null;
  }

  @override
  Future<List<ActivityRecord>> getHistory({int? limit}) async {
    return limit == null
        ? List.unmodifiable(records)
        : records.take(limit).toList();
  }

  @override
  Future<ActivityRecordStats> getStats() async {
    final synced = records.where((record) => record.isSynced).length;
    return ActivityRecordStats(
      total: records.length,
      synced: synced,
      pending: records.length - synced,
    );
  }

  @override
  Future<Map<String, int>> getTypeCounts() async {
    final counts = <String, int>{};
    for (final record in records) {
      counts.update(record.type, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  @override
  Future<int> markSynced(int id) async {
    final index = records.indexWhere((record) => record.id == id);
    if (index == -1) return 0;
    final record = records[index];
    records[index] = ActivityRecord(
      id: record.id,
      type: record.type,
      description: record.description,
      createdAt: record.createdAt,
      isSynced: true,
    );
    return 1;
  }
}

class _FakeAccessTokenStore implements AccessTokenStore {
  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}
}

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.handler);

  final Future<http.Response> Function(http.BaseRequest request) handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(utf8.encode(response.body)),
      response.statusCode,
      headers: response.headers,
    );
  }
}
