import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A form field with its label above it, and a help text or an error below.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.helpText,
    this.errorText,
    this.trailing,
    this.focusNode,
    this.obscureText = false,
    this.enableSuggestions = true,
    this.leftToRight = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? hint;

  /// Always visible, also when there is an error.
  final String? helpText;
  final String? errorText;

  /// A button at the end of the field.
  final Widget? trailing;
  final FocusNode? focusNode;
  final bool obscureText;
  final bool enableSuggestions;

  /// For text such as an email: typed left to right, but kept on the start
  /// side of the right-to-left field.
  final bool leftToRight;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null;
    final direction = leftToRight ? TextDirection.ltr : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Screen readers get the label from the field itself.
        ExcludeSemantics(child: Text(label, style: textTheme.labelMedium)),
        const SizedBox(height: AppSpacing.xs),
        Stack(
          alignment: AlignmentDirectional.centerEnd,
          children: [
            MergeSemantics(
              child: Semantics(
                label: label,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  obscureText: obscureText,
                  enableSuggestions: enableSuggestions,
                  autocorrect: false,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  autofillHints: autofillHints,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  textDirection: direction,
                  textAlign: leftToRight ? TextAlign.end : TextAlign.start,
                  style: textTheme.bodyMedium,
                  // Leaves room for the button under the last field when the
                  // keyboard is open.
                  scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintTextDirection: direction,
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceSubtle,
                    ),
                    filled: true,
                    fillColor: hasError
                        ? AppColors.errorContainer
                        : AppColors.surfaceCard,
                    isDense: true,
                    constraints: const BoxConstraints(minHeight: 48),
                    contentPadding: EdgeInsetsDirectional.fromSTEB(
                      0,
                      13,
                      trailing == null ? AppSpacing.md : 52,
                      13,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.md,
                        end: AppSpacing.sm,
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: hasError
                            ? AppColors.errorText
                            : AppColors.onSurfaceSubtle,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(minHeight: 48),
                    enabledBorder: _border(
                      hasError ? AppColors.error : AppColors.outline,
                    ),
                    focusedBorder: _border(
                      hasError ? AppColors.error : AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                child: trailing,
              ),
          ],
        ),
        if (helpText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            helpText!,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceSubtle,
            ),
          ),
        ],
        if (hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 16,
                  color: AppColors.errorText,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    errorText!,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.errorText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
