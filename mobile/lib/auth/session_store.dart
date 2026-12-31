import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'session.dart';

/// Keeps the log-in and the `device_id` in the phone's secure storage
/// (Keychain on iOS, Keystore on Android).
///
/// The items stay on this phone and never move to another one in a backup: two
/// phones with the same `device_id` would log each other out.
class SessionStore {
  SessionStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const sessionKey = 'session';
  static const deviceIdKey = 'device_id';

  /// Kept in `shared_preferences`, which iOS deletes with the app. The
  /// Keychain survives that.
  static const launchedKey = 'launched_before';

  final FlutterSecureStorage _storage;

  /// The saved log-in, or null when there is none. Never throws: storage that
  /// can't be read counts as logged out.
  Future<Session?> read() async {
    try {
      if (await _isFirstLaunch()) return null;
    } on Object {
      return null;
    }

    final String? saved;
    try {
      saved = await _storage.read(key: sessionKey);
    } on Object {
      await _ignoreFailure(_storage.deleteAll);
      return null;
    }
    if (saved == null) return null;

    try {
      return Session.fromJson(jsonDecode(saved) as Map<String, Object?>);
    } on Object {
      await _ignoreFailure(clear);
      return null;
    }
  }

  Future<void> save(Session session) {
    return _storage.write(key: sessionKey, value: jsonEncode(session));
  }

  /// Deletes the log-in and keeps the `device_id`.
  Future<void> clear() => _storage.delete(key: sessionKey);

  /// This phone's random ID, created the first time.
  Future<String> deviceId() async {
    String? saved;
    try {
      saved = await _storage.read(key: deviceIdKey);
    } on Object {
      // Unreadable: a new ID replaces it.
    }
    if (saved != null && Uuid.isValidUUID(fromString: saved)) return saved;

    final created = const Uuid().v4();
    await _storage.write(key: deviceIdKey, value: created);
    return created;
  }

  /// On the first launch after an install, deletes a log-in left by an earlier
  /// install. The flag is saved only once that worked, so a failure is tried
  /// again on the next launch.
  Future<bool> _isFirstLaunch() async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(launchedKey) ?? false) return false;

    await clear();
    await preferences.setBool(launchedKey, true);
    return true;
  }

  static Future<void> _ignoreFailure(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Nothing more to do: the app is logged out either way.
    }
  }
}
