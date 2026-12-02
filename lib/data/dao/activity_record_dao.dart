import 'package:sqflite/sqflite.dart';

import '../../domain/entities/activity_record.dart';
import '../../domain/entities/activity_record_stats.dart';
import '../database/activity_record_schema.dart';

class ActivityRecordDao {
  ActivityRecordDao(this._getDatabase);

  static const String tableName = ActivityRecordSchema.tableName;

  final Future<Database> Function() _getDatabase;

  Future<ActivityRecord> insert(ActivityRecord record) async {
    final database = await _getDatabase();
    final id = await database.insert(tableName, record.toMap());
    return ActivityRecord(
      id: id,
      type: record.type,
      description: record.description,
      createdAt: record.createdAt,
      isSynced: record.isSynced,
    );
  }

  Future<ActivityRecord?> getById(int id) async {
    final database = await _getDatabase();
    final rows = await database.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ActivityRecord.fromMap(rows.first);
  }

  Future<List<ActivityRecord>> getHistory({int? limit}) async {
    if (limit != null && limit < 1) {
      throw ArgumentError.value(limit, 'limit', 'Must be greater than zero.');
    }

    final database = await _getDatabase();
    final rows = await database.query(
      tableName,
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
    );
    return rows.map(ActivityRecord.fromMap).toList(growable: false);
  }

  Future<ActivityRecordStats> getStats() async {
    final database = await _getDatabase();
    final rows = await database.rawQuery(ActivityRecordSchema.selectStatsV1);
    final total = rows.single['total'] as int;
    final synced = rows.single['synced'] as int;
    return ActivityRecordStats(
      total: total,
      synced: synced,
      pending: total - synced,
    );
  }

  Future<Map<String, int>> getTypeCounts() async {
    final database = await _getDatabase();
    final rows = await database.rawQuery(
      ActivityRecordSchema.selectTypeCountsV1,
    );
    return {for (final row in rows) row['type'] as String: row['count'] as int};
  }

  Future<int> markSynced(int id) async {
    final database = await _getDatabase();
    return database.update(
      tableName,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final database = await _getDatabase();
    return database.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }
}
