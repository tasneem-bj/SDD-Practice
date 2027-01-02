import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mobile/api/api_client.dart';
import 'package:mobile/auth/session_controller.dart';
import 'package:mobile/auth/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_adapter.dart';
import 'fake_storage.dart';

typedef Answer = Future<ResponseBody> Function(RequestOptions options);

const savedSession =
    '{"token":"1|saved","user":{"id":1,"name":"Saved Parent","email":"saved@example.com"}}';

/// The Laravel API and the phone's storage, in memory. By default, every
/// request works.
class FakeApi {
  FakeApi({bool loggedIn = false}) {
    SharedPreferences.setMockInitialValues({SessionStore.launchedKey: true});
    if (loggedIn) storage.values[SessionStore.sessionKey] = savedSession;
    _dio = fakeDio((options) {
      return switch (options.path.split('/').last) {
        'register' => register(options),
        'verify' => verify(options),
        'resend' => resend(options),
        'forgot' => forgot(options),
        'check-code' => checkCode(options),
        'reset' => reset(options),
        'login' => login(options),
        'logout' => logout(options),
        'delete' => deleteAccount(options),
        _ => throw StateError('Unexpected request: ${options.path}'),
      };
    });
  }

  final storage = FakeStorage();
  late final Dio _dio;
  late final client = ApiClient(_dio);

  Answer register = (_) async => jsonBody('{"user":{"id":2}}', 201);
  Answer verify = (_) async => jsonBody('', 204);
  Answer resend = (_) async => jsonBody('', 204);
  Answer forgot = (_) async => jsonBody('', 204);
  Answer checkCode = (_) async => jsonBody('', 204);
  Answer reset = (_) async => jsonBody('', 204);
  Answer login = (options) async {
    final email = (options.data as Map)['email'];
    return jsonBody(
      jsonEncode({
        'token': '2|new',
        'user': {'id': 2, 'name': 'Test Parent', 'email': email},
      }),
      200,
    );
  };
  Answer logout = (_) async => jsonBody('', 204);
  Answer deleteAccount = (_) async => jsonBody('', 204);

  List<RequestOptions> get requests =>
      (_dio.httpClientAdapter as FakeAdapter).requests;

  /// The last part of each request's path, in order.
  List<String> get calls => [for (final r in requests) r.path.split('/').last];

  List<Override> get overrides => [
    apiClientProvider.overrideWithValue(client),
    sessionStoreProvider.overrideWithValue(SessionStore(storage: storage)),
  ];
}

Future<ResponseBody> noConnection(RequestOptions options) async =>
    throw const SocketException('Connection refused');

Answer apiError(int status, String code, String message) =>
    (_) async =>
        jsonBody(jsonEncode({'code': code, 'message': message}), status);
