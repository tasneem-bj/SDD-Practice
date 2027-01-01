import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/credential_checks.dart';
import '../auth/session_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/message_box.dart';
import '../widgets/primary_button.dart';
import '../widgets/step_layout.dart';
import 'form_submission.dart';
import 'reset_code_screen.dart';

/// The first step of a password reset: where to send the code. Opens on top of
/// the log-in screen.
class ResetEmailScreen extends ConsumerStatefulWidget {
  const ResetEmailScreen({super.key, required this.email});

  /// The email field of log-in, which owns it. Sharing it keeps the email
  /// filled in on both screens, however the parent goes back.
  final TextEditingController email;

  @override
  ConsumerState<ResetEmailScreen> createState() => _ResetEmailScreenState();
}

class _ResetEmailScreenState extends ConsumerState<ResetEmailScreen>
    with FormSubmission<ResetEmailScreen> {
  Future<void> _sendCode() {
    final texts = AppLocalizations.of(context);
    final email = widget.email.text.trim();

    return submit(
      checks: {'email': CredentialChecks.email(texts, email)},
      send: () async {
        await ref.read(authApiProvider).forgotPassword(email: email);
        if (!mounted) return;
        Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => ResetCodeScreen(email: email)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return StepLayout(
      icon: Icons.lock_outline,
      title: texts.resetTitle,
      subtitle: Text(
        texts.resetEmailIntro,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AppColors.secondaryText),
      ),
      card: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (boxError case final error?) ErrorBox(error, key: boxKey),
          AppTextField(
            controller: widget.email,
            label: texts.emailLabel,
            icon: Icons.mail_outline,
            hint: 'name@example.com',
            errorText: fieldError('email'),
            leftToRight: true,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            onChanged: (_) => clearFieldError('email'),
            onSubmitted: (_) => _sendCode(),
          ),
          PrimaryButton(
            label: texts.sendCode,
            loading: sending,
            onPressed: _sendCode,
          ),
          const BackToLoginLink(),
        ],
      ),
    );
  }
}
