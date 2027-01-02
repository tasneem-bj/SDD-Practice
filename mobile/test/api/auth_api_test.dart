import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/api/api_client.dart';
import 'package:mobile/api/api_error.dart';
import 'package:mobile/api/auth_api.dart';

import '../support/fake_adapter.dart';

const loginAnswer =
    '{"token":"1|new","user":{"id":7,"name":"Test Parent","email":"test@example.com"}}';
const unauthenticated = '{"code":"unauthenticated","message":"m"}';

void main() {
  late String body;
  late int status;
  late FakeAdapter adapter;
  late ApiClient client;
  late AuthApi api;
  late List<String> refused;

  setUp(() {
    body = '';
    status = 200;
    refused = [];
    final dio = fakeDio((_) async => jsonBody(body, status));
    adapter = dio.httpClientAdapter as FakeAdapter;
    client = ApiClient(dio)..onTokenRefused = refused.add;
    api = AuthApi(client);
  });

  String? sentToken() =>
      adapter.requests.single.headers['authorization'] as String?;

  test('register sends the account, without a token', () async {
    body = '{"user":{"id":7}}';
    status = 201;
    await api.register(
      name: 'Test Parent',
      email: 'test@example.com',
      password: 'test-password',
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.toString(), 'http://api.test/api/v1/register');
    expect(request.data, {
      'name': 'Test Parent',
      'email': 'test@example.com',
      'password': 'test-password',
    });
    expect(sentToken(), isNull);
  });

  test('verifyEmail and resendCode send the email, without a token', () async {
    status = 204;
    await api.verifyEmail(email: 'test@example.com', code: '012345');
    await api.resendCode(email: 'test@example.com');

    final [verify, resend] = adapter.requests;
    expect(verify.method, 'POST');
    expect(verify.uri.path, '/api/v1/email/verify');
    expect(verify.data, {'email': 'test@example.com', 'code': '012345'});
    expect(resend.method, 'POST');
    expect(resend.uri.path, '/api/v1/email/resend');
    expect(resend.data, {'email': 'test@example.com'});
    for (final request in adapter.requests) {
      expect(request.headers['authorization'], isNull);
    }
  });

  test('the three steps of a password reset, without a token', () async {
    status = 204;
    await api.forgotPassword(email: 'test@example.com');
    await api.checkResetCode(email: 'test@example.com', code: '012345');
    await api.resetPassword(
      email: 'test@example.com',
      code: '012345',
      password: ' new password ',
    );

    final [forgot, check, reset] = adapter.requests;
    expect(forgot.uri.path, '/api/v1/password/forgot');
    expect(forgot.data, {'email': 'test@example.com'});
    expect(check.uri.path, '/api/v1/password/check-code');
    expect(check.data, {'email': 'test@example.com', 'code': '012345'});
    expect(reset.uri.path, '/api/v1/password/reset');
    expect(reset.data, {
      'email': 'test@example.com',
      'code': '012345',
      'password': ' new password ',
    });
    for (final request in adapter.requests) {
      expect(request.method, 'POST');
      expect(request.headers['authorization'], isNull);
    }
  });

  test('login sends the device_id and returns the session', () async {
    body = loginAnswer;
    final session = await api.login(
      email: 'test@example.com',
      password: 'test-password',
      deviceId: 'device',
    );

    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/login');
    expect(request.data, {
      'email': 'test@example.com',
      'password': 'test-password',
      'device_id': 'device',
    });
    expect(sentToken(), isNull);
    expect(session.token, '1|new');
    expect(session.parent.id, 7);
  });

  test('a 200 that is not a log-in answer is an unknown error', () async {
    body = '{"token":null}';
    await expectLater(
      api.login(email: 'a', password: 'b', deviceId: 'c'),
      throwsA(isA<UnknownError>()),
    );
  });

  test('logout sends the token it is given', () async {
    status = 204;
    await api.logout('1|old');

    expect(adapter.requests.single.uri.path, '/api/v1/logout');
    expect(sentToken(), 'Bearer 1|old');
  });

  test('deleteAccount sends the password with the current token', () async {
    status = 204;
    client.token = '1|current';
    await api.deleteAccount(password: ' test password ');

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/api/v1/account/delete');
    expect(request.data, {'password': ' test password '});
    expect(sentToken(), 'Bearer 1|current');
  });

  test('every request carries the current token while logged in', () async {
    body = '{}';
    client.token = '1|current';
    await client.dio.get<Object?>('/api/v1/anything');

    expect(sentToken(), 'Bearer 1|current');
  });

  test('reports the token that the API refused', () async {
    body = unauthenticated;
    status = 401;
    await expectLater(api.logout('1|old'), throwsA(isA<ApiMessage>()));

    expect(refused, ['1|old']);
  });

  test('a wrong password does not report a token', () async {
    client.token = '1|current';
    body = '{"code":"invalid_credentials","message":"m"}';
    status = 401;
    await expectLater(
      api.login(email: 'a', password: 'b', deviceId: 'c'),
      throwsA(isA<ApiMessage>()),
    );

    expect(refused, isEmpty);
  });

  test('waits 15 seconds in release builds, and 30 in debug builds', () {
    expect(ApiClient.timeoutFor(debug: false), const Duration(seconds: 15));
    expect(ApiClient.timeoutFor(debug: true), const Duration(seconds: 30));
  });

  // Tests run in debug mode.
  test('the real client asks for JSON and uses the timeout', () {
    final options = ApiClient.create(baseUrl: 'http://api.test').dio.options;
    expect(options.baseUrl, 'http://api.test');
    expect(options.headers['Accept'], 'application/json');
    expect(options.connectTimeout, const Duration(seconds: 30));
    expect(options.receiveTimeout, const Duration(seconds: 30));
  });
}
