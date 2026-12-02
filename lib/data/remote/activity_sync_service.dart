import '../../domain/entities/activity_record.dart';
import '../../domain/repositories/activity_record_repository.dart';
import 'api_client.dart';

class ActivitySyncService {
  ActivitySyncService(this._repository, this._apiClient);

  static const int _batchSize = 100;

  final ActivityRecordRepository _repository;
  final ApiClient _apiClient;

  Future<int> syncPending() async {
    final history = await _repository.getHistory();
    final pending = history.where((record) => !record.isSynced).toList();
    var syncedCount = 0;

    for (var start = 0; start < pending.length; start += _batchSize) {
      final batch = pending.skip(start).take(_batchSize).toList();
      final payload = <String, Object?>{
        'activities': batch.map(_toSyncPayload).toList(),
      };
      final response = await _apiClient.post('activities/sync', body: payload);
      if (response is! Map<String, dynamic> ||
          response['synced'] != batch.length ||
          response['activities'] is! List ||
          (response['activities'] as List).length != batch.length) {
        throw FormatException('The API returned an invalid sync response.');
      }

      for (final record in batch) {
        final id = record.id;
        if (id == null) {
          throw StateError('A pending activity has no local database ID.');
        }
        final affectedRows = await _repository.markSynced(id);
        if (affectedRows != 1) {
          throw StateError(
            'The local activity $id could not be marked synced.',
          );
        }
      }
      syncedCount += batch.length;
    }

    return syncedCount;
  }

  Future<RemoteActivityStats> getStats() async {
    final response = await _apiClient.get('activities/stats');
    if (response is! Map<String, dynamic> ||
        response['total'] is! int ||
        response['byType'] is! Map<String, dynamic>) {
      throw FormatException('The API returned invalid activity statistics.');
    }

    final rawCounts = response['byType'] as Map<String, dynamic>;
    final counts = <String, int>{};
    for (final entry in rawCounts.entries) {
      if (entry.value is! int) {
        throw FormatException('The API returned invalid activity statistics.');
      }
      counts[entry.key] = entry.value as int;
    }
    return RemoteActivityStats(total: response['total'] as int, byType: counts);
  }

  Map<String, Object?> _toSyncPayload(ActivityRecord record) {
    final id = record.id;
    if (id == null) {
      throw StateError('A pending activity has no local database ID.');
    }
    final timestamp = record.createdAt.toUtc();
    return {
      'clientId': 'activity-$id-${timestamp.microsecondsSinceEpoch}',
      'type': record.type,
      'description': record.description,
      'createdAt': timestamp.toIso8601String(),
    };
  }
}

class RemoteActivityStats {
  const RemoteActivityStats({required this.total, required this.byType});

  final int total;
  final Map<String, int> byType;
}
