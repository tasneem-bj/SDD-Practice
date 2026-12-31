import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_error.dart';
import '../auth/session_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/code_field.dart';
import '../widgets/message_box.dart';
import '../widgets/primary_button.dart';
import 'form_submission.dart';

/// The time now. Tests replace it.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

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
    with FormSubmission<VerifyEmailScreen> {
  /// The API sends one code per minute.
  static const _resendDelay = Duration(minutes: 1);

  final _code = TextEditingController();
  late DateTime _resendAt;
  Timer? _timer;
  bool _resending = false;
  bool _codeResent = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  /// Compares with the clock, because timers stop while the parent reads the
  /// email in another app.
  void _startCountdown() {
    _resendAt = ref.read(nowProvider)().add(_resendDelay);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) timer.cancel();
      setState(() {});
    });
  }

  int get _secondsLeft {
    final left = _resendAt.difference(ref.read(nowProvider)());
    return left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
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
        _startCountdown();
      },
    );
    if (!mounted) return;
    setState(() => _resending = false);
    if (_codeResent) showBox();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.page,
            vertical: AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _backButton(texts),
                  const SizedBox(height: AppSpacing.lg),
                  _header(texts),
                  const SizedBox(height: AppSpacing.lg),
                  _card(texts),
                ],
              ),
            ),
          ),
        ),
      ),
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

  Widget _header(AppLocalizations texts) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.boyTint,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 44,
            child: Icon(
              Icons.mail_outline,
              size: 24,
              color: AppColors.deepBlue,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(texts.verifyTitle, style: textTheme.displayMedium),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            Text(
              texts.verifyCodeSent,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
            Text(
              widget.email,
              style: textTheme.labelMedium,
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      ],
    );
  }

  Widget _card(AppLocalizations texts) {
    final box = switch (boxError) {
      final error? => ErrorBox(error, key: boxKey),
      null when _codeResent => SuccessBox(texts.codeResent, key: boxKey),
      null => null,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            offset: Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Column(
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
          _resendButton(texts),
        ],
      ),
    );
  }

  Widget _resendButton(AppLocalizations texts) {
    final left = _secondsLeft;
    final minutes = '${left ~/ 60}'.padLeft(2, '0');
    final seconds = '${left % 60}'.padLeft(2, '0');

    return TextButton(
      onPressed: left > 0 || sending ? null : _resend,
      style: TextButton.styleFrom(
        disabledForegroundColor: AppColors.onSurfaceSubtle.withValues(
          alpha: 0.7,
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          Text(texts.resendCode, textAlign: TextAlign.center),
          if (left > 0)
            Text('($minutes:$seconds)', textDirection: TextDirection.ltr),
        ],
      ),
    );
  }
}
