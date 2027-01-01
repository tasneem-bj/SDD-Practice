import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/theme/app_theme.dart';

/// Shows [child] alone, in Arabic and with the app's theme.
Future<void> pumpWidgetAlone(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      home: child is Scaffold ? child : Scaffold(body: Center(child: child)),
    ),
  );
}
