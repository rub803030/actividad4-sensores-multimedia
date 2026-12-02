import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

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
    return _databaseFuture ??= _openDatabase();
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
    await database.execute('''
      CREATE TABLE activity_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        description TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_synced INTEGER NOT NULL DEFAULT 0
          CHECK (is_synced IN (0, 1))
      )
    ''');
    await database.execute('''
      CREATE INDEX activity_records_created_at_idx
      ON activity_records (created_at DESC, id DESC)
    ''');
  }

  Future<void> close() async {
    final databaseFuture = _databaseFuture;
    _databaseFuture = null;
    if (databaseFuture != null) {
      await (await databaseFuture).close();
    }
  }
}
