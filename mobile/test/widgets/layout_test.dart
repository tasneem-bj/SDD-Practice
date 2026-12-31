import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/app_logo.dart';
import 'package:mobile/widgets/auth_layout.dart';
import 'package:mobile/widgets/message_box.dart';
import 'package:mobile/widgets/primary_button.dart';

import '../support/pump.dart';

void main() {
  testWidgets('the button calls back', (tester) async {
    var taps = 0;
    await pumpWidgetAlone(
      tester,
      PrimaryButton(label: 'دخول', onPressed: () => taps++),
    );

    await tester.tap(find.text('دخول'));
    expect(taps, 1);
  });

  testWidgets('while loading, the button shows progress and ignores taps', (
    tester,
  ) async {
    var taps = 0;
    await pumpWidgetAlone(
      tester,
      PrimaryButton(label: 'دخول', loading: true, onPressed: () => taps++),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(PrimaryButton));
    expect(taps, 0);
  });

  testWidgets('the error box shows its message in red', (tester) async {
    await pumpWidgetAlone(tester, const ErrorBox('خطأ'));

    final text = tester.widget<Text>(find.text('خطأ'));
    expect(text.style!.color, AppColors.errorBoxText);
  });

  testWidgets('the auth layout shows its parts, and the link works', (
    tester,
  ) async {
    var taps = 0;
    await pumpWidgetAlone(
      tester,
      Scaffold(
        body: AuthLayout(
          title: 'عنوان',
          card: const Text('بطاقة'),
          linkQuestion: 'سؤال؟',
          linkLabel: 'رابط',
          onLink: () => taps++,
        ),
      ),
    );

    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('عنوان'), findsOneWidget);
    expect(find.text('بطاقة'), findsOneWidget);
    expect(find.text('سؤال؟'), findsOneWidget);
    await tester.tap(find.text('رابط'));
    expect(taps, 1);
  });
}
