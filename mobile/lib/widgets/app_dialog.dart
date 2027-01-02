import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Opens an [AppDialog] over the dimmed screen. A tap outside doesn't close it.
Future<void> showAppDialog(BuildContext context, WidgetBuilder builder) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.dialogBarrier,
    builder: builder,
  );
}

/// The white card of the designs' dialogs: a round icon, a title and a text,
/// with [children] below. It scrolls when it doesn't fit.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.text,
    required this.children,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String text;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AppSpacing.page),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 342),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadius.dialog),
          boxShadow: const [
            BoxShadow(
              color: AppColors.dialogShadow,
              offset: Offset(0, 16),
              blurRadius: 40,
              spreadRadius: -8,
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 56,
                  child: Icon(icon, size: 28, color: iconColor),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                text,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceSubtle,
                ),
                textAlign: TextAlign.center,
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
