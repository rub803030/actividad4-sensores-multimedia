import 'package:sqflite/sqflite.dart';

import '../../domain/entities/activity_record.dart';
import '../../domain/entities/activity_record_stats.dart';

class ActivityRecordDao {
  ActivityRecordDao(this._database);

  static const String tableName = 'activity_records';

  final Future<Database> _database;

  Future<ActivityRecord> insert(ActivityRecord record) async {
    final database = await _database;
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
    final database = await _database;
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

    final database = await _database;
    final rows = await database.query(
      tableName,
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
    );
    return rows.map(ActivityRecord.fromMap).toList(growable: false);
  }

  Future<ActivityRecordStats> getStats() async {
    final database = await _database;
    final rows = await database.rawQuery('''
      SELECT
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN is_synced = 1 THEN 1 ELSE 0 END), 0) AS synced
      FROM activity_records
    ''');
    final total = rows.single['total'] as int;
    final synced = rows.single['synced'] as int;
    return ActivityRecordStats(
      total: total,
      synced: synced,
      pending: total - synced,
    );
  }

  Future<int> markSynced(int id) async {
    final database = await _database;
    return database.update(
      tableName,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final database = await _database;
    return database.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }
}
