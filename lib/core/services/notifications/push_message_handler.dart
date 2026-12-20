import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:noq_business/core/router/app_router.dart';
import 'package:noq_business/core/services/notifications/local_notification_service.dart';
import 'package:noq_business/core/services/notifications/notification_channels.dart';
import 'package:noq_business/core/services/notifications/notification_route_mapper.dart';
import 'package:noq_business/core/services/secure_storage_service.dart';
import 'package:noq_business/features/notifications/bloc/notifications_bloc.dart';
import 'package:noq_business/features/notifications/bloc/notifications_event.dart';
import 'package:noq_business/features/notifications/bloc/unread_badge_cubit.dart';
import 'package:noq_business/features/notifications/presentation/notification_navigation.dart';

typedef ShowLocalNotification = Future<void> Function({
  required int id,
  String? title,
  String? body,
  required String channelId,
  required Map<String, dynamic> payload,
});

/// Reacts to pushes in every app state.
///
/// - Foreground: Android draws nothing, so this draws it, updates the badge and refreshes the feed.
/// - Background tap / local notification tap: marks read and navigates.
/// - Cold start: the tap is queued ([setLaunchTap]) and replayed by [consumePendingTap] once the
///   session is restored and the first screen is up. Navigating earlier lands on the dashboard.
/// - Logged out: pushes are ignored; a tap is queued and replayed after login.
///
/// The badge and feed live in the widget tree, owned by `MyApp`, which hands them over with
/// [attach] once it creates them. Until then pushes are still drawn; only the bloc updates wait.
class PushMessageHandler {
  PushMessageHandler._({
    required this._isLoggedIn,
    required this._openRoute,
    required this._goToLogin,
    required this._showLocal,
  });

  static final PushMessageHandler _instance = PushMessageHandler._(
    isLoggedIn: _hasSession,
    openRoute: openAppRoute,
    goToLogin: () => AppRouter.router.go('/login'),
    showLocal: LocalNotificationService().show,
  );

  factory PushMessageHandler() => _instance;

  @visibleForTesting
  factory PushMessageHandler.test({
    required Future<bool> Function() isLoggedIn,
    required void Function(String route) openRoute,
    required void Function() goToLogin,
    required ShowLocalNotification showLocal,
  }) =>
      PushMessageHandler._(
        isLoggedIn: isLoggedIn,
        openRoute: openRoute,
        goToLogin: goToLogin,
        showLocal: showLocal,
      );

  static const _dedupeCapacity = 50;

  final Future<bool> Function() _isLoggedIn;
  final void Function(String route) _openRoute;
  final void Function() _goToLogin;
  final ShowLocalNotification _showLocal;

  /// Insertion-ordered (a Dart set literal is a LinkedHashSet), so the oldest id is first.
  final Set<String> _recentIds = <String>{};
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  UnreadBadgeCubit? _badge;
  NotificationsBloc? _feed;
  Map<String, dynamic>? _pendingTap;

  static Future<bool> _hasSession() async {
    final token = await SecureStorageService().getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Gives the handler the app's badge and feed. Called by `MyApp` when it creates them.
  void attach({required UnreadBadgeCubit badge, required NotificationsBloc feed}) {
    _badge = badge;
    _feed = feed;
  }

  void detach() {
    _badge = null;
    _feed = null;
  }

  /// Subscribes to FCM and local-notification taps. Safe to call more than once.
  void listen() {
    if (_subscriptions.isNotEmpty) return;
    _subscriptions
      ..add(FirebaseMessaging.onMessage.listen(
        (message) => handleForeground(
          title: message.notification?.title,
          body: message.notification?.body,
          channelId: message.notification?.android?.channelId,
          data: message.data,
        ),
      ))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen((message) => handleTap(message.data)))
      ..add(LocalNotificationService().onTap.listen(handleTap));
  }

  /// A push arrived while the app is open.
  Future<void> handleForeground({
    String? title,
    String? body,
    String? channelId,
    required Map<String, dynamic> data,
  }) async {
    try {
      // Never show anything to a logged-out user (it could be another account's).
      if (!await _isLoggedIn()) return;

      final notificationId = data['notification_id']?.toString();
      if (notificationId != null && !_remember(notificationId)) return; // duplicate delivery

      if (title != null || body != null) {
        await _showLocal(
          id: (notificationId ?? '$title$body').hashCode & 0x7fffffff,
          title: title,
          body: body,
          // The server's channel, so a channel the user muted stays muted.
          channelId: channelFor(channelId).id,
          payload: data,
        );
      }

      _badge?.setFromPushData(data);
      _feed?.add(const NotificationsPushReceived());
    } catch (e) {
      debugPrint('Foreground push skipped: $e');
    }
  }

  /// The tap that cold-started the app. Queued; replayed by [consumePendingTap].
  void setLaunchTap(Map<String, dynamic>? data) {
    if (data != null && data.isNotEmpty) _pendingTap = data;
  }

  /// A notification was tapped while the app was running.
  Future<void> handleTap(Map<String, dynamic> data) async {
    try {
      if (!await _isLoggedIn()) {
        // Replayed after login; dropped on logout.
        _pendingTap = data;
        _goToLogin();
        return;
      }

      final notificationId = data['notification_id']?.toString();
      if (notificationId != null && notificationId.isNotEmpty) {
        // Fire and forget: the bloc calls the server and updates the badge, never blocking navigation.
        _feed?.add(NotificationMarkReadRequested(notificationId));
      }

      _openRoute(
        mapNotificationRoute(
          route: data['route']?.toString(),
          entityType: data['entity_type']?.toString(),
          entityId: data['entity_id']?.toString(),
        ),
      );
    } catch (e) {
      debugPrint('Notification tap skipped: $e');
    }
  }

  /// Replays a queued tap, once. Call after the first logged-in screen is mounted.
  Future<void> consumePendingTap() async {
    final pending = _pendingTap;
    _pendingTap = null;
    if (pending != null) await handleTap(pending);
  }

  /// [consumePendingTap] after the next frame, so the router has mounted the screen just
  /// navigated to. Call right after sending a logged-in user to their first screen.
  void consumePendingTapAfterFrame() {
    if (_pendingTap == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => consumePendingTap());
  }

  @visibleForTesting
  bool get hasPendingTap => _pendingTap != null;

  /// Forgets everything about the signed-out account.
  void clearSession() {
    _pendingTap = null;
    _recentIds.clear();
  }

  /// Records [id]; false if it was already seen recently.
  bool _remember(String id) {
    if (!_recentIds.add(id)) return false;
    if (_recentIds.length > _dedupeCapacity) _recentIds.remove(_recentIds.first);
    return true;
  }
}
