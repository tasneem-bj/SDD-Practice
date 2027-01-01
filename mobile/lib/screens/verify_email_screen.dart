import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_error.dart';
import '../auth/session_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/code_field.dart';
import '../widgets/message_box.dart';
import '../widgets/primary_button.dart';
import '../widgets/step_layout.dart';
import 'form_submission.dart';
import 'resend_countdown.dart';

/// Asks for the code that was emailed, then logs in. Opens on top of the log-in
/// screen, and returns true when the code was right but the log-in failed.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.email,
    required this.password,
  });

  final String email;

  /// Kept in memory only, for the log-in after the code.
  final String password;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with FormSubmission<VerifyEmailScreen>, ResendCountdown<VerifyEmailScreen> {
  final _code = TextEditingController();
  bool _resending = false;
  bool _codeResent = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() {
    final texts = AppLocalizations.of(context);
    final code = _code.text;
    _codeResent = false;

    return submit(
      checks: {
        'code': code.length < CodeField.length ? texts.codeIncomplete : null,
      },
      send: () async {
        try {
          await ref
              .read(sessionProvider.notifier)
              .verifyEmail(
                email: widget.email,
                password: widget.password,
                code: code,
              );
        } on LogInAfterVerificationFailed {
          if (mounted) Navigator.of(context).pop(true);
        } on ApiMessage catch (error) {
          if (mounted &&
              (error.code == 'invalid_code' || error.code == 'expired_code')) {
            _code.clear();
          }
          rethrow;
        }
      },
    );
  }

  Future<void> _resend() async {
    if (sending) return;
    _resending = true;
    _codeResent = false;

    await submit(
      checks: const {},
      send: () async {
        await ref
            .read(sessionProvider.notifier)
            .resendCode(email: widget.email);
        if (!mounted) return;
        _code.clear();
        _codeResent = true;
        startCountdown();
      },
    );
    if (!mounted) return;
    setState(() => _resending = false);
    if (_codeResent) showBox();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return StepLayout(
      backButton: _backButton(texts),
      icon: Icons.mail_outline,
      title: texts.verifyTitle,
      subtitle: CodeSentTo(widget.email),
      card: _card(texts),
    );
  }

  Widget _backButton(AppLocalizations texts) {
    return IconButton(
      onPressed: () => Navigator.of(context).pop(),
      tooltip: texts.backToLogin,
      iconSize: 20,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(40),
        padding: EdgeInsets.zero,
        backgroundColor: AppColors.surfaceCard,
        foregroundColor: AppColors.onSurface,
        side: const BorderSide(color: AppColors.outline),
      ),
      icon: const Icon(Icons.arrow_back),
    );
  }

  Widget _card(AppLocalizations texts) {
    final box = switch (boxError) {
      final error? => ErrorBox(error, key: boxKey),
      null when _codeResent => SuccessBox(texts.codeResent, key: boxKey),
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ?box,
        CodeField(
          controller: _code,
          autofocus: true,
          errorText: fieldError('code'),
          onChanged: (_) => clearFieldError('code'),
        ),
        PrimaryButton(
          label: texts.verifyButton,
          loading: sending && !_resending,
          onPressed: _verify,
        ),
        ResendButton(countdown: countdown, onPressed: sending ? null : _resend),
      ],
    );
  }
}
