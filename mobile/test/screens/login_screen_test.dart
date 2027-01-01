import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/logged_in_screen.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/screens/splash_screen.dart';
import 'package:mobile/screens/verify_email_screen.dart';
import 'package:mobile/widgets/message_box.dart';

import '../support/fake_adapter.dart';
import '../support/fake_api.dart';
import '../support/pump_app.dart';

const filled = {
  'البريد الإلكتروني': 'test@example.com',
  'كلمة المرور': 'test-password',
};

void main() {
  testWidgets('shows the splash, then log-in when nothing is saved', (
    tester,
  ) async {
    final api = FakeApi();
    await tester.pumpWidget(appOn(api));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('نُمو'), findsOneWidget);
    expect(find.text('متابعة صحة طفلك'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    expect(find.text('name@example.com'), findsOneWidget);
  });

  testWidgets('opens the logged-in screen with a saved log-in', (tester) async {
    await pumpApp(tester, FakeApi(loggedIn: true));

    expect(find.byType(LoggedInScreen), findsOneWidget);
    expect(find.text('أهلاً، Saved Parent'), findsOneWidget);
    expect(find.text('saved@example.com'), findsOneWidget);
  });

  testWidgets('logs in, without the spaces around the email', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await fill(tester, {
      'البريد الإلكتروني': ' test@example.com ',
      'كلمة المرور': ' spaces kept ',
    });
    await submitForm(tester);

    expect(find.byType(LoggedInScreen), findsOneWidget);
    final sent = api.requests.single.data as Map;
    expect(sent['email'], 'test@example.com');
    expect(sent['password'], ' spaces kept ');
  });

  testWidgets('empty fields show their messages and send nothing', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await submitForm(tester);

    expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('a short password is sent: log-in does not explain the rule', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpApp(tester, api);
    await fill(tester, {...filled, 'كلمة المرور': 'short'});
    await submitForm(tester);

    expect(api.calls, ['login']);
  });

  testWidgets('typing removes the error of that field only', (tester) async {
    await pumpApp(tester, FakeApi());
    await submitForm(tester);
    await fill(tester, {'البريد الإلكتروني': 't'});
    await tester.pump();

    expect(find.text('البريد الإلكتروني مطلوب'), findsNothing);
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
  });

  for (final (name, answer, message) in [
    (
      '401',
      apiError(401, 'invalid_credentials', 'البريد أو كلمة المرور غير صحيحة'),
      'البريد أو كلمة المرور غير صحيحة',
    ),
    (
      '429',
      apiError(429, 'too_many_attempts', 'محاولات كثيرة.'),
      'محاولات كثيرة.',
    ),
    (
      'another 403',
      apiError(403, 'account_disabled', 'الحساب موقوف.'),
      'الحساب موقوف.',
    ),
    (
      'no connection',
      noConnection,
      'تعذّر الاتصال بالخادم. يرجى التحقق من الإنترنت والمحاولة مرة أخرى.',
    ),
    (
      '500',
      (RequestOptions _) async => jsonBody('{"message":"Server Error"}', 500),
      'حدث خطأ. يرجى المحاولة مرة أخرى.',
    ),
    (
      '422 about a field that is not on the screen',
      (RequestOptions _) async =>
          jsonBody('{"errors":{"device_id":["m"]}}', 422),
      'حدث خطأ. يرجى المحاولة مرة أخرى.',
    ),
  ]) {
    testWidgets('$name shows in the red box and keeps the email', (
      tester,
    ) async {
      final api = FakeApi()..login = answer;
      await pumpApp(tester, api);
      await fill(tester, filled);
      await submitForm(tester);

      expect(find.widgetWithText(ErrorBox, message), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);

      // The button works again.
      await submitForm(tester);
      expect(api.calls, ['login', 'login']);
    });
  }

  testWidgets(
    'an unverified account opens the code screen, without a message',
    (tester) async {
      final api = FakeApi()..login = apiError(403, 'email_unverified', 'رسالة');
      await pumpApp(tester, api);
      await fill(tester, filled);
      await submitForm(tester);

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.byType(ErrorBox), findsNothing);
    },
  );

  testWidgets('422 shows under the field', (tester) async {
    final api = FakeApi()
      ..login = (_) async => jsonBody('{"errors":{"email":["رسالة"]}}', 422);
    await pumpApp(tester, api);
    await fill(tester, filled);
    await submitForm(tester);

    expect(find.text('رسالة'), findsOneWidget);
    expect(find.byType(ErrorBox), findsNothing);
  });

  testWidgets('a second tap while a request runs sends nothing', (
    tester,
  ) async {
    final answer = Completer<ResponseBody>();
    final api = FakeApi()..login = (_) => answer.future;
    await pumpApp(tester, api);
    await fill(tester, filled);
    await tapButton(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 100));
    expect(api.calls, ['login']);

    answer.complete(jsonBody('{}', 500));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  for (final (name, answer) in [
    ('with a connection', (RequestOptions _) async => jsonBody('', 204)),
    ('without a connection', noConnection),
  ]) {
    testWidgets('log-out returns to log-in $name', (tester) async {
      final api = FakeApi(loggedIn: true)..logout = answer;
      await pumpApp(tester, api);
      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(api.calls, ['logout']);
    });
  }
}
