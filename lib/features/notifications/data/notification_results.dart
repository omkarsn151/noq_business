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
