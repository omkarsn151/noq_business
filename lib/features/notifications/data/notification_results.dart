/// `PATCH …/{id}/read` result. [unreadCount] is the new badge number.
class MarkReadResult {
  final String id;
  final bool isRead;

  /// UTC. Does not move when the notification was already read.
  final DateTime? readAt;
  final int unreadCount;

  const MarkReadResult({
    required this.id,
    required this.isRead,
    required this.unreadCount,
    this.readAt,
  });

  /// Reads the envelope's `data`.
  factory MarkReadResult.fromJson(Map<String, dynamic> json) {
    final readAt = json['read_at'];
    return MarkReadResult(
      id: json['id']?.toString() ?? '',
      isRead: json['is_read'] != false,
      readAt: readAt is String ? DateTime.tryParse(readAt)?.toUtc() : null,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}

/// `POST …/read-all` result. `marked: 0` is a normal success (everything was already read).
class ReadAllResult {
  final int marked;
  final int unreadCount;

  const ReadAllResult({required this.marked, required this.unreadCount});

  /// Reads the envelope's `data`.
  factory ReadAllResult.fromJson(Map<String, dynamic> json) {
    return ReadAllResult(
      marked: (json['marked'] as num?)?.toInt() ?? 0,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}
