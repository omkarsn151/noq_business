import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:noq_business/core/services/secure_storage_service.dart';
import 'package:noq_business/features/notifications/repository/notifications_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Keeps the server told which FCM token reaches this install.
///
/// [registerCurrentDevice] is meant to be called often: after login, on every app start and
/// resume, and on token refresh. The server upserts, so repeats are free. Never cache a
/// "registered" flag — at login the token often isn't ready yet, and repetition is the fix.
class PushTokenService {
  PushTokenService._({
    required this._readAccessToken,
    required this._getFcmToken,
    required this._onTokenRefresh,
    required this._repository,
    required this._platform,
    required this._appVersion,
  });

  // getToken/onTokenRefresh are deprecated upstream in favour of FIDs (register/onRegistered),
  // with no removal date. The integration doc (§5.6) says to keep sending the registration
  // token with target_type "token"; moving to FIDs later only changes target_type to "fid".
  static final PushTokenService _instance = PushTokenService._(
    readAccessToken: () => SecureStorageService().getAccessToken(),
    // ignore: deprecated_member_use
    getFcmToken: () => FirebaseMessaging.instance.getToken(),
    // ignore: deprecated_member_use
    onTokenRefresh: () => FirebaseMessaging.instance.onTokenRefresh,
    repository: NotificationsRepository(),
    platform: () => Platform.isIOS ? 'ios' : 'android',
    appVersion: () async => (await PackageInfo.fromPlatform()).version,
  );

  factory PushTokenService() => _instance;

  @visibleForTesting
  factory PushTokenService.test({
    required Future<String?> Function() readAccessToken,
    required Future<String?> Function() getFcmToken,
    Stream<String> Function()? onTokenRefresh,
    required NotificationsRepository repository,
    String Function()? platform,
    Future<String?> Function()? appVersion,
  }) =>
      PushTokenService._(
        readAccessToken: readAccessToken,
        getFcmToken: getFcmToken,
        onTokenRefresh: onTokenRefresh ?? () => const Stream.empty(),
        repository: repository,
        platform: platform ?? () => 'android',
        appVersion: appVersion ?? () async => null,
      );

  static const _tokenTimeout = Duration(seconds: 5);

  final Future<String?> Function() _readAccessToken;
  final Future<String?> Function() _getFcmToken;
  final Stream<String> Function() _onTokenRefresh;
  final NotificationsRepository _repository;
  final String Function() _platform;
  final Future<String?> Function() _appVersion;

  StreamSubscription<String>? _refreshSubscription;

  /// Registers this install's token with the server. Quietly does nothing when logged out,
  /// when there is no token yet (permission refused, APNs pending) or when offline. Never throws.
  Future<void> registerCurrentDevice() async {
    try {
      final accessToken = await _readAccessToken();
      if (accessToken == null || accessToken.isEmpty) return;

      final token = await _getFcmToken();
      if (token == null || token.isEmpty) return;

      String? appVersion;
      try {
        appVersion = await _appVersion();
      } catch (_) {
        // Cosmetic field; never let it block registration.
      }

      await _repository.registerDevice(
        target: token,
        platform: _platform(),
        appVersion: appVersion,
      );
    } catch (e) {
      debugPrint('Push token registration skipped: $e');
    }
  }

  /// Re-registers whenever Firebase rotates the token. Safe to call more than once.
  void listenForTokenRefresh() {
    _refreshSubscription ??= _onTokenRefresh().listen(
      (_) => registerCurrentDevice(),
      onError: (Object e) => debugPrint('Token refresh stream error: $e'),
    );
  }

  /// This install's FCM token, sent with logout so the server stops push to this phone.
  /// Null when there is none (permission refused, not ready, offline). Bounded by a timeout
  /// so logout never hangs, and never throws.
  Future<String?> currentToken() async {
    try {
      final token = await _getFcmToken().timeout(_tokenTimeout);
      return token == null || token.isEmpty ? null : token;
    } catch (e) {
      debugPrint('FCM token unavailable: $e');
      return null;
    }
  }
}
