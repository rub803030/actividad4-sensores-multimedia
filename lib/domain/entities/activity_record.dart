class ActivityRecord {
  final int? id;
  final String type;
  final String description;
  final DateTime createdAt;
  final bool isSynced;

  const ActivityRecord({
    this.id,
    required this.type,
    required this.description,
    required this.createdAt,
    this.isSynced = false,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'type': type,
      'description': description,
      'created_at': createdAt.toUtc().toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  factory ActivityRecord.fromMap(Map<String, Object?> map) {
    return ActivityRecord(
      id: map['id'] as int?,
      type: map['type'] as String,
      description: map['description'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      isSynced: map['is_synced'] == 1,
    );
  }
}
