import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/app_text_field.dart';
import 'package:mobile/widgets/password_field.dart';

import '../support/pump.dart';

void main() {
  late TextEditingController controller;

  setUp(() => controller = TextEditingController());
  tearDown(() => controller.dispose());

  TextField field(WidgetTester tester) => tester.widget(find.byType(TextField));

  testWidgets('a field shows its label, hint and help text', (tester) async {
    await pumpWidgetAlone(
      tester,
      AppTextField(
        controller: controller,
        label: 'الاسم',
        icon: Icons.person_outline,
        hint: 'الاسم الكامل',
        helpText: 'مساعدة',
      ),
    );

    expect(find.text('الاسم'), findsOneWidget);
    expect(find.text('الاسم الكامل'), findsOneWidget);
    expect(find.text('مساعدة'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
    expect(field(tester).decoration!.fillColor, AppColors.surfaceCard);
  });

  testWidgets('an error is shown below the help text', (tester) async {
    await pumpWidgetAlone(
      tester,
      AppTextField(
        controller: controller,
        label: 'الاسم',
        icon: Icons.person_outline,
        helpText: 'مساعدة',
        errorText: 'خطأ',
      ),
    );

    expect(find.text('مساعدة'), findsOneWidget);
    expect(find.text('خطأ'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(field(tester).decoration!.fillColor, AppColors.errorContainer);
  });

  testWidgets('the icon is on the right, and an email is typed left to right', (
    tester,
  ) async {
    await pumpWidgetAlone(
      tester,
      AppTextField(
        controller: controller,
        label: 'البريد الإلكتروني',
        icon: Icons.mail_outline,
        leftToRight: true,
      ),
    );
    await tester.enterText(find.byType(TextField), 'a@b.co');
    await tester.pump();

    expect(field(tester).textDirection, TextDirection.ltr);
    final text = tester.getRect(find.byType(EditableText));
    final icon = tester.getCenter(find.byIcon(Icons.mail_outline));
    expect(icon.dx, greaterThan(text.right));
    expect(field(tester).textAlign, TextAlign.end);
  });

  testWidgets('screen readers get the label and the text field as one', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpWidgetAlone(
      tester,
      PasswordField(controller: controller, label: 'كلمة المرور'),
    );

    final node = tester.getSemantics(find.byType(EditableText));
    expect(node.label, contains('كلمة المرور'));
    expect(node.flagsCollection.isTextField, isTrue);
    expect(find.byTooltip('إظهار كلمة المرور'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the password button shows and hides the text', (tester) async {
    await pumpWidgetAlone(
      tester,
      PasswordField(controller: controller, label: 'كلمة المرور'),
    );
    expect(field(tester).obscureText, isTrue);

    await tester.tap(find.byTooltip('إظهار كلمة المرور'));
    await tester.pump();
    expect(field(tester).obscureText, isFalse);

    await tester.tap(find.byTooltip('إخفاء كلمة المرور'));
    await tester.pump();
    expect(field(tester).obscureText, isTrue);
  });
}
