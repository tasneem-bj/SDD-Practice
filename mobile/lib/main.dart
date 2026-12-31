import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'auth/session_controller.dart';
import 'l10n/app_localizations.dart';
import 'screens/logged_in_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      // Dark status bar icons, for the light background.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: child!,
      ),
      home: const AuthGate(),
    );
  }
}

/// The app's first screen: it follows the log-in state.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Close what is open on top, such as sign-up, when the state changes.
    ref.listen(sessionProvider, (_, _) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    });

    return switch (ref.watch(sessionProvider)) {
      SessionLoading() => const SplashScreen(),
      LoggedOut() => const LoginScreen(),
      LoggedIn(:final parent) => LoggedInScreen(parent: parent),
    };
  }
}
