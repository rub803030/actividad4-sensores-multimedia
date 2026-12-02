import 'dart:io';

import 'package:actividad_sensores_multimedia/data/dao/activity_record_dao.dart';
import 'package:actividad_sensores_multimedia/data/database/app_database.dart';
import 'package:actividad_sensores_multimedia/data/repositories/activity_record_repository_impl.dart';
import 'package:actividad_sensores_multimedia/domain/entities/activity_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase appDatabase;
  late ActivityRecordRepositoryImpl repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'activity_repository_',
    );
    appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: join(tempDirectory.path, 'test.db'),
    );
    repository = ActivityRecordRepositoryImpl(
      ActivityRecordDao(() => appDatabase.database),
    );
  });

  tearDown(() async {
    await appDatabase.close();
    await tempDirectory.delete(recursive: true);
  });

  test('new records are stored locally as pending', () async {
    final record = await repository.add(
      ActivityRecord(
        type: 'route',
        description: 'Trip saved offline',
        createdAt: DateTime.utc(2026, 12, 2),
        isSynced: true,
      ),
    );

    expect(record.id, isNotNull);
    expect(record.isSynced, isFalse);
    expect((await repository.getStats()).pending, 1);
    expect(await repository.getTypeCounts(), {'route': 1});
  });
}
