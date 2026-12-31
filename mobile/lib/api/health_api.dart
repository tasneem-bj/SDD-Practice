import 'package:dio/dio.dart';

import '../config/api_config.dart';

/// The result of `GET /api/v1/health`.
enum HealthStatus {
  /// 200: the API runs and the database answers.
  connected,

  /// 503: the API runs, but the database doesn't answer.
  databaseUnavailable,

  /// No answer in time, a network error, or any other answer.
  unreachable,
}

class HealthApi {
  HealthApi(this._dio);

  /// A client for [baseUrl], or for [ApiConfig.baseUrl] when it isn't given.
  factory HealthApi.create({String? baseUrl}) {
    return HealthApi(
      Dio(
        BaseOptions(
          baseUrl: baseUrl ?? ApiConfig.baseUrl,
          connectTimeout: timeout,
          receiveTimeout: timeout,
          responseType: ResponseType.json,
          headers: {'Accept': 'application/json'},
        ),
      ),
    );
  }

  /// Opening the connection to Supabase alone can take several seconds.
  static const Duration timeout = Duration(seconds: 15);
  static const String path = '/api/v1/health';

  final Dio _dio;

  Dio get dio => _dio;

  Future<HealthStatus> check() async {
    try {
      final response = await _dio.get<Object?>(path);
      final body = response.data;
      if (response.statusCode == 200 &&
          body is Map &&
          body['status'] == 'ok' &&
          body['database'] == 'ok') {
        return HealthStatus.connected;
      }
      return HealthStatus.unreachable;
    } on DioException catch (e) {
      // Dio throws for any status outside 2xx, so a 503 arrives here.
      if (e.response?.statusCode == 503) {
        return HealthStatus.databaseUnavailable;
      }
      return HealthStatus.unreachable;
    }
  }
}
