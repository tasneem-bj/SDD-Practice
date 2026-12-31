import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';
import 'package:mobile/widgets/app_text_field.dart';
import 'package:mobile/widgets/primary_button.dart';

import 'fake_api.dart';

/// The whole app, on [api].
Widget appOn(FakeApi api) {
  return ProviderScope(overrides: api.overrides, child: const MyApp());
}

/// Starts the app and waits for its first screen.
Future<void> pumpApp(WidgetTester tester, FakeApi api) async {
  await tester.pumpWidget(appOn(api));
  await tester.pumpAndSettle();
}

Future<void> openSignUp(WidgetTester tester) async {
  await tester.ensureVisible(find.text('إنشاء حساب'));
  await tester.tap(find.text('إنشاء حساب'));
  await tester.pumpAndSettle();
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
