class ActivityRecordSchema {
  static const String tableName = 'activity_records';

  static const String createTableV1 = '''
    CREATE TABLE activity_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      type TEXT NOT NULL,
      description TEXT NOT NULL,
      created_at TEXT NOT NULL,
      is_synced INTEGER NOT NULL DEFAULT 0
        CHECK (is_synced IN (0, 1))
    )
  ''';

  static const String createIndexV1 = '''
    CREATE INDEX activity_records_created_at_idx
    ON activity_records (created_at DESC, id DESC)
  ''';

  static const String selectStatsV1 = '''
    SELECT
      COUNT(*) AS total,
      COALESCE(SUM(CASE WHEN is_synced = 1 THEN 1 ELSE 0 END), 0) AS synced
    FROM activity_records
  ''';

  static const String selectTypeCountsV1 = '''
    SELECT type, COUNT(*) AS count
    FROM activity_records
    GROUP BY type
    ORDER BY type COLLATE NOCASE
  ''';
}
