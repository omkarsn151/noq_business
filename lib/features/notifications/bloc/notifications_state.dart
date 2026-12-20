import 'package:equatable/equatable.dart';
import 'package:noq_business/features/notifications/data/notification_model.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<NotificationModel> items;

  /// The last page loaded.
  final int page;

  /// Whether another page exists after [page].
  final bool hasMore;

  /// True while the next page is being appended.
  final bool isLoadingMore;

  /// True while page 1 is reloaded with rows already on screen.
  final bool isRefreshing;

  /// The last error, for display. Empty when there is none.
  final String errorMessage;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.errorMessage = '',
  });

  /// Loaded successfully and there is nothing to show.
  bool get isEmpty => status == NotificationsStatus.success && items.isEmpty;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationModel>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, items, page, hasMore, isLoadingMore, isRefreshing, errorMessage];
}
