import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';
import 'package:mobile/screens/resend_countdown.dart';
import 'package:mobile/widgets/code_field.dart';
import 'package:mobile/widgets/app_text_field.dart';
import 'package:mobile/widgets/primary_button.dart';

import 'fake_api.dart';

/// The whole app, on [api].
Widget appOn(FakeApi api) {
  return ProviderScope(overrides: api.overrides, child: const MyApp());
}

/// Starts the app and waits for its first screen. The app's clock follows the
/// time that the test pumps.
Future<void> pumpApp(WidgetTester tester, FakeApi api) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...api.overrides,
        nowProvider.overrideWithValue(tester.binding.clock.now),
      ],
      child: const MyApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openSignUp(WidgetTester tester) async {
  await tester.ensureVisible(find.text('إنشاء حساب'));
  await tester.tap(find.text('إنشاء حساب'));
  await tester.pumpAndSettle();
}

/// From log-in, with the email that is typed there.
Future<void> openPasswordReset(WidgetTester tester) async {
  await tester.ensureVisible(find.text('نسيت كلمة المرور؟'));
  await tester.tap(find.text('نسيت كلمة المرور؟'));
  await tester.pumpAndSettle();
}

/// From the logged-in screen.
Future<void> openDeleteAccount(WidgetTester tester) async {
  await tester.ensureVisible(find.text('حذف الحساب'));
  await tester.tap(find.text('حذف الحساب'));
  await tester.pumpAndSettle();
}

/// Taps the delete button of the open dialog, without waiting for the answer.
Future<void> tapDelete(WidgetTester tester) async {
  final button = find.widgetWithText(PrimaryButton, 'حذف نهائياً');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pump();
}

Finder fieldNamed(String label) => find.descendant(
  of: find.widgetWithText(AppTextField, label),
  matching: find.byType(TextField),
);

Future<void> fill(WidgetTester tester, Map<String, String> values) async {
  for (final MapEntry(key: label, value: text) in values.entries) {
    await tester.enterText(fieldNamed(label), text);
  }
}

/// Types in the code field of the code screen.
Future<void> enterCode(WidgetTester tester, String code) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(CodeField),
      matching: find.byType(TextField),
    ),
    code,
  );
  await tester.pump();
}

/// Taps the form's button, without waiting for the answer.
Future<void> tapButton(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(PrimaryButton));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(PrimaryButton));
  await tester.pump();
}

Future<void> submitForm(WidgetTester tester) async {
  await tapButton(tester);
  await tester.pumpAndSettle();
}
