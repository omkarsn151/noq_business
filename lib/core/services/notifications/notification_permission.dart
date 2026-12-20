import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Asks the OS for notification permission. A refusal is a normal state, not an error:
/// the in-app feed still works. Do not call this on first launch.
Future<bool> requestNotificationPermission() async {
  try {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return _isGranted(settings.authorizationStatus);
  } catch (e) {
    debugPrint('requestNotificationPermission failed: $e');
    return false;
  }
}

/// Whether notifications are currently allowed, without prompting the user.
Future<bool> isNotificationPermissionGranted() async {
  try {
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return _isGranted(settings.authorizationStatus);
  } catch (e) {
    debugPrint('isNotificationPermissionGranted failed: $e');
    return false;
  }
}

bool _isGranted(AuthorizationStatus status) =>
    status == AuthorizationStatus.authorized ||
    status == AuthorizationStatus.provisional;
