import 'dart:convert';

import 'package:actividad_sensores_multimedia/data/remote/activity_sync_service.dart';
import 'package:actividad_sensores_multimedia/data/remote/api_client.dart';
import 'package:actividad_sensores_multimedia/data/remote/api_exception.dart';
import 'package:actividad_sensores_multimedia/data/security/access_token_store.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record_stats.dart';
import 'package:actividad_sensores_multimedia/domain/repositories/activity_record_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  test('syncs pending records idempotently and marks them locally', () async {
    final record = _record(id: 7, isSynced: false);
    final repository = _FakeRepository([record]);
    final fakeClient = _FakeHttpClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/activities/sync');
      final body =
          jsonDecode((request as http.Request).body) as Map<String, dynamic>;
      final activities = body['activities'] as List<dynamic>;
      expect(activities.single['clientId'], 'activity-7-1796205600000000');
      return http.Response(
        jsonEncode({
          'synced': 1,
          'activities': [
            {'id': 12},
          ],
        }),
        200,
      );
    });
    final (service, client) = _service(repository, fakeClient);

    expect(await service.syncPending(), 1);
    expect(repository.markedIds, [7]);
    client.close();
  });

  test('does not mark local activities when the API rejects a sync', () async {
    final repository = _FakeRepository([_record(id: 9, isSynced: false)]);
    final (service, client) = _service(
      repository,
      _FakeHttpClient((_) async => http.Response('{}', 503)),
    );

    await expectLater(service.syncPending(), throwsA(isA<ApiException>()));
    expect(repository.markedIds, isEmpty);
    client.close();
  });

  test('loads and validates remote statistics', () async {
    final (service, client) = _service(
      _FakeRepository(const []),
      _FakeHttpClient(
        (_) async =>
            http.Response('{"total":3,"byType":{"Sensor":2,"Eco":1}}', 200),
      ),
    );

    final stats = await service.getStats();

    expect(stats.total, 3);
    expect(stats.byType, {'Sensor': 2, 'Eco': 1});
    client.close();
  });
}

(ActivitySyncService, ApiClient) _service(
  ActivityRecordRepository repository,
  http.Client client,
) {
  final apiClient = ApiClient(
    baseUri: Uri.https('api.example.test', '/api/v1'),
    tokenStore: _FakeTokenStore(),
    client: client,
  );
  return (ActivitySyncService(repository, apiClient), apiClient);
}

ActivityRecord _record({required int id, required bool isSynced}) {
  return ActivityRecord(
    id: id,
    type: 'Sensor',
    description: 'Shake detected',
    createdAt: DateTime.utc(2026, 12, 2, 10),
    isSynced: isSynced,
  );
}

class _FakeTokenStore implements AccessTokenStore {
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

class _FakeRepository implements ActivityRecordRepository {
  _FakeRepository(this.records);

  final List<ActivityRecord> records;
  final List<int> markedIds = [];

  @override
  Future<ActivityRecord> add(ActivityRecord record) async => record;

  @override
  Future<int> delete(int id) async => 0;

  @override
  Future<ActivityRecord?> getById(int id) async => null;

  @override
  Future<List<ActivityRecord>> getHistory({int? limit}) async =>
      List<ActivityRecord>.unmodifiable(records);

  @override
  Future<ActivityRecordStats> getStats() async =>
      const ActivityRecordStats(total: 0, synced: 0, pending: 0);

  @override
  Future<Map<String, int>> getTypeCounts() async => const {};

  @override
  Future<int> markSynced(int id) async {
    markedIds.add(id);
    return 1;
  }
}
