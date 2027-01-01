import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/widgets/code_field.dart';

import '../support/pump.dart';

void main() {
  late TextEditingController controller;

  Future<void> pumpField(WidgetTester tester, {String? errorText}) async {
    controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpWidgetAlone(
      tester,
      CodeField(controller: controller, errorText: errorText),
    );
  }

  Future<void> enter(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  testWidgets('shows each digit in its box, from left to right', (
    tester,
  ) async {
    await pumpField(tester);
    await enter(tester, '4821');

    expect(controller.text, '4821');
    final positions = [
      for (final digit in ['4', '8', '2', '1'])
        tester.getCenter(find.text(digit)).dx,
    ];
    expect(positions, [...positions]..sort());
    expect(positions.toSet(), hasLength(4));
  });

  testWidgets('deleting empties the last box', (tester) async {
    await pumpField(tester);
    await enter(tester, '48');
    await enter(tester, '4');

    expect(find.text('8'), findsNothing);
    expect(controller.text, '4');
  });

  for (final (name, typed, kept) in [
    ('Arabic digits', '٠١٢٣٤٥', '012345'),
    ('Persian digits', '۴۵۶۷۸۹', '456789'),
    ('only the digits', 'a1-2 3b', '123'),
    ('6 digits at most', '12345678', '123456'),
  ]) {
    testWidgets('keeps $name', (tester) async {
      await pumpField(tester);
      await enter(tester, typed);

      expect(controller.text, kept);
    });
  }

  testWidgets('pastes a code copied with spaces', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => switch (call.method) {
        'Clipboard.getData' => {'text': ' 123 456 '},
        'Clipboard.hasStrings' => {'value': true},
        _ => null,
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpField(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester
        .state<EditableTextState>(find.byType(EditableText))
        .pasteText(SelectionChangedCause.toolbar);
    await tester.pump();

    expect(controller.text, '123456');
  });

  testWidgets('opens the number keyboard and accepts a code from the phone', (
    tester,
  ) async {
    await pumpField(tester);
    final field = tester.widget<TextField>(find.byType(TextField));

    expect(field.keyboardType, TextInputType.number);
    expect(field.autofillHints, [AutofillHints.oneTimeCode]);
  });

  testWidgets('has an Arabic label for screen readers, and shows its error', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpField(tester, errorText: 'خطأ');

    expect(
      find.bySemanticsLabel('رمز التحقق المكون من 6 أرقام'),
      findsOneWidget,
    );
    expect(find.text('خطأ'), findsOneWidget);
    semantics.dispose();
  });
}
