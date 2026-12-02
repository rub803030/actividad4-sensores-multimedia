import '../../domain/repositories/activity_record_repository.dart';

abstract interface class PendingActivityNotifier {
  Future<void> showPendingActivities(int count);
}

class PendingActivityReminder {
  const PendingActivityReminder({
    required this._repository,
    required this._notifier,
  });

  final ActivityRecordRepository _repository;
  final PendingActivityNotifier _notifier;

  Future<int> checkAndNotify() async {
    final pending = (await _repository.getStats()).pending;
    if (pending > 0) {
      await _notifier.showPendingActivities(pending);
    }
    return pending;
  }
}
