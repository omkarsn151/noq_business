import 'package:flutter/foundation.dart';
import 'package:noq_business/core/auth/auth_repository.dart';
import 'package:noq_business/core/services/notifications/push_token_service.dart';
import 'package:noq_business/core/services/secure_storage_service.dart';

class AuthSession {
  AuthSession._();

  static VoidCallback? _onLoggedOut;
  static bool _loggingOut = false;

  // Covers up to three round trips: logout 401 → token refresh → retried logout.
  static const _serverLogoutTimeout = Duration(seconds: 10);

  static Future<void> Function() _logoutOnServer = _defaultLogoutOnServer;
  static Future<void> Function() _clearLocal = _defaultClearLocal;

  static void registerLogoutHandler(VoidCallback handler) {
    _onLoggedOut = handler;
  }

  /// Ends the session: tells the server (which also stops push to this phone), then clears
  /// the tokens and redirects. Used both when the user taps Logout and when [DioClient] gives
  /// up after a failed token refresh.
  ///
  /// The server call runs **before** the tokens are cleared, since it needs them. It is best
  /// effort and bounded by a timeout: logout always completes, even offline. A 401 means the
  /// session is already gone and is swallowed. If the access token is stale, [DioClient]
  /// refreshes it and retries with the rotated refresh token.
  ///
  /// A second call while a logout is running returns immediately rather than waiting, because
  /// [DioClient] may call this from inside the logout request itself (when that request 401s).
  static Future<void> logout() async {
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      await _bestEffort(_logoutOnServer, 'Server logout');
      await _clearLocal();
      _onLoggedOut?.call();
    } finally {
      _loggingOut = false;
    }
  }

  static Future<void> _bestEffort(Future<void> Function() step, String label) async {
    try {
      await step();
    } catch (e) {
      debugPrint('$label skipped: $e');
    }
  }

  static Future<void> _defaultLogoutOnServer() async {
    final refreshToken = await SecureStorageService().getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return;
    final fcmToken = await PushTokenService().currentToken();
    await AuthRepository()
        .logout(refreshToken: refreshToken, fcmToken: fcmToken)
        .timeout(_serverLogoutTimeout);
  }

  /// Tokens and the cached profile. The feed and badge are reset by the logout handler.
  static Future<void> _defaultClearLocal() async {
    await SecureStorageService().clearTokens();
  }

  @visibleForTesting
  static void overrideForTesting({
    Future<void> Function()? logoutOnServer,
    Future<void> Function()? clearLocal,
  }) {
    if (logoutOnServer != null) _logoutOnServer = logoutOnServer;
    if (clearLocal != null) _clearLocal = clearLocal;
  }

  @visibleForTesting
  static void resetForTesting() {
    _logoutOnServer = _defaultLogoutOnServer;
    _clearLocal = _defaultClearLocal;
    _onLoggedOut = null;
    _loggingOut = false;
  }
}
