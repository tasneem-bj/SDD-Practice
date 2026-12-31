import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The red box at the top of a form, for an error that isn't about one field.
class ErrorBox extends StatelessWidget {
  const ErrorBox(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _MessageBox(
      message: message,
      icon: Icons.error_outline,
      background: AppColors.errorBox,
      border: AppColors.errorBoxBorder,
      iconColor: AppColors.errorBoxIcon,
      textColor: AppColors.errorBoxText,
    );
  }
}

/// The same box in green, for good news.
class SuccessBox extends StatelessWidget {
  const SuccessBox(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _MessageBox(
      message: message,
      icon: Icons.check_circle_outline,
      background: AppColors.successTint,
      border: AppColors.success,
      iconColor: AppColors.successIcon,
      textColor: AppColors.onSurface,
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({
    required this.message,
    required this.icon,
    required this.background,
    required this.border,
    required this.iconColor,
    required this.textColor,
  });

  final String message;
  final IconData icon;
  final Color background;
  final Color border;
  final Color iconColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(AppRadius.box),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
