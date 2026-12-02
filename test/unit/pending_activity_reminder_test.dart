import 'package:actividad_sensores_multimedia/data/background/pending_activity_reminder.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record_stats.dart';
import 'package:actividad_sensores_multimedia/domain/repositories/activity_record_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('notifies with the pending count when activities exist', () async {
    final notifier = _RecordingNotifier();
    final reminder = PendingActivityReminder(
      repository: _StatsRepository(
        const ActivityRecordStats(total: 5, synced: 2, pending: 3),
      ),
      notifier: notifier,
    );

    final pending = await reminder.checkAndNotify();

    expect(pending, 3);
    expect(notifier.counts, [3]);
  });

  test('does not notify when there are no pending activities', () async {
    final notifier = _RecordingNotifier();
    final reminder = PendingActivityReminder(
      repository: _StatsRepository(
        const ActivityRecordStats(total: 2, synced: 2, pending: 0),
      ),
      notifier: notifier,
    );

    final pending = await reminder.checkAndNotify();

    expect(pending, 0);
    expect(notifier.counts, isEmpty);
  });
}

class _RecordingNotifier implements PendingActivityNotifier {
  final List<int> counts = [];

  @override
  Future<void> showPendingActivities(int count) async {
    counts.add(count);
  }
}

class _StatsRepository implements ActivityRecordRepository {
  _StatsRepository(this.stats);

  final ActivityRecordStats stats;

  @override
  Future<ActivityRecord> add(ActivityRecord record) =>
      throw UnimplementedError();

  @override
  Future<int> delete(int id) => throw UnimplementedError();

  @override
  Future<ActivityRecord?> getById(int id) => throw UnimplementedError();

  @override
  Future<List<ActivityRecord>> getHistory({int? limit}) =>
      throw UnimplementedError();

  @override
  Future<ActivityRecordStats> getStats() async => stats;

  @override
  Future<Map<String, int>> getTypeCounts() async => const {};

  @override
  Future<int> markSynced(int id) => throw UnimplementedError();
}
