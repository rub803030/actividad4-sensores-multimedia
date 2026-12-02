import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'activity_record_schema.dart';

class AppDatabase {
  AppDatabase({DatabaseFactory? factory, String? path})
    : _factory = factory ?? databaseFactory,
      _databasePath = path;

  static const int schemaVersion = 1;
  static const String databaseName = 'ecotrack_activity.db';

  final DatabaseFactory _factory;
  final String? _databasePath;
  Future<Database>? _databaseFuture;

  Future<Database> get database {
    final existingDatabase = _databaseFuture;
    if (existingDatabase != null) {
      return _resolveDatabase(existingDatabase);
    }

    final openingDatabase = _openDatabase();
    _databaseFuture = openingDatabase;
    return _resolveDatabase(openingDatabase);
  }

  Future<Database> _resolveDatabase(Future<Database> openingDatabase) async {
    try {
      return await openingDatabase;
    } catch (_) {
      if (identical(_databaseFuture, openingDatabase)) {
        _databaseFuture = null;
      }
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    final databasePath =
        _databasePath ?? join(await _factory.getDatabasesPath(), databaseName);

    return _factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      ),
    );
  }

  Future<void> _createSchema(Database database, int version) async {
    await _createVersionOne(database);
  }

  Future<void> _upgradeSchema(
    Database database,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 1 && newVersion >= 1) {
      await _createVersionOne(database);
    }

    if (newVersion > schemaVersion) {
      throw StateError(
        'No database migration is defined for version $newVersion.',
      );
    }
  }

  Future<void> _createVersionOne(Database database) async {
    await database.execute(ActivityRecordSchema.createTableV1);
    await database.execute(ActivityRecordSchema.createIndexV1);
  }

  Future<void> close() async {
    final databaseFuture = _databaseFuture;
    _databaseFuture = null;
    if (databaseFuture != null) {
      await (await databaseFuture).close();
    }
  }
}
