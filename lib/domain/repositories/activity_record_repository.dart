import '../entities/activity_record.dart';
import '../entities/activity_record_stats.dart';

abstract interface class ActivityRecordRepository {
  Future<ActivityRecord> add(ActivityRecord record);

  Future<ActivityRecord?> getById(int id);

  Future<List<ActivityRecord>> getHistory({int? limit});

  Future<ActivityRecordStats> getStats();

  Future<Map<String, int>> getTypeCounts();

  Future<int> markSynced(int id);

  Future<int> delete(int id);
}
