import 'package:noq_business/core/api/api_endpoints.dart';
import 'package:noq_business/core/api/dio_client.dart';
import 'package:noq_business/features/notifications/data/notification_results.dart';
import 'package:noq_business/features/notifications/data/notifications_page_model.dart';

class NotificationsRepository {
  static const int defaultPageSize = 20;

  /// The server rejects larger pages with 422.
  static const int maxPageSize = 100;

  final DioClient _dioClient;

  NotificationsRepository({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  //====================Feed====================

  /// One page of the feed, newest first. Empty and past-the-end pages are a normal
  /// result with no items, never an error.
  Future<NotificationsPageModel> fetch({
    int page = 1,
    int pageSize = defaultPageSize,
  }) async {
    final response = await _dioClient.get(
      ApiEndpoints.notifications,
      queryParameters: {
        'page': page < 1 ? 1 : page,
        'page_size': pageSize.clamp(1, maxPageSize),
      },
    );
    // Keeps the whole envelope: pagination and unread_count live on `meta`.
    return NotificationsPageModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// The unread total for this app, for the bell.
  Future<int> unreadCount() async {
    final response = await _dioClient.get(ApiEndpoints.notificationsUnreadCount);
    final data = response.data['data'] as Map<String, dynamic>? ?? const {};
    return (data['unread_count'] as num?)?.toInt() ?? 0;
  }

  /// Marks one notification read. Idempotent. An id outside this feed throws an
  /// `ApiException` with code `NOTIFICATION_NOT_FOUND`.
  Future<MarkReadResult> markRead(String id) async {
    final response = await _dioClient.patch(ApiEndpoints.notificationRead(id));
    return MarkReadResult.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  /// Marks every notification in this app's feed read. `marked: 0` is a normal success.
  Future<ReadAllResult> markAllRead() async {
    final response = await _dioClient.post(ApiEndpoints.notificationsReadAll);
    return ReadAllResult.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  //====================Devices====================

  /// Registers this install for push. An upsert: repeating it is expected and free.
  /// The server answers 201 for both first registration and repeats — not a "new device" signal.
  Future<void> registerDevice({
    required String target,
    String targetType = 'token',
    required String platform,
    String? appVersion,
  }) async {
    await _dioClient.post(
      ApiEndpoints.notificationDevices,
      data: {
        'target': target,
        'target_type': targetType,
        'platform': platform,
        'app_version': ?appVersion,
      },
    );
  }
}
