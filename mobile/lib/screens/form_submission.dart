import 'package:flutter/widgets.dart';

import '../api/api_error.dart';
import '../l10n/app_localizations.dart';

/// What the forms share: check the fields, send once, and keep the errors to
/// show. The names of the fields are those of the API.
mixin FormSubmission<T extends StatefulWidget> on State<T> {
  /// Goes on the box at the top of the form, so that it scrolls into view.
  final boxKey = GlobalKey();

  bool sending = false;
  String? boxError;
  Map<String, String> _fieldErrors = const {};

  String? fieldError(String field) => _fieldErrors[field];

  /// For a field's `onChanged`: its error no longer applies.
  void clearFieldError(String field) {
    if (_fieldErrors.containsKey(field)) {
      setState(() => _fieldErrors = {..._fieldErrors}..remove(field));
    }
  }

  void clearErrors() {
    boxError = null;
    _fieldErrors = const {};
  }

  /// Runs [send] when every field in [checks] has a null error. Taps while a
  /// request runs are ignored.
  Future<void> submit({
    required Map<String, String?> checks,
    required Future<void> Function() send,
  }) async {
    if (sending) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final failed = {
      for (final MapEntry(:key, :value) in checks.entries) key: ?value,
    };
    setState(() {
      clearErrors();
      _fieldErrors = failed;
      sending = failed.isEmpty;
    });
    if (failed.isNotEmpty) return;

    try {
      await send();
      if (mounted) setState(() => sending = false);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        sending = false;
        _show(ApiError.from(error), checks.keys.toSet());
      });
      if (boxError != null) showBox();
    }
  }

  /// For an error that another screen passed on.
  void showError(ApiError error) {
    setState(() {
      clearErrors();
      _show(error, const {});
    });
    showBox();
  }

  void _show(ApiError error, Set<String> fields) {
    final texts = AppLocalizations.of(context);
    switch (error) {
      case FieldErrors(:final messages):
        _fieldErrors = {
          for (final MapEntry(:key, :value) in messages.entries)
            if (fields.contains(key)) key: value,
        };
        // Only about something that the parent can't see or fix.
        if (_fieldErrors.isEmpty) boxError = texts.errorUnknown;
      case ApiMessage(:final message):
        boxError = message;
      case NoConnection():
        boxError = texts.errorNoConnection;
      case UnknownError():
        boxError = texts.errorUnknown;
    }
  }

  /// Scrolls to the box, which may be above the visible part of the form.
  void showBox() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = boxKey.currentContext;
      if (box != null && box.mounted) {
        Scrollable.ensureVisible(
          box,
          alignment: 0.1,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
  }
}
