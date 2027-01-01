import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'api/health_api.dart';
import 'l10n/app_localizations.dart';
import 'screens/health_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(MyApp(api: HealthApi.create()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.api});

  final HealthApi api;

  @override
  Widget build(BuildContext context) {
    // Arabic dates use Arabic-Indic digits by default; the app shows 0123.
    DateFormat.useNativeDigitsByDefaultFor('ar', false);

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Arabic (and so RTL) whatever the phone's language is.
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      home: HealthScreen(api: api),
    );
  }
}
