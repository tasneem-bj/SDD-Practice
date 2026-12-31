import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// The 6-digit code from an email. It is one text field drawn as six boxes, so
/// pasting, deleting, autofill and screen readers work as in any other field.
class CodeField extends StatefulWidget {
  const CodeField({
    super.key,
    required this.controller,
    this.errorText,
    this.autofocus = false,
    this.onChanged,
  });

  static const length = 6;

  final TextEditingController controller;
  final String? errorText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final digitStyle = textTheme.headlineMedium!;
    final lineHeight = MediaQuery.textScalerOf(context)
        .scale(digitStyle.fontSize! * digitStyle.height!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: math.max(48, lineHeight + AppSpacing.sm),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: ListenableBuilder(
                  listenable: Listenable.merge([widget.controller, _focus]),
                  builder: (context, _) => _boxes(digitStyle),
                ),
              ),
              _field(context),
            ],
          ),
        ),
        if (widget.errorText case final error?) ...[
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: textTheme.bodySmall?.copyWith(color: AppColors.errorText),
            ),
          ),
        ],
      ],
    );
  }

  /// Numbers read from left to right, also in Arabic.
  Widget _boxes(TextStyle style) {
    final code = widget.controller.text;
    final current = math.min(code.length, CodeField.length - 1);

    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < CodeField.length; i++)
          Expanded(
            child: _box(
              i < code.length ? code[i] : '',
              style,
              current: _focus.hasFocus && i == current,
            ),
          ),
      ],
    );
  }

  Widget _box(String digit, TextStyle style, {required bool current}) {
    final filled = digit.isNotEmpty;
    final border = switch (widget.errorText) {
      _? => AppColors.error,
      null when filled || current => AppColors.primary,
      null => AppColors.outline,
    };

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? AppColors.surface : AppColors.surfaceCard,
        border: Border.all(color: border, width: current ? 2 : 1),
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: Text(digit, style: style),
    );
  }

  /// Lies over the boxes, with its own text and cursor invisible.
  Widget _field(BuildContext context) {
    const invisible = Colors.transparent;

    return TextSelectionTheme(
      data: const TextSelectionThemeData(
        selectionColor: invisible,
        selectionHandleColor: invisible,
      ),
      child: MergeSemantics(
        child: Semantics(
          label: AppLocalizations.of(context).codeLabel,
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            onChanged: widget.onChanged,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: const [_CodeFormatter()],
            autocorrect: false,
            enableSuggestions: false,
            showCursor: false,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: const TextStyle(color: invisible),
            expands: true,
            maxLines: null,
            // Leaves room for the button under the boxes when the keyboard is
            // open.
            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            decoration: const InputDecoration.collapsed(hintText: null),
          ),
        ),
      ),
    );
  }
}

/// Keeps up to 6 digits, and turns Arabic and Persian digits into 0–9.
class _CodeFormatter extends TextInputFormatter {
  const _CodeFormatter();

  static const _zeros = [0x30, 0x660, 0x6F0];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = StringBuffer();
    for (final rune in newValue.text.runes) {
      for (final zero in _zeros) {
        if (rune >= zero && rune <= zero + 9) digits.write(rune - zero);
      }
    }
    final all = digits.toString();
    final text = all.length > CodeField.length
        ? all.substring(0, CodeField.length)
        : all;
    if (text == newValue.text) return newValue;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
