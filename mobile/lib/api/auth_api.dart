import 'package:dio/dio.dart';

import '../auth/session.dart';
import 'api_client.dart';
import 'api_error.dart';

/// Sign-up, email verification, password reset, log-in, log-out and account
/// deletion. Every method throws an [ApiError] on failure.
class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Dio get _dio => _client.dio;

  /// Creates the account and emails its code. It doesn't log in.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _send(() async {
      await _dio.post<Object?>(
        '/api/v1/register',
        data: {'name': name, 'email': email, 'password': password},
      );
    });
  }

  /// Verifies the account with the code from the email. It doesn't log in.
  Future<void> verifyEmail({required String email, required String code}) {
    return _send(() async {
      await _dio.post<Object?>(
        '/api/v1/email/verify',
        data: {'email': email, 'code': code},
      );
    });
  }

  /// Emails a new code, which replaces the older one.
  Future<void> resendCode({required String email}) {
    return _send(() async {
      await _dio.post<Object?>('/api/v1/email/resend', data: {'email': email});
    });
  }

  /// Emails a code for a new password, which replaces the older one.
  Future<void> forgotPassword({required String email}) {
    return _send(() async {
      await _dio.post<Object?>(
        '/api/v1/password/forgot',
        data: {'email': email},
      );
    });
  }

  /// Checks the code from [forgotPassword]. It still works afterwards.
  Future<void> checkResetCode({required String email, required String code}) {
    return _send(() async {
      await _dio.post<Object?>(
        '/api/v1/password/check-code',
        data: {'email': email, 'code': code},
      );
    });
  }

  /// Changes the password and uses up the code. It doesn't log in.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) {
    return _send(() async {
      await _dio.post<Object?>(
        '/api/v1/password/reset',
        data: {'email': email, 'code': code, 'password': password},
      );
    });
  }

  Future<Session> login({
    required String email,
    required String password,
    required String deviceId,
  }) {
    return _send(() async {
      final response = await _dio.post<Object?>(
        '/api/v1/login',
        data: {'email': email, 'password': password, 'device_id': deviceId},
      );
      return Session.fromJson(response.data! as Map<String, Object?>);
    });
  }

  /// Ends [token] on the server.
  Future<void> logout(String token) {
    return _send(() async {
      await _dio.post<Object?>(
        '/api/v1/logout',
        options: ApiClient.withToken(token),
      );
    });
  }

  /// Deletes the account of the current token permanently.
  Future<void> deleteAccount({required String password}) {
    return _send(() async {
      await _dio.post<Object?>(
        '/api/v1/account/delete',
        data: {'password': password},
      );
    });
  }

  static Future<T> _send<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on Object catch (error) {
      throw ApiError.from(error);
    }
  }
}
