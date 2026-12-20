import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq_business/features/notifications/repository/notifications_repository.dart';

/// The unread number on the 🔔 bell. The server is always right: every source of a
/// fresh count (list meta, mark-read responses, pushes, `/unread-count`) feeds [set].
class UnreadBadgeCubit extends Cubit<int> {
  final NotificationsRepository _repository;

  UnreadBadgeCubit(this._repository) : super(0);

  /// Re-reads the count from the server. On failure the last value is kept.
  Future<void> refresh() async {
    try {
      set(await _repository.unreadCount());
    } catch (e) {
      debugPrint('Unread count refresh skipped: $e');
    }
  }

  void set(int count) {
    if (isClosed) return;
    emit(count < 0 ? 0 : count);
  }

  /// Reads `unread_count` from a push `data` map. FCM sends every value as a string.
  /// A missing or unparsable value leaves the count unchanged.
  void setFromPushData(Map<String, dynamic> data) {
    final count = int.tryParse(data['unread_count']?.toString() ?? '');
    if (count != null) set(count);
  }

  /// Called on logout so the next owner never sees this count.
  void reset() => set(0);
}
