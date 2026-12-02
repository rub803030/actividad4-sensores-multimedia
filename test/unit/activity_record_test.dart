import 'package:actividad_sensores_multimedia/domain/entities/activity_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes timestamps as UTC and restores all fields', () {
    final record = ActivityRecord(
      id: 7,
      type: 'sensor',
      description: 'Shake detected',
      createdAt: DateTime.parse('2026-12-02T10:00:00-06:00'),
      isSynced: true,
    );

    final restored = ActivityRecord.fromMap(record.toMap());

    expect(restored.id, 7);
    expect(restored.type, 'sensor');
    expect(restored.description, 'Shake detected');
    expect(restored.createdAt.isUtc, isTrue);
    expect(restored.createdAt, record.createdAt.toUtc());
    expect(restored.isSynced, isTrue);
  });
}
