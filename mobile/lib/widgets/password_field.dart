import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_text_field.dart';

/// A password field with a button that shows or hides what is typed.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.helpText,
    this.errorText,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? helpText;
  final String? errorText;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return AppTextField(
      controller: widget.controller,
      label: widget.label,
      icon: Icons.lock_outline,
      hint: '••••••••',
      helpText: widget.helpText,
      errorText: widget.errorText,
      obscureText: _hidden,
      enableSuggestions: false,
      keyboardType: _hidden ? null : TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      trailing: IconButton(
        onPressed: () => setState(() => _hidden = !_hidden),
        tooltip: _hidden ? texts.showPassword : texts.hidePassword,
        iconSize: 20,
        color: AppColors.onSurfaceSubtle,
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    );
  }
}
