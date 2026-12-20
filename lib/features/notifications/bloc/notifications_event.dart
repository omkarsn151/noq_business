import 'package:equatable/equatable.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// The notification screen opened: loads page 1 (shimmer only when nothing is loaded yet).
class NotificationsRequested extends NotificationsEvent {
  const NotificationsRequested();
}

/// Pull to refresh or retry: reloads page 1 and replaces the list.
class NotificationsRefreshRequested extends NotificationsEvent {
  const NotificationsRefreshRequested();
}

/// Infinite scroll: appends the next page while there is one.
class NotificationsNextPageRequested extends NotificationsEvent {
  const NotificationsNextPageRequested();
}

/// The feed was viewed: marks everything read on the server, leaving the rows on screen as they are.
class NotificationsMarkAllReadRequested extends NotificationsEvent {
  const NotificationsMarkAllReadRequested();
}

/// A push arrived. Silently reloads page 1 if the feed is already loaded;
/// rows are never built from the push payload.
class NotificationsPushReceived extends NotificationsEvent {
  const NotificationsPushReceived();
}

/// Forget everything, e.g. on logout, so the next owner never sees this feed.
class NotificationsReset extends NotificationsEvent {
  const NotificationsReset();
}
