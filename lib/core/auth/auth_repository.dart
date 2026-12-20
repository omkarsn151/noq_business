import 'package:noq_business/core/api/api_endpoints.dart';
import 'package:noq_business/core/api/dio_client.dart';

class AuthRepository {
  final DioClient _dioClient;

  AuthRepository({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  /// Revokes the session on the server. [fcmToken] is this phone's Firebase token: when sent,
  /// the server also stops push to this device. Omitted when the phone has no token.
  /// Success is 204 with an empty body, which is never parsed.
  Future<void> logout({required String refreshToken, String? fcmToken}) async {
    await _dioClient.post(
      ApiEndpoints.logout,
      data: {'refresh_token': refreshToken, 'fcm_token': ?fcmToken},
    );
  }
}
