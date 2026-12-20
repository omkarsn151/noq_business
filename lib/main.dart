import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:noq_business/app.dart';
import 'package:noq_business/core/services/notifications/local_notification_service.dart';
import 'package:noq_business/core/services/notifications/push_message_handler.dart';
import 'package:noq_business/core/services/notifications/push_token_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // On Android the config comes from google-services.json via the Gradle plugin.
  // Notifications are optional: if Firebase fails, the app must still start.
  try {
    await Firebase.initializeApp();
  } catch (e, st) {
    debugPrint('Firebase init failed: $e\n$st');
  }

  // Creates the Android notification channels. Must run before any notification arrives.
  try {
    await LocalNotificationService().init();
  } catch (e, st) {
    debugPrint('Local notifications init failed: $e\n$st');
  }

  // Re-register whenever Firebase rotates the token (reinstall, restore, cache clear).
  try {
    PushTokenService().listenForTokenRefresh();
  } catch (e) {
    debugPrint('Token refresh listener failed: $e');
  }

  // A tap that cold-started the app is read now (getInitialMessage answers only once)
  // and replayed after the session is restored and the first screen is up.
  try {
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    PushMessageHandler().setLaunchTap(
      initial?.data ?? LocalNotificationService().takeLaunchPayload(),
    );
  } catch (e) {
    debugPrint('Launch notification read failed: $e');
  }

  // Foreground pushes, background taps and local-notification taps.
  // No onBackgroundMessage: the server always sends a notification block, so the
  // system draws background/killed notifications itself.
  try {
    PushMessageHandler().listen();
  } catch (e) {
    debugPrint('Push listeners failed: $e');
  }

  // The logout handler is registered in MyApp, which also resets the notification state.
  runApp(const MyApp());
}
