import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/logged_in_screen.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/widgets/app_dialog.dart';
import 'package:mobile/widgets/message_box.dart';

import '../support/fake_adapter.dart';
import '../support/fake_api.dart';
import '../support/pump_app.dart';

const passwordLabel = 'كلمة المرور للتأكيد';
const deletedText = 'تم حذف الحساب نهائياً';
const wrongText = 'كلمة المرور غير صحيحة.';
const connectionText =
    'تعذّر الاتصال بالخادم. يرجى التحقق من الإنترنت والمحاولة مرة أخرى.';

void main() {
  late FakeApi api;

  Future<void> openDialog(WidgetTester tester) async {
    api = FakeApi(loggedIn: true);
    await pumpApp(tester, api);
    await openDeleteAccount(tester);
    expect(find.byType(AppDialog), findsOneWidget);
  }

  Future<void> delete(WidgetTester tester) async {
    await fill(tester, {passwordLabel: 'test-password'});
    await tapDelete(tester);
    await tester.pumpAndSettle();
  }

  void expectStillLoggedIn() {
    expect(find.byType(LoggedInScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  }

  testWidgets('the button opens the dialog', (tester) async {
    await openDialog(tester);

    for (final text in [
      'حذف الحساب نهائياً',
      'سيُحذف حسابك وكل ملفات أطفالك، ولا يمكن استرجاعها',
      passwordLabel,
      'حذف نهائياً',
      'إلغاء',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(api.calls, isEmpty);
  });

  testWidgets('"إلغاء" closes it and sends nothing', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(find.byType(AppDialog), findsNothing);
    expect(api.calls, isEmpty);
    expectStillLoggedIn();
  });

  testWidgets('the back gesture closes it, and a tap outside does not', (
    tester,
  ) async {
    await openDialog(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
    expect(api.calls, isEmpty);
    expectStillLoggedIn();
  });

  testWidgets('an empty password sends nothing', (tester) async {
    await openDialog(tester);
    await tapDelete(tester);
    await tester.pumpAndSettle();

    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    expect(api.calls, isEmpty);
  });

  testWidgets('a wrong password shows under the field until typing', (
    tester,
  ) async {
    await openDialog(tester);
    api.deleteAccount = (_) async =>
        jsonBody('{"message":"m","errors":{"password":["$wrongText"]}}', 422);
    await delete(tester);

    expect(find.text(wrongText), findsOneWidget);
    expect(find.byType(ErrorBox), findsNothing);
    expectStillLoggedIn();

    await fill(tester, {passwordLabel: 'another'});
    await tester.pump();
    expect(find.text(wrongText), findsNothing);
    expect(find.byType(AppDialog), findsOneWidget);
  });

  for (final (name, answer, message) in [
    ('429', apiError(429, 'too_many_attempts', 'كثيرة.'), 'كثيرة.'),
    ('no connection', noConnection, connectionText),
  ]) {
    testWidgets('$name shows in the red box, and another try works', (
      tester,
    ) async {
      await openDialog(tester);
      final works = api.deleteAccount;
      api.deleteAccount = answer;
      await delete(tester);

      expect(find.widgetWithText(ErrorBox, message), findsOneWidget);
      expect(find.byType(AppDialog), findsOneWidget);
      expectStillLoggedIn();

      api.deleteAccount = works;
      await delete(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  }

  testWidgets('nothing closes it or sends again while it runs', (tester) async {
    await openDialog(tester);
    final answer = Completer<ResponseBody>();
    api.deleteAccount = (_) => answer.future;
    await fill(tester, {passwordLabel: 'test-password'});
    await tapDelete(tester);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.tap(find.text('إلغاء'));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AppDialog), findsOneWidget);
    expect(api.calls, ['delete']);

    answer.complete(jsonBody('', 204));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('success opens an empty log-in with a message that closes', (
    tester,
  ) async {
    await openDialog(tester);
    await delete(tester);

    expect(api.calls, ['delete']);
    expect(api.requests.single.data, {'password': 'test-password'});
    expect(find.byType(AppDialog), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.widgetWithText(SnackBar, deletedText), findsOneWidget);
    for (final label in ['البريد الإلكتروني', 'كلمة المرور']) {
      final field = tester.widget<TextField>(fieldNamed(label));
      expect(field.controller!.text, isEmpty);
    }

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a token that has ended opens log-in without the message', (
    tester,
  ) async {
    await openDialog(tester);
    api.deleteAccount = apiError(401, 'unauthenticated', 'm');
    await delete(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(AppDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a normal log-out shows no message', (tester) async {
    await pumpApp(tester, FakeApi(loggedIn: true));
    await submitForm(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });
}
