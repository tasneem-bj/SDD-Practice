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
import 'sign_up_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with FormSubmission<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  /// Sign-up worked, but the log-in after it didn't.
  bool _accountCreated = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() {
    final texts = AppLocalizations.of(context);
    final email = _email.text.trim();
    final password = _password.text;
    _accountCreated = false;

    return submit(
      checks: {
        'email': CredentialChecks.email(texts, email),
        'password': CredentialChecks.existingPassword(texts, password),
      },
      send: () => ref
          .read(sessionProvider.notifier)
          .logIn(email: email, password: password),
    );
  }

  Future<void> _openSignUp() async {
    final createdEmail = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const SignUpScreen()));
    if (createdEmail == null || !mounted) return;

    setState(() {
      clearErrors();
      _email.text = createdEmail;
      _password.clear();
      _accountCreated = true;
    });
    showBox();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final box = switch (boxError) {
      final error? => ErrorBox(error, key: boxKey),
      null when _accountCreated => SuccessBox(
        texts.accountCreated,
        key: boxKey,
      ),
      null => null,
    };

    return AuthLayout(
      title: texts.loginTitle,
      linkQuestion: texts.loginNoAccount,
      linkLabel: texts.signUpTitle,
      onLink: _openSignUp,
      card: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            ?box,
            AppTextField(
              controller: _email,
              label: texts.emailLabel,
              icon: Icons.mail_outline,
              hint: 'name@example.com',
              errorText: fieldError('email'),
              leftToRight: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email,
              ],
              onChanged: (_) => clearFieldError('email'),
            ),
            PasswordField(
              controller: _password,
              label: texts.passwordLabel,
              errorText: fieldError('password'),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: (_) => clearFieldError('password'),
              onSubmitted: (_) => _logIn(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: PrimaryButton(
                label: texts.loginButton,
                loading: sending,
                onPressed: _logIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
