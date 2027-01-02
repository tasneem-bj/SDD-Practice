import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/credential_checks.dart';
import '../auth/session_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/app_dialog.dart';
import '../widgets/message_box.dart';
import '../widgets/password_field.dart';
import '../widgets/primary_button.dart';
import 'form_submission.dart';

/// Asks for the password, then deletes the account permanently. After that,
/// log-in opens with a message.
Future<void> showDeleteAccountDialog(BuildContext context) {
  return showAppDialog(context, (_) => const _DeleteAccountDialog());
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog>
    with FormSubmission<_DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() {
    final texts = AppLocalizations.of(context);
    // AuthGate closes this dialog when the session ends, so the messenger is
    // needed before that.
    final messenger = ScaffoldMessenger.of(context);

    return submit(
      checks: {
        'password': CredentialChecks.existingPassword(texts, _password.text),
      },
      send: () async {
        await ref
            .read(sessionProvider.notifier)
            .deleteAccount(password: _password.text);
        messenger.showSnackBar(SnackBar(content: Text(texts.accountDeleted)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return PopScope(
      // A deletion on its way can't be cancelled.
      canPop: !sending,
      child: AppDialog(
        icon: Icons.warning_amber_rounded,
        iconColor: AppColors.errorText,
        iconBackground: AppColors.errorContainer,
        title: texts.deleteAccountTitle,
        text: texts.deleteAccountWarning,
        children: [
          const SizedBox(height: AppSpacing.md),
          if (boxError case final error?) ...[
            ErrorBox(error, key: boxKey),
            const SizedBox(height: AppSpacing.md),
          ],
          PasswordField(
            controller: _password,
            label: texts.deleteAccountPassword,
            errorText: fieldError('password'),
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onChanged: (_) => clearFieldError('password'),
            onSubmitted: (_) => _delete(),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: texts.deleteAccountButton,
            destructive: true,
            loading: sending,
            onPressed: _delete,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: sending ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.onSurfaceSubtle,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            ),
            child: Text(texts.cancel),
          ),
        ],
      ),
    );
  }
}
