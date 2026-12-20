import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:noq_business/core/services/notifications/notification_channels.dart';

/// Draws notifications the app shows itself (foreground pushes) and reports taps on them.
///
/// Call [init] once at startup, before any notification can arrive. It creates the Android
/// channels, which is idempotent, so calling it on every launch is correct.
class LocalNotificationService {
  LocalNotificationService._internal();

  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;

  static const _icon = '@drawable/ic_notification';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final StreamController<Map<String, dynamic>> _tapController =
      StreamController<Map<String, dynamic>>.broadcast();

  bool _initialized = false;
  Map<String, dynamic>? _launchPayload;

  /// Payloads of local notifications the user taps while the app is running.
  Stream<Map<String, dynamic>> get onTap => _tapController.stream;

  Future<void> init() async {
    if (_initialized) return;

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        // Never prompt at startup; the app asks for permission at a sensible moment.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onResponse,
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      for (final channel in kNotificationChannels) {
        await android.createNotificationChannel(channel);
      }
    }

    // A tap on a local notification that cold-started the app.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchPayload = _decode(launch?.notificationResponse?.payload);
    }

    _initialized = true;
  }

  /// The payload of the local notification that launched the app, once; afterwards null.
  Map<String, dynamic>? takeLaunchPayload() {
    final payload = _launchPayload;
    _launchPayload = null;
    return payload;
  }

  /// Draws a notification on [channelId] (falls back to bookings). Never throws.
  Future<void> show({
    required int id,
    String? title,
    String? body,
    required String channelId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final channel = channelFor(channelId);
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: channel.importance,
            priority: channel.importance == Importance.high
                ? Priority.high
                : Priority.defaultPriority,
            icon: _icon,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: jsonEncode(payload),
      );
    } catch (e) {
      debugPrint('LocalNotificationService.show failed: $e');
    }
  }

  void _onResponse(NotificationResponse response) {
    final payload = _decode(response.payload);
    if (payload != null) _tapController.add(payload);
  }

  Map<String, dynamic>? _decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
