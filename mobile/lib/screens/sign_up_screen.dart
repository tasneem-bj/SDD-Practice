import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/credential_checks.dart';
import '../auth/session_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';
import '../widgets/message_box.dart';
import '../widgets/password_field.dart';
import '../widgets/primary_button.dart';
import 'form_submission.dart';

/// Opens on top of the log-in screen.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, required this.onSignedUp});

  /// The account exists and its code is on the way. The log-in screen then
  /// opens the code screen in place of this one.
  final void Function(String email, String password) onSignedUp;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen>
    with FormSubmission<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signUp() {
    final texts = AppLocalizations.of(context);
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;

    return submit(
      checks: {
        'name': CredentialChecks.name(texts, name),
        'email': CredentialChecks.email(texts, email),
        'password': CredentialChecks.newPassword(texts, password),
      },
      send: () async {
        await ref
            .read(sessionProvider.notifier)
            .signUp(name: name, email: email, password: password);
        if (mounted) widget.onSignedUp(email, password);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return AuthLayout(
      title: texts.signUpTitle,
      linkQuestion: texts.signUpHaveAccount,
      linkLabel: texts.loginTitle,
      onLink: () => Navigator.of(context).pop(),
      card: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            if (boxError case final error?) ErrorBox(error, key: boxKey),
            AppTextField(
              controller: _name,
              label: texts.nameLabel,
              icon: Icons.person_outline,
              hint: texts.nameHint,
              errorText: fieldError('name'),
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              onChanged: (_) => clearFieldError('name'),
            ),
            AppTextField(
              controller: _email,
              label: texts.emailLabel,
              icon: Icons.mail_outline,
              hint: 'name@example.com',
              errorText: fieldError('email'),
              leftToRight: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => clearFieldError('email'),
            ),
            PasswordField(
              controller: _password,
              label: texts.passwordLabel,
              helpText: texts.passwordMinimum,
              errorText: fieldError('password'),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => clearFieldError('password'),
              onSubmitted: (_) => _signUp(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: PrimaryButton(
                label: texts.signUpButton,
                loading: sending,
                onPressed: _signUp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
