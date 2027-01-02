import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/screens/new_password_screen.dart';
import 'package:mobile/screens/reset_code_screen.dart';
import 'package:mobile/screens/reset_email_screen.dart';
import 'package:mobile/widgets/code_field.dart';
import 'package:mobile/widgets/message_box.dart';
import 'package:mobile/widgets/primary_button.dart';

import '../support/fake_adapter.dart';
import '../support/fake_api.dart';
import '../support/pump_app.dart';

const email = 'test@example.com';
const emailLabel = 'البريد الإلكتروني';
const passwordLabel = 'كلمة المرور الجديدة';
const confirmLabel = 'تأكيد كلمة المرور';
const resendLabel = 'لم يصلك الرمز؟ إعادة الإرسال';
const invalidText = 'الرمز غير صحيح.';
const expiredText = 'انتهت صلاحية الرمز. يمكن طلب رمز جديد.';
const connectionText =
    'تعذّر الاتصال بالخادم. يرجى التحقق من الإنترنت والمحاولة مرة أخرى.';

final invalidCode = apiError(400, 'invalid_code', invalidText);
final expiredCode = apiError(400, 'expired_code', expiredText);

void main() {
  late FakeApi api;

  Future<void> openEmail(WidgetTester tester) async {
    api = FakeApi();
    await pumpApp(tester, api);
    await fill(tester, {emailLabel: ' $email ', 'كلمة المرور': 'old'});
    await openPasswordReset(tester);
    expect(find.byType(ResetEmailScreen), findsOneWidget);
  }

  Future<void> openCode(WidgetTester tester) async {
    await openEmail(tester);
    await submitForm(tester);
    expect(find.byType(ResetCodeScreen), findsOneWidget);
  }

  Future<void> openNewPassword(WidgetTester tester) async {
    await openCode(tester);
    await enterCode(tester, '012345');
    await submitForm(tester);
    expect(find.byType(NewPasswordScreen), findsOneWidget);
  }

  Future<void> save(WidgetTester tester) async {
    await fill(tester, {
      passwordLabel: 'new-password',
      confirmLabel: 'new-password',
    });
    await submitForm(tester);
  }

  Finder button(String label) => find.widgetWithText(PrimaryButton, label);
  bool isOn(WidgetTester tester, Finder button) =>
      tester.widget<PrimaryButton>(button).onPressed != null;
  Finder smallResend() => find.widgetWithText(TextButton, resendLabel);
  String typedCode(WidgetTester tester) =>
      tester.widget<CodeField>(find.byType(CodeField)).controller.text;

  void expectLogIn(WidgetTester tester) {
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining(email), findsOneWidget);
    final password = tester.widget<TextField>(fieldNamed('كلمة المرور'));
    expect(password.controller!.text, isEmpty);
    expect(find.byType(ErrorBox), findsNothing);
  }

  group('the email screen', () {
    testWidgets('starts with the email from log-in and sends it', (
      tester,
    ) async {
      await openEmail(tester);
      expect(find.textContaining(email), findsOneWidget);
      await submitForm(tester);

      expect(api.calls, ['forgot']);
      expect(api.requests.single.data, {'email': email});
      expect(find.byType(ResetCodeScreen), findsOneWidget);
      expect(find.text('أرسلنا رمزاً إلى بريدك'), findsOneWidget);
      expect(find.text(email), findsOneWidget);
    });

    testWidgets('an empty email sends nothing', (tester) async {
      await openEmail(tester);
      await fill(tester, {emailLabel: ''});
      await submitForm(tester);

      expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
      expect(api.calls, isEmpty);
    });

    for (final (name, answer, message) in [
      (
        'an email with no account',
        apiError(404, 'account_not_found', 'لا يوجد حساب.'),
        'لا يوجد حساب.',
      ),
      (
        'another refusal',
        apiError(403, 'account_disabled', 'الحساب موقوف.'),
        'الحساب موقوف.',
      ),
      ('429', apiError(429, 'too_many_attempts', 'كثيرة.'), 'كثيرة.'),
      ('503', apiError(503, 'email_not_sent', 'تعذّر.'), 'تعذّر.'),
      ('no connection', noConnection, connectionText),
    ]) {
      testWidgets('$name shows in the red box, and the screen stays', (
        tester,
      ) async {
        await openEmail(tester);
        final works = api.forgot;
        api.forgot = answer;
        await submitForm(tester);

        expect(find.widgetWithText(ErrorBox, message), findsOneWidget);
        expect(find.byType(ResetEmailScreen), findsOneWidget);

        api.forgot = works;
        await submitForm(tester);
        expect(find.byType(ResetCodeScreen), findsOneWidget);
      });
    }
  });

  group('the code screen', () {
    testWidgets('fewer than 6 digits send nothing', (tester) async {
      await openCode(tester);
      await enterCode(tester, '12345');
      await submitForm(tester);

      expect(find.text('الرمز مكون من 6 أرقام.'), findsOneWidget);
      expect(api.calls, ['forgot']);
    });

    testWidgets('a wrong code empties the field, and the right one works', (
      tester,
    ) async {
      await openCode(tester);
      final works = api.checkCode;
      api.checkCode = invalidCode;
      await enterCode(tester, '123456');
      await submitForm(tester);

      expect(find.widgetWithText(ErrorBox, invalidText), findsOneWidget);
      expect(typedCode(tester), isEmpty);

      api.checkCode = works;
      await enterCode(tester, '012345');
      await submitForm(tester);
      expect(api.requests.last.data, {'email': email, 'code': '012345'});
      expect(find.byType(NewPasswordScreen), findsOneWidget);
    });

    testWidgets('an expired code leaves only the resend button', (
      tester,
    ) async {
      await openCode(tester);
      api.checkCode = expiredCode;
      await enterCode(tester, '123456');
      await submitForm(tester);

      expect(find.widgetWithText(ErrorBox, expiredText), findsOneWidget);
      expect(typedCode(tester), isEmpty);
      expect(button('تأكيد'), findsNothing);
      expect(smallResend(), findsNothing);
      final resend = find.byType(PrimaryButton);
      expect(find.textContaining('إعادة الإرسال (0'), findsOneWidget);
      expect(isOn(tester, resend), isFalse);

      await tester.pump(const Duration(seconds: 61));
      expect(button('إعادة الإرسال'), findsOneWidget);
      expect(isOn(tester, resend), isTrue);

      // A failed try changes nothing, and starts no countdown.
      final works = api.forgot;
      api.forgot = apiError(503, 'email_not_sent', 'تعذّر.');
      await submitForm(tester);
      expect(find.widgetWithText(ErrorBox, 'تعذّر.'), findsOneWidget);
      expect(isOn(tester, button('إعادة الإرسال')), isTrue);

      api.forgot = works;
      await submitForm(tester);
      expect(
        find.widgetWithText(SuccessBox, 'أرسلنا رمزًا جديدًا إلى بريدك.'),
        findsOneWidget,
      );
      expect(button('تأكيد'), findsOneWidget);
      expect(smallResend(), findsOneWidget);
    });

    testWidgets('a new code can be asked for once a minute', (tester) async {
      await openCode(tester);
      bool canResend() =>
          tester.widget<TextButton>(smallResend()).onPressed != null;
      expect(canResend(), isFalse);

      await tester.pump(const Duration(seconds: 61));
      expect(canResend(), isTrue);

      await tester.ensureVisible(smallResend());
      await tester.tap(smallResend());
      await tester.pumpAndSettle();
      expect(api.calls, ['forgot', 'forgot']);
      expect(find.byType(SuccessBox), findsOneWidget);
      expect(canResend(), isFalse);
    });

    testWidgets("the phone's back button returns to the email", (tester) async {
      await openCode(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(ResetEmailScreen), findsOneWidget);
      expect(find.textContaining(email), findsOneWidget);
    });
  });

  group('the new password screen', () {
    testWidgets('shows the minimum, and marks it at the 8th character', (
      tester,
    ) async {
      await openNewPassword(tester);
      expect(find.text('8 أحرف على الأقل'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);

      await fill(tester, {passwordLabel: '1234567'});
      await tester.pump();
      expect(find.byIcon(Icons.check), findsNothing);

      await fill(tester, {passwordLabel: '12345678'});
      await tester.pump();
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    for (final (name, password, confirmation, message) in [
      (
        'a short password',
        '1234567',
        '1234567',
        'كلمة المرور قصيرة جدًا. الحد الأدنى 8 أحرف.',
      ),
      (
        'a password over 72 bytes',
        'م' * 37,
        'م' * 37,
        'كلمة المرور طويلة جدًا. الحد الأقصى 72 حرفًا إنجليزيًا أو 36 حرفًا عربيًا.',
      ),
      (
        'two different passwords',
        'new-password',
        'new-passwort',
        'كلمتا المرور غير متطابقتين',
      ),
    ]) {
      testWidgets('$name shows its message and sends nothing', (tester) async {
        await openNewPassword(tester);
        await fill(tester, {
          passwordLabel: password,
          confirmLabel: confirmation,
        });
        await submitForm(tester);

        expect(find.text(message), findsOneWidget);
        expect(api.calls, ['forgot', 'check-code']);
      });
    }

    for (final (name, close) in [
      (
        "the dialog's button",
        (WidgetTester tester) => tester.tap(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(PrimaryButton),
          ),
        ),
      ),
      (
        "the phone's back button",
        (WidgetTester tester) async {
          await tester.binding.handlePopRoute();
        },
      ),
    ]) {
      testWidgets('saves, and $name leads to log-in', (tester) async {
        await openNewPassword(tester);
        await save(tester);

        expect(api.calls, ['forgot', 'check-code', 'reset']);
        expect(api.requests.last.data, {
          'email': email,
          'code': '012345',
          'password': 'new-password',
        });
        expect(find.text('تم تغيير كلمة المرور بنجاح'), findsOneWidget);

        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);

        await close(tester);
        await tester.pumpAndSettle();
        expectLogIn(tester);
      });
    }

    for (final (name, answer, message, expired) in [
      ('a refused code', invalidCode, invalidText, false),
      ('an expired code', expiredCode, expiredText, true),
    ]) {
      testWidgets('$name on save returns to the code screen', (tester) async {
        await openNewPassword(tester);
        api.reset = answer;
        await save(tester);

        expect(find.byType(NewPasswordScreen), findsNothing);
        expect(find.byType(ResetCodeScreen), findsOneWidget);
        expect(find.widgetWithText(ErrorBox, message), findsOneWidget);
        expect(typedCode(tester), isEmpty);
        expect(button('تأكيد'), expired ? findsNothing : findsOneWidget);
      });
    }

    for (final (name, answer, message) in [
      ('429', apiError(429, 'too_many_attempts', 'كثيرة.'), 'كثيرة.'),
      ('no connection', noConnection, connectionText),
    ]) {
      testWidgets('$name stays in the red box, with the passwords', (
        tester,
      ) async {
        await openNewPassword(tester);
        api.reset = answer;
        await save(tester);

        expect(find.widgetWithText(ErrorBox, message), findsOneWidget);
        final field = tester.widget<TextField>(fieldNamed(passwordLabel));
        expect(field.controller!.text, 'new-password');

        api.reset = (_) async => jsonBody('', 204);
        await submitForm(tester);
        expect(find.byType(Dialog), findsOneWidget);
      });
    }
  });

  for (final (name, open) in [
    ('email', openEmail),
    ('code', openCode),
    ('new password', openNewPassword),
  ]) {
    testWidgets('the link on the $name screen leads to log-in', (tester) async {
      await open(tester);
      final link = find.text('العودة إلى تسجيل الدخول');
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expectLogIn(tester);
    });
  }

  testWidgets('log-in drops its old message and the password', (tester) async {
    api = FakeApi()..login = apiError(401, 'invalid_credentials', 'خطأ');
    await pumpApp(tester, api);
    await fill(tester, {emailLabel: email, 'كلمة المرور': 'wrong'});
    await submitForm(tester);
    expect(find.byType(ErrorBox), findsOneWidget);

    await openPasswordReset(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expectLogIn(tester);
  });
}
