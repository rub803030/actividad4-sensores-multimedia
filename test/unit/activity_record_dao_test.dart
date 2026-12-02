import 'dart:io';

import 'package:actividad_sensores_multimedia/data/dao/activity_record_dao.dart';
import 'package:actividad_sensores_multimedia/data/database/app_database.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase appDatabase;
  late ActivityRecordDao dao;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('activity_records_');
    appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: join(tempDirectory.path, 'test.db'),
    );
    dao = ActivityRecordDao(() => appDatabase.database);
  });

  tearDown(() async {
    await appDatabase.close();
    await tempDirectory.delete(recursive: true);
  });

  test('inserts and reads an activity record', () async {
    final inserted = await dao.insert(_record('Sensor', 'Shake detected'));

    final stored = await dao.getById(inserted.id!);

    expect(stored?.type, 'Sensor');
    expect(stored?.description, 'Shake detected');
    expect(stored?.isSynced, isFalse);
  });

  test('reports total, synced, and pending counts', () async {
    final emptyStats = await dao.getStats();
    expect(emptyStats.total, 0);
    expect(emptyStats.synced, 0);
    expect(emptyStats.pending, 0);

    final pending = await dao.insert(_record('Route', 'Walk started'));
    final synced = await dao.insert(_record('Sensor', 'Stable reading'));
    await dao.markSynced(synced.id!);

    final stats = await dao.getStats();

    expect(stats.total, 2);
    expect(stats.synced, 1);
    expect(stats.pending, 1);
    expect(await dao.markSynced(pending.id!), 1);
  });

  test('counts records by type across the full local history', () async {
    expect(await dao.getTypeCounts(), isEmpty);

    await dao.insert(_record('Eco', 'First local activity'));
    await dao.insert(_record('Eco', 'Second local activity'));
    await dao.insert(_record('Sensor', 'Shake detected'));

    expect(await dao.getTypeCounts(), {'Eco': 2, 'Sensor': 1});
  });

  test('stores SQL-looking text as data without executing it', () async {
    const description = "trip'); DROP TABLE activity_records; --";
    final inserted = await dao.insert(_record('note', description));

    expect((await dao.getById(inserted.id!))?.description, description);
    expect((await dao.getStats()).total, 1);
  });

  test('records survive closing and reopening the database', () async {
    final inserted = await dao.insert(_record('Eco', 'Record retained'));
    await appDatabase.close();

    appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: join(tempDirectory.path, 'test.db'),
    );
    dao = ActivityRecordDao(() => appDatabase.database);

    final restored = await dao.getById(inserted.id!);
    expect(restored?.description, 'Record retained');
  });
}

ActivityRecord _record(String type, String description) {
  return ActivityRecord(
    type: type,
    description: description,
    createdAt: DateTime.utc(2026, 12, 2),
  );
}
