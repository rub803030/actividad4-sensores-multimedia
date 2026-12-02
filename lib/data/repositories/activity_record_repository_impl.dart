import '../../domain/entities/activity_record.dart';
import '../../domain/entities/activity_record_stats.dart';
import '../../domain/repositories/activity_record_repository.dart';
import '../dao/activity_record_dao.dart';

class ActivityRecordRepositoryImpl implements ActivityRecordRepository {
  ActivityRecordRepositoryImpl(this._dao);

  final ActivityRecordDao _dao;

  @override
  Future<ActivityRecord> add(ActivityRecord record) {
    return _dao.insert(
      ActivityRecord(
        type: record.type,
        description: record.description,
        createdAt: record.createdAt,
      ),
    );
  }

  @override
  Future<ActivityRecord?> getById(int id) => _dao.getById(id);

  @override
  Future<List<ActivityRecord>> getHistory({int? limit}) =>
      _dao.getHistory(limit: limit);

  @override
  Future<ActivityRecordStats> getStats() => _dao.getStats();

  @override
  Future<Map<String, int>> getTypeCounts() => _dao.getTypeCounts();

  @override
  Future<int> markSynced(int id) => _dao.markSynced(id);

  @override
  Future<int> delete(int id) => _dao.delete(id);
}
