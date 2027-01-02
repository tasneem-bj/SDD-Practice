import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_error.dart';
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
import 'reset_email_screen.dart';
import 'sign_up_screen.dart';
import 'verify_email_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with FormSubmission<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  /// The code was right, but the log-in after it failed.
  bool _accountVerified = false;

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
    _accountVerified = false;

    return submit(
      checks: {
        'email': CredentialChecks.email(texts, email),
        'password': CredentialChecks.existingPassword(texts, password),
      },
      send: () async {
        try {
          await ref
              .read(sessionProvider.notifier)
              .logIn(email: email, password: password);
        } on ApiMessage catch (error) {
          if (error.code != 'email_unverified') rethrow;
          if (mounted) _openCodeScreen(email, password);
        }
      },
    );
  }

  void _openSignUp() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SignUpScreen(
          onSignedUp: (email, password) =>
              _openCodeScreen(email, password, replaceSignUp: true),
        ),
      ),
    );
  }

  /// The reset screens return here with the email still filled in.
  void _openPasswordReset() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      clearErrors();
      _password.clear();
      _accountVerified = false;
    });
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => ResetEmailScreen(email: _email)),
    );
  }

  /// Back from the code screen always leads here: the account exists, so
  /// sending the sign-up form again would say that the email is taken.
  Future<void> _openCodeScreen(
    String email,
    String password, {
    bool replaceSignUp = false,
  }) async {
    final navigator = Navigator.of(context);
    final route = MaterialPageRoute<bool>(
      builder: (_) => VerifyEmailScreen(email: email, password: password),
    );
    final verified = await (replaceSignUp
        ? navigator.pushReplacement(route)
        : navigator.push(route));
    if (!mounted) return;

    setState(() {
      clearErrors();
      _email.text = email;
      _password.clear();
      _accountVerified = verified ?? false;
    });
    showBox();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final box = switch (boxError) {
      final error? => ErrorBox(error, key: boxKey),
      null when _accountVerified => SuccessBox(
        texts.accountVerified,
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                PasswordField(
                  controller: _password,
                  label: texts.passwordLabel,
                  errorText: fieldError('password'),
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) => clearFieldError('password'),
                  onSubmitted: (_) => _logIn(),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _openPasswordReset,
                    child: Text(texts.forgotPassword),
                  ),
                ),
              ],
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
