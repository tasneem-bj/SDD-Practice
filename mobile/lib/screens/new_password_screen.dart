import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_error.dart';
import '../auth/credential_checks.dart';
import '../auth/session_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/message_box.dart';
import '../widgets/password_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/step_layout.dart';
import 'form_submission.dart';

/// Whether the API refused the code itself, and not the request.
bool isCodeRefusal(ApiMessage error) =>
    error.code == 'invalid_code' || error.code == 'expired_code';

/// The last step of a password reset. It returns the error when the code is
/// refused on save, and otherwise leads to log-in.
class NewPasswordScreen extends ConsumerStatefulWidget {
  const NewPasswordScreen({super.key, required this.email, required this.code});

  final String email;

  /// Kept in memory only. It was right a moment ago.
  final String code;

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen>
    with FormSubmission<NewPasswordScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save() {
    final texts = AppLocalizations.of(context);
    final password = _password.text;

    return submit(
      checks: {
        'password': CredentialChecks.newPassword(texts, password),
        'confirmation': password == _confirmation.text
            ? null
            : texts.passwordsDiffer,
      },
      send: () async {
        try {
          await ref
              .read(authApiProvider)
              .resetPassword(
                email: widget.email,
                code: widget.code,
                password: password,
              );
        } on ApiMessage catch (error) {
          if (!isCodeRefusal(error)) rethrow;
          if (mounted) Navigator.of(context).pop(error);
          return;
        }
        if (!mounted) return;
        // Lets the phone save the new password.
        TextInput.finishAutofillContext();
        _showSuccess();
      },
    );
  }

  /// However the dialog closes, log-in comes next: the code is used up.
  Future<void> _showSuccess() async {
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.dialogBarrier,
      builder: (_) => const _PasswordChangedDialog(),
    );
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return StepLayout(
      icon: Icons.lock_outline,
      title: texts.newPasswordTitle,
      card: AutofillGroup(
        // Going back changes no password, so there is nothing to save then.
        onDisposeAction: AutofillContextAction.cancel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            if (boxError case final error?) ErrorBox(error, key: boxKey),
            PasswordField(
              controller: _password,
              label: texts.newPasswordTitle,
              errorText: fieldError('password'),
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) {
                clearFieldError('password');
                clearFieldError('confirmation');
              },
            ),
            PasswordField(
              controller: _confirmation,
              label: texts.confirmPasswordLabel,
              errorText: fieldError('confirmation'),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => clearFieldError('confirmation'),
              onSubmitted: (_) => _save(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: ValueListenableBuilder(
                valueListenable: _password,
                builder: (context, value, _) => _Condition(
                  texts.passwordMinimum,
                  met:
                      value.text.runes.length >=
                      CredentialChecks.passwordMinCharacters,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: PrimaryButton(
                label: texts.savePassword,
                loading: sending,
                onPressed: _save,
              ),
            ),
            const BackToLoginLink(),
          ],
        ),
      ),
    );
  }
}

/// A condition of the password, with a mint check once it is met.
class _Condition extends StatelessWidget {
  const _Condition(this.text, {required this.met});

  final String text;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        checked: met,
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: met ? AppColors.success : null,
                border: met
                    ? null
                    : Border.all(color: AppColors.outlineStrong, width: 1.5),
              ),
              child: met
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.onSurface,
                    )
                  : null,
            ),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordChangedDialog extends StatelessWidget {
  const _PasswordChangedDialog();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AppSpacing.page),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 342),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadius.dialog),
          boxShadow: const [
            BoxShadow(
              color: AppColors.dialogShadow,
              offset: Offset(0, 16),
              blurRadius: 40,
              spreadRadius: -8,
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.successTint,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 56,
                  child: Icon(
                    Icons.check,
                    size: 28,
                    color: AppColors.successIcon,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                header: true,
                child: Text(
                  texts.passwordChanged,
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                texts.passwordChangedNext,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceSubtle,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: texts.loginTitle,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
