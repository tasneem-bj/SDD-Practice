import 'package:dio/dio.dart';

import '../auth/session.dart';
import 'api_client.dart';
import 'api_error.dart';

/// Sign-up, log-in and log-out. Every method throws an [ApiError] on failure.
class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Dio get _dio => _client.dio;

  /// Creates the account. It doesn't log in.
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

  static Future<T> _send<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on Object catch (error) {
      throw ApiError.from(error);
    }
  }
}
