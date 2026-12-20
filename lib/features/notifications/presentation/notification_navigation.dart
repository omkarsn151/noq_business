import 'package:flutter/foundation.dart';
import 'package:noq_business/core/router/app_router.dart';
import 'package:noq_business/core/services/notifications/notification_route_mapper.dart';
import 'package:noq_business/features/notifications/data/notification_link_model.dart';

/// Screens a deep link must not stack on top of: back from the target would return here.
const _entryRoutes = {'/', '/splash', '/login', '/otp'};

/// Opens an app route produced by [mapNotificationRoute]. Needs no BuildContext, so push
/// taps can use it. Bottom-nav tabs are switched to; other screens are pushed so back works.
void openAppRoute(String route) {
  try {
    final router = AppRouter.router;
    if (isShellTabRoute(route)) {
      router.go(route);
      return;
    }

    final current = router.routerDelegate.currentConfiguration.uri.path;
    if (current == route) return; // already there (e.g. the list itself)

    if (_entryRoutes.contains(current)) {
      // Land on the dashboard first, so back from the target goes there, not to splash/login.
      router.go('/dashboard');
    }
    router.push(route);
  } catch (e) {
    debugPrint('Notification navigation failed: $e');
  }
}

/// Opens what a feed row points at.
void openNotificationLink(NotificationLinkModel? link) {
  openAppRoute(
    mapNotificationRoute(
      route: link?.route,
      entityType: link?.entityType,
      entityId: link?.entityId,
    ),
  );
}
