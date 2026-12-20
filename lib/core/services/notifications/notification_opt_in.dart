import 'package:flutter/material.dart';
import 'package:noq_business/core/common/app_alert_dialog.dart';
import 'package:noq_business/core/services/notifications/notification_permission.dart';
import 'package:noq_business/core/services/notifications/push_token_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _softPromptShownKey = 'notif_soft_prompt_shown';

/// Asks the OS for permission and, if a token is now available, registers this device.
/// Refusal is a normal outcome and is not reported.
Future<void> enableNotifications() async {
  await requestNotificationPermission();
  await PushTokenService().registerCurrentDevice();
}

/// Right after OTP login, explain why notifications matter to a shop owner and ask once per
/// install. Skips the dialog when permission is already granted (e.g. Android below 13).
///
/// Never throws, so the caller can safely await it before navigating.
Future<void> maybeAskAfterLogin(BuildContext context) async {
  try {
    if (await isNotificationPermissionGranted()) {
      await PushTokenService().registerCurrentDevice();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    // This flag records that the owner was *asked*, not that the device is registered.
    if (prefs.getBool(_softPromptShownKey) ?? false) {
      await PushTokenService().registerCurrentDevice();
      return;
    }
    await prefs.setBool(_softPromptShownKey, true);

    if (!context.mounted) return;
    final wantsNotifications = await AppAlertDialog.show(
      context,
      icon: Icons.notifications_active_rounded,
      title: 'Stay updated',
      message:
          "Get alerted instantly about new booking requests and your shop's verification status.",
      primaryLabel: 'Allow',
      secondaryLabel: 'Not now',
    );

    if (wantsNotifications) {
      await enableNotifications();
    } else {
      await PushTokenService().registerCurrentDevice();
    }
  } catch (e) {
    debugPrint('Notification opt-in skipped: $e');
  }
}
