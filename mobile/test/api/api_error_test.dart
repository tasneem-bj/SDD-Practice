import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/api/api_error.dart';

import '../support/fake_adapter.dart';

void main() {
  Future<ApiError> errorOf(
    Future<ResponseBody> Function(RequestOptions options) handler,
  ) async {
    try {
      await fakeDio(handler).post<Object?>('/test');
    } on Object catch (error) {
      return ApiError.from(error);
    }
    throw StateError('The request worked.');
  }

  Future<ApiError> errorFor(String body, int status) {
    return errorOf((_) async => jsonBody(body, status));
  }

  test('422 gives the first message for each field', () async {
    final error = await errorFor(
      '{"message":"m","errors":{"email":["e1","e2"],"password":["p"]}}',
      422,
    );
    expect((error as FieldErrors).messages, {'email': 'e1', 'password': 'p'});
  });

  for (final (status, code) in [
    (401, 'invalid_credentials'),
    (429, 'too_many_attempts'),
    (403, 'added_later'),
  ]) {
    test('$status $code gives the message of the API', () async {
      final error = await errorFor('{"code":"$code","message":"m"}', status);
      expect((error as ApiMessage).code, code);
      expect(error.message, 'm');
    });
  }

  test('no connection', () async {
    final error = await errorOf(
      (_) async => throw const SocketException('Connection refused'),
    );
    expect(error, isA<NoConnection>());
  });

  test('no answer in time is no connection', () async {
    for (final timeout in [
      DioException.connectionTimeout,
      DioException.receiveTimeout,
    ]) {
      final error = await errorOf(
        (options) async => throw timeout(
          timeout: const Duration(seconds: 15),
          requestOptions: options,
        ),
      );
      expect(error, isA<NoConnection>());
    }
  });

  for (final (name, body, status) in [
    ('500 without a code', '{"message":"Server Error"}', 500),
    ('a body that is not JSON', '<html>Bad gateway</html>', 502),
    ('422 without errors', '{"message":"m"}', 422),
    ('422 with broken errors', '{"errors":{"email":"text"}}', 422),
    ('an empty body', '', 500),
  ]) {
    test('$name is unknown', () async {
      expect(await errorFor(body, status), isA<UnknownError>());
    });
  }

  test('anything else thrown is unknown', () {
    expect(ApiError.from(TypeError()), isA<UnknownError>());
  });
}
