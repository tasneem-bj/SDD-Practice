import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The main button of a screen. While [loading], it shows progress and
/// ignores taps. Without [onPressed], it is pale. When [destructive], it is
/// coral, for what can't be undone.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, shadow) = destructive
        ? (AppColors.error, AppColors.onError, AppColors.destructiveShadow)
        : (
            AppColors.primaryAction,
            AppColors.onPrimaryAction,
            AppColors.buttonShadow,
          );

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        shadows: [
          BoxShadow(
            color: shadow,
            offset: const Offset(0, 6),
            blurRadius: 18,
            spreadRadius: -4,
          ),
        ],
      ),
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: loading
              ? background
              : AppColors.primaryContainer,
          disabledForegroundColor: loading
              ? foreground
              : AppColors.onPrimaryContainer,
          shape: const StadiumBorder(),
          textStyle: Theme.of(context).textTheme.labelLarge,
        ),
        child: loading
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: foreground,
                  semanticsLabel: label,
                ),
              )
            : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
