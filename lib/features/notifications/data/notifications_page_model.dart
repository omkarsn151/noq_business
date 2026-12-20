import 'package:noq_business/core/models/pagination_model.dart';
import 'package:noq_business/features/notifications/data/notification_model.dart';

/// One page of the feed plus the unread total for this app (across all pages).
class NotificationsPageModel {
  final List<NotificationModel> items;
  final PaginationModel pagination;
  final int unreadCount;

  const NotificationsPageModel({
    required this.items,
    required this.pagination,
    required this.unreadCount,
  });

  /// Reads the whole envelope: `{ data: [...], meta: { pagination, unread_count } }`.
  /// An empty `data` is a normal page with no items.
  factory NotificationsPageModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List? ?? const [];
    final meta = json['meta'] as Map<String, dynamic>?;

    return NotificationsPageModel(
      items: data
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList(),
      pagination: PaginationModel.fromJson(meta?['pagination'] as Map<String, dynamic>?),
      unreadCount: (meta?['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}
