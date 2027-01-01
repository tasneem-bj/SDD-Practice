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
import 'new_password_screen.dart';
import 'resend_countdown.dart';

/// The second step of a password reset: the code that was just emailed.
class ResetCodeScreen extends ConsumerStatefulWidget {
  const ResetCodeScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<ResetCodeScreen> createState() => _ResetCodeScreenState();
}

class _ResetCodeScreenState extends ConsumerState<ResetCodeScreen>
    with FormSubmission<ResetCodeScreen>, ResendCountdown<ResetCodeScreen> {
  final _code = TextEditingController();
  bool _resending = false;
  bool _codeResent = false;

  /// The code is dead, so all that is left is to ask for a new one.
  bool _expired = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _check() {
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
              .read(authApiProvider)
              .checkResetCode(email: widget.email, code: code);
        } on ApiMessage catch (error) {
          _codeRefused(error);
          rethrow;
        }
        if (mounted) _openNewPassword(code);
      },
    );
  }

  /// The code is checked again on save. When it is refused there, the message
  /// shows here, where the parent can do something about it.
  Future<void> _openNewPassword(String code) async {
    final refused = await Navigator.of(context).push<ApiMessage>(
      MaterialPageRoute(
        builder: (_) => NewPasswordScreen(email: widget.email, code: code),
      ),
    );
    if (!mounted || refused == null) return;
    _codeRefused(refused);
    showError(refused);
  }

  void _codeRefused(ApiMessage error) {
    if (!mounted || !isCodeRefusal(error)) return;
    _code.clear();
    _expired = error.code == 'expired_code';
  }

  Future<void> _resend() async {
    if (sending) return;
    _resending = true;
    _codeResent = false;

    await submit(
      checks: const {},
      send: () async {
        await ref.read(authApiProvider).forgotPassword(email: widget.email);
        if (!mounted) return;
        _code.clear();
        _codeResent = true;
        _expired = false;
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
    final box = switch (boxError) {
      final error? => ErrorBox(error, key: boxKey),
      null when _codeResent => SuccessBox(texts.codeResent, key: boxKey),
      null => null,
    };

    return StepLayout(
      icon: Icons.mail_outline,
      title: texts.resetCodeTitle,
      subtitle: CodeSentTo(widget.email),
      card: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          ?box,
          IgnorePointer(
            ignoring: _expired,
            child: CodeField(
              controller: _code,
              autofocus: true,
              errorText: fieldError('code'),
              onChanged: (_) => clearFieldError('code'),
            ),
          ),
          if (_expired)
            PrimaryButton(
              label: [texts.resendCodeButton, ?countdown].join(' '),
              loading: _resending,
              onPressed: countdown == null ? _resend : null,
            )
          else
            PrimaryButton(
              label: texts.verifyButton,
              loading: sending && !_resending,
              onPressed: _check,
            ),
          Column(
            spacing: AppSpacing.sm,
            children: [
              if (!_expired)
                ResendButton(
                  countdown: countdown,
                  onPressed: sending ? null : _resend,
                ),
              const BackToLoginLink(),
            ],
          ),
        ],
      ),
    );
  }
}
