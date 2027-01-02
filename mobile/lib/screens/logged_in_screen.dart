import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session.dart';
import '../auth/session_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/primary_button.dart';
import 'delete_account_dialog.dart';

/// Temporary: shows who is logged in, logs out and deletes the account. Phase
/// 1.9 replaces it with the "حسابي" screen.
class LoggedInScreen extends ConsumerWidget {
  const LoggedInScreen({super.key, required this.parent});

  final Parent parent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const AppLogo(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    texts.greeting(parent.name),
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    parent.email,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceSubtle,
                    ),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: texts.logOut,
                    onPressed: ref.read(sessionProvider.notifier).logOut,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => showDeleteAccountDialog(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.errorText,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                    ),
                    child: Text(texts.deleteAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
