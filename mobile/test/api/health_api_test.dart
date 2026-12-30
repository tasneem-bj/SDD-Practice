import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/api/health_api.dart';

import '../support/fake_adapter.dart';

void main() {
  Future<HealthStatus> checkWith(
    Future<ResponseBody> Function(RequestOptions options) handler,
  ) {
    return HealthApi(fakeDio(handler)).check();
  }

  test('calls GET /api/v1/health', () async {
    final dio = fakeDio(
      (_) async => jsonBody('{"status":"ok","database":"ok"}', 200),
    );
    await HealthApi(dio).check();

    final request = (dio.httpClientAdapter as FakeAdapter).requests.single;
    expect(request.method, 'GET');
    expect(request.uri.toString(), 'http://api.test/api/v1/health');
  });

  test('200 with ok is connected', () async {
    final status = await checkWith(
      (_) async => jsonBody('{"status":"ok","database":"ok"}', 200),
    );
    expect(status, HealthStatus.connected);
  });

  test('503 is database unavailable', () async {
    final status = await checkWith(
      (_) async => jsonBody('{"status":"error","database":"error"}', 503),
    );
    expect(status, HealthStatus.databaseUnavailable);
  });

  test('another status is unreachable', () async {
    final status = await checkWith(
      (_) async => jsonBody('{"message":"Server Error"}', 500),
    );
    expect(status, HealthStatus.unreachable);
  });

  test('an invalid body is unreachable', () async {
    final status = await checkWith(
      (_) async => jsonBody('<html>not json</html>', 200),
    );
    expect(status, HealthStatus.unreachable);
  });

  test('a 200 without ok is unreachable', () async {
    final status = await checkWith(
      (_) async => jsonBody('{"status":"error","database":"ok"}', 200),
    );
    expect(status, HealthStatus.unreachable);
  });

  test('a network error is unreachable', () async {
    final status = await checkWith(
      (_) async => throw const SocketException('Connection refused'),
    );
    expect(status, HealthStatus.unreachable);
  });

  test('a timeout is unreachable', () async {
    final status = await checkWith(
      (options) async => throw DioException.connectionTimeout(
        timeout: HealthApi.timeout,
        requestOptions: options,
      ),
    );
    expect(status, HealthStatus.unreachable);
  });

  test('the real client times out after 15 seconds', () {
    final options = HealthApi.create(baseUrl: 'http://api.test').dio.options;
    expect(options.connectTimeout, const Duration(seconds: 15));
    expect(options.receiveTimeout, const Duration(seconds: 15));
    expect(options.baseUrl, 'http://api.test');
  });
}
