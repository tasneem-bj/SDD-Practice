import 'dart:io';

import 'package:dio/dio.dart';

import '../config/api_config.dart';

/// The one client for the Laravel API. It adds the parent's token to every
/// request.
///
/// Don't add a request logger: it would print passwords and tokens.
class ApiClient {
  ApiClient(this.dio) {
    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _addToken, onError: _checkToken),
    );
  }

  /// A client for [baseUrl], or for [ApiConfig.baseUrl] when it isn't given.
  factory ApiClient.create({String? baseUrl}) {
    return ApiClient(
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

  final Dio dio;

  /// The current log-in's token, or null when logged out.
  String? token;

  /// Called with the token that the API refused. It can be an older one, when
  /// the answer comes late.
  void Function(String token)? onTokenRefused;

  static const _authorization = HttpHeaders.authorizationHeader;
  static const _bearer = 'Bearer ';

  /// For a request with a token other than the current one.
  static Options withToken(String token) {
    return Options(headers: {_authorization: '$_bearer$token'});
  }

  void _addToken(RequestOptions options, RequestInterceptorHandler handler) {
    final current = token;
    if (current != null && !options.headers.containsKey(_authorization)) {
      options.headers[_authorization] = '$_bearer$current';
    }
    handler.next(options);
  }

  void _checkToken(DioException error, ErrorInterceptorHandler handler) {
    final body = error.response?.data;
    final sent = error.requestOptions.headers[_authorization];
    if (error.response?.statusCode == 401 &&
        body is Map &&
        body['code'] == 'unauthenticated' &&
        sent is String) {
      onTokenRefused?.call(sent.substring(_bearer.length));
    }
    handler.next(error);
  }
}
