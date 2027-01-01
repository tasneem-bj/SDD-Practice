import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/logged_in_screen.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/screens/sign_up_screen.dart';
import 'package:mobile/widgets/message_box.dart';

import '../support/fake_adapter.dart';
import '../support/fake_api.dart';
import '../support/pump_app.dart';

const filled = {
  'الاسم': 'Test Parent',
  'البريد الإلكتروني': 'test@example.com',
  'كلمة المرور': 'test-password',
};

void main() {
  late FakeApi api;

  Future<void> openWith(WidgetTester tester, Map<String, String> values) async {
    api = FakeApi();
    await pumpApp(tester, api);
    await openSignUp(tester);
    await fill(tester, values);
  }

  testWidgets('the password minimum shows before typing anything', (
    tester,
  ) async {
    await openWith(tester, {});

    expect(find.text('8 أحرف على الأقل'), findsOneWidget);
    expect(find.text('الاسم الكامل'), findsOneWidget);
    expect(find.text('name@example.com'), findsOneWidget);
  });

  testWidgets('the link goes back to log-in', (tester) async {
    await openWith(tester, {});
    await tester.ensureVisible(find.text('تسجيل الدخول'));
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SignUpScreen), findsNothing);
  });

  testWidgets('signs up and logs in by itself', (tester) async {
    await openWith(tester, filled);
    await submitForm(tester);

    expect(api.calls, ['register', 'login']);
    expect(find.byType(LoggedInScreen), findsOneWidget);
    expect(find.byType(SignUpScreen), findsNothing);
    expect(find.text('test@example.com'), findsOneWidget);
  });

  testWidgets('empty fields show three messages and send nothing', (
    tester,
  ) async {
    await openWith(tester, {});
    await submitForm(tester);

    expect(find.text('الاسم مطلوب'), findsOneWidget);
    expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    expect(find.text('8 أحرف على الأقل'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  const tooLong =
      'كلمة المرور طويلة جدًا. الحد الأقصى 72 حرفًا إنجليزيًا أو 36 حرفًا عربيًا.';
  for (final (name, field, value, message) in [
    ('a name of spaces', 'الاسم', '   ', 'الاسم مطلوب'),
    (
      'a name of 256 characters',
      'الاسم',
      'a' * 256,
      'الاسم طويل جدًا. الحد الأقصى 255 حرفًا.',
    ),
    (
      'mona@mail',
      'البريد الإلكتروني',
      'mona@mail',
      'البريد الإلكتروني غير صحيح',
    ),
    (
      'a 7-character password',
      'كلمة المرور',
      'a' * 7,
      'كلمة المرور قصيرة جدًا. الحد الأدنى 8 أحرف.',
    ),
    ('a password of 73 English letters', 'كلمة المرور', 'a' * 73, tooLong),
    ('a password of 37 Arabic letters', 'كلمة المرور', 'م' * 37, tooLong),
  ]) {
    testWidgets('$name is refused without a request', (tester) async {
      await openWith(tester, {...filled, field: value});
      await submitForm(tester);

      expect(find.text(message), findsOneWidget);
      expect(api.requests, isEmpty);
    });
  }

  for (final (name, password) in [
    ('8 characters', 'a' * 8),
    ('8 Arabic letters', 'م' * 8),
    ('72 English letters', 'a' * 72),
    ('36 Arabic letters', 'م' * 36),
  ]) {
    testWidgets('a password of $name is accepted', (tester) async {
      await openWith(tester, {...filled, 'كلمة المرور': password});
      await submitForm(tester);

      expect((api.requests.first.data as Map)['password'], password);
      expect(find.byType(LoggedInScreen), findsOneWidget);
    });
  }

  testWidgets('an email already used shows under the email', (tester) async {
    await openWith(tester, filled);
    api.register = (_) async =>
        jsonBody('{"message":"m","errors":{"email":["مستخدم"]}}', 422);
    await submitForm(tester);

    expect(find.text('مستخدم'), findsOneWidget);
    expect(find.byType(ErrorBox), findsNothing);
    expect(find.byType(SignUpScreen), findsOneWidget);
  });

  testWidgets('no connection shows in the red box', (tester) async {
    await openWith(tester, filled);
    api.register = noConnection;
    await submitForm(tester);

    expect(find.byType(ErrorBox), findsOneWidget);
    expect(find.byType(SignUpScreen), findsOneWidget);
  });

  testWidgets('opens log-in with the email when only the log-in failed', (
    tester,
  ) async {
    await openWith(tester, filled);
    api.login = noConnection;
    await submitForm(tester);

    expect(find.byType(SignUpScreen), findsNothing);
    expect(
      find.widgetWithText(
        SuccessBox,
        'تم إنشاء حسابك. يمكنك الآن تسجيل الدخول.',
      ),
      findsOneWidget,
    );
    expect(find.text('test@example.com'), findsOneWidget);
    final password = tester.widget<TextField>(fieldNamed('كلمة المرور'));
    expect(password.controller!.text, isEmpty);
  });
}
