import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mobile/api/health_api.dart';
import 'package:mobile/main.dart';
import 'package:mobile/screens/health_screen.dart';

import 'support/fake_adapter.dart';

void main() {
  /// Starts the app and returns a context inside its first screen.
  Future<BuildContext> pumpApp(WidgetTester tester) async {
    final dio = fakeDio(
      (_) async => jsonBody('{"status":"ok","database":"ok"}', 200),
    );
    await tester.pumpWidget(MyApp(api: HealthApi(dio)));
    await tester.pumpAndSettle();
    return tester.element(find.byType(Scaffold));
  }

  void expectArabic(BuildContext context) {
    expect(Localizations.localeOf(context), const Locale('ar'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('فحص الخادم'), findsOneWidget);
  }

  testWidgets('the app is in Arabic and RTL', (tester) async {
    final context = await pumpApp(tester);

    expect(find.byType(HealthScreen), findsOneWidget);
    expectArabic(context);
  });

  testWidgets('stays in Arabic when the phone is in English', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    expectArabic(await pumpApp(tester));
  });

  testWidgets('dates use Western digits', (tester) async {
    final context = await pumpApp(tester);
    final date = DateTime(2026, 12, 30);

    expect(DateFormat.yMMMMd('ar').format(date), '30 ديسمبر 2026');

    final fullDate = MaterialLocalizations.of(context).formatFullDate(date);
    expect(fullDate, contains('2026'));
    expect(fullDate, isNot(matches(RegExp('[٠-٩]'))));
  });
}
