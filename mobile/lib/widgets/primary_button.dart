import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The main button of a screen. While [loading], it shows progress and
/// ignores taps. Without [onPressed], it is pale.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        shadows: [
          BoxShadow(
            color: AppColors.buttonShadow,
            offset: Offset(0, 6),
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
          backgroundColor: AppColors.primaryAction,
          foregroundColor: AppColors.onPrimaryAction,
          disabledBackgroundColor: loading
              ? AppColors.primaryAction
              : AppColors.primaryContainer,
          disabledForegroundColor: loading
              ? AppColors.onPrimaryAction
              : AppColors.onPrimaryContainer,
          shape: const StadiumBorder(),
          textStyle: Theme.of(context).textTheme.labelLarge,
        ),
        child: loading
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.onPrimaryAction,
                  semanticsLabel: label,
                ),
              )
            : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
