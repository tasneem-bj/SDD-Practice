import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/new_password_screen.dart';
import 'package:mobile/screens/sign_up_screen.dart';
import 'package:mobile/screens/verify_email_screen.dart';
import 'package:mobile/widgets/message_box.dart';

import '../support/fake_adapter.dart';
import '../support/fake_api.dart';
import '../support/pump_app.dart';

// An overflow is an exception, which fails the test.
void main() {
  // The test font is much wider than the real one.
  setUpAll(() async {
    final loader = FontLoader('Tajawal');
    for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Tajawal-$weight.ttf'));
    }
    await loader.load();
  });

  for (final (name, size, textScale) in [
    ('320x568', const Size(320, 568), 1.0),
    ('390x844 with text at 200%', const Size(390, 844), 2.0),
  ]) {
    void setScreen(WidgetTester tester) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    testWidgets('$name: the splash fits', (tester) async {
      setScreen(tester);
      await tester.pumpWidget(appOn(FakeApi()));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
    });

    testWidgets('$name: log-in and sign-up fit, also with errors', (
      tester,
    ) async {
      setScreen(tester);
      final api = FakeApi()
        ..login = noConnection
        ..register = noConnection;
      await pumpApp(tester, api);
      await submitForm(tester);
      await fill(tester, {
        'البريد الإلكتروني': 'test@example.com',
        'كلمة المرور': 'test-password',
      });
      await submitForm(tester);
      // The box is above the button, so it has to scroll into view.
      expect(find.byType(ErrorBox).hitTestable(), findsOneWidget);

      await openSignUp(tester);
      expect(find.byType(SignUpScreen), findsOneWidget);
      await submitForm(tester);
      await fill(tester, {
        'الاسم': 'Test Parent',
        'البريد الإلكتروني': 'test@example.com',
        'كلمة المرور': 'test-password',
      });
      await submitForm(tester);
      expect(find.byType(ErrorBox).hitTestable(), findsOneWidget);
    });

    testWidgets('$name: the code screen fits, also with errors', (
      tester,
    ) async {
      setScreen(tester);
      final api = FakeApi()
        ..login = apiError(403, 'email_unverified', 'm')
        ..verify = noConnection;
      await pumpApp(tester, api);
      await fill(tester, {
        'البريد الإلكتروني': 'a-long-address-for-a-parent@mail.example.com',
        'كلمة المرور': 'test-password',
      });
      await submitForm(tester);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);

      await submitForm(tester);
      expect(find.text('الرمز مكون من 6 أرقام.'), findsOneWidget);
      await enterCode(tester, '123456');
      await submitForm(tester);
      expect(find.byType(ErrorBox).hitTestable(), findsOneWidget);
    });

    testWidgets('$name: the password reset fits, also with errors', (
      tester,
    ) async {
      setScreen(tester);
      final api = FakeApi()..forgot = noConnection;
      await pumpApp(tester, api);
      await openPasswordReset(tester);
      await submitForm(tester);
      expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
      await fill(tester, {
        'البريد الإلكتروني': 'a-long-address-for-a-parent@mail.example.com',
      });
      await submitForm(tester);
      expect(find.byType(ErrorBox).hitTestable(), findsOneWidget);

      api
        ..forgot = ((_) async => jsonBody('', 204))
        ..checkCode = apiError(400, 'expired_code', 'انتهت صلاحية الرمز.');
      await submitForm(tester);
      await enterCode(tester, '123456');
      await submitForm(tester);
      expect(find.byType(ErrorBox).hitTestable(), findsOneWidget);
      expect(find.textContaining('إعادة الإرسال ('), findsOneWidget);

      await tester.pump(const Duration(seconds: 61));
      await submitForm(tester);
      api.checkCode = (_) async => jsonBody('', 204);
      await enterCode(tester, '123456');
      await submitForm(tester);
      expect(find.byType(NewPasswordScreen), findsOneWidget);

      await submitForm(tester);
      await fill(tester, {
        'كلمة المرور الجديدة': 'new-password',
        'تأكيد كلمة المرور': 'other',
      });
      await submitForm(tester);
      expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
      await fill(tester, {'تأكيد كلمة المرور': 'new-password'});
      await submitForm(tester);
      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets('$name: the logged-in screen fits', (tester) async {
      setScreen(tester);
      await pumpApp(tester, FakeApi(loggedIn: true));
      expect(find.text('تسجيل الخروج'), findsOneWidget);
    });

    testWidgets('$name: the delete dialog fits, also with errors', (
      tester,
    ) async {
      setScreen(tester);
      final api = FakeApi(loggedIn: true)..deleteAccount = noConnection;
      await pumpApp(tester, api);
      await openDeleteAccount(tester);
      await tapDelete(tester);
      await tester.pumpAndSettle();
      expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);

      await fill(tester, {'كلمة المرور للتأكيد': 'test-password'});
      await tapDelete(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ErrorBox).hitTestable(), findsOneWidget);

      await tester.ensureVisible(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(find.text('إلغاء').hitTestable(), findsOneWidget);
    });
  }
}
