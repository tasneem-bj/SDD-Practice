import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// The page of the screens with one short task, such as entering a code: a
/// round icon, a title, a line of text and a white card. It scrolls when the
/// keyboard leaves too little room.
class StepLayout extends StatelessWidget {
  const StepLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.card,
    this.subtitle,
    this.backButton,
  });

  final IconData icon;
  final String title;

  /// Under the title.
  final Widget? subtitle;

  /// Above the icon.
  final Widget? backButton;
  final Widget card;

  @override
  Widget build(BuildContext context) {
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
                  if (backButton case final button?) ...[
                    button,
                    const SizedBox(height: AppSpacing.lg),
                  ] else
                    const SizedBox(height: AppSpacing.sm),
                  _header(context),
                  const SizedBox(height: AppSpacing.lg),
                  _card(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.boyTint,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 44,
            child: Icon(icon, size: 24, color: AppColors.deepBlue),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.displayMedium),
        ),
        if (subtitle case final subtitle?) ...[
          const SizedBox(height: 6),
          subtitle,
        ],
      ],
    );
  }

  Widget _card() {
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
      child: card,
    );
  }
}

/// "We sent a code to your email", with the address.
class CodeSentTo extends StatelessWidget {
  const CodeSentTo(this.email, {super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        Text(
          AppLocalizations.of(context).verifyCodeSent,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.secondaryText),
        ),
        Text(
          email,
          style: textTheme.labelMedium,
          textDirection: TextDirection.ltr,
        ),
      ],
    );
  }
}

/// The small button that asks for a new code. It shows [countdown] while it is
/// off.
class ResendButton extends StatelessWidget {
  const ResendButton({super.key, required this.onPressed, this.countdown});

  final VoidCallback? onPressed;
  final String? countdown;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: countdown == null ? onPressed : null,
      style: TextButton.styleFrom(
        disabledForegroundColor: AppColors.onSurfaceSubtle.withValues(
          alpha: 0.7,
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          Text(
            AppLocalizations.of(context).resendCode,
            textAlign: TextAlign.center,
          ),
          if (countdown case final time?)
            Text(time, textDirection: TextDirection.ltr),
        ],
      ),
    );
  }
}

/// Closes every screen on top of log-in.
class BackToLoginLink extends StatelessWidget {
  const BackToLoginLink({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
      style: TextButton.styleFrom(foregroundColor: AppColors.onSurfaceSubtle),
      icon: const Icon(Icons.arrow_back, size: 18),
      label: Text(
        AppLocalizations.of(context).backToLogin,
        textAlign: TextAlign.center,
      ),
    );
  }
}
