import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/api/api_client.dart';
import 'package:mobile/api/api_error.dart';
import 'package:mobile/auth/session_controller.dart';
import 'package:mobile/auth/session_store.dart';

import '../support/fake_adapter.dart';
import '../support/fake_api.dart';

void main() {
  late FakeApi api;
  late ProviderContainer container;

  Future<SessionController> start({bool loggedIn = false}) async {
    api = FakeApi(loggedIn: loggedIn);
    container = ProviderContainer.test(overrides: api.overrides);
    expect(container.read(sessionProvider), isA<SessionLoading>());
    await pumpEventQueue();
    return container.read(sessionProvider.notifier);
  }

  SessionState state() => container.read(sessionProvider);
  bool sessionSaved() =>
      api.storage.values.containsKey(SessionStore.sessionKey);

  test('starts logged out with nothing saved', () async {
    await start();
    expect(state(), isA<LoggedOut>());
    expect(api.client.token, isNull);
  });

  test('starts logged in with a saved session', () async {
    await start(loggedIn: true);
    expect((state() as LoggedIn).parent.name, 'Saved Parent');
    expect(api.client.token, '1|saved');
    expect(api.requests, isEmpty);
  });

  group('log-in', () {
    test('saves the session and uses its token', () async {
      final controller = await start();
      await controller.logIn(email: 'test@example.com', password: 'secret-pw');

      expect((state() as LoggedIn).parent.email, 'test@example.com');
      expect(api.client.token, '2|new');
      expect(sessionSaved(), isTrue);
      expect(api.storage.values.values.join(), isNot(contains('secret-pw')));
      expect(
        (api.requests.single.data as Map)['device_id'],
        api.storage.values[SessionStore.deviceIdKey],
      );
    });

    test('a refusal leaves the app logged out', () async {
      final controller = await start();
      api.login = apiError(401, 'invalid_credentials', 'm');

      await expectLater(
        controller.logIn(email: 'a@b.co', password: 'x'),
        throwsA(isA<ApiMessage>()),
      );
      expect(state(), isA<LoggedOut>());
      expect(sessionSaved(), isFalse);
    });

    test('storage that cannot be written is an unknown error', () async {
      final controller = await start();
      api.storage.failWrites = true;

      await expectLater(
        controller.logIn(email: 'a@b.co', password: 'x'),
        throwsA(isA<UnknownError>()),
      );
      expect(state(), isA<LoggedOut>());
    });
  });

  group('sign-up', () {
    Future<void> signUp(SessionController controller) => controller.signUp(
      name: 'Test Parent',
      email: 'test@example.com',
      password: 'test-password',
    );

    test('only registers', () async {
      final controller = await start();
      await signUp(controller);

      expect(api.calls, ['register']);
      expect(state(), isA<LoggedOut>());
    });

    test('a refusal reaches the screen', () async {
      final controller = await start();
      api.register = (_) async =>
          jsonBody('{"message":"m","errors":{"email":["taken"]}}', 422);

      await expectLater(signUp(controller), throwsA(isA<FieldErrors>()));
    });
  });

  group('email verification', () {
    Future<void> verify(SessionController controller) => controller.verifyEmail(
      email: 'test@example.com',
      password: 'test-password',
      code: '123456',
    );

    test('checks the code, then logs in with the password', () async {
      final controller = await start();
      await verify(controller);

      expect(api.calls, ['verify', 'login']);
      expect((api.requests.last.data as Map)['password'], 'test-password');
      expect(state(), isA<LoggedIn>());
      final saved = api.storage.values.values.join();
      expect(saved, isNot(contains('test-password')));
      expect(saved, isNot(contains('123456')));
    });

    test('a wrong code does not try to log in', () async {
      final controller = await start();
      api.verify = apiError(400, 'invalid_code', 'm');

      await expectLater(verify(controller), throwsA(isA<ApiMessage>()));
      expect(api.calls, ['verify']);
      expect(state(), isA<LoggedOut>());
    });

    test('tells when only the log-in failed', () async {
      final controller = await start();
      api.login = noConnection;

      await expectLater(
        verify(controller),
        throwsA(isA<LogInAfterVerificationFailed>()),
      );
      expect(state(), isA<LoggedOut>());
    });
  });

  group('log-out', () {
    test('clears the phone before the server answers', () async {
      final controller = await start(loggedIn: true);
      final answer = Completer<ResponseBody>();
      api.logout = (_) => answer.future;

      final done = controller.logOut();
      await pumpEventQueue();
      expect(state(), isA<LoggedOut>());
      expect(sessionSaved(), isFalse);
      expect(api.client.token, isNull);
      expect(api.requests.single.headers['authorization'], 'Bearer 1|saved');

      answer.complete(jsonBody('', 204));
      await done;
    });

    test('works without a connection', () async {
      final controller = await start(loggedIn: true);
      api.logout = noConnection;
      await controller.logOut();

      expect(state(), isA<LoggedOut>());
      expect(sessionSaved(), isFalse);
    });

    test('twice sends one request', () async {
      final controller = await start(loggedIn: true);
      await Future.wait([controller.logOut(), controller.logOut()]);

      expect(api.calls, ['logout']);
    });

    test('works when the phone cannot delete the session', () async {
      final controller = await start(loggedIn: true);
      api.storage.failDeletes = true;
      await controller.logOut();

      expect(state(), isA<LoggedOut>());
      expect(api.client.token, isNull);
    });
  });

  group('account deletion', () {
    test(
      'logs out once the server confirms, and keeps the device_id',
      () async {
        final controller = await start(loggedIn: true);
        api.storage.values[SessionStore.deviceIdKey] = 'device';
        final answer = Completer<ResponseBody>();
        api.deleteAccount = (_) => answer.future;

        final done = controller.deleteAccount(password: 'test-password');
        await pumpEventQueue();
        expect(state(), isA<LoggedIn>());
        expect(sessionSaved(), isTrue);

        answer.complete(jsonBody('', 204));
        await done;
        expect(state(), isA<LoggedOut>());
        expect(api.client.token, isNull);
        expect(api.storage.values, {SessionStore.deviceIdKey: 'device'});
        expect(api.calls, ['delete']);
      },
    );

    for (final (name, answer) in <(String, Answer)>[
      (
        'a wrong password',
        (_) async =>
            jsonBody('{"message":"m","errors":{"password":["wrong"]}}', 422),
      ),
      ('too many attempts', apiError(429, 'too_many_attempts', 'm')),
      ('no connection', noConnection),
    ]) {
      test('$name keeps the parent logged in', () async {
        final controller = await start(loggedIn: true);
        api.deleteAccount = answer;

        await expectLater(
          controller.deleteAccount(password: 'x'),
          throwsA(isA<ApiError>()),
        );
        await pumpEventQueue();
        expect(state(), isA<LoggedIn>());
        expect(sessionSaved(), isTrue);
        expect(api.client.token, '1|saved');
      });
    }

    test('a token that has ended logs out', () async {
      final controller = await start(loggedIn: true);
      api.deleteAccount = apiError(401, 'unauthenticated', 'm');

      await expectLater(
        controller.deleteAccount(password: 'x'),
        throwsA(isA<ApiMessage>()),
      );
      await pumpEventQueue();
      expect(state(), isA<LoggedOut>());
      expect(sessionSaved(), isFalse);
    });
  });

  group('a token that the server refuses', () {
    Future<void> request({Options? options}) async {
      await expectLater(
        api.client.dio.post<Object?>('/api/v1/logout', options: options),
        throwsA(isA<DioException>()),
      );
      await pumpEventQueue();
    }

    test('logs out when it is the current one', () async {
      await start(loggedIn: true);
      api.logout = apiError(401, 'unauthenticated', 'm');
      await request();

      expect(state(), isA<LoggedOut>());
      expect(sessionSaved(), isFalse);
      expect(api.client.token, isNull);
    });

    test('changes nothing when it is an older one', () async {
      await start(loggedIn: true);
      api.logout = apiError(401, 'unauthenticated', 'm');
      await request(options: ApiClient.withToken('1|older'));

      expect(state(), isA<LoggedIn>());
      expect(sessionSaved(), isTrue);
    });
  });
}
