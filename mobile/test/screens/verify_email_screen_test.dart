import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/logged_in_screen.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/screens/verify_email_screen.dart';
import 'package:mobile/widgets/code_field.dart';
import 'package:mobile/widgets/message_box.dart';

import '../support/fake_api.dart';
import '../support/pump_app.dart';

const resendLabel = 'لم يصلك الرمز؟ إعادة الإرسال';

void main() {
  late FakeApi api;

  /// Signs up, which leads to the code screen.
  Future<void> open(WidgetTester tester) async {
    api = FakeApi();
    await pumpApp(tester, api);
    await openSignUp(tester);
    await fill(tester, {
      'الاسم': 'Test Parent',
      'البريد الإلكتروني': 'test@example.com',
      'كلمة المرور': 'test-password',
    });
    await submitForm(tester);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
  }

  Finder resendButton() => find.widgetWithText(TextButton, resendLabel);
  bool canResend(WidgetTester tester) =>
      tester.widget<TextButton>(resendButton()).onPressed != null;
  Future<void> tapResend(WidgetTester tester) async {
    await tester.ensureVisible(resendButton());
    await tester.tap(resendButton());
    await tester.pumpAndSettle();
  }

  String code(WidgetTester tester) =>
      tester.widget<CodeField>(find.byType(CodeField)).controller.text;

  void expectLogInWithEmail(WidgetTester tester) {
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    final password = tester.widget<TextField>(fieldNamed('كلمة المرور'));
    expect(password.controller!.text, isEmpty);
  }

  testWidgets('shows the address, with the keyboard ready', (tester) async {
    await open(tester);

    expect(find.text('أرسلنا رمزاً إلى بريدك'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  // On iOS, finishing the autofill of sign-up closes the open keyboard.
  testWidgets('the autofill of sign-up ends before the keyboard opens', (
    tester,
  ) async {
    await open(tester);
    final calls = [for (final call in tester.testTextInput.log) call.method];

    final finished = calls.lastIndexOf('TextInput.finishAutofillContext');
    expect(finished, isNot(-1));
    expect(calls.lastIndexOf('TextInput.setClient'), greaterThan(finished));
  });

  testWidgets('the right code logs in without asking for the password', (
    tester,
  ) async {
    await open(tester);
    await enterCode(tester, '012345');
    await submitForm(tester);

    expect(api.calls, ['register', 'verify', 'login']);
    expect((api.requests[1].data as Map)['code'], '012345');
    expect((api.requests[2].data as Map)['password'], 'test-password');
    expect(find.byType(LoggedInScreen), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsNothing);
  });

  testWidgets('fewer than 6 digits send nothing', (tester) async {
    await open(tester);
    await enterCode(tester, '12345');
    await submitForm(tester);

    expect(find.text('الرمز مكون من 6 أرقام.'), findsOneWidget);
    expect(api.calls, ['register']);

    await enterCode(tester, '123456');
    expect(find.text('الرمز مكون من 6 أرقام.'), findsNothing);
  });

  for (final (name, answer, message, emptied) in [
    (
      'a wrong code',
      apiError(400, 'invalid_code', 'الرمز غير صحيح.'),
      'الرمز غير صحيح.',
      true,
    ),
    (
      'an expired code',
      apiError(400, 'expired_code', 'انتهت صلاحية الرمز.'),
      'انتهت صلاحية الرمز.',
      true,
    ),
    (
      '429',
      apiError(429, 'too_many_attempts', 'محاولات كثيرة.'),
      'محاولات كثيرة.',
      false,
    ),
    (
      'no connection',
      noConnection,
      'تعذّر الاتصال بالخادم. يرجى التحقق من الإنترنت والمحاولة مرة أخرى.',
      false,
    ),
  ]) {
    testWidgets('$name shows in the red box, and the screen still works', (
      tester,
    ) async {
      await open(tester);
      final works = api.verify;
      api.verify = answer;
      await enterCode(tester, '123456');
      await submitForm(tester);

      expect(find.widgetWithText(ErrorBox, message), findsOneWidget);
      expect(code(tester), emptied ? '' : '123456');

      api.verify = works;
      await enterCode(tester, '654321');
      await submitForm(tester);
      expect(find.byType(LoggedInScreen), findsOneWidget);
    });
  }

  testWidgets('a new code can be asked for once a minute', (tester) async {
    await open(tester);
    expect(find.textContaining('(0'), findsOneWidget);
    expect(canResend(tester), isFalse);

    await tester.pump(const Duration(seconds: 30));
    expect(find.textContaining('(00:'), findsOneWidget);
    expect(canResend(tester), isFalse);

    await tester.pump(const Duration(seconds: 31));
    expect(find.textContaining('(0'), findsNothing);
    expect(canResend(tester), isTrue);

    await enterCode(tester, '12');
    await tapResend(tester);
    expect(api.calls, ['register', 'resend']);
    expect((api.requests.last.data as Map)['email'], 'test@example.com');
    expect(
      find.widgetWithText(SuccessBox, 'أرسلنا رمزًا جديدًا إلى بريدك.'),
      findsOneWidget,
    );
    expect(code(tester), isEmpty);
    expect(canResend(tester), isFalse);

    await tester.pump(const Duration(seconds: 61));
    expect(canResend(tester), isTrue);
  });

  for (final (name, answer, message) in [
    (
      '503',
      apiError(503, 'email_not_sent', 'تعذّر إرسال الرمز.'),
      'تعذّر إرسال الرمز.',
    ),
    (
      '429',
      apiError(429, 'too_many_attempts', 'محاولات كثيرة.'),
      'محاولات كثيرة.',
    ),
  ]) {
    testWidgets('$name on resend shows in the red box, without a countdown', (
      tester,
    ) async {
      await open(tester);
      await tester.pump(const Duration(seconds: 61));
      api.resend = answer;
      await tapResend(tester);

      expect(find.widgetWithText(ErrorBox, message), findsOneWidget);
      expect(find.byType(SuccessBox), findsNothing);
      expect(canResend(tester), isTrue);
    });
  }

  testWidgets('opens log-in with a message when only the log-in failed', (
    tester,
  ) async {
    await open(tester);
    api.login = noConnection;
    await enterCode(tester, '123456');
    await submitForm(tester);

    expectLogInWithEmail(tester);
    expect(
      find.widgetWithText(
        SuccessBox,
        'تم تأكيد حسابك. يمكنك الآن تسجيل الدخول.',
      ),
      findsOneWidget,
    );
  });

  for (final (name, goBack) in [
    (
      'the back arrow',
      (WidgetTester tester) =>
          tester.tap(find.byTooltip('العودة إلى تسجيل الدخول')),
    ),
    (
      "the phone's back button",
      (WidgetTester tester) async {
        await tester.binding.handlePopRoute();
      },
    ),
  ]) {
    testWidgets('$name leads to log-in, not to sign-up', (tester) async {
      await open(tester);
      await goBack(tester);
      await tester.pumpAndSettle();

      expectLogInWithEmail(tester);
      expect(find.byType(SuccessBox), findsNothing);
    });
  }
}
