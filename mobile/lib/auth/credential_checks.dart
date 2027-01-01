import 'dart:convert';

import '../l10n/app_localizations.dart';

/// The checks made before a form is sent. Each one returns the error to show,
/// or null. The API has the last word.
abstract final class CredentialChecks {
  static const passwordMinCharacters = 8;

  /// The API's hash ignores everything after this many bytes. An Arabic letter
  /// takes 2.
  static const passwordMaxBytes = 72;
  static const nameMaxCharacters = 255;

  static final _email = RegExp(r'^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$');

  static String? name(AppLocalizations texts, String name) {
    if (name.isEmpty) return texts.nameRequired;
    if (name.runes.length > nameMaxCharacters) return texts.nameTooLong;
    return null;
  }

  static String? email(AppLocalizations texts, String email) {
    if (email.isEmpty) return texts.emailRequired;
    if (!_email.hasMatch(email)) return texts.emailInvalid;
    return null;
  }

  static String? newPassword(AppLocalizations texts, String password) {
    if (password.isEmpty) return texts.passwordRequired;
    if (password.runes.length < passwordMinCharacters) {
      return texts.passwordTooShort;
    }
    if (utf8.encode(password).length > passwordMaxBytes) {
      return texts.passwordTooLong;
    }
    return null;
  }

  /// For log-in: only that something is typed. Naming the rule would help
  /// someone guessing.
  static String? existingPassword(AppLocalizations texts, String password) {
    return password.isEmpty ? texts.passwordRequired : null;
  }
}
